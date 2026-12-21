# Miku: City Signals

An original first-person open-world sandbox prototype built with Godot 4.x. The project uses original placeholder geometry and code; it does not include assets or content copied from other games.

## Current milestone

**Milestone 1–2 prototype foundation and player loop**

Implemented in source:
- Procedural graybox district with roads, three buildings, a lit street lamp, and a small clinic entrance.
- First-person keyboard/mouse controller with walking, jumping, and raycast interaction.
- Two NPCs with unique dialogue.
- One drivable prototype sedan.
- Enter/exit interaction for the clinic.
- A two-stage anomaly prototype: the street lamp flickers, changes color, and leaves a visible trace. Press F6 to trigger it during development.
- Versioned JSON save/load with a backup copy.
- Basic HUD and keyboard help.

## Controls

- WASD: move / drive
- Mouse: look
- Space: jump
- E: interact / enter or exit vehicle
- F5: save
- F6: trigger the anomaly test event (development fallback; the first mission also starts it)
- F9: load
- Esc: release mouse cursor

Click the game window to capture the mouse.

## Run

1. Install a stable Godot 4.x release.
2. Import this repository folder as a project.
3. Open project.godot.
4. Run the main scene.

The project is configured for the Compatibility renderer to keep the initial prototype broadly runnable.

## Verification status

The repository was empty before this first implementation. The files have been added, but a Godot executable is not available in the current development environment, so an engine import/run test has **not** been performed. Treat this as an initial implementation requiring an editor validation pass.

## Known limitations

- The district is procedural graybox geometry, not final art.
- NPCs are stationary interaction prototypes; schedules, navigation, and off-screen simulation are not implemented yet.
- The vehicle is a basic physics prototype, not a complete traffic system.
- The first mission is an NPC-led investigation prototype. A full data-driven mission framework, branching objectives, and economy are not implemented yet.
- The anomaly currently has one authored event and a development trigger. Weighted autonomous event scheduling, richer evidence, and full persistent world consequences remain future milestones.
- The save stores player position, clinic state, mission state, and anomaly state. It does not yet serialize every world object or NPC schedule.
- No export presets or platform-specific builds have been added.

## Next milestones

1. Validate parsing and launch in the target Godot 4.x editor; fix all errors before adding content.
2. Replace the prototype mission state with reusable mission resources, objective tracking, and a real reward/economy service.
3. Improve vehicle handling and add enter/exit safety checks.
4. Add anomaly definitions, fair prerequisites, cooldowns, reproducible seeds, evidence, and autonomous scheduling.
5. Add NPC navigation/schedules and persistent off-screen simulation.
6. Expand the district only after the current loop is stable.
