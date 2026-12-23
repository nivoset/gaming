# The Quiet Ledger for Godot

Import `project.godot` in Godot 4 and press **F5**. To launch from a terminal in this folder, run `godot --headless --path . --editor --import` once, then `godot --path .`. The project uses GDScript and the Compatibility renderer. It was verified on Godot 4.7.2.

## Play

- **WASD** or **arrow keys** move, **mouse** looks, and **Shift** crouches.
- **E** interacts, **Q** throws a coin, and **Tab** shows inventory.
- **Esc** pauses. The pause menu can resume, restart the route, or return to the mission board.

Choose a destination on the mission board. In the Museum Gallery and Conservatory, recover the primary objective and reach the south gate. Both recovery missions also have an optional ledger page. A clean extraction earns **Ghost eligible** when the attempt has neither a confirmed person notice nor a pressure-sensor crossing.

The museum's skylight route spends a silk line at the start. The Conservatory's irrigation valve thickens the mist and makes the marked walkway more audible. Crouching reduces the chance of being seen and keeps footsteps below the guards' hearing threshold.

### The Conservatory

Both starts are outside Aster Conservatory and can use either entrance. On the terrace, take a spare invitation or listen to the garden club member long enough to learn the Briar Society's name. Reception accepts either for a visitor pass. Present the pass at the foyer door or cross while the usher holds it open.

In the delivery court, a shift tag unlatches the potting door. The groundskeeper also opens it during rounds. Inside the foyer, choose the central checkpoint or the east aisle. Either entrance door can be unlatched from inside. The South Gate call box is by the taxi rank.

The orchid has two interlocks. For the latch, use the keeper's key or learn the release code from the show orders in the foyer or delivery court. Present a shift tag at the foyer custody desk to authorize a key pickup. The collection guard also unlocks the cabinet briefly during his west-bay inspection. The exhibit release opens the latch for 18 seconds.

For the pressure tray, bring the matched ballast from the back of the potting room or use the inspection relay in the rear east aisle for a 12-second hold. The show orders also let you request a calibration at the foyer handover desk. The collection guard isolates the tray for 16 seconds when he next reaches the case on patrol. Either latch method works with any of these tray methods.

### Maplewood Crescent

Choose **Scout Maplewood Crescent** and select **Morning** or **After dark**. From Arthur's Market, scout the upper floors of Bennett No. 02, Whitmore No. 03, and Viewing House No. 05, then return to the market. The garage bay and public viewing close after dark. Use the sides and rear lanes, and watch for Collins's changed rounds and Margaret at Whitmore's balcony. Restart restores the selected schedule, door positions, and props.

The market, neighboring lots, trees, and parked cars come from `Maplewood-Night-80.blend`. The three playable shells and their rooms were built in Godot around the source lot layout.

## Collision checks

Run the headless check from this folder to verify all four starts, patrol navigation around solid cover, player collision, sight and interaction blocking, alternate Conservatory access, both orchid interlocks, and the imported NPC meshes and costume overrides.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/world_collision.gd
godot --headless --path . --fixed-fps 60 --script res://tests/maplewood_access.gd
```

## Project structure

- `main.tscn` and `scripts/game.gd` connect the mission board, route selection, pause, and debrief.
- `scripts/mission.gd` launches the maps and manages tools, interactions, and attempt state.
- `scripts/conservatory_grounds.gd` builds Aster Conservatory's exterior, foyer, and delivery court.
- `scripts/maplewood/` builds the neighborhood from the original street asset and separates each playable house's layout, decoration, and lighting.
- `scripts/player.gd` implements first-person controls, collision, and footsteps.
- `scripts/guard.gd` implements patrols, sight, suspicion, and sound investigation.
- `assets/characters/` contains the Collins, Harold, Margaret, and Connie meshes from the Maplewood Crescent street scene in `Maplewood-Night-80.blend`. The Gallery uses Collins's original uniform. The Conservatory reuses the street meshes with alternate garment colors over the original textures. [Maplewood Crescent Unity review 80](https://drive.google.com/drive/folders/1G-yEpbzy52YUmssl5IHEeKWUs9WW3haM)
- `scripts/maplewood_locomotion.gd` samples the original Unity `HaroldWalk`, `ConnieWalk`, `ConnieIdle`, and `CollinsWalk` cycles as glTF blend shapes. Collins uses the first authored `CollinsStop` pose when stationary and Unity's 1.25 m stride when moving. Margaret's walk is adapted from Harold's cycle. Each walk phase follows distance traveled. [Maplewood Unity Review 01](https://drive.google.com/file/d/1I50yEUfG9Ryog0m-KipqHoenSNwRlzit/view) · [Collins walk and stop source](https://drive.google.com/file/d/1JXf_WGkolklV3GJQksDFXRkKiVV1q7cL/view)
- `scripts/field_ui.gd` builds the mission screens and HUD with native Godot controls.
