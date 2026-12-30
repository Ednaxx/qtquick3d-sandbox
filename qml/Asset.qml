import QtQuick
import QtQuick3D
import QtQuick3D.AssetUtils

// Model file in the scene
RuntimeLoader {
    id: root

    required property url url

    source: url

    function makePickable(node) {
        for (const child of node.children) {
            const model = child as Model
            if (model) {
                model.pickable = true
            }
            makePickable(child)
        }
    }

    onStatusChanged: {
        if (status === RuntimeLoader.Success) {
            makePickable(root)
        }
    }
}
