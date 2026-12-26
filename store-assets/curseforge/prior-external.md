# v1.4.1 外部上传证据

这不是 `submissions/` 里的提交记录，也不是 `current/` 里的公开归档。v1.4.1 上传发生在 CurseForge 工作流建立之前。不要把本文改写成当时已经有一条 Draft、上传尝试或 `Published` 记录。

后续文件更新可以把它当作目前最好的外部基线，但必须保留下面的未知项。未知项不阻止准备下一次文件，只阻止声称 CurseForge 表单或项目页当时的内容。

## 来源

- 本地笔记 `reference/curseforge-v1.4.1-update.md`，不进入 Git。笔记写明表单最终粘贴内容、游戏版本勾选和项目页地址没有保存。
- GitHub Release，2026-12-23 核对：<https://github.com/coryshipit/MessageRadar/releases/tag/v1.4.1>
- 发布资源 `MessageRadar-v1.4.1.zip`，2026-12-23 下载后核对大小、sha256 和条目。
- 本地标签 `v1.4.1` 指向 `7482ca068b0904f9c3ed86655796619195d92d8e`。该提交不包含 zip。

## 已核对的发布资源

- 文件名：`MessageRadar-v1.4.1.zip`
- 大小：118,263 字节
- sha256：`1f7083b4dcf121df6f79b9afe3d2c8bd5e998a8f271660de05cb4838883cffd3`
- GitHub 发布时间：`2026-12-20T16:04:25Z`。这是 GitHub Release 的时间，不是 CurseForge 上传时间。
- 27 个条目。顶层只有 `MessageRadar/`，存在 `MessageRadar/MessageRadar.toc`。
- 条目路径按反斜杠存储。
- 不含 `UI/listFrame.lua`。
- `.toc` 版本 `1.4.1`，接口号 `16001,20506,50504,11509`。

本地笔记说明，上传的是 `scripts/build.ps1 -Release` 最初生成的 `dist/MessageRadar-v1.4.1.zip`，不是后来为了正斜杠另做的 `dist/MessageRadar-v1.4.1-curseforge.zip`。2026-12-23 的下载核对的是 GitHub 资源，不是当天重建的本地 `dist/`。两份 zip 是否字节相同，没有在本次建立工作流时重新构建验证。

## 上传界面

本地笔记记录：上传后页面显示已通过。这里只把它当作上传界面给出的文件处理结果。它不能证明项目页已经公开，也不能代替人工审核结论。CurseForge 文件 ID、上传发生时间和页面原文没有保存。

## 当时准备的更新说明

笔记记录最终采用了下面六条。它同时写明，CurseForge 表单里最终粘贴的文字没有保存。因此这是准备文案，不是已核对的表单副本。

- 新增适配无限服。
- 更新燃烧的远征周年服、熊猫人之谜和经典旧世的接口支持。
- 无限服的团队副本死亡提醒默认不勾选，目前为测试功能。
- Added support for WoW Forever.
- Updated interface support for The Burning Crusade Anniversary, Mists of Pandaria Classic, and Classic Era.
- Raid death alerts on WoW Forever are off by default and are currently a test feature.

第一稿更细，实际没有采用内部修复。这个取舍只说明当时的选择，不是一条永久的文案禁令；以后的默认仍见工作流：玩家可见变化优先，内部修复除非维护者明确要求，否则不写入。

## 未知（就 v1.4.1 那次上传当时而言）

- 表单里最终粘贴的更新说明。
- 文件页勾选的游戏版本标签。
- release 类型。
- CurseForge 文件 ID 和上传发生时间。
- 人工审核是否完成、结论是什么。
- 该 v1.4.1 文件现在是否仍公开可见。

这些未知保持未知。不要用 GitHub 发布时间、标签日期或压缩包内的文件时间填充。

## 后来已知、但不回填为 v1.4.1 当时证据的事实

- 项目页地址：https://www.curseforge.com/wow/addons/messageradar（项目 ID 1484231）。这是 1.5.0 及之后确认的，不能当作 v1.4.1 上传当时已保存的表单副本。
- 当前公开基线以 `submissions/` 与 `current/` 中最新 Published 记录为准，不把本文改写成 current。
