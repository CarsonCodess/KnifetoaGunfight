# Knife to a Gunfight

> You had one job. Bring a gun.

**Knife to a Gunfight** is a fast-paced, top-down bullet-hell roguelite by **CarsonCodess**, built in Godot 4. Every enemy has a gun. You have a knife.

Dodge incoming fire, close the distance, strike at the right moment, and build a character capable of surviving increasingly unreasonable numbers of enemies. It starts as a bad decision and quickly turns into absolute chaos.

**Version:** v1.2.0 — Loot & Loadouts

## What's new — Loot & Loadouts

Exploration now matters. Golden supply chests appear around the arena, offering free upgrade selections without requiring experience. Eight additional one-time loadout upgrades introduce new playstyles, including powerful bonuses with meaningful trade-offs.

- **Supply chests:** Locate golden chests with the HUD's direction and distance indicator, approach them, and press **E** to open. The chest disappears after granting a free upgrade selection.
- **Eight new special rare upgrades:** Glass Cannon, Juggernaut, Quick Hands, Kinetic Blade, Afterburner, Reinforced Shield, Last Stand, and Momentum.
- **Build overview:** Press **TAB** to pause the run and inspect current statistics, acquired upgrades, and upgrade counts. Press TAB or Escape to close.
- **Expanded interactive tutorial:** New lessons teach chest interaction, reviewing the build, and considering upgrade trade-offs.
- **New narrator dialogue:** Four additional lines cover the new tutorial lessons and supply chest events, bringing the voice-line roster to 57.

## The Arcade Narrator

The game now has its own sarcastic, retro-arcade announcer, performed by CarsonCodess and processed using Audacity. The narrator teaches the game, reacts to kill streaks, warns of boss encounters and critical health, announces upgrades and records, and delivers a different response based on the player's final rank.

- **57 voice lines** covering tutorials, menus, gameplay, bosses, kill streaks, ranks, and records.
- **Five randomized death lines** accompanied by a white flash, expanding neon rings, and disintegrating cyan fragments. The battlefield freezes and the results screen waits for the death animation and dialogue to finish.
- **Priority-based voice playback** keeps announcements from talking over one another and lets critical events interrupt lower-priority dialogue.
- **Independent voice volume** joins the existing master, music, and sound-effect settings. Music ducking is designed to make the voice easier to hear during dialogue.

## Gameplay

Every run begins in a freshly generated arena. New enemy waves arrive every 30 seconds, and surviving enemies remain on the battlefield. Press F to advance the wave early when the current wave has finished spawning; this is optional and can make a run more dangerous.

Defeated enemies drop experience orbs. Fill your XP bar to level up, pause the action, and choose one of three randomized upgrade cards. Every five experience-earned level-ups, a boss enters the arena. Defeating a boss grants an additional upgrade. Golden supply chests also provide a free upgrade selection without increasing your XP level or directly progressing boss spawns.

The goal is simple: **survive as long as possible, defeat enemies, and beat your personal high score.**

### Features

- **Melee-only combat:** Manual knife stabs and a powerful lunge. No conventional ranged attack.
- **Endless survival:** Mathematically increasing waves, enemy attributes, and difficulty.
- **Procedural arenas:** Randomized dimensions and obstacle arrangements, with enemy navigation around obstacles.
- **Five enemy types:** Pistols, shotguns, snipers, assault rifles, and SMGs.
- **The Overkill:** Escalating boss encounters with barrage, shockwave, and rotating spiral attacks, plus an enraged phase below half health.
- **Randomized upgrade cards:** Common, rare, epic, ability, and legendary choices.
- **Unlockable abilities and special upgrades:** Dash, shield, Vampirism, Overdrive, Critical Strike, Extended Blade, and Second Chance.
- **Health pickups:** Recover health by exploring the arena.
- **Golden upgrade chests:** Locate supply caches across the arena and open them for free upgrades.
- **Build overview:** Pause with TAB to see your current stats, acquired upgrades, stack counts, and whether Second Chance has been consumed.
- **Trade-off upgrades:** Powerful one-time bonuses may reduce health, damage, movement speed, or ability availability.
- **Kill streaks:** Timed combos, milestone announcements, neon colors, and a draining streak indicator.
- **Arcade presentation:** Neon geometry, CRT-inspired effects, pixel typography, animated menus, boss entrance effects, particles, screen shake, and subtle low-health vignette and heartbeat.
- **Performance grading:** Ranks from F to S+, high-score animation, personal-best notifications, and a rank requirements panel.
- **Fully voiced interactive tutorial:** Learn movement, attacks, enemy behavior, upgrade rarities, dash, and shield through guided gameplay and a sarcastic narrator.
- **Animated death and results:** A neon disintegration sequence freezes the action while the narrator reacts, followed by your final statistics and rank-specific dialogue.
- **Local records and settings:** Persistent high scores, survival times, wave and kill records, and adjustable audio and visual options.

## Controls

Keyboard and mouse are recommended.

| Input | Action |
| --- | --- |
| W / A / S / D | Move |
| Mouse | Aim |
| Left click | Stab |
| Right click | Lunge |
| Space | Dash (once unlocked) |
| Q | Shield (once unlocked) |
| F | Skip the wave countdown when available |
| E | Open a nearby upgrade chest |
| TAB | Open / close the build overview (pauses gameplay) |
| Esc | Pause / resume |
| R | Quickly restart from the game-over screen |

Stabs are deliberately triggered by individual clicks rather than automatic attacks. Movement, timing, and positioning are central to the challenge.

## Know your enemies

| Enemy | Behavior |
| --- | --- |
| Pistol | Yellow circular enemies fire individual shots at a steady pace. |
| Shotgun | Orange square enemies fire spreads that punish close-range approaches. |
| Sniper | Pink diamond enemies telegraph high-damage shots with red aiming lines. |
| Assault Rifle | Green hexagonal enemies fire controlled three-shot bursts. |
| SMG | Purple triangular enemies fire rapid short bursts. |
| The Overkill | A magenta mechanical boss with barrage, shockwave, and spiral attacks; becomes more aggressive below half health. |

Enemies attempt to maintain their preferred fighting distances and navigate around obstacles. Closing the distance is part of the challenge.

## Progression and upgrades

Choose one of three cards each time you level up. The action pauses while you choose.

### Basic upgrades and abilities

| Upgrade | Effect |
| --- | --- |
| Second Wind | Increases maximum health and adds the increase to current health. |
| Adrenaline | Increases movement speed. |
| Sharpened Edge | Increases stab and lunge damage. |
| Dash | Unlocks fast movement with brief protection from damage. |
| Shield | Unlocks temporary protection from incoming damage. |

Health, speed, and damage upgrades can stack. Their strength depends on card rarity. Dash and shield are one-time unlocks.

### Special rare upgrades

| Upgrade | Effect | Maximum |
| --- | --- | --- |
| Vampirism | Restore 1 HP per regular enemy eliminated. | 4 HP per kill |
| Overdrive | Reduce lunge cooldown by 15%. | 0.45-second minimum cooldown |
| Critical Strike | Add 10 percentage points to the chance of dealing double damage. | 50% critical chance |
| Extended Blade | Increase knife reach by 15%, including the attack hitbox and visual effect. | 80% additional blade length |

A special rare replacement has a 30% chance to appear per upgrade selection, provided eligible upgrades remain. Original special rares share this pool with the eight new loadout upgrades. Maxed-out and already acquired one-time upgrades are removed from the eligible pool.

### One-time loadout upgrades

| Upgrade | Benefit | Trade-off / condition |
| --- | --- | --- |
| Glass Cannon | +45% stab and lunge damage | −20% maximum health |
| Juggernaut | +50% maximum health | −15% movement speed |
| Quick Hands | −30% stab cooldown | −15% stab damage |
| Kinetic Blade | +35% lunge speed | +20% lunge cooldown |
| Afterburner | +30% dash speed | +25% dash cooldown; requires Dash |
| Reinforced Shield | +1 second shield duration | +2 seconds shield cooldown; requires Shield |
| Last Stand | +40% attack damage at or below 35% health | Conditional on low health |
| Momentum | −0.18 seconds remaining lunge cooldown per regular enemy kill | Only reduces an existing cooldown |

All eight can be acquired once per run. Glass Cannon and Juggernaut preserve the player's current health percentage when changing maximum health. Last Stand stacks with critical strikes; Momentum works independently of Vampirism.

### Supply chests

Golden chests spawn away from the player in valid arena positions. The current chest-manager configuration starts with a chest after 5 seconds and attempts to spawn subsequent chests every 45–55 seconds, with at most two active at once. These timings are configurable in Godot.

The HUD displays the nearest chest's direction and distance. Approach within its interaction radius and press E when the prompt appears. Each opened chest grants one normal upgrade selection, including a chance to encounter special rare or legendary cards. Chest rewards do not grant XP or increase the player's level.

The training mode uses a controlled demonstration chest rather than random supply spawns.

### Reviewing your build

Press TAB during a run to inspect statistics such as health, movement speed, damage, attack cooldowns, critical chance, blade reach, Vampirism, and unlocked abilities. The overview lists all successfully acquired upgrades and their counts, and indicates active Last Stand and whether Second Chance has been consumed. Gameplay pauses while the overview is open.

### Legendary upgrade

**Second Chance** has a 1% chance to appear in an upgrade selection while eligible. It prevents one lethal hit and restores 50% of maximum health. It does not grant additional temporary invulnerability. Once acquired, it cannot appear again during that run, even after being consumed.

All upgrades reset when a new run begins.

## Scoring and personal records

| Action | Points |
| --- | ---: |
| Regular enemy eliminated | 100 |
| Boss defeated | 1,500 |
| Each full second survived | 5 |

Wave skipping does not directly award points.

### Performance ranks

| Rank | Minimum score | Title |
| --- | ---: | --- |
| S+ | 150,000 | The Gun Was Unnecessary |
| S | 75,000 | Absolute Menace |
| A | 35,000 | Certified Menace |
| B | 15,000 | Professional Stabber |
| C | 6,000 | Survivor |
| D | 1,500 | Questionable Strategy |
| F | 0 | Should've Brought a Gun |

The game-over screen displays run statistics, the earned rank, score, rank requirements, and personal-best celebrations when applicable.

Records are saved locally, independently of the game executable. Browser storage and desktop storage are separate. Tutorial runs are excluded from records. The game currently uses local records, not a global leaderboard or online accounts.

## Design philosophy

The game was built around a deliberately unfair premise: the player is outgunned from the start. The goal is to make losing feel like a consequence of movement, timing, and build decisions rather than arbitrary punishment.

Early versions were overwhelming almost immediately. Through hands-on playtesting, the initial enemy count, damage, experience requirements, health recovery, crowd movement, and boss attacks were adjusted to give players room to establish a build before the later waves become chaotic.

The art direction is inspired by old arcade cabinets: minimalist shapes, saturated neon colors, dark arenas, pixel typography, electronic sounds, and a CRT-inspired finish. The soundtrack contrasts a relaxed synth-driven main menu with more energetic combat music. The processed human voice adds the personality of a sarcastic arcade cabinet, from tutorial instructions to the chaos of later waves.

## How AI was used

This game was created through an **AI-assisted, human-directed development process**. The original concept, creative direction, gameplay decisions, implementation, and playtesting were led by CarsonCodess. ChatGPT was used as a programming assistant and creative collaborator throughout development.

AI assistance included:

- **Game design:** Brainstorming mechanics, progression systems, enemy behaviors, boss patterns, scoring, and difficulty curves.
- **Programming:** Drafting and refining GDScript for movement, combat, enemies, bosses, navigation, procedural generation, upgrades, records, tutorial, and menus.
- **Visual design:** Developing the neon arcade palette, procedural graphics, UI designs, animations, particle effects, and CRT-style shaders.
- **Audio:** Helping implement electronic sound effects, generating original instrumental menu and combat music with AI audio-generation tools, and advising on voice processing, dialogue integration, announcement priorities, and audio settings.
- **Narrator writing:** Collaborating on the original dialogue lines, including the expanded chest and build tutorial and suggesting delivery styles. The actual voice was performed and recorded by CarsonCodess, not generated by an AI voice model. Audacity pitch, filtering, compression, and tremolo effects were used to create the robotic arcade sound.
- **Promotional artwork:** Generating cover and page artwork based on the game's visual direction and actual gameplay screenshots.
- **Debugging and balancing:** Investigating errors, iterating on mechanics, and proposing adjustments in response to developer and playtester feedback.
- **Documentation:** Assisting with README writing and release-page descriptions.

CarsonCodess assembled the project in Godot, integrated and adjusted code, selected the creative direction, tested and balanced the mechanics, recorded and processed the narrator dialogue, and decided which suggestions to keep or reject. AI was not an autonomous game developer or a substitute for hands-on playtesting.

The game does not require an AI service for gameplay. The AI-assisted work is incorporated into ordinary source code and bundled assets.

## Playing and running the project

### Exported builds

The project is designed for Windows desktop and web browser play. Where provided, download and extract the Windows release before launching the executable, or launch the HTML5 build directly from the itch.io game page. A keyboard and mouse are required for the intended controls.

### Godot source project

Requirements:

- Godot Engine 4.x
- A keyboard and mouse
- The complete project directory, including bundled assets

1. Download or clone the project repository.
2. Open Godot's Project Manager.
3. Import the project's `project.godot` file.
4. Allow Godot to import the included assets.
5. Press **F5** to run the game.

Personal records and settings are stored in Godot's user-data directory, using `user://knife_settings.cfg`.

## Technology

- **Engine:** Godot 4
- **Language:** GDScript
- **Rendering:** 2D procedural geometry, particles, and custom shaders
- **Audio:** Electronic sound effects, imported instrumental music, 57 WAV voice lines, and a dedicated GDScript VoiceManager
- **Persistence:** Local configuration file for personal records and settings
- **Target platforms:** Windows and HTML5

## Credits

- **Game concept, design, development, creative direction, narrator voice performance and playtesting:** CarsonCodess
- **Playtesters:** AnCatt, MatPat, HookTek, Imated
- **AI-assisted development and promotional artwork:** ChatGPT
- **Voice recording and processing:** [Audacity](https://www.audacityteam.org/)
- **Engine:** [Godot Engine](https://godotengine.org/)
- **Typography:** [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) and [VT323](https://fonts.google.com/specimen/VT323)

Thank you to everyone who has played, tested, and provided feedback.

## Development status

The core game, expanded progression, supply chests, one-time loadout upgrades, TAB build overview, voiced tutorial, arcade-style presentation, narrator system, and local scoring and ranks are implemented. The latest tutorial completion and export behavior should be checked in a final playtest. Windows and browser builds are supported targets; final testing of the latest audio changes and packaging should be completed before publishing an updated release.

A global leaderboard and online player profiles may be considered for future updates.

---

*You forgot your gun. Make it work anyway.*
