import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string profile: "balanced"
    required property color color
    implicitWidth: 24
    implicitHeight: 24
    readonly property var paths: ({
        saver: "M20 3C10 3 4 6 4 12a7 7 0 0 0 7 7c6 0 9-6 9-16Z M3 21L15 9 M9 15v-5 M9 15h5",
        balanced: "M12 3v18 M5 21h14 M4 6h16 M5 6l-3 8c0 4 6 4 6 0L5 6Z M19 6l-3 8c0 4 6 4 6 0l-3-8Z",
        performance: "M4.5 16.5c-1.5 1.3-2 5-2 5s3.7-.5 5-2 M12 15l-3-3c2-6 7-10 13-10 0 6-4 11-10 13Z M9 12H4s.5-3 2-4c1.6-1.1 5 0 5 0 M12 15v5s3-.5 4-2c1.1-1.6 0-5 0-5 M17 5.5a1.5 1.5 0 1 1 0 3 1.5 1.5 0 1 1 0-3"
    })
    Shape {
        anchors.centerIn: parent
        width: 24; height: 24
        scale: Math.min(root.width, root.height) / 24
        ShapePath {
            strokeColor: root.color
            strokeWidth: 1.7
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.paths[root.profile] || root.paths.balanced }
        }
    }
}
