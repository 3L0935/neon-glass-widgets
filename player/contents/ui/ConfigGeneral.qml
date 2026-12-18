import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    // read-only here: the language is chosen in Appearance
    property string cfg_language
    readonly property Tr l10n: Tr { language: cfg_language }
    property alias cfg_title: title.text
    property alias cfg_showSourceSwitcher: showSourceSwitcher.checked
    property alias cfg_iconStyle: iconStyle.currentIndex
    property alias cfg_volumeStep: volumeStep.value
    property alias cfg_fineVolumeStep: fineVolumeStep.value
    property alias cfg_musicCli: musicCli.checked
    property alias cfg_helperCommand: helperCommand.text
    property alias cfg_tuiCommand: tuiCommand.text
    property alias cfg_showUpNext: showUpNext.checked
    property alias cfg_panelFrame: panelFrame.checked

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Card") }
        QQC2.TextField { id: title; Kirigami.FormData.label: l10n.tr("Title:") }
        QQC2.CheckBox { id: showSourceSwitcher; text: l10n.tr("Show the player switcher when several players run") }
        QQC2.CheckBox { id: panelFrame; text: l10n.tr("Glass frame behind the panel version") }
        QQC2.ComboBox {
            id: iconStyle
            Kirigami.FormData.label: l10n.tr("Icons:")
            model: [l10n.tr("Automatic (Nerd Font if installed)"), l10n.tr("Nerd Font glyphs"), l10n.tr("Icon theme")]
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Volume") }
        QQC2.SpinBox { id: volumeStep; Kirigami.FormData.label: l10n.tr("Wheel step (%):"); from: 1; to: 25 }
        QQC2.SpinBox { id: fineVolumeStep; Kirigami.FormData.label: l10n.tr("Shift + wheel step (%):"); from: 1; to: 10 }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("music-cli") }
        QQC2.CheckBox { id: musicCli; text: l10n.tr("Enable music-cli integration") }
        QQC2.Label {
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont; opacity: 0.7
            text: l10n.tr("Adds playlist shortcuts, a playlist browser, like and reshuffle buttons and the up-next list for the music-cli player. Needs the scripts from extras/music-cli (see the README).")
        }
        QQC2.TextField { id: helperCommand; enabled: musicCli.checked; Kirigami.FormData.label: l10n.tr("Helper command:") }
        QQC2.TextField { id: tuiCommand; enabled: musicCli.checked; Kirigami.FormData.label: l10n.tr("Open the TUI with:") }
        QQC2.CheckBox { id: showUpNext; enabled: musicCli.checked; text: l10n.tr("Show the up-next list") }
    }
}
