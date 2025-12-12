; AutoHotkey v2
; M1.ahk - Rules / Config
; Only: Parameters, switches, constants
; Never: Any actual operations

; === Target Window Settings ===
; Try these one by one (uncomment the correct one):

global CFG_TargetWindow := "ahk_exe MapleStory.exe"    ; TMS/GMS standard
; global CFG_TargetWindow := "ahk_exe Maplestory.exe"    ; lowercase s
; global CFG_TargetWindow := "ahk_exe MapleStory2.exe"   ; MapleStory 2
; global CFG_TargetWindow := "ahk_exe MapleStoryR.exe"   ; Reboot version
; global CFG_TargetWindow := "ahk_exe Client.exe"        ; Some private servers
; global CFG_TargetWindow := "MapleStory"                ; By window title

; === Delay Settings ===
global CFG_DelayBetweenActions := 100  ; ms
global CFG_LoopDelay := 50            ; ms

; === Random Delay Settings ===
global CFG_RandomDelayMin := 100      ; 0.1 sec
global CFG_RandomDelayMax := 500      ; 0.5 sec

; === Key Timing ===
global CFG_DoubleTapGap := 150        ; ms between double-tap presses
global CFG_KeyHoldMs := 40            ; ms key hold for down/up sends

; === Color Search Settings (two sets: minimap and main area) ===
; 0xRRGGBB; script auto-converts to BGR for PixelSearch
; Minimap pointer / anchor
global CFG_MapColorTarget := 0xFF0000
global CFG_MapColorVariation := 20
global CFG_MapBoxX := 0
global CFG_MapBoxY := 0
global CFG_MapBoxW := 0
global CFG_MapBoxH := 0
; Main area anchor
global CFG_MainColorTarget := 0x00FF00
global CFG_MainColorVariation := 20
global CFG_MainBoxX := 0
global CFG_MainBoxY := 0
global CFG_MainBoxW := 0
global CFG_MainBoxH := 0
; color-action key timings
global CFG_ColorActionGap := 60       ; ms between 3x Space when both found
global CFG_ColorActionQHold := 120    ; ms to hold Q when not matched
global CFG_ColorScanInterval := 1000  ; ms between color scans in loop

; === Test Parameters ===
global CFG_TestText := "Hello World"
global CFG_TestClickX := 100
global CFG_TestClickY := 100
