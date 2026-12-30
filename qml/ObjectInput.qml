import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils

// Moves the model under the cursor with a plain left click + drag. Presses that miss the model,
// or that hold a modifier key, should fall through to the camera controls underneath.
MouseArea {
    id: root

    required property View3D view

    property Node selected: null // The last file pressed on. Stays set after release; a click on empty space clears it.
    property Node grabbed: null
    property vector3d grabStart    // the model's position at press, to put it back on cancel
    property vector3d grabOffset   // grabbed point minus the model's scene position
    property vector3d grabPoint    // grabbed point in the scene at press

    acceptedButtons: Qt.LeftButton | Qt.RightButton
    preventStealing: true

    function selectable(model) {
        for (let node = model; node; node = node.parent) {
            const file = node as RuntimeLoader
            if (file) {
                return file
            }
        }
        return model
    }

    // Puts the model back where it was at the press and ends the drag.
    function cancel() {
        if (!grabbed) {
            return
        }
        grabbed.position = grabStart
        grabbed = null
    }

    // Esc or a right-click cancels a drag.
    Keys.onEscapePressed: event => {
        if (grabbed) {
            cancel()
        } else {
            event.accepted = false
        }
    }

    onPressed: mouse => {
        // Outside a drag, a right-click is for the camera.
        if (mouse.button === Qt.RightButton) {
            if (grabbed) {
                cancel()
            } else {
                mouse.accepted = false
            }
            return
        }
        const hit = mouse.modifiers === Qt.NoModifier ? view.pick(mouse.x, mouse.y) : null
        if (!hit || !hit.objectHit) {
            mouse.accepted = false
            return
        }
        selected = selectable(hit.objectHit)
        grabbed = selected
        grabStart = grabbed.position
        grabOffset = hit.scenePosition.minus(grabbed.scenePosition)
        grabPoint = hit.scenePosition
        // So that Esc reaches Keys above during the drag.
        forceActiveFocus()
    }

    onPositionChanged: mouse => {
        // The left button can still be held after a cancel.
        if (!grabbed) {
            return
        }
        // The grabbed point moves in the plane through it that faces the camera, so its depth stays the same.
        // mapTo3DScene's z is the distance from the camera, so these two points give the ray under the cursor.
        const near = view.mapTo3DScene(Qt.vector3d(mouse.x, mouse.y, 0))
        const far = view.mapTo3DScene(Qt.vector3d(mouse.x, mouse.y, 1))
        const point = GizmoMath.intersectPlane(near, far.minus(near), grabPoint, view.camera.forward)
        if (isNaN(point.x)) {
            return
        }
        grabbed.position = (grabbed.parent as Node).mapPositionFromScene(point.minus(grabOffset))
    }

    onReleased: grabbed = null
    // Qt cancels the grab when something else takes the mouse, which can also come just before a right-click.
    onCanceled: cancel()

    // A plain click without a drag selects what is under the cursor, or nothing on empty space.
    // TapHandler only watches the press, so the camera can still take it for a drag.
    TapHandler {
        acceptedModifiers: Qt.NoModifier
        // Otherwise a click held longer than 0.8 s counts as a long press and never taps.
        longPressThreshold: 0
        onTapped: eventPoint => root.selected = root.selectable(root.view.pick(eventPoint.position.x, eventPoint.position.y).objectHit)
    }
}
