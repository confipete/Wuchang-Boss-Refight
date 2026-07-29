#NoEnv
#SingleInstance, Force
SetWorkingDir %A_ScriptDir%

; --- Dynamic Path Resolution ---
EnvGet, LocalAppData, LocalAppData
BaseSaveDir := LocalAppData . "\Project_Plague\Saved"

GameSlots := ""
Loop, Files, %BaseSaveDir%\*, D
{
    if FileExist(A_LoopFileFullPath . "\GameSlots")
    {
        GameSlots := A_LoopFileFullPath . "\GameSlots"
        break
    }
}

if (GameSlots == "") {
    MsgBox, 16, Error, Could not locate the game save folder. Please run the game at least once before using this tool.
    ExitApp
}

BackupBase := A_ScriptDir
MainBackup := BackupBase . "\MAIN"
MySavesBase := BackupBase . "\My Saves"
GameExe := "Project_Plague-Win64-Shipping.exe"
SteamID := "2277560"
CurrentDir := ""

; --- GUI ---
Gui, Add, Text, vPathText w300, Current: Root
Gui, Add, ListBox, vSelectedBoss w300 r10 gListBoxEvent
Gui, Add, Button, gLaunchGame, Start Game

PopulateList("")
Gui, Show,, Save Manager
return

GuiClose:
ExitApp

PopulateList(subPath) {
    global BackupBase, CurrentDir
    CurrentDir := subPath
    GuiControl,, SelectedBoss, |
    
    pathDisplay := (subPath == "") ? "Root" : subPath
    GuiControl,, PathText, Current: %pathDisplay%
    
    if (subPath != "") {
        GuiControl,, SelectedBoss, .. [Back]
    }
    
    targetDir := (subPath == "") ? BackupBase : BackupBase . "\" . subPath
    Loop, Files, %targetDir%\*, D
    {
        if (subPath == "" && (A_LoopFileName = "MAIN" || A_LoopFileName = "main" || A_LoopFileName = "My Saves"))
            continue
        
        isCategory := false
        Loop, Files, %targetDir%\%A_LoopFileName%\*, D
        {
            if (A_LoopFileName != "maingame0") {
                isCategory := true
                break
            }
        }
        
        displayName := A_LoopFileName
        if (isCategory)
            displayName .= " [+]"
            
        GuiControl,, SelectedBoss, %displayName%
    }
}

ListBoxEvent:
if (A_GuiEvent == "DoubleClick")
{
    Gui, Submit, NoHide
    SelectedRaw := SelectedBoss
    if (SelectedRaw == "")
        return
    
    if (SelectedRaw == ".. [Back]") {
        pos := InStr(CurrentDir, "\", 0, 0)
        newPath := (pos > 0) ? SubStr(CurrentDir, 1, pos - 1) : ""
        PopulateList(newPath)
        return
    }
    
    Selected := StrReplace(SelectedRaw, " [+]", "")
    SelectedRelPath := (CurrentDir == "") ? Selected : CurrentDir . "\" . Selected
    FullPath := BackupBase . "\" . SelectedRelPath
    
    isCategory := false
    Loop, Files, %FullPath%\*, D
    {
        if (A_LoopFileName != "maingame0") {
            isCategory := true
            break
        }
    }
    
    if (isCategory) {
        PopulateList(SelectedRelPath)
    }
}
return

LaunchGame:
Gui, Submit, NoHide
SelectedRaw := SelectedBoss

if (SelectedRaw == "" || SelectedRaw == ".. [Back]") {
    MsgBox, 48, Warning, Please select a save.
    return
}

Gui, Hide

Selected := StrReplace(SelectedRaw, " [+]", "")
SelectedRelPath := (CurrentDir == "") ? Selected : CurrentDir . "\" . Selected
FullPath := BackupBase . "\" . SelectedRelPath

if !FileExist(FullPath . "\maingame0") {
    isCategory := false
    Loop, Files, %FullPath%\*, D
    {
        if (A_LoopFileName != "maingame0") {
            isCategory := true
            break
        }
    }
    if (isCategory) {
        PopulateList(SelectedRelPath)
        Gui, Show
        return
    }
    MsgBox, 48, Warning, Selected folder does not contain a save file (maingame0).
    Gui, Show
    return
}

; 1. Prepare MAIN Backup and Timestamped Subfolder ([date folder]\[time folder]\maingame0)
if !FileExist(MainBackup)
    FileCreateDir, %MainBackup%

MainBackupDir := MainBackup . "\" . A_YYYY . "-" . A_MM . "-" . A_DD . "\" . A_Hour . "-" . A_Min . "-" . A_Sec
FileCreateDir, %MainBackupDir%

; 2. Copy Active Save (Current progress) to MainBackupDir
if FileExist(GameSlots . "\maingame0")
{
    FileCopyDir, %GameSlots%\maingame0, %MainBackupDir%\maingame0, 1
}
Sleep, 500

; 3. Copy Selected Boss to Active GameSlots
FileCopyDir, %FullPath%\maingame0, %GameSlots%\maingame0, 1
Sleep, 500

; 4. Launch Game and Wait
Run, steam://rungameid/%SteamID%

Loop {
    Process, Exist, %GameExe%
    if (ErrorLevel != 0)
        break
    Sleep, 1000
}
Process, WaitClose, %GameExe%

; 5. Export modified save to "My Saves\[SelectedRelPath]\maingame0" without touching original backup
MySavesBossDir := MySavesBase . "\" . SelectedRelPath
if !FileExist(MySavesBossDir)
    FileCreateDir, %MySavesBossDir%

if FileExist(MySavesBossDir . "\maingame0")
    FileRemoveDir, %MySavesBossDir%\maingame0, 1
Sleep, 500

FileCopyDir, %GameSlots%\maingame0, %MySavesBossDir%\maingame0, 1
Sleep, 500

; 6. Copy Original Save back from timestamped backup to GameSlots (safely keeping MAIN backup intact)
if FileExist(GameSlots . "\maingame0")
    FileRemoveDir, %GameSlots%\maingame0, 1
Sleep, 500

if FileExist(MainBackupDir . "\maingame0")
{
    FileCopyDir, %MainBackupDir%\maingame0, %GameSlots%\maingame0, 1
}
Sleep, 500

; 7. Exit script after restoration is complete
Sleep, 1000
ExitApp