import QtQuick
import QtQuick.Shapes

// A gizmo rotation ring on screen, drawn as a line through its projected points.
Shape {
    id: root

    required property list<point> points
    required property color color

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        strokeColor: root.color
        strokeWidth: 2
        fillColor: "transparent"
        PathPolyline { path: root.points }
    }
}
