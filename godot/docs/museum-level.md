# Linden City Museum · Hands That Made Linden

**The Quiet Ledger · Map 07 · First playable · Adult protagonist · Autumn 1972**

At the fountain, a school group peels off toward a concrete wing. A porter crosses the windows of the stone building with a silver cup. On the opening program someone has pencilled a question beside the artist’s name. Choose one of two visits to the same exhibition. The bank offers backstory. Neither job requires playing it first.

![The bronze ribbon, visitors and a cup trolley at the turn into the sculpture court](museum-art/court.png)

Open the [illustrated plan](museum-plan.html) in a browser. Choose a job and **Trace this route**. Switching floors keeps that selection. Gold rooms and dark red thresholds show the proposed path. **Try the puzzle** compares the two castings with the bench positions exchanged. The picture is concept art. The maps use planning dimensions.

| Visit | Why enter | Three playable approaches | End condition |
|---|---|---|---|
| [The Second Casting](museum-cup.md) · installation afternoon | Steal the workers’ original Founders’ Cup before it is confused with the teaching copy | Registrar’s repair drawing, a conservation demonstration, or numbered contact prints | Identify the repaired foot and stamp. Leave with the original in its fitted case by the garden or education pickup. |
| [Opening Night](museum-opening.md) · dusk reception | Restore Ada Vale’s credit on a painting attributed only to her workshop | Reset a caption, project the signed edge or get a catalog correction announced | Confirm a visitor learns her name, then leave through the rotunda, garden or school entrance. |

The first job rewards getting an object out unseen. The second needs a witness. Give the same docent two different functions. Their attention makes the transfer risky on the first visit. On the second, they can be the person who reads the corrected line to a group.

## Current Godot build

The [six museum finishes](museum-materials.md) now run in both visits. Compare them in the [interactive surface viewer](museum-materials.html). During installation the registrar displays a drawing of the foot repair and punches. Both cups have open bowls, a rolled lip and open handles. The original has a continuous crescent seam. Its position still changes between attempts.

The [desktop export presets](../README.md#museum-desktop-builds) start on the Linden briefing. The full mission board remains available.

Choose **Explore Linden City Museum** on the mission board. Both visits use the same three floors. The day visit adds a porter and a trolley to the 22 staff and visitors. The dusk visit uses real sight checks for three potential readers. The guest who notices the restored credit is recorded in the event log.

The [route tests](../tests/museum_routes.gd) walk two complete routes from the fountain using movement input. They take the cup via the register and sculpture court, then restore the credit via the label press on a fresh visit. Separate interaction tests place the player near each station for the six evidence chains. They cover a rejected copy, an interrupted transfer, the visitor lift, the north stair, clear glass, a wall and the photography door. The [schedule test](../tests/neighborhood_patrols.gd) checks each patrol in both visits.

The atlas and specialist notes below describe the full design. In this build the cart circulates on G between the landing, court and loan gallery. B1 supplies evidence. The freight transfer, escorted groups, changing event schedule and final closing count are still planned. The public lift switches floors instantly. The approach is level. The service rooms and surrounding streets have an initial furnishing pass. The route atlas remains a planning drawing.

## The building in section

Use metres from the northwest corner, x east and z south. Start 38 m south of the rotunda, near x 23, z 82. The diagram compresses the exterior approach. The 88 × 44 m envelope includes the open garden. The 44 m west block dates to 1908. The 28 m east block and the 16 m link date to 1966. The north walk and garden provide independent crossings. Retain the old exterior stone sill where the new link meets the wall.

| Storey | Provisional datum | Arrangement |
|---|---|---|
| Upper | +5.4 m | West library, permanent gallery, curator, mezzanine and sculpture overlook. North bridge to the teaching studio. East booth projects north over the seats. Reserve a separate return past the AV store. |
| Ground | 0 m | Rotunda and loan gallery open onto the double-height sculpture court. The bronze ribbon anchors the garden turn. The east lecture foyer ties the school entrance to the print room. The registrar watches the loan landing. |
| B1 | −4.2 m | Lowered receiving court north of the west block, dry handling passage, conservation and photography. Keep wet processes and quarantine separate from padded storage. Provide plant access on the east side. No basement beneath the open garden. |

Reserve the west, north, east and theatre stairs on all three storeys. The grand stair and visitor lift serve G and upper. Use the freight car for rolling collections. Keep public movement through the garden on grade with a gently sloped approach on the school side. Draw the main steps, alternate level walk, ramp, north discharges and staff doors in section before freezing wall positions.

The first full-size test should include the rotunda, loan table, court, garden, school pickup and north walk. Give a player with the case a real choice when a gate closes. Extend down to the workrooms for a moving handoff, then build the print and projection rooms for the second visit.

## Operations and review

- [Staff and crowd choreography](museum-staff.md) tracks who moves an object, what changes in view and how an interruption affects the next room.
- [Period references](museum-period.md) distinguish historical examples from the fictional expansion. Use the [level colors](design-studies/level-colors.svg) with different finishes for stone, paint, fabric and silver.
- Provide a relief air path and blackout to the booth. Separate the photo exhaust, teaching-room air and display humidity controls. Reserve service cupboards next to the north landings without reducing stair widths. Avoid wet runs above the collection store.
- Stage the basement tour behind a viewing rail with a staff gate to the workbench. Keep the contact-print table on the visitor side. No player path needs a duct, a freight shaft or a forced doorway.

| Review item | Finding and action |
|---|---|
| Layout and adjacencies | The schematic has 76 connected zones and 102 connections including 12 changes of floor. Two open volumes are excluded. No horizontal room rectangles overlap. These checks use all proposed openings, independent of permission. |
| High · B1 receiving and stair discharge | The loading ramp and stair exits share a north frontage. Separate the depressed vehicle court from the exit walks in the first section. Verify emergency discharge, occupancy and access with the final site plan. |
| High · G and upper | The lecture screen, port and last row need a section. Test the signed lower edge from both side aisles and wheelchair positions. Check the sculpture monitor and bridge against the court roof. |
| High · Case handling | Test a loaded trolley turning through the landing and an adult carrying a case through both exits. Use the project’s 0.36 m player radius and standing and crouched eye heights of 1.64 m and 0.89 m. Account for the case and actual door swings. |
| Medium · Visitor clues | Check whether guests can follow a late handoff without a marker. Verify closed doors block sight, clear glazing stops bodies and a plinth only hides what is behind it. |

Ready for a layout prototype. The existing Glass Moth introduction remains a separate mission. Godot geometry, staff scheduling, visibility, NPC collisions, building systems and code compliance are unverified.
