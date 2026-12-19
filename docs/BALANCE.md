# Spell balance assessment

*Report only. Nothing in the game was changed because of it.*

## What the tools are
Three tools live in `tests/balance_sim.gd` (run headless, e.g. `godot --headless --path . -s tests/balance_sim.gd -- mode=probe`):

1. **Probe** (`mode=probe`, about two minutes). Every spell is cast once, alone, into a fixed arena with four foes of 120 HP clustered in front of the wizard. It records damage dealt at once and after four rounds (so damage over time and persistent areas count), foes locked down, healing and allies gained. It is a quick analytic read on raw numbers: it says nothing about positioning, synergy or situations.
2. **Simulation** (`mode=sim n=1300 per=2 seed=N`, about 7 minutes per 1,300 battles per core). Random battles (random region, difficulty 1.0 to 3.5, objective) in which the wizard carries the same number of spells of each level (here two each of levels 1 to 5, drawn from a shuffled bag so every spell is exposed equally). The bot is the enemy AI playing the wizard's side. For each spell it records the win rate of battles that contained it, a z-score against the overall win rate, how often the bot actually cast it, and the win rate when cast.
3. **Paired follow-up** (`mode=paired force=id1,id2 m=100 seed=N`, about 15 minutes for 14 spells). For each named spell, the same battle (region, difficulty, objective, seed and loadout) is played twice, once as drawn and once with that spell swapped in for one of its own level. The difference is a much steadier estimate of the spell's effect than the all-comers run.

Reports are produced by `tools/balance_sim_report.py` (simulation) and `tools/balance_probe_report.py` (probe); both read the JSON the Godot script writes under /home/claude/work/out.

## How much to trust it
- The bot is the enemy AI, which is a decent but blunt player: it uses damage, summons and simple control well and does not set up combos, bait, position or save spells. Spells that need those will read as weak. **About 402 of the 1018 spells in levels 1 to 5 were cast in fewer than 1 in 10 of their battles** (levels 1 to 5: L1: 18 of 74, L2: 78 of 232, L3: 157 of 349, L4: 101 of 244, L5: 48 of 119); for those the simulation says nothing, which is a finding about the bot more than about the spells.
- Each spell was in about 40 battles in the all-comers run (about 100 for first-level spells, which are fewer), so with a baseline win rate of 49% the noise on any one spell is around ±8 points. Out of about 1,000 spells a few will always look extreme by luck; that is why the strongest and weakest were re-tested in pairs.
- Loadouts of ten random spells dilute any one spell's effect. Differences of 10 points or more are large.


## Simulation: 3,900 battles (win rate 48.8%, mean HP left 31%, mean battle length 6.7 rounds)

Win rate by difficulty band: 1.x: 64%, 2.x: 43%, 3.x: 32%.

### By school (win rate of battles containing a spell of that school)

| School | Spells | Win rate |
|---|---|---|
| Blood | 30 | 52.5% |
| Conjuration | 57 | 52.3% |
| Storm | 60 | 51.3% |
| Cryomancy | 34 | 50.5% |
| Divine | 57 | 50.4% |
| Chaos | 50 | 50.2% |
| Alchemy | 40 | 49.5% |
| Evocation | 64 | 49.3% |
| Nature | 76 | 49.1% |
| Pyromancy | 63 | 49.0% |
| Enchantment | 56 | 49.0% |
| Transmutation | 50 | 48.4% |
| Spatial | 53 | 48.1% |
| Necromancy | 97 | 48.1% |
| Geomancy | 55 | 47.9% |
| Illusion | 56 | 47.2% |
| Divination | 36 | 45.5% |
| Abjuration | 84 | 44.5% |

The spread between schools is small (45% to 53%), and it is driven by how many summons a school has: Blood, Conjuration and Storm carry the strongest summons; Abjuration and Divination are mostly self-buffs and utility that the bot barely casts.

## Paired follow-up (28 outliers from the all-comers run that the bot really casts)

| Spell | Level | Wins without | Wins with | Change in win rate | Change in HP left |
|---|---|---|---|---|---|
| Call Apprentice Shade | 5 | 42/100 | 78/100 | +0.36 | +0.24 |
| Elemental Prince | 5 | 52/100 | 82/100 | +0.30 | +0.20 |
| Phantom Brigade | 5 | 56/100 | 84/100 | +0.28 | +0.18 |
| Shadow Hounds | 4 | 52/100 | 73/100 | +0.21 | +0.14 |
| Iron Body | 5 | 47/100 | 66/100 | +0.19 | +0.25 |
| Summon Barbed Devil | 4 | 48/100 | 67/100 | +0.19 | +0.06 |
| Call Bone Chanter | 4 | 49/100 | 66/100 | +0.17 | +0.09 |
| Falcon Strike | 2 | 46/100 | 63/100 | +0.17 | +0.17 |
| Starburst | 5 | 54/100 | 71/100 | +0.17 | +0.15 |
| Water Sprites | 1 | 52/100 | 67/100 | +0.15 | +0.10 |
| Pit Summons | 5 | 51/100 | 63/100 | +0.12 | +0.12 |
| Siphon Chain | 4 | 59/100 | 70/100 | +0.11 | +0.21 |
| Wild Surge | 2 | 50/100 | 57/100 | +0.07 | +0.03 |
| Nightmare | 3 | 41/100 | 47/100 | +0.06 | +0.05 |
| Charm Person | 3 | 47/100 | 51/100 | +0.04 | +0.01 |
| Beckon | 2 | 53/100 | 57/100 | +0.04 | +0.03 |
| Force Wave | 2 | 55/100 | 58/100 | +0.03 | +0.05 |
| Fire Shield | 2 | 56/100 | 58/100 | +0.02 | +0.03 |
| Ember Seal | 4 | 46/100 | 48/100 | +0.02 | -0.02 |
| Mass Invisibility | 4 | 42/100 | 43/100 | +0.01 | -0.05 |
| Cause Fear | 1 | 45/100 | 45/100 | +0.00 | -0.01 |
| Feeblemind | 4 | 48/100 | 48/100 | +0.00 | +0.02 |
| Hold Person | 2 | 47/100 | 47/100 | +0.00 | -0.01 |
| Power Word: Blind | 4 | 44/100 | 42/100 | -0.02 | -0.06 |
| Burning Rage | 3 | 49/100 | 46/100 | -0.03 | -0.05 |
| Growing Clay Servant | 4 | 50/100 | 43/100 | -0.07 | -0.04 |
| Flesh to Stone | 5 | 61/100 | 42/100 | -0.19 | -0.13 |
| Unbind the Fiend | 4 | 49/100 | 19/100 | -0.30 | -0.24 |

**Reading it.**
- **Summons are the clear overperformers, at every level.** Call Apprentice Shade (+0.36), Elemental Prince (+0.30) and Phantom Brigade (+0.28) at level 5; Shadow Hounds, Barbed Devil and Bone Chanter (+0.17 to +0.21) at level 4; Falcon Strike (+0.17) at level 2; Water Sprites (+0.15) at level 1. A first- or second-level summon doing the work of a fourth-level spell is the closest thing to a "wildly" out-of-line result here. The bot plays summons very well because bodies on the field simply attack; a human might use them no better. If anything is adjusted, level-1 and level-2 summons (Water Sprites, Falcon Strike) are the best candidates for a gentle nudge (one level up, or one fewer body), and the level-5 summons could take slightly less HP or shorter durations.
- **Unbind the Fiend (-0.30)** is *designed* to hurt: the fiend is uncontrolled and attacks the nearest thing, friend or foe, so the bot (which does not exploit it) suffers. No change needed.
- **Flesh to Stone (-0.19)** is the one surprising underperformer; the bot casts it often, and a petrified foe appears to be a wasted turn at level 5. Worth a look: petrify could last longer, or do something to the foe other than hold it, or be a lower level.
- Everything else tested is within noise (+/- 0.07): Charm Person, Beckon, Hold Person, Cause Fear and Fire Shield are not underpowered despite the first run's suspicion, Starburst is strong but level-appropriate.

## Probe: damage into a cluster of four 120-HP foes over four rounds

| Level | Damaging spells | Median damage | 90th percentile | Highest |
|---|---|---|---|---|
| 1 | 14 | 1 | 3 | 4 |
| 2 | 53 | 3 | 12 | 48 |
| 3 | 75 | 4 | 12 | 120 |
| 4 | 87 | 6 | 19 | 119 |
| 5 | 49 | 12 | 60 | 120 |

Median damage roughly doubles from level to level (1, 3, 4, 6, 12), which is a sensible curve. Roughly a quarter of the spells deal damage to foes at all; the rest are control, defence, healing, summons and utility and are better judged by the simulation.

**Spells that stand out from their own level:**

- Level 1 (90th percentile 3): Bloodletting 4, Force Slap 3, Venom Flask 3, Gust of Wind 2, Grim Tally 2
- Level 2 (90th percentile 12): Molotov 48, Alchemist's Fire 16, Fire Shield 13, Static Shield 13, Riposte 13
- Level 3 (90th percentile 12): Doom 120, Flame Ward 32, Lingering Reprisal 27, Storm Ward 21, Desecrate 14
- Level 4 (90th percentile 19): Wounds to One 119, Mind Transfer 105, Mirror of Pain 50, Swelling Prism 36, Sand Vortex Form 30
- Level 5 (90th percentile 60): Finger of Death 120, Flooded Lungs 120, Life Swap 105, Tithe of Souls 67, Void Mirror 60

- **Execution effects look huge here** (Doom 120 at level 3, Wounds to One 119 and Mind Transfer 105 at level 4, Finger of Death, Flooded Lungs and Life Swap at level 5) because the probe's foes have 120 HP, which flatters any "kill" or "reduce to 1 HP" spell. Those are normal for their level only if they have a cost; Doom (a three-turn death sentence at level 3) and Wounds to One (non-bosses at level 4) are the two worth a human look.
- **Molotov at level 2 (48)** is far above its level in the probe (and strong in the first simulation run, +0.73 win rate in battles containing it, but paired testing was not run on it). Fire Shield, Flame Ward and Lingering Reprisal also stand out on raw damage because reactive damage keeps accumulating on four clustered foes.
- Low outliers are almost all pure-control spells (Grasping Hand, Creeping Stiffness) and are expected to read low on damage.

## Suggested follow-ups, none urgent

1. Gentle tuning of the two cheapest summons (Water Sprites, Falcon Strike) and a look at the three level-5 summons' durations.
2. Check Flesh to Stone, Doom, Wounds to One and Molotov by hand.
3. Teach the bot to use more spell types (self-buffs, tile-targeted utility, terrain spells) so the simulation can judge the roughly 402 spells it ignores; until then they are invisible to it.
4. Re-run the simulation after any wave of spells (about 25 minutes on two cores for 3,900 battles) and diff `balance_sim_summary.json` to see whether a new spell lands as an outlier.

## Follow-up: damage buff and Flesh to Stone
After the first report, 21 mid- and high-level direct-damage spells were raised by 1 to 2 points (listed in Addendum 25b of the classification report), Flesh to Stone became a level-5 kill on fleshy creatures, and Calcify (level 3) took over temporary petrification. A second 3,900-battle run put the overall bot win rate at 52.7% (from 48.8%) and the buffed spells at 60.9% (from 56.7%); no damage spell became an outlier.


## Mixed-loadout test (2026-11-20)

The old sim drew ten random spells (two per level) and counted battles that contained a spell of each school. That mixed school with how many summons the school has, and it never tested specialist or support-heavy builds fairly.

**Method.** `tests/balance_sim.gd mode=mix` builds a ten-spell loadout (two per level) split into summon / damage / support slots by archetype: summoner 4/4/2, balanced 3/4/3, blaster 2/6/2, controller 2/3/5, light summons 1/5/4. Coverage runs (`need=<file>`) add support-heavy 2/2/6, damage-heavy 1/7/2 and summon-heavy 6/3/1 and fill slots with spells that still lack data. A spell's score is its win rate minus the expected win rate of the same archetype, difficulty band and objective. `tools/balance_mix_report.py` prints tables; `mode=mixpaired` swaps a spell for a same-role, same-level peer in the same battle. Spells are single-use and one is cast per turn, so slots are scarce.

**AI v2** (`src/core/enemy_ai.gd`, `EnemyAI.skill` per team; 1 = old). Wizards stay out of melee reach but within spell range, fetch the book in retrieve missions, and advance when out of spells or after round 6. Spell scoring now handles buffs (only when enemies are near), control (by target threat), immunities (holy vs living, poison vs undead), summons early, rogue summons (placed among foes, away from allies), and many previously unscored effects. Result, 400 battles each: old/old 62%, new player AI vs old enemy 81%, old player vs new enemy 63%, new/new 78%. The enemy AI change is small (about 3 points).

**Results** (20,000 battles, every spell 47+ uses): see the spreadsheet "AI Comparison Results". Strongest: Call the Warhost (+18), Spirit Legion, Elemental Prince, Grand Menagerie, Phantom Brigade, Stampede of Aurochs. Weakest: Unbind the Fiend, Open the Menagerie, Growing Clay Servant, Fire Gate, Conjure the Elemental Id, Reciprocal Gyre, Divine Justice, Resonant Backlash. 150-pair swaps confirmed Call the Warhost (+19), Growing Clay Servant (-16), Reciprocal Gyre (-13); Divine Justice, Call Chaos and Phase Lance were within noise. 40-pair swaps are too noisy to use (about 20 points of error).

**Pandemonium Gate** was 38 points below its peers, mostly because the AI released rogue summons beside its own wizard. After the placement fix it is about 8 below (60 pairs). Moved from level 5 to level 4, tier 4 summons kept.

**Pandemonium Gate, streaming version.** An instant two-creature cast still scored about -17 at level 3, so it became a gate object (`pande_gate`) that releases one rogue tier 4 creature per turn (each strikes foes first). Object cycles can now summon for their team's wizard (`summon_tier` falls back to the wizard on `ctx.team`). 150-pair swaps against a level and role peer: life 4 scored -9 points (112 vs 125 wins), life 5 scored about 0 (114 vs 113). Shipped at level 4, life 5.

**Still to do:** decide what to do with the weak and strong outliers above (balance changes not yet made); more specialisation support (see TODO); teach the bot combos (mounts done).

**Summon-count trim (Spirit Legion 4→3, Call the Warhost 7→6).** 150-pair swaps against a level and role peer, after the cut: Spirit Legion 135 vs 108 wins (+18 points), Call the Warhost 145 vs 118 (+18 points). Both are still clearly stronger than their peers, so a further cut (HP or count) is the next lever.

**HP trim on top (Legion Spirit and Warhost Footman HP 3→2).** 150-pair swaps: Spirit Legion 130 vs 118 wins (+8 points), Call the Warhost 139 vs 120 (+13 points). Down from +18 each after the count cut alone. Legion is close to its peers; Warhost is still ahead.

**Warhost to level 6, Legion dazzles.** Call the Warhost moved to level 6 (6 footmen, HP 2). Spirit Legion's spirits now blind what they hit for 1 turn, so it no longer reads as a slower Blade Dance (Blade Dance is level 3, 3 flying HP 2 blades with more speed). 150-pair swaps against same-level, same-role peers: Spirit Legion 127 vs 121 wins (+4 points, fine), Call the Warhost 139 vs 120 (+13 points, unchanged from level 5). The sim's loadouts take two spells per level whatever the level, so a level bump shows up only as a different peer group; its real cost is one more mind point and later availability in the books. The permanent uncontrolled swarm family (Pack L2, Hornets L2, Rabble L3, Blade Dance L3, Legion L4, Wyrmling Brood L4, Warhost L6) is otherwise well spaced.

**Warhost grid (level 6, 150 pairs each, seed 85, same peers; lead over peers in win-rate points, noise about ±4).** Footmen count, HP, damage:
7,3,2 +18.7 | 3,3,2 +16.0 | 6,3,2 +16.0 | 6,2,2 +15.3 | 4,3,2 +15.3 | 7,2,2 +14.0 | 5,2,2 +13.3 | 7,3,1 +12.7 | 7,2,1 +11.3 | 5,3,1 +10.7 | 4,2,2 +10.0 | 4,3,1 +9.3 | 6,2,1 +9.3 | 5,2,1 +8.0 | 3,3,1 +7.3.
Findings: damage 2→1 is worth about 6 points, HP 3→2 about 3 points, and body count surprisingly little (7→3 footmen costs only about 3 to 5). Nothing reaches the peers' level, so part of the gap is weak level 6 summon peers (Horrible Things, Elemental Swarm, Greater Planar Ally), not just Warhost's strength. Tool: `balance_sim.gd wh=count,hp,dmg`.

## Radiant damage, bot teaching and re-measure (wave 57)

**Radiant** is a new damage type: it hurts everything, and undead and fiends take one extra. Holy still hurts only undead and fiends, so it stays for deliberate niche spells with big numbers (Rebuke the Risen, Holy Word, Ghostbane Dirge, the holy part of Flame Strike and Quadrant Bloom). Moved to radiant: Angel, Archon, Celestial Hound, Avatar of War, the Gold Dragon's breath (it could never hurt a living wizard), Smite Evil (2, 3 vs unholy), Divine Justice (kills the unholy, 3 to the rest), Sunburst (blind plus 2), Dawn's Call (adds 1), Sunlit Strikes (1 per attack). Celestials are immune to radiant and holy.

**Bot teaching.** `balance_sim.gd mode=aiprobe` gives each spell its best AI score in a typical mid-fight position; anything under the 1.4 cast bar is effectively never used. Before: 614 of 1,196 spells never reached it, and those spells averaged -1.2 in the sim against +1.3 for the rest. Changes: default status values up (bad 1.5 to 2.4, good 1.2 to 1.9, blind 2.2, deferred 2.5); objects scored by their own radius, periodic and on-touch effects, hunting roamers and walls between us and the foes (capped at 12); corpses valued for raise spells; the cast bar drops 0.12 a round after round 3 (floor 0.5) because spells are single use. Now 364 never reach it. Spells never cast under the old bot scored -2.1 before and -1.1 after in a plain 5,000-battle run (the rest +0.9 and +0.5), so the gap closed from 3.0 to 1.6 points.

**Re-measure** (plain 5,000-battle pool run; about 50 battles per spell, so single scores are noisy, roughly ±8). Rogue summons: Unbind the Fiend -25 to +2, Open the Menagerie -20 to +3, Release the Beast -12 to +1, Chaos Seed -11 to 0, Shadow Wood -11 to -2, Conjure the Elemental Id -14 to -3. Radiant spells: Summon Angel -9 to +1, Summon Archon -9 to +6, Gate Titan -1 to +10, Smite Evil -2 to +5, Sunburst -1 to +4, Divine Justice -8 to -1, Dawn's Call -2 to 0. A weak-spell-heavy run (3,600 battles) showed the same direction. Still weak and worth a look: Growing Clay Servant, Fire Gate, Reciprocal Gyre, Resonant Backlash, Pain Echo Hex, Temporal Stasis, Lucky Streak, Mass Blinding. Archon and Gate Titan are now on the strong side.

**Special-case AI logic (wave 57b).** `enemy_ai.gd` `_score_special` now values about 60 effect kinds that used to fall into a flat default: tempo and resource spells (extra casts, restore, grant, extend, enchant, drain/steal/lose spells), self-movement (blink, gate, dash, relay, portals: danger reduction, plus closing the distance late), foe movement (tele, banish, toss, yank, hurl), hard control and finishing (set HP, dump, trap soul, threshold kill, halve, possess, puppet, mutiny, leash, goad), ally help (loan, thp, pledge, transfer, recall), body-making (animate, mounts, raise_from, chimera, copy), terrain effects (counted by foes nearby) and ground/weather wrappers. `_wizard_step` also scores each reachable tile by the best touch or short-range spell (range 0 to 3) castable from it. Enemy casters (monsters with innate spells) share the scoring but not the positioning. aiprobe: spells that never reach the cast bar in the probe went 614 → 364 → 251 of 1,196. A 4,000-battle weak-spell run could not show a clean win-rate gain from this last round (the group of newly castable spells scored -1.2 against -0.3 in the plain run, inside the ±3 noise): casting these spells more often neither clearly helped nor hurt, so the remaining weak ones (hedges, speed bumps, warding idol, Stone Sentries, Awaken Statue, Seismic Wave, Landslip, Simulacrum, Fire Gate) are weak by design or situational and need design passes, not more bot logic. Caution for future runs: a run weighted toward a spell group makes that group look better or worse than rare spells in the same run, so compare groups only inside the plain full-pool run or with paired swaps.

**Thorns and timber (wave 57c).** Enemies never attack objects (only the player's side can smash them), so thorns that punish attackers would never fire. Wall of Thorns (L3) now has a `pulse` that pricks foes standing beside it for 1 each turn (plus its old 1 damage when something is shoved into it). The L1 Thorn Hedge became the Wooden Barricade: a row of 3 plain timber walls (HP 2, 6 turns, flammable); the id `thorn_hedge` is kept so saves still load. 150-pair swaps: Wall of Thorns 121 vs 124 wins (-2 points, was +3 all-comers), Wooden Barricade 122 vs 126 (-3 points, was -12 as the self-ring). One earlier Barricade swap ran for 55 minutes without finishing; a rerun with the same seed finished, so it was probably a single very long battle, not a hang.

## Monster behaviour, skill 3 (enemy default from 2026-11-23)
Enemy team now runs AI skill 3 (player bot stays 2). Adds: ranged units kite to 3+ tiles before shooting; creature casters position/cast like wizards; summoners hang back behind minions, attack only what is in reach, and are priority targets (+2.5). A/B, 700 battles seed 1201: kiting 0.800 -> 0.806; summoners 0.807 -> 0.801. Win rate neutral (noise ~±3), so no curve re-measure needed yet.

## Objectives and reinforcements (2026-12-04)
New goals: Survive N rounds, Hold the circle, Assassinate the champion, Escort the pilgrim. Reinforcement modes (none / limited waves / endless) roll by difficulty (`LevelGen.reinf_mode`); endless means killing everything cannot win. Waves are marked on the board one round ahead (red rings) and land at the end of the round. Wave: budget 0.8+0.55*diff, 1-3 waves (limited), period 4 (diff<2.5) else 3.
Bot win rates, 400 battles per row, forced mode (seed 3301): none 0.81; limited 0.54 -> 0.66 after shrinking waves; endless 0.41 -> 0.52. Per objective after tuning (limited / endless): slay_all .69/-, retrieve .47/.34, hold .86/.74, assassinate .67/.60, escort .58/.44. Unforced mix: survive .86, hold none .95 (too easy without waves: killing everything ends it first).
Sim args: `reinf=none|limited|endless`, `objs=a,b,c`.

## Level structure and doors (2026-12-04)
Regions have layout profiles (`LevelGen.STRUCT`): crypt = hall with chambers, keep/lair = walled inner hall, warren/cavern = chambers joined by narrow gaps, foundry/temple/ruins = rooms, forest/marsh/glacier/peak = wide-gapped belts, volcano open, rift random. Gaps may hold doors by region (bone gate, wooden door, bramble). Dormant monsters now wake only with line of sight (or within 2 tiles), so closed doors keep rooms asleep. `tests/level_probe.gd [show]` checks connectivity (420 levels, all connected). Bot, 700 battles seed 2301: no structure 0.811, structure 0.78.

Room-aware placement (2026-12-04): monsters now spawn in packs of 2-3 that share a room and a sleep/aggro setting (rooms are floor pockets split by partition openings); the assassination target stands in the walking-farthest 25% of the level; reinforcements land in a tight cluster around one arrival square. Bot, 700 battles seed 4001: 0.811 before, 0.793 after (noise about +-3). Door to Door, Animate Wall and Earthquake collapse added the same day. Test hooks: `tests/door_probe.gd` counts doors per region; `trace=1` on the sim prints each battle before it is played (to find a stuck one).

Foundry conveyor belts (2026-12-04): 1-3 runs of 3-6 belt tiles per foundry level (`belt_e/w/n/s`); at the end of every round (`Battle._belts_tick`) walkers standing on a belt are carried one square along the arrow, units further along first so queues move together; blocked or occupied destinations leave the unit in place; fliers, anchored and rooted units are not carried. Elites: `LevelGen.elite_count` (about 0.5%-28% by difficulty, two at 3.6+), modifiers Armoured, Brutal, Swift, Vampiric, Warded, Regenerating, Spiked; each costs 1.2 monster budget; limited waves take 15% and endless waves 25% off the starting budget.

Overgrowth (forest "Creeping Vines", marsh "Bog Mushroom"): `LevelGen.growth_kind`, rolled by difficulty (about 2%-35%), 2+diff/2 seeds, spread chance 0.5 per round, cap 18, pulse poisons everyone adjacent, burns, cut for 3 HP (marsh caps poison nearby when destroyed); monster budget x0.9. Bot, forest+marsh 500 battles: 0.838 without, 0.828 with (neutral).
Survive retune (2026-12-04, from playtest feedback that early survive missions were trivial): waves every 2 rounds (was 4 below diff 2.5), land 4-7 squares from the wizard on any side (`reinf.near`), wave budget 2.6+0.9*diff, starting force at least 3 budget. Bot, 300 battles: 0.94 -> 0.63 overall (0.89 at diff 1, 0.79 at 2, about 0.47 at 2.5+).

## Weather and ground interactions (Dec 2026)
Rain, fog and gale now change fire and clouds; lightning arcs through standing water, cold freezes pools, fire melts ice, and dry lightning lights grass (see classification report, addendum 38). Seven new weather-reading spells. Mixed-battle bot win rate on the same 700 seeded battles: 74.7% before, 72.3% after (within noise; the rules hit both sides, and the bot does not yet exploit them on purpose).

### Weather and ground: AI awareness and measurement (Dec 2026)
Both sides now play the new rules (skill 2 and up, so the bot and every enemy):
- Spell scoring adds the ground bonus: lightning against a foe in a pool counts the arc to everyone in it (and penalises arcing onto its own side), cold against a foe in water counts the freeze and root, fire against ice or snow counts the melt, lightning on dry flammable ground counts the ignition.
- Weather-setting spells are valued by what the weather does to each side (shooters dislike fog and gale, fire casters dislike rain, lightning casters like it), instead of a flat 0.7. Weather-conditional spells already scored the branch for the current weather.
- Movement: wizards (and any caster) and ordinary walkers treat water as hazardous when a foe still holds an unused lightning or cold spell, ice and snow when it holds fire, flammable ground when it holds fire (or lightning, in dry weather), and a flammable tile just downwind of a flame in a gale. Walkers use it as a tie-break between equally close tiles; wizards weigh it in tile choice.
- Swamps now have pools of standing water as well as bog.

Measured (n = 500 mixed battles each, wet and grassy regions only; same seeds):
- Win rate: before the rules 81.0%, with the rules and aware AI 78.6% and 79.0%, with the rules and unaware AI 79.6% and 79.2%. All within noise, so awareness is balance-neutral, as expected when both sides get it.
- How often the rules fire per battle in those regions: rain dousing flames about 2%, freezing pools about 3%, melting ice about 4%, current arcing through a pool under 0.5%, lightning igniting ground about 0.2%. Over all regions (1,400 battles, 81% clear sky) clouds drifted in about 0.5% and flames were doused by rain in about 0.4%. The rules are spice, not a new tier of difficulty.

## Mounts: the bot and the enemies ride (Dec 2026)
- A wizard (bot or enemy) with a willing steed beside it (an allied creature that can be ridden, hit points 2 or more) now climbs on at the start of its turn when the steed's stride, wings and hit points are worth more than its own legs, then moves at the steed's pace. A steed called up during the turn (Phantom Steed, Summon Unicorn) is mounted straight away and the wizard repositions with the new stride.
- Mount spells are valued by what the steed adds (stride beyond the rider's own, flight, hit points) instead of the flat "new body" score; Mount Up counts the best steed within reach; a wizard already riding values another mount at almost nothing. Summoning a steed gets a small bonus for a wizard who will climb on it.
- Rule fix: spells that give you a mount (Ghostly Charger, Skyborne Steed, Unicorn Ride, War Eagle, Mount Up) now give the steed's stride the same turn, counting what you had already walked. Before, the stride only arrived next turn.
- Measured: 560 paired battles (80 per spell, same seeds) swapping each mount spell into a loadout in place of a same-role spell. Wins: baseline 424, mount spell with the new AI 441, mount spell with the old AI 434. So mount spells are about 3 points better than the spell they replace, awareness adds about 1 point more, all within noise. None is an outlier; nothing needs tuning.

## Doors, belts and region modifiers; difficulty re-measure (Dec 2026)
- **Locked iron doors and levers (foundry):** some iron gaps are locked; one lever, reachable without passing a locked door, opens all of them. Knock and Breach also open them. The AI walks to the lever when no path exists.
- **Plugs (cavern, peak, glacier):** rockfall and ice blocks seal some gaps; only the player's side may smash them, and the bot does.
- **Belt spells:** Reverse Belt, Jam the Gears, Lay Belt, Belt Surge (total 1,213 spells). The AI values them by whether belts carry foes away or into harm, and avoids belts that drop it into hazards.
- **Region modifiers:** crumbling ruins (chasm), rising-tide temple (shallow water), unstable rift (periodic teleport and 1 damage), waking lair (lava). Rolled like overgrowth, 10% budget cost, symmetric. Sim on those four environments, 300 battles each: 75.0% wins without, 75.3% with.
- **Lever and plug sim** (foundry, cavern, glacier, peak): 76% wins, longest battle 41 rounds, no hangs.
- **Difficulty curve (900 mixed battles, all environments, seed 8301):** win rate by difficulty quartile is 90% / 81% / 70% / 62%, 76% overall. The earlier 64% / 43% / 32% bands came from a weaker bot, so the game is now easier at every band. Not retuned; deciding on enemy scaling is yours.

## Mission AI check (Dec 2026)
- Per-mission win rates before this pass (900 mixed battles): hold 96%, escort 76%, survive 71%, slay-all 75%, retrieve 60%, assassinate 67%.
- **Mission-aware spell scoring** (bonus for stalling, guarding the pilgrim, holding the circle) made survive 5 points worse and escort/hold no better, so `EnemyAI.mission_aware` stays off (`missionai=1` in the sim turns it on).
- **Escort bugs found and fixed:** the pilgrim reaching the exit never ended the mission unless something died afterwards; about 8% of escort levels had the exit sealed off by barrels, boulders or mushrooms (generation now clears the route); the pilgrim stood still when the only road crossed a hazard.
- **Pilgrim caution:** keeps clear of sleeping guards (until round 12) and awake foes within 4. Escort, 260 battles, same seed: 73.5% before, 80.0% after the bug fixes, 82.7% with caution (pilgrim deaths 48, 44, then 27).
- Not yet done: survive (62 to 67%, the wizard dies) and why hold is nearly unlosable (90 to 96%).
- **Survive pass (260 battles, same seed):** 70.4% baseline; 71.2% with the wizard no longer charging in after round 6 (`kite=0` turns it off); 75.8% with the player's side also keeping clear of the marked reinforcement squares (`reinfai=0` turns it off). Median loss is still round 8, so the wizard still dies early in about a quarter of survive missions.

## Full spell retest (Dec 2026)
31,500 mixed-loadout battles, every level 1-5 spell in 80+ of them. Full table in `docs/spell_retest_2026-12.md`. Strongest: Vile Menagerie, Sentinel Stance, Unleash the Avalanche Giant, Wyrmling Brood, Clenched Fist (+13 to +15). Weakest: Shrapnel Blast, Growing Clay Servant, Phantasmal Archers, Unbind the Fiend, Plane Shift, Cloudburst (-13 to -15). Level-5 summons that were negative in the old run (Summon Archon, Gate, Summon Angel) are now positive. No per-mission niches are statistically clear. Not retuned; outlier tuning is next, on the user's cue.

## Niche screening (Dec 2026)
See `docs/spell_retest_2026-12.md`. Survive has real niches (durable summons and blockers up, pure damage down). Escort: area fire and Sacrifice hurt the pilgrim; the AI now penalizes harming the pilgrim fourfold and Sacrifice skips it (Sacrifice pilgrim deaths 37% to 16%; Firestorm unchanged at 21%). Hold (92% wins) is too easy to measure anything. Structure and storm niches show no spell-level signal.

## Hold made harder (Dec 2026)
With no reinforcements the bot won hold 95% of the time, and 84% of hold missions had none. Every hold mission now brings waves: limited by default, endless with chance (difficulty - 1.6) x 0.25, capped at 0.5. 700 battles: 92.4% to 85.6% (by difficulty 97%, 83%, 70%; limited 90%, endless 66%). The easy end is still near-certain; raising the endless chance at low difficulty would harden it further.

## Survive stall, escort pilgrim peril, hold floor, door/belt test (2026-12-09)

- **Survive stall bonus** (summons +1.5 in rounds 1-5, blockers +1.0): 400 battles, same seed, 70.3% without, 73.0% with. Weak positive (about 1 SE); kept on by default (`survive_stall`).
- **Escort pilgrim peril**: spells that damage or burn the pilgrim's square cost 12 points; lingering fire/gas within 2 squares of it cost 5. Escort 260 battles, seed 8501: 82.7% before, 83.8% after. Within noise; kept because it cannot hurt and removes the obvious Firestorm self-kill.
- **Hold floor**: endless reinforcements now 25% at the lowest difficulty, rising to 55%. 600 battles: 85.2% overall (limited 89.8%, endless 76.2%); difficulty 0-2 still wins 95%. The change barely moved the easy end; easy hold stays easy. Left as is rather than making the easy levels punishing.
- **Forced door/belt test** (foundry, 200 battles per run, forced vs control): Knock, Conjure Door, Door to Door and Lay Belt were 3-5 points better with locks and belts forced; Phase Door 8.5 points worse; the rest and the Magic Missile control were within noise (about +/-3.5). Inconclusive; no tuning done.

## Outlier spell tuning (2026-12-10)

Thirteen spells from the full retest were changed (approved one by one). Rechecked in 2,600 mixed battles (scores are residual win points, rough because the sample over-represents these spells):

| Spell | Change | Before | After |
|---|---|---|---|
| Shrapnel Blast | shards 1 -> 2 damage | -15.3 | +0.6 |
| Growing Clay Servant | 6 HP, attack 2, rampages after 5 turns (was 3) | -14.2 | -4.4 |
| Phantasmal Archers | no concentration, last 4 turns | -13.7 | -0.4 |
| Unbind the Fiend | fights for you 3 turns before going rogue | -13.4 | +0.3 |
| Plane Shift | stun 2 turns | -13.0 | +1.4 |
| Cloudburst | +1 damage to foes | -12.9 | +1.3 |
| Rolling Blaze | spreads more (0.75, cap 18) | -10.4 | -3.0 |
| Carcinization | own crab: 5 HP, attack 2 | -10.0 | -0.9 |
| Vile Menagerie | 6 turns (was 8) | +14.8 | +4.3 |
| Unleash the Avalanche Giant | 10 HP (was 12) | +13.8 | +3.4 |
| Wyrmling Brood | 2 wyrmlings (was 3) | +13.6 | +8.3 |
| Sentinel Stance | 4 turns (was 5) | +13.8 | -0.1 |
| Clenched Fist | 3 damage (was 4) | +13.3 | +2.4 |

Wyrmling Brood is still high and may want a further small cut. Also this round: guaranteed walking routes to the lever and to ground foes (reach probe: 177 -> 1 cut-off levels of 1,120), undo button (replay from seed; `tests/undo_test.gd`), Arc Pylon icon, top-bar overlap fix.

## Ladder books (new games, 2026-12-10)

New games no longer use the fixed library. When battle offers are made, each offer's book is written on the spot (`BookDefs.generate`): one spell of the top level, then strictly descending levels (3-4 spells, fewer if the school is nearly exhausted), drawn from spells of that school the wizard does not know and that are not in another offered book. The name is built from the book's form (by top level) and the dominant theme of its contents (fire, summons, wards, movement and so on, falling back to the school's topics). The offer shows the name, school and top level; the spells are revealed only when the battle is won. Books are stored in the save (`gen`, `gbooks`), so reloading and save codes keep them. Old saves keep the fixed library (`DB.use_classic_books`). Test: `tests/book_gen_test.gd` (90 books over 3 games, 0 problems).

## Overnight checks (2026-12-11)

- **Campaign sim** (`tests/campaign_sim.gd`, naive bot, whole campaigns from battle 1): ladder books vs the old fixed library, 30 campaigns x 30 battles each: 26.9% vs 27.6% overall (the bot prepares spells poorly, so absolute rates are low). Early game, 80 campaigns x 6 battles: battle 1 48% vs 51%, battles 2-3 40% vs 39%, battles 4-6 46% vs 39%. Ladder books are not harder than the old library, if anything slightly easier early.
- **Wyrmling Brood** cut again (wyrmling 3 HP): +8.3 -> +2.5 (rough, sample over-represents these spells). Vile Menagerie +2.6, Avalanche Giant +4.2.
- **Sealed-in foes:** level generation now cuts a path through rock, lava or water when a foe is walled off (reach probe: 0 unreachable of 1,120 levels).
- **Spell index** data no longer carries book names.

## Decrees and permanent spells (14 new, gen-only)
Decrees are battlefield-wide effects held in `Battle.decrees` and applied by `refresh_auras()`, so units that arrive or are summoned later are covered. Timed decrees tick in `round_end`. Spells are `gen_only`, so they appear only in new-game ladder books and old saves are unaffected.
Sim (2,800 mixed battles, residual vs bucket expectation): Warlord's Banner +1.3, Bulwark of Ages -0.1, Law of Frailty +3.7, Edict of Reckoning -3.7, Endless Winter -0.9, Plague Year +5.3, Hymn of Recovery 0.0, Mass Forgetting +2.5, Chronal Skew -1.6, Rain of Stars +2.3, Oath of Iron +0.6, Unending Vigour -0.4, Curse of Ages +1.3, Everlasting Flame +3.3 (SE about 1.5-2). No outliers, so no tuning.

## Waves 54-56 (about 60 new gen-only spells), sim results
Residual win rate vs bucket expectation, 2,800-3,000 mixed battles per batch (SE about 1.5-2.5). First batch: Zone of Retention +13.0 (nine overlapping objects, now one object), Crimson Surge -24.5 and Spellburn -11.5 (self-damage too costly: now 2 HP each, Spellburn level 2, Crimson Surge level 4), Thunder Orb +7.5 (radius 3 to 2); the rest within -4 to +3 (Wind Wall -0.9, Solar Barrier 0.0, Antilife Shell -2.6, Temporal Push +2.6, Temporal Wall -0.8, Spell-Trap Glyph +1.9, Symbol of Waiting -0.3, Hijack -3.3, Dismissal -3.9, Sweeping Flames -0.7, Airstream +1.3, Gauntlet of Teeth -1.1, Death Candle +1.4). Second batch after those changes: Zone +4.6, Spellburn -1.6, Thunder Orb +1.1, Crimson Surge -8.7 (cut to 2 HP), Swirling Scythes +9.8 (nine overlapping objects, now one), Illusory Artillery +5.2, Eternal Champion +3.4; everything else within -4 to +3. Not simulated: Hold Effects, Grand Inscription and Undead Legion (level 6 never reached the loadouts), Fool's Hoard's lure effect is only lightly exercised by the bot.
Engine notes: `estimate_damage` drives the targeting preview; the end-turn confirm skips survive and hold missions; the audit's soul test now clears random objects left by the mimic spells.

## Waves 57-58 (new systems: per-team sight, cooldowns, chorus, reaction prompts, enemy decrees, blobs)
Sim: 3,000 battles (mix, seeds 9101/9102), residual win rate vs bucket expectation (points, ±SE):
Windowpane -1.4, Silvered Glass +0.2, Recurring Spark +0.2, Mending Hum +2.0, Pulse of Flame +2.4, Echoing Ward +0.7,
Tidal Lash +1.7, Unquiet Dead -0.4, Chorus of Many -0.7, Retort Stance +0.9, Flicker Ward -0.9, Guardian Eye +0.5,
Oracle's Window -0.6, Tireless Hand +3.9, Patient Frost -0.3, Ember Ring +0.4, Echo Mantle -0.4, Vengeful Ward +1.0,
Rubber Jelly -0.1, Gelatin Titan +2.2, Ravenous Ooze -2.7. All inside ±4: no retune needed. (Grand Chorus is level 6, not in loadouts.)
Systems: panes block sight per team (`pane` objects, `owner_team`); recurring spells stay in the book with `cd`; chorus echoes the next spell;
reaction prompts (retort, flicker, guardian eye) are offered during the stepwise enemy phase and recorded in the "end" action for undo/replay;
enemy decree casters (banner captain, dirge priest, plague doctor, frost hag) bind decrees to their life.
Blobs: `split` (on damage), `rubber` (also on a fully resisted hit), `bud` (divides on its own each turn). No population cap by design.
The difficulty retune is still to do and should come next.

## Level 6+ spells (first time simulated)
The sim's loadouts used to hold only levels 1-5. `need=` runs now let a level 6+ spell stand in for a level-5 slot of its role. 3,000 battles (seeds 9201/9202), 32 spells at level 6-8, 65-470 appearances each (SE 2-5 points; the sim favours the spells with data gaps, so the common ones are tighter):
Greater Planar Ally +8.2, Call the Warhost +8.1 (known from the 150-pair swap), Dragon's Call +4.8, Elemental Swarm +4.3, Wrathful Skies +4.3, Radial Nova +2.9, Blasphemy +2.5, Phoenix Form +1.5;
Grand Inscription -9.0, Forlorn Encystment -8.0, Gathering Tempest -8.0, Dampening Field -6.1, Howl of Pandemonium -5.9, Creeping Lava -5.1, Second Chance -3.4, Aura Haste -3.5, Giant Size -3.3; the rest within ±3.
No spell is more than about 2.7 standard errors off, so nothing was retuned; the weak ones are mostly spells the bot uses badly (inscriptions, fields, terrain). Summons at the top (Planar Ally, Warhost) remain the strongest, as at level 5.

## Retrieve missions investigated (2026-12-13)
Baseline (3,000 mixed battles): retrieve wins 62% (45% at diff 2.25+), against 77% for slay-all. 1,800 retrieve-only battles (seeds 9401/9402), then the same 1,800 again with the bot told to ignore the book (`ignore_book=1`, paired by seed):
- No-twist retrieve wins 89.5%; one twist 59%; two twists 33%. Twists, not the book itself, are what make it hard (twists start at diff 1.8, a second at 3.0).
- Wins by killing everything are common: the bot takes the book in only 21% of battles without endless reinforcements. With a limited wave retrieve wins 33%, endless 17% (only the book can win there).
- Going for the book beats ignoring it overall (65.4% vs 61.3%, non-endless), most for chamber (+7), channel (+10) and plain (+7). Ignoring it is better against trap (-7.6 for the book) and escape (-3.3): both twists make *taking* the book dangerous, so the bot does best by leaving it, which makes them a slaughter mission in practice.
- By twist (goal run): carrier 57%, ward 52%, channel 53%, chamber 50%, escape 45%, trap 44%.
Not tuned yet; options recorded in the chat.

### Trap twist redesign (2026-12-13)
Trap missions now start with no foes (and no enemy wizard); the whole force, the book's guards included, appears awake within 3 squares of the wizard when the book is taken, elites are rolled then, a random curse (slowed, weakened, 1 damage, or rooted for a turn) hits the player's side, reinforcements only begin afterwards, and killing everything cannot win (only the book). Force budget is 0.7x a normal garrison.
Retrieve sims (1,800 battles, seeds 9401/9402, no endless waves), trap win rate: old trap 44.4% (book taken in 19%), new at full budget 33.5% (book taken 90%; 19% at diff 3+), new at 0.7x 48.0% (51% at diff 2.5-3, 30% at 3+). Other twists 41-57%, no twist 90%. The bot cannot prepare in advance, which is the counter-play the design rewards, so a person should do better than the bot here.
Also: `_ensure_paths` now guarantees the book tile is reachable (guards used to stand beside it, which covered this). About 5% of trap battles time out because the bot's movement stalls on one awkward map shape; not chased.
Remaining weakest twist: escape (41%).
Bot set-up on trap missions (long buffs of 5+ turns, permanence, every non-rogue summon, allies follow the wizard; `prep=0` switches it off): trap win rate 50.5% vs 48.0% without (diff 1-2.5: 69% vs 64%; 2.5-3: 45% vs 51%; 3+: 33% vs 30%), a gain of about 2.5 points, within noise (SE ~3). Random loadouts hold few such spells, and set-up is one cast a turn, so the gain is modest. Trap at 0.7x force stays in line with the other twists.

### Escape twist redesign (2026-12-13)
Escape missions are now book-only like trap (killing everything no longer wins; you must take the book and walk back to the starting circle), taking the book wakes dormant foes within 8 squares, and the garrison is 0.8x (the map is crossed twice). Found and fixed a bot bug on the way: once no foes were left the bot stopped moving, so it never walked back to the circle (that also flattered the old 41% number, which came mostly from slaughter wins).
Sim (1,800 retrieve battles, seeds 9401/9402, no endless waves), escape win rate: old 41.2% (book taken 29%); book-only at 1.0x 31.9% (book 57%; alone 39%); at 0.8x 39.9% (alone 45%; 50% at diff 1-2.5, 35% at 2.5-3, 33% at 3+). Other twists 52-58%, no twist 89%. Waking foes within 8 squares instead of the whole map made no difference to the numbers (most foes were not dormant). Escape is still the hardest twist for the bot, which cannot kite or cover a retreat; movement, slowing and wall spells are the intended answer.

## Spell usage analysis (5,000 mixed battles, seeds 9501/9502)
The sim now records which spells were cast (`used` in each row; `tests/usage_report.py` summarises).
- Scoring note: a spell the AI never casts still occupies a slot, so it scores about -4.5 (mean of 13 never-cast spells with n>=30), not 0. It does not beat a spell that is cast but wasteful unless that spell scores below about -5.
- 973 spells had n>=12 appearances: median cast rate 59%; 28 were never cast (mostly small n), 91 were cast in under 15% of battles.
- Never cast with n>=70: Boomer Toss, Fastball Special, Hurl Foe, Rod to Serpent, Flame/Frost/Stone/Thunder/Vacuum Seekers, Mount Up, Sticky Coat, Blood Sacrifice (bot-use gaps or spells the AI scores below its 1.4 threshold).
- Cast often but net negative (dAll <= -10, n>=40): Animate Dead, Confusing Touch, Mantle of Water, Waves of Sand, Reciprocal Gyre, Spectral Blade, Incinerate, Growing Clay Servant, Magma Eruption, Vampire Dagger, Troll Booth. Treat with care: SE is about 7 at n=50.
- Casters-vs-non-casters comparisons are confounded (spells are cast more in harder fights), so dAll is the trusted number.

## Spell-concept redesigns and usage clean-up (Dec 15)
New mechanics: Antimagic Field (true null zone, ground or following a creature), Antipathy (terror aura), Counterspell (reaction-style charge), Contingency (stores your next spell, fires at half HP), Sanctuary (no attacks or single-target spells, breaks on aggression), Protection from Evil (undead/fiends cannot melee, mind control blocked), Globe of Invulnerability (blocks foes' level 3-or-lower spells), Dominate (direct control and acts at once; Charm is now AI-run). Mixed sim (3,000 battles each, within noise): Antimagic -2.8, Antipathy +2.1, Counterspell -1.8, Contingency -3.9, Sanctuary -1.1, Prot. from Evil +1.8, Globe -0.3, Dominate +0.1.
Usage fixes: the AI scored throw spells and seekers as zero (the damage branch only counted foes standing on the empty target tile); fixed. Paired sims (m=120-150): Hurl Foe +6.7, Fastball Special +6.7, Growing Clay Servant -18 -> +4.7 (grows for 6 turns), Incinerate -11 -> +2.7 (kills 5 HP or less, else 3 damage), Rod to Serpent -7.5 -> -1.3 (always makes 2 vipers), Vampire Dagger -12.5 -> -8.7 (now 3 necrotic; still weak: likely replaces a better weapon), Reciprocal Gyre -8 -> -6.7 (now 2 base damage). Spells that did nothing without their condition now have a baseline effect (Heat Metal, Bone Shatter, Disbelieve, Night Terror, Mercy Stroke, Awaken Statue, Fire Hornets). Still unused and left alone: Blood Sacrifice, Mount Up, Sticky Coat.

## Usage re-check after the AI and spell fixes (5,000 mixed battles, seeds 9801/9802)
Never-cast spells with n>=40 fell from about 16 to 2 (Blood Sacrifice, Sticky Coat). Cast rates: throw spells 15-40%, seekers 53-61%, condition-only spells 36-100%, Rod to Serpent 90%. Overall scores are within noise (about +/-7 at n=75); Hurl Foe -11 -> +3, Flame Seekers -6 -> +6, Vampire Dagger -12 -> -2, Reciprocal Gyre -10 -> -2. Watch: Fire Hornets -9.6 (n=38), Boomer Toss -6.4, Fastball Special -5.9. Gale fix: click-to-attack pathing now matches attack_range_ok (gale, nets, nausea, peace vow).

## Last weak-spell pass (paired, m=200, SE about 3.7)
Fire Hornets +5.5 (was -9.6), Boomer Toss -3.0, Fastball Special -4.5, Blood Sacrifice -1.5, Sticky Coat -5.0. All within about 1.3 SE of zero; no further changes. Sticky Coat and Fastball Special remain slightly negative, probably because the bot uses them in low-value spots.

## Hold missions, aura clean-up, book-name subtitles (2026-12-19)
- **Hold missions** now need 5-8 rounds in the circle (was 3-5: `5 + diff/1.5`) and the waves are bigger and more frequent: first wave at round 2, every third round (every second from difficulty 2.5), budget `1.3 + 0.65 x diff`, and limited mode brings enough waves to cover the hold. 800 battles (seeds 7103/7104): 64.8% overall (was ~85-95%); difficulty 1-1.8 86%, 1.8-2.5 76%, 2.5+ 38%; limited 74%, endless 48%. The first, heavier try (budget `1.4 + 0.8 x diff`) gave 57% (83/61/36); eased the top end slightly.
- **Aura of Spell Failure** is now a true aura (status `aura_failure`: foes within 2 tiles fizzle while near, 6 turns). Holy Aura and Steadfast Aura were one-shot bursts, so they are renamed Hallowing Light and Steadfast Chant; Pall of Dread and Word of Silence stay bursts (their moving-aura twins Aura of Dread/Silence already exist). Veil, Shroud of Obscurity and Steadfast need charges or break-on-attack, which an aura would refresh every round, so they stay as they are. Null Aura, Spell Failure Field and Antimagic Field are now distinct (personal ward, area fizzle, suppression zone). Cassandra's Curse is now Doomsayer's Curse. Spell Turning works (new audit check); Geas left as is.
- **Book names**: subtitles are about 9% of names (was 22%) and use several styles: parentheses, a comma, a dash, "; or, Alternative Title", and only sometimes a colon. The "{F}: {A} {T}" and "{T}: A Cautionary Tale" patterns no longer use colons.
- **UI**: the battle button row is a wrapping flow, so Dismount/Flee are no longer cut off when mounted. How-to-play text covers reinforcements, hold/trap/escape missions, auras, wards and reaction prompts.
- **Book-name research (2026-12-19)**: restored the two colon patterns you liked ("{F}: {A} {T}", "{T}: A Cautionary Tale"). Added 19 title patterns after real conventions: the grimoires (Key of Solomon, Lesser Key / Lemegeton, Grimorium Verum, Sworn Book of Honorius, Ars Goetia/Notoria) give "The Lesser/Greater/True/Veritable/Little X of Y", "The Key of Y", "The Sworn Book of Y" and Latin titles ("Ars Ignis", "Liber Mortis", "Clavicula Lucis", Latin words by theme); 1600s title pages give "X of Y, Wherein Are Set Forth the Secrets of Z", "Being a Complete Account of", "Together With Observations on", "Translated From the Elvish", "From the Papers of ..."; plus "The Book of Y", "The Compleat X of Y" and "Y in Thirty Days". Long names no longer take a subtitle on top.
