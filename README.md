# scene3d sandbox

Throwaway Qt Quick 3D sandbox.

## Commands

| Command | What it does |
|---|---|
| `make config` | Configure CMake in `build/` against Craft's Qt |
| `make build` | Build (configures first if needed) |
| `make run` | Build and run; shows a placeholder cube |
| `make run MODEL=path/to/file.glb` | Load a glTF (`.gltf`, `.glb`) or `.obj` file |
| `make run RHI=metal` | Use another Qt Quick backend (default `opengl`, as Krita forces) |
| `make clean` | Delete `build/` |

Orbit: drag. Pan: Ctrl+drag. Zoom: wheel.
