import QtQuick
import Yasb
import "../../components" as Local

Local.StatusLabel {
    id: root

    property int scrollStep: 2
    property string mutedText: "Silencio"
    property string unavailableText: "Sin audio"

    text: !audio.available ? unavailableText : audio.muted ? mutedText : "VOL " + audio.volume + "%"
    textColor: audio.muted ? bar.theme.colors.textSecondary : bar.theme.colors.text
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: audio.toggleMute()
    Keys.onSpacePressed: audio.toggleMute()
    Keys.onReturnPressed: audio.toggleMute()

    AudioOutput { id: audio }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: audio.toggleMute()
        onWheel: function(wheel) {
            if (wheel.angleDelta.y !== 0) {
                const steps = wheel.angleDelta.y / 120
                audio.setVolume(Math.round(Math.max(0, Math.min(100, audio.volume + steps * root.scrollStep))))
                wheel.accepted = true
            } else {
                wheel.accepted = false
            }
        }
    }
}
