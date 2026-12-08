import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

// The bar window of one output: bottom layer, 24 px exclusive zone, never
// unmapped (docs/SPEC.md sections 2 and 3). Workspaces and mode on the
// left, the clock centered on the output, the tray on the right.
PanelWindow {
    id: win

    required property ShellScreen modelData
    // The output's name. modelData turns null while the window is torn down
    // after an unplug.
    readonly property string output: modelData?.name ?? ""
    readonly property alias tray: tray
    readonly property alias clock: clock
    readonly property alias mode: mode

    // True while the overlay of this output shows a note (set in shell.qml).
    // The mode name then elides if the note would get less than noteMinimum.
    property bool noteOpen: false
    readonly property int noteMinimum: 600
    // The bounds of the note's center span (docs/SPEC.md section 4): the
    // end of the left section and the start of the tray, 8 px gap each.
    // Both come from the items' own widths, never from a Row's width: a Row
    // lays out only when its window draws a frame, and a window on an
    // output that gets no frames kept the old width (#1).
    readonly property real leftEnd: mode.visible ? mode.x + mode.width : workspaces.contentWidth
    readonly property real trayStart: width - 7 - tray.contentWidth
    // Where the pointer last moved on the bar (Q21). A note that opens
    // under a resting pointer pauses at once: the overlay gets no pointer
    // enter until the pointer moves, but the bar still holds it then.
    readonly property bool pointerOn: pointer.hovered
    readonly property real pointerX: pointer.point.position.x

    // For tests (`debug state`): the serial number given at creation (in
    // shell.qml), how often a backing window was connected, and how often
    // it stopped being visible. The bar is never unmapped, so the last two
    // keep their values from creation: Quickshell connects a new window
    // twice (once after a hot reload, which hands the old window over),
    // and hides stays at 0.
    property int serial: 0
    property int connects: 0
    property int hides: 0
    onWindowConnected: connects += 1
    onBackingWindowVisibleChanged: {
        if (!backingWindowVisible)
            hides += 1;
    }

    screen: modelData
    anchors {
        left: true
        right: true
        bottom: true
    }
    implicitHeight: Theme.barHeight
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: Theme.barHeight
    color: Theme.base00

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    HoverHandler {
        id: pointer
    }

    // A press on the bar outside the tray closes tray menus: their grab
    // ignores bar's own surfaces (M7). The handler takes a passive grab
    // only, so the press still reaches the workspace buttons and the clock (a
    // TapHandler here swallowed them).
    Item {
        anchors.fill: parent
        z: 1

        PointHandler {
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            onActiveChanged: {
                if (active && tray.menuOpen && (point.position.x < tray.x || point.position.x >= tray.x + tray.width))
                    tray.closeMenus();
            }
        }
    }

    // Issue #1 (a note seen over the workspace buttons, not reproduced in
    // the nested session): the left section measured from the buttons' own
    // widths, without the Row's layout pass, for NoteView.checkSpan().
    function leftExtent(): var {
        let sum = 0;
        const names = [];
        for (const c of workspaces.children) {
            if (c.modelData !== undefined && c.visible) {
                sum += c.width;
                names.push(c.modelData.name);
            }
        }
        return {
            row: workspaces.width,
            sum: sum,
            names: names,
            mode: mode.visible ? mode.width : 0,
            leftEnd: leftEnd
        };
    }

    Workspaces {
        id: workspaces
        output: win.output
    }

    // waybar: 4 px margin after the workspaces, 2 px between modules.
    Mode {
        id: mode
        x: workspaces.contentWidth + 6
        // Depends on the tray and its own x only, never on its width.
        maxWidth: win.noteOpen ? win.trayStart - 8 - win.noteMinimum - 8 - x : -1
    }

    Clock {
        id: clock
        x: Math.round((win.width - width) / 2)
    }

    // waybar: the tray box has 7 px padding on both sides.
    Tray {
        id: tray
        output: win.output
        anchors.right: parent.right
        anchors.rightMargin: 7
    }
}
