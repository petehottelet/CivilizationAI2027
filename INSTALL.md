# Install AI 2027 for Civilization VI

The mod requires Civilization VI with the Gathering Storm expansion. The custom 3D artwork in this distribution is compiled for Windows.

1. Close Civilization VI and download **AI2027-IntelligenceVictory-playtest.zip** and its **.sha256** checksum from the [Latest Release](https://github.com/petehottelet/CivilizationAI2027/releases/latest) (do not use **Code → Download ZIP**). Verify the ZIP's SHA-256 digest against the release notes or `.sha256` file, then extract it to a temporary directory. [Public mod repository](https://github.com/petehottelet/CivilizationAI2027)
2. Locate the game's **Mods** folder. On Windows, the usual location is **Documents / My Games / Sid Meier's Civilization VI / Mods**. If Documents is redirected, use the folder that the game actually uses.
3. For an update, move your existing **AI2027** folder and any **Model800Moment** or **UnitPortraits** folders to a backup location outside **Mods**. Keep your saves and other mods in place.
4. Copy the extracted **AI2027** folder into **Mods**. Check that the mod file is directly inside it at `Mods/AI2027/AI2027.modinfo`.
5. To add the first Model 800 Historic Moment and animated artwork, copy **Model800Moment** from the same download beside **AI2027**. Its mod file should be at `Mods/Model800Moment/Model800Moment.modinfo`.
6. To animate selected units and their Civilopedia portraits, copy **UnitPortraits** beside **AI2027**. Check for `Mods/UnitPortraits/UnitPortraits.modinfo`. You can install either add-on or both.
7. For each folder you installed, verify that its files match the paths, byte counts and SHA-256 digests in the downloaded distribution manifest. Record the repository commit or ZIP revision so you can identify the installed version. [Distribution manifest](https://github.com/petehottelet/CivilizationAI2027/blob/main/distribution-manifest.json)
8. Start Civilization VI. In **Additional Content**, enable **AI 2027: Intelligence Victory**. Enable **AI 2027 — The First Peacekeeper** for **Model800Moment** and **AI 2027: Animated Unit Portraits** for **UnitPortraits** if installed.
9. Start a new **Gathering Storm** game. Choose from six AI victories in **Advanced Setup**. For **The Republic of Machines**, keep **Machine Rights** enabled.

For assisted installation, confirm the folder layout and checksum result. Report whether the game showed the enabled mod. If you only have filesystem access, leave in-game activation for the player.

### See the first Model 800

With the add-on enabled, research **Robotics**, reach **General Intelligence** and build a **Cyberdyne Research Lab** to unlock the manufacturing license. Keep a **Datacenter** powered and train an **R.I. Peacekeeper Model 800**. The first civilization to complete training earns +3 Era Score. Open **Historic Moments** to revisit the illustrated card.

To use static artwork for the first Model 800 add-on, turn off **Historic Moment Reveal Animation** under **Options** → **Interface**.

### Check the unit portraits

Select one of the 31 AI 2027 units and open its Civilopedia entry. With **AI 2027: Animated Unit Portraits** enabled, the portrait should move in both views. To return to static unit portraits, disable this add-on in **Additional Content**.
