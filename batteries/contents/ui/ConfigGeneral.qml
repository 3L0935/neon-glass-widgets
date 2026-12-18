import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    // read-only here: the language is chosen in Appearance
    property string cfg_language
    readonly property Tr l10n: Tr { language: cfg_language }
    property var cfg_hiddenDevices: []
    property string cfg_knownDevices: "{}"
    property alias cfg_showNewDevices: showNew.checked
    property alias cfg_lowThreshold: low.value
    property alias cfg_interval: interval.value
    property alias cfg_showPercent: pct.checked

    readonly property var known: { try { return JSON.parse(cfg_knownDevices || "{}") } catch (e) { return {} } }
    readonly property var ids: Object.keys(known).sort((a, b) => known[a].name.localeCompare(known[b].name))

    function setShown(id, show) {
        const h = (cfg_hiddenDevices || []).filter(x => x !== id)
        if (!show) h.push(id)
        cfg_hiddenDevices = h
    }

    Kirigami.FormLayout {
        // the automatic switch stacks labels over fields even when they fit side by side
        wideMode: width >= Kirigami.Units.gridUnit * 18
        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Detected devices") }

        QQC2.Label {
            visible: page.ids.length === 0
            text: l10n.tr("None yet: turn a wireless device on and it shows up here. Devices stay listed while they are off.")
            opacity: 0.7
        }
        Repeater {
            model: page.ids
            RowLayout {
                required property string modelData
                Kirigami.FormData.label: ({ "mouse": l10n.tr("Mouse:"), "keyboard": l10n.tr("Keyboard:"), "headset": l10n.tr("Headset:"),
                                            "headphones": l10n.tr("Headset:"), "gaming-input": l10n.tr("Controller:") })[page.known[modelData].kind] || l10n.tr("Device:")
                QQC2.CheckBox {
                    text: page.known[modelData].name
                    checked: (page.cfg_hiddenDevices || []).indexOf(modelData) < 0
                    onToggled: page.setShown(modelData, checked)
                }
            }
        }

        Item { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Behavior") }
        QQC2.CheckBox {
            id: showNew
            Kirigami.FormData.label: l10n.tr("New devices:")
            text: l10n.tr("Show them automatically")
        }
        QQC2.CheckBox {
            id: pct
            Kirigami.FormData.label: l10n.tr("Panel:")
            text: l10n.tr("Percentage next to each ring")
        }
        QQC2.SpinBox {
            id: low
            Kirigami.FormData.label: l10n.tr("Low battery below:")
            from: 5; to: 50; stepSize: 5
            textFromValue: v => v + " %"
            valueFromText: t => parseInt(t)
        }
        QQC2.SpinBox {
            id: interval
            Kirigami.FormData.label: l10n.tr("Refresh every:")
            from: 15; to: 600; stepSize: 15
            textFromValue: v => v + " s"
            valueFromText: t => parseInt(t)
        }
    }
}
