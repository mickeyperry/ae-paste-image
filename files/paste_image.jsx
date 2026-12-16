// paste_image.jsx - part of AE Paste Image, run by AEPasteImage.ahk on Alt+Shift+V.
// AutoHotkey saves the clipboard image to a temp PNG and writes its path to
// paste_image_pending.txt next to this script. This script moves that PNG into a "Pasted"
// folder next to the project file, imports it, and adds it to the active comp at the
// current time, centered and scaled proportionally to fit the comp.
(function pasteImage() {
    var SUBFOLDER = "Pasted";          // folder next to the .aep, and bin name in the Project panel
    var FIT_TO_COMP = true;            // scale the layer so the whole image fits inside the comp
    var SCALE_UP_SMALL = true;         // false = images smaller than the comp stay at 100%

    function pad(n) { return (n < 10 ? "0" : "") + n; }

    function stamp() {
        var d = new Date();
        return d.getFullYear() + pad(d.getMonth() + 1) + pad(d.getDate()) + "_" +
               pad(d.getHours()) + pad(d.getMinutes()) + pad(d.getSeconds());
    }

    function findBin(name) {
        var root = app.project.rootFolder;
        for (var i = 1; i <= root.numItems; i++) {
            var it = root.item(i);
            if (it instanceof FolderItem && it.name === name) return it;
        }
        return app.project.items.addFolder(name);
    }

    // 1. Pick up the PNG that AutoHotkey just saved.
    var pending = new File(new File($.fileName).parent.fsName + "/paste_image_pending.txt");
    if (!pending.exists) return;
    pending.encoding = "UTF-8";
    var path = "";
    if (pending.open("r")) {
        path = pending.read();
        pending.close();
    }
    path = String(path).replace(/^\uFEFF/, "").replace(/^\s+|\s+$/g, "");
    if (!path) return;

    var tempFile = new File(path);
    if (!tempFile.exists) return;

    // Saving the image needs file access for scripts.
    var allowed = 1;
    try {
        allowed = app.preferences.getPrefAsLong("Main Pref Section v2", "Pref_SCRIPTING_FILE_NETWORK_SECURITY");
    } catch (e) {}
    if (allowed !== 1) {
        alert("Turn on this After Effects setting, then press Alt+Shift+V again:\n\n" +
              "Edit > Preferences > Scripting & Expressions >\n" +
              "Allow Scripts to Write Files and Access Network", "Paste Image");
        return;
    }
    pending.remove();

    // 2. The image goes next to the project, so the project must exist on disk.
    if (!app.project.file) {
        alert("Save the project first so the pasted image can be stored next to it.", "Paste Image");
        if (!app.project.saveWithDialog() || !app.project.file) {
            tempFile.remove();
            return;
        }
    }

    var folder = new Folder(app.project.file.parent.fsName + "/" + SUBFOLDER);
    if (!folder.exists && !folder.create()) {
        tempFile.remove();
        alert("Could not create folder:\n" + folder.fsName, "Paste Image");
        return;
    }

    var base = "Paste_" + stamp();
    var dest = new File(folder.fsName + "/" + base + ".png");
    var n = 2;
    while (dest.exists) {
        dest = new File(folder.fsName + "/" + base + "_" + n + ".png");
        n++;
    }
    if (!tempFile.copy(dest.fsName)) {
        tempFile.remove();
        alert("Could not write:\n" + dest.fsName, "Paste Image");
        return;
    }
    tempFile.remove();

    // 3. Import and place.
    var comp = (app.project.activeItem instanceof CompItem) ? app.project.activeItem : null;

    app.beginUndoGroup("Paste Image");
    try {
        var item = app.project.importFile(new ImportOptions(dest));
        item.parentFolder = findBin(SUBFOLDER);

        if (comp) {
            var selected = comp.selectedLayers;
            var top = null;
            for (var i = 0; i < selected.length; i++) {
                if (!top || selected[i].index < top.index) top = selected[i];
                selected[i].selected = false;
            }
            var layer = comp.layers.add(item);
            layer.startTime = comp.time;
            layer.outPoint = comp.duration;

            // Centered in the comp, scaled proportionally so the whole image fits.
            layer.property("ADBE Transform Group").property("ADBE Position")
                 .setValue([comp.width / 2, comp.height / 2]);
            if (FIT_TO_COMP && item.width > 0 && item.height > 0) {
                var s = Math.min(comp.width / item.width, comp.height / item.height) * 100;
                if (s < 100 || SCALE_UP_SMALL) {
                    layer.property("ADBE Transform Group").property("ADBE Scale").setValue([s, s]);
                }
            }

            if (top) layer.moveBefore(top);
            layer.selected = true;
        }
    } catch (err) {
        alert("Paste Image failed:\n" + err.toString(), "Paste Image");
    } finally {
        app.endUndoGroup();
    }
})();
