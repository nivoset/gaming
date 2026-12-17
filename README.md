# The Quiet Ledger — Unity field trial

A small, playable 3D stealth prototype built entirely from Unity's stock primitive meshes and a muted museum / conservatory color palette. No imported art or third-party packages are required.

## Run it

Open this folder in **Unity 2022.3 LTS**. Open any scene (a new empty scene is fine) and press **Play**. The runtime bootstrap creates the mission board and builds the world procedurally.

## Headless compile check

The Unity Editor can import and compile this project without its UI. Install the Editor version listed in `ProjectSettings/ProjectVersion.txt`, close any open copy of this project, then run:

```sh
./scripts/check-unity-headless.sh
```

If Unity is not on `PATH`, point the script at its executable:

```sh
UNITY_EDITOR=/path/to/Unity ./scripts/check-unity-headless.sh
```

This checks project import and C# compilation only; it does not run a Play Mode mission or verify visuals. The full Editor is still required, and Unity may require a valid license on the machine. Logs are written under the system temporary directory.

## Play

- `WASD`: move; mouse: look; `Shift`: crouch
- `E`: interact; `Q`: throw a coin at the nearest eligible listener; `Tab`: inventory note
- `Esc`: pause / resume; pause menu can restart or leave
- Choose either the Museum Gallery or Conservatory, review the briefing, then choose a route.
- Recover the primary object and use the south gate to extract. The event log and debrief distinguish objective completion, sensor crossing, and confirmed person notice.

## Prototype scope and rule profile

The project implements a vertical slice of the draft Gherkin features: mission briefing and route choice, first-person movement and collision, patrol and line-of-sight awareness, gradual suspicion and notice, sound investigation, coin inventory, optional objective, pressure sensor, Conservatory mist / valve route, extraction gating, pause / restart, event log, and a debrief. The Gallery and Conservatory use shared interaction and mission-flow rules.

The attached feature pack marks all features as draft and leaves twelve product decisions open. For this trial only, a confirmed person notice or a triggered pressure sensor makes the top `GHOST ELIGIBLE` result unavailable; visibility by itself does not. Suspicion decays, but a confirmed notice is retained. The valve opens mist and makes the short walkway wet. These are provisional prototype choices, not accepted product policy.

Current trial limits: no persistence between runs, no NPC role/disguise system, no save checkpoints, no audio mix, no authored tutorials, no alternate ending, and no actual silk-line traversal animation. The route selection and stock geometry represent the proposed approaches without claiming those open decisions are final.

## Source map

- `Assets/Scripts/GameDirector.cs`: runtime mission construction, UI, event log and debrief
- `Assets/Scripts/PlayerMotor.cs`: first-person movement, look, crouch and contextual interactions
- `Assets/Scripts/GuardAgent.cs`: patrol movement, visual perception, suspicion and sound investigation
- `Assets/Scripts/MissionInteractable.cs`: objective, optional item, irrigation valve and extraction contracts
- `Assets/Scripts/PressureSensor.cs` and `Assets/Scripts/MistField.cs`: pressure sensor and mist volume

Scenario roots: `world-interaction`, `npc-perception`, `items`, `mission-flow`, `no-notice-rank`, `museum-gallery`, `conservatory`, and `sandbox-missions` from the pasted draft. The implementation is intentionally a playable prototype, not a claim that all 188 draft cases or undecided supporting features are complete.

## The Last Rain

[Pip’s greenhouse delivery](TheLastRain/README.md) lives in a separate Unity project under `TheLastRain/Unity`. Open `TheLastRain/Play.html` locally for the offline preview.
