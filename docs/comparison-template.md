# 理论方案 vs 真机实操差异对比记录（V2057A）

在真机连接并完成实操后，可按此表逐项核对“预设方案”与“实际情况”的差异。

## 1. 设备基础信息实测

| 检查项 | 已知 / 预设预期 | 真机实测值 | 是否有差异 / 影响 |
| :--- | :--- | :--- | :--- |
| 机型代号 (`ro.product.model`) | `V2057A`（vivo Y52s 标准版） | **已确认：`V2057A`** | 锁定联发科方案（MTKClient BROM 模式） |
| 硬件平台 (`ro.board.platform`) | `mt6853`（天玑 720） | **MTK 芯片（已确认）** | 需安装 MTK USB 驱动 + WinFsp |
| 内核版本 (`uname -r`) | `4.14.141+` | *待真机 adb 确认* | 决定 `vivo-4.x-kernel-autopatch` 补丁策略 |
| 分区模式 (`ro.build.ab_update`) | 常见为单分区 `boot` | *待真机 adb 确认* | 决定刷 `boot` 还是 `boot_a` / `boot_b` |
| 系统版本 (`ro.build.version.release`) | Android 10 / 11 / 12 | *待真机 adb 确认* | 影响 SELinux 与挂载细节 |

## 2. 关键步骤实操对比

| 环节 | 预设方案做法 | 实际操作情况 | 差异原因与解决记录 |
| :--- | :--- | :--- | :--- |
| **读取原厂 boot** | MTKClient BROM 模式读取 `boot`、`vbmeta`、`nvram`、`nvdata` | *待实测* | 记录按键组合、驱动是否一次识别 |
| **Fastboot 权限** | 预期 vivo LK 阉割了 `fastboot flash` | *待实测* | 验证 `fastbootd` 是否可直接刷写 |
| **内核修补** | 使用 `vivo-4.x-kernel-autopatch` 默认修补 | *待实测* | 记录是否需要关闭 Mount Fix 或启用 `/syswxl` |
| **AVB 校验** | 可能需要刷入关闭校验的 `vbmeta` | *待实测* | 记录不刷 `vbmeta` 能否直接正常开机 |
| **Root 功能验证** | 官方 Magisk + 标准 `su` + 模块挂载 | *待实测* | 验证 `su`、Zygisk、LSPosed 等是否正常工作 |
