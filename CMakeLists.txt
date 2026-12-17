cmake_minimum_required(VERSION 3.21)
project(scene3d-sandbox LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.11 REQUIRED COMPONENTS Gui Quick Quick3D)
qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(scene3d main.cpp)
qt_add_qml_module(scene3d
    URI Sandbox
    QML_FILES Main.qml
)
target_link_libraries(scene3d PRIVATE Qt6::Gui Qt6::Quick Qt6::Quick3D)
