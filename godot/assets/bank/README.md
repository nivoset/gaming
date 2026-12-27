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

The [material factory](../../scripts/bank/finishes.gd) projects in world metres so the veins wrap over the counter edges. The [sky shader](../../scripts/bank/hall_sky.gdshader) supplies a static reflection of the window pattern, dark lower wall and ceiling lights. It does not capture changing characters or bills. The [contact shader](../../scripts/bank/contact.gdshader) adds soft contact at the cabinet bases, seats, feet and tabletop props. Two local spotlights cast shadows in addition to the sun.

Run `godot --headless --path godot --fixed-fps 60 --script res://tests/bank_materials.gd` to check the worktop and display heights and material bindings. The companion `bank_routes.gd` test walks all four paths through the two jobs.
