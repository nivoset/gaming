# The Quiet Ledger

A first-person stealth game set in Linden City in 1972. Choose a job from the ledger, plan a route past witnesses, and see how the local paper covers the result. The latest clipping hangs in your den.

## Play in Godot

Open [godot/project.godot](godot/project.godot) in Godot 4 and press **F5**. The project has been tested with Godot 4.7.2.

To launch from the repository root, import the assets once and start the game.

```sh
godot --headless --path godot --editor --import
godot --path godot
```

The [game guide](godot/README.md) covers controls, all five locations, accessibility, testing and desktop exports. The [translation guide](godot/localization/README.md) explains how to add languages and map-specific phrases to the Gazette.

## Run the headless tests

With Godot on your path, run the following command from the repository root.

```sh
./scripts/check-godot-headless.sh
```

Set `GODOT` to the executable path if needed. The script imports the project and runs the GDScript tests in [godot/tests](godot/tests). The tests use an isolated data directory on Linux.

## Other games

[SlideTris](SlideTris/project.godot) is a separate Godot project with its own [Android build workflow](.github/workflows/slidetris-android.yml).
