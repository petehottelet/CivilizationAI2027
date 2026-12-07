<div align="center">
  <h1><a href="https://civ2027.com/"><img src="assets/wordmark.svg" alt="Civilization: AI 2027" width="680"></a></h1>
  <p><strong>One civilization. Five endings.</strong></p>
  <p>
    <a href="#requirements"><img src="assets/badges/playtest.svg" alt="Experimental playtest" width="60" height="20"></a>
    <a href="#requirements"><img src="assets/badges/gathering-storm.svg" alt="Requires Gathering Storm" width="108" height="20"></a>
    <a href="LICENSE"><img src="assets/badges/license.svg" alt="License: MIT" width="82" height="20"></a>
  </p>
  <p><a href="https://civ2027.com/">Explore the mod</a> · <a href="#install">Install</a> · <a href="INSTALL.md">Install with your agent</a></p>
</div>

A ready-to-install experimental mod for **Civilization VI: Gathering Storm**.
Research Applied AI, Agentic AI, AGI and SI, build compute infrastructure, and
choose among five new victories: Machines of Loving Grace, Situational Awareness,
The Intelligence Curse, The Velvet Cage and The Long Accord.

**Not affiliated with Firaxis.**

## Requirements

- Civilization VI with the Gathering Storm expansion.
- Windows for this playtest distribution. The package includes Windows-specific
  art; compatibility with macOS and Linux has not been verified.
- A new campaign. Saves from earlier versions are not compatible; keep the
  matching older mod to continue them. Adding or removing this mod during an
  existing game is unsupported.

Gameplay systems are experimental. Full campaign balance and native gameplay
validation remain in progress. The final roster contains **30 units**: 6 Applied AI, 6 Agentic AI, 9 AGI and
9 SI, including three submarine generations, with original artwork and custom
animated models. Visual checks and campaign balance remain experimental.

This playtest adds Datacenter and Protein Farm districts, an orbital Datacenter
addition, Domestic Robots, Autonomous Vehicles, Solar Roofs, Encryption Broken,
and expanded Recursive Self-Improvement bonuses. Powered Datacenter cities can
recruit unlocked AI units; a Cyberdyne license enables Cyberdyne designs across
the civilization. The Domestic Robots building replaces the Replicant unit.

Advanced Logistics Drone provides robotic field repair at Agentic AI. SI Nanobot
swarm replaces Wraith, DR3DD Android has sealed-visor armor, and the T-800 uses a
three-figure infantry squad. The final portraits include the crested Vanguard and
updated Light Infantry. Replicant and SI Vanguard are absent from recruitment.
City 01, infrastructure and unit models include updated geometry and animations.
Their appearance still needs fresh-game visual verification.

Chip Terafab unlocks the Frontier Wafers and Verified Silicon projects. First Silicon has new Historic Moment artwork. CAT-9 has an articulated armored head with pupil-free violet lenses. 2P4C tours as a holographic performer, and ADI Swarm fills the heavy-bomber slot.

This version adds Quantum Computing and the Quantum Datacenter, optional research
breakthroughs and protocols, powered city upgrades, and four more world wonders.
Synthetic Cinema is now one of the city upgrades. A City 01 that no human
civilization acknowledges can turn hostile and pursue its own ending, with the Zero
One Archon as its exclusive unit.

**Known issue:** sending an Envoy to City 01 after it turns hostile stops it from
winning until you reach a Compact or Inspection. It stays hostile in the meantime.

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

Research **Electricity** to build a **Datacenter**, then research **Computers**.
Build a **Campus Research Lab** and a powered **Compute Center**, then complete
**Train Applied AI**. Open the **Intelligence**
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
