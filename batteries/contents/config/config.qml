import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory { name: i18n("Devices"); icon: "battery-good"; source: "ConfigGeneral.qml" }
    ConfigCategory { name: i18n("Appearance"); icon: "preferences-desktop-color"; source: "ConfigAppearance.qml" }
}
