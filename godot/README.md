# The Quiet Ledger for Godot

Import `project.godot` in Godot 4 and press **F5**. From a terminal in this folder, run `godot --path .`. The project uses GDScript, the Compatibility renderer, and built-in geometry. It was verified on Godot 4.7.2.

## Play

- **WASD** or **arrow keys** move, **mouse** looks, and **Shift** crouches.
- **E** interacts, **Q** throws a coin, and **Tab** shows inventory.
- **Esc** pauses. The pause menu can resume, restart the route, or return to the mission board.

Choose the Museum Gallery or Conservatory, read the briefing, and take either entry route. Recover the primary objective and reach the south gate. The optional ledger page is available in both missions. A clean extraction earns **Ghost eligible** when the attempt has neither a confirmed person notice nor a pressure-sensor crossing.

The museum's skylight route spends a silk line at the start. The Conservatory's irrigation valve thickens the mist and makes the marked walkway more audible. Crouching reduces the chance of being seen and keeps footsteps below the guards' hearing threshold.

### The Conservatory

Both starts are outside Aster Conservatory and can use either entrance. On the terrace, take a spare invitation or listen to the garden club member long enough to learn the Briar Society's name. Reception accepts either for a visitor pass. Present the pass at the foyer door or cross while the usher holds it open.

In the delivery court, a shift tag unlatches the potting door. The groundskeeper also opens it during rounds. Inside the foyer, choose the central checkpoint or the east aisle. The sealed orchid case accepts the keeper's key or the exhibit console's 18-second release. Either door can be unlatched from inside. The South Gate call box is by the taxi rank.

## Collision checks

Run the headless check from this folder to verify all four starts, patrol navigation around solid cover, player collision, sight and interaction blocking, and both methods for the Conservatory doors and orchid case.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/world_collision.gd
```

## Project structure

- `main.tscn` and `scripts/game.gd` connect the mission board, route selection, pause, and debrief.
- `scripts/mission.gd` builds both levels and manages tools, interactions, and attempt state.
- `scripts/conservatory_grounds.gd` builds Aster Conservatory's exterior, foyer, and delivery court.
- `scripts/player.gd` implements first-person controls, collision, and footsteps.
- `scripts/guard.gd` implements patrols, sight, suspicion, and sound investigation.
- `scripts/venue_figure.gd` and `scripts/venue_costume.gd` build the Conservatory figures and pose their rigid parts from the actor's movement.
- `scripts/field_ui.gd` builds the mission screens and HUD with native Godot controls.
