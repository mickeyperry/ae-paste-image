; AE Paste Image
; Alt+Shift+V in After Effects: the image on the Windows clipboard is saved as a PNG in a
; "Pasted" folder next to the project file, imported, and added to the active comp at the
; current time, centered and scaled to fit the comp.
; Shift+F7 in Photoshop: shows or hides the Layer Comps panel (Window > Layer Comps).
;
; Runs on AutoHotkey v1.1. AEPasteImage.exe next to this file is the unmodified
; AutoHotkey v1.1.37.02 64-bit program (AutoHotkeyU64.exe), renamed so that it loads
; this script automatically.
#NoEnv
#SingleInstance Force
#Persistent
SetBatchLines, -1
SetWorkingDir, %A_ScriptDir%

global PI_Dir := PI_ShortPath(A_ScriptDir)
FileCreateDir, %PI_Dir%\temp
FileDelete, %PI_Dir%\temp\clip_*.png

Menu, Tray, NoStandard
Menu, Tray, Add, AE Paste Image: Alt+Shift+V in After Effects, PI_Nothing
Menu, Tray, Disable, AE Paste Image: Alt+Shift+V in After Effects
Menu, Tray, Add, Layer Comps panel: Shift+F7 in Photoshop, PI_Nothing
Menu, Tray, Disable, Layer Comps panel: Shift+F7 in Photoshop
Menu, Tray, Add
Menu, Tray, Add, Exit, PI_Exit
Menu, Tray, Tip, AE Paste Image (Alt+Shift+V in After Effects)`nLayer Comps panel (Shift+F7 in Photoshop)
return

PI_Nothing:
return

PI_Exit:
ExitApp

#If WinActive("ahk_exe AfterFX.exe")
!+v::
PI_Paste()
return
#If

#If WinActive("ahk_exe Photoshop.exe")
+F7::
PI_ToggleLayerComps()
return
#If

; Runs toggle_layer_comps.jsx in the running Photoshop (same as Window > Layer Comps).
PI_ToggleLayerComps() {
	jsx := A_ScriptDir . "\toggle_layer_comps.jsx"
	WinGet, psPath, ProcessPath, A
	try {
		ps := ComObjActive("Photoshop.Application")
		ps.DoJavaScriptFile(jsx)
		return
	} catch e {
	}
	; No direct connection (for example Photoshop runs as administrator): hand the script
	; to the running Photoshop on the command line instead.
	if (psPath)
		Run, "%psPath%" "%jsx%",, Hide
}

PI_Paste() {
	global PI_Dir
	; "AfterFX.exe -r" only accepts a script path without spaces.
	if InStr(PI_Dir, " ")
	{
		MsgBox, 48, AE Paste Image, % "AE Paste Image is installed in a folder whose path contains a space:`n" PI_Dir "`n`nMove the folder to a path without spaces and start AEPasteImage.exe from there."
		return
	}
	WinGet, aeHwnd, ID, A
	WinGet, aePath, ProcessPath, ahk_id %aeHwnd%
	if (!aePath)
		return

	png := PI_Dir . "\temp\clip_" . A_Now . "_" . A_TickCount . ".png"
	if !PI_SaveClipboardImage(png)
	{
		ToolTip, No image on the clipboard
		Sleep, 1200
		ToolTip
		return
	}
	pending := PI_Dir . "\paste_image_pending.txt"
	FileDelete, %pending%
	FileAppend, %png%, %pending%, UTF-8-RAW

	; AfterFX.exe started with Ctrl/Alt/Shift held can drop the -r, so wait for the keys.
	KeyWait, Ctrl, T2
	KeyWait, Alt, T2
	KeyWait, Shift, T2
	script := PI_Dir . "\paste_image.jsx"
	Run, "%aePath%" -r %script%,, Hide, helperPid
	; The short-lived -r process can take the foreground; hand it back to After Effects.
	Process, WaitClose, %helperPid%, 5
	if !WinActive("ahk_id " aeHwnd)
		WinActivate, ahk_id %aeHwnd%
}

; 8.3 form of a folder path, so a user name with spaces still gives a path without spaces.
PI_ShortPath(path) {
	Loop, Files, %path%, D
		return A_LoopFileShortPath
	return path
}

; Writes the clipboard image to outPath as PNG. Uses the "PNG" clipboard format when present
; (browsers, Figma, Snipping Tool, Photoshop - keeps transparency), else the plain bitmap.
PI_SaveClipboardImage(outPath) {
	pngFmt := DllCall("RegisterClipboardFormat", "Str", "PNG", "UInt")
	opened := false
	Loop, 10
	{
		if DllCall("OpenClipboard", "Ptr", A_ScriptHwnd)
		{
			opened := true
			break
		}
		Sleep, 30
	}
	if (!opened)
		return false
	ok := false
	if DllCall("IsClipboardFormatAvailable", "UInt", pngFmt)
	{
		hData := DllCall("GetClipboardData", "UInt", pngFmt, "Ptr")
		if (hData)
		{
			size := DllCall("GlobalSize", "Ptr", hData, "UPtr")
			pData := DllCall("GlobalLock", "Ptr", hData, "Ptr")
			if (pData)
			{
				if (size > 8)
				{
					f := FileOpen(outPath, "w")
					if (f)
					{
						f.RawWrite(pData + 0, size)
						f.Close()
						ok := true
					}
				}
				DllCall("GlobalUnlock", "Ptr", hData)
			}
		}
	}
	if (!ok)
	{
		if DllCall("IsClipboardFormatAvailable", "UInt", 2) ; CF_BITMAP
		{
			hBitmap := DllCall("GetClipboardData", "UInt", 2, "Ptr")
			if (hBitmap)
				ok := PI_HBitmapToPng(hBitmap, outPath)
		}
	}
	DllCall("CloseClipboard")
	return ok
}

PI_HBitmapToPng(hBitmap, outPath) {
	DllCall("LoadLibrary", "Str", "gdiplus", "Ptr")
	VarSetCapacity(si, A_PtrSize = 8 ? 24 : 16, 0)
	NumPut(1, si, 0, "UInt")
	token := 0
	if DllCall("gdiplus\GdiplusStartup", "Ptr*", token, "Ptr", &si, "Ptr", 0)
		return false
	ok := false
	pBitmap := 0
	if !DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hBitmap, "Ptr", 0, "Ptr*", pBitmap)
	{
		VarSetCapacity(clsid, 16, 0)
		DllCall("ole32\CLSIDFromString", "WStr", "{557CF406-1A04-11D3-9A73-0000F81EF32E}", "Ptr", &clsid) ; PNG encoder
		ok := !DllCall("gdiplus\GdipSaveImageToFile", "Ptr", pBitmap, "WStr", outPath, "Ptr", &clsid, "Ptr", 0)
		DllCall("gdiplus\GdipDisposeImage", "Ptr", pBitmap)
	}
	DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
	return ok
}
