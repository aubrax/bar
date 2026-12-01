import QtQuick
import qs.services
import "../services/ModeName.js" as ModeName

// The sway binding mode, hidden in "default" (docs/SPEC.md section 3).
// The name shows in full, except while a note would otherwise get less
// than 600 px of the center span: the bar then sets `maxWidth` and the
// name elides on the right.
//
// A name with color chips (`@base08:r`, services/ModeName.js) is drawn as a
// row instead: plain parts like the label, each chip its text in
// `Theme.onFill` on its palette color, inset 3 px. Such a row cannot elide:
// it is cut at the box's edge while a note limits the width.
Rectangle {
    id: root

    // Width limit in px, negative for none.
    property real maxWidth: -1
    readonly property bool chips: ModeName.hasChips(Sway.mode)
    readonly property real fullWidth: Math.max(20, (chips ? row.implicitWidth : label.implicitWidth) + 14)
    // From the widths, not `label.truncated`: a Text that was hidden (in
    // "default", or empty while chips showed) can keep a stale `truncated`.
    readonly property bool elided: fullWidth > width

    visible: Sway.mode !== "default"
    color: Theme.base04
    implicitWidth: maxWidth < 0 ? fullWidth : Math.max(20, Math.min(fullWidth, Math.floor(maxWidth)))
    implicitHeight: Theme.barHeight
    clip: chips

    BarText {
        id: label
        visible: !root.chips
        x: 7
        width: root.width - 14
        text: root.chips ? "" : Sway.mode
        // base00 on base04 (M7): 7.3:1 dark, 7.0:1 light (Modus). waybar's
        // base07 gave 1.9 and 2.5:1 under base16 Default.
        color: Theme.base00
        font.italic: true
        elide: Text.ElideRight
    }

    Row {
        id: row
        visible: root.chips
        x: 7

        Repeater {
            model: root.chips ? ModeName.parts(Sway.mode) : []

            delegate: Item {
                id: part

                required property var modelData
                readonly property bool chip: modelData.slot !== ""

                implicitWidth: text.implicitWidth + (chip ? 8 : 0)
                implicitHeight: Theme.barHeight

                Rectangle {
                    visible: part.chip
                    y: 3
                    width: parent.width
                    height: parent.height - 6
                    color: part.chip ? Theme[part.modelData.slot] : "transparent"
                }

                BarText {
                    id: text
                    x: part.chip ? 4 : 0
                    // No-break spaces: Text drops trailing spaces from its
                    // width, which would close the gaps between chips.
                    text: part.modelData.text.replace(/ /g, " ")
                    color: part.chip ? Theme.onFill : Theme.base00
                    font.italic: true
                }
            }
        }
    }
}
