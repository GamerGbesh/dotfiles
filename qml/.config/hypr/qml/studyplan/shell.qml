import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Study plan viewer. Launch with `studyplan open`.
// Read-only: the plan lives in ~/.local/share/studyplan/plan.json and the
// window reloads when that file changes.
ShellRoot {
    id: root
    property var plan: null
    property string error: ""

    FileView {
        id: file
        path: (Quickshell.env("XDG_DATA_HOME") || (Quickshell.env("HOME") + "/.local/share")) + "/studyplan/plan.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { root.plan = JSON.parse(text()); root.error = ""; }
            catch (e) { root.error = "plan.json is not valid JSON: " + e; }
        }
        onLoadFailed: root.error = "Can't read " + file.path
    }

    PanelWindow {
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "qml-studyplan"
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }

        Rectangle {
            anchors.fill: parent
            color: Theme.backdrop
            MouseArea { anchors.fill: parent; onClicked: Qt.quit() }
        }

        PlanPanel {
            anchors.centerIn: parent
            plan: root.plan
            error: root.error
            onCloseRequested: Qt.quit()
        }
    }
}
