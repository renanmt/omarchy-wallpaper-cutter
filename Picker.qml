import QtQuick
import QtQuick.Dialogs
import Quickshell

// Native dialogs belong to this short-lived process, never the desktop shell.
ShellRoot {
    id: root
    property bool finished: false
    property string mode: Quickshell.env("WALLPAPER_CUTTER_PICKER_MODE")
    property string initialFolder: Quickshell.env("WALLPAPER_CUTTER_PICKER_FOLDER") || "file://" + Quickshell.env("HOME") + "/Pictures"
    function finish(url) {
        if (finished) return;
        finished = true;
        // Some Qt 6.12 portal selections arrive as a plain path; the parent expects a file URL.
        var value = url.toString();
        if (value.charAt(0) === "/") value = "file://" + encodeURI(value);
        console.log("WALLPAPER_CUTTER_PICKER_RESULT " + JSON.stringify({url: value}));
        Qt.quit();
    }
    function openDialog() {
        if (mode === "image") imageDialog.open();
        else if (mode === "export") exportDialog.open();
        else if (mode === "import") importDialog.open();
    }
    FileDialog {
        id: imageDialog
        title: "Choose a wallpaper"
        currentFolder: root.initialFolder
        nameFilters: ["Images (*.png *.jpg *.jpeg *.webp *.bmp *.tif *.tiff)"]
        onAccepted: root.finish(selectedFile)
        onRejected: root.finish("")
    }
    FileDialog {
        id: importDialog
        title: "Import an exported cut"
        currentFolder: root.initialFolder
        nameFilters: ["Wallpaper cut (layout.json)"]
        onAccepted: root.finish(selectedFile)
        onRejected: root.finish("")
    }
    FileDialog {
        id: exportDialog
        title: "Export wallpapers"
        fileMode: FileDialog.SaveFile
        acceptLabel: "Export"
        // Existing cuts are preserved using a numbered folder name.
        options: FileDialog.DontConfirmOverwrite
        currentFolder: root.initialFolder
        selectedFile: root.initialFolder.replace(/\/$/, "") + "/" + encodeURIComponent(Quickshell.env("WALLPAPER_CUTTER_EXPORT_NAME") || "cut-wallpaper")
        onAccepted: root.finish(selectedFile)
        onRejected: root.finish("")
    }
    // qtengine resolves the portal asynchronously; wait before opening the native dialog.
    Timer {
        interval: 250
        running: true
        onTriggered: {
            if (root.mode === "image" || root.mode === "export" || root.mode === "import") root.openDialog();
            else Qt.quit();
        }
    }
}
