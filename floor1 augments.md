# Floor 1 Augment Pool — Rotting Resort

> **Status:** balance proposal, not a gameplay-data change. Implemented values
> are transcribed from the Floor 1 data where possible. Design-only entries are
> explicitly marked and must not be treated as available loot until approved
> and implemented.

## What this document is for

This catalog gathers the live Floor 1 augment pool and the Floor 1 augment
concepts in §25 of the design bible. It sorts entries by **archetype**, then
**rarity**, and lists each augment's currently authored or proposed abilities.
Balance notes are playtest hypotheses, not canonical changes.

The desired outcome is not for every drop to be an obvious upgrade. Drops
should offer a meaningful choice between immediate survival, a specific
synergy, and longer-term build direction. Lower-rarity augments should be
useful stepping stones rather than run-long defaults; high-rarity pieces may
justify building around them.

## Decisions and assumptions to carry into the pool

### Archetype terminology

- **Archetype** means a combat identity: **Meatbag**, **Netrunner**, **Chrome
  Titan**, or a hybrid identity such as **Riskrunner**.
- **Riskrunner** is the hybrid archetype combining Meatbag and Netrunner
  themes: flesh-and-scrap risk taking, Hacked-target setups, and rewards for
  spending HP.
- **Meatpurist** is an older name for the pure **Meatbag** archetype, not a
  separate archetype.
- **Brand** means the in-world company that designed an augment. Brand is
  primarily a visual and lore identity; consistent brand gameplay signatures
  may be explored later, but are not assumed here.
- The current data's `brand` values include archetypes or former archetype
  names. This is a known classification mismatch. This document proposes
  archetype interpretations but does not rename brands or alter the game data.
- The named Chrome Titan × Meatbag concepts do not yet have an agreed hybrid
  archetype name. Keep them labelled **Chrome Titan × Meatbag (unnamed
  hybrid)** rather than silently calling them Riskrunner.

### Floor 1 rarity weights

| Floor | Common | Uncommon | Rare | Divine |
|---|---:|---:|---:|---:|
| 1 — Rotting Resort | 70% | 25% | 5% | 0% |

These are augment rarity weights for the Floor 1 loot roll, not guarantees per
run or per reward. They sum to 100%. Divine augments are not Floor 1 drops at
these weights.

### Desired replacement horizon

| Rarity | Intended role | Replacement goal |
|---|---|---|
| Common | Readable, focused starter piece or setup tool | Often replaced within 1–2 floors |
| Uncommon | A coherent synergy piece with more than one useful situation | Often replaced within 2–3 floors |
| Rare | A defining mechanic or strong build enabler | May be retained and built around for the run |
| Divine | Not in the Floor 1 pool | Reserved for later-floor/other progression decisions |

These are incentives and balance targets, not expiration timers. A Common can
remain useful when it completes a synergy; a Rare is not automatically good
enough to keep if its mechanic does not fit the run.

### What a satisfying choice should do

1. **Compete on role, not just numbers.** A defensive Common can beat an
   offensive Rare when the player needs to survive; rarity should not be a
   simple linear damage multiplier.
2. **Make synergies legible.** A player should be able to see the setup/payoff
   link (for example, apply Hacked, then gain value from attacking Hacked
   targets) in the item text and combat UI.
3. **Keep costs and windows meaningful.** Focus, cooldown, HP, setup turns, and
   target conditions are all costs. A powerful effect needs an appropriate
   cost or a narrow enough window.
4. **Avoid free, repeatable whole-encounter shutdowns.** AoE Hacked, Stun,
   action denial, and cooldown resets can erase enemy intent if they stack too
   freely. Prefer short durations, telegraphed timing, or once-per-combat
   limits when a move would otherwise dominate.
5. **Do not balance by making every Common disposable.** The 1–2-floor target
   should come from breadth and later specialization, not from making a Common
   feel like a bad purchase.
6. **Treat abilities on one augment as a kit.** An augment with one setup move
   and one payoff should not lose the setup under the rarity ability-cap
   prototype. That prototype currently retains regular abilities in authored
   order and adds Herculean/Overdrive moves; any live cap must preserve each
   ability that is essential to the item's advertised combo.

## Research notes: patterns worth borrowing

These are design observations, not claims that another game's numbers should
be copied:

- **Slay the Spire** presents rewards and route choices as decisions about
  what fits the current deck and path, rather than a universal ladder of
  strictly better rewards. Its official store description highlights choosing
  cards wisely, interactions between cards, and changing routes/rewards between
  runs. For Tower of Vega, that supports offering role and synergy choices
  rather than making every Rare strictly stronger than every Common.
- **Monster Train** emphasizes route choices that trade between different
  upgrade/reward opportunities, and mixing two clans to open different
  strategies. For augments, this supports clear archetype identities, cross-
  archetype pieces, and meaningful opportunity costs between an immediate
  upgrade and a build-enabling component.
- **Practical application here:** let early augments teach compact, usable
  patterns (low-HP risk, Hacked setup, Block/retaliation); let Uncommons add
  payoff or flexibility; let Rares introduce a signature loop. Keep the 70/25/5
  loot distribution separate from the relative power budget; a 5% Rare should
  feel exciting, but not mandatory to win.

Sources:

- [Slay the Spire — Steam store description](https://store.steampowered.com/app/646570/Slay_the_Spire/)
- [Monster Train — Steam store description](https://store.steampowered.com/app/1102190/Monster_Train/)
- [Mega Crit — games](https://www.megacrit.com/games/)
- [Slay the Spire — Rock Paper Shotgun review](https://www.rockpapershotgun.com/slay-the-spire-review)

## Implemented Floor 1 augments

The following 17 records exist in `scripts/floor_one_data.gd`. Ability values
below reflect the current data; the "Proposed tuning" text is a recommendation
for playtesting, not a change to those records. The archetype labels below
apply the agreed terminology where existing metadata currently has a mismatch.
Brand is marked **TBD / misclassified** where the current field contains an
archetype name rather than a confirmed in-world company.

### Meatbag

#### Uncommon

##### Iron Will Plating

- **Slot:** Torso. **Current fields:** `archetype: Meatbag`, `brand:
  Meatpurist`; Meatpurist is a Meatbag synonym, not a company brand.
- **Extra:** +4 Max HP.
- **Grit Bash** — 1 Focus, CD 1: deal 7 damage and gain 4 Block.
- **Fortify** — 1 Focus, CD 2: gain 12 Block.
- **Unbreakable Stance (Herculean)** — 2 Focus, CD 4; requires +20% Max HP:
  gain 20 Block and remove all debuffs.
- **Proposed tuning:** This is the clean tank baseline. Keep its effects
  broadly useful, but define exactly when the Max HP threshold is checked and
  whether cleansing all debuffs is needed on Floor 1. Its Herculean move should
  feel like a payoff for investing in Max HP, not a free answer to every boss
  mechanic.

##### Pulse-Bound Gauntlet

- **Slot:** Arm. **Current fields:** `archetype: Meatbag`, `brand:
  Meatpurist`; Meatpurist is a Meatbag synonym, not a company brand.
- **Extra:** +3 Max HP.
- **Meat Hook** — 1 Focus, CD 1: deal 8 damage; heal 4 if the target is below
  50% HP before the action.
- **Guard Breaker** — 1 Focus, CD 2: deal 10 damage, ignoring 50% of Block.
- **Crushing Resolve (Herculean)** — 2 Focus, CD 4; requires +20% Max HP:
  deal 15 damage and heal 10% Max HP.
- **Proposed tuning:** Preserve the two different answers: sustain against
  weakened enemies and reliable damage through Block. Validate whether healing
  10% Max HP in addition to 15 damage is too efficient at the target threshold;
  tune healing first rather than removing the build payoff.

##### Juggernaut Greaves

- **Slot:** Legs. **Current fields:** `archetype: Meatbag`, `brand:
  Meatpurist`; Meatpurist is a Meatbag synonym, not a company brand.
- **Extra:** +3 Max HP.
- **Stomp** — 1 Focus, CD 1: deal 8 damage to all enemies.
- **Brace for Impact** — 0 Focus, CD 2: gain 8 Block.
- **March of Flesh (Herculean)** — 2 Focus, CD 5; requires +20% Max HP:
  deal 10 damage to all enemies and gain 10 Block.
- **Proposed tuning:** This is an approachable AoE/tank hybrid. Eight damage
  to every enemy at one Focus and CD 1 may make it the default Common-equivalent
  answer even at Uncommon rarity; test CD 2 or a small damage reduction if
  encounter clears become too fast. Keep the free Block move as its single-
  target safety valve.

#### Rare

##### Meat Crown Implant

- **Slot:** Head. **Current fields:** `archetype: Meatbag`, `brand:
  Meatpurist`; Meatpurist is a Meatbag synonym, not a company brand.
- **Extra:** +5 Max HP.
- **Battle Focus** — 0 Focus, CD 3: +25% damage for 2 turns.
- **Shout of Defiance** — 1 Focus, CD 3: gain 5 Block.
- **Titan's Roar (Herculean)** — 2 Focus, CD 5; requires +20% Max HP: gain
  20 Block, +25% damage for 2 turns, and remove all debuffs.
- **Proposed tuning:** Make the Rare identity the high-commitment Max HP
  scaling payoff. Shout of Defiance is currently a low-value use of a Rare
  ability slot; test a stronger but still tactical defensive effect (for
  example, a little more Block or a conditional bonus when below half HP).
  Retain its value without the Herculean threshold so the Rare is not blank
  early in a run.

### Riskrunner (Meatbag + Netrunner)

The following items' current data is tagged Meatbag but represents the
Meatbag/Netrunner hybrid described in the design bible. Existing `brand`
metadata is not reliable for these assignments.

#### Common

##### Jury-Rigged Exosleeve

- **Slot:** Torso. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra:** +5 Max HP.
- **Adrenal Surge** — 1 Focus, CD 3: +25% damage for 2 turns; take 5 self-damage.
- **Patchwork Guard** — 0 Focus, CD 2: gain 8 Block.
- **Proposed tuning:** It offers a damage-risk button, a free defensive fallback,
  and a small Max HP buffer. Confirm that 25% damage for 2 turns plus the HP
  bonus is not too efficient for a Common; if it is, test +15–20% damage before
  reducing the self-damage tradeoff.

##### Jury-Rigged Exo-Arm

- **Slot:** Arm. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Scrap Bash** — 1 Focus, CD 1: deal 10 damage; deal +5 if the target was
  below 50% HP before the action.
- **Welded Guard** — 1 Focus, CD 2: gain 12 Block and take 3 self-damage.
- **Proposed tuning:** This has two distinct low-HP/execute conditions and
  teaches deliberate risk. Preserve the target-HP execute bonus; avoid stacking
  the player-low-HP passive so strongly that the move becomes an automatic
  answer. Ensure the UI distinguishes player HP from target HP.

##### Rusted Sidearm

- **Slot:** Arm. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Last Shot** — 1 Focus, CD 1: deal 10 damage, or 15 while the player is
  below 50% HP.
- **Desperate Reload** — 0 Focus, CD 3: take 5 self-damage to gain 1 Focus next
  turn.
- **Proposed tuning:** It overlaps with the Exo-Arm's low-HP damage identity.
  Keep the Sidearm as the economy/risk piece and the Exo-Arm as the
  execute/defense piece. If they compete too directly, remove or narrow one
  duplicate +10% passive rather than simply raising damage.

##### Burnout Goggles

- **Slot:** Head. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra:** +5% critical chance below 50% HP.
- **Clarity Under Fire** — 0 Focus, CD 3: below 50% HP, gain 1 Focus with a
  2-turn duration.
- **Bloodshot Glare** — 1 Focus, CD 2: deal 8 damage to all enemies and take
  4 self-damage.
- **Proposed tuning:** Clarify whether the Focus effect grants Focus once or
  once per turn for 2 turns; repeated Focus generation can overwhelm the
  starting action economy. The AoE should remain a deliberate HP-for-tempo
  choice. Reduce the AoE before removing its self-damage if it overperforms.

##### Jury-Rigged Signal Jammer

- **Slot:** Head. **Current fields:** `archetype: Meatbag`, `brand:
  Netrunner`; classify as Riskrunner hybrid, not a Netrunner company brand.
- **Extra/passive:** The first Hacked application each combat grants 5 Block.
- **Pulse Scramble** — 1 Focus, CD 2: deal 8 damage and apply Hacked for
  2 turns.
- **Manual Override** — 0 Focus, CD 3: take 5 self-damage to gain 1 Focus next
  turn.
- **Proposed tuning:** This is the cleanest Riskrunner setup piece: Hacked
  applies its defensive passive, then provides a target for follow-up attacks.
  Keep the first-Hack Block limited to once per combat and clarify whether
  Manual Override pays HP immediately or at turn end.

##### Reinforced Signal Mask

- **Slot:** Head. **Current fields:** `archetype: Meatbag`, `brand:
  Netrunner`; classify as Riskrunner hybrid, not a Netrunner company brand.
- **Extra:** disruptive scans apply Shellcracked or strengthen the player's
  Clarity.
- **Pressure Scan** — 1 Focus, CD 2: apply Shellcracked for 2 turns.
- **Quiet Mind** — 0 Focus, CD 3: apply Clarity and Waking Dream to self for
  2 turns and gain 1 immediate Focus.
- **Proposed tuning:** Treat this as a Riskrunner control/defense hybrid, not
  a pure Netrunner piece. The statuses need canonical mechanics and tooltips
  before tuning. If Quiet Mind grants both status packages plus Focus at no
  Focus cost, tune the Focus or status duration first.

##### Rusted Data Spike

- **Slot:** Arm. **Current fields:** `archetype: Meatbag`, `brand:
  Netrunner`; classify as Riskrunner hybrid, not a Netrunner company brand.
- **Extra/passive:** +10% damage versus Hacked targets.
- **Data Puncture** — 1 Focus, CD 1: deal 8 damage and apply Hacked for
  1 turn.
- **Rust Reverb** — 1 Focus, CD 3: deal 10 damage, plus 5 against a Hacked
  target.
- **Proposed tuning:** Keep the setup/payoff pair tightly readable. A 1-turn
  Hacked setup may expire before the next action depending on turn timing;
  verify the timing, then set the duration to the minimum that makes the
  intended combo reliable. Avoid increasing both the +10% passive and +5
  conditional damage simultaneously.

#### Uncommon

##### Scrap Signal Router

- **Slot:** Torso. **Current fields:** `archetype: Meatbag`, `brand:
  Netrunner`; classify as Riskrunner hybrid, not a Netrunner company brand.
- **Extra/passive:** At combat start, apply Hacked for 1 turn to a random
  enemy.
- **Router Surge** — 0 Focus, CD 4: apply Hacked to all enemies for 1 turn.
- **Echo Shield** — 1 Focus, CD 3: gain 12 Block, plus 6 if any enemy is
  Hacked.
- **Proposed tuning:** This is a strong setup/defense bridge. A free all-enemy
  Hacked effect can make the defense bonus automatic; test a 1-Focus cost or
  make the once-per-combat passive the reliable setup while Router Surge
  remains the tactical refresh. Keep the player-facing condition explicit.

##### Rotburn Injector

- **Slot:** Arm. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra:** infect one target or scorch a group.
- **Fleshrot Jab** — 1 Focus, CD 1: deal 8 damage and apply Fleshrot for
  3 turns to one target.
- **Rustburn Jet** — 2 Focus, CD 4: apply Rustburn to all enemies for 3 turns.
- **Proposed tuning:** This should offer a deliberate single-target-versus-AoE
  DoT choice. Confirm whether the two named DoTs stack with other damage-over-
  time effects and how much damage three turns produces. If AoE DoT dominates,
  shorten duration or add a sharper setup cost rather than inflating enemy HP.

#### Rare

##### Blackout Harness

- **Slot:** Torso. **Current fields:** `archetype: Meatbag`, `brand:
  Netrunner`; classify as Riskrunner hybrid, not a Netrunner company brand.
- **Extra:** Signal Blackout deals +10 damage to enemies that are already
  Hacked.
- **Flash Overload** — 1 Focus, CD 3: deal 10 damage and apply Hacked for
  2 turns.
- **Feedback Barrier** — 1 Focus, CD 3: gain 15 Block; below 50% HP, heal 5.
- **Signal Blackout (Overdrive)** — 2 Focus, CD 5: deal 20 damage to all
  enemies, plus 10 to each already-Hacked enemy, then apply Hacked to all for
  2 turns.
- **Proposed tuning:** This is a clear Riskrunner capstone and a potential
  run-defining item. Since its Overdrive needs enemies Hacked *before* it
  resolves, preserve the setup decision. Test the +10 bonus and 20 AoE against
  single-target and multi-target encounters separately; make sure the Overdrive
  does not erase ordinary Floor 1 fights in one action.

##### Rusted Runner Boots

- **Slot:** Legs. **Current fields:** `archetype: Meatbag`, `brand:
  Riskrunner`; classify as Riskrunner archetype, not a company brand.
- **Extra/passive:** +10% damage while the player is below 50% HP.
- **Blood Rush** — 0 Focus, CD 3: take 8 self-damage to gain 2 Focus next turn.
- **Charge Kick** — 1 Focus, CD 1: deal 12 damage; below 50% HP, gain 5 Block.
- **Proposed tuning:** Keep the Rare as a high-risk tempo tool, but check whether
  a 2-Focus refund after paying 8 HP turns every low-HP turn into a burst turn.
  Make the HP cost and benefit visible before use. Its +10% passive overlaps
  with other Riskrunner pieces; reward assembling the build without making the
  same passive stack unbounded.

### Chrome Titan

#### Rare

##### Reclaimer's Lattice Core

- **Slot:** Core. **Current archetype:** Chrome Titan; 8% softcap. Brand TBD.
- **Extra:** Lattice Shell protects the player while Scorched enemies burn.
- **Lattice Shell** — 1 Focus, CD 3: apply Lattice Shell to self for 3 turns.
- **Cinder Mark** — 1 Focus, CD 3: apply Scorched to one target for 3 turns.
- **Spore Cataclysm (Overdrive)** — 2 Focus, CD 5: deal 16 damage to all
  enemies and apply Scorched to all for 3 turns.
- **Proposed tuning:** This is a high-rarity status package but its
  advertised Lattice Shell/Scorched payoff needs explicit effect definitions.
  State the actual mitigation and DoT amounts in the combat description before
  changing values. Keep the Overdrive powerful through the combined effects,
  not solely through a large immediate AoE number.

### Chrome Titan × Meatbag (unnamed hybrid)

#### Uncommon

##### Chrome Spine Stabilizer

- **Slot:** Torso. **Current fields:** `archetype: Meatbag`, `brand: Chrome
  Titan`; classify as unnamed Chrome Titan × Meatbag hybrid, not a company
  brand.
- **Extra/passive:** Start combat with 5 Block per equipped Chrome augment.
- **Reflex Clamp** — 1 Focus, CD 3: gain 15 Block, with +10 Block at high HP;
  the precise HP threshold is not specified in the live data.
- **Adrenal Surge** — 0 Focus, CD 4: heal 10% missing HP and gain +15% damage
  for 2 turns.
- **Proposed tuning:** The design-bible variant specifies +10 Block at HP ≥75%
  and start-of-combat Block per Chrome augment. Choose one authoritative
  version. Cap cross-augment Block and prevent the augment from scaling from
  itself unless self-scaling is an intended build rule.

### Implemented catalog classification summary

| Proposed archetype | Common | Uncommon | Rare |
|---|---|---|---|
| Meatbag | — | Iron Will Plating, Pulse-Bound Gauntlet, Juggernaut Greaves | Meat Crown Implant |
| Riskrunner (Meatbag + Netrunner) | Jury-Rigged Exo-Arm, Rusted Sidearm, Jury-Rigged Exosleeve, Burnout Goggles, Jury-Rigged Signal Jammer, Reinforced Signal Mask, Rusted Data Spike | Scrap Signal Router, Rotburn Injector | Blackout Harness, Rusted Runner Boots |
| Chrome Titan | — | — | Reclaimer's Lattice Core |
| Chrome Titan × Meatbag (unnamed hybrid) | — | Chrome Spine Stabilizer | — |

Entries in this summary follow the balance-oriented archetype interpretation.
The source `archetype`/`brand` fields are not yet normalized to this taxonomy.

## Design-only Floor 1 concepts

These ideas are in the design bible but are not separately added to the current
loot pool. Their original rarity is retained when specified; where it was not
specified, the entry is left unweighted rather than assigned a made-up tier.
Same-name entries that already exist in `scripts/floor_one_data.gd` are
cross-referenced as variants, not proposed as extra copies.

### Meatbag

#### Rarity not specified — Alchemist / Tech Saboteur playstyle

##### Satchel of Tricks

- **Slot:** Torso. **Quick Mix** (1 Focus, CD 3): double the next consumable
  used this turn. **Metal Scrambler** (1 Focus, CD 2): make a Hacked enemy take
  +20% consumable damage this turn. Extra: gain a random consumable on entering
  an elite fight.
- **Proposed tuning:** Define what "double" means for every consumable before
  implementation; disallow duplicate use of one-time effects if that creates
  loops. The elite reward is a strong, readable niche but should not guarantee
  a Rare consumable.

##### Scrap Goggles

- **Slot:** Head. **Spot Weakness** (0 Focus, CD 3): next consumable ignores
  defenses. **Jury-Rig EMP** (1 Focus, CD 2): apply Hacked and −20% damage for
  1 turn. Extra: +1 consumable slot.
- **Proposed tuning:** The extra inventory slot is persistent value and may
  outlast a Common/Uncommon replacement horizon. Start with the tactical
  ability pair; unlock the slot only if inventory pressure is an intentional
  build choice, and test the defense-ignore interaction against boss shields.

##### Gadgeteer's Gloves

- **Slot:** Arm. **Tinker** (0 Focus, CD 3): gain one random minor consumable.
  **Throwing Charge** (1 Focus, CD 1): deal 8 damage and consume a random
  consumable for +6 damage. Extra: +15% consumable effectiveness.
- **Proposed tuning:** Avoid random consumption without a preview; it can
  destroy the player's planned response. Let the player choose an item or
  present the random result before confirming. Test consumable generation
  against the run's expected item supply.

##### Bomb-Runner Boots

- **Slot:** Legs, Rare. **Alchemical Dash** (1 Focus, CD 3): consume an item
  for +20% damage for 2 turns. **EMP Pulse** (1 Focus, CD 3): Hacked all
  enemies; already-Hacked enemies take 10 AoE damage. Extra: first consumable
  each combat is cast twice.
- **Proposed tuning:** This is a rare consumable/EMP build-around. "Cast twice"
  must not duplicate persistent or run-level effects. Exclude refresh,
  summon-duration, and reward-generating effects or define exact safe behavior.

### Chrome Titan

#### Common

##### Neural Impact Driver — Burst

- **Slot:** Head, 8% softcap. **Power Jab** (1 Focus, CD 0): 7 damage, +4 if
  target below 50% HP. **Adrenal Surge** (1 Focus, CD 3): next attack +25%
  damage and +1 temporary Focus. Extra: first attack each turn +2 damage.
  **Critical Repeater (Overdrive)** (2 Focus, CD 6): 18 single-target damage;
  on critical hit, apply Vulnerable for 2 turns.
- **Proposed tuning:** Great Common teaching tool, but it contains three
  sources of burst. Keep the execute bonus and first-hit passive small; make
  sure the buff and temporary Focus cannot both benefit the same attack more
  than once. Define the critical trigger before the Overdrive is balanced.

##### Overclocked Core Plating — Burst

- **Slot:** Torso, 10% softcap. **Chrome Slam** (2 Focus, CD 2): 12 damage,
  +5 vs Vulnerable. **Core Pulse** (1 Focus, CD 3): +20% damage for 2 turns.
  Extra: first time reaching low HP each combat, +1 Focus.
  **Reactor Burst (Overdrive)** (3 Focus, CD 7): 20 AoE and apply Vulnerable
  to each enemy.
- **Proposed tuning:** Strong offensive Common with a clear vulnerability
  synergy. Define "low HP"; keep the passive once per combat. If both moves
  become efficient standalone damage, reduce the Core Pulse bonus before
  reducing the synergy payoff.

##### Impact Echo Helm — Turtle

- **Slot:** Head, 8% softcap. **Guard Up** (1 Focus, CD 0): gain 10 Block.
  **Sensor Ping** (1 Focus, CD 3): +25% Block effectiveness for 2 turns.
  Extra: +2 Block on the first defensive ability each turn.
  **Shockwave Wall (Overdrive)** (3 Focus, CD 6): gain 25 Block and deal
  10 damage to all enemies.
- **Proposed tuning:** A clean defensive Common. Verify whether +25% Block
  applies to all sources, including passive/consumable gains; state the scope.
  Keep its damage modest so the identity remains defense-first.

##### Reinforced Alloy Plating — Turtle

- **Slot:** Torso, 10% softcap. **Plating Slam** (1 Focus, CD 1): deal
  8 damage and gain 8 Block. **Anchor Down** (2 Focus, CD 4): +50% Block from
  all sources for 1 turn. Extra: whenever Block is gained, reflect 2 damage to
  all attackers. **Fortress Mode (Overdrive)** (3 Focus, CD 8): gain 35 Block
  and reflect 50% of incoming damage for 2 turns.
- **Proposed tuning:** Reflection can multiply against multi-hit enemies.
  Define whether it triggers per hit or per enemy action, and cap/refine it
  before tuning Block amounts. Anchor Down should be a choice with a meaningful
  Focus opportunity cost.

##### Synapse Booster — Overdrive Engine

- **Slot:** Head, 8% softcap. **Reboot Protocol** (0 Focus, CD 5): reduce all
  current cooldowns by 1. **Charge Surge** (1 Focus, CD 3): gain 1 Focus.
  Extra: when an Overdrive goes on cooldown, reduce its cooldown by 1.
  **System Recalibration (Overdrive)** (2 Focus, CD 6): reduce non-Overdrive
  cooldowns by 2 and gain 1 Focus.
- **Proposed tuning:** Cooldown reduction and Focus are both action-economy
  effects. Track total extra actions generated per encounter. Keep the Common
  passive narrow (one Overdrive trigger per turn/encounter if needed) and avoid
  cooldown reduction that makes another Overdrive effectively repeatable.

##### Reactor Stabilizer — Overdrive Engine

- **Slot:** Torso, 9% softcap. **Internal Overclock** (1 Focus, CD 3): reduce
  Overdrive cooldowns by 1 and take 4 damage. **Thermal Vent** (1 Focus, CD 2):
  deal 6 AoE and reduce enemy damage by 20% for 1 turn. Extra: first Overdrive
  each combat +20% damage. **Pulse Cascade (Overdrive)** (3 Focus, CD 7):
  deal 20 AoE and refresh one random ability cooldown per target hit.
- **Proposed tuning:** Define whether "one per target" can refresh the same
  ability multiple times. Cap at one refresh per use; retain the self-damage
  on Internal Overclock as a meaningful risk.

#### Uncommon

##### High-Pressure Striker — Burst

- **Slot:** Arm, 12% softcap. **Hydraulic Uppercut** (2 Focus, CD 1): deal
  14 damage; below 50% target HP, gain 1 temporary Focus. **Vent Steam**
  (1 Focus, CD 3): gain 10 Block and +10% damage through the end of next turn.
  Extra: +1 damage per attack already played this turn.
  **Seismic Breaker (Overdrive)** (3 Focus, CD 6): deal 24 damage and apply
  Stagger (+25% damage taken) for 1 turn.
- **Proposed tuning:** Make the attack-count passive visibly resolve after
  each attack and avoid counting itself. Keep the Focus refund conditional and
  once per action; Uncommon should reward sequencing without becoming a
  guaranteed Focus-positive loop.

##### Counterweight Gauntlets — Turtle

- **Slot:** Arm, 12% softcap. **Parry Strike** (1 Focus, CD 1): deal 6 damage,
  gain 6 Block, and make the next attack against the player this turn deal
  −50%. **Counter Channel** (2 Focus, CD 3): for 1 turn, gain Block equal to
  50% of damage taken before Block. Extra: +2 Block when attacking after
  blocking. **Magnetic Riposte (Overdrive)** (3 Focus, CD 7): deal one target
  damage equal to twice current Block.
- **Proposed tuning:** Prevent repeated Counter Channel triggers from producing
  uncapped Block; define its trigger window. The Overdrive payoff should use
  current Block at a clearly stated point and should not consume the Block
  unless intentionally designed as a spend mechanic.

##### Flux Gauntlet — Overdrive Engine

- **Slot:** Arm, 12% softcap. **Focus Punch** (2 Focus, CD 1): deal 14 damage
  and reduce an Overdrive cooldown by 1. **Venting Channel** (1 Focus, CD 3):
  next Overdrive this combat gains +30% damage. Extra: Overdrive activation
  grants +2 temporary Block. **Arc Breaker (Overdrive)** (3 Focus, CD 6):
  deal 22 damage and reset one random basic ability cooldown.
- **Proposed tuning:** "This combat" can encourage saving the buff indefinitely.
  Prefer "next Overdrive this combat" with a clear expiration at combat end.
  Keep the random reset to one eligible ability and exclude Overdrives.

#### Rare

##### Momentum Stabilizers — Burst

- **Slot:** Legs, 15% softcap. **Charge Drive** (1 Focus, CD 1): deal 8 damage;
  next attack this turn deals double damage. **Reactive Vault** (1 Focus,
  CD 3): gain 8 Block, +6 more if attacked this turn. Extra: attacking twice
  in a turn grants 1 temporary Focus. **Titan Rush (Overdrive)** (3 Focus,
  CD 7): deal 30 damage split randomly; each kill grants +1 permanent HP this
  combat.
- **Proposed tuning:** Double damage on an unrestricted next attack is
  explosive; make the bonus apply to one attack and show the pending bonus
  clearly. "Permanent HP this combat" should be renamed temporary Max HP or
  otherwise precisely defined. Keep kill rewards capped per use.

##### Reflective Stabilizers — Turtle

- **Slot:** Legs, 14% softcap. **Chrome Brace** (1 Focus, CD 0): gain
  12 Block, +6 if already Blocked this turn. **Repositioning Slam** (1 Focus,
  CD 2): deal 10 damage and gain 4 Block. Extra: +3 Block each time the player
  hits an enemy this turn. **Retribution Drive (Overdrive)** (3 Focus, CD 8):
  gain 20 Block and deal AoE damage equal to 50% of total Block gained this
  turn.
- **Proposed tuning:** This is an attrition Rare and should reward a defensive
  turn without turning Block into unlimited AoE damage. Define whether
  Retribution counts Block before or after this move; the safer default is
  Block gained earlier this turn, not its own 20 Block.

##### Kinetic Feedback Actuators — Overdrive Engine

- **Slot:** Legs, 15% softcap. **Drive Link** (1 Focus, CD 3): reduce all
  cooldowns by 1 and gain 1 temporary Focus. **Power Stomp** (2 Focus, CD 2):
  deal 15 damage; reduce the next Overdrive cooldown by 2. Extra: gain
  1 Focus when using an Overdrive. **Overdrive Cascade** (3 Focus, CD 7):
  deal 20 AoE, reset one random ability, and reduce its own cooldown by 2.
- **Proposed tuning:** This kit can recursively accelerate itself. Exclude
  itself from its cooldown reset/reduction, and set a per-turn or per-combat
  limit on Focus refunds. Keep it as a rare engine only if it creates decisions
  about timing, not an automatic cooldown chain.

### Netrunner

#### Common

##### Neural Surge Band — Hackmage

- **Slot:** Head, 5% softcap. **Pulse Spike** (Hack, 1 Focus, CD 0): deal
  5 damage and apply Hacked. **Code Lash** (Hack, 2 Focus, CD 2): deal
  10 damage, +8 if target is already Hacked. Extra: +1 Focus regeneration
  when Hacking a Hacked target. **Neural Storm (Overdrive)** (3 Focus, CD 4):
  deal 15 AoE Hack damage, doubled against already-Hacked enemies.
- **Proposed tuning:** Focus refunds must be once per action and not per
  repeated hit. Set a clear Hacked duration; the Overdrive's doubled AoE should
  be a payoff for setup, not an unconditional 30-damage-per-enemy opener.

##### Circuit-Stitched Arm — Hackmage

- **Slot:** Arm, 7% softcap. **Data Lance** (Hack, 1 Focus, CD 1): deal
  8 damage and apply Hacked. **Static Spike** (Hack, 0 Focus, CD 2): deal
  4 damage to all Hacked enemies. Extra: first Hack each turn costs 0 against
  a Hacked target. **System Cascade (Overdrive)** (4 Focus, CD 5): repeat the
  last Hack used this turn on all Hacked enemies.
- **Proposed tuning:** This is a high-combo Common. Ensure Static Spike
  cannot itself trigger its free-Hack passive indefinitely, and clarify which
  Hacked enemies are eligible when the repeated Hack resolves. Start with
  narrow repeat rules rather than lowering the signature combo's damage.

##### Basic Drone Hub — Drone Support

- **Slot:** Torso, 5% softcap. **Deploy Gun Drone** (Hack, 2 Focus, CD 2):
  summon a drone that attacks for 5 each turn. **Ping Command** (Hack,
  0 Focus, CD 1): all drones immediately attack for half damage. Extra: +1
  drone capacity. **Drone Swarm (Overdrive)** (3 Focus, CD 4): summon two
  temporary drones for 2 turns; they attack immediately.
- **Proposed tuning:** A summon must have an explicit lifetime, target rule,
  and total damage budget. Keep the Common capacity bonus small and avoid
  letting the Overdrive's immediate attack plus two turns of attacks overwhelm
  a short Floor 1 combat.

##### Signal Booster Helm — Drone Support

- **Slot:** Head, 7% softcap. **Repair Protocol** (Hack, 1 Focus, CD 2): heal
  self or a drone for 8. **Command Sync** (Hack, 1 Focus, CD 1): drones gain
  +4 damage for 1 turn. Extra: drones gain +2 damage if the player Hacked this
  turn. **Core Uplink (Overdrive)** (3 Focus, CD 5): drones deal +100% damage
  and take an extra turn immediately.
- **Proposed tuning:** State whether Command Sync affects every drone attack
  that turn and whether the bonus stacks. Let the player choose the repair
  target. Limit Core Uplink to one extra action per drone.

##### Static Interference Band — Control

- **Slot:** Head, 5% softcap. **Static Field** (Hack, 1 Focus, CD 2): Hacked
  all enemies and reduce their damage by 20% for 1 turn. **Weak Pulse** (Hack,
  1 Focus, CD 1): deal 5 damage and apply Weakened for 2 turns. Extra: Hacked
  enemies gain 1 less Focus for 1 turn. **Jam Field (Overdrive)** (3 Focus,
  CD 5): Hacked enemies skip their next attack.
- **Proposed tuning:** Applying Hacked and damage reduction to every enemy is
  substantial for a Common. Test the one-turn window and make the Overdrive
  skip only an eligible attack (not a boss phase or passive). Avoid chain
  skipping through refreshes.

##### Scramble Torso — Control

- **Slot:** Torso, 6% softcap. **System Lag** (Hack, 2 Focus, CD 2): delay a
  Hacked target's abilities by 1 turn. **Feedback Loop** (Hack, 1 Focus,
  CD 2): reflect the next Hack/debuff aimed at the player. Extra: first
  debuffing Hack each turn grants 2 Block. **Blackout Surge (Overdrive)**
  (4 Focus, CD 5): Hacked enemies lose their next action and take 10 damage.
- **Proposed tuning:** Distinguish delaying an ability from skipping an enemy
  turn, and define the reflection target. Blackout Surge is powerful encounter
  control; make the 4-Focus price meaningful and give bosses an explicit
  resistance/partial-effect rule if required.

#### Uncommon

##### Surge Torso Rig — Hackmage

- **Slot:** Torso, 8% softcap. **Feedback Burn** (Hack, 2 Focus, CD 2): deal
  12 damage, apply Hacked, and take 4 self-damage. **Phase Cutter** (Hack,
  1 Focus, CD 1): deal 6 damage; if target is Hacked, remove one player debuff.
  Extra: +10% Hack damage versus Hacked targets. **Chain Pulse (Overdrive)**
  (3 Focus, CD 4): hit random Hacked enemies 5 times for 4 damage each.
- **Proposed tuning:** Define random-hit distribution, including whether one
  enemy can receive every hit. Keep the self-damage meaningful and make the
  debuff cleanse conditional on Hacked so each ability reinforces the same
  build.

##### Auxiliary Arm Array — Drone Support

- **Slot:** Arm, 8% softcap. **Deploy Shield Drone** (Hack, 2 Focus, CD 3):
  summon a drone granting 5 Block per turn. **Static Reinforce** (Hack,
  1 Focus, CD 2): all drones gain 5 HP and refresh their action. Extra: gain
  1 Block whenever a drone attacks. **Drone Fusion (Overdrive)** (4 Focus,
  CD 5): merge drones into a super-drone with triple damage and HP.
- **Proposed tuning:** "Refresh their action" can multiply a summon turn.
  Permit one refresh per drone per turn, and define the fused drone's duration
  and what happens to remaining drone actions. Test the passive in multi-drone
  builds.

##### Interference Arm — Control

- **Slot:** Arm, 8% softcap. **Lock Command** (Hack, 2 Focus, CD 3): Stun a
  Hacked enemy for 1 turn. **Static Chain** (Hack, 1 Focus, CD 2): deal
  4 damage and spread Hacked to adjacent targets. Extra: +1 turn to debuffs
  applied to Hacked enemies. **EMP Burst (Overdrive)** (3 Focus, CD 4): deal
  10 AoE Hack damage and apply Hacked + Weaken to all.
- **Proposed tuning:** Avoid duration extension applying recursively to
  permanent or boss debuffs. Restrict it to eligible player-applied statuses.
  Make Stun's boss interaction explicit; keep the multi-target Overdrive's
  damage modest if it also applies two statuses.

#### Rare

##### Hyperlink Boots — Hackmage

- **Slot:** Legs, 10% softcap. **Quick Inject** (Hack, 0 Focus, CD 0): reduce
  another Hack's cooldown by 1. **Arc Jolt** (Hack, 2 Focus, CD 2): deal
  8 AoE; if enemies are Hacked, Stun for 1 turn. Extra: first Hack each combat
  refunds 1 Focus. **Overclock (Overdrive)** (0 Focus, CD 6): reset all Hack
  cooldowns and gain +50% Hack damage this turn.
- **Proposed tuning:** Zero-cost cooldown acceleration plus a zero-cost reset
  is a high risk for infinite or near-infinite loops. Exclude Quick Inject
  from targeting itself, cap reset targets, and test Focus generation per turn.
  The Rare can be strong, but should not produce unlimited free Hacking.

##### Reinforced Pilot Legs — Drone Support

- **Slot:** Legs, 10% softcap. **Drone Recall** (Hack, 0 Focus, CD 1): heal
  all drones for 5. **Support Field** (Hack, 2 Focus, CD 3): allies including
  drones gain +2 damage and +5 Block for 2 turns. Extra: +1 drone capacity;
  drones start combat with a full action. **Skyfall Protocol (Overdrive)**
  (3 Focus, CD 6): drones self-destruct for current HP as AoE, then respawn at
  half HP.
- **Proposed tuning:** Set a maximum drone count and cap total self-destruct
  damage. The attack-and-respawn sequence is exciting but should have an
  explicit cost: consumed drone actions, a cooldown, or a temporary loss of
  drone capacity.

##### Pulse Dampener Boots — Control

- **Slot:** Legs, 10% softcap. **Redirect Circuit** (Hack, 0 Focus, CD 2):
  redirect the next single-target enemy attack to another Hacked enemy.
  **Neural Slow** (Hack, 2 Focus, CD 2): Hacked target and reduce ability
  triggers by 1 next turn. Extra: gain 1 Focus when disabling/redirecting an
  action. **Command Override (Overdrive)** (4 Focus, CD 6): control one Hacked
  enemy for 1 turn.
- **Proposed tuning:** Redirection needs a deterministic fallback if there is
  no other living Hacked target. Do not refund Focus for the same action more
  than once. Boss control should be partial (for example redirect or weaken)
  rather than granting full boss control.

### Riskrunner (Meatbag + Netrunner)

The design bible already identifies the following as Meatbag × Netrunner
hybrids. Under the agreed taxonomy, these are **Riskrunner**. Several duplicate
the current pool; they are not additional loot entries until the differences
are intentionally merged.

#### Common

##### Jury-Rigged Signal Jammer — existing concept; implemented variant

- **Slot:** Head, 4% softcap. **Pulse Scramble** (Hack, 1 Focus, CD 2): deal
  8 damage and apply Hacked for 2 turns. **Manual Override** (Buff, 0 Focus,
  CD 3): take 5 HP damage to gain 1 Focus next turn. Extra: first Hacked
  application each combat grants 5 Block.
- **Proposed tuning:** Use the implemented entry as the source of truth unless
  a deliberate variant is approved. Clarify the risk timing and first-Hack
  trigger, then add a short Hacked-target follow-up elsewhere in the pool so
  the setup has visible synergy.

##### Rusted Data Spike — existing concept; implemented variant

- **Slot:** Arm, 5% softcap. **Data Puncture** (Hack, 1 Focus, CD 1): deal
  8 damage and apply Hacked for 1 turn. **Rust Reverb** (Attack, 1 Focus,
  CD 3): deal 10 damage, +5 versus Hacked. Extra: +10% damage versus Hacked.
- **Proposed tuning:** Use the implemented entry as the source of truth.
  Validate that Hacked lasts until Rust Reverb can resolve; avoid duplicating
  the damage bonus in both the passive and action unless testing supports it.

#### Uncommon

##### EMP Slug Launcher

- **Slot:** Arm, 6% softcap. **EMP Shot** (Hack, 2 Focus, CD 3): deal 10 AoE
  and apply Hacked for 1 turn. **Capacitor Build-Up** (Buff, 0 Focus, CD 3):
  gain +15% Hack damage next turn and take 5 HP damage. Extra: Hacking 3+
  enemies in one action grants 1 Focus next turn.
- **Proposed tuning:** This is a broad setup move with a self-costing payoff.
  Check multi-target damage and Focus refunds together. If the AoE's Hacked
  duration is too short to create a choice, increase duration only after
  confirming enemies can act meaningfully during it.

#### Rare

##### Blackout Harness — existing concept; implemented variant

- **Slot:** Torso, 6% softcap; Overdrive augment. **Flash Overload** (Hack,
  1 Focus, CD 3): deal 10 damage and Hacked for 2 turns. **Feedback Barrier**
  (Defensive, 1 Focus, CD 3): gain 15 Block; below 50% HP heal 5.
  **Signal Blackout (Overdrive)** (2 Focus, CD 5): deal 20 AoE and Hacked
  for 2 turns; enemies already Hacked take +10. Extra: +10% Hack damage below
  50% HP.
- **Proposed tuning:** The current implemented numbers are listed above in the
  live-pool section. Treat that implementation as authoritative and do not
  count this description as a second augment.

##### Scrapper's Uplink Coil

- **Slot:** Legs, 0% softcap; Herculean augment. **Manual Reboot** (Buff,
  0 Focus, CD 4): heal 10% missing HP and gain +15% Hack damage for 2 turns.
  **Grapple Hack** (Hack, 1 Focus, CD 2): deal 8 damage; if target is Hacked,
  gain 1 Focus. **Meat Sync (Herculean)** (1 Focus, CD 5): heal 15% Max HP and
  gain +20% Hack damage for 3 turns; requires +20% Max HP. Extra: at ≤25% HP,
  gain 1 draw at turn start.
- **Proposed tuning:** This is an unusually broad sustain-plus-damage Rare.
  Define draw and the HP threshold, and consider making either the major heal
  or the long damage buff conditional. Keep the Max HP requirement tied to
  clear Meatbag investments.

### Chrome Titan × Meatbag (unnamed hybrid)

This is a distinct hybrid family from Riskrunner. The labels below remain
descriptive until a canonical archetype name is chosen.

#### Common

##### Jury-Rigged Exo-Arm — duplicate-name classification conflict

- **Slot:** Arm, 5% softcap. **Scrap Bash** (Attack, 1 Focus, CD 1): deal
  10 damage, +5 if the target is below 50% HP before the attack.
  **Welded Guard** (Defensive, 1 Focus, CD 2): gain 12 Block and take
  3 self-damage. Extra: dropping below 50% HP grants +10% damage for 2 turns.
- **Status:** The design bible places this named draft under Chrome Titan ×
  Meatbag, while the current data's legacy `Riskrunner` label implies the
  Riskrunner hybrid. This conflicts with the user's definition of Riskrunner
  as Meatbag + Netrunner; keep the implemented entry under Riskrunner for now
  and do not add a second copy without resolving the older draft's taxonomy.
- **Proposed tuning:** Merge the below-50%-HP passive wording with the live
  conditional rather than creating a second copy.

##### Chrome-Plated Shotgun Rig

- **Slot:** Torso, 8% softcap. **Scatter Burst** (Attack, 1 Focus, CD 2):
  deal 8 AoE, or 14 if exactly one enemy. **Quick Reload** (Buff, 0 Focus,
  CD 3): gain 1 Focus next turn and lose 5 HP. Extra: attack kills heal 5.
- **Proposed tuning:** A single-target bonus based on enemy count makes the
  item flexible. Define whether the kill heal triggers once per action and
  avoid granting both the Focus refund and kill heal on a single multi-kill
  without a per-combat limit.

#### Uncommon

##### Chrome Spine Stabilizer — design-bible variant of the implemented item

- **Slot:** Torso, 5% softcap. **Reflex Clamp** (Defensive, 1 Focus, CD 3):
  gain 15 Block, +10 more if HP is at least 75%. **Adrenal Surge** (Buff,
  0 Focus, CD 4): heal 10% missing HP and gain +15% damage for 2 turns.
  Extra: start combat with 5 Block per Chrome augment.
- **Status:** This is a concept variant of the implemented Chrome Spine
  Stabilizer in the live-pool Chrome Titan × Meatbag section, not a second pool
  entry.
- **Proposed tuning:** Choose one version of the high-HP Block bonus and one
  definition of its combat-start passive. Scale from *other* Chrome augments
  (or explicitly state that self-counting is intended) so equipping this one
  item does not create an accidental loop.

##### Cable-Jack Leg Servos

- **Slot:** Legs, 6% softcap. **Spring Kick** (Attack, 1 Focus, CD 1): deal
  9 damage; if player HP is below 50%, gain 5 Block. **Overclock Sprint**
  (Buff, 0 Focus, CD 3): gain +10% damage for 1 turn and draw 1, but lose
  5 HP. Extra: first self-damage each combat grants 1 Focus.
- **Proposed tuning:** The one-turn damage buff plus draw is strong tempo for
  zero Focus. Keep the 5 HP cost and make the draw effect's availability
  explicit. Limit the passive Focus trigger to once per combat.

#### Rare

##### Titan's Last Resort

- **Slot:** Arm, 8% softcap; Overdrive augment. **Emergency Plunge** (Attack,
  0 Focus, CD 3): lose 10% current HP and deal 20 damage. **Blood-Fueled
  Guard** (Defensive, 1 Focus, CD 2): gain Block equal to 25% of missing HP.
  **Chrome Rupture (Overdrive)** (2 Focus, CD 5): deal 35 AoE, take 10
  self-damage, and deal +15 if below 30% HP. Extra: an HP-cost ability makes
  the next Attack deal +5.
- **Proposed tuning:** Strongly communicates desperation. Define whether 10%
  current HP rounds up, set a minimum survivable HP cost if appropriate, and
  let the player see the resulting HP before confirming. Make the next-Attack
  bonus trigger once and expire at turn end.

##### Scavenged Control Harness

- **Slot:** Head, 0% softcap; Herculean augment. **Reroute Power** (Buff,
  0 Focus, CD 4): choose +15% damage for 2 turns or +15 Block; costs 5% current
  HP. **Discharge Blast** (Attack, 2 Focus, CD 4): deal 20 AoE and take
  10 recoil. **Iron Resolve (Herculean)** (1 Focus, CD 5): heal 15% Max HP
  and gain +25% damage for 2 turns; requires +20% Max HP. Extra: once per
  combat at ≤25% HP, gain 1 Focus and +15% damage until turn end.
- **Proposed tuning:** This bundles a choice, AoE, heal, damage buff, and
  low-HP trigger. Preserve the choice as its identity but ensure the two
  damage bonuses do not stack additively without a ceiling. Validate that
  "Herculean" remains a Max HP investment payoff, not an emergency heal on an
  otherwise unrelated build.

### Netrunner × Chrome Titan (hybrid name TBD)

#### Common

##### Neural Impulse Jack

- **Slot:** Head. **Impulse Hack** (Hack, 1 Focus, CD 2): deal 6 damage and
  apply Hacked. **Targeting Uplink** (Buff, 0 Focus, CD 3): gain +15% damage
  versus Hacked targets for 2 turns. Extra: first Hacked application each
  combat grants 1 Focus. **Synaptic Surge (Overdrive)** (2 Focus, CD 5):
  deal 12 damage to all Hacked enemies and cleanse debuffs.
- **Proposed tuning:** Clean setup/payoff. Ensure the Overdrive's cleanse is
  not a free all-purpose defense unless the Hacked-target requirement is
  reliable; avoid Focus generation on repeated applications.

##### Servo-Link Arm

- **Slot:** Arm. **Data Slash** (Attack, 1 Focus, CD 1): deal 9 damage, +5
  Block if target is Hacked. **Surge Pulse** (Hack, 1 Focus, CD 2): apply
  Hacked and +4 damage. Extra: damaging a Hacked enemy grants 2 Block.
  **Override Strike (Overdrive)** (2 Focus, CD 5): deal 20 damage, +10 if
  target is Hacked.
- **Proposed tuning:** Keep the damage and Block conditions visually distinct.
  Check whether +5 Block and +2 passive Block stack on the same Data Slash;
  if they do, lower one reward rather than altering the base attack.

#### Uncommon

##### Pulse Anchor Torso

- **Slot:** Torso. **Reactive Firewall** (Defensive/Hack, 1 Focus, CD 3):
  gain 12 Block; if attacked this turn, Hacked the attacker. **Reboot Protocol**
  (Buff, 1 Focus, CD 3): cleanse one debuff and gain +10% damage for 2 turns.
  Extra: blocking a Hacked enemy grants 3 Focus. **Core Pulse (Overdrive)**
  (2 Focus, CD 5): deal 10 AoE and apply Hacked to all enemies.
- **Proposed tuning:** A 3-Focus refund from blocking can exceed this action's
  cost. Limit to once per turn and only refund Focus if the player blocked a
  Hacked enemy's actual attack.

##### Data-Stabilizer Legs

- **Slot:** Legs. **Grounded Kick** (Attack, 1 Focus, CD 1): deal 8 damage,
  +4 AoE splash if target is Hacked. **Charge Conduit** (Buff, 0 Focus,
  CD 3): gain 1 Focus if 2+ enemies are Hacked. Extra: +10% damage while any
  enemy is Hacked. **Neural Cascade (Overdrive)** (2 Focus, CD 5): deal
  8 damage to all enemies and Hacked those not already affected.
- **Proposed tuning:** Define whether Charge Conduit can refund its own
  activation cost (it costs zero) and whether Hacked application from the
  Overdrive triggers other passives. Limit Focus to once per use.

#### Rare

##### Hyper-Conductive Arm

- **Slot:** Arm. **Shock Lance** (Attack, 1 Focus, CD 1): deal 10 damage,
  or 15 versus Hacked. **Static Disruptor** (Hack, 1 Focus, CD 2): apply
  Hacked and reduce enemy damage by 25% for 1 turn. Extra: +10% critical
  chance versus Hacked. **Circuit Breaker (Overdrive)** (2 Focus, CD 5):
  deal 25 damage to one Hacked enemy, remove Hacked, and heal 10.
- **Proposed tuning:** Removing Hacked as part of the payoff makes sequencing
  matter, but the heal and high damage can make it an all-purpose finisher.
  Keep the Hacked requirement, and test the heal at a fixed amount against
  Max HP-scaling alternatives.

##### Neural Exo-Core

- **Slot:** Torso. **Feedback Loop** (Hack, 1 Focus, CD 3): apply Hacked to
  all enemies above 75% HP. **Power Redirect** (Defensive, 0 Focus, CD 3):
  convert 25% of current Block into bonus damage for the next Hack. Extra:
  gain 1 Focus when Hacking 3+ enemies in one turn. **Brainstorm Barrage
  (Overdrive)** (2 Focus, CD 6): deal 8 damage to all enemies, then repeat
  once for each Hacked enemy.
- **Proposed tuning:** Bound the number of repeats and snapshot Hacked enemies
  before the first hit to avoid self-amplifying repeats. Keep Power Redirect's
  damage conversion tied to Block actually held when the player activates it.

### Legacy Chrome Titan / Netrunner concepts

These earlier proposals have no confirmed rarity assignment or final archetype
taxonomy. Keep them outside the weighted 70/25/5 pool until reviewed.

#### Rarity not specified — Chrome Titan concepts

##### Targeting HUD

- **Slot:** Head, 5% softcap. **Target Lock** (0 Focus, CD 1): Marked for
  2 turns; target takes +15% damage. **Pulse Scan** (1 Focus, CD 2): reveal
  intent and reduce Focus by 1 if the target is Chrome-based. Extra: +5% crit
  versus Marked. **Auto-Target Cascade (Overdrive, triggered):** deal 30% of
  Max HP to all Marked enemies and remove Marked.
- **Proposed tuning:** Percent Max HP AoE can trivialize bosses. Reserve that
  effect for a tightly capped high-tier item or replace it with fixed damage
  that scales by rarity; specify whether the scan reveals intent before enemy
  selection.

##### Reinforced Plating

- **Slot:** Torso, 12% softcap. **Brace** (0 Focus, CD 2): gain 25 Block and
  cleanse one debuff. **Anchor Pulse** (1 Focus, CD 3): reduce incoming damage
  by 30% for 1 turn. Extra: +10% base damage reduction.
  **Immovable Bastion (Overdrive, triggered):** gain 75 Block and debuff
  immunity for 1 turn.
- **Proposed tuning:** Multiple passive/active mitigation layers can nullify
  enemy damage. Choose one durable passive baseline and make Bastion's Block
  appropriate to the current Floor 1 enemy damage budget.

##### Overdrive Core

- **Slot:** Torso, 10% softcap. **Chrome Surge** (1 Focus, CD 2): gain
  +1 Strength and +1 Focus, take 5% Max HP damage. **Stabilize Systems**
  (0 Focus, CD 3): remove one Corruption and heal 8% HP. Extra: +10% Overdrive
  charge rate. **System Break (Overdrive, triggered):** refresh all cooldowns
  and gain +3 Strength and Focus for 2 turns.
- **Proposed tuning:** This is an engine with self-damage and broad cooldown
  reset. Exclude Overdrives from the refresh unless explicitly intended, define
  Corruption and Strength, and cap temporary Focus generation.

##### Hydraulic Fist

- **Slot:** Arm, 8% softcap. **Piston Punch** (1 Focus, CD 0): deal 12 physical
  damage and apply 1 Vulnerable. **Crushing Swing** (2 Focus, CD 2): deal
  22 damage and reduce target Strength by 1. Extra: +10% melee damage.
  **Titan Smash (Overdrive, triggered):** deal 50 damage and Stun all normal
  enemies for 1 turn.
- **Proposed tuning:** Tune the 50-damage/Stun Overdrive against boss and
  mini-boss separately; normal enemies may be valid full-control targets.
  Specify a lower boss effect rather than allowing full boss Stun by default.

##### Integrated Cannon

- **Slot:** Arm, 10% softcap. **Chrome Burst** (1 Focus, CD 1): deal 16 AoE
  and apply Burn 2. **Piercing Beam** (2 Focus, CD 3): deal 30 damage,
  ignoring 50% Block. Extra: +15% ranged damage. **Pulse Saturation
  (Overdrive, triggered):** deal 45 AoE and apply Burn 4 to all.
- **Proposed tuning:** This package has strong AoE and single-target answers.
  Treat the Overdrive as a major charge spender; review whether the extra Burn
  damage exceeds the damage of other rare packages over its full duration.

##### Stabilizer Pistons

- **Slot:** Legs, 6% softcap. **Stabilize** (0 Focus, CD 2): gain +1 Dodge
  and 10 Block. **Chrome Sprint** (1 Focus, CD 2): gain +2 Speed and remove
  one Slow. Extra: +10% Dodge at ≤50% HP. **Titan Step (Overdrive,
  triggered):** gain +3 Speed/Dodge and apply 1 Weak to all.
- **Proposed tuning:** Define Dodge and Speed as concrete combat rules before
  balancing. Keep this as a defensive/initiative tool rather than another
  damage package.

##### Propulsion Boosters

- **Slot:** Legs, 6% softcap. **Rocket Dash** (1 Focus, CD 0): deal 14 damage
  and Knockback. **Ignition Jump** (1 Focus, CD 2): gain +1 Speed and Burn
  adjacent enemies. Extra: immune to Root. **Jet Barrage (Overdrive,
  triggered):** deal 30 AoE, apply Burn 3, and gain +2 Speed.
- **Proposed tuning:** Define adjacency and Knockback for the single-target
  combat layout. Make Root immunity apply only to the status's defined
  movement/action restriction.

#### Rarity not specified — Netrunner concepts

##### Neural Spikejack

- **Slot:** Head, 5% softcap. **Mind Jab** (Hack, 1 Focus, CD 0): deal
  8 psychic damage and Disorient (−20% accuracy) for 1 turn. **Ping Sweep**
  (Hack, 1 Focus, CD 2): reveal intent and reduce one random Hack cooldown
  by 1. Extra: first Hack each combat costs 0. **Brainstorm Surge (Overdrive):**
  deal 20 psychic damage split randomly and gain 1 Focus per enemy hit.
- **Proposed tuning:** Cap Focus at 1 per use, even if multiple enemies are
  hit. Define whether reducing a cooldown to zero makes it usable immediately.

##### Ghostlink Visor

- **Slot:** Head, 5% softcap. **Ghostlink** (Hack, 1 Focus, CD 1): copy the
  last enemy buff to the player if applicable. **Echo Tap** (Hack, 0 Focus,
  CD 3): next Hack repeats at 50%. Extra: every third Hack refunds 1 Focus.
  **Neural Cascade (Overdrive):** hijack active enemy buffs and redistribute
  them randomly.
- **Proposed tuning:** Limit copied buffs to a curated list and define the
  repeat target/rounding for Echo Tap. Avoid copying boss-phase immunity or
  permanent effects.

##### Ghoststep Circuits

- **Slot:** Legs, 5% softcap. **Ghoststep** (Utility, 0 Focus, CD 2): gain
  +1 Dodge and cleanse one debuff. **Signal Shift** (Hack, 1 Focus, CD 3):
  next Hack costs 0 and its cooldown is reduced by 1 on use. Extra: cleanse
  the first debuff received each combat. **Phase Jump (Overdrive):** become
  untargetable for 1 turn and gain 2 Focus.
- **Proposed tuning:** Define how untargetability interacts with AoE and
  unavoidable attacks. Keep the Focus gain to a safe cap and do not let Signal
  Shift reduce its own cooldown recursively.

##### Tracebreak Runners

- **Slot:** Legs, 5% softcap. **Burst Step** (Utility, 1 Focus, CD 0): gain
  +2 Dodge this turn. **Tracebreak** (Hack, 1 Focus, CD 2): remove all
  Lock-On and Disorient one enemy (−20% accuracy). Extra: cleansing a debuff
  restores 1 Focus. **Firewall Shatter (Overdrive):** cleanse the player and
  deal 15 psychic damage to buffed enemies.
- **Proposed tuning:** Define Lock-On and Disorient; limit the Focus refund to
  one per action. The Overdrive should snapshot which enemies are buffed before
  damage resolves.

##### Splice Injector

- **Slot:** Arm, 5% softcap. **Data Lance** (Hack, 1 Focus, CD 0): deal
  10 psychic damage and apply +10% Vulnerability for 1 turn. **Overclock Pulse**
  (Hack, 1 Focus, CD 2): reduce all Hack cooldowns by 1. Extra: applying
  Vulnerability grants 1 Focus. **Data Storm (Overdrive):** deal 12 psychic
  AoE, Disorient all, and reset Hack cooldowns.
- **Proposed tuning:** Global cooldown reduction plus reset plus refund is a
  possible infinite chain. Limit each effect to one eligible ability and
  exclude the current move and all Overdrives from the reset.

##### Hijack Gauntlet

- **Slot:** Arm, 5% softcap. **Hijack Command** (Hack, 1 Focus, CD 1): take
  control of one enemy buff for 1 turn. **Signal Spike** (Attack, 0 Focus,
  CD 2): deal 6 psychic damage and apply Lock-On. Extra: Lock-On makes the
  next Hack against that target deal +25%. **Neural Override (Overdrive):**
  steal all buffs from one enemy and deal 20 psychic damage.
- **Proposed tuning:** Define buff theft and exclude boss phase effects,
  immunities, and persistent encounter flags. Limit Lock-On to a single
  follow-up Hack.

##### Ghostgrid Core

- **Slot:** Torso, 8% softcap. **Firewall Surge** (Hack, 1 Focus, CD 1):
  gain a barrier equal to 20% Max HP for 1 turn. **Data Sync** (Hack,
  1 Focus, CD 3): duplicate the last Hack used this combat. Extra: first Hack
  each combat applies Lock-On. **System Purge (Overdrive):** cleanse all
  debuffs on self/allies and deal 25 psychic damage to all enemies.
- **Proposed tuning:** Define whether duplicated Hacks repeat Focus costs,
  random rolls, and one-time triggers. Treat the ally cleanse and AoE as the
  major Overdrive package; don't also make Data Sync free.

## Cross-cutting playtest plan

### Proposed Floor 1 paths

| Path | Early signpost | Follow-up payoff | Main tradeoff |
|---|---|---|---|
| Meatbag: Grit / Max HP | Iron Will Plating, Pulse-Bound Gauntlet | Herculean moves; Meat Crown | Invest in Max HP and accept slower setup |
| Meatbag: Redline / low-HP brawler | Low-HP damage and HP-cost actions | Rusted Runner Boots; Jury-Rigged Exosleeve | Damage/Focus gained now costs future safety |
| Meatbag: Field alchemy / sabotage | Scrap Goggles concept | Gadgeteer's Gloves or Satchel of Tricks; Bomb-Runner Boots | Strong burst is limited by item supply |
| Chrome Titan: Burst / execute | Neural Impact Driver concept | High-Pressure Striker; Momentum Stabilizers | Focus hungry; bonus stacking can erase ordinary enemies |
| Chrome Titan: Turtle / retaliation | Impact Echo Helm concept | Counterweight Gauntlets; Reflective Stabilizers | Slow fights; vulnerable to status/attrition |
| Chrome Titan: Overdrive engine | Synapse Booster concept | Flux Gauntlet; Kinetic Feedback Actuators | Can loop if cooldown and Focus refunds are uncapped |
| Netrunner: Hackmage / exploitation | Neural Surge Band or Circuit-Stitched Arm concepts | Surge Torso Rig; Hyperlink Boots | Setup windows and Focus management |
| Netrunner: Drone operator / support | Basic Drone Hub concept | Auxiliary Arm Array; Reinforced Pilot Legs | Needs defined drone action limits |
| Netrunner: Control / counter-hacking | Static Interference Band concept | Interference Arm; Pulse Dampener Boots | Bosses need partial-control rules |
| Riskrunner (Meatbag + Netrunner) | Bloodwire Relay concept; live Signal Jammer requires cap review | EMP Slug Launcher; Scrapper's Uplink Coil | Must choose timing between staying safe and spending HP |
| Chrome Titan × Meatbag (unnamed hybrid) | Impact Graft concept; Chrome Spine Stabilizer | Cable-Jack Leg Servos; Titan's Last Resort | Block/HP conversion and final hybrid name unresolved |
| Netrunner × Chrome Titan (unnamed hybrid) | Lattice Breach concept | Pulse Anchor Torso; Neural Exo-Core | Consuming Hacked for a payoff competes with keeping it active |

These are signposts, not guaranteed combos. A single augment should be useful
enough to take without its full set; multiple matching drops should make the
build more distinctive rather than mandatory.

### Rarity-cap interaction

The current playtest prototype caps the number of **regular** abilities by
rarity (Common 1, Uncommon 2, Rare 3) and exposes Herculean/Overdrive abilities
in addition. This is a separate rule from loot rarity. Before adopting it as a
permanent content rule:

- Ensure any one-ability Common still communicates its whole role.
- Do not hide a setup ability while exposing only the payoff, or vice versa.
- Re-run ability counts after the design-only concepts become real data.
- Consider explicitly marking a kit's "core" regular ability if authored order
  is not enough to preserve its intended playstyle.

### Minimum balance telemetry for playtests

The target benchmarks are still being developed. For each offered augment,
record:

- Whether it was selected, declined, or replaced, and at which floor.
- Equipped time in floors/encounters, including whether its abilities were
  used.
- Damage, Block, healing, Focus generated/spent, HP self-paid, status turns,
  cooldown reductions, and enemies/actions denied.
- Player HP and run outcome at acquisition and replacement.
- Which other augments formed the build, so a strong synergy is not mistaken
  for a strong standalone item.

Compare these results by rarity and archetype before tuning individual values.
Do not treat pick rate alone as power: a niche item may be correctly rare, and
a highly chosen item may simply be the only coherent option presented.

## Open decisions to revisit

1. **Rarity mix:** Floor 1 weights are set to Common 70%, Uncommon 25%, Rare
   5%, Divine 0%. Confirm whether these apply to every augment reward source
   or only the general pool.
2. **Brands:** The in-world company names and visual identities are not
   established for all entries. Current metadata often stores an archetype in
   `brand`; do not infer a corporation from it.
3. **Hybrid taxonomy:** Riskrunner is Meatbag + Netrunner. The Chrome Titan ×
   Meatbag concepts still lack an agreed hybrid archetype label.
4. **Ability cap:** Decide whether to retain the reversible rarity-cap
   playtest. Documented caps restrict regular abilities; special moves are
   additive.
5. **Combat benchmarks:** Enemy HP/damage, typical encounter length, Focus
   economy, and expected healing remain playtest targets, not fixed balance
   constraints.
6. **Rules requiring definitions before numeric tuning:** critical hits,
   Vulnerable, Stagger, Shellcracked, Clarity, Waking Dream, Fleshrot,
   Rustburn, Scorched, Lattice Shell, drones, draw, Dodge, Speed, Strength,
   Lock-On, Disorient, Root, cooldown-0 timing, and boss status resistance.
7. **Pool size:** Several concepts duplicate implemented names. Merge variants
   before adding them to the weighted loot pool; do not inflate effective
   rarity counts through duplicates.
