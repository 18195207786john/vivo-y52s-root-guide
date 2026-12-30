# vivo Y52s（V2057A / 天玑 720 MT6853）精确 Root 实施方案

> **适用前提**：设备型号 **`V2057A`**（联发科 MT6853 天玑 720），**Bootloader 已解锁**（开机可见 Orange State 提示）。

---

## 一、 战前快速确认（连接电脑后执行）

打开手机 **USB 调试**，连接电脑运行以下检查（或直接运行 `scripts/check-device.ps1` / `scripts/check-device.sh`）：

```bash
adb shell uname -r                        # 确认内核版本（通常为 4.14.141+）
adb shell getprop ro.build.ab_update      # 确认是否 A/B 分区：空/false 为单分区(boot)；true 为双槽位(boot_a/boot_b)
adb shell getprop ro.boot.slot_suffix     # 若为 A/B 分区，记录当前激活槽位（_a 或 _b）
```

> **说明**：vivo 在 LK 层阉割了普通 `fastboot flash`，因此本方案全程以 **MTKClient（BROM 模式）** 作为最稳妥的读写通道。

---

## 二、 工具准备清单（Windows 为例）

1. **联发科 USB / VCOM 驱动**（安装后建议重启一次电脑，确保 BROM 端口稳定识别）。
2. **Python 3** + **[WinFsp](https://winfsp.dev/)**（MTKClient 依赖）。
3. **[MTKClient](https://github.com/bmax121/mtkclient)**（解压后在目录运行 `pip3 install -r requirements.txt`）。
4. **[4accccc/vivo-4.x-kernel-autopatch](https://github.com/4accccc/vivo-4.x-kernel-autopatch/)**（用于解除 vivo 4.x 内核的 `su` 与挂载限制）。
5. **官方最新版 [Magisk](https://github.com/topjohnwu/Magisk/releases)**（或 Magisk Alpha）APK。

---

## 三、 精确实施步骤

### 第 1 步：进入 BROM 模式并备份原厂分区

1. 打开 MTKClient（图形界面运行 `mtk_gui.bat`，或使用下方命令行）。
2. 手机**完全关机**，按住 **`音量减 + 电源键`**（若无法识别可尝试 **`音量加 + 音量减 + 电源键`**）同时插入 USB 数据线，待电脑识别到 BROM 端口后松手。
3. **备份原厂镜像（强烈建议完整备份以下分区）**：
   - 图形界面：在「Read partition(s)」页面勾选 `boot`（若为 A/B 则勾选当前槽位 `boot_a`/`boot_b`）、`vbmeta`、`nvram`、`nvdata` 读取保存。
   - 命令行参考（单分区示例）：
     ```bash
     python mtk r boot,vbmeta,nvram,nvdata boot.img,vbmeta.img,nvram.bin,nvdata.bin
     ```
   - ⚠️ 将备份好的 `boot.img` 复制一份到安全目录留作救砖底包，**切勿直接修改原件**。

---

### 第 2 步：解除 vivo 4.x 内核限制（必做）

1. 新建一个**独立的空临时文件夹**（例如 `D:\vivo_patch\`）。
   - ⚠️ **重要**：`vivo-4.x-kernel-autopatch` 运行结束时会自动清理当前目录下的文件，**绝对不要**放在桌面、下载目录或含重要文件的目录运行！
2. 将 `vivo-4.x-kernel-autopatch` 工具和**原厂 `boot.img` 的副本**放入该空目录。
3. 运行工具修补 `boot.img`，生成解除 `su` 拦截和挂载限制后的 `boot.img`。
   - *避坑提示*：如果后续刷入开机卡死，回到这一步重跑工具并**取消勾选 Mount Fix**（或改选 `/system -> /syswxl` 选项）。

---

### 第 3 步：用官方 Magisk 修补 `boot.img`

1. 将第 2 步生成的 `boot.img` 传到手机内部存储（如 `Download/` 目录）。
2. 在手机安装并打开官方最新版 **Magisk**（或 Magisk Alpha）。
3. 点击 **「安装」** → **「选择并修补一个文件」** → 选中刚传入的 `boot.img`。
4. 等待修补完成，在手机 `Download/` 目录得到 `magisk_patched-xxxxx.img`。

---

### 第 4 步：通过 MTKClient 刷回修补后的镜像

1. 将 `magisk_patched-xxxxx.img` 传回电脑的 MTKClient 目录。
   - *提示*：部分版本 `mtk_gui.bat` 选择写入文件时默认过滤 `.bin`，如看不到 `.img` 文件，直接将其重命名为 `boot_patched.bin` 即可。
2. 手机再次**完全关机**，按住组合键插线进入 **BROM 模式**。
3. 写入 `boot` 分区：
   - 图形界面：在「Write partition(s)」页面找到 `boot`（或当前激活槽位 `boot_a`/`boot_b`），选择 `boot_patched.bin` 并执行写入。
   - 命令行参考（单分区示例）：
     ```bash
     python mtk w boot boot_patched.bin
     ```
4. 拔线长按电源键开机。

---

### 第 5 步：开机验证与 AVB 处理

1. **正常开机后**：
   - 打开 Magisk App，确认「当前版本」已正确显示版本号（不再是「无」）。
   - 电脑执行 `adb shell su`，手机端弹出 Root 授权弹窗，授权后终端变为 `#` 即告成功。
2. **若卡在开机界面或提示校验失败**：
   - 先尝试通过 BROM 刷入关闭 AVB 校验的空 `vbmeta`（或先进入 `fastbootd` 执行 `fastboot --disable-verity --disable-verification flash vbmeta vbmeta.img`）。
   - 若依然无法启动，直接用 MTKClient 刷回第 1 步备份的原厂 `boot.img` 即可秒恢复：
     ```bash
     python mtk w boot boot.img
     ```

---

## 四、 实操后注意事项

- **禁止直接 OTA 更新**：Root 后收到系统更新切勿直接点击下载安装，以免覆盖分区导致掉 Root 或变砖。
- **模块兼容性**：已解除内核 `su` 与挂载限制后，Zygisk、LSPosed 等主流模块均可正常使用；如个别模块仍提示挂载异常，优先排查内核修补工具的 `/syswxl` 选项。
