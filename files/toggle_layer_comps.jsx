// toggle_layer_comps.jsx - run by AEPasteImage.ahk on Shift+F7 in Photoshop.
// Same as Window > Layer Comps: shows the panel, or hides it if it is already showing.
#target photoshop

(function () {
    try {
        var ref = new ActionReference();
        ref.putEnumerated(charIDToTypeID("Mn  "), charIDToTypeID("MnIt"), stringIDToTypeID("toggleCompsPalette"));
        var desc = new ActionDescriptor();
        desc.putReference(charIDToTypeID("null"), ref);
        executeAction(charIDToTypeID("slct"), desc, DialogModes.NO);
    } catch (e) {
        alert("Could not toggle the Layer Comps panel:\n" + e);
    }
})();
