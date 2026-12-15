import QtQuick
import QtQuick.Shapes

Item {
    id: root
    property string condition: "cloudyDay"
    required property color color
    implicitWidth: 56
    implicitHeight: 56
    readonly property bool sunny: condition === "sunnyDay" || condition === "clearNight"
    Shape {
        anchors.centerIn: parent
        width: 48; height: 48
        scale: Math.min(root.width, root.height) / 48
        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg {
                path: root.sunny
                    ? "M24 13a11 11 0 1 1 0 22 11 11 0 1 1 0-22 M24 3v4 M24 41v4 M3 24h4 M41 24h4 M9 9l3 3 M36 36l3 3 M9 39l3-3 M36 12l3-3"
                    : "M12 36C1 36 1 20 12 20c0-15 23-17 25 0 13 1 13 16 1 16H12Z"
            }
        }
        ShapePath {
            strokeColor: root.color
            strokeWidth: 2
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathSvg {
                path: root.condition.startsWith("rain") || root.condition.startsWith("drizzle")
                    ? "M15 41l-2 4 M25 41l-2 4 M35 41l-2 4" : ""
            }
        }
    }
}
