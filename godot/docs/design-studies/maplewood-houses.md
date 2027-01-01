# Maplewood Crescent house production plan

> Earlier design study. Some details have changed since this review. See the [level index](../level-plans.md) for current status.

## Shared understanding

Start the player on the public pavement near the market end of the block. From there, the porches, side passages, and rear lanes offer ways to observe a household before committing to an entrance. Build both floors of three houses inside the original Maplewood streetscape. Each house should ask a different question of the player. At Bennett, when is the garage useful? At Whitmore, who can see the crossing from upstairs? At No. 05, how far does a public invitation take you?

Use two repeatable scenarios, morning and after dark. The morning has deliveries, garage work, and a public viewing. After dark, the garage bay and viewing close, more upstairs rooms are occupied, and Collins takes different rounds. Give the player a way to change their approach and a way to leave after reaching each house's interior. [Neighborhood layout study](maplewood-study.png)

## Repository findings

- Review 86 gives us eight lots, the original garage and balcony, bronze porch downlights, and painted window interiors. It documents Margaret taking tea and raising binoculars toward the driveway, and Collins responding from the curb. Reuse that street-facing behavior and the existing character assets. Check interior clearances against the original meshes before finalizing any stairs, doors, or windows. [Unity scene and characters](https://drive.google.com/file/d/1xUQQVPJA9NtMaSZv6BQy2IcZo_kPCoz9/view?usp=drivesdk)
- Godot already has door collision switching, NPC vision rays, movement, and tests for collision and patrols. The current navigation bake reads solid colliders and sets step climb to zero. Prove the stair and landing with the player capsule and an animated NPC before committing to the same construction elsewhere. [Mission code](../../scripts/mission.gd) · [NPC vision](../../scripts/guard.gd) · [Collision tests](../../tests/world_collision.gd)

## Key decisions

- Build and test the shared street start, state reset, stair, window, and door behavior with Bennett. Once Bennett works in both states, Whitmore and No. 05 can proceed in parallel.
- Inside each house, approve the blockout first. Decoration can then place furniture and state props around the approved routes. Lighting can begin once openings and fixture positions are fixed, and finish against the dressed house. Each task has its own owner and review.
- Solid surfaces and closed doors block movement and sight. At designated clear windows, test that the glass blocks bodies and allows the intended view. After dark, new sight opportunities come from where NPCs stand and look. Use light to make those positions and routes readable.

## Ticket hierarchy

| House | Layout | Decoration | Lighting |
| --- | --- | --- | --- |
| Bennett No. 02 | `bennett_layout` | `bennett_decoration` | `bennett_lighting` |
| Whitmore No. 03 | `whitmore_layout` | `whitmore_decoration` | `whitmore_lighting` |
| Viewing House No. 05 | `viewing_layout` | `viewing_decoration` | `viewing_lighting` |

Nine subagents each drafted one planning assignment. The tickets below define the production handoffs. The level owner approves the layout, checks that both states agree across disciplines, and runs the integrated playtest.

## Leaf tickets

### Bennett No. 02

1. **Layout.** The south porch opens into a hall and sitting room. A west-wall stair reaches two bedrooms and a bath. The rear kitchen and mudroom connect the east garage and north lane. Let the player choose between the front approach, the side-yard garage while the bay is open, and the yard entrance from the lane. After dark, the porch and north yard still present different approaches. **Verify.** Given the bay is open, when the player approaches from the side yard, then they can reach the upper landing via the garage and mudroom and return via the back lane.
2. **Decoration.** After layout approval, dress the garage with a parked car, workbench, pegboard, and toolbox. Put boots and a lunch tin in the mudroom and give the upstairs bedrooms distinct textiles. Close the toolbox and return the keys to their hook at dusk. Give the car and workbench collision and keep small props away from the route. **Verify.** Given either prop state, when the player and resident cross the mudroom, then they clear the bench and door swing.
3. **Lighting.** After openings and fixture positions are set, use daylight at the open bay in the morning and original bronze porch fixtures after dark. Keep the west stair, kitchen threshold, and rear steps readable in both. **Verify.** Given matching viewpoints in both states, when comparing the porch and garage approaches, then the bay status and a usable next step are readable in each view.

### Whitmore No. 03

1. **Layout.** Connect the street porch to the sitting room and the side path to the rear kitchen. An east-wall stair leads to Margaret's room, the source balcony with a view toward the driveway, and a separate rear window overlooking the lane. Let the player time a front crossing around Margaret's tea and watch cycle or take the side route under a different sightline. **Verify.** Given Margaret is watching from the balcony, when the player steps from behind the stair or porch wall into her view, then sight begins only once the player clears the solid edge.
2. **Decoration.** After layout approval, use a worn porch mat, a breakfast setting, a reading chair, and tea items at the balcony. An open notebook and chair facing the street suggest the morning watch. After dark, turn the chair inward and clear the breakfast setting. **Verify.** Given either state, when Margaret makes her balcony-to-room circuit, then the chair and props leave the balcony doorway and landing passable.
3. **Lighting.** After openings and fixtures are set, use daylight to silhouette Margaret when she is on the balcony. After dark, use a warm room lamp visible at the window, a modest stair landing glow, and enough light to distinguish the yard edge. **Verify.** Given Margaret changes position, when observing from the street, then her silhouette appears only at an opening that actually exposes her, and the stair stays screened.

### Viewing House No. 05

1. **Layout.** The north porch leads to a public front hall and showroom. Put a screened main stair between the foyer and rear kitchen, with a private office and domestic rooms upstairs. In the morning, the public viewing gives the player a chance to watch the host before trying the stair. The south lane and a side passage offer separate approaches to the rear. After dark, shut the front to visitors, leaving the rear approach to the kitchen usable. Block out a compact service stair only if it fits the original shell and produces a genuinely distinct upstairs approach. **Verify.** Given the morning viewing is active, when the player enters the hall, then they can read where the public route ends. Given the viewing is closed, when they approach from the lane, then they can reach the upper level through the kitchen.
2. **Decoration.** After layout approval, place a viewing card, listing folio, runner, and flowers in the showroom. Dress the upstairs with desk papers and household items. At closing, turn the card to **Closed** and shut the folio. **Verify.** Given either state, when the player reads the porch and foyer cues, then the card agrees with public access and the path to the rear stays clear.
3. **Lighting.** After openings and fixtures are set, use daylight and a light interior finish to carry the eye into the morning showroom. After dark, leave a restrained porch glow and light the rear kitchen steps. Let upstairs window light follow the occupancy plan. **Verify.** Given the front has closed, when the player surveys from the street and then the rear lane, then they can read the closure and see the usable rear threshold without getting a view through the screened stair.

## Integrated playtest

1. Start outside the target lots in both states. Record the route the tester chose, the cue they acted on, and where they could retreat and switch approaches. Visit both floors of each house, then get back to the street.
2. Run the same routes with the player and appropriate animated NPCs. Check doors in both states, stair corners, furniture, balcony rails, and windows. Check positive sight through an exposed opening and blocked sight through walls, ceilings, and closed doors.
3. Restart each state and confirm door positions, props, NPC starting points, and schedules reset together. Capture morning and after-dark from the same positions on the Compatibility renderer and check that doors, stairs, and steps stay readable. Use restrained local lights and check frame time on the complete block.

## Assumptions and open questions

The room plans, household props, and changed schedules are proposals. The source lot positions, Margaret's driveway-facing watch, and the original porch lighting are reference points. Confirm the No. 05 service stair and all new openings in blockout. Character routes and room cues need a playtest once these houses are built.
