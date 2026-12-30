#!/usr/bin/env bash
set -euo pipefail

echo "=== vivo Y52s 只读设备信息采集 ==="
adb wait-for-device

echo "1. 型号 (Model):        $(adb shell getprop ro.product.model | tr -d '\r')"
echo "2. 代号 (Device):       $(adb shell getprop ro.product.device | tr -d '\r')"
echo "3. 硬件平台 (Platform): $(adb shell getprop ro.board.platform | tr -d '\r')"
echo "4. 安卓版本 (Android):  $(adb shell getprop ro.build.version.release | tr -d '\r')"
echo "5. 系统版本 (Display):  $(adb shell getprop ro.build.display.id | tr -d '\r')"
echo "6. 内核版本 (Kernel):   $(adb shell uname -r | tr -d '\r')"
echo "7. A/B 分区 (AB):       $(adb shell getprop ro.build.ab_update | tr -d '\r')"
echo "8. 当前槽位 (Slot):     $(adb shell getprop ro.boot.slot_suffix | tr -d '\r')"
echo "9. 解锁状态 (Flash):    $(adb shell getprop ro.boot.flash.locked | tr -d '\r')"
echo "10. 验证启动 (VB):      $(adb shell getprop ro.boot.verifiedbootstate | tr -d '\r')"
echo "=== 采集完成 ==="
