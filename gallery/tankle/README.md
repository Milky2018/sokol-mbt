# Tankle Adventure — Astra

A native MoonBit and Sokol game based on [the design specification](gamespec.md).
Drive out of a recycling foundry and explore seven connected regions. The first
conveyor takes you down to the press hall. Look for the brass targets on its
shutters. Follow the floor arrows down to the casting line. Connect the
orange inlet to the mint outlet by driving onto each disk and turning it.
In the rail yard, push the ingot from behind. At each corner, move around
to the striped face before pushing again. Follow the lit shortcut back to
the press hall. After the first boss, use Overdrive to climb the belts back out.

From the repository root, with desktop graphics enabled, run

```sh
moon run gallery/tankle --release
```

Use `moon run gallery/tankle --release -- --fullscreen` to fill the display.
The window follows the display's pixel density. On a 2× Retina screen the
initial 1280 × 720 window renders at 2560 × 1440. Fullscreen on a UHD
display renders at 3840 × 2160. Other aspect ratios retain the 16:9 framing.

Choose **New Game** with Enter or a click. Click the playfield to capture
the mouse. Opening the map or pausing releases it.

At the Freight Exchange, the blue arch leads to the workshop. In Dispatch,
hit the two square paddles to route the cart. Hit its circular brake to send
it down the track. The round return signal recalls it. Stay clear of the
rails and follow the overhead crane when the cart docks. Switch to the
magnet with **2** and hold the left mouse button on a blue fitting.

East of the exchange, follow the mint arrows from the freight depot.
At the hoists, press **E** to pick up the top crate or set it down. Match
the notches on the crates with the bays. Watch both tracks when crossing.
In the sorting pit, drag the blue stop into the path of the arm. When it
jams, the drive is exposed. Use the new tool in overhead view to reach the
gold tray, then ride the service lift back up. The four relay towers guard
an optional upgrade on the north side of the approach.

Head north from the workshop to the Sunken Gardens. Pick up the pontoons
in the launch basin. They unfold automatically on water. The pump switch
slows the current. In a tide lock, press **E** in the gold circle. Tap a
direction to glide until you hit a rock or the edge. You can queue the
next turn during a glide. Light every pink flower in one attempt or press
**E** to leave and try again. In slalom pools, steer freely through the
gold buoys in order. The arrows on the surface show the current.

The last tide lock opens the sluice in the Proving Grounds. On the way
back, align both swinging troughs and turn on the water. Keep the flow
steady until the flower opens. At the dock, call the tender and leave
its path clear so it can finish the crossing.

Head south from the workshop through the sluice. On each tilt bench,
press **E** in the gold circle. Tilt with **W A S D** and hold **Shift** to
brake. Roll the ball to the lit sockets in order. If it falls through
a red trap, it returns to the last socket.

At the pressure stations, select the magnet. Click a source cylinder,
release, then click the receiver. Flow stops when the source is empty
or the receiver is full. Match the three green targets. Press **E** to
reset. On the load line, use **3** and right-click to switch to overhead
view. Aim ahead of each moving gold plate.

On the impact floor, follow the mint chevrons to the lift. Ride up and
enter the repair ring before facing Overseer. Move out of the warning
lines and circles, then hit the green side that just opened. Break both
sides to expose the core. After a defeat, drive straight ahead from the
repair ring to retry.

With the Phoenix Engine, start at the checkered line and hold **Shift**
all the way through the orange gate. Take the blue detour north for
the armor trial. Press **E** in the blue ring on each crash deck. Cross
every plate exactly once, ending on gold. Hold **Shift** to undo moves.
Return via the lift to the workshop, then take the east runway to Hive C.

In the Silent Observatory, follow the mint turn to the Optics gallery.
Select the laser with **4**, then right-click and aim at the pink collector
in the mirror. The dotted line previews the path. Fire to turn the
collector green. Drive east through the newly opened door. Press **E**
in a pink ring and use **W A S D** to push mirrors. Light every ring and
reach the gold exit with a single beam. **Shift** undoes the last move,
**Q** shows one working arrangement and **E** resets the room. At the two
star trackers, hold the beam on each pink star. Your exposure carries over
while you cool down.

The last relay opens the Guardian court. Return to Hive C and repair.
In the court look for a pink aperture in either mirror. Green brackets
around the reticle indicate a clear path to the rear. Strafe out of the
marked lanes and keep moving until the pink trackers commit. Use the
recovery time to aim again.

After the court, take the lift down or follow the blue arrows up the
optional Star Tower. Press **E** at the center of a plate. Each number
gives the length of a group of lit cells in that row or column. Leave at
least one dark square between groups. Use the mouse or **W A S D** to
move, hold the left button to paint or the right to mark empty squares.
Start on the same color to erase. Press **Q** to flag mistakes or **E**
to leave and reset. At the dish, use the cannon on the gold control.
The return road leads through the laser upgrade and back to the lift.
Green edges mean the platform is ready to board.

At the lower landing, register the checkpoint in the center. Follow the
mint pipe gates to the cooling jacket. Drive over the glowing grates to
heat the hull. When the hull turns red, push through the thermal seal and
return to the repair ring. The return bridge cools once the seal opens.

Break the north seal while hot. At the landing, turn east through the
Pumps arch. At a blue ring press **E** to operate the pipe carriage.
Use **W A S D** to join each numbered pair and cover every tile.
Reverse a step or use **Shift** to undo. The mouse buttons switch lines
without losing work. **Q** toggles a suggested route for the current line.

Press **E** in a gold ring for the heat exchange. Drive over the inner
orange grate or blue snowflake, then into the matching outer ring.
Steam must stay at 50 or higher and coolant below 50. Boosting heats
the load. Dodge the moving pink vents or cross at speed 20 or higher.
On a loss, refill and continue with the same valve. Return to the hub
after the last valve. **E** leaves either station and resets that board.
The final return gate leads back to the now active furnace lift.

Take the west lane to the Central Furnace service room. The northern
spur on the way leads to a retired hull with an armor upgrade. From
the service room head north to the Berths arch. In the pink circle
press **E** to link the drives. One direction moves all chassis according
to the key charts above their decks. Use walls to hold one chassis in
place while moving the others. Park them all at once. **Shift** rewinds
one move, **Q** shows the next few moves and **E** disconnects and resets.

In the organ chambers, press **E** in the gold ring. Tap the indicated
movement keys as the notes cross the white line. Reach the hit target for
each four-bar phrase. Every two stray presses cost a hit. Miss the target
and only that phrase repeats. Music and effects can be muted separately.
The lanes follow your key bindings even with both channels muted.

At an induction bay press **E** to start. Approach the blue core and hold
the left mouse button to pull it toward you. Use the right button for amber.
Both can move at once. Bring the indicated core to the ring. Red posts
repel the cores while lit. A fast turn or a long boost can break the link.
Close the gap to reconnect. Press **E** to leave and reset the bay.

The last bay powers the supply room. Follow the mint arrows back through
the service hive. Drop the load on the west door using **3** and the
overhead view. Take the west passage, turn south and follow the pink line.
Use **4** to reflect the beam from the fixed mirror into the pink receiver.
The return passage leads east to the hive. Repair here before following
the Keeper sign. Defeat leaves the feed connected for the next attempt.

Each of Keeper's two windings powers a moving belt. Breaking a winding
stops its belt, interrupts the warning and releases coolant. Stay out of
the marked arcs and watch the floor during the barrage. When the core
goes dark, drive to the berth. Hold **E** for two seconds to dock.
Continue returns you to the service hive with Keeper defeated.

| Control | Action |
| --- | --- |
| W A S D | Move relative to the camera |
| Mouse | Aim independently of travel. With Mortar, set direction and range. |
| Left / right mouse | Operate the current tool / toggle the aiming view |
| 1 – 4 | Cannon, Magnet, Mortar, Laser |
| Q or wheel | Cycle acquired tools. Q also shows mirror placements or checks a star chart. |
| Left Shift | Accelerate with Overdrive, brake on a tilt bench or undo on a crash deck or optical relay |
| E | Interact with machinery, repair at a Hive, collect equipment or hold to dock at the end |
| Tab | Open or close the map. Use the wheel or up/down arrows to change floors. |
| Esc | Pause, adjust the camera and audio, or rebind controls |
| Space | Skip reconstruction or the ending |

The ring around the reticle shows shared heat. The mint circle in a Repair
Hive is safe. Enter it to register a checkpoint. Press E there to repair and
reset ordinary encounters. Continue reconstructs the tank at the last
checkpoint with permanent equipment, world changes and discoveries intact.

The single save and settings file is `.tankle-astra.json` in the user's home
directory (`USERPROFILE` on Windows). **New Game and Restart replace the
journey immediately.** Completing the ending leaves Continue available.

## Implementation and checks

The simulation runs at 60 Hz. Sokol GFX draws instanced meshes with a
shadow map, planar reflections on water and optical mirrors, a forward HDR
pass, bloom and tone mapping. The scene and HUD use 4× MSAA at the native
viewport resolution. The HUD uses 1280 × 720 logical coordinates. Reflections
use half the viewport width and height. The impeller is an embedded glTF binary
with one indexed mesh.
To regenerate it, run `moon run assets/forge.mbtx` from this directory.
Sokol Audio plays an original synthesized stereo score and sound effects.

```sh
moon test gallery/tankle
moon run gallery/tankle --release -- --smoke
moon run gallery/tankle --release -- --benchmark --fullscreen
```

The window benchmark warms up for 60 frames, drives into the press hall for
240 frames and reports framebuffer viewport size, DPI scale, average FPS
and frame intervals over 25 ms. It leaves your save untouched.

The tests exercise movement, heat, interactions, route dependencies, combat,
map discovery, persistence and completion using simulation fixtures.
The [campaign replay](assets/workshop.jsonl) covers 224,983 ticks
(1 h 2 min 30 s) from the title through the completion screen. It includes
the optional tower, laser upgrade, nine pipe boards, eight heat exchanges,
the armor detour, ten linked garages, six organ scores and eight induction
bays. The first attempt against Keeper ends in reconstruction. The second
ends in docking. The replay test checks that loading the completed save
returns to the service hive with the power route intact.
Pipe it directly into the capture session below. The smoke run opens
a native window, enters play and exits without reading or
writing the save.

## Metal capture on macOS

The following commands run from the repository root and use a fresh in-memory
game. The first takes four reference frames. The second starts at the title
and accepts one JSON array per line on standard input. Each row supplies a
tick count, the set of held key codes, and total horizontal and vertical mouse
movement in pixels. The example presses Enter and then drives forward.

```sh
export TANKLE_FRAMES="$PWD/_build/tankle-qa/check"
mkdir -p "$TANKLE_FRAMES"
moon run gallery/tankle --release -- --frames
printf '%s\n' '[1,[257],0,0]' '[145,[87],0,0]' | moon run gallery/tankle --release -- --session
```

Each row updates `view.png`. Audio streams to `clip.f32le` as two channels
of interleaved 44.1 kHz float samples. For a video, pipe the release
executable's `--session --clip` output to a raw RGBA encoder at 1280 × 720,
60 frames per second. Each run replaces the audio and preview in that directory.
The capture reads only the game's own render target.
Add `--4k` to `--frames` or `--session` for 3840 × 2160 capture. For raw
video set the encoder input size to match. Use `--frames --4k --benchmark`
to measure offscreen throughput including completion of queued Metal work.
Use `--session --rehearse N` for silent practice. The first N input rows
still run at the same simulation step but skip drawing their previews.
