#!/bin/zsh -f
# 只读核对睡眠/待机相关状态与持有的外设断言，不挂载引导、不写 NVRAM、不改电源策略。
# 用法: zsh diagnostics/sleep_check.zsh
set -eu
set -o pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
cd "${0:A:h}"

print "macOS $(sw_vers -productVersion) ($(sw_vers -buildVersion)) / Darwin $(uname -r)"

print "\n== 供电与电量 =="
pmset -g batt | head -n 1

print "\n== 当前电源策略(AC / Battery) =="
pmset -g custom | awk '
/^Battery Power:/ {mode="电池"; next}
/^AC Power:/ {mode="电源"; next}
/^ *standby |^ *hibernatemode |^ *sleep |^ *displaysleep |^ *standbydelayhigh |^ *standbydelaylow |^ *highstandbythreshold |^ *tcpkeepalive |^ *proximitywake |^ *womp |^ *powernap |^ *disksleep / {
  printf "%-8s %-22s %s\n", mode, $1, $2
}
'

print "\n== 持有的系统电源断言 =="
pmset -g assertions | sed -n '/Assertion status system-wide:/,/Idle sleep preventers/p'

print "\n== 内核持有的 USB / 设备断言(睡眠漏电线索) =="
pmset -g assertions | sed -n '/Kernel Assertions/,$p'

print "\n== 与睡眠相关的已加载扩展 =="
kmutil showloaded --list-only 2>/dev/null |
  awk '/(S0ixStandby|DeepIdle|Itlwm|IntelBluetoothFirmware|BlueToolFixup|VoodooPS2|WhateverXe|AppleIntelTGL[A-Za-z]*) \(/{
    for(i=1;i<=NF;i++) if($i~/^\(/) {print $(i-1),$i; break}
  }'

print "\n提示: 合盖前后各跑一次本脚本，对照上面的断言与策略。后台唤醒记录用"
print "  pmset -g log | grep -E 'Entering Sleep|DarkWake|Wake from|Wake reason|Standby|Hibernate' | tail -n 20"
print "反馈时先删去个人信息、设备序列号、网络名称和地址。"
