# CurseForge 文件更新工作流

本文是 MessageRadar 仓库里的本地流程，不是上游 Store Assets 适配器，也不是 CurseForge 上传器。它规定代理如何为已经上传过的插件准备下一次文件更新，以及如何把后来看到的结果记下来。

没有特别说明时，相对路径以本文件所在的 `store-assets/curseforge/` 为根。`scripts/build.ps1` 和 `dist/` 相对仓库根目录。

实际上传仍在 CurseForge 网站上由人完成。本流程不调用 CurseForge 上传接口，不保存 API 令牌，也不把文件处理通过写成项目已公开。

平台规则和不能外推的边界见 [asset-rules.md](asset-rules.md)。文件应该长什么样见 [messageradar-curseforge.md](messageradar-curseforge.md)。v1.4.1 发生在本流程之外，已知事实和缺口在 [prior-external.md](prior-external.md)。

## 1. 开始前先读什么

1. 本文。
2. 已生成的 [messageradar-curseforge.md](messageradar-curseforge.md)。它已经存在时不要重新生成，也不要改去生成 Microsoft Store 的规则书。
3. [asset-rules.md](asset-rules.md) 和 [prior-external.md](prior-external.md)。
4. `submissions/` 里的全部记录，以及 `current/`、`release-prep/` 里的实际文件。空目录和 `.gitkeep` 不是候选内容。
5. 任务需要的仓库事实：`MessageRadar.toc` 的版本和接口号、`scripts/build.ps1`、已有 Git 标签和发布说明。

然后确定：

- 这是已有项目的 `file-update`，还是单独的 `project-page`。
- 已发布基线版本。仓库里的 `1.4.1` 只是初始化事实，不能自动当成 CurseForge 当前公开版本。
- 本次要准备的插件版本。
- 是否已有未结束的记录。

无法确定任务身份、更新类型或基线版本时，可以继续只读核对，不要新建记录或候选文件。其他缺口记为 `待确认 — <原因>`，只挡住依赖它的结论。

共享的证据纪律沿用 `store-assets-workflow.md` 的时间语义：发生时间、观察到的时间和写入记录的时间分开。文件名日期、Git 提交时间和压缩包里的文件时间都不是 CurseForge 事件时间。聊天里的“继续”不能补上缺失的上传或公开证据。

## 2. 这版做什么，不做什么

做：

- 为已经上传过的项目准备新的插件压缩包、文件页更新说明和游戏版本标记。
- 把准备文件、压缩包摘要、上传尝试和后来的处理结果留在仓库里。
- 文件处理结果和审核、公开结果分开记。

不做：

- 不创建 CurseForge 项目，不填写第一份项目页作为本流程的必经步骤。
- 不调用上传接口，不要求 API 令牌。
- 不复用 Microsoft Store 的语言目录、Logo、认证状态或 `scripts/check-store-assets.mjs`。
- 不把 v1.4.1 补写成一条本流程管理的提交记录。
- 不因为路径分隔符额外打一个压缩包。

项目页文案、400×400 头像和分类可以后补。缺少它们不阻止一次文件更新，但也不能在记录里假装已经更新了项目页。

## 3. 更新类型

| 类型 | 范围 | 压缩包 |
| --- | --- | --- |
| `file-update` | 新的插件 zip，以及文件页更新说明、游戏版本标记、release 类型。可以同时记下项目页是否改动 | 必须有证据；准备期间可以是 `待确认 — <原因>` |
| `project-page` | 只改简介、摘要、描述、头像或分类，没有新 zip | `不适用` |

一次既有新 zip 又改项目页的更新，类型用 `file-update`，并在变更里写明项目页改了什么。不要为了同一件事建两条活动记录。

这些是本地任务标签，不是 CurseForge 后台的提交类别。

## 4. 状态

```text
Draft
Uploaded
Processor passed
Processor review
Rejected
Withdrawn
Published
```

- `Draft`：本地准备。还没有上传。
- `Uploaded`：用户报告已经在 CurseForge 网站提交了文件。此时还不知道处理结果，或结果仍在处理中。
- `Processor passed`：上传界面或文件处理器报告通过。只表示自动处理结果。
- `Processor review`：处理器把文件留在审核队列。魔兽世界插件出现根目录文件或缺少同名 `.toc` 时，支持页给出的状态是 UnderReview。
- `Rejected`：处理器或人工审核拒绝。事件里必须写明是哪一种。
- `Withdrawn`：用户撤回文件，或放弃这条草稿。
- `Published`：用户明确确认这个文件已经在项目页公开可见。它不提供平台的公开时间戳，除非另有证据。

```text
Draft → Uploaded → Processor passed → Published
                 → Processor review → Processor passed / Rejected
                 → Rejected → Draft
Withdrawn 可从尚未公开的状态进入。
```

“通过了”如果没有说明是文件处理通过，还是项目页已经公开，只记录原话，不选择 `Published`。这是 v1.4.1 没有分开的地方。文件处理通过本身不能把状态改成 `Published`，也不能替换 `current/`。

同一适配器同时只能有一条活动记录：`Draft`、`Uploaded`、`Processor passed`、`Processor review`。已有活动记录时，继续原记录，或等它被明确撤回、拒绝后重开。不要自动撤回，也不要另开一条。`Published` 但还没完成本地归档时，先完成归档，再开始下一次准备。

## 5. 准备一次文件更新

不要编辑 `current/`。`current/` 现在只有占位，表示还没有由本流程归档的公开基线。

1. 确认没有冲突的活动记录。没有候选残留时，新建 `submissions/<记录 ID>.md`。记录 ID 用 `YYYY-MM-DD-任务名`，例如 `2026-12-23-file-update`。它是仓库记录编号，不是 CurseForge 文件 ID，也不能证明实际上传日期。
2. 记录从 `Draft` 开始。写入已知的基线版本、目标版本、变更范围和待确认项，并添加 `draft-created` 事件。
3. 在 `release-prep/` 写入这次的完整候选，而不是只留一个差异说明：
   - `changelog.md`：准备粘贴到文件页的更新说明。
   - `file-facts.md`：压缩包位置、大小、sha256、构建来源和结构核对。
   - `version-marks.md`：准备勾选的游戏版本和 release 类型。尚未在表单上选择时保持待确认。
4. 用 `templates/` 里的记录、更新说明、压缩包事实和版本标记模板起稿，再填入这次的事实。不要把模板里的占位符留在正式文件里。
5. 项目页没有改动就在记录里写 `项目页：未改`。不要为了凑齐目录去写一份项目页文案。

候选和它的 Draft 记录是同一件交付。没有记录的候选是不完整的。

### 5.1 压缩包

正式包使用仓库构建，不手改压缩包：

```powershell
powershell -NoProfile -File scripts/build.ps1 -Release
```

脚本按 `MessageRadar.toc` 的 `## Version` 生成 `dist/MessageRadar-v<版本>.zip`。`dist/` 被 Git 忽略，zip 不进入提交。记录路径、字节数和 sha256，不要把 zip 复制进 `store-assets/`。

构建脚本在自检时会把条目路径里的反斜杠换成正斜杠再比较。因此脚本成功不能证明压缩包内部使用正斜杠，也不需要为此再打一份正斜杠包。v1.4.1 上传并显示通过的就是 `Compress-Archive` 生成的反斜杠包。文件处理器文档没有把反斜杠列为拒绝条件。

压缩包核对见 [asset-rules.md](asset-rules.md)。核对结果写入 `file-facts.md`。构建尚未运行时，压缩包证据写 `待确认 — 尚未构建`，不编造哈希。

接口号来自 `.toc`，只证明这次构建声明的客户端接口。它不能代替文件页上的游戏版本勾选。

### 5.2 更新说明

文件页需要一份说明相对上一文件变化的 changelog。默认只写玩家能看见的变化。提示音修复、加载错误和其他内部修复，除非维护者明确要求写入，否则不放进更新说明。

不要把未发布功能、未完成的四端回归或路线图里的想法写成已上线变化。

语言顺序不是文件处理器规则。项目描述和摘要才要求英文出现在其他语言之前。文件更新说明记录实际准备粘贴的文字和顺序。同一段文字如果还要用作项目描述或摘要，必须改成英文在前，不能假设文件页文案可以直接搬上去。

v1.4.1 采用过的六条说明在 [prior-external.md](prior-external.md)。那是当时准备的文字，不是已保存的表单副本。下一次说明应相对玩家可见的上一版变化来写，并注明上一版表单原文是否仍然未知。

### 5.3 游戏版本和 release 类型

在 `version-marks.md` 分开写三件事：

- `.toc` 接口号和仓库对客户端的命名。这是构建证据。
- 准备在文件页勾选的版本。标签必须来自上传表单上看到的文字，不能由接口号推算。
- release 类型。记录表单上实际选择的标签。常见表单有 Release、Beta、Alpha，但本流程没有在 2026-12-23 重新打开上传表单核对这些标签；没有看到表单时保持待确认，不要默认 Release。

多 TOC 支持页说明，作者需要在文件页标记支持的游戏版本，之后也可以修改标记。MessageRadar 使用单个 `MessageRadar.toc` 和逗号分隔的接口号。v1.4.1 的文件处理通过不能证明多文件 TOC 是唯一可接受形式，也不能代替这次的勾选。

## 6. 交给人上传之前

Draft 在内容和核对完成前不需要冻结。准备标成可以上传时：

1. 把批准的 `release-prep/` 说明和对应提交记录提交到 Git，或确认已有提交正好包含这些内容。只暂存这次范围。zip 在 `dist/`，不会出现在这次提交里。
2. 记录完整的提交对象 ID 和相对仓库根目录的路径。不用 `HEAD`、分支名或短哈希作为持久引用。
3. 在上传尝试里写明：快照覆盖说明和记录，不覆盖 zip 字节。zip 以单独的 sha256 为准。
4. 把候选、待确认项和“尚未上传”交给维护者。由人在 CurseForge 网站上传。

批准快照不会把状态改成 `Uploaded`。

## 7. 记录网站上的结果

用户报告已经上传后：

1. 添加 `upload-reported` 事件，状态改为 `Uploaded`。发生时间未知就写 `Unknown`，不要用得知消息的时间填充。
2. 把用户实际粘贴的更新说明、勾选的游戏版本、release 类型和 CurseForge 文件 ID 写回候选与记录。和准备稿不同时保留准备稿，并用 `correction` 说明旧值、新值和来源。
3. 文件处理器或上传界面的结果用 `processor-observed` 事件记录。通过则设为 `Processor passed`；UnderReview 或同等保留则设为 `Processor review`。保存页面原话。
4. 人工审核、拒绝或要求修改用 `moderation-observed` 事件记录。没有看到审核结论时，审核结果保持 `待确认 — 尚未看到审核结论`。
5. 只有用户明确确认文件已在项目页公开，才添加 `public-confirmed` 并设为 `Published`。公开时间未知可以留空。

用户只说“通过了”时，按第 3 步询问或记录其指的是哪一个界面。不要把文件处理通过提升为 `Published`。

拒绝后的修改重开同一条记录为 `Draft`，保留上一次上传尝试。不要删除项目或文件后重新上传来消除拒绝提示；支持页说明这样做会让处理更复杂。

## 8. 归档到 current

只有状态已经是 `Published`，并且这次尝试的说明快照仍然核对得上时，才用批准的 `release-prep/` 内容替换 `current/` 里的对应文件。然后添加本地 `promoted` 事件，删除已完成的候选。

归档表示仓库里保存了当时批准的说明，不是对 CurseForge 页面的逐字比对，除非记录里另有实际观察。zip 仍然不复制进 `current/`。

无法完成替换时，保留 `Published`、候选文件和未完成归档项。不要为了开始下一次更新而删除它们。

`prior-external.md` 不是 `current/`，归档不修改它。

## 9. 项目页后补

单独整理项目页时使用 `project-page` 和 [templates/project-page.md.template](templates/project-page.md.template)。描述和摘要必须英文在前。名称保持英文 `MessageRadar`，不把游戏名或版本号写进名称。

插件基于 CChatNotifier。项目页需要注明 coolmodi 与 hokohuang，并说明相对原作品的变化；不要复制原描述。头像需要 400×400，避免 webp，不使用纯色、成人内容或无权使用的图像。这些要求来自 2026-12-23 重读的审核政策，不是压缩包格式要求。

没有维护者提供的头像、分类和已核对描述时，项目页保持未开始。不要用仓库 README 充当已经提交的 CurseForge 描述。README 后来改成英文在前，只是仓库文档。

## 10. 结束一次任务

编辑任务结束前，让记录、待确认项和备注与实际文件一致。不要另写一份状态板。

交接时说明：

- 任务和状态：更新类型、记录 ID、插件版本，以及这是本地准备还是已经观察到的网站结果。
- 改了哪些路径；`current/` 有没有被保留。
- 做了哪些核对，压缩包哈希是否来自实际文件。Microsoft Store 检查脚本的结果与 CurseForge 无关。
- 下一步谁上传、谁提供表单结果，以及哪些事实仍然未知。

只读任务不写文件。
