import QtQuick3D

// A PerspectiveCamera that orbits around a target point.
PerspectiveCamera {
    id: root

    // Height of the View3D in pixels, so that pan() can follow the pointer.
    property alias viewHeight: orbitState.viewHeight

    position: orbitState.position
    rotation: orbitState.rotation
    clipNear: orbitState.clipNear
    clipFar: orbitState.clipFar

    // dx and dy are pointer movement in pixels.
    function orbit(dx: real, dy: real) {
        orbitState.orbit(dx, dy)
    }

    function pan(dx: real, dy: real) {
        orbitState.pan(dx, dy)
    }

    // Multiplies the distance. Below 1 moves closer, above 1 moves away.
    function zoom(factor: real) {
        orbitState.zoom(factor)
    }

    OrbitState {
        id: orbitState
        fieldOfView: root.fieldOfView
    }
}
