# The Quiet Ledger for Godot

Import `project.godot` in Godot 4 and press **F5**. From a terminal in this folder, run `godot --path .`. The project uses GDScript, the Compatibility renderer, and built-in geometry. It was verified on Godot 4.7.2.

## Play

- **WASD** or **arrow keys** move, **mouse** looks, and **Shift** crouches.
- **E** interacts, **Q** throws a coin, and **Tab** shows inventory.
- **Esc** pauses. The pause menu can resume, restart the route, or return to the mission board.

Choose the Museum Gallery or Conservatory, read the briefing, and take either entry route. Recover the primary objective and reach the south gate. The optional ledger page is available in both missions. A clean extraction earns **Ghost eligible** when the attempt has neither a confirmed person notice nor a pressure-sensor crossing.

The museum's skylight route spends a silk line at the start. The Conservatory's irrigation valve thickens the mist and makes the marked walkway more audible. Crouching reduces the chance of being seen and keeps footsteps below the guards' hearing threshold.

### The Conservatory

Both starts are outside Aster Conservatory. From the Arrival drive, follow the preview guests to the terrace and check in for a visitor pass. Present it at the foyer door, then watch the security patrol before entering the staff collection. From the Garden road, follow the delivery lane to the potting entrance and use the court’s cover to time your approach around the groundskeeper. Either start can take either entrance. The South Gate call box is back by the taxi rank.

## Collision checks

Run the headless check from this folder to verify all four starts, patrol navigation around solid cover, player collision, sight and interaction blocking, and the Conservatory's public and delivery entrances.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/world_collision.gd
```

## Project structure

- `main.tscn` and `scripts/game.gd` connect the mission board, route selection, pause, and debrief.
- `scripts/mission.gd` builds both levels and manages tools, interactions, and attempt state.
- `scripts/conservatory_grounds.gd` builds Aster Conservatory's exterior, foyer, and delivery court.
- `scripts/player.gd` implements first-person controls, collision, and footsteps.
- `scripts/guard.gd` implements patrols, sight, suspicion, and sound investigation.
- `scripts/field_ui.gd` builds the mission screens and HUD with native Godot controls.
