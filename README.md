# MessageRadar

<p align="center">
  <img src="docs/ui/logo/main-512.png" alt="MessageRadar" width="160">
</p>
<p align="center">
  <a href="https://www.curseforge.com/wow/addons/messageradar">CurseForge</a>
</p>

MessageRadar 1.6.0 is a World of Warcraft chat monitoring addon. It is based on CChatNotifier and uses flexible matching rules and shareable configuration strings to help players find the messages they care about.

## Supported clients

The current build supports these interface numbers:

- WoW Forever: 16001
- The Burning Crusade Anniversary: 20506
- Mists of Pandaria Classic: 50504
- Classic Era: 11509

## Features

- Monitors public chat channels, say, and yell. Supports combined terms, excluded terms, and repeated-message suppression.
- Shows matches in a selected chat tab and can play a sound.
- Keywords and settings are saved per character and can be backed up, restored, or shared with a configuration string. Importing overwrites the current character''s configuration.

## In-game use

- `/mr` opens the main window and shows the chat keyword list.
- `/mrframe` lists chat windows.
- The minimap button also opens the main window and can be hidden in settings.
- Settings can change the alert sound, notification tab, notification format, Silent Mode, and configuration import or export.
- Silent Mode is off by default. When enabled, chat alerts pause in five-player dungeons and raids, then resume after leaving. It does not change the master switch or dungeon death alerts.

## Installation

To install a release package, place the `MessageRadar` folder from the archive into the target client''s `Interface/AddOns/`. `MessageRadar.toc` must be in the first level of the addon folder. When updating, replace the whole addon folder so old files are not left behind. Character settings are stored in the client''s `WTF/` folder and can be kept.

To build from source, run this command in the repository root:

```powershell
powershell -NoProfile -File scripts/build.ps1
```

Copy the generated `dist/MessageRadar/` folder to `Interface/AddOns/` in the same way. In game, run `/reload`, then use `/mr` to open the addon.

## Credits

This addon is based on CChatNotifier. Thanks to the original author and contributor:

- coolmodi, original author of CChatNotifier
- hokohuang, developer of the improved version

The current version still includes dungeon death alerts in Settings, under Dungeon Death Alerts. This feature will be removed in a future version. MessageRadar focuses on processing chat information.

Development and testing notes are in the [technical notes](docs/tech-stack.md) and [roadmap](docs/roadmap.md).

## 中文

MessageRadar 1.6.0 是《魔兽世界》聊天监控插件。它基于 CChatNotifier 开发，用更灵活的匹配规则和可分享的配置字符串，帮助玩家从大量聊天信息中找到自己关注的内容。

### 支持的客户端

当前构建支持以下接口号：

- 无限服：16001
- 燃烧的远征周年服：20506
- 熊猫人之谜怀旧服：50504
- 经典旧世：11509

### 功能

- 监控公共聊天频道、说话和喊话，支持组合词、排除词和重复消息抑制。
- 将匹配结果显示在选定的聊天标签页，并可播放提示音。
- 关键词和设置按角色保存，可通过配置字符串备份、恢复或分享。导入会覆盖当前角色的配置。

### 游戏内使用

- `/mr` 打开主界面，显示聊天关键词列表。
- `/mrframe` 查看聊天窗口。
- 小地图按钮也可打开主界面，并可在设置中隐藏。
- 设置中可以调整提示音、通知频道、通知格式、静默模式，以及导入或导出配置。
- 静默模式默认关闭。开启后，进入五人地下城或团队副本时暂停聊天提醒，离开后恢复。不改变总开关，也不影响副本死亡提醒。

### 安装

从发布包安装时，将压缩包中的 `MessageRadar` 文件夹放到目标客户端的 `Interface/AddOns/`，确保 `MessageRadar.toc` 位于插件目录的第一层。更新时替换整个插件目录，避免旧文件残留。角色存档位于客户端的 `WTF/`，更新时可以保留。

从源码构建时，在仓库根目录运行：

```powershell
powershell -NoProfile -File scripts/build.ps1
```

把生成的 `dist/MessageRadar/` 按同样方式复制到 `Interface/AddOns/`。进入游戏后执行 `/reload`，再用 `/mr` 打开插件。

### 致谢

本插件基于 CChatNotifier 二次开发，感谢原作者和贡献者：

- coolmodi，CChatNotifier 原作者
- hokohuang，改进版开发者

当前版本仍包含副本死亡提醒，入口在设置中的「副本死亡提醒」。该功能会在后续版本移除。插件聚焦聊天信息的处理。

开发与测试说明见[技术说明](docs/tech-stack.md)和[路线图](docs/roadmap.md)。
