# Union Mercantile surface library

These five original, seamless material sets were generated for The Quiet Ledger from mathematical patterns in [generate-bank-materials.mjs](../../../scripts/generate-bank-materials.mjs). They contain no external photographs or third-party textures. The source and maps are part of this project.

| Set | Pattern repeat | Use |
|---|---:|---|
| Verde | 3.60 m | Veined green stone with a polished, rounded edge |
| Walnut | 1.46 m | Cabinet panels, beams and doors |
| Brass | 0.53 m | Brushed metal with fine scratches and tarnish |
| Pavement | 1.42 m | Terrazzo with diamond inlays and separator strips |
| Moquette | 1.08 m | Woven runners and stair carpet |

The generator uses Node.js 22.2 or newer. From the repository root run `node scripts/generate-bank-materials.mjs` and then reimport the Godot project. Runtime builds only need the imported textures. The albedo is sRGB, the tangent normals are OpenGL convention and the roughness is the linear red channel. Keep mipmaps on and use the committed import settings.

The [material factory](../../scripts/bank/finishes.gd) projects in world metres so the veins wrap over the counter edges. The [sky shader](../../scripts/bank/hall_sky.gdshader) supplies a static reflection of the window pattern, dark lower wall and ceiling lights. It does not capture changing characters or bills. The [contact shader](../../scripts/bank/contact.gdshader) adds soft contact at the cabinet bases, seats, feet and tabletop props. The steel lining, door and deposit boxes use the brass normal and roughness maps with a cooler alloy colour. The strongroom has 360 drawers in three walls of cabinets. Each wall batches the faces, locks and pulls with MultiMesh.

In the main hall the south windows cast morning light across the aisles. The five counter hoods light the trays. Windows 01, 03 and 05 also have face lighting for the staff. Two strip fittings behind the grille cast the bar shadows. The mezzanine and side rooms have separate reading, poster and desk lights.

The [lighting script](../../scripts/bank/hall_lighting.gd) fades small desk lights and distant wings before hiding them. Light at both ends of the west stair stays on while the public hall and basement fade in turn. The floor uses separate mesh sections to limit the number of lights competing for a single surface in the Compatibility renderer.

Run `godot --headless --path godot --fixed-fps 60 --script res://tests/bank_materials.gd` to check the worktop and display heights, material bindings, teller lights and active light count. The companion `bank_routes.gd` test walks all four paths through the two jobs and verifies the grille view. A separate test placement on the staff side checks the threshold and all four sides of the counting desk.
