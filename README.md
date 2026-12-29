# Knife to a Gunfight

> You had one job. Bring a gun.

**Knife to a Gunfight** is a fast-paced, top-down bullet-hell roguelite built in Godot. Every enemy is armed, the arena is procedurally generated, and the only weapon you have is a knife.

There is no conventional ranged attack to fall back on. To survive, you have to dodge incoming fire, close the distance, time your attacks, and build a character capable of handling increasingly absurd numbers of enemies. It starts as a bad decision and quickly turns into absolute chaos.

## Gameplay

Each run begins in a newly generated arena. Enemies spawn in waves every 30 seconds, and surviving enemies remain on the battlefield as the next wave arrives. The longer you survive, the more crowded and dangerous the arena becomes.

Defeating enemies drops experience. Leveling up pauses the action and presents a randomized selection of upgrade cards. Choose a card, get stronger, and jump straight back into the fight. Every five experience-earned level-ups, a boss enters the arena; defeating it grants an additional upgrade.

Your objective is simple: **survive as long as you can.**

### Features

- **Melee-only combat:** Stab enemies at close range or perform a powerful lunge to close the gap.
- **Endless waves:** Enemy counts and attributes scale mathematically as the run progresses.
- **Five enemy types:** Different firing patterns and movement behaviors force you to adapt.
- **Boss battles:** Bosses use barrage, shockwave, and spiral projectile attacks, becoming more aggressive at low health.
- **Procedurally generated arenas:** A new arrangement of obstacles and open spaces on every run.
- **Randomized upgrades:** Develop a different build through common, rare, and legendary upgrade choices.
- **Unlockable abilities:** Gain access to dashing and a temporary energy shield.
- **Health pickups:** Periodic pickups reward players who are willing to move through dangerous parts of the arena.
- **Retro arcade presentation:** Neon geometry, CRT-style scanlines and glow, pixel fonts, hit effects, screen shake, and animated menus.
- **Original audio:** Electronic sound effects and separate synth-driven soundtracks for the main menu and gameplay.
- **Tutorial and settings:** A humorous introduction to the game's mechanics, pause and game-over screens, local personal records, and audio and visual settings.

## Controls

The game is designed for a keyboard and mouse.

| Input | Action |
| --- | --- |
| W / A / S / D | Move |
| Mouse | Aim |
| Left click | Stab |
| Right click | Lunge |
| Dash action | Dash once the ability is unlocked |
| Shield action | Activate the shield once it is unlocked |
| Pause action | Pause or resume the run |

The tutorial introduces the abilities and their controls. Keyboard bindings for dash, shield, and pause can also be checked in Godot's **Project Settings → Input Map**.

Stabs are intentionally triggered by individual clicks, rather than automatic attacks. Movement, aiming, timing, and positioning are central to the challenge.

## Know your enemies

| Enemy | Behavior |
| --- | --- |
| Pistol | Fires individual shots at a steady pace. |
| Shotgun | Fires a spread of projectiles, making close-range approaches difficult. |
| Sniper | Telegraphed, high-damage shots that reward precise dodging. |
| Assault Rifle | Fires controlled bursts that pressure the player into moving. |
| SMG | Fires rapid, short bursts with a wider spread. |
| Boss | Cycles through barrage, shockwave, and spiral attacks; becomes more aggressive below half health. |

Enemies attempt to maintain preferred fighting distances and navigate around obstacles, so getting close enough to attack is part of the challenge.

## Progression

There are five main upgrade categories:

| Upgrade | Effect |
| --- | --- |
| Dash | Unlocks a rapid movement ability with a cooldown. |
| Shield | Unlocks temporary protection with a cooldown. |
| Health | Increases maximum health. |
| Speed | Increases movement speed. |
| Damage | Increases stab and lunge damage. |

Dash and shield are one-time unlocks. Health, speed, and damage upgrades can stack throughout a run. Stat upgrades have randomized rarities and strengths, allowing different builds to emerge each time.

Health pickups appear during a run and restore a portion of maximum health, offering a reason to keep exploring the arena instead of staying in one spot.

## Design philosophy

The game was built around a deliberately unfair premise: the player is outgunned from the start. The goal, however, is to make losing feel like a consequence of the player's decisions, not a random punishment.

Early versions were overwhelming almost immediately. Through hands-on playtesting, the initial enemy count, spawn timing, damage, and experience requirements were adjusted so that players have time to establish a build before the difficulty ramps up. Later waves deliberately become crowded and hectic.

The visual style borrows from the atmosphere of old arcade cabinets: minimal shapes, saturated neon colors against a dark background, pixel typography, electronic sound effects, and a CRT-inspired finish. The soundtrack contrasts a relaxed synth-driven main menu with more energetic music during combat.

## How AI was used

This game was created through an **AI-assisted, human-directed development process**. The original concept, creative direction, implementation decisions, and playtesting came from the developer. ChatGPT was used as a programming assistant and creative collaborator throughout the project.

AI assistance included:

- **Game design:** Breaking the initial concept into development stages, brainstorming mechanics, and proposing progression systems, difficulty curves, and enemy behaviors.
- **Programming:** Drafting GDScript implementations for movement, combat, enemies, bosses, enemy pathfinding, experience, upgrades, procedural generation, menus, and audio.
- **Visual design:** Developing the neon arcade palette, UI concepts, procedural drawing code, animation effects, particles, and CRT-style shader effects.
- **Audio:** Helping implement procedurally synthesized electronic sound effects in Godot and generating original instrumental tracks for the menu and combat using an AI audio-generation tool.
- **Debugging:** Working through errors and behavioral issues encountered while implementing and testing the game, including menu layout and repeated sound playback.
- **Balancing:** Analyzing playtest feedback and suggesting changes to early-game difficulty, experience progression, enemy spawning, and health pickups.
- **Documentation:** Assisting with the organization and writing of this README.

The developer assembled the project in Godot, integrated and adjusted the suggested code, tested the result, rejected ideas that did not fit the intended gameplay, and chose the final creative direction. AI was not used as a substitute for playtesting or as an autonomous game developer.

The game does not require an AI service or an internet connection for its core gameplay; the AI-assisted work is incorporated into ordinary game code and local assets.

## Running the project

### Requirements

- Godot Engine 4.x
- A keyboard and mouse
- The complete project directory, including its bundled assets

### Getting started

1. Download or clone the project repository.
2. Open Godot's Project Manager.
3. Import the project's `project.godot` file.
4. Allow Godot to import the included assets.
5. Press **F5** to run the game.

## Technology

- **Engine:** Godot 4
- **Language:** GDScript
- **Rendering:** 2D procedural geometry, particles, and custom shaders
- **Audio:** Procedural PCM sound effects and imported instrumental audio tracks
- **Data:** Local configuration files for settings and personal records

## Credits

- **Game concept, direction, implementation, and playtesting:** Carson
- **Engine:** [Godot Engine](https://godotengine.org/)
- **AI assistance:** ChatGPT and AI-generated instrumental audio
- **Typography:** [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) and [VT323](https://fonts.google.com/specimen/VT323)

## Development status

The core game is playable and has been iteratively tested. The project remains in development, with further polishing, performance testing, and release packaging planned.

---

*You forgot your gun. Make it work anyway.*
