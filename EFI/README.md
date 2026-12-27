# 实机 EFI 存档（efi-local 分支）

> 本分支保存本机实机用过的两套 OpenCore EFI，供回退对照与同机型参考；**不向上游 main 合并**。
> 按上游反馈规范，`config.plist` 中以下信息已脱敏：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM`。
> 复用到自己机器前，必须在 `PlatformInfo.Generic` 填入你自己的有效 SMBIOS 与 ROM，切勿直接沿用占位值。

## 目录

| 路径 | 说明 | 关键版本 |
|---|---|---|
| `baseline/` | 接入集显补丁前、可正常进系统的外置盘 EFI 留底 | WhateverXe 0.9.0、Lilu 1.7.3、AMFIPass 1.4.1，无 AMFIAnchor |
| `graphics/` | 已打集显补丁后、当前在用的外置盘 EFI | WhateverXe **0.8.7**（82sk 补丁版）、AMFIAnchor 0.1.2、AMFIAnchorInjector 1.0.0、Lilu 1.7.3、AMFIPass 1.4.1 |

## 实机基线

- 机型：Lenovo 小新 Pro 16 IAH7（82SK），i9-12900H（6P + 8E，20 线程）
- 核显：Intel Iris Xe，PCI ID `8086:46A6`，内屏 2560×1600 eDP
- 无线/蓝牙：Intel AX211（ForbiddenItlwm 0.8.0 + AirportItlwm 2.3.0），IntelBluetoothFirmware 2.5.4 + IntelBTPatcher 2.5.4 + BlueToolFixup 2.7.3
- 系统：macOS Sequoia 15.8.5（24H350），OpenCore 1.0.x（OpenRuntime 与 1.0.8 逐字节一致）
- SMBIOS：`MacBookPro16,2`（已脱敏，见上）
- SIP：`csr-active-config = 03080000`

### 图形栈（graphics 套）

| 组件 | 版本 |
|---|---|
| WhateverXe | 0.8.7（82sk 补丁版） |
| AMFIAnchor | 0.1.2 |
| AMFIAnchorInjector | 1.0.0 |
| AMFIPass | 1.4.1 |
| Lilu | 1.7.3 |
| WhateverXe-Graphics | 0.4.6（Common + Sequoia 子包，装到 `/Library/Extensions` 与 `/Library/GPUBundles`） |
| AppleIntelTGLCompat / Framebuffer / Graphics | 0.8.1 / 16.0.0 / 16.0.0 |

### 外设与辅助 kext

| 组件 | 版本 |
|---|---|
| VirtualSMC（含 Battery/Processor/SuperIO/LightSensor） | 1.3.9 |
| AppleALC（layout-id 100） | 1.9.9 |
| CpuTopologyRebuild | 2.0.2 |
| NVMeFix | 1.1.4 |
| RestrictEvents | 1.1.7 |
| USBToolBox / UTBDefault | 1.2.0 / 1.0 |
| VoodooPS2Controller | 2.3.8 |
| VoodooI2C / VoodooI2CHID | 2.9.1 / 1.0 |
| YogaSMC | 1.5.3 |
| BrightnessKeys / BTLEAdvFixup | 1.0.4 / 0.9.15 |
| XHCI-unsupported | 0.9.2 |

### 补丁版启动参数（追加在原有 boot-args 之后）

```
-wex-tgl-s0-csb-resync -wex-d13-s0ix-wells -wex-tgl-nomc -wex-tgl-gpurec -wex-tgl-stampfix -wex-tgl-gpgpu-cmd -wex-tgl-constalt -wex-tgl-ctxcache
```

## 实测结果（15.8.5 / 24H350）

- AMFIAnchor：`InstallStatus=1`，`LoadedAnchors` 含 `b00t0x`；
- Metal：默认设备可用，`Metal 2`，动态显存 1536 MB；
- 计算：3 组各 1024 值全部 PASS；
- 绘制：8 帧 × 40960 像素，错误像素 0；
- 队列：32 对拷贝、4 在途、32 MiB 逐字节一致；
- 14 个 TGL 补丁就绪字段全部 `YES`，无资源 Fault、无异常计数。

> 内屏当前以 1600×1000 @ 120 Hz 缩放模式运行；原生 2560×1600 档位可在「系统设置 → 显示器」调整。开盖/合盖唤醒、长期睡眠与续航仍需在实机上继续观察。

## 注意事项

- `*.kext/`、`*.efi`、`config.plist`、`*.bundle` 被根目录 `.gitignore` 忽略，本分支通过 `git add -f` 显式纳入。
- 外置盘 EFI 可整盘覆盖使用；覆盖前先备份目标盘原 EFI，并确认目标机型与本表硬件一致（同 82SK 的屏幕、网卡、触控板可能不同）。
- 图形包 `WhateverXe-Graphics-0.4.6.pkg` 不随 EFI 仓库分发，需在 AMFIAnchor 锚点注册成功后，按上游说明单独安装。
- 本存档不含系统安装器、整份系统报告、序列号、主板识别码、账号、网络地址或原始崩溃转储。
