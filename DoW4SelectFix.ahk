#Requires AutoHotkey v2.0
#SingleInstance Force
;@Ahk2Exe-SetName DoW4 Select Fix
;@Ahk2Exe-SetDescription DoW4 Select Fix
;@Ahk2Exe-SetVersion 1.1.0
;@Ahk2Exe-SetCopyright MIT License
InstallKeybdHook
InstallMouseHook
SetTitleMatchMode 2

; ============================================================
;  DoW4 Select Fix — «чистый» вызов групп как в старых частях.
;  Нажимаешь клавишу группы -> скрипт кликает ЛКМ (сбрасывает
;  залипшее выделение соседей), потом жмёт саму клавишу.
;
;  Первый запуск exe -> предложит установиться (автозапуск с Windows).
;  Повторный запуск exe -> переустановить / удалить.
;  Меню у значка в трее: вкл/выкл, автозапуск, сброс настроек, удалить.
;
;  Горячие клавиши:
;    Ctrl+Alt+F12 — вручную привязать к активному окну (если игра не
;                   определилась сама по заголовку «Dawn of War»)
;    Ctrl+Alt+F11 — запомнить позицию мыши как безопасную точку клика /
;                   вернуть клик под курсором
;    Ctrl+Alt+F10 — вкл/выкл
; ============================================================

; ---------- НАСТРОЙКИ ПО УМОЛЧАНИЮ ----------
GroupKeysStr := "1,2,3,4,5,6,7,8,9,0"   ; клавиши вызова групп (Ctrl+цифра — назначить, не трогается)
DoubleTapMs := 350   ; второе быстрое нажатие (камера к отряду) — без клика
ClickHoldMs := 20    ; сколько держать ЛКМ
PreDelayMs  := 30    ; пауза между кликом и клавишей группы
; ---------------------------------------------

AppName      := "DoW4 Select Fix"
InstallDir   := EnvGet("LOCALAPPDATA") "\DoW4SelectFix"
InstalledExe := InstallDir "\DoW4SelectFix.exe"
StartupLnk   := A_Startup "\DoW4SelectFix.lnk"
IniFile      := A_ScriptDir "\DoW4SelectFix.ini"
NotGame      := "chrome.exe,msedge.exe,firefox.exe,opera.exe,browser.exe,yandex.exe,brave.exe,"
              . "steam.exe,steamwebhelper.exe,discord.exe,explorer.exe,telegram.exe"

SetKeyDelay 10, 30
SetMouseDelay 10
CoordMode "Mouse", "Screen"

; ---------- установка / удаление ----------
if (A_Args.Length && A_Args[1] = "/uninstall")
    Uninstall(true)

if (A_IsCompiled && A_ScriptFullPath != InstalledExe)
    InstallerFlow()

; ---------- загрузка настроек ----------
LoadSettings()
Enabled := true

HotIf IsGameActive
for k in StrSplit(GroupKeysStr, ",", " ")
    if (k != "")
        Hotkey "$" k, GroupPress
HotIf

BuildTray()
TrayTip GameExe = ""
    ? "Работает. Игра определится сама по окну «Dawn of War».`nЕсли нет — в игре нажми Ctrl+Alt+F12."
    : "Работает (" GameExe ")", AppName

; ============================================================

LoadSettings() {
    global
    GameExe      := IniRead(IniFile, "main", "exe", "")
    ClickMode    := IniRead(IniFile, "main", "mode", "cursor")
    SafeX        := Integer(IniRead(IniFile, "main", "x", 0))
    SafeY        := Integer(IniRead(IniFile, "main", "y", 0))
}

SaveSettings() {
    try {
        IniWrite GameExe,      IniFile, "main", "exe"
        IniWrite ClickMode,    IniFile, "main", "mode"
        IniWrite SafeX,        IniFile, "main", "x"
        IniWrite SafeY,        IniFile, "main", "y"
    }
}

IsGameActive(*) {
    global GameExe
    if !Enabled
        return false
    if (GameExe != "")
        return WinActive("ahk_exe " GameExe)
    ; автоопределение по заголовку окна
    if (hwnd := WinActive("Dawn of War")) {
        exe := WinGetProcessName(hwnd)
        if InStr("," NotGame ",", "," exe ",")
            return false
        GameExe := exe
        SaveSettings()
        TrayTip "Игра найдена: " exe, AppName
        return true
    }
    return false
}

GroupPress(hk) {
    static lastKey := "", lastTime := 0
    key := SubStr(hk, 2)   ; убрать "$"
    now := A_TickCount
    if (key = lastKey && now - lastTime < DoubleTapMs) {
        lastTime := now
        SendEvent "{" key "}"
        return
    }
    lastKey := key, lastTime := now
    ResetSelection()
    Sleep PreDelayMs
    SendEvent "{" key "}"
}

ResetSelection() {
    if (ClickMode = "point") {
        MouseGetPos &x, &y
        MouseMove SafeX, SafeY, 0
        LeftClick()
        MouseMove x, y, 0
    } else {
        LeftClick()
    }
}

LeftClick() {
    SendEvent "{Click Down}"
    Sleep ClickHoldMs
    SendEvent "{Click Up}"
}

; ---------- служебные хоткеи ----------
^!F12:: {
    global GameExe
    GameExe := WinGetProcessName("A")
    SaveSettings()
    Notify("Привязано к: " GameExe)
}

^!F11:: {
    global ClickMode, SafeX, SafeY
    if (ClickMode = "point") {
        ClickMode := "cursor"
        Notify("Клик под курсором")
    } else {
        MouseGetPos &SafeX, &SafeY
        ClickMode := "point"
        Notify("Безопасная точка: " SafeX ", " SafeY)
    }
    SaveSettings()
}

^!F10::ToggleEnabled()

; ---------- трей ----------
BuildTray() {
    A_IconTip := AppName
    tm := A_TrayMenu
    tm.Delete()
    tm.Add("Включено (Ctrl+Alt+F10)", (*) => ToggleEnabled())
    tm.Add("Запускать вместе с Windows", (*) => ToggleAutostart())
    tm.Add()
    tm.Add("Сбросить настройки", (*) => ResetSettings())
    tm.Add("Удалить программу", (*) => Uninstall(false))
    tm.Add()
    tm.Add("Выход", (*) => ExitApp())
    UpdateTray()
}

UpdateTray() {
    tm := A_TrayMenu
    Enabled ? tm.Check("Включено (Ctrl+Alt+F10)") : tm.Uncheck("Включено (Ctrl+Alt+F10)")
    FileExist(StartupLnk) ? tm.Check("Запускать вместе с Windows") : tm.Uncheck("Запускать вместе с Windows")
    if !A_IsCompiled
        tm.Disable("Запускать вместе с Windows")
}

ToggleEnabled() {
    global Enabled
    Enabled := !Enabled
    UpdateTray()
    Notify(Enabled ? AppName ": ВКЛ" : AppName ": ВЫКЛ")
}

ToggleAutostart() {
    if FileExist(StartupLnk)
        FileDelete StartupLnk
    else
        FileCreateShortcut A_ScriptFullPath, StartupLnk, A_ScriptDir
    UpdateTray()
}

ResetSettings() {
    global GameExe, ClickMode, SafeX, SafeY, Enabled
    if MsgBox("Сбросить все настройки (привязку к игре, точку клика)?", AppName, "YesNo Icon?") != "Yes"
        return
    try FileDelete IniFile
    GameExe := "", ClickMode := "cursor", SafeX := 0, SafeY := 0, Enabled := true
    UpdateTray()
    TrayTip "Настройки сброшены. Игра определится заново.", AppName
}

; ---------- установщик ----------
InstallerFlow() {
    if FileExist(InstalledExe) {
        r := MsgBox(AppName " уже установлен.`n`n"
            . "Да — переустановить (обновить)`n"
            . "Нет — удалить`n"
            . "Отмена — выйти", AppName, "YesNoCancel Iconi")
        if (r = "No")
            Uninstall(true)
        if (r = "Cancel")
            ExitApp
    } else {
        r := MsgBox("Установить " AppName "?`n`n"
            . "• Программа скопируется в:`n   " InstallDir "`n"
            . "• Будет запускаться вместе с Windows (значок в трее)`n`n"
            . "Да — установить`n"
            . "Нет — просто запустить без установки`n"
            . "Отмена — выйти", AppName, "YesNoCancel Iconi")
        if (r = "Cancel")
            ExitApp
        if (r = "No")
            return
    }
    StopInstalled()
    try {
        DirCreate InstallDir
        FileCopy A_ScriptFullPath, InstalledExe, true
        FileCreateShortcut InstalledExe, StartupLnk, InstallDir
    } catch as e {
        MsgBox "Не получилось установить:`n" e.Message, AppName, "Iconx"
        ExitApp
    }
    Run '"' InstalledExe '"'
    ExitApp
}

StopInstalled() {
    DetectHiddenWindows true
    if WinExist(InstalledExe " ahk_class AutoHotkey") {
        WinClose
        WinWaitClose ,, 3
    }
    DetectHiddenWindows false
}

Uninstall(fromInstaller) {
    if MsgBox("Удалить " AppName "?`nАвтозапуск и настройки будут удалены.", AppName, "YesNo Icon?") != "Yes" {
        if fromInstaller
            ExitApp
        return
    }
    if (A_ScriptFullPath != InstalledExe)
        StopInstalled()
    try FileDelete StartupLnk
    try FileDelete IniFile
    if DirExist(InstallDir)
        Run A_ComSpec ' /c ping 127.0.0.1 -n 3 >nul & rmdir /s /q "' InstallDir '"',, "Hide"
    MsgBox AppName " удалён.", AppName, "Iconi"
    ExitApp
}

Notify(text) {
    ToolTip text
    SetTimer () => ToolTip(), -2000
}
