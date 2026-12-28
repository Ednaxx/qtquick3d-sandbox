# scene3d sandbox

Throwaway Qt Quick 3D sandbox.

## Commands

| Command | What it does |
|---|---|
| `make config` | Configure CMake in `build/` against Qt 6.11 with Qt Quick 3D |
| `make build` | Build (configures first if needed) |
| `make run` | Build and run; shows two test cubes |
| `make run RHI=metal` | Use another Qt Quick backend (default `opengl`) |
| `make clean` | Delete `build/` |

## Controls

| Input | Action |
|---|---|
| Left-drag on empty space, or Alt+left-drag anywhere | Orbit the camera |
| Right-drag, or Shift+left-drag | Pan the camera |
| Ctrl+left-drag (Cmd or Ctrl on macOS), mouse wheel, trackpad pinch | Zoom the camera |
| Two-finger trackpad drag | Orbit the camera |
| Left-drag on a cube | Move it parallel to the screen, keeping its depth |
| Click a cube, or empty space | Select it and show the gizmo, or deselect |
| Left-drag a gizmo arrow | Move the selected cube along that axis |
| Left-drag a gizmo ring | Rotate the selected cube around that axis |
| Esc or right-click while dragging | Cancel the drag and put the cube back |
