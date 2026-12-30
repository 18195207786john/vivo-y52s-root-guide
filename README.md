# vivo Y52s（已解锁 Bootloader）实用 Root 方案与实操记录

本仓库用于保存针对 **vivo Y52s**（已解锁 Bootloader）的实用 Root 方案、真机信息采集脚本，以及后续连接真机实操时的**方案对比与差异记录**。

## 目录结构

- [`docs/root-plan.md`](docs/root-plan.md)：完整、可逆的 Root 实施步骤（备份 → 解除 vivo 4.x 内核限制 → 官方 Magisk 修补 → 刷入与救砖）。
- [`docs/comparison-template.md`](docs/comparison-template.md)：理论方案与真机实操的差异对比表（待真机连接后逐项记录）。
- [`scripts/check-device.sh`](scripts/check-device.sh)：Linux / macOS / Git Bash 下通过 ADB 采集设备信息的只读脚本。
- [`scripts/check-device.ps1`](scripts/check-device.ps1)：Windows PowerShell 下通过 ADB 采集设备信息的只读脚本。

## 核心结论速览

1. **先分清版本**：
   - **vivo Y52s 标准版（`V2057A`）**：联发科天玑 720（MT6853），Linux 4.14.x 内核。
   - **vivo Y52s t1 版（`V2054A`）**：高通骁龙 480（SM4350），Android 11 / OriginOS 1.0。
2. **vivo 两大核心坑点**：
   - **Fastboot 阉割**：即便已解 BL 锁（开机有 Orange State 提示），普通 `fastboot flash boot` 也常被拦截；天玑版最稳妥的通道是 **MTKClient（BROM 模式）**。
   - **4.x 内核 `su` 与挂载限制**：直接刷官方 Magisk 会导致 `su` 报 `Operation not permitted` 或模块无法挂载。需先用 [`4accccc/vivo-4.x-kernel-autopatch`](https://github.com/4accccc/vivo-4.x-kernel-autopatch/) 解除内核限制，再用**官方最新版 Magisk / Magisk Alpha** 修补（不再推荐使用已停更的 `suu` 版面具）。

## 回去后实操流程

1. 打开手机 **USB 调试** 并连接电脑。
2. 运行 `scripts/check-device.ps1`（Windows）或 `scripts/check-device.sh`（Linux/macOS）。
3. 将输出结果发给助手，即可根据你的**真实机型、内核版本与分区槽位**，对比并微调具体刷写命令，在 [`docs/comparison-template.md`](docs/comparison-template.md) 中记录实操差异。
