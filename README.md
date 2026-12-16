# AE Paste Image

Copy an image anywhere, press **Alt+Shift+V** in After Effects, and it's in your comp.

- The image is saved as a PNG in a `Pasted` folder next to your project, imported, and added at the current time, centered and scaled to fit. One Ctrl+Z removes the layer.
- Works with browsers, Figma, Snipping Tool and Photoshop. Transparency is kept.
- Bonus: **Shift+F7** in Photoshop shows or hides the Layer Comps panel.

## Install

With [Loadout](https://github.com/mickeyperry/loadout): install AE Paste Image.

By hand: download the zip from [Releases](../../releases/latest), extract it and double-click `Install.cmd`. No admin needed. It starts with Windows and shows a green **H** in the tray.

In After Effects, turn on **Edit > Preferences > Scripting & Expressions > Allow Scripts to Write Files and Access Network**.

## Good to know

- The project has to be saved first, because the image is stored next to it.
- Small images are scaled up to fit. To keep them at 100%, set `SCALE_UP_SMALL = false` in `%LOCALAPPDATA%\AEPasteImage\paste_image.jsx`.

## AutoHotkey

`files/AEPasteImage.exe` is the official, unmodified AutoHotkey v1.1.37.02 64-bit program (`AutoHotkeyU64.exe`), renamed so that it loads `AEPasteImage.ahk`. AutoHotkey is free software under the GNU GPL v2. Its license is in `files/AutoHotkey-license.txt` and its source code is at [AutoHotkey v1.1.37.02](https://github.com/AutoHotkey/AutoHotkey/tree/v1.1.37.02).

## Uninstall

Remove it in Loadout, or run `Uninstall.cmd`. Images you already pasted stay where they are.

---

Made by [Mickey Perry](https://mickeyperry.github.io). More tools in [Loadout](https://github.com/mickeyperry/loadout).
