# EFI 目录

本目录保存本机实机用过的两套 OpenCore EFI。完整硬件清单、kext 版本表、启动参数、使用教程与实测结果见仓库根目录 [README.md](../README.md)，本页只说明两套配置的区别与目录内注意事项。

## 两套配置

| 路径 | 用途 | 关键区别 |
|---|---|---|
| [`baseline/`](baseline/) | 接入集显补丁前、可正常进系统的留底 | WhateverXe 0.9.0、Lilu 1.7.3、AMFIPass 1.4.1，无 AMFIAnchor；用于回退对照 |
| [`graphics/`](graphics/) | 已打集显补丁后、当前在用的配置 | WhateverXe **0.8.7**（82sk 补丁版）、AMFIAnchor 0.1.2、AMFIAnchorInjector 1.0.0、Lilu 1.7.3、AMFIPass 1.4.1 |

## 目录内注意事项

- `config.plist` 已脱敏：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 为占位值；复用到自己机器前，必须在 `PlatformInfo.Generic` 填入你自己的有效 SMBIOS 与 ROM（见根 README「使用教程 → 自填 SMBIOS」）。
- `*.kext/`、`*.efi`、`config.plist`、`*.bundle` 被根目录 `.gitignore` 忽略，本分支通过 `git add -f` 显式纳入。
- 整盘覆盖到目标 ESP 前先备份原 EFI，并确认目标机型与根 README 硬件清单一致（同 82SK 的屏幕、网卡、触控板可能不同）。
- 图形包 `WhateverXe-Graphics 0.4.6` 不随 EFI 分发，需在 AMFIAnchor 锚点注册成功后按上游说明单独安装。
- 本目录不含系统安装器、整份系统报告、序列号、主板识别码、账号、网络地址或原始崩溃转储。
