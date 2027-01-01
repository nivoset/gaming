---
name: game-stealth-review
description: Review stealth gameplay by running complete routes in game and checking timing, detection, collision, spawn fairness, route choices, and regressions. Use when evaluating a stealth level or stealth mechanic with in-game scene and test tools.
---

# Game Stealth Review

Review stealth as a complete player experience. Use the project’s actual movement, detection rules, camera, enemy behavior, and intended difficulty as the reference. Stay engine-neutral: use the available in-game scene, debug, and test tools, and do not assume a particular engine or framework.

## Workflow

1. **Establish the test context**
   - Identify the level/scene, player start, objective, extraction or end condition, route under review, difficulty, and relevant stealth rules.
   - Record the build or scene version, test setup, controls, and available debug overlays or instrumentation.
   - Inspect the player and NPC dimensions, movement speeds, alert states, detection conditions, and relevant collision or navigation data when available.
   - If context is missing, state a narrow assumption and continue with what can be observed. Do not treat an unknown rule as a confirmed defect.

2. **Run the complete route in game**
   - Start from the actual spawn and play through the objective to the intended exit or completion state. Include transitions, waits, interactions, and recovery from detection where the design supports them.
   - Keep a timestamped or ordered log of important events: entering sight, entering hearing range, cover transitions, patrol changes, alerts, interactions, damage, and completion.
   - Repeat the route enough to distinguish a consistent behavior from a one-off. When timing matters, run at least a normal-paced pass and a deliberately slow or fast pass if those paces are plausible for players.
   - Use in-game scene/test tools to record positions, timers, visibility, alert state, and collision when possible. Do not replace the actual route run with a static scene inspection.

3. **Check timing and detection behavior**
   - Measure how long the player is exposed at crossings and how much time exists between detection cues and consequences. Check patrol cycles, camera sweeps, alarm delays, sound propagation, and search duration when applicable.
   - Verify line of sight from the NPC’s eye or sensor position across the actual route, including partial cover, corners, elevation changes, moving doors, foliage, glass, and animation poses.
   - Compare what the player can see and reasonably infer with what the NPC detects. Check whether cues arrive before the player is committed and whether detection thresholds behave consistently at boundaries.
   - Test relevant movement states such as crouching, sprinting, leaning, climbing, hiding, and interacting. Distinguish visibility, sound, and scripted triggers in the evidence.

4. **Check player and NPC collision**
   - Walk and maneuver beside every collision-sensitive choke point, cover edge, doorway, ladder, hiding spot, and interaction target on the route.
   - Compare visible geometry with player and NPC collision, navigation blockers, and interaction volumes. Look for snagging, unexpected blocking, clipping through solid cover, NPCs pushing or trapping the player, or NPCs crossing barriers they should respect.
   - Check turning, crouch/stand transitions, knockback or escape movement, and moving obstacles where relevant. Confirm that collision behavior does not invalidate the timing or line-of-sight conclusion.

5. **Review spawn placement and fairness**
   - Test the initial spawn and any checkpoint or respawn used by the route. Check whether the player begins visible, audible, blocked, inside an active hazard, or within an unavoidable detection window.
   - Measure the time and distance from spawn to the first meaningful decision or safe action. Verify that the player can understand the threat and respond before consequences become unavoidable.
   - Check checkpoint reloads against patrol timing and enemy state. Note whether randomness or preserved alert state creates materially different outcomes.

6. **Check alternate routes and player choice**
   - Identify the plausible alternate paths that the level communicates, then run each path to its next meaningful convergence or objective. Compare exposure, traversal time, cover, noise, and recovery options.
   - Confirm that an alternate route is physically traversable and that its risks and benefits match its visual or informational cues. Look for routes that only appear open, bypass the intended challenge unintentionally, or are strictly worse without communicating why.
   - Check whether the route set supports the stated play styles (for example, patient, fast, or distraction-based) when those are part of the design.

7. **Run regression checks**
   - Re-run the affected full route after any change, using the same start, conditions, and event log where possible.
   - Recheck adjacent routes and shared mechanics that may be affected: patrol paths, detection volumes, door states, navigation, checkpoints, alert reset, and objective completion.
   - Compare before and after observations. Call a fix verified only when the in-game result demonstrates the intended change and the route still completes.

8. **Make findings actionable and evidenced**
   - For each issue, name the scene/location, route segment, actor or object, player state, and the observed event sequence. Include timestamps, positions, measured durations, test conditions, or debug evidence when available.
   - Separate confirmed behavior from hypotheses. If line of sight, collision, or timing cannot be inspected directly, describe the observed result and mark the underlying cause as probable or unverified.
   - Recommend the smallest change that addresses the evidence, such as moving a spawn, adjusting a patrol window, changing a sight blocker, aligning a collision shape, or making a route cue clearer. State a measurable expected result when possible.
   - Do not prescribe exact numeric values without inspecting the relevant setup, and do not call a route unfair solely because it is difficult. Tie fairness concerns to avoidability, readable cues, consistency, and available player response.

## Review output

Return a concise, prioritized review with:

- **Scope and setup:** scene/build, start and end condition, route(s), difficulty, tools/evidence used, and assumptions.
- **Route run:** ordered key events and timing from spawn through completion or failure, including meaningful waits and transitions.
- **Findings:** severity (`blocker`, `high`, `medium`, `low`), exact location, observed behavior, player impact, evidence, and recommended change.
- **Checks:** short status for timing/detection, line of sight, collision, spawn/checkpoint fairness, alternate routes, and regression coverage. Use pass, issue, or unverified with evidence.
- **Sign-off:** ready, ready after listed fixes, or blocked, with the specific condition for sign-off.

Prioritize issues that cause unavoidable detection, prevent route completion, trap or expose the player unexpectedly, or make the stealth rules inconsistent. Keep playtest evidence concrete and reproducible; do not manufacture findings to fill a category.
