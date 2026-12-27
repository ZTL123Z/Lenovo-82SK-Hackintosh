# 本地 EFI 存档（efi-local 分支，不合并）

> 本分支仅供个人实机 EFI 存档与回退对照，**不向上游 main 合并**。
> 按上游反馈规范，以下信息已从 config.plist 中脱敏：SystemSerialNumber、MLB、SystemUUID、ROM。
> 复用到自己机器前，需在 PlatformInfo.Generic 填入你自己的有效 SMBIOS 与 ROM。

## 目录

| 路径 | 说明 | 关键版本 |
|---|---|---|
| `baseline/` | 接入集显补丁前、可正常进系统的外置盘 EFI 留底 | WhateverXe 0.9.0、Lilu 1.7.3、AMFIPass 1.4.1，无 AMFIAnchor |
| `graphics/` | 已打集显补丁后、当前在用的外置盘 EFI | WhateverXe **0.8.7**（82sk 补丁版）、AMFIAnchor 0.1.2、AMFIAnchorInjector 1.0.0、Lilu 1.7.3、AMFIPass 1.4.1 |

## 实机基线（仅供排障对照，勿外传）

- 机型：Lenovo 82SK（i9-12900H）
- 核显：Intel Iris Xe，PCI ID `8086:46A6`
- 系统：macOS 15.8.5（24H350），OpenCore 1.0.x
- 补丁版 boot-args 追加：`-wex-tgl-s0-csb-resync -wex-d13-s0ix-wells -wex-tgl-nomc -wex-tgl-gpurec -wex-tgl-stampfix -wex-tgl-gpgpu-cmd -wex-tgl-constalt -wex-tgl-ctxcache`
- SIP：`csr-active-config = 03080000`

## 注意

- `*.kext/`、`*.efi`、`config.plist`、`*.bundle` 被根目录 `.gitignore` 忽略，本分支通过 `git add -f` 显式纳入。
- 外置盘 EFI 可直接整盘覆盖使用；覆盖前先备份目标盘原 EFI。
