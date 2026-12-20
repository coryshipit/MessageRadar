param([switch]$Release)

$ErrorActionPreference = 'Stop'

$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..')).Path
$dist = Join-Path $root 'dist'
$output = Join-Path $dist 'MessageRadar'
$toc = Get-Content -LiteralPath (Join-Path $root 'MessageRadar.toc') -Encoding UTF8
$versionLine = $toc | Where-Object { $_ -match '^##\s+Version:\s+\S' } | Select-Object -First 1
if (!$versionLine) {
    throw 'MessageRadar.toc has no version.'
}
$version = ($versionLine -replace '^##\s+Version:\s+', '').Trim()
$entries = @($toc | ForEach-Object { $_.Trim().Replace('\', '/') } |
    Where-Object { $_ -and !$_.StartsWith('#') })
if (!$entries.Count) {
    throw 'MessageRadar.toc has no load entries.'
}

$files = @('MessageRadar.toc', 'LICENSE') + $entries
$files += @(Get-ChildItem -LiteralPath (Join-Path $root 'img') -File -Recurse |
    ForEach-Object { 'img/' + $_.FullName.Substring((Join-Path $root 'img').Length + 1).Replace('\', '/') })
$files = @($files | Sort-Object -Unique)
foreach ($file in $files) {
    if ($file -notmatch '^[A-Za-z0-9._-]+(?:/[A-Za-z0-9._-]+)*$' -or
        $file -match '(?:^|/)\.\.?(?:/|$)' -or
        !(Test-Path -LiteralPath (Join-Path $root $file) -PathType Leaf)) {
        throw "Invalid or missing build input: $file"
    }
}

foreach ($path in @($dist, $output)) {
    if (Test-Path -LiteralPath $path) {
        $item = Get-Item -LiteralPath $path -Force
        if (!$item.PSIsContainer -or ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            throw "Build output must be a real directory: $path"
        }
    }
}

# Assemble before replacing the previous usable build.
[void][IO.Directory]::CreateDirectory($dist)
$staging = Join-Path $dist ('.build-' + [guid]::NewGuid())
$backup = "$staging.previous"
$distPrefix = (Resolve-Path -LiteralPath $dist).Path + [IO.Path]::DirectorySeparatorChar
foreach ($path in @($staging, $backup, $output)) {
    if (![IO.Path]::GetFullPath($path).StartsWith($distPrefix, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Build path is outside dist: $path"
    }
}

try {
    [void][IO.Directory]::CreateDirectory($staging)
    foreach ($file in $files) {
        $destination = Join-Path $staging $file
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $destination))
        Copy-Item -LiteralPath (Join-Path $root $file) -Destination $destination
    }

    if (Test-Path -LiteralPath $output) {
        [IO.Directory]::Move($output, $backup)
    }
    try {
        [IO.Directory]::Move($staging, $output)
    } catch {
        if (Test-Path -LiteralPath $backup) {
            [IO.Directory]::Move($backup, $output)
        }
        throw
    }
    if (Test-Path -LiteralPath $backup) {
        Remove-Item -LiteralPath $backup -Recurse -Force
    }
} finally {
    if (Test-Path -LiteralPath $staging) {
        Remove-Item -LiteralPath $staging -Recurse -Force
    }
}

Write-Output "Built MessageRadar $version ($($files.Count) files) at $output"

if ($Release) {
    $zip = Join-Path $dist "MessageRadar-v$version.zip"
    if (Test-Path -LiteralPath $zip) {
        Remove-Item -LiteralPath $zip -Force
    }
    Compress-Archive -LiteralPath $output -DestinationPath $zip
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($zip)
    try {
        $entries = @($archive.Entries | ForEach-Object { $_.FullName.Replace('\', '/') })
        $expected = @($files | ForEach-Object { 'MessageRadar/' + $_ })
        if (Compare-Object $expected $entries) {
            throw 'Release ZIP contents do not match the install directory.'
        }
    } finally {
        $archive.Dispose()
    }
    Write-Output "Packaged MessageRadar $version at $zip"
}