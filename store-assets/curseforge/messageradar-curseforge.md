---
template_version: 1.0.0-local
---

# MessageRadar CurseForge 规则

本文是 MessageRadar 的 CurseForge 项目规则。它最初由本地 `templates/rulebook.md.template` 生成，标记仍是 `1.0.0-local`。2027-01-01 的工具包升级把 `workflow.md` 换成上游 v0.4.0，但没有把本文重生成，也没有把标记改成上游模板的 `1.0.0`。

后续文件更新先读同目录的 `workflow.md` 和 `profiles/wow-addon.md`，再读本文。新的候选和记录使用上游模板：`templates/submission.json.template`、`templates/submission.md.template`、`templates/upload-result.md.template`。不要再按下面的旧 Markdown 骨架新建记录。

`asset-rules.md` 仍是 2026-12-23 核对过的项目边界，包括构建命令、反斜杠和不要另打包。平台结构以 `profiles/wow-addon.md`（来源核对日 2026-12-31）为准；两者冲突时，平台主张用较新的 profile，MessageRadar 构建事实用 `asset-rules.md`。

反引号里的 `current/`、`release-prep/`、`submissions/` 和 `templates/` 相对本目录。写成 `store-assets/...` 的路径相对仓库根目录。

它不是上游 `store-assets/templates/store-rulebook.md.template` 的产品，也不要命名为 `*-store-assets.md`。那个文件名会被 Microsoft Store 检查脚本当成微软规则书。

## 后续更新，而不是历史迁移

- 下一次文件更新遵循上游工作流的 JSON 记录、快照和 Python 检查。上传仍由人在网站完成。不要调用上传接口，也不要索要 API 令牌。
- 已有的 `submissions/*.md`、`current/` 里的 Markdown 归档和 `prior-external.md` 原样保留。这次升级没有把它们改写成 JSON，也没有写入 `current/baseline.json`。
- Python `status` 会把非 JSON 记录报成需要人工复查。这不是授权去改写、删除或补造这些记录。身份、状态和证据都清楚之前，不要声称迁移完成。
- 新建 Draft 前先读全部 Markdown 记录。`release-prep/` 只有 `.gitkeep`，没有活动候选内容。三条记录都是 `Published`，`current/` 归档的是 1.5.2，不是待提升的候选。公开日期仍是 `Unknown`。
- 2027-01-01 用 Python 3.12.14 运行 `status`，退出码 1。错误是三条 Markdown 记录需要人工复查，以及 `release-prep/` 里有文件但没有活动记录。后者指的是 `.gitkeep`，不是无主候选。警告是没有 JSON 基线。不要为了消除这些发现而删除 `.gitkeep`、补写 `baseline.json` 或改写旧记录。
- v1.4.1 仍只存在于 `prior-external.md`。不要为它补一条提交记录。
- 项目页更新不在上游适配器范围内。本文第 6 节的 `project-page` 只解释已有记录，不表示上游已经支持单独的项目页任务。
- 正式包仍只用 `powershell -NoProfile -File scripts/build.ps1 -Release`。zip 留在被忽略的 `dist/`，不要复制进 `store-assets/`。不要因为反斜杠另打一个包。

## 1. 占位符

项目事实在生成时填入。单次提交才知道的值，在下面的骨架里故意保留为字面占位符，例如 `{{SUBMISSION_ID}}` 和 `{{APPLICATION_VERSION}}`。正式记录和候选文件不得留下这些占位符。

未知事实写 `待确认 — <原因>`。某个更新类型根本不使用的字段写 `不适用`。不要用 `不适用` 掩盖一次 `file-update` 缺少的压缩包证据。

## 2. 项目事实

- 产品名称：MessageRadar
- 适配器：`curseforge`
- 当前初始化版本：1.4.1
- 规则模板：`templates/rulebook.md.template`
- 模板版本：1.0.0-local
- 插件目录和同名 TOC：`MessageRadar` / `MessageRadar.toc`
- 已有项目页：https://www.curseforge.com/wow/addons/messageradar 。这是后来的记录和路线图使用的地址，不是 v1.4.1 当时保存的表单副本。
- 已归档公开基线：1.5.2，文件 ID 10614310。证据是 `submissions/2026-12-25-file-update.md` 和 `current/file-facts.md`。公开日期未知。这不是 `current/baseline.json`，新检查器不会把它读成 JSON 基线。
- 构建命令：`powershell -NoProfile -File scripts/build.ps1 -Release`
- 构建输出：`dist/MessageRadar-v<版本>.zip`，不进入 Git。
- 1.5.2 文件页勾选：5.5.4、2.5.6、1.60.1、1.15.9；截图 flavors 为 MoP Classic、Classic TBC、Classic、Forever。来源是 `current/version-marks.md`，不是接口号本身。

上面的初始化版本是建立规则时从仓库和 GitHub Release 确认的版本。它不是 CurseForge 项目页已公开版本的永久证明。准备下一次更新前，重新确认基线；不要回写历史记录来凑当前版本。

v1.4.1 的 CurseForge 上传发生在本流程之外。证据和缺口在同目录的 `prior-external.md`。那里没有提交记录 ID，也不能被提升为 `current/`。

## 3. 目录

```text
curseforge/
├── workflow.md
├── asset-rules.md
├── messageradar-curseforge.md
├── prior-external.md
├── profiles/
├── scripts/
├── examples/
├── current/
├── release-prep/
├── submissions/
└── templates/
```

没有按语言拆分的截图或 Logo 目录。项目页材料只有在确实准备项目页时才加入候选。

`current/` 现在保存的是 1.5.2 的 Markdown 归档，不是空目录，也不是上游要求的 `baseline.json`。准备期间不得编辑它。空的 `release-prep/` 只表示没有活动候选。

## 4. 文件职责

### `current/`

已确认公开并完成本地归档的文件页说明。准备期间不得编辑。用户没有明确确认公开之前，不得用候选替换它。

### `release-prep/`

一次活动更新的完整候选：

```text
release-prep/
├── changelog.md
├── file-facts.md
└── version-marks.md
```

项目页有改动时才增加 `project-page.md`。不要为了镜像一个不存在的 `current/` 文件而发明内容。

### `submissions/`

一条更新一个文件：`submissions/<记录 ID>.md`。记录 ID 用 `YYYY-MM-DD-任务名`，与文件名一致。它不是 CurseForge 文件 ID。

### `prior-external.md`

外部历史证据。归档、升级工具包或新建 Draft 都不得把它改写成提交记录。

## 5. 命名

- 目录和说明文件使用短的小写连字符名称。
- 状态和更新类型使用工作流里的英文标记，避免和中文叙述混成第二套状态。
- 一级标题包含产品名和用途。
- 不把 `final`、`new`、`latest` 写进文件名。

## 6. 已有 Markdown 记录的骨架

下面的骨架解释已经写入 `submissions/` 的记录。新的文件更新不要再复制它，改用上游 `templates/submission.json.template` 和 `templates/submission.md.template`。

```markdown
# MessageRadar CurseForge 文件记录 — {{SUBMISSION_ID}}

记录 ID:
记录创建日期:
实际上传日期:
已发布基线版本:
本次插件版本:
更新类型:
压缩包版本:
压缩包证据:
CurseForge 文件 ID:
状态:
公开日期:
公开确认日期:

## 变更

## 准备文件

## 上传尝试

## 事件

## 待确认

## 文件处理结果

## 审核与公开结果

## 备注
```

- `更新类型` 只能是 `file-update` 或 `project-page`。
- `已发布基线版本` 是准备开始时确认的基线。CurseForge 公开版本未知时写明未知，不要改成仓库里最新标签。
- `本次插件版本` 对 `file-update` 来自准备发布的 `.toc`；尚未确定时写待确认。`project-page` 沿用已确认基线，不发明新版本。
- `压缩包版本` 和 `压缩包证据` 在 `project-page` 写 `不适用`。在 `file-update` 写实际路径、字节数、sha256 和构建来源，或待确认。
- `CurseForge 文件 ID` 只有网站报告后才能填写。否则写 `待确认 — 网站尚未给出`。
- `实际上传日期` 只来自 `upload-reported` 事件的已知发生日期。之前留空。
- `公开日期` 只在有平台公开时间证据时填写。`公开确认日期` 是用户明确确认公开的日期。两者可以不同。
- `准备文件` 使用相对 `store-assets/` 的路径，例如 `curseforge/release-prep/changelog.md`。路径不是已经上传的证明。
- `待确认` 没有缺口时才写 `无`。

### 上传尝试

尚未冻结或上传时写 `无 — 尚未冻结或上传`。

```text
### 尝试 1
快照提交:
快照路径:
-
批准来源:
快照核对:
核对时间:
压缩包 sha256:
压缩包是否在快照内:
```

快照提交是应用仓库的完整提交对象 ID。压缩包在被忽略的 `dist/` 时，`压缩包是否在快照内` 必须写 `否`。不要把说明文件的提交说成 zip 字节已经入库。

### 事件

新建记录时只添加已经发生的 `draft-created`。不要预写上传、处理或公开事件。

```text
### 事件 1
事件: draft-created
尝试: 不适用
发生时间:
发生时区:
观察时间:
写入时间:
来源:
备注:
```

事件名只用：`draft-created`、`upload-reported`、`processor-observed`、`moderation-observed`、`public-confirmed`、`draft-reopened`、`promoted`、`correction`。

发生时间未知写 `Unknown`。观察时间和写入时间不能填到发生时间里。

## 7. 候选骨架

`changelog.md`：

```markdown
# MessageRadar CurseForge 更新说明 — {{APPLICATION_VERSION}}

状态:
相对版本:

## 准备粘贴的文字

```

`file-facts.md`：

```markdown
# MessageRadar CurseForge 压缩包 — {{APPLICATION_VERSION}}

构建命令:
路径:
大小:
sha256:
来源提交:
顶层目录:
同名 TOC:
接口号:
路径分隔符:
结构核对:
```

`version-marks.md`：

```markdown
# MessageRadar CurseForge 版本标记 — {{APPLICATION_VERSION}}

release 类型:
文件页勾选:

## 接口号证据

## 与勾选的差异
```

## 8. 内容

- 只写能从来源核对的变化。来源包括 `.toc`、发布说明、已确认的游戏内验证和维护者的明确选择。
- 文件更新说明默认只包含玩家可见变化。
- 不把路线图中的想法、未完成回归或后续会移除的功能写成新能力。
- 项目描述和摘要若包含其他语言，英文在前。文件更新说明不自动套用这条顺序。
- 仓库 README 不是 CurseForge 表单副本。

## 9. 安全

不要写入仓库：

- CurseForge 密码、API 令牌、会话 cookie 或恢复码
- 私人账号截图、账单或身份信息

准备文件更新不需要令牌。不要为了完成本流程向用户索要令牌。

## 10. 可以交给人上传的条件

- [ ] 有自己的 Draft 记录，且没有另一条活动记录或无主候选。
- [ ] 基线版本和本次版本的已知或未知已经写明，没有编造。
- [ ] `file-update` 的 zip 来自 `scripts/build.ps1 -Release`，大小、sha256 和结构核对已写入；或这些缺口仍清楚地阻止就绪。
- [ ] 没有因为反斜杠另打一个包。
- [ ] 更新说明只包含准备粘贴的文字，并说明它相对哪一版。
- [ ] 游戏版本勾选和 release 类型要么来自表单，要么明确待确认。接口号没有被写成已经勾选。
- [ ] 文件处理、审核和公开没有被写成同一件事。
- [ ] 批准的说明已绑定完整 Git 提交；zip 未入库这一点已写明。
- [ ] 没有敏感信息。

`node store-assets/scripts/check-store-assets.mjs` 不检查本目录。它的通过或失败都不能当作 CurseForge 就绪。

后续 JSON 记录用 `python store-assets/curseforge/scripts/curseforge.py status --root store-assets/curseforge`。在旧 Markdown 记录还在时，这条命令报出的非 JSON 复查项是预期缺口，不是本文件已经失效。

---

由本地 CurseForge 模板 `templates/rulebook.md.template`（版本 1.0.0-local）生成。以后合并改动，不要覆盖已有本地规则后假装它仍是上游文件。
