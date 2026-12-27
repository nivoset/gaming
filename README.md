# The Quiet Ledger

A first-person stealth game set in Linden City from 1960 to 1972. At ten, Kit Mercer takes a cherry pie and discovers the pleasure of hearing the neighbours argue about who did it. Twelve years later, Detective Collins has a theory about the thief and a stack of newspaper cuttings.

Start on Maplewood Crescent, choose **Kit’s ledger** for her memories, or pick any of the six playable locations. The finale at **Union Mercantile Bank** offers two jobs, **The Last Dividend** and **The Founders’ Cup**. Both lead to the first dollar Kit saw in her childhood ledger.

## Play in Godot

Open [godot/project.godot](godot/project.godot) in Godot 4 and press **F5**. The project has been tested with Godot 4.7.2.

To launch from the repository root, import the assets once and start the game.

```sh
godot --headless --path godot --editor --import
godot --path godot
```

The [game guide](godot/README.md) covers controls, all six locations, accessibility, testing and desktop exports. The [translation guide](godot/localization/README.md) explains how to add languages and map-specific phrases to the Gazette.

## Run the headless tests

With Godot on your path, run the following command from the repository root.

```sh
./scripts/check-godot-headless.sh
```

Set `GODOT` to the executable path if needed. The script imports the project and runs the GDScript tests in [godot/tests](godot/tests). The tests use an isolated data directory on Linux.

## Other games

[SlideTris](SlideTris/project.godot) is a separate Godot project with its own [Android build workflow](.github/workflows/slidetris-android.yml).
