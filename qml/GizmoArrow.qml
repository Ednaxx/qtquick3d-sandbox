import QtQuick
import QtQuick.Shapes

// A gizmo arrow on screen, from the gizmo centre to the tip.
Shape {
    id: root

    required property point from
    required property point to
    required property color color
    property bool highlighted: false

    readonly property real length: Math.hypot(to.x - from.x, to.y - from.y)
    readonly property point along: length > 0 ? Qt.point((to.x - from.x) / length, (to.y - from.y) / length) : Qt.point(0, 0)
    readonly property real head: Math.min(9, length)
    readonly property point back: Qt.point(to.x - along.x * head, to.y - along.y * head)
    readonly property color shade: highlighted ? Qt.lighter(color, 1.3) : color

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.shade
        strokeWidth: 3
        fillColor: "transparent"
        startX: root.from.x
        startY: root.from.y
        PathLine { x: root.back.x; y: root.back.y }
    }

    ShapePath {
        strokeColor: "transparent"
        fillColor: root.shade
        PathPolyline {
            path: [
                root.to,
                Qt.point(root.back.x - root.along.y * root.head / 2, root.back.y + root.along.x * root.head / 2),
                Qt.point(root.back.x + root.along.y * root.head / 2, root.back.y - root.along.x * root.head / 2),
                root.to
            ]
        }
    }
}
