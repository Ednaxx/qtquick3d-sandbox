pragma ComponentBehavior: Bound

import QtQuick
import QtQuick3D
import QtQuick.Shapes

// Three arrows along the scene axes, drawn over the view at the target's position.
// Dragging an arrow with a plain left press moves the target along that axis.
Item {
    id: root

    required property View3D view
    property Model target: null

    // Arrow length as a fraction of the distance to the camera, so the arrows keep their size on screen.
    property real size: 0.15

    readonly property list<vector3d> axes: [Qt.vector3d(1, 0, 0), Qt.vector3d(0, 1, 0), Qt.vector3d(0, 0, 1)]
    readonly property list<color> colors: ["#e04848", "#48c048", "#4878e0"]

    // Index into axes of the arrow under the cursor, and of the one being dragged; -1 for none.
    property int hovered: -1
    property int dragAxis: -1
    readonly property int highlighted: dragAxis >= 0 ? dragAxis : hovered

    property vector3d dragStart   // target position at press
    property real dragStartS      // cursor position along the axis at press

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

        // Points behind the camera project mirrored onto the screen, so hide the gizmo instead.
        const camera = view.camera
        if (scene.some(point => point.minus(camera.scenePosition).dotProduct(camera.forward) <= 0)) {
            return []
        }
        return scene.map(point => view.mapFrom3DScene(point))
    }

    // Index of the arrow within 8 px of (x, y), or -1.
    function axisAt(x: real, y: real): int {
        let best = -1
        let bestDistance = 8
        for (let i = 0; i < axes.length && points.length > 0; ++i) {
            const distance = GizmoMath.distanceToSegment(Qt.point(x, y), Qt.point(points[0].x, points[0].y), Qt.point(points[i + 1].x, points[i + 1].y))
            if (distance < bestDistance) {
                best = i
                bestDistance = distance
            }
        }
        return best
    }

    // Cursor position along the axis through dragStart, in scene units. NaN if the axis points at the camera,
    // or if that position is behind the camera or more than 20 times farther away than dragStart.
    // The cursor is first moved onto the axis on screen, so dragging sideways does not move the target.
    function axisParameter(axis: int, x: real, y: real): real {
        // The axis on screen, through the start position and the arrow tip.
        const s0 = view.mapFrom3DScene(dragStart)
        const s1 = view.mapFrom3DScene(dragStart.plus(axes[axis].times(s0.z * size)))
        const onAxis = GizmoMath.projectOntoLine(Qt.point(x, y), Qt.point(s0.x, s0.y), Qt.point(s1.x, s1.y))
        if (isNaN(onAxis.x)) {
            return NaN
        }

        // Ray from the camera through that screen point; mapTo3DScene's z is the distance from the camera.
        const near = view.mapTo3DScene(Qt.vector3d(onAxis.x, onAxis.y, 0))
        const far = view.mapTo3DScene(Qt.vector3d(onAxis.x, onAxis.y, s0.z))
        const s = GizmoMath.closestOnAxis(near, far.minus(near), dragStart, axes[axis])
        // Near the axis's vanishing point the crossing runs off towards infinity.
        if (view.mapFrom3DScene(dragStart.plus(axes[axis].times(s))).z > 20 * s0.z) {
            return NaN
        }
        return s
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.target !== null
        hoverEnabled: true
        preventStealing: true

        onPressed: mouse => {
            const axis = mouse.modifiers === Qt.NoModifier ? root.axisAt(mouse.x, mouse.y) : -1
            if (axis < 0) {
                mouse.accepted = false
                return
            }
            root.dragStart = root.target.position
            const s = root.axisParameter(axis, mouse.x, mouse.y)
            if (isNaN(s)) {
                mouse.accepted = false
                return
            }
            root.dragStartS = s
            root.dragAxis = axis
        }

        onPositionChanged: mouse => {
            if (root.dragAxis < 0) {
                root.hovered = root.axisAt(mouse.x, mouse.y)
                return
            }
            const s = root.axisParameter(root.dragAxis, mouse.x, mouse.y)
            if (!isNaN(s)) {
                root.target.position = root.dragStart.plus(root.axes[root.dragAxis].times(s - root.dragStartS))
            }
        }

        onExited: root.hovered = -1
        onReleased: mouse => {
            root.dragAxis = -1
            root.hovered = root.axisAt(mouse.x, mouse.y)
        }
        onCanceled: root.dragAxis = -1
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
            // Shorter heads on short arrows, so the head never reaches past the centre.
            readonly property real head: Math.min(9, length)
            readonly property point back: Qt.point(to.x - along.x * head, to.y - along.y * head)
            readonly property color color: index === root.highlighted ? Qt.lighter(root.colors[index], 1.3) : root.colors[index]

            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: arrow.color
                strokeWidth: 3
                fillColor: "transparent"
                startX: arrow.from.x
                startY: arrow.from.y
                PathLine { x: arrow.back.x; y: arrow.back.y }
            }

            ShapePath {
                strokeColor: "transparent"
                fillColor: arrow.color
                PathPolyline {
                    path: [
                        arrow.to,
                        Qt.point(arrow.back.x - arrow.along.y * arrow.head / 2, arrow.back.y + arrow.along.x * arrow.head / 2),
                        Qt.point(arrow.back.x + arrow.along.y * arrow.head / 2, arrow.back.y - arrow.along.x * arrow.head / 2),
                        arrow.to
                    ]
                }
            }
        }
    }
}
