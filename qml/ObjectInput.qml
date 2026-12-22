import QtQuick
import QtQuick3D

// Moves the model under the cursor with a plain left drag. Presses that miss,
// or that hold a modifier, should fall through to the camera controls underneath.
MouseArea {
    id: root

    required property View3D view

    property Model grabbed: null
    property vector3d grabOffset   // grabbed point minus the model's position
    property vector3d grabScreen   // grabbed point in view coordinates; z is its distance from the camera

    // Otherwise CameraInput's DragHandlers take the drag once it passes the drag threshold.
    preventStealing: true

    onPressed: mouse => {
        const hit = mouse.modifiers === Qt.NoModifier ? view.pick(mouse.x, mouse.y) : null
        if (!hit || !hit.objectHit) {
            mouse.accepted = false
            return
        }
        grabbed = hit.objectHit
        grabOffset = hit.scenePosition.minus(grabbed.position)
        grabScreen = view.mapFrom3DScene(hit.scenePosition)
    }

    onPositionChanged: mouse => {
        // shortcut: treats position as scene space, so models must be direct children of the scene; map through the parent once they can be nested.
        grabbed.position = view.mapTo3DScene(Qt.vector3d(mouse.x, mouse.y, grabScreen.z)).minus(grabOffset)
    }

    onReleased: grabbed = null
    onCanceled: grabbed = null
}
