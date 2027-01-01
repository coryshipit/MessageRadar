# 技术说明

MessageRadar 使用 Lua，在《魔兽世界》客户端的插件运行环境中执行。界面使用游戏原生的 Frame、控件模板和设置面板，无需单独的前端框架。

## 目录与加载方式

| 路径 | 职责 |
| --- | --- |
| [MessageRadar.toc](../MessageRadar.toc) | 客户端接口号、插件版本、角色存档变量和脚本加载顺序 |
| [main.lua](../main.lua) | 初始化、聊天与战斗事件、规则匹配、通知、命令和配置导入导出 |
| [settings.lua](../settings.lua) | 默认设置、存档缺省值和游戏内设置面板 |
| [UI/](../UI/) | 主窗口、聊天页、操作回调和小地图入口 |
| [i18n/](../i18n/) | 语言选择与中英文文案 |
| [img/](../img/) | 游戏内使用的 BLP、TGA 等纹理 |
| [libs/](../libs/) | 依赖库和通用设置面板构建器 |
| [docs/](./) | 项目文档。见 [设计基线](design-baseline.md)、[已发布界面](current-state-map.md)、[界面优化](ui-optimization.md) 和 [Logo 升级方案](ui/logo.md)。设计稿和评审截图放在 `ui/` 下 |
| [scripts/build.ps1](../scripts/build.ps1) | 从仓库源码生成可直接安装的测试目录，或生成发布用 ZIP |
| `dist/MessageRadar/` | 本地构建产物，由 Git 忽略 |
| `reference/` | 本地对照用的插件版本快照，由根目录 Git 忽略规则排除 |

`.toc` 先加载依赖库和翻译，再加载入口、设置和 UI。主窗口由 `UI/MainUI.lua` 创建，`UI/MainUI_functions.lua` 在其后绑定按钮操作和列表刷新。新增运行时脚本时，在 `.toc` 中按依赖顺序登记。

设置面板由 `libs/SettingsCreator.lua` 注册主画布。v1.5.0 起，通知格式和副本死亡提醒使用各自的子页画布；没有子页接口时退回主页底部。子页控件不进入主页的输入列表，也不挂会清空整张设置表的默认回调。

## 事件、存档与依赖

- 聊天事件进入规则匹配。搜索使用 Lua 模式，组合与排除规则由插件解析。匹配结果经过通知模板，写入选定的游戏聊天窗口，并按设置播放声音。
- 聊天事件在进入匹配和防刷屏前检查游戏标记的受保护值。正文或发送者不可读取时跳过该消息。只有 GUID 不可读取时仍匹配消息，并省略职业颜色查询。
- 已发布的副本死亡提醒在支持战斗日志的客户端可订阅死亡事件，按副本类型、玩家身份和职责筛选后调用 `UIErrorsFrame` 显示提醒。无限服不使用战斗日志，改为根据队友状态检测五人地下城和团队副本中的死亡。该功能存在于当前版本，后续版本会移除。移除前不再扩展。客户端能力不会覆盖可导入导出的角色设置。
- 客户端按角色保存 `MessageRadar_settings` 和 `MessageRadar_data`。配置导出使用 LibSerialize 序列化，再用 LibDeflate 压缩并转成可复制文本，两者通过 LibStub 获取。导入解码成功后覆盖这两张表并重载界面。
- 新增可见文案时同步维护 `i18n/enUS.lua` 和 `i18n/zhCN.lua`。修改存档结构或导入格式时，应验证旧角色存档和旧导出字符串仍能使用。

## 本地开发与验证

修改仓库中的源码后，在根目录运行以下命令生成完整的测试目录。

```powershell
powershell -NoProfile -File scripts/build.ps1
```

脚本读取 `MessageRadar.toc` 中的版本和加载清单，将清单中的文件连同 `.toc`、`img/` 和 `LICENSE` 复制到 `dist/MessageRadar/`。构建成功后替换上一次的生成目录，旧清单留下的文件也会随之移除。构建过程只写入仓库的 `dist/`。

```powershell
powershell -NoProfile -File scripts/build.ps1 -Release
```

带 `-Release` 时，脚本会先生成测试目录，再把它打包为 `dist/MessageRadar-v<版本号>.zip`。ZIP 只有一层 `MessageRadar/` 顶层目录，内容与测试目录一致。

将生成的 `MessageRadar/` 整体复制到目标客户端的 `Interface/AddOns/`，确保 `MessageRadar.toc` 位于安装目录的第一层。重装时替换插件目录，避免旧文件残留。角色存档保存在客户端的 `WTF/`，测试升级时应保留。使用 `/mr` 打开主界面，用 `/mrframe` 查看聊天窗口，更新后可用 `/reload` 重载界面。

仓库目前采用游戏内手动验证。建议覆盖插件加载、规则匹配与防刷屏、聊天通知、旧配置升级和导入导出，以及真实副本中的死亡提醒。测试结果应记录对应的客户端分支和版本。

## 版本与发布

开发和测试使用未压缩的 `MessageRadar/` 目录。正式发布前核对 `.toc` 的版本与接口号、Git 标签和游戏内验证结果。没有自动部署。CurseForge 上的后续文件更新按 [store-assets/curseforge/workflow.md](../store-assets/curseforge/workflow.md)（上游 v0.4.0）在仓库里准备，再由人在 CurseForge 网站上传。

当前源码版本见 `MessageRadar.toc`。已发布渠道状态与待办见 [路线图](roadmap.md)。CurseForge 归档基线在 [store-assets/curseforge/current/](../store-assets/curseforge/current/)。

