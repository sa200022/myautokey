; AutoHotkey v2
#Requires AutoHotkey v2.0
#SingleInstance Force

; === Load Config and Tasks ===
#Include M1.ahk
#Include M2.ahk

; === Global State Variables ===
global STATE_Running := false
global STATE_ColorRunning := false

; ========================================
; Hotkey Definitions
; ========================================

; F1 - Show target window info
F1:: {
    Task_GetWindowInfo(CFG_TargetWindow)
}

; F2 - Pick minimap color/box
F2:: {
    Task_PickColorAndBox(CFG_TargetWindow, "Map")
}

; F3 - Pick main area color/box
F3:: {
    Task_PickColorAndBox(CFG_TargetWindow, "Main")
}

; F4 - Color scan loop (requires both matches; press F10 to stop)
F4:: {
    Task_ColorLoop()
}

; F9 - Start main task
F9:: {
    Task_MainLoop()
}

; F10 - Emergency stop
F10:: {
    global STATE_Running
    global STATE_ColorRunning
    STATE_Running := false
    STATE_ColorRunning := false
}

; F11 - Reload script
F11:: {
    Reload()
}

; F12 - Exit
F12:: {
    result := MsgBox("Are you sure you want to exit?", "Confirm Exit", "YesNo")
    if (result = "Yes")
        ExitApp()
}

; ========================================
; Startup Message
; ========================================
MsgBox("Window Control Script Started (foreground mode)`n`n" .
       "Target Window: " . CFG_TargetWindow . "`n`n" .
       "Hotkeys:`n" .
       "F1 - Show target window info`n" .
       "F2 - Pick minimap color/box`n" .
       "F3 - Pick main area color/box`n" .
       "F4 - Color scan loop (press F10 to stop)`n" .
       "F9 - Start main task (continuous)`n" .
       "F10 - Emergency stop`n" .
       "F11 - Reload script`n" .
       "F12 - Exit`n`n" .
       "Please adjust CFG_TargetWindow in M1.ahk first!")
