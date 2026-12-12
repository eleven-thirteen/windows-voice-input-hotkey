#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ============================================================
;  一键语音输入（全局，任何输入框都能用）
;  短按 CapsLock 一次  -> 开始说话（面板常驻，不会自动消失）
;  再短按一次          -> 停止录音（面板继续留着）
;  长按 CapsLock       -> 原来的“大小写锁定”
;  备用键：F9
; ============================================================

A_IconTip := "语音输入：短按 CapsLock 开始/停止（长按=大写锁定）"

global capsDownTick := 0
global lastToggleTick := 0

; 清掉上一版残留的“自动关闭”信号文件
try FileDelete A_Temp . "\dictation_stop.flag"
try FileDelete A_Temp . "\dictation_session.txt"
try FileDelete A_Temp . "\dictation_last_close.txt"

; ---------- 主键：CapsLock 短按开始/停止，长按大小写 ----------
*CapsLock::{
    global capsDownTick
    capsDownTick := A_TickCount
}

*CapsLock Up::{
    global capsDownTick
    if (capsDownTick && (A_TickCount - capsDownTick) < 350)
        Dictate()
    else
        ToggleCaps()
    capsDownTick := 0
}

; ---------- 备键 ----------
F9::Dictate()

; ---------- 动作：Win+H 本身就是“开/停”开关 ----------
Dictate() {
    global lastToggleTick
    ; 700ms 内连按忽略，避免系统还没反应过来就被切回去
    if (A_TickCount - lastToggleTick < 700)
        return
    lastToggleTick := A_TickCount
    Send "#h"
}

ToggleCaps() {
    if GetKeyState("CapsLock", "T")
        SetCapsLockState "AlwaysOff"
    else
        SetCapsLockState "AlwaysOn"
}
