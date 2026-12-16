# Last Refill • Unity for Windows x64

[Download the Unity player](https://github.com/getfers/BohemianGrove/releases/download/v2.0/BohemianGrove_Win64.zip) and extract the whole archive. Keep `BohemianGrove.exe` next to its DLLs and data folders.

## Build from source

From the repository root, use `git lfs pull` and `pwsh -File Tools/Build-Unity.ps1`. The script expects an activated Unity 6000.7.0f1 editor with Windows Mono support. Pass `-Editor` to override the path. No Godot editor, external speech engine, or texture downloads are needed for a normal build.

The editor calls `BuildScript.BuildAllAndCompile`. It creates the URP renderer and VHS pass if missing, recreates the five scene entry points in Assets/Scenes, sets build order and exports to Builds/Windows. Edit the scene builders in Assets/Scripts, since rebuilding replaces the generated scene files. Each scene loads its environments and interactive objects at runtime. The house, forest, lake and street reuse the same material and mesh library.

Run the extracted player in a writable folder with `-groveTest -screen-fullscreen 0 -screen-width 960 -screen-height 540 -logFile test.log` to exercise all scenes and save diagnostic PNGs beside it. Add `-english` to exercise the other dialogue route. The test advances time, targets interactions and samples route positions. Its time estimate includes scripted content and estimated travel, not a real-time play session. Use `-PackageOnly` to package an already built player without diagnostics.

## Resources

The static meshes in Resources/Models are baked poses from the existing CC0 source models under Godot/library. Tools/unity-models.gd is the conversion script. Geometry is stored as repeated blocks of a length-prefixed UTF-8 surface name, vertex count, position/normal/UV floats and an index count followed by 32-bit triangle indices. All counts are little-endian 32-bit integers. The game caches shared Unity meshes per location.

The prepared PNGs in Resources/Photos are the build inputs. PhotoImport enforces point filtering, mipmaps, no texture compression and a 512-pixel cap. The optional Stylize editor method uses the local download cache under .checks/unity and the original Godot/library textures to regenerate the graded images. The world shader has no specular or metallic lighting. The water uses animated texture coordinates and an amber reflection.

## Credits and sources

CC0 1.0 [public domain dedication](https://creativecommons.org/publicdomain/zero/1.0/). See [in-game credits](Assets/Resources/Credits.txt) and [original asset list](../Godot/NOTICE.txt) for models and textures. The spoken clips listed for the earlier Godot edition are excluded from this project.

Additional [Poly Haven](https://polyhaven.com/license) sources include [linoleum](https://polyhaven.com/a/old_linoleum_flooring_01), [tile](https://polyhaven.com/a/checkered_pavement_tiles), [plywood](https://polyhaven.com/a/plywood), [wallpaper](https://polyhaven.com/a/decrepit_wallpaper), [carpet](https://polyhaven.com/a/dirty_carpet), [concrete](https://polyhaven.com/a/concrete_floor_worn_001), [brick](https://polyhaven.com/a/dark_brick_wall), [metal grid](https://polyhaven.com/a/rusty_metal_grid), [chain link](https://polyhaven.com/a/modular_chainlink_fence) and [burned ground](https://polyhaven.com/a/burned_ground_01).

Additional CC0 sound recordings include [NYC diner](https://freesound.org/people/edlundart/sounds/515719/), [fireplace](https://opengameart.org/content/fireplace-sound-loop), [horns](https://opengameart.org/content/war-horns), [ritual chanting](https://opengameart.org/content/creepy-incoherent-chanting) and [engines](https://opengameart.org/content/racing-car-engine-sound-loops). Some recordings are trimmed, filtered, pitched or normalized. Original tonal effects supply the typewriter blip, meal cues, door, room tone and score.
