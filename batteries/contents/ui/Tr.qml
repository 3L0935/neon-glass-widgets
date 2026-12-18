import QtQuick
import "translations.js" as T

// Interface language of the Neon Glass widgets. `language` empty = follow the
// system, else a code such as "fr". Unknown strings and languages stay in English.
QtObject {
    property string language: ""
    readonly property string code: (language || Qt.locale().name).split(/[_.@-]/)[0].toLowerCase()
    readonly property var strings: T.languages[code] || ({})
    function tr(s) { return strings[s] || s }
}
