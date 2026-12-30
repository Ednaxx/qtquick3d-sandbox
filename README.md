# scene3d sandbox

Throwaway Qt Quick 3D sandbox.

## Commands

| Command | What it does |
|---|---|
| `make config` | Configure CMake in `build/` against Qt 6.11 with Qt Quick 3D |
| `make build` | Build (configures first if needed) |
| `make run` | Build and run |
| `make run RHI=metal` | Use another Qt Quick backend (default `opengl`) |
| `make clean` | Delete `build/` |

## Controls

| Input | Action |
|---|---|
| Left-drag on empty space, or Alt+left-drag anywhere | Orbit the camera |
| Right-drag, or Shift+left-drag | Pan the camera |
| Ctrl+left-drag (Cmd or Ctrl on macOS), mouse wheel, trackpad pinch | Zoom the camera |
| Two-finger trackpad drag | Orbit the camera |
| File › Open… (Cmd+O on macOS, Ctrl+O elsewhere) | Add glTF (`.gltf`, `.glb`) or OBJ model files to the scene and select the last one |
| Drop model files on the window | Same as File › Open… |
| View › Show Grid | Show or hide the floor grid |
| Left-drag on a model | Move its file parallel to the screen, keeping its depth |
| Click a model/empty space | Select its file and show the gizmo/deselect |
| Left-drag a gizmo arrow | Move the selected model along that axis |
| Left-drag a gizmo ring | Rotate the selected model around that axis |
| Esc or right-click while dragging | Cancel the drag and put the model back |
