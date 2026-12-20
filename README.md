# MessageRadar
MessageRadar is an enhanced chat monitoring and notification addon for World of Warcraft. Built upon the foundation of CChatNotifier, this version introduces advanced filtering capabilities and data management tools to help players efficiently track critical information in a crowded chat environment.

Key Enhancements over CChatNotifier
- Advanced Syntax Support: Offers more robust pattern matching and flexible syntax, allowing for precise filtering that goes beyond simple keyword matching.
- Configuration Import/Export: Easily back up, restore, or share your keyword profiles and settings via simple text strings—a feature missing in the original version.

Core Features
- Chat Monitoring: Filters public channels, say, and yell. Matches appear in a selected local chat tab and can play a sound.
- Instance Death Alerts: Shows alerts for tank and healer deaths in party and raid instances, according to the selected roles.

Credits
This project is a derivative work of CChatNotifier. We are deeply grateful to the original developers for their contributions to the community:

- coolmodi (Original creator of CChatNotifier)
- hokohuang (Refined version developer)

中文简介 (Chinese Introduction)

MessageRadar 是一款专为魔兽世界设计的增强型聊天监控与通知插件。本作基于 CChatNotifier 开发，旨在通过更强大的过滤语法和便捷的数据管理功能，帮助玩家在海量信息中精准捕捉关键动态。

相比原版的差异化改进
- 更强大的语法支持：支持更复杂的匹配逻辑与语法（如增强型匹配模式），提供远超简单关键词过滤的精准度。
- 配置导入与导出：新增了配置字符串功能。玩家现在可以轻松备份、还原或与好友分享自己的关键词过滤方案。

核心功能
- 聊天监控会筛选公共聊天频道、说话和喊话，将匹配结果显示在选定的本地聊天标签页，并可播放提示音。
- 副本死亡提醒可按职责监控坦克和治疗的死亡事件。无限服支持五人地下城和团队副本，团队副本提醒默认关闭并标为测试中。

## 安装与测试 / Installation and testing

Run `powershell -NoProfile -File scripts/build.ps1` from the repository root to generate `dist/MessageRadar/`. Copy that folder into the target client's `Interface/AddOns/`, then use `/mr` in game.

在仓库根目录运行上述命令，将生成的 `dist/MessageRadar/` 整体复制到目标客户端的 `Interface/AddOns/`，进入游戏后用 `/mr` 打开插件。参见[技术说明](docs/tech-stack.md)和[路线图](docs/roadmap.md)。

致谢
本插件是在 CChatNotifier 的基础上进行的二次开发。衷心感谢原作者及贡献者的优秀代码基础：

- coolmodi (CChatNotifier 原作者)
- hokohuang (改进版开发者)
