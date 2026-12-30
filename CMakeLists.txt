cmake_minimum_required(VERSION 3.21)
project(scene3d-sandbox LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.11 REQUIRED COMPONENTS Gui Quick Quick3D)
qt_standard_project_setup(REQUIRES 6.11)

qt_add_executable(scene3d src/main.cpp)
qt_add_qml_module(scene3d
    URI Sandbox
    QML_FILES qml/Main.qml qml/Asset.qml qml/OrbitCamera.qml qml/CameraInput.qml qml/ObjectInput.qml qml/Gizmo.qml qml/GizmoArrow.qml qml/GizmoRing.qml
    SOURCES src/OrbitState.h src/OrbitState.cpp src/GizmoMath.h src/GizmoMath.cpp
)
target_include_directories(scene3d PRIVATE src)
target_link_libraries(scene3d PRIVATE Qt6::Gui Qt6::Quick Qt6::Quick3D)
