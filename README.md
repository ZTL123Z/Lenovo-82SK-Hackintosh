# 联想 82SK 黑苹果 EFI · Iris Xe 适配与使用教程

本分支（`efi-local`）保存本机实机用过的两套 OpenCore EFI，供同机型参考与回退对照。仓库根目录的源码、补丁和诊断工具见文末[附录](#附录源码基线与排错)。

> 适用机型：**联想小新 Pro 16 IAH7（82SK）**。即使同为 82SK，屏幕、网卡、触控板也可能不同，套用前请先核对下方硬件清单。
> 本分支 EFI 的 `config.plist` 已脱敏：`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM` 均为占位值，**复用前必须填入你自己的有效 SMBIOS**。

## 一、适配硬件与环境

| 项目 | 本机配置 |
|---|---|
| 机型 | 联想小新 Pro 16 IAH7（82SK） |
| CPU | i9-12900H（6 性能核 + 8 能效核，20 线程） |
| 核显 | Intel Iris Xe，PCI ID `8086:46A6` |
| 内屏 | 2560 × 1600 eDP |
| 无线/蓝牙 | Intel AX211（ForbiddenItlwm + AirportItlwm） |
| 系统 | macOS Sequoia 15.8.5（24H350） |
| 引导 | OpenCore 1.0.x（OpenRuntime 与 1.0.8 逐字节一致） |
| SMBIOS | `MacBookPro16,2`（已脱敏） |

## 二、EFI 目录与版本清单

| 路径 | 说明 | 关键版本 |
|---|---|---|
| `EFI/baseline/` | 接入集显补丁前、可正常进系统的留底 | WhateverXe 0.9.0、Lilu 1.7.3、AMFIPass 1.4.1，无 AMFIAnchor |
| `EFI/graphics/` | 已打集显补丁后、当前在用的配置 | WhateverXe **0.8.7**（82sk 补丁版）、AMFIAnchor 0.1.2、AMFIAnchorInjector 1.0.0、Lilu 1.7.3、AMFIPass 1.4.1 |

### 图形栈（graphics 套）

| 组件 | 版本 |
|---|---|
| WhateverXe | 0.8.7（82sk 补丁版） |
| AMFIAnchor / AMFIAnchorInjector | 0.1.2 / 1.0.0 |
| AMFIPass | 1.4.1 |
| Lilu | 1.7.3 |
| WhateverXe-Graphics | 0.4.6（Common + Sequoia 子包，装到 `/Library/Extensions` 与 `/Library/GPUBundles`） |
| AppleIntelTGLCompat / Framebuffer / Graphics | 0.8.1 / 16.0.0 / 16.0.0 |

### 外设与辅助 kext

| 组件 | 版本 |
|---|---|
| VirtualSMC（Battery/Processor/SuperIO/LightSensor） | 1.3.9 |
| AppleALC（layout-id 100） | 1.9.9 |
| CpuTopologyRebuild | 2.0.2 |
| ForbiddenItlwm / AirportItlwm | 0.8.0 / 2.3.0 |
| IntelBluetoothFirmware / IntelBTPatcher / BlueToolFixup | 2.5.4 / 2.5.4 / 2.7.3 |
| NVMeFix / RestrictEvents | 1.1.4 / 1.1.7 |
| USBToolBox / UTBDefault | 1.2.0 / 1.0 |
| VoodooPS2Controller / VoodooI2C | 2.3.8 / 2.9.1 |
| YogaSMC / BrightnessKeys / BTLEAdvFixup | 1.5.3 / 1.0.4 / 0.9.15 |
| XHCI-unsupported | 0.9.2 |

### 补丁版启动参数（追加在原有 boot-args 之后）

```
-wex-tgl-s0-csb-resync -wex-d13-s0ix-wells -wex-tgl-nomc -wex-tgl-gpurec -wex-tgl-stampfix -wex-tgl-gpgpu-cmd -wex-tgl-constalt -wex-tgl-ctxcache
```

SIP：`csr-active-config = 03080000`。

## 三、使用教程

### 1. 开始前准备

- 准备一块可启动本机的备用引导（U 盘或外置盘），保留原系统与原 EFI 备份；
- 先不要抹盘，首次测试建议在测试盘/外置盘上验证；
- 确认你的 CPU、核显 PCI ID、网卡与上表一致，不同机型不要直接套用。

### 2. 写入 EFI

1. 从本分支下载 `EFI/graphics/`（当前在用套）或 `EFI/baseline/`（回退基线）；
2. 挂载目标盘 ESP（macOS 下：`sudo diskutil mount <ESP 分区>`）；
3. 把整套 `OC` 与 `BOOT` 目录放入 ESP 的 `EFI/` 下，**不要覆盖目标盘上已有的 Windows / 其它系统引导**；
4. 覆盖前先备份目标盘原 EFI。

### 3. 填入你自己的 SMBIOS（必做）

打开 `EFI/graphics/OC/config.plist` → `PlatformInfo.Generic`，把脱敏占位替换为你自己生成的有效信息：

- `SystemProductName`：`MacBookPro16,2`（可沿用）；
- `SystemSerialNumber`、`SystemUUID`、`MLB`、`ROM`：用 `MacSerial` 等工具按你机器生成，**切勿沿用仓库里的占位值**。

### 4. 安装配套图形包

EFI 不含苹果图形驱动 bundle。确认 AMFIAnchor 锚点注册成功后，再按上游说明安装 `WhateverXe-Graphics 0.4.6`（Common + Sequoia 子包），由安装脚本重建辅助内核缓存。

> 图形包不在本仓库分发；未装锚点前先不要装图形包，避免 AMFI 拦截导致黑屏或无法进系统。

### 5. 启动与验证

1. 重启，从写入 EFI 的 ESP 引导，OC 选择器（`ShowPicker`）选择 macOS；
2. 进系统后核对驱动加载：

```sh
kmutil showloaded --list-only | grep -iE 'TGL|WhateverXe|AMFIAnchor'
ioreg -r -c AMFIAnchor -l | grep -E 'InstallStatus|LoadedAnchors'
```

预期：`AMFIAnchor InstallStatus=1`，`LoadedAnchors` 含 `b00t0x`；WhateverXe 0.8.7、TGL Framebuffer/Graphics 已加载。

3. 运行项目诊断工具复测图形栈（见 [diagnostics](diagnostics/README.md)）。本机 15.8.5（24H350）实测结果：

- Metal 2 可用，动态显存 1536 MB；
- 计算 3 组各 1024 值全部 PASS；
- 绘制 8 帧 × 40960 像素，错误像素 0；
- 队列 32 对拷贝、4 在途、32 MiB 逐字节一致；
- 14 个 TGL 就绪字段全 `YES`，无资源 Fault。

### 6. 回退

- 若引导黑屏或无法进系统，用备用引导启动，再用备份还原目标盘 EFI；
- 需要对照两套配置时，`EFI/baseline/` 是打补丁前的可进系统留底。

## 四、本机实测结果（15.8.5 / 24H350）

| 范围 | 结果 | 仍需确认 |
|---|---|---|
| 15.8.5（24H350）实机 | WhateverXe 0.8.7 + Graphics 0.4.6 + AMFIAnchor 0.1.2 加载正常；Metal 2，显存 1536 MB；计算/绘制/队列均通过；14 个 TGL 就绪字段全 YES | 开盖/合盖唤醒、长期睡眠与续航待继续观察；内屏原生 2560×1600 档位待确认 |

> 内屏当前以 1600×1000 @ 120 Hz 缩放模式运行，原生档位可在「系统设置 → 显示器」调整。

## 五、反馈

在 [Issues](https://github.com/mjia948-boop/Lenovo-82SK-Hackintosh/issues) 提供机型、CPU、核显 PCI ID、系统构建号、实际加载版本、供电变化顺序、是否能拖动窗口，以及能复现的最短步骤。附上已脱敏的错误摘要和诊断输出即可。请勿上传完整 EFI、整份系统报告、序列号、主板识别码、账号、网络地址或原始崩溃转储。

## 附录：源码基线与排错

本分支同时保留上游源码、82sk 补丁、CPU 调频插件和诊断工具，用于复现构建与排错：

| 目录 | 内容 |
|---|---|
| [graphics/](graphics/README.md) | WhateverXe 0.8.7 补丁源码、构建与回退说明 |
| [cpu/](cpu/README.md) | 逐核调频插件（ADLHWPScale） |
| [diagnostics/](diagnostics/README.md) | Metal 计算/绘制/队列/节奏诊断工具 |
| [docs/cases.md](docs/cases.md) | 实机故障案例与两次合盖复测记录 |
| [docs/peripherals.md](docs/peripherals.md) | 触控板、键盘、USB、声音、Wi-Fi、蓝牙排错 |

历史基线记录：15.8.3（24H241）为上游作者实测版本；Tahoe 26.7.4（25G429）只做了离线适配，尚未在本机启动。上游也将部分内屏和睡眠路径标为实验性，见 [WhateverXe 0.8.7 兼容范围](https://github.com/b00t0x/WhateverXe/blob/0.8.7/README.md#compatibility)。

## 许可与来源

本仓库新增代码与文档使用 [BSD-3-Clause](LICENSE)。核显修改基于 [WhateverXe](https://github.com/b00t0x/WhateverXe)，保留 [上游许可](graphics/LICENSE.WhateverXe.txt)、[Lilu 许可](graphics/LICENSE.Lilu.txt) 和 [AppleALC 许可](graphics/LICENSE.AppleALC.txt)。CPU 目录保留 [Lilu 声明](cpu/LICENSE.Lilu)。系统组件、外部驱动和工具遵循各自的许可，按各节给出的项目主页获取。
