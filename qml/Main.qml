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
            eulerRotation: Qt.vector3d(30, 45, 0)
            materials: PrincipledMaterial {
                baseColor: "#c8c8c8"
            }
        }
    }

    CameraInput {
        anchors.fill: view
        camera: camera
    }
}
