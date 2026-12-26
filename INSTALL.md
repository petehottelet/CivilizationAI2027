# Install AI 2027 for Civilization VI

The mod requires Civilization VI with the Gathering Storm expansion. The custom 3D artwork in this distribution is compiled for Windows.

Use the files and manifest from the same repository snapshot. The [latest release](https://github.com/petehottelet/CivilizationAI2027/releases/latest) may be older. For that version, download **AI2027-IntelligenceVictory-playtest.zip** and its **.sha256** file, verify the ZIP against that checksum and follow the instructions for that release.

1. Close Civilization VI. On the [repository's main branch](https://github.com/petehottelet/CivilizationAI2027/tree/main), choose **Code → Download ZIP**. Extract it to a temporary directory and open the folder containing `distribution-manifest.json`.
2. Locate **Documents / My Games / Sid Meier's Civilization VI / Mods** on Windows. If OneDrive or another service redirects Documents, use the location the game actually uses. Compatibility with macOS and Linux is unverified.
3. For an update, move the old **AI2027** folder and its add-ons, including any separate First Peacekeeper installation, to a backup outside **Mods**. Keep your saves and other mods in place.
4. Copy **AI2027** directly into **Mods**. Check for `Mods/AI2027/AI2027.modinfo`. The first Model 800 Historic Moment is included.
5. For animated unit portraits, copy **UnitPortraits** beside **AI2027**. Check for `Mods/UnitPortraits/UnitPortraits.modinfo`.
6. For each installed folder, check the file paths, byte counts and SHA-256 digests against the extracted `distribution-manifest.json`. Record the commit or ZIP revision so you can identify your version.
7. Start Civilization VI. In **Additional Content**, enable **AI 2027: Intelligence Victory**. If you installed **UnitPortraits**, enable **AI 2027: Animated Unit Portraits** too.
8. Start a new **Gathering Storm** game. Choose from six AI victories in **Advanced Setup**. For **The Republic of Machines**, keep **Machine Rights** enabled.

For assisted installation, confirm the folder layout and checksum result. Report whether the game showed the enabled mod. If you only have filesystem access, leave in-game activation for the player.

### See the first Model 800

Research **Robotics**, reach **General Intelligence** and build a **Cyberdyne Research Lab** to unlock the manufacturing license. Keep a **Datacenter** powered and train an **R.I. Peacekeeper Model 800**. The first civilization to complete training earns +3 Era Score. Open **Historic Moments** to revisit the illustrated card.

To use static artwork for **The First Peacekeeper**, turn off **Historic Moment Reveal Animation** under **Options** → **Interface**.

### Check the unit portraits

Select one of the 31 AI 2027 units and open its Civilopedia entry. With **AI 2027: Animated Unit Portraits** enabled, the portrait should move in both views. To return to static unit portraits, disable this add-on in **Additional Content**.
