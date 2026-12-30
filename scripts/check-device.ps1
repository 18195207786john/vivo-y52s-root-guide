Write-Host "=== vivo Y52s 只读设备信息采集 ===" -ForegroundColor Cyan
adb wait-for-device

$props = @(
    @{ Name = "1. 型号 (Model)";        Cmd = "getprop ro.product.model" },
    @{ Name = "2. 代号 (Device)";       Cmd = "getprop ro.product.device" },
    @{ Name = "3. 硬件平台 (Platform)"; Cmd = "getprop ro.board.platform" },
    @{ Name = "4. 安卓版本 (Android)";  Cmd = "getprop ro.build.version.release" },
    @{ Name = "5. 系统版本 (Display)";  Cmd = "getprop ro.build.display.id" },
    @{ Name = "6. 内核版本 (Kernel)";   Cmd = "uname -r" },
    @{ Name = "7. A/B 分区 (AB)";       Cmd = "getprop ro.build.ab_update" },
    @{ Name = "8. 当前槽位 (Slot)";     Cmd = "getprop ro.boot.slot_suffix" },
    @{ Name = "9. 解锁状态 (Flash)";    Cmd = "getprop ro.boot.flash.locked" },
    @{ Name = "10. 验证启动 (VB)";      Cmd = "getprop ro.boot.verifiedbootstate" }
)

foreach ($item in $props) {
    $val = (adb shell $item.Cmd) -replace "`r|`n", ""
    Write-Host "$($item.Name): $val"
}

Write-Host "=== 采集完成 ===" -ForegroundColor Cyan
