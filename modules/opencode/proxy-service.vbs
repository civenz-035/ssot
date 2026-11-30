' proxy-service.vbs - launches proxy-service.ps1 with no visible console window.
' Used by the Task Scheduler entry "BedrockMantleProxy" (at logon).
Option Explicit

Dim fso, sh, dir, cmd
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh  = CreateObject("WScript.Shell")

dir = fso.GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = dir

cmd = "powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File """ _
      & dir & "\proxy-service.ps1"""

sh.Run cmd, 0, False
