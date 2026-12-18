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
    property string cfg_rightLabel
    property alias cfg_use24h: use24h.checked
    property alias cfg_showSeconds: showSeconds.checked
    property alias cfg_locale: locale.text
    property alias cfg_dateFormat: dateFormat.text
    property alias cfg_lowercaseDate: lowercaseDate.checked
    property alias cfg_showWeekDay: showWeekDay.checked
    property alias cfg_digitsFont: digitsFont.text
    property alias cfg_digitsWeight: digitsWeight.value
    property alias cfg_showSun: showSun.checked
    property real cfg_latitude
    property real cfg_longitude
    property alias cfg_showTicks: showTicks.checked
    property alias cfg_showZones: showZones.checked
    property alias cfg_zones: zones.text

    Kirigami.FormLayout {
        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Header") }
        QQC2.TextField { id: title; Kirigami.FormData.label: l10n.tr("Title:") }
        QQC2.ComboBox {
            Kirigami.FormData.label: l10n.tr("Right label:")
            textRole: "text"; valueRole: "value"
            model: [
                { text: l10n.tr("Daylight / night"), value: "sun" },
                { text: l10n.tr("Date"), value: "date" },
                { text: l10n.tr("None"), value: "none" }
            ]
            Component.onCompleted: currentIndex = Math.max(0, indexOfValue(cfg_rightLabel))
            onActivated: cfg_rightLabel = currentValue
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Time") }
        QQC2.CheckBox { id: use24h; Kirigami.FormData.label: l10n.tr("Format:"); text: l10n.tr("24-hour clock (click the time to switch)") }
        QQC2.CheckBox { id: showSeconds; text: l10n.tr("Show the seconds") }
        QQC2.TextField {
            id: digitsFont
            Kirigami.FormData.label: l10n.tr("Digits font:")
            placeholderText: l10n.tr("Numbers font from Appearance")
        }
        QQC2.SpinBox { id: digitsWeight; Kirigami.FormData.label: l10n.tr("Digits weight:"); from: 100; to: 900; stepSize: 100 }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Date") }
        QQC2.TextField { id: locale; Kirigami.FormData.label: l10n.tr("Date language:"); placeholderText: l10n.tr("Same as the interface (e.g. en_US, fr_FR)") }
        QQC2.TextField { id: dateFormat; Kirigami.FormData.label: l10n.tr("Date format:") }
        QQC2.Label {
            text: l10n.tr("Qt format: ddd = short day, dddd = day, MMM = short month, MMMM = month, d = day number, yyyy = year.")
            font: Kirigami.Theme.smallFont; opacity: 0.7; wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.CheckBox { id: lowercaseDate; text: l10n.tr("Lowercase") }
        QQC2.CheckBox { id: showWeekDay; text: l10n.tr("Show the week number") }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Sun path") }
        QQC2.CheckBox { id: showSun; Kirigami.FormData.label: l10n.tr("Show:"); text: l10n.tr("Sun path over the day") }
        QQC2.TextField {
            Kirigami.FormData.label: l10n.tr("Latitude:")
            enabled: showSun.checked
            text: cfg_latitude
            validator: DoubleValidator { bottom: -90; top: 90; notation: DoubleValidator.StandardNotation }
            onTextEdited: if (acceptableInput) cfg_latitude = parseFloat(text.replace(",", "."))
        }
        QQC2.TextField {
            Kirigami.FormData.label: l10n.tr("Longitude:")
            enabled: showSun.checked
            text: cfg_longitude
            validator: DoubleValidator { bottom: -180; top: 180; notation: DoubleValidator.StandardNotation }
            onTextEdited: if (acceptableInput) cfg_longitude = parseFloat(text.replace(",", "."))
        }
        QQC2.Label {
            text: l10n.tr("Decimal degrees, east and north positive. Sunrise and sunset are computed locally.")
            font: Kirigami.Theme.smallFont; opacity: 0.7; wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }

        Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: l10n.tr("Bottom") }
        QQC2.CheckBox { id: showTicks; Kirigami.FormData.label: l10n.tr("Show:"); text: l10n.tr("Seconds strip") }
        QQC2.CheckBox { id: showZones; text: l10n.tr("World times") }
        QQC2.TextField {
            id: zones
            Kirigami.FormData.label: l10n.tr("Time zones:")
            enabled: showZones.checked
            Layout.minimumWidth: Kirigami.Units.gridUnit * 22
        }
        QQC2.Label {
            text: l10n.tr("Comma separated, Area/City=LABEL, for example: Europe/London=LDN, Asia/Tokyo=TYO, UTC")
            font: Kirigami.Theme.smallFont; opacity: 0.7; wrapMode: Text.WordWrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        }
    }
}
