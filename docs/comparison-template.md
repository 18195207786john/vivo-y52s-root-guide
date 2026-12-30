# 理论方案 vs 真机实操差异对比记录

在真机连接并完成实操后，可按此表逐项核对“预设方案”与“实际情况”的差异。

## 1. 设备基础信息实测

| 检查项 | 预设预期（常见情况） | 真机实测值 | 是否有差异 / 影响 |
| :--- | :--- | :--- | :--- |
| 机型代号 (`ro.product.model`) | `V2057A`（天玑 720）或 `V2054A`（骁龙 480 t1） | *待实测* | 决定走 MTKClient 还是 9008 / fastbootd |
| 硬件平台 (`ro.board.platform`) | `mt6853` / `bengal` | *待实测* | 确认 BROM / EDL 驱动类型 |
| 内核版本 (`uname -r`) | `4.14.141+` | *待实测* | 决定 `vivo-4.x-kernel-autopatch` 补丁策略 |
| 分区模式 (`ro.build.ab_update`) | 单分区或 A/B 分区 | *待实测* | 决定刷 `boot` 还是 `boot_a` / `boot_b` |
| 系统版本 (`ro.build.version.release`) | Android 10 / 11 / 12 | *待实测* | 影响是否存在 `init_boot` 或新 SELinux 限制 |

## 2. 关键步骤实操对比

| 环节 | 预设方案做法 | 实际操作情况 | 差异原因与解决记录 |
| :--- | :--- | :--- | :--- |
| **读取原厂 boot** | 天玑版用 MTKClient BROM 模式读取 | *待实测* | 记录按键组合、驱动是否一次识别 |
| **Fastboot 权限** | 预期 vivo LK 阉割了 `fastboot flash` | *待实测* | 验证 `fastbootd` 是否可直接刷写 |
| **内核修补** | 使用 `vivo-4.x-kernel-autopatch` 默认修补 | *待实测* | 记录是否需要关闭 Mount Fix 或启用 `/syswxl` |
| **AVB 校验** | 可能需要刷入关闭校验的 `vbmeta` | *待实测* | 记录不刷 `vbmeta` 能否直接正常开机 |
| **Root 功能验证** | 官方 Magisk + 标准 `su` + 模块挂载 | *待实测* | 验证 `su`、Zygisk、LSPosed 等是否正常工作 |
