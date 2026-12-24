import QtQuick
import QtQuick3D

// Moves the model under the cursor with a plain left click + drag. Presses that miss the model,
// or that hold a modifier key, should fall through to the camera controls underneath.
MouseArea {
    id: root

    required property View3D view

    property Model selected: null // The last model pressed on. Stays set after release; a click on empty space clears it.
    property Model grabbed: null
    property vector3d grabOffset   // grabbed point minus the model's position
    property vector3d grabScreen   // grabbed point in view coordinates. z is its distance from the camera

    preventStealing: true

    onPressed: mouse => {
        const hit = mouse.modifiers === Qt.NoModifier ? view.pick(mouse.x, mouse.y) : null
        if (!hit || !hit.objectHit) {
            mouse.accepted = false
            return
        }
        selected = hit.objectHit
        grabbed = hit.objectHit
        grabOffset = hit.scenePosition.minus(grabbed.position)
        grabScreen = view.mapFrom3DScene(hit.scenePosition)
    }

    onPositionChanged: mouse => {
        // treats position as scene space, so models must be direct children of the scene.
        grabbed.position = view.mapTo3DScene(Qt.vector3d(mouse.x, mouse.y, grabScreen.z)).minus(grabOffset)
    }

    onReleased: grabbed = null
    onCanceled: grabbed = null

    // A plain click without a drag selects what is under the cursor, or nothing on empty space.
    // TapHandler only watches the press, so the camera can still take it for a drag.
    TapHandler {
        acceptedModifiers: Qt.NoModifier
        // Otherwise a click held longer than 0.8 s counts as a long press and never taps.
        longPressThreshold: 0
        onTapped: eventPoint => root.selected = root.view.pick(eventPoint.position.x, eventPoint.position.y).objectHit
    }
}
