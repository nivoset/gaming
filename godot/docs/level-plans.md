# The Quiet Ledger · Level plans and art direction

The board follows [Kit’s ledger](../scripts/kit_ledger.gd). Five destinations are playable. The final chapter has a briefing and a written ending. The Marlowe remains a separate design study.

## The story on the board

| Chapter | Place and year | What changes for Kit |
|---|---|---|
| 01 | Maplewood Crescent · 1960 | Kit steals a comic, a pie and a bank ledger. She starts writing down the neighbours’ guesses before she’s even tasted the pie. |
| 02 | Bellwether College · 1968 | She gets the same rush twice, once on the stage and once reading about it. She nearly tells her roommate Ruth. |
| 03 | Museum Gallery · 1969 | She posts back the Glass Moth wrapped in the college clipping. Collins connects the two cases. Kit stays to hear him talk. |
| 04 | Aster Conservatory · 1970 | Ruth loses pay over the Moon Orchid. Kit sends the evidence that clears her to the Gazette. Collins wonders why she chose a newspaper. |
| 05 | Linden City Museum · October 1972 | Ruth wants her aunt Ada credited. Kit discovers who held the door at college. In the programme she spots the dollar from her childhood ledger. |
| 06 | Union Mercantile Bank · December 1972 | The bank balances to the penny. A child spots the switch. Collins knows where to find the thief and still has a whole crowd to choose from. |

The memoir follows *Dean for a Day* and *Opening Night*. The Gazette reports the chosen job and any witnesses. Kit’s response belongs on the private slip. A witness can see what happened without learning her name.

## Production index

The map numbers below follow the original design sequence.

| Map | Player question | Design record |
|---|---|---|
| 01 · Museum Gallery | Can I recover the Glass Moth without crossing the pressure field? | [Service and skylight starts](../scripts/mission.gd) |
| 02 · Aster Conservatory | Who will admit me, and how can I handle both exhibit interlocks? | [Visitor and staff routes](../README.md#the-conservatory) |
| 03 · Maplewood Crescent | How does a household change between morning and night? | [Production plan](design-studies/maplewood-houses.md) · [House review](maplewood-house-review.md) |
| 04 · Bellwether College | How far can an errand take me with my hands full? | [Room study](design-studies/bellwether-rooms.md) · [Chairs](design-studies/bellwether-chairs.md) · [Furniture and art](design-studies/bellwether-furniture.md) · [Signage](signage-review.md) |
| 05 · Marlowe Hotel | Can I recognize where an item will be handed off next? | [Level brief and concept art](hotel-level.md) · [Interactive floor plans](hotel-plan.html) |
| 06 · Union Mercantile Bank | Which customer owns the disputed item, and who can prove it? | [Payday and the founders’ exhibition](#06--union-mercantile-bank) |
| 07 · Linden City Museum | Can I tell an original from a convincing exhibition copy? | [Level brief](museum-level.md) · [Route atlas](museum-plan.html) |

## Shared direction

Start across the street. Give the player a recognizable landmark, a public invitation and a reason to watch someone working. Let an errand explain one crossing. Staff beyond that point can reasonably ask a second question. Leave two ways to discover critical information. A closed shortcut should change the route and preserve a way to finish.

The buildings should show when their owners had money. Let the foundation, staircase and window grid survive several decorating budgets. Give a renovation one practical motive. In each room choose something recently ordered, something worth repairing and something someone has just used. Wear collects at handles, wheels and thresholds. Fit the signage to the wall, attach lamps to real surfaces and check the space in daylight and after closing.

### Color chart

![Color samples by location with material names and hexadecimal values](design-studies/level-colors.svg)

The first four rows are selected sRGB inputs from [mission materials](../scripts/mission.gd), [Maplewood](../scripts/maplewood) and [college layouts](../scripts/college). The two sky samples describe time of day. The remaining rows are art targets. Test them in the scene under neutral and practical light. Furnishings can share colors across jobs. Critical objects also need a distinct outline, label or handling animation.

## 06 · Union Mercantile Bank

**Theme — Who does the town trust?** On payday, everyone seems to know the teller. A local foundry is closing and the bank is celebrating its founders with an exhibition of silver from the workers’ relief fund. The owners are taking credit for a gift the employees paid for.

**Look.** Start with a fictional 1920s limestone bank. A 1950s addition cuts a drive-in window into the side court. The 1968 remodeling budget bought low desks, frosted partitions and a new illuminated clock. Original bronze grilles survive above the counters. Let daylight rake across green marble writing ledges. At closing the tellers shade their windows while the mezzanine desk lamps stay on. Use ticking, rubber stamps and the abrupt silence at the end of an adding-machine run.

**Plan.** Start at the newspaper kiosk opposite the clock. The front steps lead to the banking hall. A side arcade serves the exhibition and a public stair to the community room. The upper floor holds trust offices, a boardroom and a typing pool. Below the hall, separate the staffed safe-deposit lobby and private viewing booths from records, staff lockers and plant. Keep the public pavement continuous between the front steps, arcade and tram stop. The vault is a memorable part of a supervised appointment.

| Job | How the work happens | Other ways through |
|---|---|---|
| The Last Dividend | Recover a widow’s original share certificate. Link the married name on her letter to the maiden name in a staff photograph. A trustee brings the disputed packet to a private viewing. | Start with her appointment, trace an unclaimed dividend during the payroll clinic, or pursue the packet at the board’s evening arbitration. A clerk records its next stop. Leave via the clock steps or arcade. |
| The Founders’ Cup | Prove who commissioned the cup. Match the maker’s sketch to the names under its base. Get the workers’ dedication read at the unveiling. | Join the history society’s rehearsal, help the photographer set up a detail shot, or bring the retired engraver’s testimony to the master of ceremonies. Hear the corrected dedication, then join the dispersing crowd or leave through the community stair. |

**Planned final scene.** Both jobs converge at the bank’s first-dollar exhibition. Keep the public outcome of the chosen job in the Gazette. Give the player the final exchange of bills and the closing of the little green ledger. A child comparing the souvenir reproduction with the frame calls attention to the serial number. Cut back to the crate outside Arthur’s Market in the opening scene. Collins buys the crowd its papers. End when Kit goes back for Ruth’s copy.

**First test.** Build the queue, one interview room and the community stair. Let the player see a single packet change hands from below and from the mezzanine. A late arrival can pursue the hearing. Make the window closing, change of staff and crowd movement readable without a timer.

## 07 · Linden City Museum

[Read the museum plan](museum-level.md) or [trace all six routes and try the cup comparison](museum-plan.html).

**Theme — Which version survives?** The same cup is on loan for an exhibition on local craft. The bank’s program shows it with the handles reversed. A press photograph could have been printed backwards. Find an independent detail before deciding which piece to take.

Keep the Glass Moth gallery as the third chapter and the introduction to pressure sensors. Linden is a separate destination on the mission board. Its central challenge is identifying a moving work as it passes between specialists. Players can start here without having visited the bank.

**Look.** A 1908 stone museum has a roof-lit sculpture court, peacock walls and modest gilt labels. A concrete education wing opened in 1966. Its cork boards, plum curtains and stackable chairs feel different under fluorescent light. A pale rectangle on a gallery wall and abandoned screw holes show where a painting hung yesterday. In conservation, raking light reveals a repaired seam that the glossy catalog hides.

**Plan.** Begin at the fountain across the gardens. Visitors climb the main steps to the rotunda, period rooms and upper gallery. The school entrance opens onto a lecture theater and print workshop. A sculpture garden links both wings outdoors. Downstairs, reserve a receiving court, photography room, conservation studio, padded racks and a freight lift. Keep the registrar’s office between the workrooms and loan gallery. Staff carry a condition report with the piece.

| Job | How the work happens | Other ways through |
|---|---|---|
| The Second Casting | Recover the original cup after identifying a repaired foot and a maker’s stamp. A replica serves the handling workshop. Track the authentic object from examination to photography to display. | Compare the registrar’s drawing and repair note, attend the conservator’s public demonstration, or examine contact prints with the photographer. Take the confirmed original during a handoff. Carry it in its fitted case to the garden pickup or education entrance. |
| Opening Night | Restore a removed artist’s credit before the unveiling. Find the original signature and return the name to the public record. | Set the corrected caption at the print workshop, supply the missing slide for the lecture, or deliver the signed catalog proof to the curator. Confirm the audience sees or hears the name. Leave by the rotunda or garden gate. |

**First test.** Place the two cups side by side under different lamps. Swap their positions on restart. An attentive player must be able to identify the original by shape and evidence without relying on color, object position or a glowing marker. Carrying the case occupies both hands and requires a clear route.

## Other settings worth testing

- **A railway terminal during a delay.** Recover a misrouted film canister as commuters, a film society and a baggage porter respond to a platform change. Test whether the station clock and announcements can guide a player across a moving crowd.
- **A department store before the holiday window reveal.** Bring a lost mechanical bird back to the moving display. A public fashion show, alterations desk and stockroom all offer different reasons to be upstairs. Let the street audience confirm the job.
- **A local television studio during a live fundraiser.** Get a suppressed interview on air through a film insert, cue cards or a guest appearance. The red studio lamp, an audience monitor and a floor manager’s gestures explain when the room changes state.

These scenarios, renovations and color choices are fictional design proposals. Research the period layouts and staffing before committing to dimensions. Test one complete handoff and two independent departures before extending a building.
