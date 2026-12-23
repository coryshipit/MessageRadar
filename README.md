# MessageRadar

MessageRadar 1.5.0 is a World of Warcraft chat monitoring addon. It is based on CChatNotifier and uses flexible matching rules and shareable configuration strings to help players find the messages they care about. The current version still includes the released instance death alerts. A later version will remove that feature.

## Supported clients

The current build supports these interface numbers:

- WoW Forever: 16001
- The Burning Crusade Anniversary: 20506
- Mists of Pandaria Classic: 50504
- Classic Era: 11509

## Features

- Monitors public chat channels, say, and yell. Supports combined terms, excluded terms, and repeated-message suppression.
- Shows matches in a selected chat tab and can play a sound.
- The current version includes instance death alerts for tanks, healers, or both. On WoW Forever, 5-player dungeons are supported. Raid alerts are off by default and marked as beta. A later version will remove this feature.
- Keywords and settings are saved per character and can be backed up, restored, or shared with a configuration string. Importing overwrites the current character's configuration.

## In-game use

- `/mr` opens the main window. It shows the chat keyword list. Dungeon death alerts are in the settings subpage.
- `/mrframe` lists chat windows.
- The minimap button also opens the main window and can be hidden in settings.
- Settings can change the alert sound, notification tab, notification format, and configuration import or export.

## Installation

To install a release package, place the `MessageRadar` folder from the archive into the target client's `Interface/AddOns/`. `MessageRadar.toc` must be in the first level of the addon folder. When updating, replace the whole addon folder so old files are not left behind. Character settings are stored in the client's `WTF/` folder and can be kept.

To build from source, run this command in the repository root:

```powershell
powershell -NoProfile -File scripts/build.ps1
```

Copy the generated `dist/MessageRadar/` folder to `Interface/AddOns/` in the same way. In game, run `/reload`, then use `/mr` to open the addon.

## Current verification

On WoW Forever, addon loading, chat-match alerts, alert sounds, and the 5-player dungeon death-alert command tests have been verified. Real party-member deaths, alerts after resurrection, and raid alerts still need in-game verification. Full regression testing on the three Classic clients is not complete.

## Credits

This addon is based on CChatNotifier. Thanks to the original author and contributor:

- coolmodi, original author of CChatNotifier
- hokohuang, developer of the improved version

Development and testing notes are in the [technical notes](docs/tech-stack.md) and [roadmap](docs/roadmap.md).

## 中文

MessageRadar 1.5.0 是《魔兽世界》聊天监控插件。它基于 CChatNotifier 开发，用更灵活的匹配规则和可分享的配置字符串，帮助玩家从大量聊天信息中找到自己关注的内容。当前版本仍包含已发布的副本死亡提醒。后续版本会移除该功能。

### 支持的客户端

当前构建支持以下接口号：

- 无限服：16001
- 燃烧的远征周年服：20506
- 熊猫人之谜怀旧服：50504
- 经典旧世：11509

### 功能

- 监控公共聊天频道、说话和喊话，支持组合词、排除词和重复消息抑制。
- 将匹配结果显示在选定的聊天标签页，并可播放提示音。
- 当前版本包含副本死亡提醒，可按坦克、治疗或两者开启。无限服支持五人地下城，团队副本提醒默认关闭并标为测试中。后续版本会移除该功能。
- 关键词和设置按角色保存，可通过配置字符串备份、恢复或分享。导入会覆盖当前角色的配置。

### 游戏内使用

- `/mr` 打开主界面，显示聊天关键词列表。副本死亡提醒在设置里的「副本死亡提醒」子页。
- `/mrframe` 查看聊天窗口。
- 小地图按钮也可打开主界面，并可在设置中隐藏。
- 设置中可以调整提示音、通知频道、通知格式，以及导入或导出配置。

### 安装

从发布包安装时，将压缩包中的 `MessageRadar` 文件夹放到目标客户端的 `Interface/AddOns/`，确保 `MessageRadar.toc` 位于插件目录的第一层。更新时替换整个插件目录，避免旧文件残留。角色存档位于客户端的 `WTF/`，更新时可以保留。

从源码构建时，在仓库根目录运行：

```powershell
powershell -NoProfile -File scripts/build.ps1
```

把生成的 `dist/MessageRadar/` 按同样方式复制到 `Interface/AddOns/`。进入游戏后执行 `/reload`，再用 `/mr` 打开插件。

### 当前验证状态

无限服已验证插件加载、聊天命中提醒、提示音，以及五人地下城中的死亡提醒命令测试。真实队友死亡、复活后再次提醒，以及团队副本提醒仍需在游戏内继续验证。三个怀旧服的完整回归测试也尚未完成。

### 致谢

本插件基于 CChatNotifier 二次开发，感谢原作者和贡献者：

- coolmodi，CChatNotifier 原作者
- hokohuang，改进版开发者

开发与测试说明见[技术说明](docs/tech-stack.md)和[路线图](docs/roadmap.md)。
