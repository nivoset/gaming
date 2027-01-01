# Cast and sightlines

The four Maplewood bodies carry the same scale, rigged poses and stride into all six playable locations. The two visits to each location use the same wardrobe rules. The bank has 17 actors on each visit. The trolley porter is separate.

| Location | What the player can read |
| --- | --- |
| Museum Gallery | The two patrols wear Collins’s cap and badge. |
| Aster Conservatory | Foyer and collection security share the uniform. The groundskeeper and preview guests wear civilian clothes. The host and usher share a reception colour. |
| Maplewood Crescent | Officer Collins, Harold Bennett and Margaret Whitmore keep their street identities. Margaret’s walk is adapted from Harold’s, as in the existing port. |
| Bellwether College | Both the quad and service lane security wear blue-grey uniforms. The clerk and students wear civilian colours. In the dark between lamps, use the cap silhouette. Fine details can be hard to read. |
| Linden City Museum | The six attendants who can interrupt the theft wear cream and teal pins. Other visitors, including the curator and trustee, have no police insignia. The cup porter wears teal and uses Harold’s stride. |
| Union Mercantile Bank | Collins stands to Kit’s right. The clerk checks the green ledger and the photographer with the box camera watches the brass frame. Their gaze follows the cues. |

## How the models fit

| Model | Idle eye height | Walking eye range | Stride |
| --- | ---: | ---: | ---: |
| Collins | 1.611 m | 1.526–1.595 m | 1.25 m |
| Harold | 1.595 m | 1.534–1.603 m | 1.25 m |
| Margaret | 1.573 m | 1.525–1.582 m | 0.95 m |
| Connie | 1.549–1.554 m | 1.474–1.525 m | 1.72 m |

The eye height comes from the white eye geometry of each imported mesh. The controller measures it once per mesh and blends the samples with the actual idle and walk weights. The ray stays on the capsule’s vertical axis to keep a leaning face inside cover. The college window witnesses and museum readers use the same origin. No ranges, patrol points, player heights or collision dimensions changed.

A 64-phase sample of each walk on a level origin found the lowest shoe geometry within 7 mm of the ground for Collins, Harold and Margaret. Connie briefly reached 20 mm between keyframes. These are model-space checks with the actor at floor height. They do not establish perfect foot planting on stairs. The shared collision capsule still measures 1.78 m tall with a 0.36 m radius. Hair, hats and a swinging shoe can extend outside it.

## Checks for replacement assets

- Run [the character alignment test](../tests/character_alignment.gd) on a fresh import. Its isolated screen is 1.65 m high, 45 cm from the viewer. The old 1.70 m ray passes over it. The new ray is blocked for every body. Lowering the screen to 1.40 m restores a standing sightline. The same low screen halfway to the player conceals a crouched target.
- The four current GLBs use normalized blend shapes and share eye surface index 1. If the exporter reorders surfaces or changes the pose basis, recheck the landmarks in [the sampler](../scripts/maplewood_locomotion.gd). Keep Margaret’s blouse ivory because its material includes her eye whites.
- Linden’s [staff pin](../scripts/museum/staff_pin.gd) follows three clothing vertices per pose. Recheck lapel clearance, hair materials and the unmarked guest beside the watchers if body meshes change. The stripes on the enamel are decorative. They carry no text clue.
- The trolley uses a walk cycle. Its porter has no dedicated hand-to-handle animation. The four underlying silhouettes still repeat in large groups.
