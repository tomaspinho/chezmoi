import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

// The workspace strip: a fixed 1..count run of clickable numbers, plus any
// workspace beyond that range which currently exists.
//
// The 1..count run is deliberately fixed rather than driven off
// Hyprland.workspaces, so it never reflows as workspaces come and go and an
// empty workspace still has somewhere to click. Existence only changes a
// number's colour. Workspaces outside that range (e.g. 7) appear only while
// Hyprland has them, and drop out again once Hyprland destroys them.
Row {
    id: workspaces


    property int count: 4

    // Workspaces keep their own spacing so they read as one group and don't
    // inherit the (wider) gap the bar uses between status items.
    spacing: 5

    // Ids to show: the fixed 1..count run, then any existing extras in order.
    // Special workspaces have negative ids and are left out.
    readonly property var ids: {
        const fixed = Array.from({ length: count }, (_, i) => i + 1);
        const extra = Hyprland.workspaces.values
            .map(w => w.id)
            .filter(id => id > count);
        const focused = Hyprland.focusedWorkspace?.id ?? 0;
        if (focused > count && !extra.includes(focused))
            extra.push(focused);
        return fixed.concat(extra.sort((a, b) => a - b));
    }

    Repeater {
        model: workspaces.ids

        RowLayout {
            id: entry
            required property int index
            required property int modelData

            readonly property int wsId: entry.modelData

            Text {
                // Non-null once the workspace actually exists, i.e. once
                // something has been opened on it.
                readonly property var ws:
                    Hyprland.workspaces.values.find(w => w.id === entry.wsId)
                readonly property bool isActive:
                    Hyprland.focusedWorkspace?.id === entry.wsId

                text: entry.wsId
                color: isActive ? Theme.colCyan
                    : ws ? Theme.colBlue
                    : Theme.colMuted
                font { family: Theme.fontFamily; pixelSize: Theme.fontSize }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch(
                        `hl.dsp.focus({ workspace = ${entry.wsId} })`)
                }
            }

            // Rules go *between* numbers, so the last one has none.
            BarSeparator {
                visible: entry.index < workspaces.ids.length - 1
            }
        }
    }
}
