import QtQuick
import QtQuick3D

// Moves the model under the cursor with a plain left click + drag. Presses that miss the model,
// or that hold a modifier key, should fall through to the camera controls underneath.
MouseArea {
    id: root

    required property View3D view

    property Model selected: null // The last model pressed on. Stays set after release; a click on empty space clears it.
    property Model grabbed: null
    property vector3d grabStart    // the model's position at press, to put it back on cancel
    property vector3d grabOffset   // grabbed point minus the model's scene position
    property vector3d grabScreen   // grabbed point in view coordinates. z is its distance from the camera

    acceptedButtons: Qt.LeftButton | Qt.RightButton
    preventStealing: true

    // Puts the model back where it was at the press and ends the drag.
    function cancel() {
        if (!grabbed) {
            return
        }
        grabbed.position = grabStart
        grabbed = null
    }

    // As in Blender, Esc or a right-click cancels a drag.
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
        selected = hit.objectHit
        grabbed = hit.objectHit
        grabStart = grabbed.position
        grabOffset = hit.scenePosition.minus(grabbed.scenePosition)
        grabScreen = view.mapFrom3DScene(hit.scenePosition)
        // So that Esc reaches Keys above during the drag.
        forceActiveFocus()
    }

    onPositionChanged: mouse => {
        // The left button can still be held after a cancel.
        if (!grabbed) {
            return
        }
        grabbed.position = (grabbed.parent as Node).mapPositionFromScene(view.mapTo3DScene(Qt.vector3d(mouse.x, mouse.y, grabScreen.z)).minus(grabOffset))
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
        onTapped: eventPoint => root.selected = root.view.pick(eventPoint.position.x, eventPoint.position.y).objectHit
    }
}
