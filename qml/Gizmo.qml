pragma ComponentBehavior: Bound

import QtQuick
import QtQuick3D
import QtQuick.Shapes

// Three arrows along the scene axes and a rotation ring around each.
// Dragging an arrow with a plain left press moves the target along that axis.
// Dragging the ring rotates the target around that axis.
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

    readonly property var rings: {
        if (points.length === 0) {
            return []
        }
        const origin = target.scenePosition
        const radius = 0.8 * view.mapFrom3DScene(origin).z * size
        const camera = view.camera
        const eye = camera.scenePosition.minus(origin).normalized()
        const segments = 48
        const scene = axes.map((axis, i) => {
            // Two directions spanning the ring's plane.
            const u = axes[(i + 1) % 3]
            const v = axes[(i + 2) % 3]
            const a = eye.dotProduct(u)
            const b = eye.dotProduct(v)
            // The front half is centred on the camera's direction within the plane. It widens to the full ring
            // as the ring turns to face the camera, where no part of it is behind the centre.
            const middle = Math.atan2(b, a)
            const half = Math.acos(Math.max(-1, -0.05 / Math.hypot(a, b)))
            const ring = []
            for (let k = 0; k <= segments; ++k) {
                const angle = middle - half + 2 * half * k / segments
                ring.push(origin.plus(u.times(radius * Math.cos(angle))).plus(v.times(radius * Math.sin(angle))))
            }
            return ring
        })
        if (scene.some(ring => ring.some(point => point.minus(camera.scenePosition).dotProduct(camera.forward) <= 0))) {
            return []
        }
        return scene.map(ring => ring.map(point => {
            const p = view.mapFrom3DScene(point)
            return Qt.point(p.x, p.y)
        }))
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

    // Cursor position along the axis through dragStart, in scene units. Returns NaN if the axis points at the camera,
    // or if that position is behind the camera, or more than 20 times farther away than dragStart.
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
        model: root.rings.length

        GizmoRing {
            required property int index

            anchors.fill: parent
            points: root.rings[index]
            color: root.colors[index]
        }
    }

    Repeater {
        model: root.points.length > 0 ? root.axes.length : 0

        GizmoArrow {
            required property int index

            anchors.fill: parent
            from: Qt.point(root.points[0].x, root.points[0].y)
            to: Qt.point(root.points[index + 1].x, root.points[index + 1].y)
            color: root.colors[index]
            highlighted: index === root.highlighted
        }
    }
}
