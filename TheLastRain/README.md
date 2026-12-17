# The Last Rain — The last tomato

Bring seven cups to Nori at the right end of the roofs. Pip starts with ten. Pick a route, then press E inside Nori’s circle. On a partial pour, the delivered amount stays at the greenhouse. Go back to the blue cistern and press E to refill. Returning to the same pot after buying the vine is free. The tomato bed appears after a completed delivery. R starts a new comparison run.

## Playing
Open the self-contained Play.html in a modern browser (software rendering is automatic if WebGL2 is unavailable) for the local preview. It runs offline, with no account, install or server. If a desktop opens it as text, use the browser's Open File command.

For Unity use Unity 2022.3 LTS, built-in render pipeline, desktop, legacy Input Manager or Both. Add the Unity directory as a project in Hub. Open Assets/Gull.unity and press Play. The scene instantiates meshes in Awake, so edit mode shows the bootstrap object. Enter starts. Use Window → General → Test Runner to run Edit Mode and Play Mode tests. The supplied scene is included in Build Settings.

| Input | Action |
|---|---|
| WASD or arrows | Move relative to the map |
| Space | Jump, with a short buffer and ledge grace period |
| Shift | Sprint |
| F | Hold before landing, stopping or turning to damp the surge |
| E | Pour at the vine or Nori, refill at the cistern |
| C | Switch between overview and follow camera |
| R | Start over, retaining up to three results until exit |
| P or Esc | Pause or resume |
| M | Toggle sound |

## Compare the crossings
1. Walk north from the starting position to the planks. Cross to the right, then walk down the lane beside the greenhouse. Try the same corners with Shift held.
2. Walk right and press Space just before each roof edge. Aim to land near the center of each striped canopy. Try a second run holding F late in each descent. Holding F through takeoff shortens the jump.
3. Approach the small pot at the bottom right of the starting roof and press E. Follow the leaves across. The shortcut costs two cups even with perfect footing.

Results separate water spent from water spilled. Falling costs up to one cup and returns Pip to the last safe roof. The route label records the most recent crossing at the center, including on a return trip. There is no deadline. The timer begins on input. No run data leaves the device.

## Tuning and evidence
Assets/Delivery.cs contains the whole fixed 120 Hz simulation. Velocity changes drive a two-axis damped spring. Landing shocks decay separately. A fuller tank has less headroom. Water above the virtual lip is lost over time. This is a gameplay approximation. The gauge shows risk and fill. Liquid in the model is a plane deformed across the cylinder. Walk samples come from the editable Blender source. An additional brace pose and rest pose blend into the stride. The jump uses vertical motion with a held limb pose.

Assets/Bellweather.cs handles the Unity rendering, input, camera and HUD. Resources/Pip.json contains reduced mesh groups and baked local transforms sampled from Pip-Sunset.blend. Resources/Roofs.json contains the rooftop map, vine and restored garden. The scene uses a stylized blockout for Nori. Pip’s source .blend is kept outside Assets so Unity need not invoke Blender. The browser renderer uses Three.js with the same exported geometry and a JavaScript translation generated from Delivery.cs. HUD layout, sounds, shading and splash effects differ between runtimes.

Validation in this workspace used .NET 8 against Unity 2021.3.33 reference assemblies for C# API checks, with direct execution of five NUnit test methods. The target editor is 2022.3.62f1. The editor, Play Mode tests, shader import and native player build were unavailable. Browser verification used Chromium and scripted keyboard input on all three routes, plus pause, retry and fall recovery. The tests measure behavior, not enjoyment.
