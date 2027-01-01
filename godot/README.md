# The Quiet Ledger for Godot

Import `project.godot` in Godot 4 and press **F5**. To launch from a terminal in this folder, run `godot --headless --path . --editor --import` once, then `godot --path .`. The project uses GDScript and the Compatibility renderer. It was verified on Godot 4.7.2.

## Play

Choose **Controls** on the mission board or pause menu to change bindings. Select a key or button, then press the replacement. If it’s in use, the two actions swap. **Esc** or **Start** cancels a pending change. Both keyboard movement keys can be changed independently. Look and movement sticks stay fixed. Changes save locally in `user://controls.cfg`. **Restore defaults** resets both columns.

### Controller defaults

Use the left stick or D-pad to move through menus, **A** to select and **B** to go back. Disconnecting the active controller pauses the job. The prompts follow the last device you used.

| Input | In the field |
| --- | --- |
| Left stick / right stick | Walk / look |
| LB / right stick click | Sprint / crouch |
| A / X | Interact or pocket / place quietly |
| LT / Y | Hold for Kit’s eye / hold for notes and markers |
| RB | Cycle items |
| RT | Hold to read or aim, release to throw |
| B | Cancel a throw |
| Start | Pause or resume |

### Keyboard and mouse defaults

- **WASD** or **arrow keys** move, **mouse** looks, and **Shift** crouches.
- You walk by default in all six locations. Hold **Space** to sprint. In **Options & accessibility**, choose **Hold** or **Toggle** independently for crouch and sprint. Footsteps and camera movement follow the distance you cover.
- Hold **F** for **Kit’s eye**. Gold brackets mark visible items, including dropped coins. Green marks doors and exits. Red marks locked doors. Look around the room to spot clues within 12 metres. Release **F** to return to the normal view.
- A soft chime warns that someone is watching. A double bell signals a confirmed notice, a witnessed throw or a pressure alarm. **Audio alerts** can be switched off independently of footsteps and environmental sound.
- **E** interacts with the object you face. Hold **Tab** for field notes and markers showing direction, distance and floor. Release **Tab** to clear the markers.
- **E** pockets the item under the reticle. **R** cycles between coins, a wooden yo-yo, a mint tin and the Gazette as you collect them. The items are optional and stay with you for the current job.
- Hold **Q** to aim a distraction. The dashed arc and gold ring show its first impact. Release to throw, or right-click to cancel. Changing items, interacting or pausing cancels the throw. **G** sets an item quietly on a nearby flat surface. It can still catch the eye of someone walking past.
- With the **Gazette** selected, use **F** to find a green reading spot. Stand still there and hold **Q** to look occupied. This slows the first signs of suspicion at a distance. It cannot hide a witnessed act, fool a guard within 3.5 m or stop a pursuit. Reading in a private room provides no cover.
- Find a paper beside the comic at Bennett’s and a yo-yo on the garage workbench. Try Arthur’s Market for a place to read. In the gallery look for the upholstered bench by the west wall. At the bank, check both ends of the newsstand and the deposit counter.
- **Esc** pauses. The pause sheet shows your location, route and elapsed time. Restart and Leave ask for confirmation. Press **Esc** to cancel and stay paused.

### Maplewood calls and warnings

Sidewalks, yards and door approaches are public. During the morning viewing, you can also enter the showroom and parlour at No. 05. The stairs and the back rooms are private.

If someone sees you trespassing, the warning names the witness and counts down. Step outside or break their line of sight before it expires. An ignored warning costs Ghost and a nearby officer can hear the report. Collins needs a fresh sighting to start pursuit. A witnessed theft skips the warning.

Try throwing a coin outside the garage side door. If Harold hears it and reaches the closed door, he pauses for three seconds. Look for “Who’s there?” nearby. Leave the door shut and he returns to his rounds. Open it during the pause and he can follow the noise outside and find the coin.

Take the folded property listing at Arthur’s Market. Hold **Tab** to see where to try a call. Face the doorway, hold **F** to see the pretext and press **E** while holding **F** to use it. Pressing **E** alone still operates the door.

| Door | What Kit calls | Who steps away |
| --- | --- | --- |
| Bennett rear | Paper delivery! | Reader |
| Whitmore garden | Flour delivery! | Baker |
| Viewing House rear kitchen | Here for the viewing! | Estate agent |

Each household answers once per attempt. A busy resident may ignore the call, so try again when things settle. Pack a substitute first and plan a second entrance. Watch the resident turn away before taking the prize. A call gives you time to make a swap, but anyone with a clear view can still witness it.

Someone who notices a gap can call out to another member of that household. The listener may turn to check. A missing object is evidence even if nobody saw Kit take it.

To check Collins’s morning and night circuits for 15 simulated minutes each, run the following from the Godot project folder.

```sh
godot --headless --fixed-fps 60 --script res://tests/collins.gd -- --long
```

### The den

Use the arrow keys and **Enter**, or click a print in the ledger to open its briefing. Each location has its own illustration. Choose either route, time or job to start. The description is part of the button. **Esc** returns to the same row in the ledger.

The opening row is **01 · Maplewood Crescent**. After a successful job, **Next chapter** follows Kit to Bellwether College, the Museum Gallery, the Conservatory, Linden City Museum and Union Mercantile Bank. All six are open for replay.

Choose **Kit’s ledger** beneath the framed paper to read six memories in her own words. For the route Kit remembers, choose **Dean for a Day** at college and **Opening Night** at the museum. Each results slip reflects the job you actually chose. Choose **Ruth’s copy** on the final results slip for Kit’s account of the morning after.

**06 · Union Mercantile Bank** opens both jobs directly. Start with the anniversary programme at the red and cream kiosk on the pavement.

**Quit** closes the game after confirmation.

The mission board hangs in her den. Click the framed newspaper or choose **Read clipping** to enlarge it. **Esc** returns to the job index. The first clipping advertises the Saturday pie social. Each results screen replaces it with the latest public story, saved locally in `user://framed-gazette.json` in the language it was printed in. Private route details stay on a separate slip. Leaving a mission early keeps the previous clipping.

Choose a destination on the mission board. In the Museum Gallery and Conservatory, recover the primary objective and reach the south gate. Both recovery missions also have an optional ledger page. A clean extraction earns **Ghost eligible** when the attempt has neither a confirmed person notice nor a pressure-sensor crossing.

A thrown item can draw a patrol without hurting anyone. The wooden yo-yo makes a soft knock (7 m), a coin clinks (14 m), and the mint tin rattles (18 m). A closing door can intercept a throw. After a wall hit, look at the base of the wall. Use **E** to recover an item before a guard, visitor or bank customer picks it up. NPCs leave untouched props alone. Once they pocket a loose object, it’s gone for this job. Recovery leaves witness reports intact.

The nearest available guard investigates the sound at impact. Guards and visitors who saw you release it recognize the source and ignore that distraction. A witnessed throw still spends a coin. If all nearby guards are already investigating coins or the spot is out of hearing range, you keep it. The owl and the fitted case each occupy both hands.

Guards can hear a coin within 14 m and ordinary footsteps within 4.2 m in restricted areas. A solid wall or glass between the noise and the listener halves the range. A floor-height difference over 2 m excludes that listener. Walking into a wall makes no footsteps. Wet steps on the Conservatory walkway carry up to 7 m.

### Union Mercantile Bank

Small groups arrive through the clock doors and leave by the arcade. Watch for depositors at the writing desk, passbook holders on the vinyl benches and cheque customers heading straight to windows 01, 03 and 05. Kit can pass through the lines. Customers don’t count as witnesses during the exchange.

- **The Last Dividend** takes you left to Nell at Payroll. Compare the staff number and her old name with the certificates. Take the west staircase down, turn right and follow the green runner to Room 1. Turn left at the landing for the attendant and the safe deposit grille. Face the locked gate and press **E** for a closer look into the open vault. Press **E** again or move to step back. For the alternate route, go up the east stairs and cross the bridge to the trust hearing.
- **The Founders’ Cup** takes you right to the arcade. Read the rubbing, choose a corrected dedication at rehearsal upstairs and take it to the lectern. You can also bring the engraver straight to the microphone below the hall clock.
- **The first dollar** is on the red table. Stand on the entrance side and look at each bill. Compare its last two digits and crease with the souvenir. A missed guess is harmless.
- Once Kit holds both dollars, **Tab** shows the order in which the clerk and photographer watch. Look at the brass frame, green ledger or Collins on the right and press **E**. Each turn waits for you. A watched placement ends that demonstration. You keep the invitation and can try again, but the witness remains on the record.
- Close the ledger with **E**, walk outside through the clock doors or arcade, then press **E** for the Gazette. The [design study](docs/bank-level.md) includes solutions and the [browser prototype](docs/bank-plan.html).

### Pursuit and the next edition

When a guard sees you take the Glass Moth, the chase starts immediately. Security can also identify you after prolonged exposure or by recognizing stolen goods. A civilian who identifies you can alert officers within 18 m on the same floor for ten seconds. They need to see you for themselves before giving chase, even on public ground. Finding an empty display alone reveals no suspect.

**Break sight before the countdown runs out.** A guard who keeps you in clear reach (1.6 m) for three consecutive seconds catches you and ends the attempt. Opening a gap or getting solid cover between you resets that guard’s countdown. Security can sprint at 5.3 m/s to your 4.1 m/s. Use a sharp turn around cover while the guard is moving fast. In the Gallery, try doubling back around the tall display wall.

You cannot leave during a chase or search. **Each guard’s four seconds start on arrival at your last sighting.** While a guard is on the way, the display says “checking last sighting.” Stay hidden through the entire search. Being seen again gives that guard a new destination and a fresh four seconds. Once clear, you can complete the job as a Recovery. Witnesses stay on the record.

In Maplewood, Collins can investigate reports, go around windows, open unlocked doors and check a rear lane. Shutting a door buys time to get behind cover. If he sees you cross the lane when he opens it, he can follow you again.

The Gazette prints a fresh story when a job ends. A witnessed coin toss might open one edition while the next leads with the empty display case. The paper keeps the same edition if the results screen redraws and skips the previous headline on replay. It draws from lasting facts about the attempt, including confirmed witnesses, physical traces and the objective. A sighting and a pressure reading are independent. For example, security can chase a thief who left the mat untouched. A quiet survey in Maplewood leaves the property listing in the local news. The private record below the newspaper keeps your route, time and result separate from the public account.

### No trace

Maplewood and the Museum Gallery have an optional **No trace** result. Hold **F** to find visible substitutes, waste chutes and bins. Hold **Tab** for the next cleanup task. Press **E** to pack a substitute before taking the original. Kit makes the swap in one movement. If you take the original first, bring the substitute back and press **E** at the empty spot before someone notices.

| Target | Stand-in | Chute | Recovery bin |
| --- | --- | --- | --- |
| No. 02 comic | Moonbound #6 on the upstairs dresser | Back hall by the rear door | Behind the house |
| No. 03 pie | Enamel dome on the kitchen worktable | Beneath the kitchen clock | In the back garden |
| No. 05 ledger | Sample book on the showroom sideboard | Upstairs office west wall | Outside the west wall |
| Glass Moth | Study model on the east shipping crate | East face of the Collections drawers | West side of the drawers |

Aim at a chute and press **E** to send the real item to its bin. You can also hide it directly in the matching bin. Use **E** at the bin to recover it. The chute only works in one direction. You must have the originals with you at the market or the gallery exit.

A resident can discover a gap without seeing Kit. A witness can also catch her making a swap, handling the stash or carrying stolen goods at close range. For **No trace**, cover every gap, avoid witnesses and sensors, retrieve your distractions before someone pockets them and leave each Maplewood door as you found it. Stashing is optional. Ordinary completion remains available after a discovery.

### The Museum Gallery

The Service route starts facing the collection drawers near the optional accession ledger. The Skylight route spends one silk line and starts under the north landing. Either entry leads to *Wings at Dusk*. Watch the patrol, stop on a brass line outside the red pressure mat and aim at the Glass Moth. Press **E** when the prompt confirms a safe reach. Take the moth to the south doors below the illuminated exit sign. The **Gallery Linux** and **Gallery Windows** export presets open this briefing directly.

### The Conservatory

The Conservatory's irrigation valve thickens the mist and makes the marked walkway more audible. Crouching reduces the chance of being seen and keeps footsteps below the guards' hearing threshold.

Both starts are outside Aster Conservatory and can use either entrance. On the terrace, take a spare invitation or listen to the garden club member long enough to learn the Briar Society's name. Reception accepts either for a visitor pass. Present the pass at the foyer door or cross while the usher holds it open.

In the delivery court, a shift tag unlatches the potting door. The groundskeeper also opens it during rounds. Inside the foyer, choose the central checkpoint or the east aisle. Either entrance door can be unlatched from inside. The South Gate call box is by the taxi rank.

The orchid has two interlocks. For the latch, use the keeper's key or learn the release code from the show orders in the foyer or delivery court. Present a shift tag at the foyer custody desk to authorize a key pickup. The collection guard also unlocks the cabinet briefly during his west-bay inspection. The exhibit release opens the latch for 18 seconds.

For the pressure tray, bring the matched ballast from the back of the potting room or use the inspection relay in the rear east aisle for a 12-second hold. The show orders also let you request a calibration at the foyer handover desk. The collection guard isolates the tray for 16 seconds when he next reaches the case on patrol. Either latch method works with any of these tray methods.

### Maplewood Crescent

Choose **Morning** or **After dark**. At ten years old, Kit sees the houses from a lower viewpoint. Look at each object and press **E** in any order.

- **Bennett No. 02** has a red Moonbound comic on the low tea table.
- **Whitmore No. 03** has a cherry pie on the breakfast table.
- **Viewing House No. 05** has a green bank ledger on the upstairs desk.

Hold **Tab** for the checklist. Bring all three back to Arthur’s Market and press **E** for the gossip. The garage bay and public viewing close after dark. Use the sides and rear lanes, and watch for Collins's changed rounds and Margaret at Whitmore's balcony. Restart restores the selected schedule, door positions, and props.

Bennett’s garage extension and bicycle repairs, Whitmore’s older veranda and garden supplies, and the Viewing House’s half-packed bedroom give each property a different history. The market puts out produce and newspapers for the morning schedule and covers its bins for the evening schedule.

Look beside the market hours sign for an optional folded property listing. Press **E** to pocket it. **Tab** keeps the side and rear access notes for the rest of the attempt. The listing is separate from the three keepsakes.

The market, neighboring lots, tree positions and parked cars come from `Maplewood-Night-80.blend`. Godot builds the trees, fences and three playable houses around the source lot layout. Bennett has a side garage door from the lane, Whitmore has a west garden entrance, and No. 05 has a rear exterior stair to the office. See the [Maplewood house review](docs/maplewood-house-review.md) for the interior layouts and route checks.

### Bellwether College

Choose **Brief Bellwether College** and start either job at the south bus stop. The residence hall is west of the quad, the auditorium is east, and Academic Hall is north. Leave by the bus stop or the marked service-lane exit.

In **Final Papers**, identify History 204 using the course notice in Academic Hall or the print-room job sheet. Take a packet through the rear service entrance before collection, or use the public stair to reach the upstairs faculty copy. If you take the long east service road, hold **Space** to reach the print room before collection. The upstairs copy stays available after the print-room pickup ends.

In **Dean for a Day**, pick up the mock diploma and cardboard owl in the residence. Use the auditorium foyer and central aisle or go around to the north loading door. The owl slows movement and requires standing. The backstage prop table lets you set it down and pick it up again. Place both props at the awards podium and leave.

Each building has one open upstairs casement among its glazed windows. Stand beneath the open leaves, look up, and press **E** to spend your one silk line. The residence elm offers a slower climb to the same bedroom window without using the line. Stand beside the trunk and look up at the low bough. If anyone sees you climbing, the attempt ends. Both climbs require free hands.

Aim at a wall switch or the small toggle on a desk lamp and press **E**. Ceiling fixtures and desk lamps are separate, and the auditorium has independent house and stage controls. The campus exterior switch is just inside the Academic Hall service entrance.

See the [signage review](docs/signage-review.md) for the locations checked in Bellwether College and Maplewood Crescent and the findings from both passes.

### Linden City Museum

Select **Explore Linden City Museum**. Both visits start at the fountain facing the 1908 entrance. The garden and the school doors to the right are also open. The north passage links the wings on all three floors. Behind the stair doors, the left flight goes up and the right flight goes down. The public lift near the rotunda serves G and 2. Look at the desk, post or door you want to use and press **E**.

- **The Second Casting** takes place during installation. Check a repair record at the registrar’s desk or visit conservation or photography on B1. Find the moving trolley on G. Aim at each cup and press **E** to inspect. Compare the mark and the foot, then press **E** on the inspected candidate to try the case. A witness can interrupt you. The tray makes another circuit. Carry the case to the garden or school pickup post outside. To free your hands, use **E** at the information desk while no staff member is watching. Return to that desk to collect the case before leaving.
- **Opening Night** takes place at dusk. Restore Ada Vale’s credit through the label workshop, lecture projection or curator. Look for the name of the guest who recognizes the correction. Leave by the main steps, garden or school pickup.

The [museum brief](docs/museum-level.md) records the playable scope and the longer-term design. The [route atlas](docs/museum-plan.html) shows the floor plan and evidence trails.

#### Museum desktop builds

The **Linden Linux** and **Linden Windows** export presets open the two-visit briefing directly. The regular project still opens the mission board. With Godot 4.7.2 and its matching release templates installed, run these from the Godot folder.

```sh
mkdir -p ../build/linux ../build/windows
godot --headless --path . --export-release "Linden Linux" ../build/linux/Linden.x86_64
godot --headless --path . --export-release "Linden Windows" ../build/windows/Linden.exe
```

Keep each executable and its own `Linden.pck` together. The [material audit](tests/museum_material_audit.gd) checks the six finishes, upward parquet faces, moving cart, condition drawing and repair mark.

## Level plans and art direction

See the [level index](docs/level-plans.md) for the design studies, [color chart](docs/design-studies/level-colors.svg), and [The First Dollar](docs/bank-level.md) for the bank finale.

### Planned level · The Marlowe Hotel

The hotel is in preproduction. The [level brief](docs/hotel-level.md) explains the jobs, visual direction, staff routines and first playable test. Open the [illustrated plan](docs/hotel-plan.html) in a browser for the floor layouts, service overlays and route comparisons. The hotel is not on the mission board yet.

## Character expressions

All four street models share the same expression controls. The original walk and idle poses play first. A small skeleton follows the animated eyes and controls gaze, blinks, brows, mouth, head turns and tilt. Each NPC has its own timing and resting smile. Their movement, sight ray and suspicion rules remain independent of the facial animation.

Close visitors greet a visible player. Guards look toward disturbances, become suspicious above 20 points, show alarm above 65 and turn stern on confirmed detection. Relief follows a return below the first warning threshold. In Linden, look for the attendant interrupting the cup lift, the porter checking the tray and the reader recognizing Ada Vale’s name.

The rig uses the material order and rest landmarks of the four original GLBs. When replacing a model, check the face surface and landmark rules in `scripts/face_rig.gd` and the eye sampling in `scripts/maplewood_locomotion.gd`. Verify the new rig with the headless expression test and rendered portraits.

### Field display

The top-right instrument tracks two different things. The left symbol changes as you move. A closed eye means no active sighting, two people mean you are blending with a group, and a crossed eye means the group blocks a sightline. An open eye means someone is watching, with rays when a sighting is confirmed. In Maplewood and the Gallery, **WATCHED** on an action means a witness can see both you and what you are about to handle. An unobstructed observer takes priority over group cover.

The report on the right starts with a check. An exclamation mark remains for the rest of the attempt after a confirmed witness or the Gallery pressure sensor costs you Ghost eligibility. It is independent of how visible you are now and of collectible clues. Changes to your objective or inventory appear on a paper slip at the bottom left for three seconds and fade. A new change refreshes the same slip. Hold **Tab** to read the full objective, inventory and status in words. Interactions, dialogue, brief restricted-area warnings and active Conservatory timers appear when relevant.

Under **Esc → Options & accessibility**, preview **Enamel**, **Case file** and **Viewfinder** in **HUD style**. **Icon labels** and size apply to the player instrument and NPC icons. **NPC indicators** affects only character reactions. Turn **Debug display** on to replace the instrument with persistent objectives, inventory, stealth details, clock, event history and controls. The settings apply on return to play and persist across missions.

### Character indicators

Open **Options & accessibility** on the mission board, in a briefing or from **Esc** during play. The legend shows the selected viewing distances. Choose **All reactions**, **Alerts only** (curiosity through confirmation), or **Off**. Labels identify the reaction, and names identify individual characters. The settings persist locally in `user://indicators.cfg` across all six maps.

| Reaction | Symbol | Default range | When it appears |
| --- | --- | ---: | --- |
| Calm | None | — | No active reaction |
| Happy | Smile | 3 m | A visitor smiles at you for up to 2 seconds |
| Friendly | Speech bubble | 4 m | A visitor greets you with a remark |
| Relieved | Checkmark | 6 m | Suspicion subsides, fading over the last part of 1.5 seconds |
| Curious | Question mark | 10 m | Someone takes an interest |
| Suspicious | Eye | 18 m | Suspicion passes 20 |
| Searching | Magnifying glass | 25 m | Investigating a disturbance |
| Alarmed | Exclamation mark | 20 m | Suspicion passes 65 |
| Confirmed | Police shield with a brass rim | 30 m | A guard sees you at full suspicion or a witness interrupts the cup theft |

The HUD drops a reaction as soon as the character’s eyes leave the screen or opaque cover blocks them. A small distance buffer keeps icons steady at range boundaries. Changing the display range leaves AI vision and hearing unchanged.

At the default settings, up to five indicators appear. Characters within 6 m and confirmed witnesses keep individual icons. Farther away, a count combines nearby matching reactions that overlap on screen. Searches must also share a destination. With limited space, the HUD prioritizes the most urgent reactions, then people near the reticle and close to the player.

### Shared attention

When a guard first becomes suspicious, nearby guards and visitors can follow their gaze. The interrupted cup theft at Linden can draw attention too. People within 5 m need a clear view of both the observer and the original spot. They must be on roughly the same level and able to see the observer at least peripherally.

People react after a short, individual delay. Walkers slow down, turn and look for about two seconds before resuming their route. A question mark indicates curiosity. A guard who turns toward you can spot you independently using their usual range, sight and access rules. Moving away leaves bystanders looking at the old location. They gain no suspicion from the cue itself, and a five-second cooldown prevents immediate relays. Investigations and scripted inspections take priority. This works with HUD grouping enabled or disabled, even with all indicators turned off.

### Blending into groups

Walk into an opening between at least two people talking or travelling together. Stay upright at walking pace or stand still for three quarters of a second. Ordinary passersby do not count toward another party. Look for the exhibition staff between the Gallery display and the south doors, the Conservatory show party, the neighbors by Bennett’s garage, the College choir and the Linden art club. Groups split up to run errands and return to the meeting spot. Their conversation appears in the prompt when the whole group is close.

Hold **Tab** or enable **Debug display** for the group readout. The two people on the minimal HUD mean you have joined the group. A crossed eye means a companion is screening you.

- **Blending in…** means you are settling into the group.
- **In the group** means suspicion below the alarm threshold can fade faster when the observer loses sight of you.
- **Screened by the group** means a companion is between you and an observer who would otherwise spot you. Another watching observer with a clear angle takes priority and changes this to **In group • still visible**.

Observers closer than 3.5 m, alarmed guards and recent witnesses can see past the group. Running, crouching, carrying the mascot or cup case, moving away, or attracting a companion’s attention breaks cover. Interactions and throwing a coin interrupt it for 1.5 seconds before you can blend again. Footsteps, the Gallery mat, witnessed thefts and window climbs still follow their own rules. Blending cannot erase a confirmed notice.

## Collision checks

Run the headless check from this folder to verify starts, patrol navigation around solid cover, player collision, sight and interaction blocking, alternate Conservatory access, both orchid interlocks, and the imported NPC meshes and costume overrides.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/pursuit.gd
godot --headless --path . --fixed-fps 60 --script res://tests/maplewood_escape.gd
godot --headless --path . --fixed-fps 60 --script res://tests/controls.gd
godot --headless --path . --fixed-fps 60 --script res://tests/gazette.gd
godot --headless --path . --fixed-fps 60 --script res://tests/den.gd
godot --headless --path . --fixed-fps 60 --script res://tests/gallery_stealth.gd
godot --headless --path . --fixed-fps 60 --script res://tests/world_collision.gd
godot --headless --path . --fixed-fps 60 --script res://tests/character_alignment.gd
godot --headless --path . --fixed-fps 60 --script res://tests/character_expressions.gd
godot --headless --path . --fixed-fps 60 --script res://tests/character_indicators.gd
godot --headless --path . --fixed-fps 60 --script res://tests/field_hud.gd
godot --headless --path . --fixed-fps 60 --script res://tests/shared_attention.gd
godot --headless --path . --fixed-fps 60 --script res://tests/social_groups.gd
godot --headless --path . --fixed-fps 60 --script res://tests/childhood.gd
godot --headless --path . --fixed-fps 60 --script res://tests/maplewood_access.gd
godot --headless --path . --fixed-fps 60 --script res://tests/college_routes.gd
godot --headless --path . --fixed-fps 60 --script res://tests/museum_routes.gd
godot --headless --path . --fixed-fps 60 --script res://tests/museum_material_audit.gd
godot --headless --path . --fixed-fps 60 --script res://tests/neighborhood_patrols.gd
```

The Gallery test walks both entries through extraction, samples all four faces of the mat, and checks movement and hearing against the same isolated floor and wall on every map.

The [cast and sightline notes](docs/character-alignment.md) cover both visits to all six maps. The character test checks uniform assignments, staff pins, pose height and visibility across cover.

The patrol check runs both Maplewood schedules, both Bellwether jobs and both museum visits. It checks each guard and visitor for missed stops and overlaps with solid scenery or glass at every physics tick.

## Project structure

- `main.tscn` and `scripts/game.gd` connect the mission board, route selection, pause, and debrief.
- `scripts/gazette.gd` selects the facts and news angle for the debrief. Edit [gazette.csv](localization/gazette.csv) to add wording or languages for the newspaper and results screen. See the [translation guide](localization/README.md) for shared phrases, map overrides and testing. Use `Gazette.new(mission, "", 1972, "es")` to reproduce a Spanish sample with a fixed seed.
- `third_party/gdtracery/` contains the grammar engine from [GDTracery](https://github.com/Althar93/GDTracery/tree/f87e454480ce2699bd0efa59a8deb003c35f03ef), a GDScript port of Kate Compton’s Tracery, under [Apache 2.0](third_party/gdtracery/LICENSE.txt). The unused English modifiers are omitted. The game generates articles offline.
- `scripts/mission.gd` launches the maps and manages tools, interactions, and attempt state.
- `scripts/conservatory_grounds.gd` builds Aster Conservatory's exterior, foyer, and delivery court.
- `scripts/maplewood/` builds the neighborhood from the original street asset and separates each playable house's layout, decoration, and lighting.
- `scripts/college/` builds the two college scenarios, with independent building layouts, dressing, lighting, item models, and cast routes.
- `scripts/museum/` builds Linden from the room schedule, with separate exhibition, trolley, cast and mission scripts.
- `scripts/player.gd` implements first-person controls, collision, and footsteps.
- `scripts/guard.gd` implements patrols, sight, suspicion, and sound investigation.
- `assets/characters/` contains the Collins, Harold, Margaret, and Connie meshes from the Maplewood Crescent street scene in `Maplewood-Night-80.blend`. The Gallery uses Collins's original uniform. The Conservatory reuses the street meshes with alternate garment colors over the original textures. [Maplewood Crescent Unity review 80](https://drive.google.com/drive/folders/1G-yEpbzy52YUmssl5IHEeKWUs9WW3haM)
- `scripts/maplewood_locomotion.gd` samples the original Unity `HaroldWalk`, `ConnieWalk`, `ConnieIdle`, and `CollinsWalk` cycles as glTF blend shapes. Collins uses the first authored `CollinsStop` pose when stationary and Unity's 1.25 m stride when moving. Margaret's walk is adapted from Harold's cycle. Each walk phase follows distance traveled. [Maplewood Unity Review 01](https://drive.google.com/file/d/1I50yEUfG9Ryog0m-KipqHoenSNwRlzit/view) · [Collins walk and stop source](https://drive.google.com/file/d/1JXf_WGkolklV3GJQksDFXRkKiVV1q7cL/view)
- `scripts/field_ui.gd` builds the mission screens and HUD with native Godot controls.

### Pickups and costume trial

On either Gallery or Conservatory visit, hold **Tab** to confirm that you have the optional ledger. At the Conservatory, the invitation, enamel shift tag, key and tray ballast leave their stands on pickup. The key box opens during inspection or after sign-out. Reading show orders leaves the clipboard in place. Neither costume is needed for the original routes.

For a costume run, choose Bellwether College and **Dean for a Day**. Take the diploma and owl to the north loading passage. Leave the owl on the prop table, follow the dressing room signs, open a door and aim at the clothes rail. Press **E** to wear a garment. Use an occupied rail to exchange clothes or the empty hanger to return to street clothes. The garment you remove stays on that rail. Hold **Tab** to see your outfit and whether the owl is staged. Restart restores both rooms.

- **Dressing 1** starts with the blue-green crew coat. It helps in the ground-floor loading passage even when you carry the owl.
- **Dressing 2** starts with the burgundy academic gown. It helps on the stage without the owl. Try placing the owl on the first trip and coming back with the diploma.
- A matching outfit slows visual suspicion to 40% of the ordinary rate at 3.5 m or farther. Close inspection, alarm, crouching, running and 1.5 seconds after an interaction or coin throw remove that advantage. Clothing never erases evidence. The outfits give no special access to the dorms, academic offices, windows or locked doors.
- This is first-person. Clothing is modeled on the racks and tracked in field notes. There is no new player body or dressing animation.

Run the scripted aiming, cancellation, witness, pickup and costume checks with the following commands.

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/coin_throw.gd
godot --headless --path . --fixed-fps 60 --script res://tests/pickups_wardrobe.gd
```

### Den artwork and type

The den background and the Glass Moth engraving in `assets/den/` are original AI-generated artwork. Godot draws the frame, mounting corners, paper and print at runtime. The bundled [Courier Prime](https://github.com/google/fonts/tree/main/ofl/courierprime), [Fraunces](https://github.com/google/fonts/tree/main/ofl/fraunces), [Source Serif 4](https://github.com/google/fonts/tree/main/ofl/sourceserif4) and [UnifrakturMaguntia](https://github.com/google/fonts/tree/main/ofl/unifrakturmaguntia) fonts use the SIL Open Font License. Each license is included next to its font and in the export presets.
