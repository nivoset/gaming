---
name: game-lighting-review
description: Review game scenes for practical, readable, and performant lighting. Use when evaluating in-engine lighting setups, diagnosing scene readability or exposure issues, or preparing a focused lighting review.
---

# Game Lighting Review

Review lighting as a player-facing system: identify what sources contribute, what they reach, how they shape exposure and readability, and whether the result is controllable and supported by evidence. Stay engine-neutral; Godot and Unity terminology may be used as examples, not assumptions.

## Workflow

1. **Set review context**
   - Identify the target scene, camera(s), intended time/weather, gameplay purpose, and target platform if available.
   - Capture the relevant view(s) at representative gameplay positions. Note whether the view is in editor, play mode, or a build.
   - Record missing context as an assumption. Do not infer artistic intent from a single screenshot when the scene or controls can be inspected.

2. **Inventory practical sources**
   - List the sources that plausibly shape the view: direct lights, emissive surfaces, sky/environment, baked or probe lighting, and relevant post effects.
   - For each important source, note type, position/direction, color, intensity or energy, range/attenuation, cone/shape, shadows, and whether it is static, baked, mixed, or dynamic when those properties are available.
   - Check whether visible bright objects actually illuminate nearby surfaces. Distinguish an emissive appearance from emitted illumination.
   - Trace each key source to the surfaces it is meant to affect. Flag sources that miss their intended target, leak through geometry, overlap without purpose, or have a range/cone that does not cover the required space.

3. **Assess reach and coverage**
   - Inspect important gameplay areas from player eye height and expected camera angles, including transitions between lit and unlit zones.
   - Check coverage at near, middle, and far distances. Look for abrupt falloff, dead zones, excessive spill, clipped pools, and inconsistent illumination across connected spaces.
   - Consider source scale and placement relative to geometry. A light that looks correct in isolation may fail behind occluders or from the player’s actual approach.
   - Separate intentional darkness from areas where navigation, interaction, hazards, or silhouettes become hard to read.

4. **Assess exposure and ambient balance**
   - Review exposure/tonemapping and environment settings alongside local lights. Check for blown highlights, crushed shadows, color shifts, and adaptation that changes readability during camera movement or between rooms.
   - Evaluate ambient, sky, hemisphere, probes, or baked fill. Ask whether unlit faces retain useful shape without washing out intended contrast.
   - Compare bright and dark regions in the same view and across transitions. A locally plausible source can still fail if global exposure or ambient fill erases its effect.
   - If auto exposure is present, inspect its range, speed, and behavior in actual gameplay. Note any mismatch between editor preview and runtime.

5. **Assess shadow behavior**
   - Check whether shadows communicate shape, contact, depth, and occlusion where useful. Look for missing shadows, detached or overly dark contact shadows, incorrect bias artifacts, acne, peter-panning, unstable cascades, and visible resolution limits.
   - Verify shadow direction and softness against the source size and scene intent. Check that shadow settings remain acceptable at representative camera distances and movement.
   - Confirm that dynamic objects and relevant moving lights cast or receive shadows as intended. Note cost-sensitive shadow settings only when platform/performance context is available.

6. **Separate material problems from lighting problems**
   - Inspect base color/albedo, roughness, metallic/specular response, normals, emission, and texture values on suspicious surfaces.
   - Compare the material under a neutral or known-good light, and compare neighboring surfaces under the same source. If possible, temporarily isolate a light, disable emission, use a neutral material, or view a diagnostic pass.
   - Attribute a finding to lighting only when the evidence supports it. Otherwise label it as a material-lighting interaction or an unresolved material issue.
   - Watch for overly bright albedo, excessive metallic response, roughness that suppresses highlights, normal artifacts, and emission mistaken for illumination.

7. **Check controls and runtime behavior**
   - Identify the actual controls for source intensity, range, color, shadows, environment fill, exposure, and material response in the current engine/project.
   - Verify relevant values in runtime or the rendered build, not only in a static editor view. Check animation, flicker, toggles, time-of-day changes, camera cuts, and scene transitions where applicable.
   - Use small, reversible changes to test a suspected cause, then restore or document the test. Avoid broad tuning recommendations before confirming which control drives the issue.
   - Godot examples may include `Light3D` range/energy/shadow properties, `WorldEnvironment`, and material emission. Unity examples may include Light range/intensity/shadows, Lighting/Environment settings, volume exposure, and material emission. Names and availability vary by version and render pipeline.

8. **Prove findings**
   - For each finding, retain the view or scene location, the relevant source/material/control, and a concrete observation.
   - When possible, use a controlled comparison: before/after, isolated source, neutral material, shadow view, exposure/ambient adjustment, or alternate camera position.
   - Cite exact object/node/component names and property values when inspected. If values cannot be read, say what visual evidence supports the claim and mark the cause as probable rather than confirmed.
   - Keep evidence tied to the finding; do not claim a fix is verified unless the revised runtime view demonstrates it.

## Review output

Return a concise, prioritized review with:

- **Scope:** scene/view, runtime state, and assumptions.
- **Findings:** each with severity (`blocking`, `high`, `medium`, `low`), location, observed effect, likely cause, and evidence.
- **Recommended change:** the smallest relevant control or diagnostic next step, with a measurable expected result when possible.
- **Open questions:** only context or access gaps that materially affect the conclusion.

Prefer a short list of actionable findings over a general lighting lecture. Separate confirmed observations from hypotheses. Do not prescribe exact numeric values without inspecting the project, and do not treat artistic preference as a defect unless it harms the stated gameplay or visual goal.
