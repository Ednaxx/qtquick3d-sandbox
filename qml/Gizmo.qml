pragma ComponentBehavior: Bound

import QtQuick
import QtQuick3D
import QtQuick.Shapes

// Three arrows along the scene axes, drawn over the view at the target's position.
Item {
    id: root

    required property View3D view
    property Model target: null

    // Arrow length as a fraction of the distance to the camera, so the arrows keep their size on screen.
    property real size: 0.2

    readonly property list<vector3d> axes: [Qt.vector3d(1, 0, 0), Qt.vector3d(0, 1, 0), Qt.vector3d(0, 0, 1)]
    readonly property list<color> colors: ["#e04848", "#48c048", "#4878e0"]

    readonly property var points: {
        // mapFrom3DScene() has no change signal, so read what the projection depends on.
        view.camera.sceneTransform
        view.width
        view.height

        if (!target) {
            return []
        }
        const origin = target.scenePosition
        const length = view.mapFrom3DScene(origin).z * size
        const scene = [origin].concat(axes.map(axis => origin.plus(axis.times(length))))
        return scene.map(point => view.mapFrom3DScene(point))
    }

    Repeater {
        model: root.points.length > 0 ? root.axes.length : 0

        Shape {
            id: arrow

            required property int index

            readonly property point from: Qt.point(root.points[0].x, root.points[0].y)
            readonly property point to: Qt.point(root.points[index + 1].x, root.points[index + 1].y)

            // Arrow head: a triangle at the tip, pointing along the arrow on screen.
            readonly property real length: Math.hypot(to.x - from.x, to.y - from.y)
            readonly property point along: length > 0 ? Qt.point((to.x - from.x) / length, (to.y - from.y) / length) : Qt.point(0, 0)
            readonly property point back: Qt.point(to.x - along.x * 12, to.y - along.y * 12)

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: root.colors[arrow.index]
                strokeWidth: 3
                fillColor: "transparent"
                startX: arrow.from.x
                startY: arrow.from.y
                PathLine { x: arrow.back.x; y: arrow.back.y }
            }

            ShapePath {
                strokeColor: "transparent"
                fillColor: root.colors[arrow.index]
                PathPolyline {
                    path: [
                        arrow.to,
                        Qt.point(arrow.back.x - arrow.along.y * 6, arrow.back.y + arrow.along.x * 6),
                        Qt.point(arrow.back.x + arrow.along.y * 6, arrow.back.y - arrow.along.x * 6),
                        arrow.to
                    ]
                }
            }
        }
    }
}
