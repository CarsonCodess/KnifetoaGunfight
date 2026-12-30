# Changelog

Major changes and additions to Knife to a Gunfight.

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

Developed by **CarsonCodess**. Thank you to **AnCatt** and **MatPat** for playtesting and feedback.
