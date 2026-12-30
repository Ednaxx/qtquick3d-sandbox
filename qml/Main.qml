pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick3D
import QtQuick3D.AssetUtils
import QtQuick3D.Helpers

ApplicationWindow {
    id: window

    width: 800
    height: 600
    visible: true
    title: "scene3d sandbox"

    menuBar: MenuBar {
        Menu {
            title: qsTr("&File")

            Action {
                text: qsTr("&Open…")
                shortcut: StandardKey.Open
                onTriggered: openDialog.open()
            }
        }

        Menu {
            title: qsTr("&View")

            Action {
                id: showGrid
                text: qsTr("Show &Grid")
                checkable: true
                checked: true
            }
        }
    }

    function fileName(url) {
        return decodeURIComponent(url.toString().split("/").pop())
    }

    function canOpen(url) {
        const extension = fileName(url).split(".").pop().toLowerCase()
        return url.toString().startsWith("file:") && formats.supportedExtensions.includes(extension)
    }

    ListModel {
        id: assets
    }

    FileDialog {
        id: openDialog
        fileMode: FileDialog.OpenFiles
        nameFilters: [qsTr("3D models (%1)").arg(formats.supportedExtensions.map(extension => "*." + extension).join(" "))]
        onAccepted: {
            for (const url of selectedFiles) {
                assets.append({ url: url.toString() })
            }
        }
    }

    MessageDialog {
        id: errorDialog

        property list<string> files
        property list<string> errors

        function report(file, error) {
            errors = errors.concat([error])
            files = files.concat([file])
            Qt.callLater(open)
        }

        text: files.length === 1 ? qsTr("Couldn't open \"%1\"").arg(files[0]) : qsTr("Couldn't open %1 files").arg(files.length)
        informativeText: files.length === 1 ? errors[0] : files.map((file, i) => file + ": " + errors[i]).join("\n")
        buttons: MessageDialog.Ok
        onVisibleChanged: {
            if (!visible) {
                files = []
                errors = []
            }
        }
    }

    View3D {
        id: view
        anchors.fill: parent
        camera: camera

        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Transparent
            lightProbe: Texture {
                textureData: ProceduralSkyTextureData {}
            }

            InfiniteGrid {
                gridInterval: 1
                visible: showGrid.checked
            }
        }

        OrbitCamera {
            id: camera
            viewHeight: view.height
        }

        DirectionalLight {
            eulerRotation: Qt.vector3d(-30, -20, 0)
        }

        // Loads nothing; it only gives the file extensions that can be opened.
        RuntimeLoader {
            id: formats
        }

        Repeater3D {
            model: assets

            Asset {
                id: asset

                required property int index

                onStatusChanged: {
                    if (asset.status === RuntimeLoader.Success) {
                        objectInput.selected = asset
                    } else if (asset.status === RuntimeLoader.Error) {
                        errorDialog.report(window.fileName(asset.url), asset.errorString)
                        // The Repeater3D may still be creating this delegate, so remove it once that is done.
                        Qt.callLater(() => assets.remove(asset.index))
                    }
                }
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

    DropArea {
        anchors.fill: parent

        onEntered: drag => {
            drag.accepted = drag.hasUrls && drag.urls.some(url => window.canOpen(url))
        }
        onDropped: drop => {
            for (const url of drop.urls) {
                if (window.canOpen(url)) {
                    assets.append({ url: url.toString() })
                } else {
                    errorDialog.report(window.fileName(url), qsTr("This file type can't be opened."))
                }
            }
            drop.acceptProposedAction()
        }
    }
}
