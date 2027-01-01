# Linden City Museum · Material review and bump-map plan

**Autumn 1972 · First playable · Godot 4.7.2 Compatibility**

## Implemented in both museum visits

The [museum finish library](../scripts/museum/finishes.gd) now loads the six colour, normal and roughness sets in [assets/museum](../assets/museum). The height masters stay outside the runtime. Upward floors, ceiling plaster, exposed edges and exterior faces share each original collision body. The 1908 stonework has a muted tint to preserve its joints in afternoon sun. The school wing uses cast concrete. Cloth uses local projection, as do the trolley shelves, velvet pads and held case.

| Visit | Surface assignments | Assignments with paired normal and roughness maps | World-projected trolley pieces | Parquet undersides |
|---|---:|---:|---:|---:|
| The Second Casting | 8,881 | 1,411 | 0 | 0 |
| Opening Night | 8,848 | 1,411 | 0 | 0 |

The [casting mesh](../scripts/museum/founders_cup.gd) adds a hollow lining, shaped handles, depressed stamps and a continuous repair. The [registrar’s drawing](../assets/museum/repair_drawing.svg) provides a visual comparison during the day job. Water, bronze and grass have distinct material responses. Localized surface wear and a dedicated velvet weave remain future work.

[Open the six interactive samples](museum-materials.html) in a browser. Rotate the light, switch relief off and on, and use the repeat check to spot seams. Select a channel with repeat off to save a single 512 × 512 PNG. The player sees these textures under the museum’s own lighting. The earlier findings and implementation targets below are retained for comparison.

## Original findings before the finish pass

The exterior, interior, object and Godot reviews used the current scene builders, the [1972 art brief](museum-period.md), the [palette](design-studies/level-colors.svg) and the in-engine views of the entrance, garden, court, balcony, label desk, cups and lecture theatre. Dimensions and finish values below are art targets for this fictional museum. The historical references establish the setting and building phases.

| What the player sees | Cause in this build | First correction |
|---|---|---|
| Similar cream surfaces on both wings | The outer wall path selects concrete throughout. The portico also uses it. | Give the west wall limestone courses. Give the school block cool cast concrete. Keep one old stone return and sill inside the link. |
| A busy wood pattern on the floor and overhead | A single box takes one finish on every face. Seven western room types share the 720 mm oak repeat. | Assign finishes to room-facing surfaces. Use quiet parquet on top and ivory plaster underneath. A balcony edge needs a separate fascia. |
| Curtains, metal lamp hardware and fountain water share a masonry response | The cylinder helper always requests concrete, whatever the tint. The grass key also falls through to plaster. | Let the calling object choose its finish. Give the water a distinct surface, give the lawn a grass finish and report missing keys in development. |
| The same floor treatment runs from foyer to seats and through many workrooms | Most floors outside the oak list request matte auditorium terrazzo. | Draw boundaries at door saddles, service transitions and aisle edges. Use resilient sheet, sealed concrete or carpet where the work changes. |
| The cup repair reads as bright gold trim | Nine brass blocks make the crescent. Three dark cylinders stand proud of one solid bowl. | Model a continuous solder line, pressed recesses and a real cup interior. Preserve the evidence from the current inspection angle. |
| Wood and velvet can appear to slide | Both shelves and both pads use world coordinates on the moving cart. The held oak case follows the camera. | Use object coordinates for the cart and case before applying normal maps. Check travel, turns and pickup. |

### Measured baseline

Run the [read-only scene inventory](../tests/museum_material_audit.gd) from the Godot folder after import.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/museum_material_audit.gd
```

| Visit | StandardMaterial3D surface slots | World triplanar | World-mapped cart parts | Active normal maps | Roughness / height maps |
|---|---:|---:|---:|---:|---:|
| The Second Casting | 7,511 | 5,255 | 4 | 13 on the porter's imported mesh | 0 / 0 |
| Opening Night | 7,464 | 5,257 | 0 | 0 | 0 / 0 |

The count covers mesh surface assignments below the museum node at startup, including repeated instances. The patrol cast and held case live elsewhere. These counts describe assignments, not screen coverage, unique textures or draw calls. In both visits the architectural finishes use **zero active normal maps**. The shared library has ten 512 px color textures and fixed roughness values. Matte aliases force roughness to 1 and disable specular response.

## Six sample recipes

Each tile uses the same coordinates for its four channels. Height spans measure the generated tile from its lowest point to its highest. They include the broad surface variation. The normal comes from the slope in millimetres per millimetre, before height quantization. Roughness runs from 0 for mirror-like to 1 for fully rough.

| Tile and location | Full repeat | Relief span | Roughness | Feature to judge under side light |
|---|---:|---:|---:|---|
| Parquet · court and west galleries | 800 mm | 0.747 mm | .59–.84 | Five 40 × 200 mm fingers per square. Alternate grain by square. Soften the 0.62 mm joint so the floor reads as continuous from the rail. |
| Stone · west façade | 1,200 mm | 2.951 mm | .78–.95 | Stagger 600 × 300 mm ashlar with 2.4 mm recesses. Use a separate grain-only variant on columns to avoid brick stripes around the shafts. |
| Concrete · east exterior | 400 mm | 1.034 mm | .80–.98 | Sparse 2–8 mm air pockets and shallow form texture. Set full panel boundaries from bay dimensions. |
| Plaster · peacock gallery walls | 160 mm | 0.286 mm | .90–.98 | Fine stipple on a slower trowelled field. A picture light may reveal the texture. It should vanish across the room. |
| Terrazzo · education foyer | 320 mm | 0.047 mm | .52–.69 | Flush mineral chips. Most of the contrast belongs in color and roughness. Make the dividers follow the floor plan. |
| Cloth · plum seating | 80 mm | 0.098 mm | .83–.99 | 1.25 mm yarn pitch. Align warp to seat and back. Retain the existing rounded cushion silhouette and piping. |

The supplied 8-bit height PNG maps black to the sample minimum and white to the maximum. Multiply the normalized sample by the listed span for relative millimetres. Keep a float or 16-bit height master for production. Use the provided normal for the first pass. Repeated scuffs, rain stains, lettering and shadows do not belong in a tile.

## Finish schedule by route

| Zone | Surface treatment and reason | Local variation and geometry |
|---|---|---|
| Fountain, approach and garden | Warm aggregate paving underfoot, darker fine paving in the garden. Use 3–5 m joint spacing along the actual paths. Give the water a smooth, dark reflective surface and a separate 40–90 mm ripple normal under 0.5 mm high. | Darken the splash band inside the basin. Model coping, planter edges and any future entrance nosing. Keep the current level approach traversable. Vary turf color and density along footpaths. |
| Portico and school entrance | Buff cut stone, cast grey concrete and dark enamel mullions. Keep clear glass smooth. A spare, lighter concrete finish makes the newer wing legible. | Thin runoff beneath actual sills, softened edges at hand height, one old sill at the link. Keep capitals, canopy, projecting joints and cornices solid. |
| Rotunda, coat check and west passages | Pale honed floor with brass dividers. Dark trim, peacock wall fields and an ivory ceiling. Transition to block oak inside the display rooms. | Broad low-sheen patches at ticket queues and the lift. Keep the dado and skirting in profile. Show hand polish only near rail turns and latches. |
| Court, loan room, permanent gallery and overlook | Quiet parquet, matte walls and neutral soffits. Distinguish polished bronze high points from green-brown oxidation in sheltered recesses. | Let wheel traffic bend around the plinth. Add one lighter former picture outline and two pinholes away from the current caption. Use geometry for the rail and ribbon. Reserve the upper light for the sculpture. |
| Library, curator, registrar and archive | Give desks oriented oak veneer, where pores are finer than floor joints. Put muted sheet flooring at working desks and dull paint on file cabinets. | A thumb-worn drawer pull, close-set chair marks and paper edges tell the work story. Use fine roughness changes for finger oils. |
| Stair flights, visitor lift and landings | Speckled terrazzo with a narrow contrasting anti-slip insert on public treads. Sealed cement at service landings. Use satin brass handrails. | Keep each riser and tread edge readable in dim light. Preserve the capsule ramp and landings. Never fake an extra step in the normal map. |
| School, glazed link and workshop | Honed terrazzo in circulation. Grey-green sheet linoleum at the press with a 0.5–1 mm grain under 0.05 mm high. Use cork for notices and opaque paper for proofs. | Isolate ink stains at the type bench. Give the press a brighter handle and darker painted housing. Align the ceiling grid and fluorescent fittings. |
| Theatre, projection and AV store | Low-pile carpet in the aisles, plum cloth seats, darker velvet curtain, pale acoustic panels and a dark ceiling above the screen. Use a clean matte projection field. | Model folds and panel reveals. Show crushed aisle pile through roughness. Keep speaker grilles and fabric texture off the signature and projected image. |
| B1 lab, photography, darkroom and break room | Resilient sheet in the clean workrooms. Use washable enamel at sinks, pale blockwork under service runs and coved bases at wet edges. | Patch the wheel turn by photography. Add a single splash band near the sink. Keep the light table and contact prints optically clean. |
| B1 receiving, racks, quarantine and plant | Sealed concrete, painted block, felt rack liners, enamel plant casings, oxidized pipes. Give work lights real diffusers. | Use cart rubs at thresholds and a few localized oil marks at plant bases. Keep the padded store dry. Give service joints and pipe collars actual depth. |
| Washrooms, lockers and utility thresholds | Ceramic tile with 2–3 mm grout lines, shallow recesses below 1 mm, pale porcelain and painted steel. | Align seams at corners. Add localized touch wear to catches. Avoid reflective hotspots on the usable door faces. |

## Close inspection and puzzle fairness

- **Both cups** share the same silver, lighting and tarnish distribution. Try metallic 0.85–1 and roughness 0.24–0.34 under the actual skylight and task lamp. If the silver goes black, check reflected surroundings before brightening its color. Model a hollow bowl with a 2–4 mm rim. Use broad handling marks in roughness and reserve hairlines for a close-range detail map.
- **The two clues** stay on the visible side. Recess two or three readable punches at their present spacing. Preserve the triangle and use a restrained 2–3 mm solder line on the foot. At 2 m, 720 px vertical resolution and 38° vertical FOV, 3 mm spans only about 1.6 pixels. Keep the arc continuous, test both sides in motion and retain the plain-language inspection text. Widen the line slightly if it disappears. Neither cup gets an extra glow or unique color.
- **Trolley and carrying case** use grain aligned with shelf edges and soft velvet nap on pads. Pile direction belongs in roughness. Keep raised brass edges, clasps, corner guards and handle silhouettes in the mesh. Use shared finish resources for repeated pieces.
- **Sculpture and fittings** need different alloys. Use a broad patina mask on the bronze, brushed brass on handrails and painted steel on posts. Start with 5–15 mm casting marks below 0.15 mm relief. Keep the twisting silhouette intact. Test brushed highlights with a moving camera.
- **Artwork and signs** keep the original image and legible paper faces. An optional subtle weave can sit beneath a canvas painting. Frame profiles, standoffs and enamel edges carry depth. Leave printed text, slide signatures, safety notices and transparent glazing free of bump.

## Godot implementation order

1. **Correct the assignment paths.** In [layout.gd](../scripts/museum/layout.gd) split upward, downward and edge finishes on slabs, retaining one collision body. Separate internal faces of perimeter walls from exterior masonry. In [exhibition.gd](../scripts/museum/exhibition.gd) pass an explicit finish to the cylinder builder. Define the grass key. Keep [shared campus defaults](../scripts/college/surface_materials.gd) stable. Add museum-specific opt-in recipes at [finish_material](../scripts/museum/museum.gd), keyed by finish, tint and projection mode.
2. **Prove two samples.** Start with the west wall and parquet under the skylight. Use the [existing room schedule](../scripts/museum/plan.gd) to set floor origin and wood direction. Assign the supplied colored albedo with white tint first. Multiplying it by the old tint doubles the color. Use the same tile size for every channel. For world projection, set UV1 scale to the reciprocal of the repeat in metres. The 800 mm parquet uses 1.25 repeats/m.
3. **Choose projection deliberately.** Use world triplanar on fixed planar architecture where alignment across wall segments matters. Use local projection or authored UVs on the [trolley](../scripts/museum/trolley.gd), held case, furniture and curtains. The ribbon and [rounded upholstery](../scripts/college/upholstery.gd) generate vertex normals without explicit UVs or tangents. Check local triplanar shading at bends. If using tangent UVs, unwrap and generate tangents before shipping. Test on mirrored and rotated faces.
4. **Import for Compatibility.** Base color uses sRGB. Height and roughness are linear data. Set the roughness channel to red and scalar to 1 for the sample. Enable normal mapping with the supplied OpenGL +Y map and start at normal scale 1. Invert green only for an incoming −Y source. Generate mipmaps, repeat the texture and enable anisotropic filtering on floors. Keep the height master out of runtime. No parallax or changes to collision are required. For a genuinely matte surface, ensure the result still reads under diffuse light. A disabled specular lobe cannot show a roughness highlight.
5. **Expand only after comparing.** At 512², six RGBA8 normals plus six R8 roughness maps with full mip chains would use about 10 MiB uncompressed. If both use RGBA8, budget about 16 MiB, excluding color. Verify actual imported formats and resident memory. Inspect the step from one sample to six on the same machine. Prefer shared texture resources. Avoid adding three triplanar lookups to distant hardware.

### Acceptance checks

| Place | Pass condition |
|---|---|
| Fountain and garden, both visits | West and east read as different building phases. Joints remain level and shadows move with the light. |
| Gallery at 0.5 m, 2 m and across the room | No swimming, repeating stains, black seams or shiny plaster. The ceiling has its own finish. Check two adjacent boxes with the light reversed. |
| Overlook and theatre aisle during a walk | No crawling grain, fabric shimmer or lost tread edges. The projected credit remains legible from both aisles. |
| Cart at all three stops, then the held case | Pattern stays attached through movement. Try both randomized placements, a wrong copy, an interrupted attempt and a second inspection. |
| Regression | Re-run the inventory, [museum routes](../tests/museum_routes.gd), [patrol checks](../tests/neighborhood_patrols.gd) and [world collision](../tests/world_collision.gd). Compare same-camera captures, material counts and frame time in the Compatibility renderer. |

The viewer uses a simple raking light for inspection. Check changes in the museum under its own cameras and fixtures.
