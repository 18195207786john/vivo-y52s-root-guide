# vivo Y52s（已解锁 Bootloader）完整 Root 实施指南

## 一、 前置确认

在操作前，请先确认手机以下信息（可通过仓库中的 `scripts/check-device.ps1` 或 `scripts/check-device.sh` 一键获取）：

```bash
adb shell getprop ro.product.model        # 型号：V2057A (天玑720) 或 V2054A (骁龙480 t1版)
adb shell uname -r                        # 内核版本（常见为 4.14.141+）
adb shell getprop ro.build.ab_update      # true 表示 A/B 分区（boot_a/boot_b），空/false 表示单分区（boot）
```

---

## 二、 推荐方案：内核去限制 + 官方 Magisk（最稳妥、可逆）

> **流程总览**：备份原厂分区 → 解除 vivo 4.x 内核限制 → 官方 Magisk 修补 `boot.img` → 刷回 `boot` 分区。

### 第 1 步：提取并备份原厂 `boot` 镜像

- **天玑 720 版（`V2057A`，最常见）**：
  1. 电脑安装联发科（MTK）USB 驱动、Python 3，以及 **[MTKClient](https://github.com/bmax121/mtkclient)**（Windows 需安装 WinFsp 并运行 `pip3 install -r requirements.txt`）。
  2. 打开 `mtk_gui.bat`。
  3. 手机**完全关机**，按住 `音量减 + 电源键`（部分系统需 `音量加 + 音量减 + 电源键`）同时插线进入 **BROM 模式**，识别到端口后松手。
  4. 在读取分区页面备份：
     - **`boot`**（若为 A/B 分区，备份当前激活槽位如 `boot_a`）
     - **`vbmeta`**、**`nvram`**、**`nvdata`**（强烈建议一并备份作为救砖底包）

- **骁龙 480 t1 版（`V2054A`）**：
  - 优先测试 `adb reboot fastboot` 能否进入 **`fastbootd`** 模式并读写分区；若被拦截，则需通过高通 9008（EDL）或对应官方线刷包提取 `boot.img`。

---

### 第 2 步：解除 vivo 4.x 内核 `su` 与挂载限制

1. 下载开源工具：**[4accccc/vivo-4.x-kernel-autopatch](https://github.com/4accccc/vivo-4.x-kernel-autopatch/)**（Releases 页面）。
2. ⚠️ **安全注意**：该工具运行后会自动清理当前目录的临时文件！请务必新建一个**独立的空目录**（例如 `D:\vivo_patch\`），只放入该工具和**原厂 `boot.img` 副本**。
3. 运行工具对 `boot.img` 进行自动解包、内核修补和重打包，得到解除限制后的 `boot.img`。
   - *说明：若后续刷入出现无限重启（Bootloop），可重新修补并取消勾选 Mount Fix，或尝试 `/system -> /syswxl` 选项。*

---

### 第 3 步：使用官方 Magisk 修补 `boot.img`

1. 将第 2 步生成的 `boot.img` 传入手机内部存储。
2. 在手机上安装最新版官方 **[Magisk](https://github.com/topjohnwu/Magisk/releases)**（或 Magisk Alpha）。
3. 打开 Magisk App → 点击 **「安装」** → **「选择并修补一个文件」** → 选中刚才传入的 `boot.img`，生成 `Download/magisk_patched-xxxxx.img`。

---

### 第 4 步：刷回修补后的镜像并验证

1. 将 `magisk_patched-xxxxx.img` 传回电脑。
2. **写入分区**：
   - **天玑版（MTKClient）**：将文件名后缀改为 `.bin`（如 `boot_patched.bin`），关机进 BROM 模式，在 MTKClient 的「写入分区（Write）」中选择 `boot`（或当前激活槽位 `boot_a`/`boot_b`），写入后重启。
   - **若使用 `fastbootd`**：
     ```bash
     adb reboot fastboot
     fastboot flash boot magisk_patched-xxxxx.img
     fastboot reboot
     ```
3. **验证 Root**：开机后打开 Magisk App 确认「当前版本」已显示版本号，并在电脑执行 `adb shell su` 检查是否能正常弹出授权框并获得 `#` 权限。

---

## 三、 备选方案说明

- **APatch（KernelPatch）**：部分 `4.14.141+` 设备可成功，但 Y52s 原厂 `boot.img` 体积较大，直接修补常报错，需先用 `magiskboot unpack` 拆解处理，复杂度高于上述方案。
- **Magisk SUU 版**：已停止维护，且大量常规 Root 工具无法识别 `suu` 命令，不建议采用。

---

## 四、 救砖与注意事项

1. **开机卡屏 / 无限重启**：关机进入 BROM 模式，用 MTKClient 直接刷回第 1 步备份的**原厂 `boot` 镜像**即可恢复。
2. **AVB 校验失败**：如开机提示镜像校验异常，可通过 MTKClient 或 `fastbootd` 刷入关闭校验的 `vbmeta`（`fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`）。
3. **系统 OTA 更新**：Root 后切勿直接安装系统 OTA 升级包，以免掉 Root 或变砖。
