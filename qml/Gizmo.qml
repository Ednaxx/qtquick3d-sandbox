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

    // The handle under the cursor, and the one being dragged: 0 to 2 are the arrows and 3 to 5 the rings,
    // each in the order of axes; -1 for none.
    property int hovered: -1
    property int active: -1
    readonly property int highlighted: active >= 0 ? active : hovered

    property vector3d dragStart         // target scene position at press, for arrows
    property real dragStartS            // cursor position along the axis at press, for arrows
    property quaternion rotationStart   // target rotation at press, for rings
    property point dragCursor           // cursor at the last move, for rings
    property real dragAngle             // degrees swept on screen since the press, for rings
    property real dragSign              // 1 or -1: which way the target turns for a clockwise sweep, for rings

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

    // The handles can move under a still cursor, when the camera or the target changes. rings updates after points,
    // so this sees both up to date.
    onRingsChanged: {
        if (active < 0) {
            hovered = mouseArea.containsMouse ? handleAt(mouseArea.mouseX, mouseArea.mouseY) : -1
        }
    }

    // The handle closest to (x, y) within 8 px, or -1.
    function handleAt(x: real, y: real): int {
        if (points.length === 0) {
            return -1
        }
        const cursor = Qt.point(x, y)
        const centre = Qt.point(points[0].x, points[0].y)
        const distances = axes.map((axis, i) => GizmoMath.distanceToSegment(cursor, centre, Qt.point(points[i + 1].x, points[i + 1].y)))
            .concat(rings.map(ring => GizmoMath.distanceToPolyline(cursor, ring)))
        let best = -1
        let bestDistance = 8
        for (let i = 0; i < distances.length; ++i) {
            if (distances[i] < bestDistance) {
                best = i
                bestDistance = distances[i]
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

    // Puts the target back as it was at the press and ends the drag.
    function cancel() {
        if (active < 0) {
            return
        }
        if (active < axes.length) {
            target.position = target.parent.mapPositionFromScene(dragStart)
        } else {
            target.rotation = rotationStart
        }
        active = -1
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.target !== null
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        hoverEnabled: true
        preventStealing: true

        onPressed: mouse => {
            // Outside a drag, a right-click is for the camera.
            if (mouse.button === Qt.RightButton) {
                if (root.active >= 0) {
                    root.cancel()
                } else {
                    mouse.accepted = false
                }
                return
            }
            const handle = mouse.modifiers === Qt.NoModifier ? root.handleAt(mouse.x, mouse.y) : -1
            if (handle < 0) {
                mouse.accepted = false
                return
            }
            const axis = handle % root.axes.length
            if (handle < root.axes.length) {
                root.dragStart = root.target.scenePosition
                const s = root.axisParameter(axis, mouse.x, mouse.y)
                if (isNaN(s)) {
                    mouse.accepted = false
                    return
                }
                root.dragStartS = s
            } else {
                root.rotationStart = root.target.rotation
                root.dragCursor = Qt.point(mouse.x, mouse.y)
                root.dragAngle = 0
                const eye = root.view.camera.scenePosition.minus(root.target.scenePosition)
                root.dragSign = root.axes[axis].dotProduct(eye) > 0 ? -1 : 1
            }
            root.active = handle
            // So that Esc reaches Keys below during the drag.
            mouseArea.forceActiveFocus()
        }

        // As in Blender, Esc or a right-click cancels a drag.
        Keys.onEscapePressed: event => {
            if (root.active >= 0) {
                root.cancel()
            } else {
                event.accepted = false
            }
        }

        onPositionChanged: mouse => {
            if (root.active < 0) {
                root.hovered = root.handleAt(mouse.x, mouse.y)
                return
            }
            const axis = root.active % root.axes.length
            if (root.active < root.axes.length) {
                const s = root.axisParameter(axis, mouse.x, mouse.y)
                if (!isNaN(s)) {
                    root.target.position = root.target.parent.mapPositionFromScene(root.dragStart.plus(root.axes[axis].times(s - root.dragStartS)))
                }
                return
            }
            const cursor = Qt.point(mouse.x, mouse.y)
            const step = GizmoMath.sweepAngle(Qt.point(root.points[0].x, root.points[0].y), root.dragCursor, cursor)
            if (isNaN(step)) {
                return
            }
            root.dragCursor = cursor
            root.dragAngle += step
            root.target.rotation = root.rotationStart
            root.target.rotate(root.dragSign * root.dragAngle, root.axes[axis], Node.SceneSpace)
        }

        onExited: root.hovered = -1
        onReleased: mouse => {
            root.active = -1
            root.hovered = root.handleAt(mouse.x, mouse.y)
        }
        // Qt cancels the grab when something else takes the mouse, which can also come just before a right-click.
        onCanceled: root.cancel()
    }

    Repeater {
        model: root.rings.length

        GizmoRing {
            required property int index

            anchors.fill: parent
            // These can update before the Repeater removes the delegate when the gizmo hides.
            points: root.rings[index] ?? []
            color: root.colors[index]
            highlighted: root.axes.length + index === root.highlighted
        }
    }

    Repeater {
        model: root.points.length > 0 ? root.axes.length : 0

        GizmoArrow {
            required property int index

            anchors.fill: parent
            // These can update before the Repeater removes the delegate when the gizmo hides.
            from: root.points.length > 0 ? Qt.point(root.points[0].x, root.points[0].y) : Qt.point(0, 0)
            to: root.points.length > 0 ? Qt.point(root.points[index + 1].x, root.points[index + 1].y) : Qt.point(0, 0)
            color: root.colors[index]
            highlighted: index === root.highlighted
        }
    }
}
