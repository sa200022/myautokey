; AutoHotkey v2
; M2.ahk - Actions / Tasks
; Only: Real processes, operations, loops
; Never: Define hotkeys, scattered global variables

; === Send text to specified window ===
Task_SendTextToWindow(targetWindow, text) {
    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    WinActivate(targetWindow)
    WinWaitActive(targetWindow, , 2)
    ; Use SendInput for better reliability in games
    SendInput(text)

    Sleep(CFG_DelayBetweenActions)
}

; === Send key to specified window ===
Task_SendKeyToWindow(targetWindow, keyName, count := 1, gapMs := 50, holdMs := 30) {
    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    try {
        WinActivate(targetWindow)
        WinWaitActive(targetWindow, , 2)
        Sleep(30) ; small settle time after activation
        Loop count {
            ; use SendEvent with explicit down/up for reliability in games
            SendEvent("{" . keyName . " down}")
            Sleep(holdMs)
            SendEvent("{" . keyName . " up}")
            if (A_Index < count)
                Sleep(gapMs)
        }
    } catch as err {
        MsgBox("Error sending key: " . err.Message)
    }

    Sleep(CFG_DelayBetweenActions)
}

; === Helper: convert 0xRRGGBB to BGR for default PixelSearch mode ===
Color_ToBGR(color) {
    return ((color & 0xFF) << 16) | (color & 0x00FF00) | ((color >> 16) & 0xFF)
}

; === Pick color and box by two clicks (updates runtime CFG_ values) ===
Task_PickColorAndBox(targetWindow, setName := "Main") {
    global CFG_MapColorTarget, CFG_MapColorVariation, CFG_MapBoxX, CFG_MapBoxY, CFG_MapBoxW, CFG_MapBoxH
    global CFG_MainColorTarget, CFG_MainColorVariation, CFG_MainBoxX, CFG_MainBoxY, CFG_MainBoxW, CFG_MainBoxH

    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    WinActivate(targetWindow)
    WinWaitActive(targetWindow, , 2)
    CoordMode("Mouse", "Window")
    CoordMode("Pixel", "Window")

    ToolTip("Click first point (LButton) as box corner / color sample")
    KeyWait("LButton", "D")
    MouseGetPos(&x1, &y1)
    c1 := PixelGetColor(x1, y1, "RGB")
    KeyWait("LButton")

    ToolTip("Click second point (LButton) as opposite box corner")
    KeyWait("LButton", "D")
    MouseGetPos(&x2, &y2)
    KeyWait("LButton")
    ToolTip()

    minX := (x1 < x2) ? x1 : x2
    minY := (y1 < y2) ? y1 : y2
    width := Abs(x2 - x1) + 1
    height := Abs(y2 - y1) + 1

    if (setName = "Map") {
        CFG_MapColorTarget := c1
        CFG_MapBoxX := minX
        CFG_MapBoxY := minY
        CFG_MapBoxW := width
        CFG_MapBoxH := height
        setLabel := "Minimap"
    } else {
        CFG_MainColorTarget := c1
        CFG_MainBoxX := minX
        CFG_MainBoxY := minY
        CFG_MainBoxW := width
        CFG_MainBoxH := height
        setLabel := "Main area"
    }

    MsgBox(setLabel . " color/box updated for this session:`n`n" .
           "Color (RGB): 0x" . Format("{:06X}", c1) . "`n" .
           "Box: X=" . minX . " Y=" . minY . " W=" . width . " H=" . height . "`n`n" .
           "Note: Values are in-window coords and persist until reload. To make permanent, edit M1.ahk.")
}

; === Click window position ===
Task_ClickWindowPos(targetWindow, posX, posY, clickCount := 1) {
    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    WinActivate(targetWindow)
    WinWaitActive(targetWindow, , 2)
    Click(posX, posY, clickCount)

    Sleep(CFG_DelayBetweenActions)
}

; === Get window info ===
Task_GetWindowInfo(targetWindow) {
    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    vTitle := WinGetTitle(targetWindow)
    vClass := WinGetClass(targetWindow)
    vPID := WinGetPID(targetWindow)
    WinGetPos(&vX, &vY, &vW, &vH, targetWindow)

    MsgBox("Window Info:`n" .
           "Title: " . vTitle . "`n" .
           "Class: " . vClass . "`n" .
           "PID: " . vPID . "`n" .
           "Position: X=" . vX . " Y=" . vY . "`n" .
           "Size: W=" . vW . " H=" . vH)
}

; === Find color in target window ===
Task_FindColor(targetWindow) {
    MsgBox("Deprecated: use F2/F3 to pick colors and F4 to run scan.")
}

; === Color check then act: found -> triple Space, not found -> hold Q ===
Task_ColorCheckAndAct(targetWindow) {
    if !WinExist(targetWindow) {
        MsgBox("Window not found: " . targetWindow)
        return
    }

    WinActivate(targetWindow)
    WinWaitActive(targetWindow, , 2)
    CoordMode("Pixel", "Window")
    Sleep(20) ; small settle

    WinGetPos(&wX, &wY, &wW, &wH, targetWindow)

    ; helper to search with a given set
    PixelFind := (colorTarget, variation, boxX, boxY, boxW, boxH) => {
        searchX1 := IsNumber(boxX) ? boxX : 0
        searchY1 := IsNumber(boxY) ? boxY : 0
        searchW := (IsNumber(boxW) && boxW > 0) ? boxW : wW
        searchH := (IsNumber(boxH) && boxH > 0) ? boxH : wH
        searchX2 := searchX1 + searchW - 1
        searchY2 := searchY1 + searchH - 1
        targetBGR := Color_ToBGR(colorTarget)
        return PixelSearch(&outX, &outY, searchX1, searchY1, searchX2, searchY2, targetBGR, variation)
    }

    foundMap := false
    foundMain := false

    try {
        foundMap := PixelFind(CFG_MapColorTarget, CFG_MapColorVariation, CFG_MapBoxX, CFG_MapBoxY, CFG_MapBoxW, CFG_MapBoxH)
        foundMain := PixelFind(CFG_MainColorTarget, CFG_MainColorVariation, CFG_MainBoxX, CFG_MainBoxY, CFG_MainBoxW, CFG_MainBoxH)
    } catch as err {
        MsgBox("PixelSearch error: " . err.Message)
        return
    }

    if (foundMap && foundMain) {
        Task_SendKeyToWindow(targetWindow, "Space", 3, CFG_ColorActionGap, CFG_KeyHoldMs)
    } else {
        ; hold Q briefly
        SendEvent("{q down}")
        Sleep(CFG_ColorActionQHold)
        SendEvent("{q up}")
    }
}

; === Color scan loop: every interval run color check and act ===
Task_ColorLoop() {
    global STATE_ColorRunning

    if (STATE_ColorRunning) {
        MsgBox("Color scan already running! Press F10 to stop first.")
        return
    }

    if !WinExist(CFG_TargetWindow) {
        MsgBox("ERROR: Target window not found!`n`n" .
               "Target: " . CFG_TargetWindow . "`n`n" .
               "Please:`n" .
               "1. Make sure the game is running`n" .
               "2. Update M1.ahk with correct CFG_TargetWindow")
        return
    }

    result := MsgBox("Start color scan loop?`n`n" .
                     "Target: " . CFG_TargetWindow . "`n" .
                     "Action: BOTH colors found -> 3x Space; otherwise hold Q`n" .
                     "Interval: " . CFG_ColorScanInterval . " ms`n`n" .
                     "Press F10 to stop anytime", "Confirm", "YesNo")

    if (result = "No")
        return

    STATE_ColorRunning := true
    MsgBox("Color scan started! (Press F10 to stop)", , "T1")

    Loop {
        if (!STATE_ColorRunning)
            break

        Task_ColorCheckAndAct(CFG_TargetWindow)
        Sleep(CFG_ColorScanInterval)
    }

    MsgBox("Color scan stopped!")
}

; === Main loop task ===
Task_MainLoop() {
    global STATE_Running

    if (STATE_Running) {
        MsgBox("Task already running! Press F10 to stop first.")
        return
    }

    ; Check if window exists first
    if !WinExist(CFG_TargetWindow) {
        MsgBox("ERROR: Target window not found!`n`n" .
               "Target: " . CFG_TargetWindow . "`n`n" .
               "Please:`n" .
               "1. Make sure the game is running`n" .
               "2. Use FindWindow.ahk to get correct window name`n" .
               "3. Update M1.ahk with correct CFG_TargetWindow")
        return
    }

    result := MsgBox("Start continuous task?`n`n" .
                     "Target: " . CFG_TargetWindow . "`n" .
                     "Action: Double-tap Space (gap " . CFG_DoubleTapGap . " ms) with 0.1-0.5s random delay`n`n" .
                     "Press F10 to stop anytime", "Confirm", "YesNo")

    if (result = "No")
        return

    STATE_Running := true
    MsgBox("Task started! (Press F10 to stop)", , "T1")

    Loop {
        if (!STATE_Running)
            break

        ; 快速連按 2 下空白鍵
        Task_SendKeyToWindow(CFG_TargetWindow, "Space", 2, CFG_DoubleTapGap, CFG_KeyHoldMs)

        randomDelay := Random(CFG_RandomDelayMin, CFG_RandomDelayMax)
        Sleep(randomDelay)
    }

    MsgBox("Task stopped!")
}
