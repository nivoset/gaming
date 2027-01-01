---
name: game-furniture-review
description: Review game furniture assets, sets, and placements for period silhouette, believable construction, dimensional fit, interaction and collision parity, arrangement, sightlines, and pose clearance. Use when reviewing furniture in a game scene or asset pipeline and return a concrete, prioritized review.
---

# Game Furniture Review

Review furniture as both designed objects and playable scene geometry. Judge the visible asset, its construction, its scale and placement, and what the player can do around or with it. Use the project’s intended period, art direction, camera, movement system, and interaction conventions as the reference. Do not impose a historical style when the project has not established one; state the assumed reference or mark the period fit as unresolved.

## Gather the evidence

Use the available scene, asset, image, source, and runtime evidence. Inspect the furniture from the views that matter in play, including the approach and interaction camera when available. Check the object in context as well as in isolation. For source or scene reviews, inspect dimensions, transforms, collision shapes, interaction points, navigation or blocking geometry, and relevant player dimensions. Do not infer hidden measurements from a single screenshot; label estimates and request or identify the missing evidence in the review.

Record the object or set, scene/location, intended use, period or style reference, and review evidence. If the brief omits one of these, make a narrow, explicit assumption and continue wherever possible.

## Review dimensions

### Period silhouette and visual language

Check the overall outline, proportions, profiles, leg and support shapes, backs, arms, rails, feet, and ornament against the established period and style. Look for anachronistic forms, mismatched details, generic contemporary profiles, and details whose scale or placement breaks the intended read. Evaluate the silhouette at gameplay camera distance and in the intended lighting, not just close up. Distinguish a clear style mismatch from a small detail that is merely uncertain.

### Construction and material plausibility

Check whether the object appears buildable: supports meet the load-bearing parts, joints and transitions make sense, spans are supported, and the top, seat, drawers, doors, shelves, and hardware have plausible thickness and clearance. Look for floating parts, intersecting geometry, unsupported overhangs, impossible joinery, inconsistent material thickness, and decorative elements that conflict with use. For stylized assets, apply the project’s simplification language while preserving a readable construction logic.

### Dimensions and spatial fit

Compare the object’s dimensions and proportions with the player, nearby props, architecture, and intended use. Review seat and table height, reach, legroom, circulation, door or drawer swing, wall offsets, and gaps between objects. Check actual transforms and units where available. Distinguish asset-scale problems from placement problems and state the affected measurement or relationship when evidence supports it.

### Interaction and collision parity

Compare visible geometry with collision and interaction geometry. Confirm that solid-looking parts block as expected, visually occupied space is not traversable, and invisible collision does not create unexplained walls or snag points. Check that interaction targets are reachable and sensibly placed, and that seating or other supported actions align with the visible furniture. Review player access from likely approaches. Identify exact objects or shapes where possible and cite relevant scene or source locations when available.

### Arrangement and use

Review the grouping and orientation of furniture for the room’s purpose, circulation, focal points, and plausible use. Check whether chairs face the table or activity, whether pieces crowd doors and paths, whether spacing supports intended actions, and whether the arrangement reads as deliberate in the game camera. Consider how repeated pieces, asymmetry, and spacing affect the room’s period and composition.

### Sightline and pose clearance

Check whether furniture blocks important views, character faces, interaction cues, landmarks, or navigation information from expected camera positions. Check standing, sitting, reaching, opening, and other relevant animation poses for clearance from furniture and nearby geometry. Note camera occlusion separately from physical collision. Review the full pose envelope when available rather than only the idle stance.

## Findings and priorities

Report findings with a severity and an actionable location. Use these levels:

- **Blocker:** prevents intended movement, interaction, animation, or scene use, or causes a severe visual or spatial failure.
- **High:** clearly breaks the established style, construction read, proportions, or room function and should be fixed before sign-off.
- **Medium:** a visible or usability issue that degrades the result but has a reasonable workaround.
- **Low:** a polish or consistency improvement.

For every finding, state the evidence, the player or visual impact, and a concrete correction. Keep verified observations separate from estimates and assumptions. Avoid vague directions such as “make it feel better”; name the part, relationship, location, or behavior to change. If no actionable issue is found in a dimension, say it passed based on the evidence inspected. Do not manufacture findings to fill a category.

## Deliverable

Return a compact review in this structure:

1. **Scope and evidence** — asset/set and location, intended period/use, views or files inspected, and any assumptions or missing evidence.
2. **Prioritized findings** — severity, location/object, observed issue, impact, and recommended change. Order by severity, then by player-facing impact.
3. **Dimension check** — concise status for silhouette, construction, dimensional fit, interaction/collision parity, arrangement, sightlines, and pose clearance. Use pass, issue, or unverified with one sentence of evidence.
4. **Sign-off** — ready, ready after listed fixes, or blocked, with the specific condition for sign-off.

When the review concerns a whole room, identify each affected furniture piece and describe relevant relationships between pieces. When it concerns one asset, still check its intended placement and use if context is available. Keep the review specific enough that an artist or level designer can implement the corrections without guessing.
