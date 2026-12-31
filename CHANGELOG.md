# Changelog

Major changes and additions to Knife to a Gunfight.

## v1.2.0 — Loot & Loadouts

### Added

- Golden upgrade chests spawn throughout the arena and grant a free upgrade selection when opened with E.
- Pulsating neon chest artwork, proximity-based interaction prompt, and a HUD locator showing the nearest chest's direction and distance.
- Eight one-time special rare loadout upgrades:
  - **Glass Cannon:** +45% attack damage, −20% maximum health.
  - **Juggernaut:** +50% maximum health, −15% movement speed.
  - **Quick Hands:** −30% stab cooldown, −15% stab damage.
  - **Kinetic Blade:** +35% lunge speed, +20% lunge cooldown.
  - **Afterburner:** +30% dash speed, +25% dash cooldown; requires Dash.
  - **Reinforced Shield:** +1 second shield duration, +2 seconds shield cooldown; requires Shield.
  - **Last Stand:** +40% attack damage at or below 35% health.
  - **Momentum:** Reduce remaining lunge cooldown by 0.18 seconds per regular enemy killed.
- TAB build overview, with paused gameplay, current statistics, color-coded acquired upgrades, stack counts, Last Stand status, and Second Chance consumption tracking.
- Two new tutorial lessons covering upgrade chests and the build overview.
- Four new voice lines for the tutorial and supply chest announcements (57 total in the voice roster).

### Improved

- Special rare replacement chance increased from 20% to 30%, with original and new special upgrades sharing the eligible pool.
- One-time loadout upgrades cannot be offered after acquisition, and ability-specific cards require the relevant ability to be unlocked.
- Chests provide an exploration objective without adding XP levels or directly accelerating boss spawns.
- Training completion summary now explains exploration, trade-offs, and TAB controls.
- Chest locator remains visible while the nearby interaction prompt appears in the arena.
- Build overview pauses the run and can be closed with TAB or Escape.

### Fixed

- Restored chest drawing and pulsing glow independently of the interaction prompt.
- Deferred tutorial initialization until scene nodes can finish creating their HUD elements.
- Added an explicit completion signal when closing the TAB overview during the tutorial, rather than relying only on physics polling.

### Release verification

- Verify all new loadout effects, one-time eligibility, and dash/shield prerequisites.
- Test chest spawns, interactions, and the two added tutorial lessons through training completion.
- Confirm the four new voice recordings are included and play correctly.
- Test TAB overview and pause/resume flow in Windows and browser exports.

---

## The Arcade Narrator Update

### Added

- 53 original recorded voice lines performed by CarsonCodess and processed in Audacity.
- Voiced interactive tutorial, including enemy introductions, controls, experience, upgrades, dash, shield, and training completion.
- Eight kill streak announcements, from Double Kill to Illegal Amounts of Skill.
- Boss dialogue for incoming threats, The Overkill's entrance, enrage, defeat, and bonus upgrades.
- Gameplay announcements for new runs, incoming and skipped waves, leveling up, rare upgrades, ability unlocks, critical health, and Second Chance activation.
- Five randomized death reactions and seven rank-specific results announcements (F through S+).
- Personal-best and high-score dialogue.
- Main menu welcome and restart voice lines.
- Independent narrator volume control, alongside Master, Music, and SFX.

### Improved

- Replaced immediate game-over transitions with a neon death animation: a white flash, expanding shockwaves, and cyan fragments.
- Gameplay freezes during the death sequence so the survival timer stops and the narrator has time to finish.
- Added a dedicated VoiceManager with prioritized, non-overlapping playback and sequential announcements.
- Higher-priority boss, record, and death dialogue can interrupt less important announcements.
- Larger kill streak milestones can interrupt smaller ones so they are more likely to be heard.
- Tutorial dialogue follows the current lesson, with upgrade explanations triggered when cards appear.
- Restart-specific dialogue plays from both the game-over button and quick-restart shortcut.
- Added music ducking logic to reduce soundtrack volume during narration and restore it afterward.

### Fixed

- Prevented overlapping or repeated death dialogue when multiple hits occur.
- Prevented pause-menu input from interrupting the death animation.
- Stopped old dialogue from carrying between runs and menus.
- Restored combat sound effects after the audio routing changes during development.

### Release verification

- Confirm music ducking is enabled and the original sound effects remain audible.
- Verify the updated narrator, volume persistence, and death sequence in the Windows and browser exports.
- Assign the final release version when publishing.

---

Developed by **CarsonCodess**. Thank you to **AnCatt**,  **MatPat**, **HookTek**, and **Imated** for playtesting and feedback.
