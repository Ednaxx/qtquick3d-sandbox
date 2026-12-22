import QtQuick

// Turns mouse and stylus input into camera movement.
Item {
    id: root

    required property OrbitCamera camera

    DragHandler {
        target: null
        acceptedModifiers: Qt.NoModifier
        onActiveTranslationChanged: delta => root.camera.orbit(delta.x, delta.y)
    }

    DragHandler {
        target: null
        acceptedModifiers: Qt.AltModifier
        onActiveTranslationChanged: delta => root.camera.orbit(delta.x, delta.y)
    }

    DragHandler {
        target: null
        acceptedButtons: Qt.RightButton
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        acceptedModifiers: Qt.NoModifier
        onActiveTranslationChanged: delta => root.camera.pan(delta.x, delta.y)
    }

    DragHandler {
        target: null
        acceptedButtons: Qt.RightButton
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad | PointerDevice.Stylus
        acceptedModifiers: Qt.MetaModifier
        onActiveTranslationChanged: delta => root.camera.zoom(Math.exp(delta.y * 0.005))
    }

    DragHandler {
        target: null
        acceptedModifiers: Qt.ShiftModifier
        onActiveTranslationChanged: delta => root.camera.pan(delta.x, delta.y)
    }

    DragHandler {
        target: null
        acceptedModifiers: Qt.ControlModifier
        onActiveTranslationChanged: delta => root.camera.zoom(Math.exp(delta.y * 0.005))
    }

    WheelHandler {
        target: null
        onWheel: event => root.camera.zoom(Math.exp(-event.angleDelta.y * 0.001))
    }

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.TouchPad
        orientation: Qt.Horizontal
        onWheel: event => root.camera.orbit(event.inverted ? event.pixelDelta.x : -event.pixelDelta.x, 0)
    }

    WheelHandler {
        target: null
        acceptedDevices: PointerDevice.TouchPad
        orientation: Qt.Vertical
        onWheel: event => root.camera.orbit(0, event.inverted ? event.pixelDelta.y : -event.pixelDelta.y)
    }

    PinchHandler {
        target: null
        onScaleChanged: delta => root.camera.zoom(1 / delta)
    }
}
