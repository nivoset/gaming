# The Quiet Ledger for Godot

Import `project.godot` in Godot 4 and press **F5**. To launch from a terminal in this folder, run `godot --headless --path . --editor --import` once, then `godot --path .`. The project uses GDScript and the Compatibility renderer. It was verified on Godot 4.7.2.

## Play

- **WASD** or **arrow keys** move, **mouse** looks, and **Shift** crouches.
- **E** interacts, **Q** throws a coin, and **Tab** shows inventory.
- **Esc** pauses. The pause menu can resume, restart the route, or return to the mission board.

Choose the Museum Gallery or Conservatory, read the briefing, and take either entry route. Recover the primary objective and reach the south gate. The optional ledger page is available in both missions. A clean extraction earns **Ghost eligible** when the attempt has neither a confirmed person notice nor a pressure-sensor crossing.

The museum's skylight route spends a silk line at the start. The Conservatory's irrigation valve thickens the mist and makes the marked walkway more audible. Crouching reduces the chance of being seen and keeps footsteps below the guards' hearing threshold.

### The Conservatory

Both starts are outside Aster Conservatory and can use either entrance. On the terrace, take a spare invitation or listen to the garden club member long enough to learn the Briar Society's name. Reception accepts either for a visitor pass. Present the pass at the foyer door or cross while the usher holds it open.

In the delivery court, a shift tag unlatches the potting door. The groundskeeper also opens it during rounds. Inside the foyer, choose the central checkpoint or the east aisle. Either entrance door can be unlatched from inside. The South Gate call box is by the taxi rank.

The orchid has two interlocks. For the latch, use the keeper's key or learn the release code from the show orders in the foyer or delivery court. Present a shift tag at the foyer custody desk to authorize a key pickup. The collection guard also unlocks the cabinet briefly during his west-bay inspection. The exhibit release opens the latch for 18 seconds.

For the pressure tray, bring the matched ballast from the back of the potting room or use the inspection relay in the rear east aisle. The relay holds the tray for 12 seconds. When using both timed controls, scout the route between the console, relay, and case before starting either timer. Either latch method works with either tray method.

## Collision checks

Run the headless check from this folder to verify all four starts, patrol navigation around solid cover, player collision, sight and interaction blocking, alternate Conservatory access, both orchid interlocks, and the imported NPC meshes and costume overrides.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/world_collision.gd
```

## Project structure

- `main.tscn` and `scripts/game.gd` connect the mission board, route selection, pause, and debrief.
- `scripts/mission.gd` builds both levels and manages tools, interactions, and attempt state.
- `scripts/conservatory_grounds.gd` builds Aster Conservatory's exterior, foyer, and delivery court.
- `scripts/player.gd` implements first-person controls, collision, and footsteps.
- `scripts/guard.gd` implements patrols, sight, suspicion, and sound investigation.
- `assets/characters/` contains the Collins, Harold, Margaret, and Connie meshes from the Maplewood Crescent street scene in `Maplewood-Night-80.blend`. The Gallery uses Collins's original uniform. The Conservatory reuses the street meshes with alternate garment colors over the original textures. [Maplewood Crescent Unity review 80](https://drive.google.com/drive/folders/1G-yEpbzy52YUmssl5IHEeKWUs9WW3haM)
- `scripts/maplewood_locomotion.gd` samples the original Unity `HaroldWalk`, `ConnieWalk`, and `ConnieIdle` loops exported as glTF blend shapes. Collins and Margaret use Harold's walk retargeted to their own meshes, with separate stride lengths and arm swing. Collins's rest pose comes from Review 48. Each walk phase follows distance traveled. [Maplewood Crescent Unity review 01](https://drive.google.com/drive/file/d/1I50yEUfG9Ryog0m-KipqHoenSNwRlzit/view) · [Review 48](https://drive.google.com/drive/folders/1kr8GHSsL-EhYZfPfPr4dNW7ocAFX4_ql)
- `scripts/field_ui.gd` builds the mission screens and HUD with native Godot controls.
