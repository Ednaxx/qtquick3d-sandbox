import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Window {
    width: 800
    height: 600
    visible: true
    title: "scene3d sandbox"

    View3D {
        id: view
        anchors.fill: parent
        camera: camera

        environment {
            backgroundMode: SceneEnvironment.Transparent
            lightProbe: Texture {
                textureData: ProceduralSkyTextureData {}
            }
        }

        OrbitCamera {
            id: camera
            viewHeight: view.height
        }

        DirectionalLight {
            eulerRotation: Qt.vector3d(-30, -20, 0)
        }

        Model {
            id: model
            source: "#Cube"
            pickable: true
            eulerRotation: Qt.vector3d(30, 45, 0)
            materials: PrincipledMaterial {
                baseColor: "#c8c8c8"
            }
        }

        Model {
            source: "#Cube"
            pickable: true
            position: Qt.vector3d(180, 0, -100)
            eulerRotation: Qt.vector3d(0, 20, 0)
            materials: PrincipledMaterial {
                baseColor: "#8fa8c8"
            }
        }
    }

    CameraInput {
        anchors.fill: view
        camera: camera
    }

    ObjectInput {
        id: objectInput
        anchors.fill: view
        view: view
    }

    Gizmo {
        anchors.fill: view
        view: view
        target: objectInput.selected
    }
}
