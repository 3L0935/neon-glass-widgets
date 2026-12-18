import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property var cfg: Plasmoid.configuration
    property NeonPalette pal: NeonPalette { cfg: Plasmoid.configuration }
    // ring colors: accent above 50 %, secondary 20–50 %, third accent when low
    readonly property color cCyan: pal.accent
    readonly property color cViolet: pal.accent2
    readonly property color cLow: pal.accent3
    readonly property color cText: pal.text
    readonly property color cMuted: pal.muted
    readonly property color cFaint: pal.faint
    readonly property color cTrack: pal.edge
    readonly property string mono: pal.mono
    readonly property string helper: decodeURIComponent(Qt.resolvedUrl("../code/batteries.py").toString().replace("file://", ""))

    property var devices: []          // connected, as last read
    property bool loaded: false
    readonly property var hidden: cfg.hiddenDevices || []
    readonly property var known: { try { return JSON.parse(cfg.knownDevices || "{}") } catch (e) { return {} } }
    readonly property var shown: devices.filter(d => hidden.indexOf(d.id) < 0)

    // ---- data ----------------------------------------------------------
    P5Support.DataSource {
        id: sh
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            disconnectSource(source)
            try {
                const list = JSON.parse(data.stdout).devices || []
                list.sort((a, b) => root.rank(a.kind) - root.rank(b.kind) || a.name.localeCompare(b.name))
                root.remember(list)
                root.devices = list
                root.loaded = true
            } catch (e) {
                console.warn("batteries:", e, data.stderr)
            }
        }
    }
    function refresh() { sh.connectSource("python3 '" + helper + "' # " + Date.now()) }
    Timer {
        interval: Math.max(15, root.cfg.interval) * 1000
        running: true; repeat: true; triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onExpandedChanged: if (root.expanded) root.refresh()

    // keep a list of every device ever seen, so the settings can list them while off
    function remember(list) {
        const k = Object.assign({}, known)
        let changed = false
        const newHidden = []
        for (const d of list) {
            const was = k[d.id]
            if (!was) {
                if (!cfg.showNewDevices) newHidden.push(d.id)
            }
            if (!was || was.name !== d.name || was.kind !== d.kind) {
                k[d.id] = { name: d.name, kind: d.kind }
                changed = true
            }
        }
        if (changed) cfg.knownDevices = JSON.stringify(k)
        if (newHidden.length) cfg.hiddenDevices = hidden.concat(newHidden)
    }
    function toggleHidden(id) {
        const h = hidden.slice()
        const i = h.indexOf(id)
        if (i >= 0) h.splice(i, 1); else h.push(id)
        cfg.hiddenDevices = h
    }

    // ---- helpers -------------------------------------------------------
    function rank(kind) {
        const order = ["mouse", "keyboard", "headset", "headphones", "gaming-input"]
        const i = order.indexOf(kind)
        return i < 0 ? order.length : i
    }
    function icon(kind) {
        const m = { "mouse": "mouse", "touchpad": "mouse", "keyboard": "keyboard",
                    "headset": "headset", "headphones": "headset", "gaming-input": "gamepad" }
        return Qt.resolvedUrl("../icons/ngb-" + (m[kind] || "device") + ".svg")
    }
    function charging(d) { return d.state === "charging" }
    function ringColor(d) {
        if (charging(d) || d.state === "fully-charged") return cCyan
        if (d.level <= cfg.lowThreshold) return cLow
        return d.level <= 50 ? cViolet : cCyan
    }
    function stateText(d) {
        return ({ "charging": pal.tr("charging"), "fully-charged": pal.tr("charged"),
                  "discharging": pal.tr("on battery") })[d.state] || ""
    }

    Plasmoid.status: shown.some(d => d.level <= cfg.lowThreshold && !charging(d))
                     ? PlasmaCore.Types.NeedsAttentionStatus : PlasmaCore.Types.ActiveStatus
    toolTipMainText: pal.tr("Batteries")
    toolTipSubText: shown.length
        ? shown.map(d => d.name + " · " + d.level + " %" + (charging(d) ? " ⚡" : "")).join("\n")
        : (loaded ? pal.tr("No wireless device detected") : pal.tr("Reading…"))

    // ---- one ring ------------------------------------------------------
    component Ring: Item {
        id: ring
        required property var dev
        property real size: 28
        width: size; height: size
        readonly property real sw: Math.max(2, size * 0.09)
        readonly property real r: (size - sw) / 2
        readonly property color col: root.ringColor(dev)

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: root.cTrack; strokeWidth: ring.sw; fillColor: "transparent"
                PathAngleArc { centerX: ring.size / 2; centerY: ring.size / 2; radiusX: ring.r; radiusY: ring.r; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: ring.col; strokeWidth: ring.sw; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: ring.size / 2; centerY: ring.size / 2; radiusX: ring.r; radiusY: ring.r
                    startAngle: -90
                    sweepAngle: 360 * Math.max(0.02, Math.min(1, ring.dev.level / 100))
                    Behavior on sweepAngle { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } }
                }
            }
        }
        Kirigami.Icon {
            anchors.centerIn: parent
            width: Math.round(ring.size * (root.charging(ring.dev) ? 0.38 : 0.44)); height: width
            source: root.charging(ring.dev) ? Qt.resolvedUrl("../icons/ngb-bolt.svg") : root.icon(ring.dev.kind)
            isMask: true
            color: root.charging(ring.dev) ? root.cCyan : (ring.dev.level <= root.cfg.lowThreshold ? root.cLow : root.cText)
        }
    }

    // ---- panel ---------------------------------------------------------
    compactRepresentation: MouseArea {
        id: compact
        readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        readonly property real ringSize: Math.round(Math.max(18, Math.min(32, (vertical ? width : height) * 0.56)))
        Layout.preferredWidth: vertical ? -1 : grid.implicitWidth + 8
        Layout.preferredHeight: vertical ? grid.implicitHeight + 8 : -1
        Layout.minimumWidth: vertical ? -1 : Layout.preferredWidth
        hoverEnabled: true
        onClicked: root.expanded = !root.expanded

        Grid {
            id: grid
            anchors.centerIn: parent
            columns: compact.vertical ? 1 : Math.max(1, root.shown.length)
            spacing: 7
            Repeater {
                model: root.shown
                Row {
                    required property var modelData
                    spacing: 4
                    Ring { dev: modelData; size: compact.ringSize; anchors.verticalCenter: parent.verticalCenter }
                    Text {
                        visible: root.cfg.showPercent && !compact.vertical
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.level
                        color: modelData.level <= root.cfg.lowThreshold ? root.cLow : root.cMuted
                        font { family: root.mono; pixelSize: Math.max(10, compact.ringSize * 0.42) }
                    }
                }
            }
        }
        // nothing to show: a faint placeholder keeps the widget clickable
        Kirigami.Icon {
            visible: root.shown.length === 0
            anchors.centerIn: parent
            width: compact.ringSize * 0.6; height: width
            source: Qt.resolvedUrl("../icons/ngb-device.svg")
            isMask: true; color: root.cFaint
        }
    }

    // ---- popup ---------------------------------------------------------
    fullRepresentation: ColumnLayout {
        id: full
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.preferredHeight: implicitHeight
        spacing: Kirigami.Units.largeSpacing

        // connected first, then devices seen before but not connected now
        readonly property var rows: {
            const now = root.devices.map(d => d.id)
            const off = Object.keys(root.known).filter(id => now.indexOf(id) < 0)
                .map(id => ({ id: id, name: root.known[id].name, kind: root.known[id].kind, level: -1, state: "off" }))
            off.sort((a, b) => root.rank(a.kind) - root.rank(b.kind) || a.name.localeCompare(b.name))
            return root.devices.concat(off)
        }

        RowLayout {
            Layout.fillWidth: true
            Kirigami.Heading { level: 4; text: pal.tr("Batteries"); Layout.fillWidth: true; color: root.cText }
            PlasmaComponents3.ToolButton {
                icon.name: "view-refresh"; display: PlasmaComponents3.AbstractButton.IconOnly
                text: pal.tr("Refresh"); onClicked: root.refresh()
                PlasmaComponents3.ToolTip.text: text; PlasmaComponents3.ToolTip.visible: hovered
            }
        }

        Repeater {
            model: full.rows
            RowLayout {
                id: row
                required property var modelData
                readonly property var d: modelData
                readonly property bool on: d.level >= 0
                readonly property bool isHidden: root.hidden.indexOf(d.id) >= 0
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing
                opacity: on && !isHidden ? 1 : 0.45

                Kirigami.Icon {
                    Layout.preferredWidth: 22; Layout.preferredHeight: 22
                    source: root.icon(row.d.kind); isMask: true; color: root.cText
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        PlasmaComponents3.Label { text: row.d.name; color: root.cText; elide: Text.ElideRight; Layout.fillWidth: true }
                        PlasmaComponents3.Label {
                            visible: row.on
                            text: row.d.level + " %"
                            color: row.d.level <= root.cfg.lowThreshold && !root.charging(row.d) ? root.cLow : root.cText
                            font.family: root.mono
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true; height: 3; radius: 1.5; color: root.cTrack
                        Rectangle {
                            visible: row.on
                            width: parent.width * Math.max(0, row.d.level) / 100; height: 3; radius: 1.5
                            color: row.on ? root.ringColor(row.d) : "transparent"
                        }
                    }
                    PlasmaComponents3.Label {
                        text: row.on ? [root.stateText(row.d), row.d.source].filter(x => x).join(" · ")
                                     : pal.tr("not connected")
                        color: root.cFaint; font.pointSize: Kirigami.Theme.smallFont.pointSize
                    }
                }
                PlasmaComponents3.ToolButton {
                    icon.name: row.isHidden ? "view-hidden" : "view-visible"
                    display: PlasmaComponents3.AbstractButton.IconOnly
                    text: row.isHidden ? pal.tr("Show in the panel") : pal.tr("Hide from the panel")
                    onClicked: root.toggleHidden(row.d.id)
                    PlasmaComponents3.ToolTip.text: text; PlasmaComponents3.ToolTip.visible: hovered
                }
            }
        }
        PlasmaComponents3.Label {
            visible: full.rows.length === 0
            text: root.loaded ? pal.tr("No wireless device detected") : pal.tr("Reading…")
            color: root.cMuted
        }
    }
}
