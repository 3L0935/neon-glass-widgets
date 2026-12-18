import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    // read-only here: the language is chosen in Appearance
    property string cfg_language
    readonly property Tr l10n: Tr { language: cfg_language }
    property alias cfg_title: title.text
    property alias cfg_showHostname: showHostname.checked
    property alias cfg_showUptime: showUptime.checked
    property alias cfg_gpuIndex: gpuIndex.value
    property alias cfg_showGpu: showGpu.checked
    property alias cfg_showLoadGraph: showLoadGraph.checked
    property alias cfg_historySeconds: historySeconds.value
    property alias cfg_showRam: showRam.checked
    property alias cfg_cpuShowTemp: cpuShowTemp.checked
    property alias cfg_gpuShowTemp: gpuShowTemp.checked
    property alias cfg_showVram: showVram.checked

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Header") }
        QQC2.TextField { id: title; Kirigami.FormData.label: l10n.tr("Title:") }
        QQC2.CheckBox { id: showHostname; text: l10n.tr("Show the host name") }
        QQC2.CheckBox { id: showUptime; text: l10n.tr("Show the uptime") }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Sections") }
        QQC2.CheckBox { id: showGpu; Kirigami.FormData.label: l10n.tr("Show:"); text: l10n.tr("GPU ring") }
        QQC2.CheckBox { id: showLoadGraph; text: l10n.tr("Load history graph") }
        QQC2.CheckBox { id: showRam; text: l10n.tr("RAM bar") }
        QQC2.CheckBox { id: showVram; text: l10n.tr("VRAM bar"); enabled: showGpu.checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Rings") }
        QQC2.CheckBox { id: cpuShowTemp; Kirigami.FormData.label: l10n.tr("Big number:"); text: l10n.tr("CPU temperature instead of usage (or click the ring)") }
        QQC2.CheckBox { id: gpuShowTemp; text: l10n.tr("GPU temperature instead of usage"); enabled: showGpu.checked }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Sensors") }
        QQC2.SpinBox {
            id: gpuIndex
            Kirigami.FormData.label: l10n.tr("GPU:")
            from: 0; to: 7
            textFromValue: (v) => "gpu" + v
            valueFromText: (t) => parseInt(t.replace("gpu", "")) || 0
        }
        QQC2.Label {
            text: l10n.tr("Same numbering as System Monitor (gpu0 is usually your main GPU).")
            font: Kirigami.Theme.smallFont; opacity: 0.7
        }
        QQC2.SpinBox { id: historySeconds; Kirigami.FormData.label: l10n.tr("Graph length (seconds):"); from: 20; to: 300; stepSize: 10 }
    }
}
