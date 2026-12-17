import QtQuick
import QtQuick3D

Window {
    width: 800
    height: 600
    visible: true
    title: "scene3d sandbox"

    View3D {
        anchors.fill: parent

        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: "#3a3a3a"
        }

        PerspectiveCamera {
            z: 300
        }

        DirectionalLight {
            eulerRotation: Qt.vector3d(-30, -20, 0)
        }

        Model {
            source: "#Cube"
            eulerRotation: Qt.vector3d(30, 45, 0)
            materials: PrincipledMaterial {
                baseColor: "#c8c8c8"
            }
        }
    }
}
