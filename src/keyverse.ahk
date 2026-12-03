#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent()

; ---------------------------------------------------------------------------
; Runtime configuration
; ---------------------------------------------------------------------------

SendMode("Input")
A_IconTip := "Keyverse"

; Caps Lock is tracked explicitly so it can act as Left Ctrl without disturbing
; a physical Ctrl key that is already held.
CapsHeld := GetKeyState("CapsLock", "P")
CapsAsCtrl := false
CapsCtrlInjected := false

OnExit(CleanupOnExit)

; ---------------------------------------------------------------------------
; Modifier remapping
; ---------------------------------------------------------------------------

; A wildcard is required so Caps Lock still works while Ctrl or Shift is held.
; Win and Right Alt combinations are deliberately left to Windows.
#HotIf !GetKeyState("LWin", "P") && !GetKeyState("RWin", "P") && !GetKeyState("RAlt", "P")
*$CapsLock::CapsDown()
#HotIf
*$CapsLock Up::CapsUp()

; Re-assert the Caps Lock Ctrl state if a physical Ctrl is released while Caps
; Lock is still held. The physical key-up is not blocked.
$~LControl Up::PhysicalCtrlUp()
$~RControl Up::PhysicalCtrlUp()

CapsDown(*) {
    global CapsHeld, CapsAsCtrl, CapsCtrlInjected

    if CapsHeld
        return
    CapsHeld := true

    ; Shift before Caps Lock is the native Caps Lock toggle. The wildcard
    ; hotkey suppresses the native toggle, so reproduce it exactly once here.
    if GetKeyState("Shift") {
        CapsAsCtrl := false
        SetCapsLockState(GetKeyState("CapsLock", "T") ? "Off" : "On")
        return
    }

    CapsAsCtrl := true

    ; A physical Ctrl already provides the logical Ctrl state. Avoid a second
    ; source that could release Ctrl when only one key is released.
    if (GetKeyState("LControl", "P") || GetKeyState("RControl", "P"))
        return

    SendInput "{Blind}{LControl down}"
    CapsCtrlInjected := true
}

CapsUp(*) {
    global CapsHeld, CapsAsCtrl, CapsCtrlInjected

    if !CapsHeld
        return
    CapsHeld := false

    if !CapsAsCtrl
        return
    CapsAsCtrl := false

    ; Release the synthetic Ctrl. If a physical Ctrl is still held, it must be
    ; restored because the synthetic key-up also clears the shared Ctrl state.
    if CapsCtrlInjected {
        CapsCtrlInjected := false
        SendInput "{Blind}{LControl up}"
        RestorePhysicalCtrl()
    }
}

PhysicalCtrlUp(*) {
    global CapsHeld, CapsAsCtrl, CapsCtrlInjected

    ; Caps Lock must still be acting as Ctrl. CapsUp clears CapsAsCtrl before
    ; releasing the synthetic Ctrl, so that release cannot re-assert it.
    if (!CapsHeld || !CapsAsCtrl)
        return
    if (GetKeyState("LControl", "P") || GetKeyState("RControl", "P"))
        return

    SendInput "{Blind}{LControl down}"
    CapsCtrlInjected := true
}

RestorePhysicalCtrl() {
    if GetKeyState("LControl", "P")
        SendInput "{Blind}{LControl down}"
    else if GetKeyState("RControl", "P")
        SendInput "{Blind}{RControl down}"
}

; ---------------------------------------------------------------------------
; Navigation layer
; ---------------------------------------------------------------------------

; Only Left Alt activates the layer. Right Alt / AltGr and any combination
; containing Win are left untouched because they do not match these hotkeys.
NavigationKeys := Map(
    "h", "Left",
    "j", "Down",
    "k", "Up",
    "l", "Right",
    "u", "Home",
    "i", "PgUp",
    "o", "PgDn",
    "p", "End"
)

; Register the plain, Ctrl, Shift, and Ctrl+Shift variants so that modifier
; state is preserved and undefined chords keep their native behavior. Right Alt
; and Win combinations are excluded so AltGr and system shortcuts still work.
#HotIf !GetKeyState("RAlt", "P") && !GetKeyState("LWin", "P") && !GetKeyState("RWin", "P")
for key, target in NavigationKeys {
    for variant in ["", "^", "+", "^+"]
        Hotkey("$<!" . variant . key, Navigate.Bind(target, variant))
}
#HotIf

Navigate(target, variant, *) {
    global CapsAsCtrl, CapsCtrlInjected

    ; The hotkey variant is authoritative for physical Ctrl/Shift: the hook may
    ; clear their logical state before the handler runs. Caps Lock's synthetic
    ; Ctrl has no variant, so add it explicitly.
    mods := variant
    if (CapsAsCtrl && !InStr(mods, "^"))
        mods := "^" . mods

    CapsCtrlInjected := false
    SendInput(mods . "{" . target . "}")

    ; The send cleared the synthetic Ctrl along with the other modifiers.
    ; Restore it while Caps Lock remains held so the next navigation key is
    ; still a Ctrl combination.
    if (CapsAsCtrl && !GetKeyState("LControl", "P") && !GetKeyState("RControl", "P")) {
        SendInput "{Blind}{LControl down}"
        CapsCtrlInjected := true
    }
}

; ---------------------------------------------------------------------------
; Editing layer
; ---------------------------------------------------------------------------

EditingKeys := Map(
    "n", "Backspace",
    "m", "Delete"
)

#HotIf !GetKeyState("RAlt", "P") && !GetKeyState("LWin", "P") && !GetKeyState("RWin", "P")
for key, target in EditingKeys {
    for variant in ["", "^", "+", "^+"]
        Hotkey("$<!" . variant . key, EditText.Bind(target, variant))
}
#HotIf

EditText(target, variant, *) {
    global CapsAsCtrl, CapsCtrlInjected

    mods := variant
    if (CapsAsCtrl && !InStr(mods, "^"))
        mods := "^" . mods

    CapsCtrlInjected := false
    SendInput(mods . "{" . target . "}")

    if (CapsAsCtrl && !GetKeyState("LControl", "P") && !GetKeyState("RControl", "P")) {
        SendInput "{Blind}{LControl down}"
        CapsCtrlInjected := true
    }
}

; ---------------------------------------------------------------------------
; Tray controls
; ---------------------------------------------------------------------------

A_TrayMenu.Delete()
A_TrayMenu.Add("Pause Hotkeys", (*) => PauseHotkeys())
A_TrayMenu.Add("Resume Hotkeys", (*) => ResumeHotkeys())
A_TrayMenu.Add()
A_TrayMenu.Add("Exit", (*) => ExitApp())

PauseHotkeys(*) {
    global CapsHeld, CapsAsCtrl

    ReleaseInjectedCtrl()
    CapsHeld := GetKeyState("CapsLock", "P")
    CapsAsCtrl := false
    Suspend(true)
}

ResumeHotkeys(*) {
    global CapsHeld, CapsAsCtrl

    CapsHeld := GetKeyState("CapsLock", "P")
    CapsAsCtrl := false
    Suspend(false)
}

ReleaseInjectedCtrl() {
    global CapsCtrlInjected, CapsAsCtrl

    ; Clear the logical state before the synthetic key-up so the physical Ctrl
    ; key-up handler cannot mistake it for a real release and re-assert Ctrl.
    CapsAsCtrl := false
    if CapsCtrlInjected {
        CapsCtrlInjected := false
        SendInput "{Blind}{LControl up}"
        RestorePhysicalCtrl()
    }
}

CleanupOnExit(*) {
    ReleaseInjectedCtrl()
    return 0
}
