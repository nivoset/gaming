# Wild Knuckles 0.11

A landscape, first-person arcade boxing ladder for Android 7 or newer with OpenGL ES 3, two simultaneous touches and an accelerometer. This is an offline debug build. The only permission requested is vibration. No account or network connection required.

## Midnight Gym

The gym closes Friday. Collect three signatures and challenge your old teammate for a purse that will cover a year of rent. Tap Enter Ring to fight. Wins save locally in `user://midnight.cfg`. Reopening the game resumes at the next chapter. A loss or replay leaves your highest unlock intact. Tap Circuit before setting your grip or after a bout to revisit unlocked chapters. Beat El Toro and choose Go Home to see the ending.

## Practice

Choose Enter Ring, then tap Practice Bag before setting your grip or while paused between exchanges. Set both thumbs and chain swipes from wherever each thumb lands. The swinging heavy bag shows the hand, move, hit count and cumulative base power. No timer, attacks or stamina limit. Lift a thumb and tap Back to Fight to return to the paused bout. Reposition both thumbs to resume.

## In the ring

Your health is the turquoise bar on the left edge. Your opponent’s health is the red bar on the right. Both empty from the top. The short yellow bar under YOU shows stamina.

1. Hold the phone in a comfortable neutral landscape position. Start with one thumb on each side. The brackets suggest a comfortable starting position. Hold still for 0.35 seconds to set the two home dots and calibrate neutral tilt.
2. Keep both thumbs down. Slide either thumb straight up for a jab or diagonally up toward the center for a cross. For an uppercut, trace the bottom of a J inward, then rise sharply. Mirror the motion on the right. Slide one thumb inward horizontally and hold briefly or return it for a hook. A second swipe during the last 0.23 seconds of a punch queues one follow-up.
3. Each dot follows its thumb after a brief break in movement (85 ms). Start the next swipe there. Near the top edge, slide down to make room and swipe up again. Slide both thumbs inward together to guard. Once set, either thumb can travel anywhere on screen, even across the center line. Spread your thumbs to release.
4. Read the incoming glove. Tilt away from it shortly before impact, then return to center. A continuous lean lasts 0.74 seconds. Teal attacks can also be blocked. Red hooks and smashes break through a block. When a smash flashes gold, a well-timed jab can interrupt it.
5. Lift either thumb to pause. Replace it and hold still to resume. After switching apps, put both thumbs back down. A fresh grip recalibrates neutral tilt.

## Reading a windup

A low chamber and shoulder turn precede a straight. A flared elbow warns of a wide hook or sweep. A raised fist signals an overhand. Feints begin to load but pull back without contact. Watch for the chevron beside the attacking glove when the cue sounds, from 0.69 seconds before contact against Rip down to 0.48 against Toro in his last stand. Follow its direction to slip. A gold jab cue lets you interrupt an overhand.

Each opponent has a home ring. Rip Stripe fights among falling leaves at Cloud Temple, Reef Reaper under the aquarium glass of The Deep, Kid Kong in the rain on Storm Roof and El Toro among the embers of Cinder Coliseum.

## How to win

Attack from the bell. A jab scores 5, a cross 8 and an uppercut 10. A hook under the high guard scores 5. Alternate hands for the second shot. After two ordinary hits the opponent covers up until the next exchange. Repeating a head shot on the same side too soon also costs stamina. Guard or slip the incoming punch for a stronger counter. A slip opens a longer counter window than a block. Let the last punch of a flurry pass before attacking. Watch the turquoise bar below OPEN for the time remaining.

Land a punch in the first 0.52 seconds of an opening to earn a bolt. Bank up to three. A J uppercut automatically spends one for 22 extra damage, even if you mistime the swing and lose the charge. Taking a hit costs a bolt. Alternate hands during an opening for increasing combo damage. If the yellow stamina bar runs out, lower your guard and breathe or slip a punch to recover.

| Rival | What to learn |
| --- | --- |
| Rip Stripe | Single straights, wide hooks and a slow smash |
| Reef Reaper | Two-hit sequences, then a change of side |
| Kid Kong | Delayed heavy attacks and fake windups |
| El Toro | Three stances, with a new pattern after each knockdown and up to four blows per sequence |

There are three 60-second rounds with short automatic breaks. Damage scores one point per health lost. A knockdown adds 40 points. The three dots beside each name count knockdowns in that round. Three in a round end the bout by TKO. After the final bell the higher score wins. A draw allows a rematch.

If knocked down, keep contact and swipe up with alternating thumbs. Reach the displayed target before ten. The first two rivals can get up once, the last two twice. Tap the result action to advance, retry, or see the ending.

## Build

Open project.godot in Godot 4.7.2. Godot renders the player arms and all gloves as live 3D meshes in gloves.gd. A mirrored mesh gives each hand its own thumb orientation. First-person arms use a fixed forearm-to-glove length ratio. As the arm pitches forward, its projected length shortens and the shader enlarges the near end by up to 20%. The wrist follows the forearm axis and rolls around it. Opponents use painted heads, torsos, C++17-rendered arm segments and projected elbow positions. The portraits and arenas use AI-generated artwork. The WebP assets are bundled. To regenerate the limb segments, run the following commands with g++ and ImageMagick installed.

    bash render.sh
    godot --headless --import

Configure the Godot Android SDK, Java and debug keystore paths in Editor Settings and install the matching official templates. This build used OpenJDK 21, Android build tools 35.0.0 and Godot 4.7.2 stable. Use your own Android debug key. A different signing key requires removing the prior debug install before installing its replacement.

    godot --headless --export-debug Android ../WildKnuckles-v11-dev.apk
    adb install -r ../WildKnuckles-v11-dev.apk

## Replay tests

    godot --headless --script tests/play.gd
    godot --headless --script tests/campaign_test.gd
    godot --headless --script tests/contact.gd
    godot --headless --script tests/chains.gd
    godot --script tests/training.gd --fixed-fps 30 --write-movie ../training.avi
    godot --resolution 1400x630 --script tests/play.gd
    godot --resolution 1024x768 --script tests/play.gd
    godot --script tests/look.gd
    godot --resolution 960x540 --script tests/wrists.gd
    godot --script tests/drill.gd --fixed-fps 30 --write-movie ../drill.avi
    godot --resolution 768x432 --script tests/tells.gd
    godot --script tests/highlights.gd --write-movie ../highlights.avi --fixed-fps 30

The play suite sends synthetic screen events to the root viewport and passes acceleration samples into the fight simulation. The visual fixture renders four staged views into the parent directory. Keyboard and mouse do not replace the two-thumb requirement.

Bangers is distributed under the SIL Open Font License in OFL.txt. Audio effects are generated at runtime. Godot license and attribution details are available at https://godotengine.org/license/.
