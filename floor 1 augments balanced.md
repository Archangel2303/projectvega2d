# Floor 1 Augments - Balanced Proposal

> **Status:** Playtest proposal only. This file does not change the live
> augment data. Current values below are transcribed from
> `scripts/floor_one_data.gd`; recommended adjustments and new concepts are
> explicitly labeled.

## Purpose and scope

This is the balance-focused, path-complete candidate specification for the
Rotting Resort augment pool, alongside [the Floor 1 augment catalog](<./floor1 augments.md>).
It distinguishes the 17 existing records from 31 proposed additions and
provides a playtest plan. Historical concepts not selected for these paths
remain in the catalog and are not part of this candidate pool.

The goal is not to make every higher-rarity item numerically stronger. It is to
make the choices legible: an augment should provide a useful standalone tool,
signal a build direction, and become more valuable when it connects to that
direction. Common and Uncommon augments should naturally be replaced as later
specializations appear, not be deliberately made weak.

## Locked decisions and rules used here

| Decision | Floor 1 proposal |
|---|---|
| Rarity weights | Common 60%, Uncommon 30%, Rare 10%, Divine 0% |
| Intended Common horizon | Often replaced within 1-2 floors |
| Intended Uncommon horizon | Often replaced within 2-3 floors |
| Rare horizon | May be retained and built around |
| Divine availability | No Divine drops on Floor 1 |
| Rarity ability cap | Common exposes 1 regular ability; Uncommon 2; Rare 3 |
| Special abilities | Herculean/Overdrive abilities are exposed in addition to the regular-ability cap |
| Overdrive | Still gated by the game's Overdrive unlock and Focus cost; being visible does not make it immediately usable |
| HP-softcap interaction | Herculean eligibility uses effective Max HP after softcap; building toward Herculean competes with reaching Overdrive |
| Hacked | Confirmed as a setup mark; applying it alone does not deny actions, alter intent, or refund Focus |
| Overdrive scaling | Unlock at 60% softcap; bonus damage starts above unlock at +4 percentage points per softcap point, while misfire risk starts at each full +3 points above unlock |

Herculean and Overdrive intentionally compete for the same build budget.
Balancing for a Floor 1 run should make either route achievable with a
deliberate build; reaching both is a demanding late-floor achievement for the
few archetypes suited to it, not a requirement for a successful build.

Rarity should be rolled first, then an eligible augment selected from that
rarity. The 60/30/10 split is not the percentage of items in the catalog.
Keep at least one eligible item at each rarity in the base pool; retain the
existing fallback to another available rarity for excluded-name edge cases.
Within a rarity, selection should be uniform or use a separate, documented
weighting.

The ability cap is independent of rarity power. Keep each augment's regular
abilities listed below, but mark which are exposed under the cap. A capped
augment must still work when only its first regular ability is available:
Common entries must not hide an essential setup or the only payoff behind a
second regular move. Special moves remain additive, as specified above.

## Research findings and design translation

The following are observations from the cited sources, followed by
recommendations for this game. These are not claims that the three games use
identical systems or that their values should be copied.

### Final Fantasy VII - configuration as a source of identity

In a staff interview, director Yoshinori Kitase described the Materia system
as an early battle-system decision: Materia could be equipped on weapons and
armor, and battles would change with how players used it. The team also
described experimentation while adapting to new hardware.

**Application here:** Let augment combinations alter how the player approaches
combat, but give each item a useful first move on its own. The player should
not need a specific Rare drop before a build begins to make sense. A Hacked
setup, an HP-cost choice, or a Block-to-damage payoff can each be an early
signpost; later drops deepen, rather than unlock, that identity.

### Dark Souls - development context and readable risk

An interview with Hidetaka Miyazaki in *Dark Souls Design Works*, reproduced
in the linked transcription, describes rough map layout as a driver of area
construction and collaboration with artists to enrich the result. Miyazaki
also identified the Bed of Chaos as a design regret. This is evidence about
level-production priorities and an acknowledged miss, not a numerical combat
balance recipe or proof of a particular combat-tuning process.

A contemporaneous IGN review describes learning enemy patterns and weighing
the safety of a checkpoint against pushing into the unknown. That is a
reviewer's account of the player experience, not a developer statement.

**Application here:** Make enemy intent, target conditions, self-damage, and
status timing visible before the player commits. HP-for-Focus and low-HP
bonuses can create meaningful risk only when the cost and likely result are
understandable. Do not make a combat choice depend on hidden timing or
untelegraphed random punishment.

### Slay the Spire - measure balance, but preserve feel

Mega Crit's 2019 GDC session, *Slay the Spire: Metrics-Driven Design and
Balance*, is described as covering metrics-driven balancing, Early Access
iteration, community feedback, and maintaining game feel and difficulty.
The session itself was not accessible during this research; this proposal
relies on its public session description and does not attribute specific
metrics or numerical findings to the talk. The game's official store
description also emphasizes choosing cards for the current deck and their
interactions.

**Application here:** Track pick, use, replacement, and run-outcome data, but
do not tune from pick rate alone. A low pick rate may mean an item is niche,
or that the offered alternatives are better; a high pick rate may mean the
item is the only coherent option. Pair measurements with short playtest
interviews about clarity, agency, and whether the item's downside felt fair.

## Archetype direction

These are proposed gameplay groupings based on effects, not corrections to the
live `archetype` or `brand` fields. The current data labels nearly every item
as Meatbag and uses values such as `Riskrunner`, `Netrunner`, `Meatpurist`,
and `Chrome Titan` in the `brand` field. Those values are not reliable company
brands. Do not silently use them as brands or claim the source metadata has
been normalized.

| Archetype | Early-floor playstyles | Current support and gap |
|---|---|---|
| Meatbag | Grit/Max HP; low-HP brawler | Several implemented Uncommons/Rares and high-risk Commons; no low-risk pure-Meatbag Common |
| Netrunner | Hackmage; control/debuff | Hacked setup and status-control Commons exist, but their live source archetype fields are mislabeled |
| Chrome Titan | Burst; turtle/retaliation; Overdrive engine | One implemented Rare; proposed additions complete the other paths |
| Riskrunner (Meatbag + Netrunner) | HP-for-tempo; Hacked-target payoff | The implemented Signal Jammer is a partial signpost; Bloodwire Relay completes its Common entry |
| Chrome Titan x Meatbag (working label) | Armored risk; retaliation | Chrome Spine Stabilizer is implemented; Impact Graft and Titan's Last Resort complete the proposed path |
| Netrunner x Chrome Titan (working label) | Hack-to-Block; status conversion | Lattice Breach, Pulse Anchor Torso, and Neural Exo-Core complete the proposed path |

For the test patch, classify Rotburn Injector as **Meatbag** (damage-over-time
path); it does not apply Hacked or pay HP and therefore is not a Riskrunner
hybrid.

## Current implemented pool

The 17 live records currently divide into 7 Common, 6 Uncommon, and 4 Rare
augments. The following entries are grouped by their proposed mechanical
identity, then rarity. Live values are shown first; tuning notes are proposals.
No proposed adjustment below is applied to the game.

### Meatbag

#### Common

##### Jury-Rigged Exo-Arm

- **Slot:** Arm. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Scrap Bash** - 1 Focus, CD 1: deal 10 damage; deal 5 more if the target
  was below 50% HP before the action.
- **Welded Guard** - 1 Focus, CD 2: gain 12 Block and take 3 self-damage.
- **Exposed under the Common cap:** Scrap Bash. Welded Guard is the second
  regular ability and is hidden by the selected cap.
- **Test-patch tuning:** Reduce the passive from +10% to +5%. Keep the
  conditional +5 damage. The passive checks player HP; the execute checks
  target HP. Display both conditions distinctly.

##### Rusted Sidearm

- **Slot:** Arm. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Last Shot** - 1 Focus, CD 1: deal 10 damage, or 15 while the player is
  below 50% HP.
- **Desperate Reload** - 0 Focus, CD 3: take 5 self-damage to gain 1 Focus
  next turn.
- **Exposed under the Common cap:** Last Shot. Desperate Reload is hidden.
- **Test-patch tuning:** Remove the global +10% damage passive. Keep Last
  Shot's 15 damage below 50% player HP and Desperate Reload's HP-for-Focus
  choice as its Redline identity.

##### Jury-Rigged Exosleeve

- **Slot:** Torso. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Extra:** +5 Max HP.
- **Adrenal Surge** - 1 Focus, CD 3: gain +25% damage for 2 turns and take
  5 self-damage.
- **Patchwork Guard** - 0 Focus, CD 2: gain 8 Block.
- **Exposed under the Common cap:** Adrenal Surge. Patchwork Guard is hidden.
- **Test-patch tuning:** Adrenal Surge grants +20% damage for 2 turns and
  costs 5 HP; Patchwork Guard remains the second regular ability. Raise its
  Max HP bonus to +8.

##### Burnout Goggles

- **Slot:** Head. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Extra text:** +5% critical chance below 50% HP.
- **Clarity Under Fire** - 0 Focus, CD 3: below 50% HP, gain 1 Focus with a
  2-turn duration.
- **Bloodshot Glare** - 1 Focus, CD 2: deal 8 damage to all enemies and take
  4 self-damage.
- **Exposed under the Common cap:** Clarity Under Fire. Bloodshot Glare is
  hidden.
- **Test-patch tuning:** Clarity Under Fire grants 1 Focus once on activation
  when below 50% HP; it does not grant Focus on each turn. The +5% critical
  chance below 50% HP is a real passive in the test build. Keep Bloodshot
  Glare's HP cost visible.

#### Uncommon

##### Iron Will Plating

- **Slot:** Torso. **Current data tags:** `archetype: Meatbag`,
  `brand: Meatpurist` (an older synonym for Meatbag, not a confirmed company).
- **Extra:** +4 Max HP.
- **Grit Bash** - 1 Focus, CD 1: deal 7 damage and gain 4 Block.
- **Fortify** - 1 Focus, CD 2: gain 12 Block.
- **Unbreakable Stance (Herculean)** - 2 Focus, CD 4; requires +20% Max HP:
  gain 20 Block and remove all debuffs.
- **Exposed under the Uncommon cap:** Grit Bash and Fortify, plus the
  Herculean ability.
- **Test-patch tuning:** Set Max HP bonus to +12. The +20% Herculean check is
  based on effective Max HP after softcap. Unbreakable Stance removes
  removable debuffs only, never permanent encounter or boss-phase flags.

##### Pulse-Bound Gauntlet

- **Slot:** Arm. **Current data tags:** `archetype: Meatbag`,
  `brand: Meatpurist` (an older synonym for Meatbag, not a confirmed company).
- **Extra:** +3 Max HP.
- **Meat Hook** - 1 Focus, CD 1: deal 8 damage; heal 4 if the target was
  below 50% HP before the action.
- **Guard Breaker** - 1 Focus, CD 2: deal 10 damage, ignoring 50% of Block.
- **Crushing Resolve (Herculean)** - 2 Focus, CD 4; requires +20% Max HP:
  deal 15 damage and heal 10% Max HP.
- **Exposed under the Uncommon cap:** Meat Hook and Guard Breaker, plus the
  Herculean ability.
- **Test-patch tuning:** Set Max HP bonus to +10 and Crushing Resolve's heal
  to 8% Max HP. Keep Meat Hook and Guard Breaker as separate sustain and
  Block-piercing choices.

##### Juggernaut Greaves

- **Slot:** Legs. **Current data tags:** `archetype: Meatbag`,
  `brand: Meatpurist` (an older synonym for Meatbag, not a confirmed company).
- **Extra:** +3 Max HP.
- **Stomp** - 1 Focus, CD 1: deal 8 damage to all enemies.
- **Brace for Impact** - 0 Focus, CD 2: gain 8 Block.
- **March of Flesh (Herculean)** - 2 Focus, CD 5; requires +20% Max HP:
  deal 10 damage to all enemies and gain 10 Block.
- **Exposed under the Uncommon cap:** Stomp and Brace for Impact, plus the
  Herculean ability.
- **Test-patch tuning:** Set Stomp to CD 2 and Max HP bonus to +10. Keep
  Brace for Impact at 0 Focus, CD 2.

#### Rare

##### Rusted Runner Boots

- **Slot:** Legs. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Blood Rush** - 0 Focus, CD 3: take 8 self-damage to gain 2 Focus next
  turn.
- **Charge Kick** - 1 Focus, CD 1: deal 12 damage; below 50% player HP, gain
  5 Block.
- **Test-patch tuning:** Blood Rush grants 1 Focus next turn (not 2) for the
  8 HP payment. Keep the +10% low-HP passive and include it when measuring
  Charge Kick and the full Redline package.

##### Meat Crown Implant

- **Slot:** Head. **Current data tags:** `archetype: Meatbag`,
  `brand: Meatpurist` (an older synonym for Meatbag, not a confirmed company).
- **Extra:** +5 Max HP.
- **Battle Focus** - 0 Focus, CD 3: gain +25% damage for 2 turns.
- **Shout of Defiance** - 1 Focus, CD 3: gain 5 Block.
- **Titan's Roar (Herculean)** - 2 Focus, CD 5; requires +20% Max HP: gain
  20 Block, gain +25% damage for 2 turns, and remove all debuffs.
- **Test-patch tuning:** Set Shout of Defiance to 10 Block and Max HP bonus
  to +20. The +20% Herculean check uses effective Max HP after softcap. Keep
  Battle Focus and Titan's Roar on the same buff-stacking rule.

### Netrunner

#### Common

##### Reinforced Signal Mask

- **Slot:** Head. **Current data tags:** `archetype: Meatbag`,
  `brand: Netrunner` (legacy classification, not a confirmed company).
- **Pressure Scan** - 1 Focus, CD 2: apply Shellcracked for 2 turns to one
  enemy.
- **Quiet Mind** - 0 Focus, CD 3: apply Clarity and Waking Dream to self for
  2 turns and gain 1 immediate Focus.
- **Exposed under the Common cap:** Pressure Scan. Quiet Mind is hidden.
- **Test-patch tuning:** Shellcracked uses the design-bible rule: +12% damage
  taken per stack for 2 turns, soft cap after 8. Quiet Mind applies Clarity
  and Waking Dream for 2 turns and grants 1 Focus immediately. The cap exposes
  Pressure Scan; the ability-cap toggle is used to compare both moves.

##### Rusted Data Spike

- **Slot:** Arm. **Current data tags:** `archetype: Meatbag`,
  `brand: Netrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** +10% damage versus Hacked targets.
- **Data Puncture** - 1 Focus, CD 1: deal 8 damage and apply Hacked for
  1 turn.
- **Rust Reverb** - 1 Focus, CD 3: deal 10 damage, plus 5 against a Hacked
  target.
- **Exposed under the Common cap:** Data Puncture. Rust Reverb is hidden.
- **Test-patch tuning:** Change Data Puncture to deal 8 damage, plus 3 if its
  target was already Hacked before the hit, then apply Hacked for 2 turns.
  Reduce the passive from +10% to +5% damage versus Hacked. This gives the
  capped Common an immediate conditional payoff without requiring its hidden
  Rust Reverb.

#### Uncommon

##### Scrap Signal Router

- **Slot:** Torso. **Current data tags:** `archetype: Meatbag`,
  `brand: Netrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** At combat start, apply Hacked for 1 turn to a random
  enemy.
- **Router Surge** - 0 Focus, CD 4: apply Hacked to all enemies for 1 turn.
- **Echo Shield** - 1 Focus, CD 3: gain 12 Block, plus 6 if an enemy is
  Hacked.
- **Test-patch tuning:** Router Surge costs 1 Focus. It applies Hacked for
  1 turn to all enemies, including bosses, without suppressing their actions.
  Echo Shield's +6 Block requires at least one living Hacked enemy.

#### Rare

##### Blackout Harness

- **Slot:** Torso. **Current data tags:** `archetype: Meatbag`,
  `brand: Netrunner` (legacy classification, not a confirmed company).
- **Extra text:** Signal Blackout deals 10 bonus damage to enemies that are
  already Hacked.
- **Flash Overload** - 1 Focus, CD 3: deal 10 damage and apply Hacked for
  2 turns.
- **Feedback Barrier** - 1 Focus, CD 3: gain 15 Block; below 50% player HP,
  heal 5.
- **Signal Blackout (Overdrive)** - 2 Focus, CD 5: deal 20 damage to all
  enemies, plus 10 to each enemy already Hacked; then apply Hacked to all for
  2 turns.
- **Test-patch tuning:** Resolve damage and the already-Hacked check before
  applying new Hacked. Preserve this order in the tooltip and test both
  single-target and multi-enemy encounters.

### Riskrunner (Meatbag + Netrunner)

#### Common

##### Jury-Rigged Signal Jammer

- **Slot:** Head. **Current data tags:** `archetype: Meatbag`,
  `brand: Netrunner` (legacy classification, not a confirmed company).
- **Extra/passive:** The first Hacked application each combat grants 5 Block.
- **Pulse Scramble** - 1 Focus, CD 2: deal 8 damage and apply Hacked for
  2 turns.
- **Manual Override** - 0 Focus, CD 3: take 5 self-damage to gain 1 Focus
  next turn.
- **Exposed under the Common cap:** Pulse Scramble. Manual Override is
  hidden.
- **Test-patch tuning:** Keep Pulse Scramble and the first-Hack Block passive.
  Manual Override pays 5 HP on activation and grants 1 Focus next turn; it is
  visible only when the ability cap is disabled. Bloodwire Relay is the
  standalone Riskrunner Common under the capped test.

#### Rare

No Riskrunner Rare is currently implemented. Blackout Harness is a Netrunner
Rare with a conditional low-HP heal, not a confirmed HP-risk/Hack hybrid.

### Chrome Titan

#### Rare

##### Reclaimer's Lattice Core

- **Slot:** Core. **Current data tags:** `archetype: Chrome Titan`,
  `brand: Chrome Titan` (legacy classification, not a confirmed company).
- **Softcap:** 8%.
- **Lattice Shell** - 1 Focus, CD 3: apply Lattice Shell to self for
  3 turns.
- **Cinder Mark** - 1 Focus, CD 3: apply Scorched to one enemy for 3 turns.
- **Spore Cataclysm (Overdrive)** - 2 Focus, CD 5: deal 16 damage to all
  enemies and apply Scorched to all for 3 turns.
- **Test-patch tuning:** Use Lattice Shell and Scorched as defined in the
  design-bible status catalog. Retain current base damage; log total damage
  over time and mitigation before any further changes.

### Chrome Titan x Meatbag (working label)

#### Uncommon

##### Chrome Spine Stabilizer

- **Slot:** Torso. **Current data tags:** `archetype: Meatbag`,
  `brand: Chrome Titan` (legacy classification, not a confirmed company).
- **Extra/passive:** Start combat with Block based on equipped Chrome
  augments; the current effect uses 5 Block per counted augment.
- **Reflex Clamp** - 1 Focus, CD 3: gain 15 Block, with a high-HP bonus of
  10 Block. The high-HP threshold is not specified in the live ability data.
- **Adrenal Surge** - 0 Focus, CD 4: heal 10% of missing HP and gain +15%
  damage for 2 turns.
- **Test-patch tuning:** High HP means at least 75% of current Max HP.
  Combat-start Block counts equipped Chrome Titan augments including this
  augment, once each, capped at 15 Block. Retain the Adrenal Surge values.

### Meatbag - damage over time

#### Uncommon

##### Rotburn Injector

- **Slot:** Arm. **Current data tags:** `archetype: Meatbag`,
  `brand: Riskrunner` (legacy classification, not a confirmed company).
- **Fleshrot Jab** - 1 Focus, CD 1: deal 8 damage and apply Fleshrot for
  3 turns to one enemy.
- **Rustburn Jet** - 2 Focus, CD 4: apply Rustburn to all enemies for
  3 turns.
- **Proposal:** Keep the single-target-versus-AoE choice. Use the status
  catalog's three-turn duration, stack limits, and per-turn damage; measure
  total expected DoT damage in multi-enemy encounters before tuning.

### Live-record values for the first test pass

These are recommended changes to the 17 existing records, not changes already
made to `floor_one_data.gd`. Softcap raises deliberately create a late-Floor-1
Overdrive route. The four Max HP values below create a separate, attainable
Herculean route after softcap; neither route is assumed in every run.

| Existing augment | Proposed softcap | Proposed Max HP bonus | Proposed adjustment |
|---|---:|---:|---|
| Jury-Rigged Exo-Arm | 5% | — | Retain current values for first pass |
| Rusted Sidearm | 4% | — | Retain current values for first pass |
| Jury-Rigged Exosleeve | 4% | +8 | Raise from +5 Max HP |
| Burnout Goggles | 5% | — | Retain current values for first pass |
| Jury-Rigged Signal Jammer | 5% | — | Retain current values; its HP-cost move remains hidden under the Common cap |
| Reinforced Signal Mask | 4% | — | Retain current values |
| Rusted Data Spike | 5% | — | Retain current values |
| Iron Will Plating | 4% | +12 | Raise from +4 Max HP |
| Pulse-Bound Gauntlet | 5% | +10 | Raise from +3 Max HP |
| Juggernaut Greaves | 5% | +10 | Raise from +3 Max HP |
| Scrap Signal Router | 6% | — | Retain current values |
| Chrome Spine Stabilizer | 5% | — | Retain current values |
| Rotburn Injector | 6% | — | Retain current values |
| Rusted Runner Boots | 7% | — | Retain current values |
| Meat Crown Implant | 5% | +20 | Raise from +5 Max HP |
| Blackout Harness | 7% | — | Raise from 6% softcap |
| Reclaimer's Lattice Core | 8% | — | Retain current values |

With a base Max HP of 100, a legal four-slot Grit setup of Meat Crown,
Iron Will, Pulse-Bound, and Juggernaut grants +52 Max HP at 19% softcap:
effective Max HP is 123, meeting the +20% Herculean requirement. At higher
softcap, it can fall below the threshold; this is intentional competition
between the two build goals.

For the Overdrive route, the target is to reach 60% softcap by the final Floor
1 reward with a deliberately high-softcap loadout, not by equipping arbitrary
items. Use Common 3-8%, Uncommon 5-7%, and Rare 7-10% as the target bands for
the new records below; the item-level specifications set the exact value.
Validate this against the real reward count and legal slot layout before
locking the numbers. At 60% the unlock has no bonus damage or misfire; further
softcap points add damage and then misfire according to the agreed rule.

A legal example test build reaches 63% in nine equipped slots: Neural Impact
Driver (Head, 8), Blackout Harness (Torso, 7), High-Pressure Striker and Flux
Gauntlet (arms, 6 each), Kinetic Feedback Actuators and Hyperlink Boots
(legs, 9 and 8), Reclaimer's Lattice Core (Core, 8), Basic Drone Hub (Extra,
5), and Scrap Signal Router (Extra, 6). It has +12% Overdrive damage and 7%
misfire risk, with reduced effective Max HP; it is a late-floor/high-risk
benchmark, not a recommended general-purpose loadout.

## Proposed additions for the Floor 1 test pool (not live loot)

The current implemented pool has no low-risk pure-Meatbag Common and only one
implemented Chrome Titan. It already has two functionally Netrunner Commons,
but their live source archetype fields need correction. The concepts below
and the path-completion specifications below form the recommended complete
Floor 1 candidate pool for the next testing patch. They remain proposals, not
live data. The additions fill each primary and hybrid path without importing
every historical draft from the catalog. Keep same-name variants and
unselected concepts in [the original pool document](<./floor1 augments.md>);
do not add duplicate names or treat an archived concept as an eligible drop.

### Meatbag Common - new concept

##### Field-Stitched Harness

- **Slot:** Torso. **Rarity:** Common. **Archetype:** Meatbag.
- **Softcap:** 3%.
- **Extra:** +3 Max HP.
- **Brace** - 0 Focus, CD 2: gain 8 Block.
- **Ability-cap behavior:** Brace is the sole regular ability.
- **Why test it:** It provides a clean Grit/Max HP option without requiring
  self-damage, a status glossary, or a combo. The +3 Max HP and modest Block
  should make it a useful bridge, not a run-long default.

### Netrunner Common - existing design-only concept, revised for the cap

##### Neural Spikejack

- **Slot:** Head. **Proposed rarity:** Common; original rarity was unspecified.
- **Softcap:** 5%.
- **Mind Jab** - 1 Focus, CD 0: deal 8 damage and apply Hacked for 1 turn.
- **Ping Sweep** - 1 Focus, CD 2: reduce one player-selected, non-Overdrive
Hack cooldown by 1.
- **Brainstorm Surge (Overdrive)** - 3 Focus, CD 5: deal 20 damage split
  evenly among living enemies (remainder to the lowest-index living enemies)
  and gain 1 Focus if at least one enemy was hit.
- **Ability-cap behavior:** Mind Jab is the sole regular ability; the
  Overdrive remains additive and subject to the global unlock.
- **Why test it:** It gives the Netrunner a standalone setup action and a
  cooldown-tempo option. Its Overdrive reward is capped at 1 Focus per use.

### Chrome Titan Commons - existing design-only concepts

##### Neural Impact Driver (Burst)

- **Slot:** Head. **Proposed rarity:** Common.
- **Softcap:** 8%.
- **Power Jab** - 1 Focus, CD 0: deal 7 damage, plus 4 if the target is below
  50% HP.
- **Adrenal Surge** - 1 Focus, CD 3: increase the next attack's damage by 20%.
- **Extra:** first attack each turn deals +1 damage.
- **Critical Repeater (Overdrive)** - 2 Focus, CD 6: deal 18 damage to one
  enemy; on a critical hit, apply 1 Shellcracked for 2 turns.
- **Ability-cap behavior:** Power Jab is the Common regular ability;
  Critical Repeater is additive but globally gated.
- **Why test it:** It teaches a compact burst/execute loop. The passive and
  attack buff are deliberately smaller than the original draft; the execute
  bonus is the primary identity.

##### Impact Echo Helm (Turtle)

- **Slot:** Head. **Proposed rarity:** Common.
- **Softcap:** 8%.
- **Guard Up** - 1 Focus, CD 0: gain 10 Block.
- **Sensor Ping** - 1 Focus, CD 3: increase Block effectiveness by 25% for
  2 turns.
- **Extra:** gain 2 Block on the first defensive ability each turn.
- **Shockwave Wall (Overdrive)** - 3 Focus, CD 6: gain 25 Block and deal
  10 damage to all enemies.
- **Ability-cap behavior:** Guard Up is the Common regular ability;
  Shockwave Wall is additive but globally gated.
- **Why test it:** It offers a clear defense-first alternative to the Burst
  Common. Sensor Ping increases Block from the next defensive ability by 25%,
  rounded down; it does not amplify passive or consumable Block.

The additional Overdrive Engine path pieces are specified below with bounded
cooldown and Focus effects. Test them as a path, but measure actions and Focus
generated as well as damage; do not interpret an engine's extra actions as
free raw power.

## Expanded conceptual paths

The original catalog contains a wider set of concepts than the first
playtest shortlist above. This section gives those concepts a clearer job in
the build: early pieces should be useful alone, middle pieces should create a
choice or reward a sequence, and Rare pieces may turn that sequence into a
run-defining plan. These are design proposals, not extra live drops.

### Path rules

- Each augment belongs to one main archetype or one explicitly named hybrid.
  A brand is not an archetype tag.
- Each path has an entry point and at least one payoff, but no path requires
  finding every listed item to function.
- A Common's single exposed regular ability must independently show the
  augment's purpose. Do not make a Common's one visible action just the setup
  for its hidden second action.
- Uncommon augments may expose two regular abilities; make those moves
  complementary choices, not a mandatory two-action combo that fails if one
  is unavailable.
- Rare augments may expose three regular abilities. Herculean/Overdrive moves
  remain additional and clearly marked; Overdrive remains subject to its
  global unlock and Focus cost.
- Every selected addition has a proposed rarity and exact entry below.
  Unselected and unweighted historical concepts stay outside this candidate
  pool.
- Keep each concept's drawback legible and avoid effects that refund more
  Focus than they cost, repeatedly trigger themselves, or deny a boss's
  entire turn by default.

### Primary archetype paths

#### Meatbag

| Path | Common entry | Uncommon development | Rare payoff | Choice that defines it |
|---|---|---|---|---|
| Grit / Max HP | Field-Stitched Harness (Common) | Iron Will Plating or Pulse-Bound Gauntlet (live) | Meat Crown Implant (live) | Take stable Max HP and Block now to qualify for Herculean payoffs later, or spend Focus on immediate damage/sustain |
| Redline / low-HP fighting | Jury-Rigged Exo-Arm or Rusted Sidearm (test-tagged Meatbag) | Jury-Rigged Exosleeve | Rusted Runner Boots | Accept visible HP costs and low-HP conditions for tempo; decide when to stop pushing the threshold |
| Field alchemy / sabotage | Scrap Goggles (Common) | Gadgeteer's Gloves or Satchel of Tricks (Uncommon) | Bomb-Runner Boots (Rare) | Spend a scarce consumable for a strong turn, or save it for a later threat |

**Grit / Max HP:** Field-Stitched Harness is deliberately simple: one
standalone Brace action and a small Max HP benefit. Iron Will offers a reliable
defensive move plus Grit Bash, while Pulse-Bound trades some of that stability
for target-conditioned healing and Block-piercing damage. Meat Crown is the
longer-term payoff, not a requirement for the path to work. Herculean eligibility
must use the same clearly displayed Max HP threshold on every item.

**Redline:** The test patch tags these existing low-HP items as Meatbag; set
their brand to `Unassigned` rather than inferring a company from legacy
metadata. The play pattern is: make a controlled HP payment, gain an
immediate or next-turn benefit, then use an execute/defense bonus below a
known threshold. Never require critical HP for an item to be usable, and show
the post-cost HP before confirming.

**Field alchemy:** Give Scrap Goggles the Common's single consumable-focused
action; its second regular move must not be required for that role. The
Uncommon choice should be between improving the next chosen item (Satchel) and
generating or converting a consumable (Gloves), not a random item loss.
Bomb-Runner is the Rare build-around: it amplifies a chosen direct-damage item
or pairs EMP with an already-Hacked target. Its once-per-combat repeat applies
only to the first direct damage instance and never repeats utility effects.
The player chooses which item is spent.

#### Netrunner

| Path | Common entry | Uncommon development | Rare payoff | Choice that defines it |
|---|---|---|---|---|
| Hackmage / exploitation | Neural Spikejack concept | Surge Torso Rig concept | Hyperlink Boots concept | Apply Hacked now for a later damage, Focus, or cooldown payoff |
| Drone operator / support | Basic Drone Hub (concept) | Auxiliary Arm Array (concept) | Reinforced Pilot Legs (concept) | Spend a turn/Focus establishing a persistent ally, or use Focus to repair/command it |
| Control / counter-hacking | Static Interference Band (concept) | Interference Arm (concept) | Pulse Dampener Boots (concept) | Suppress or redirect a forecast action instead of maximizing direct damage |

**Hackmage:** Mind Jab is a complete Common action: modest damage plus Hacked,
not a free Focus engine. At Uncommon, Feedback Burn and Phase Cutter
distinguish costly setup from a Hacked-target follow-up. Hyperlink Boots is a
Rare cooldown tool; Quick Inject cannot target itself and Overclock resets
only a bounded set of non-Overdrive abilities.

**Drone operator:** The drone is persistent value, so the test patch limits
the player to two active drones, one automatic action per drone each turn, and
visible duration/HP. Basic Drone Hub is useful by deploying one drone without
Ping Command. Auxiliary Arm Array offers a choice between deploying a shield
drone and reinforcing an existing drone. Reinforced Pilot Legs adds a bounded
damage payoff by consuming active drones; it does not respawn them.

**Control:** Static Interference applies a one-attack damage reduction and
Hacked; it does not suppress enemy turns. Interference Arm can Stun one
normal enemy's next attack, with a 25% damage reduction instead against a
boss. Pulse Dampener redirects one eligible single-target attack to another
living enemy. Boss phases and all-target attacks cannot be canceled or
redirected.

#### Chrome Titan

| Path | Common entry | Uncommon development | Rare payoff | Choice that defines it |
|---|---|---|---|---|
| Burst / execute | Neural Impact Driver (concept) | High-Pressure Striker (concept) | Momentum Stabilizers (concept) | Spend Focus to create one attack window, then choose which target to finish |
| Turtle / retaliation | Impact Echo Helm (concept) | Counterweight Gauntlets (concept) | Reflective Stabilizers (concept) | Bank Block for safety, or convert a limited portion into damage |
| Overdrive engine | Synapse Booster (concept) | Flux Gauntlet (concept) | Kinetic Feedback Actuators (concept) | Spend a turn/HP to accelerate a later Overdrive without creating an infinite loop |

**Burst:** Power Jab is the Common's sole regular ability under the cap, with
the execute bonus as its defining feature; the first-attack passive is +1
damage. Adrenal Surge is +20% for one attack and costs Focus. High-Pressure
Striker adds a sequencing choice between the attack and its defensive damage
buff. Momentum Stabilizers provides a bounded execute and a once-per-turn kill
refund, not a double-next-attack effect.

**Turtle:** Guard Up is a standalone Block action. Counterweight chooses
between a small parry now and conditional Block after taking damage.
Reflective Stabilizers converts a capped amount of Block accumulated earlier
in the turn into damage; its Overdrive excludes its own Block from the
calculation.

**Overdrive engine:** Synapse Booster offers a selected cooldown reduction,
not a free action. Flux Gauntlet trades Focus for a one-use Overdrive bonus.
Kinetic Feedback Actuators excludes itself and all Overdrives from its
cooldown effects, with at most one Focus refund per turn. Any Overdrive damage
bonus expires at combat end and cannot be banked across fights.

### Hybrid archetypes

Hybrid augments connect two parent mechanics through an active conversion,
timing window, or choice. Merely adding HP and Hack damage to one item does
not create a hybrid. The three Common signposts below have proposed rarity,
slot, and softcap values for the test pool; the two hybrid family names remain
working labels.

#### Riskrunner (Meatbag + Netrunner): Bloodwire Relay

- **Proposed rarity/slot:** Common, Torso; 4% softcap.
- **Sanguine Handshake** - 1 Focus, CD 2: take 3 HP, deal 6 damage to one
  enemy, and apply Hacked for 2 turns. If the target was already Hacked before
  this action, refund 1 Focus. The refund can occur only once for this action.
- **Common-cap behavior:** This is the sole regular ability; both the HP risk
  and Hack payoff are present without needing a hidden second move.
- **Path:** Bloodwire Relay -> EMP Slug Launcher (proposed Uncommon) ->
  Scrapper's Uplink Coil (proposed Rare).
- **Decision:** Pay HP to create a Hacked window now, or preserve HP and use
  the target's existing Hacked state for a bounded Focus refund. The player
  must not receive the refund from the Hacked application this action just
  created.
- **Why it is a hybrid:** HP is the cost that powers access to the Hack
  sequence; Hacked status is the condition that returns tempo or sustain.
  This is distinct from pure Meatbag low-HP bonuses and pure Netrunner Hack
  damage.

Keep Jury-Rigged Signal Jammer and Blackout Harness as separately classified
live items until their metadata and abilities are explicitly reviewed.
Signal Jammer's HP-cost move is hidden by the Common cap, and Blackout Harness
does not currently have an HP-cost or Max HP interaction; neither alone
demonstrates the full Riskrunner loop in capped play.

#### Chrome Titan x Meatbag (working label): Impact Graft

- **Proposed rarity/slot:** Common, Arm; 5% softcap.
- **Heat-Sink Counter** - 1 Focus, CD 2: gain 8 Block, then choose whether to
  convert up to 4 Block held after the gain (including this move's Block) into
  the same amount of damage to one enemy. The conversion is optional.
- **Common-cap behavior:** Sole regular ability. It offers both a safe
  defensive result and a player-chosen way to cash some of it in.
- **Path:** Impact Graft -> Chrome Spine Stabilizer or Cable-Jack Leg Servos
  (Uncommon) -> Titan's Last Resort or Scavenged Control Harness (Rare).
- **Decision:** Preserve Block to survive the forecast attack, or spend a
  capped amount for immediate damage. Later pieces can add controlled HP
  payments, but should not force the player to cash out.
- **Why it is a hybrid:** Chrome Titan's Block/mitigation becomes fuel for a
  Meatbag-style direct physical payoff; neither side is only a passive stat.

This hybrid is not Riskrunner. Keep its final name unresolved until the
project chooses one. Keep the existing Jury-Rigged Exo-Arm as the Meatbag
Redline item; do not add the duplicate draft from the original catalog.

#### Netrunner x Chrome Titan (working label): Lattice Breach

- **Proposed rarity/slot:** Common, Core; 5% softcap.
- **Breach Pulse** - 1 Focus, CD 2: deal 6 damage and apply Hacked for
  2 turns. If the target was already Hacked, choose one: gain 5 Block, or
  reduce one other non-Overdrive ability cooldown by 1. Consume Hacked either
  way. The cooldown reduction cannot target this ability or reduce a cooldown
  below zero.
- **Common-cap behavior:** Sole regular ability. A normal target receives a
  reliable Hack; a prepared target gives a choice between defense and faster
  ability access.
- **Path:** Lattice Breach -> Data-Stabilizer Legs or Pulse Anchor Torso
  (Uncommon) -> Hyper-Conductive Arm or Neural Exo-Core (Rare).
- **Decision:** Keep Hacked for another equipped augment's payoff, or consume it to
  protect the player or accelerate a different ability.
- **Why it is a hybrid:** Hack is the setup and a finite resource; Chrome
  Block/cooldown is the payoff. The player cannot consume the same status
  repeatedly for unbounded engine value.

The three hybrid Commons are distinct signposts for three different hybrid
paths; include one of each in the complete candidate pool. They are not
alternatives for the same archetype.

### Remaining path-completion specifications

The following concepts complete the selected Floor 1 paths. These
specifications supersede the shorter, unweighted concept notes in the
original catalog. They are additions to the proposed test pool, not separate
duplicate entries. All named effects below use these test rules:

- **Hacked** is a mark, not action denial. It lasts for the stated duration
  and enables effects that explicitly check for Hacked. Applying it does not
  change enemy intent, prevent an enemy action, or refund Focus by itself.
- Status durations decrease at the start of the affected combatant's turn.
  A newly applied status does not lose a duration tick at the target's next
  turn start; its first tick occurs at the following start, so Hacked for
  1 turn remains active through the target's next action. Effects that check
  “already Hacked” check before applying or consuming the mark.
- A **Stun** from Lock Command cancels one normal enemy's next attack only.
  Bosses instead have their next attack reduced by 25%; scripted phase actions
  cannot be canceled. Other status/control abilities do not cancel actions.
- HP costs are previewed before confirmation and cannot reduce the player
  below 1 HP. Percentage HP costs round up. Self-damage bonuses trigger only
  from explicit HP-cost abilities, not enemy or status damage.
- “Next attack” or “next Hack” bonuses affect the next eligible action once,
  then expire at end of the player's following turn if unused. Equal-type
  damage buffs do not stack; the stronger value applies and duration refreshes.
- Cooldown reductions target one named or player-selected ability, exclude
  the ability causing the reduction and all Overdrives, and cannot reduce a
  cooldown below zero. Cooldowns tick at the start of the player's turn.
- The drone system has a maximum of two active drones across all augments.
  Each drone has 12 HP, lasts through three eligible player-turn ends, and makes at most one
  automatic attack per turn for its listed damage against the selected living
  enemy (or the living enemy with the lowest HP if that target is gone).
  Drone damage occurs at player turn end, before enemy actions. Single-target
  enemy attacks cannot target drones; an AoE enemy attack damages each active
  drone for half the damage dealt to the player, rounded down. A
  player-commanded attack is a separate action and must cost Focus as listed.
  A deployment ability is unavailable with no Focus or cooldown cost if the
  drone cap is full, except Drone Fusion, which replaces two active drones.
  A drone removed at 0 HP immediately stops acting. Shield Drone is
  support-only and has no automatic damage attack. An Overdrive's immediate
  drone attack counts as that drone's automatic attack for the current turn.
- Consumable modifiers apply only to the listed effect category. They never
  duplicate healing, Focus, cooldown resets, summons, persistent effects,
  rewards, or another consumable. When a consumable is consumed, the modified
  effect and its target are previewed. A “damage consumable” has a direct
  damage effect; bonuses apply only to its first direct damage instance and
  never multiply across an AoE, target count, or DoT tick. An augment that
  requires a single-target consumable cannot modify an AoE item.
- These values assume Herculean requires effective Max HP at least 120% of
  base Max HP after softcap, a 60% Overdrive
  unlock, +4% Overdrive damage per softcap point above 60%, and +7% misfire
  chance per full 3 points above 60%. Overdrive moves remain additional to
  the rarity ability cap.

#### Meatbag - field alchemy / tech sabotage

##### Scrap Goggles

- **Slot / rarity / softcap:** Head / Common / 4%.
- **Spot Weakness** - 0 Focus, CD 3: the next damage consumable this combat
  ignores up to 10 enemy Block. If no damage consumable is used by the end of
  the next player turn, the bonus expires.
- **Jury-Rig EMP** - 1 Focus, CD 2: deal 6 damage and apply Hacked for 2 turns.
- **Extra:** +1 consumable inventory capacity.
- **Common cap:** Spot Weakness is exposed. It is a useful, self-contained
  item setup; the passive capacity is not needed to make it function.
- **Spot Weakness scope:** Applies only to the next single-target damage
  consumable and ignores up to 10 Block on that target.

##### Gadgeteer's Gloves

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Tinker** - 1 Focus, CD 3: create one Scrap Charge, up to a maximum of one
  held. Scrap Charge is a consumable: choose one enemy to take 8 damage, or
  gain 8 Block. It does not roll from the full consumable pool.
- **Throwing Charge** - 1 Focus, CD 1: deal 8 damage to one enemy; optionally
  consume one chosen damage consumable to add 6 damage to that same target.
- **Extra:** damage consumables deal +10% damage, rounded down, once per use.
- **Uncommon cap:** Both actions are exposed. Item choice is explicit; no
  random inventory consumption.

##### Satchel of Tricks

- **Slot / rarity / softcap:** Torso / Uncommon / 5%.
- **Quick Mix** - 1 Focus, CD 3: choose one damage consumable; its next use
  deals +8 damage to its chosen target. The bonus expires at combat end.
- **Metal Scrambler** - 1 Focus, CD 2: one Hacked enemy takes 8 damage from
  the next damage consumable used against it this turn.
- **Extra:** entering an Elite encounter grants one Common consumable chosen
  from the available Common pool; once per run.
- **Uncommon cap:** Both actions are exposed. The Elite reward is capped at
  one Common consumable and never creates a Rare item.

##### Bomb-Runner Boots

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Alchemical Dash** - 1 Focus, CD 3: consume one chosen damage consumable
  and gain +15% damage for 2 turns.
- **EMP Pulse** - 1 Focus, CD 3: apply Hacked for 2 turns to all enemies;
  enemies already Hacked before resolution take 8 damage.
- **Munitions Calibration** - 1 Focus, CD 3: choose a damage consumable; its
  next use deals +10 damage, once.
- **Extra:** The first eligible damage consumable each combat repeats its
  direct damage once at 50% strength against the same target. It does not
  repeat any other effects.
- **Rare cap:** All three regular abilities are exposed. The repeat is
  damage-only and cannot duplicate consumable utility or status effects.

#### Chrome Titan - Burst / Turtle / Overdrive Engine

##### High-Pressure Striker (Burst)

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Hydraulic Uppercut** - 2 Focus, CD 1: deal 14 damage. If the target was
  below 50% HP before the hit, gain 1 Focus once.
- **Vent Steam** - 1 Focus, CD 3: gain 10 Block and +10% damage through the
  end of the next player turn.
- **Extra:** +1 damage per earlier attack used this turn, capped at +3;
  this ability does not count itself.
- **Uncommon cap:** Both regular actions are exposed; the conditional Focus
  gain occurs once per use, never once per damage effect.
- **Seismic Breaker (Overdrive)** - 3 Focus, CD 6: deal 24 damage. The
  target's next attack deals 25% less damage; bosses receive the same damage
  reduction, not a lost action.

##### Counterweight Gauntlets (Turtle)

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Parry Strike** - 1 Focus, CD 1: deal 6 damage, gain 6 Block, and reduce
  the next attack against the player this turn by 50%.
- **Reactive Vault** - 1 Focus, CD 3: gain 8 Block; gain 6 more if the player
  has taken attack damage earlier this turn.
- **Extra:** None.
- **Uncommon cap:** Both choices are exposed. Parry reduces one enemy action,
  not each hit in a multi-hit action.
- **Titan Rush (Overdrive)** - 3 Focus, CD 7: deal 30 damage split evenly
  among living enemies (remainder to the lowest-index living enemies). Gain
  8 Block for each enemy defeated, capped at 16 Block.

##### Momentum Stabilizers (Burst)

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Kinetic Primer** - 1 Focus, CD 2: gain +15% damage for the next attack.
- **Follow-Through** - 1 Focus, CD 2: deal 8 damage; if another attack hit
  this turn, deal 4 additional damage.
- **Execution Window** - 2 Focus, CD 4: deal 16 damage, plus 6 if the target
  is below 50% HP before resolution.
- **Extra:** Once per activation, defeating an enemy with an attack refunds
  1 Focus. This cannot trigger more than once per turn.
- **Rare cap:** Three regular abilities are exposed; Overdrive is separate.
- **Momentum Break (Overdrive)** - 3 Focus, CD 7: deal 22 damage to one enemy
  and grant the next attack +25% damage. The bonus applies once.

##### Reflective Stabilizers (Turtle)

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Chrome Brace** - 1 Focus, CD 1: gain 12 Block, plus 6 if any Block was
  gained earlier this turn.
- **Repositioning Slam** - 1 Focus, CD 2: deal 10 damage and gain 4 Block.
- **Retribution Guard** - 2 Focus, CD 4: gain 18 Block; store 25% of Block
  gained earlier this turn as retaliation damage, capped at 12.
- **Extra:** The first time each turn the player hits an enemy, gain 3 Block.
- **Rare cap:** Three regular abilities are exposed.
- **Retribution Drive (Overdrive)** - 3 Focus, CD 8: gain 20 Block and deal
  damage equal to 50% of Block gained earlier this turn (maximum 20 damage).
  This move's own Block is not counted.

##### Synapse Booster (Overdrive Engine)

- **Slot / rarity / softcap:** Head / Common / 5%.
- **Reboot Protocol** - 1 Focus, CD 3: reduce one other regular ability's
  cooldown by 1; the player chooses the ability.
- **Charge Surge** - 1 Focus, CD 3: gain 1 Focus immediately.
- **Extra:** The first Overdrive used each combat reduces one other regular
  ability's cooldown by 1.
- **Common cap:** Reboot Protocol is exposed; Charge Surge remains hidden by
  the cap.
- **System Recalibration (Overdrive)** - 2 Focus, CD 6: reduce up to two
  other regular ability cooldowns by 1 each and gain 1 Focus. No Overdrive
  cooldown is changed.

##### Flux Gauntlet (Overdrive Engine)

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Flux Charge** - 1 Focus, CD 2: the next Overdrive used this combat deals
  +15% damage. Expires at combat end.
- **Thermal Brace** - 1 Focus, CD 3: gain 10 Block; if an Overdrive was used
  earlier this combat, gain 4 additional Block.
- **Extra:** None.
- **Uncommon cap:** Both regular actions are exposed. Flux Charge affects one
  Overdrive once and cannot be banked across combats.
- **Flux Discharge (Overdrive)** - 3 Focus, CD 6: deal 16 damage to one enemy
  and gain 10 Block. Does not reduce cooldowns or refund Focus.

##### Kinetic Feedback Actuators (Overdrive Engine)

- **Slot / rarity / softcap:** Legs / Rare / 9%.
- **Drive Link** - 1 Focus, CD 3: reduce one other regular ability cooldown
  by 1 and gain 1 Focus.
- **Power Stomp** - 2 Focus, CD 2: deal 15 damage; reduce the next Overdrive
  used this combat's cooldown by 1 (once).
- **Feedback Pulse** - 1 Focus, CD 3: gain 8 Block; if an Overdrive was used
  this turn, gain 1 Focus once.
- **Extra:** Overdrive use grants 1 Focus, at most once per player turn.
- **Rare cap:** Three regular abilities are exposed.
- **Overdrive Cascade** - 3 Focus, CD 7: deal 20 damage to all enemies and
  reduce one other regular ability cooldown by 1. Cannot target itself or
  affect another Overdrive.

#### Netrunner - Hackmage / Drone Support / Control

##### Surge Torso Rig (Hackmage)

- **Slot / rarity / softcap:** Torso / Uncommon / 6%.
- **Feedback Burn** - 2 Focus, CD 2: deal 12 damage, apply Hacked for 2 turns,
  and pay 4 HP.
- **Phase Cutter** - 1 Focus, CD 1: deal 6 damage, plus 4 if the target was
  Hacked before the hit.
- **Extra:** Deal +10% damage against Hacked targets, once per damage action.
- **Uncommon cap:** Both regular moves are exposed.
- **Chain Pulse (Overdrive)** - 3 Focus, CD 4: deal 4 damage to the selected
  Hacked enemy five times. Stops if it is defeated; unused hits are lost.

##### Hyperlink Boots (Hackmage)

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Quick Inject** - 0 Focus, CD 2: reduce one other regular ability cooldown
  by 1.
- **Arc Jolt** - 2 Focus, CD 2: deal 8 damage to all enemies; Hacked enemies
  take 4 additional damage.
- **Signal Tap** - 1 Focus, CD 3: apply Hacked for 2 turns to one enemy and
  gain 1 Focus if it was already Hacked before resolution.
- **Extra:** The first Hack used each combat refunds 1 Focus, once.
- **Rare cap:** Three regular abilities are exposed.
- **Overclock (Overdrive)** - 0 Focus, CD 6: reset up to two other regular
  ability cooldowns and grant +25% damage to the next Hack this turn. No
  Overdrive cooldown is reset.

##### Basic Drone Hub (Drone Support)

- **Slot / rarity / softcap:** Torso / Common / 5%.
- **Deploy Gun Drone** - 2 Focus, CD 3: deploy one damage drone with 5 attack
  damage for three player turns.
- **Ping Command** - 1 Focus, CD 2: each active damage drone makes one
  commanded attack for half its normal damage; support-only drones do not
  attack.
- **Extra:** Drone capacity is two across all equipped augments.
- **Common cap:** Deploy Gun Drone is exposed and works without another
  drone augment.
- **Drone Swarm (Overdrive)** - 3 Focus, CD 5: deploy drones until capacity
  is reached; each newly deployed drone attacks once immediately.

##### Auxiliary Arm Array (Drone Support)

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Deploy Shield Drone** - 2 Focus, CD 3: deploy a Shield Drone for three
  player turns; it grants 5 Block at the start of each player turn.
- **Static Reinforce** - 1 Focus, CD 2: restore up to 5 HP to one drone
  (maximum 12 HP) and grant
  it +2 attack damage for its next automatic attack.
- **Extra:** The first automatic drone attack each turn grants 1 Block.
- **Uncommon cap:** Both regular abilities are exposed. The global two-drone
  cap still applies.
- **Drone Fusion (Overdrive)** - 4 Focus, CD 5: if two drones are active,
  remove both and deploy one Fusion Drone for three turns with 10 attack
  damage; otherwise deploy one at 10 damage if a slot is free. No third drone
  is created.

##### Reinforced Pilot Legs (Drone Support)

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Drone Recall** - 0 Focus, CD 1: restore up to 5 HP to one drone
  (maximum 12 HP).
- **Support Field** - 2 Focus, CD 3: active drones gain +2 attack damage and
  grant +2 Block per turn for two turns.
- **Emergency Refit** - 1 Focus, CD 4: deploy one 5-damage drone for two
  turns if a capacity slot is open.
- **Extra:** Active drones begin combat with their first automatic action
  available; this does not grant an extra action.
- **Rare cap:** Three regular abilities are exposed.
- **Skyfall Protocol (Overdrive)** - 3 Focus, CD 6: each active drone deals
  damage equal to its current HP to all living enemies (maximum 24 damage per
  enemy), then is removed. No respawn occurs.

##### Static Interference Band (Control)

- **Slot / rarity / softcap:** Head / Common / 5%.
- **Static Field** - 1 Focus, CD 2: apply Hacked for 1 turn to all enemies
  and reduce their next attack damage by 20%.
- **Weak Pulse** - 1 Focus, CD 1: deal 5 damage and reduce one enemy's next
  attack damage by 25%.
- **Extra:** Hacked enemies deal 10% less damage on their next attack, once
  per Hacked application.
- **Common cap:** Static Field is exposed. The mark and damage reduction are
  useful without action denial.
- **Jam Field (Overdrive)** - 3 Focus, CD 5: deal 8 damage to all enemies,
  apply Hacked for 2 turns, and reduce each enemy's next attack by 25%.

##### Interference Arm (Control)

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **Lock Command** - 2 Focus, CD 3: if the target is Hacked, Stun one normal
  enemy's next attack. Against a boss, reduce its next attack by 25%.
- **Static Chain** - 1 Focus, CD 2: deal 4 damage to one enemy and apply
  Hacked for 2 turns to it and one other living enemy selected by the player.
- **Extra:** None.
- **Uncommon cap:** Both regular moves are exposed. Boss resistance follows
  the global Stun rule above.
- **EMP Burst (Overdrive)** - 3 Focus, CD 4: deal 10 damage to all enemies,
  apply Hacked for 2 turns, and reduce their next attack damage by 15%.

##### Pulse Dampener Boots (Control)

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Redirect Circuit** - 1 Focus, CD 2: gain 8 Block and redirect the next
  single-target enemy attack against the player to one other living enemy
  selected by the player. If no valid target remains, gain 4 more Block
  instead. Cannot redirect boss phase or all-target actions.
- **Neural Slow** - 2 Focus, CD 2: deal 6 damage to one Hacked enemy and
  reduce its next attack damage by 25%.
- **Dampener Pulse** - 1 Focus, CD 3: apply Hacked for 2 turns to one enemy;
  if it was already Hacked, gain 8 Block instead.
- **Extra:** Redirecting an attack grants 1 Focus, once per turn.
- **Rare cap:** Three regular abilities are exposed.
- **Command Override (Overdrive)** - 4 Focus, CD 6: apply Hacked for 2 turns
  to one enemy and redirect its next single-target attack to another living
  enemy if eligible. Boss phase and all-target actions are unaffected.

#### Riskrunner - HP risk plus Hack

##### EMP Slug Launcher

- **Slot / rarity / softcap:** Arm / Uncommon / 6%.
- **EMP Shot** - 2 Focus, CD 3: deal 8 damage to all enemies and apply
  Hacked for 2 turns.
- **Capacitor Build-Up** - 0 Focus, CD 3: pay 5 HP; the next Hack this turn
  deals +15% damage. If no Hack is used, the bonus expires at turn end.
- **Extra:** Hacking at least three enemies in one action grants 1 Focus next
  turn, once per combat.
- **Uncommon cap:** Both actions are exposed. HP payment and Focus refund are
  separate, capped effects.

##### Scrapper's Uplink Coil

- **Slot / rarity / softcap:** Legs / Rare / 8%.
- **Manual Reboot** - 0 Focus, CD 4: heal 10% of missing HP and grant the
  next Hack +15% damage for two turns.
- **Grapple Hack** - 1 Focus, CD 2: deal 8 damage and apply Hacked for
  2 turns; if the target was already Hacked, gain 1 Focus once.
- **Emergency Patch** - 1 Focus, CD 3: gain 12 Block and pay 4 HP.
- **Extra:** At 25% HP or lower, gain 1 Focus at the start of the next player
  turn, once per combat.
- **Rare cap:** Three regular abilities are exposed.
- **Meat Sync (Herculean)** - 1 Focus, CD 5; requires +20% effective Max HP
  after softcap: heal 15% Max HP and gain +20% Hack damage for 2 turns.

#### Chrome Titan x Meatbag - Block and HP conversion

##### Titan's Last Resort

- **Slot / rarity / softcap:** Arm / Rare / 8%.
- **Emergency Plunge** - 0 Focus, CD 3: pay 10% current HP (rounded up,
  leaving at least 1 HP) and deal 20 damage.
- **Blood-Fueled Guard** - 1 Focus, CD 2: gain Block equal to 25% of missing
  HP, capped at 20 Block.
- **Rupture Setup** - 1 Focus, CD 3: pay 5 HP and grant the next attack +5
  damage this turn.
- **Extra:** An HP-cost ability grants the +5 next-attack bonus once; it
  cannot stack with Rupture Setup.
- **Rare cap:** Three regular abilities are exposed.
- **Chrome Rupture (Overdrive)** - 2 Focus, CD 5: deal 35 damage to all
  enemies and pay 10 HP. If the player is below 30% HP before use, deal 15
  additional damage. HP cost cannot be reduced below 1 HP.

#### Netrunner x Chrome Titan - Hack into defense/tempo

##### Pulse Anchor Torso

- **Slot / rarity / softcap:** Torso / Uncommon / 6%.
- **Reactive Firewall** - 1 Focus, CD 3: gain 12 Block. If an enemy attacks
  the player this turn, apply Hacked for 2 turns to that attacker.
- **Reboot Protocol** - 1 Focus, CD 3: remove one removable player debuff and
  gain +10% damage for two turns. Permanent flags and encounter effects are
  not removable.
- **Extra:** Once per turn, gaining Block while any enemy is Hacked grants
  3 Block (not Focus).
- **Uncommon cap:** Both actions are exposed.
- **Core Pulse (Overdrive)** - 2 Focus, CD 5: deal 10 damage to all enemies
  and apply Hacked for 2 turns.

##### Neural Exo-Core

- **Slot / rarity / softcap:** Torso / Rare / 8%.
- **Feedback Loop** - 1 Focus, CD 3: apply Hacked for 2 turns to all enemies
  above 75% HP before resolution.
- **Power Redirect** - 0 Focus, CD 3: convert 25% of current Block into
  damage for the next Hack, capped at +10 damage; expires at end of the next
  player turn.
- **Focus Relay** - 0 Focus, CD 4: if the next Hack hits at least three
  enemies, gain 1 Focus once; expires at end of the next player turn.
- **Extra:** None.
- **Rare cap:** Three regular abilities are exposed.
- **Brainstorm Barrage (Overdrive)** - 2 Focus, CD 6: deal 8 damage to all
  enemies, then repeat the damage once for each Hacked enemy present before
  the first hit, capped at three repeats. Snapshot the Hacked count before
  damage; this move cannot increase its own repeat count.

### Complete candidate-pool boundary

The recommended test patch consists of the **17 existing augments plus 31
unique additions specified in this document**: 18 Common, 16 Uncommon, and
14 Rare total. The rarity roll remains 60/30/10, independent of those record
counts; Divine is excluded from Floor 1. This count assumes one copy per
name, includes the three hybrid signposts, and excludes the legacy concepts
in the original catalog that are not named in the path-completion
specifications.

For test data, normalize the existing records to the proposed gameplay
taxonomy below. Do not treat legacy `brand` values such as `Meatpurist`,
`Riskrunner`, or `Chrome Titan` as companies. Set brand to `Unassigned` until
the user chooses an in-world maker; brands have no balance effects.

| Test archetype | Existing records |
|---|---|
| Meatbag | Jury-Rigged Exo-Arm, Rusted Sidearm, Jury-Rigged Exosleeve, Burnout Goggles, Iron Will Plating, Pulse-Bound Gauntlet, Juggernaut Greaves, Rusted Runner Boots, Meat Crown Implant, Rotburn Injector |
| Netrunner | Reinforced Signal Mask, Rusted Data Spike, Scrap Signal Router, Blackout Harness |
| Riskrunner (Meatbag + Netrunner) | Jury-Rigged Signal Jammer |
| Chrome Titan | Reclaimer's Lattice Core |
| Chrome Titan x Meatbag (working label) | Chrome Spine Stabilizer |

Use the same working labels for the proposed hybrid records until names are
chosen: `Chrome Titan x Meatbag` and `Netrunner x Chrome Titan`. Naming is not
a balance blocker. The ability-cap toggle remains enabled by default for
testing and reversible; Common/Uncommon/Rare expose 1/2/3 regular moves in
authored order, with every Herculean/Overdrive move additional.

### Implementation contract for the testing patch

The records above are now numerically and behaviorally specified, but the
existing runtime cannot execute every new effect yet. The testing patch will
need:

1. Selectable cooldown changes, next-attack/Hack bonuses, temporary damage
   reduction, and a one-action Stun with the boss rule defined above.
2. Drone records with HP, lifetime, targeting, end-of-turn actions, explicit
   command actions, and the shared two-drone cap.
3. Consumable inventory capacity, chosen-item consumption, damage-only
   consumable modifiers/repeat, Scrap Charge creation, and Elite-entry reward
   handling with the caps above.
4. Single-attack redirection and Block-effect amplification for the next
   defensive ability only.
5. UI/log previews for HP payments, altered consumables, targeted cooldown
   changes, redirected attacks, and drone actions.
6. Content validation for effect-specific required fields and a deterministic
   test for each new effect, in addition to the existing smoke suite.

This is the deliberate boundary between a **ready-to-implement testing
specification** and a gameplay patch: do not silently approximate an
unsupported effect with a different mechanic. Damage described here is
ordinary damage and uses the existing Block rules unless it explicitly says
otherwise.

## Build paths this pool should support

| Path | First signpost | Follow-up payoff | Main cost or counterplay |
|---|---|---|---|
| Meatbag - Grit / Max HP | Field-Stitched Harness | Iron Will Plating; Pulse-Bound Gauntlet; Meat Crown Implant | Takes setup/investment before the strongest Max HP payoff |
| Meatbag - Redline / low-HP | Jury-Rigged Exo-Arm or Rusted Sidearm | Jury-Rigged Exosleeve; Rusted Runner Boots | HP and safety; low-HP bonuses should not stack without limit |
| Meatbag - Field alchemy / sabotage | Scrap Goggles | Gadgeteer's Gloves or Satchel of Tricks; Bomb-Runner Boots | Consumable supply and strict limits on repeat/copy effects |
| Netrunner - Hackmage / exploitation | Neural Spikejack | Surge Torso Rig; Hyperlink Boots | Hacked durations and cooldown timing |
| Netrunner - Drone support | Basic Drone Hub | Auxiliary Arm Array; Reinforced Pilot Legs | Drone count and total actions need hard caps |
| Netrunner - Control / counter-hacking | Static Interference Band | Interference Arm; Pulse Dampener Boots | Bosses receive reduced effects rather than full action denial |
| Chrome Titan - Burst / execute | Neural Impact Driver | High-Pressure Striker; Momentum Stabilizers | Focus hungry; bonus stacking can make ordinary enemies disappear |
| Chrome Titan - Turtle / retaliation | Impact Echo Helm | Counterweight Gauntlets; Reflective Stabilizers | Slower fights and weaker answers to status/attrition |
| Chrome Titan - Overdrive engine | Synapse Booster | Flux Gauntlet; Kinetic Feedback Actuators | Cooldown and Focus refunds are capped in the specifications |
| Riskrunner - HP plus Hack | Bloodwire Relay | EMP Slug Launcher; Scrapper's Uplink Coil | HP payment and Hack setup compete for the same Focus/turn window |
| Chrome Titan x Meatbag (working label) | Impact Graft | Chrome Spine Stabilizer; Titan's Last Resort | Block/HP conversion; final hybrid name remains open |
| Netrunner x Chrome Titan (working label) | Lattice Breach | Pulse Anchor Torso; Neural Exo-Core | Consuming Hacked for a payoff competes with keeping it active |

These paths are signposts, not guaranteed combos. A single augment should be
worth taking without the full package; later matching drops should make the
build more distinctive, not mandatory.

## Playtest plan

### Rules to verify while implementing

The design choices needed for the testing patch are fixed above. Verification
is now about ensuring the runtime matches the specification:

1. Implement Hacked as a setup mark, not action denial; verify applying it
   alone never suppresses enemy actions, alters intent, or refunds Focus.
2. Confirm Shellcracked, Clarity, Waking Dream, Fleshrot, Rustburn, Scorched,
   Lattice Shell, and critical hits use the design-bible timing and limits.
3. Confirm cooldowns tick at the start of the player's turn, HP costs are
   previewed and nonlethal, and Overdrive damage/misfire follow the specified
   breakpoint math.
4. Confirm Herculean checks effective Max HP after softcap and the rarity-cap
   toggle does not hide any Herculean/Overdrive moves.
5. Convert every `Extra` in this proposal into an explicit passive/data field;
   never treat display text as an executable effect.
6. Confirm the full candidate pool has 18 Common, 16 Uncommon, and 14 Rare
   unique records, and that rarity is rolled 60/30/10 before uniform
   within-rarity selection. Preserve fallback only when exclusions empty the
   selected rarity.

### Record per offer and run

- Offered, chosen, declined, equipped, and replaced augments, with the floor
  and encounter where each decision happened.
- Number of fights equipped and whether each regular/special ability was used.
- Damage, Block, healing, Focus spent/generated, HP paid, status applications,
  and enemy actions prevented.
- Player HP, enemy count, encounter length, and outcome at each augment offer.
- Other equipped augments, so a strong combo is not mistaken for a strong
  standalone augment.
- Player-reported clarity, agency, and fairness of each cost or condition.

Compare by rarity, proposed archetype, encounter type, and whether the augment
was a standalone pick or part of a synergy. Evaluate the replacement goals as
distributions over runs, not forced timers. Before finalizing values, compare
the current pool against the same seeded encounter set and the same rarity
rolls.

## Research sources

### Final Fantasy VII

- [FFVII staff interview - Shmuplations](https://shmuplations.com/ff7/) -
  developer comments from Yoshinori Kitase and other staff on Materia as an
  early battle-system choice, player configuration, and experimentation.

### Dark Souls

- [Dark Souls Design Works interview transcription](https://www.reddit.com/r/TheMakingOfGames/comments/21isw6/dark_souls_text_interview_from_design_works_book/) -
  a community transcription attributed to an interview in *Dark Souls Design
  Works*. Treat it as a secondary reproduction of the interview.
- [Dark Souls review - IGN](https://www.ign.com/articles/2011/09/30/dark-souls-review) -
  contemporary review used only for the reviewer-observed player experience
  of learning enemy patterns and weighing checkpoint risk.

### Slay the Spire

- [GDC Vault catalog search: Slay the Spire](https://www.gdcvault.com/search.php#&q=Slay%20the%20Spire) -
  includes the 2019 session *Slay the Spire: Metrics-Driven Design and
  Balance*. The session was gated during research; claims above are limited
  to the publicly available session description.
- [Slay the Spire - Steam store page](https://store.steampowered.com/app/646570/Slay_the_Spire/) -
  official description of card choice, synergies, and route variation.
- [Slay the Spire review - Rock Paper Shotgun](https://www.rockpapershotgun.com/slay-the-spire-review) -
  contemporaneous player analysis of combinations, learned enemy patterns,
  and the game's difficulty/reward feel; not a developer account.
