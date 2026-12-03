#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent()

A_IconTip := "Keyverse"

; Replace the stock menu with the controls Keyverse needs.
A_TrayMenu.Delete()
A_TrayMenu.Add("Pause Hotkeys", (*) => Suspend(true))
A_TrayMenu.Add("Resume Hotkeys", (*) => Suspend(false))
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())

; ---------------------------------------------------------------------------
; Key mappings
; ---------------------------------------------------------------------------
; Intentionally empty. Mapping groups will be added here as their behavior is
; defined. No mappings are enabled by default.
