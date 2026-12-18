<div align="center">
  <h1><a href="https://civ2027.com/"><img src="assets/wordmark.svg" alt="Civilization: AI 2027" width="680"></a></h1>
  <p><strong>One civilization. Five endings.</strong></p>
  <p>
    <a href="#requirements"><img src="assets/badges/playtest.svg" alt="Experimental playtest" width="60" height="20"></a>
    <a href="#requirements"><img src="assets/badges/gathering-storm.svg" alt="Requires Gathering Storm" width="108" height="20"></a>
    <a href="LICENSE"><img src="assets/badges/license.svg" alt="License: MIT" width="82" height="20"></a>
  </p>
  <p><a href="https://civ2027.com/">Explore the mod</a> · <a href="#install">Install</a> · <a href="INSTALL.md">Install with your agent</a></p>
  <p><img src="assets/landing.gif" alt="A sailboat on a bay between sunlit gardens and an industrial port under storm clouds." width="720"></p>
</div>

A ready-to-install experimental mod for **Civilization VI: Gathering Storm**.
Research Applied AI, Agentic AI, AGI and SI, build compute infrastructure, and
choose among five new victories: Machines of Loving Grace, Situational Awareness,
The Intelligence Curse, The Velvet Cage and The Long Accord.

**Not affiliated with Firaxis.**

**Read the original [AI 2027](https://ai-2027.com/) scenario.** Thank you to Daniel
Kokotajlo, Scott Alexander, Thomas Larsen, Eli Lifland, and Romeo Dean for
imagining how the race to superintelligence might unfold.

We also thank the authors whose work inspired each ending.

| Original work | Authors | Ending |
| --- | --- | --- |
| [Machines of Loving Grace](https://darioamodei.com/essay/machines-of-loving-grace) | Dario Amodei | Machines of Loving Grace |
| [Situational Awareness](https://situational-awareness.ai/) | Leopold Aschenbrenner | Situational Awareness |
| [The Intelligence Curse](https://intelligence-curse.ai/) | Luke Drago and Rudolf Laine | The Intelligence Curse |
| [Gradual Disempowerment](https://gradual-disempowerment.ai/) | Jan Kulveit, Raymond Douglas, Nora Ammann, Deger Turan, David Krueger, and David Duvenaud | The Velvet Cage |
| [AI 2040: Plan A](https://ai-2040.com/) | Thomas Larsen, Romeo Dean, Brendan Halstead, Eli Lifland, Ryan Greenblatt, and Daniel Kokotajlo | The Long Accord |

## Requirements

- Civilization VI with the Gathering Storm expansion.
- Windows for this playtest distribution. The package includes Windows-specific
  art; compatibility with macOS and Linux has not been verified.
- A new campaign. Saves from earlier versions are not compatible; keep the
  matching older mod to continue them. Adding or removing this mod during an
  existing game is unsupported.

Build Datacenter, Protein Farm and MegaBuilding districts, power a Datacenter
Core and train four generations of AI. Enable City 01: Awakening under Game Modes
to play as City 01. The 30 recruitable units include the Service Replicant,
R.I. Peacekeeper Model 800, three submarine generations and the holographic
performer 2P4C. City 01 fields its own Zero One Archon and can pursue its
Ascendant ending.

Quantum Computing unlocks the Quantum Datacenter. Chip Terafab opens the
Frontier Wafers and Verified Silicon projects. City projects and protocols
include the Turing Test, protein folding and Universal Basic Compute. The mod
includes eight World Wonders and 32 Historic Moments.

An early Envoy to City 01 prevents hostile Ascendancy. Once City 01 has
mobilized, its takeover countdown can continue after an Envoy arrives. Three
Envoys and a Recognition Compact or Inspection can de-escalate the crisis.

## Install

1. Close Civilization VI. Download this repository using **Code → Download ZIP**,
   or clone it. Extract the download into a temporary folder.
2. Find your game's user-data **Mods** directory. On Windows it is normally under
   **Documents / My Games / Sid Meier's Civilization VI / Mods**. Use your actual
   Documents location, including any folder redirection.
3. Copy just the **AI2027** folder into Mods. The final layout must be
   `Mods/AI2027/AI2027.modinfo`; do not copy the outer repository folder.
4. Open Civilization VI and enable **AI 2027: Intelligence Victory** in
   **Additional Content**.
5. Start a new **Gathering Storm** game and enable the AI 2027 victories you want.

For an update, back up the existing AI2027 folder outside Mods before replacing
it. Do not merge different versions or change other mods, settings or saves.
No compiler, package manager or executable installer is needed.

Use the [installation guide](INSTALL.md) for step-by-step installation and verification.

## Verify the download

`distribution-manifest.json` lists every file inside AI2027 with its size and
SHA-256 digest. Check the downloaded and installed files against this list.
Checksums detect incomplete or damaged copies; they are not an independent
signature of authenticity. Record the GitHub commit to identify your version.

## Begin the AI race

Research **Electricity**, build a **Datacenter** and its **Datacenter Core**,
and supply 6 Power. After researching **Computers**, spend 800 Production and
6 Compute on **Train Applied AI** at Standard speed. That city becomes your
lead laboratory. Open the **Intelligence**
report near the upper-right game controls to inspect your program and available
choices. The AI race replaces the space race by default. You can re-enable the
Science Victory in Advanced Setup; other victory paths remain available.

## Troubleshooting and removal

If the mod does not appear, check the folder layout and required expansion.
For loading errors, inspect the first relevant entries in `Database.log`,
`Modding.log` and `Lua.log`. Remove personal information before sharing excerpts.
Try a new game with other gameplay and UI mods disabled to isolate conflicts.

To remove the mod, close the game and remove only its AI2027 folder, or restore
your previous backup. Preserve other mods and saves. A campaign using this mod
may require that same version to continue.

## License

All original code, documentation and artwork included in this distribution are
licensed under the [MIT License](LICENSE). Keep the copyright and license notice
with copies and modifications.

This is an independent fan project, not an official Firaxis expansion. Civilization
VI and third-party names, trademarks and assets loaded from the installed game
remain the property of their respective rights holders; the MIT license does not
grant rights to them. No endorsement or affiliation is implied.
