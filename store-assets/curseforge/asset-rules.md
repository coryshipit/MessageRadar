# CurseForge 文件规则

本文只记录和 MessageRadar 文件更新有关、并且核对过来源的规则。它不把 Microsoft Store、Minecraft 整合包或其他游戏的包装要求搬过来。

核对日期：2026-12-23。页面以后可能变化；下次上传前如果规则会影响拒绝或保留，重新打开来源，不要沿用本文代替当天的页面。

## 来源

- 文件处理器：<https://support.curseforge.com/support/solutions/articles/9000210425-curseforge-file-processor-errors-per-game>
- 审核政策：<https://support.curseforge.com/support/solutions/articles/9000197279-moderation-policies>
- 多 TOC：<https://support.curseforge.com/support/solutions/articles/9000209856-multi-toc-for-world-of-warcraft-addons>

2026-12 的本地笔记 `reference/curseforge-v1.4.1-update.md` 不在 Git 中。本文和 [prior-external.md](prior-external.md) 保存了从那份笔记转入仓库、并在 2026-12-23 再次核对过的部分。笔记本身不是 CurseForge 页面。

## 压缩包：文件处理器

魔兽世界 Addon Processor，2026-12-23 页面原文的要求是：

- 扩展名是 `.zip`。通用归档检查对错误扩展名的提示是 `Invalid file extension, expected {0}.`
- 根目录每一项都必须是文件夹。出现文件时状态为 UnderReview，提示 `Archive contains root level files.`
- 至少一个根文件夹包含同名 TOC，形式为 `ROOTFOLDER/ROOTFOLDER.toc`。名称区分大小写，且不能为空。缺失时状态为 UnderReview，提示 `Archive is missing {0} (name is case sensitive and must not be empty)`。
- 条目路径包含 `/../` 或 `../` 时拒绝，页面提示 `Archive contains zipslip vunerability.` 拼写按页面原文保留。
- 黑名单目录、扩展名或文件会拒绝，提示 `Archive contains blacklisted files, extensions or directories: '{0}'.`
- 与已批准文件哈希相同会拒绝，提示重复文件。不要把旧 zip 原样再传一次当作新版本。

这些处理器状态不是人工审核结论，也不是项目页已公开。

MessageRadar 的对应结构是：根目录只有 `MessageRadar/`，其中有 `MessageRadar/MessageRadar.toc`。大小写必须与文件夹一致。

## 不是压缩包拒绝条件的事

- 反斜杠路径。`Compress-Archive` 会把路径存成反斜杠。处理器页面没有把它列为拒绝条件。v1.4.1 上传并显示通过的包使用反斜杠。不要为此另做一份正斜杠包，也不要把脚本自检通过理解成“内部已是正斜杠”。`scripts/build.ps1` 比较条目前会把反斜杠换成正斜杠。
- 多文件 TOC 不是已证明的唯一形式。多 TOC 文要求每个 TOC 的文件名以父文件夹名开头，并说明作者要在文件页标记支持的游戏版本。MessageRadar 使用单个 `.toc` 和逗号分隔接口号，v1.4.1 文件处理已通过。不能据此推断以后的处理器只会接受多文件 TOC，也不能推断单文件形式永远足够。
- Minecraft 审核政策里的“压缩内容直接打包、不要根文件夹”不适用于魔兽世界插件。魔兽世界处理器要求根目录是文件夹。不要混用这两页。
- 审核政策管项目内容和变更说明。它不规定 zip 内部路径格式。

## 文件页，而不是 zip

这三件事分开记录：

| 事实 | 能证明什么 | 不能证明什么 |
| --- | --- | --- |
| zip 结构核对 | 本地包是否满足上面的处理器结构 | 文件页勾选了哪些版本 |
| 游戏版本标记 | 文件页实际勾选的标签 | `.toc` 接口号本身 |
| 更新说明 | 文件页上说明了相对上一文件的变化 | 项目描述已经更新 |

审核政策要求文件更新包含 changelog，说明相对上一版本的变化。也禁止无变化重传、只为提高曝光而刷版本。更新说明因此是文件页材料，不是可选备注。

多 TOC 文说明上传时可以标记支持的版本，项目页会显示这些标记，之后也可以修改。接口号是作者维护的构建事实。CurseForge 勾选标签以表单上看到的文字为准。

release 类型同样来自实际上传表单。本文不把未重新打开的表单选项写成已经核对的枚举。

## 项目页

以下来自审核政策，只在整理项目页时使用：

- 名称使用英文。名称不包含游戏名、版本号或其他技术信息。
- 描述和摘要可以有其他语言，但英文必须出现在其他语言之前。
- 描述要说明插件改变了什么。基于他人作品时要在许可允许的前提下注明来源，并说明相对原作品的变化，不能复制原描述。
- 头像为 400×400，不能是纯色、成人内容或无权使用的图像。页面当时注明 webp 有已知问题，避免使用。
- 不允许用外部下载链接代替平台文件。

仓库 README 不是 CurseForge 表单的已保存副本。

## MessageRadar 构建事实

这些是本仓库的打包事实，不是 CurseForge 通用规则：

- 发布包只由 `scripts/build.ps1 -Release` 生成。
- 包内包含 `.toc` 列出的文件、`LICENSE` 和 `img/` 下的文件。
- 未写入 `.toc` 的文件不会因为“可能有用”被打进包。v1.4.1 包没有未加载的 `UI/listFrame.lua`。
- 不要为了猜测的处理器要求手工增删 zip 内容。结构不符合时，先改源码或构建脚本，再重新构建。
