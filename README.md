# Starting a new addon from this template

On GitHub, click **Use this template → Create a new repository**. Set the owner to **ICC-Addons**, name the repo after your addon (for example `BagCounter`), and make it **Public**. Then clone it and work through this list.

**Rename `MyAddon` everywhere.** WoW only loads an addon when its folder name and its `.toc` file name match exactly.
- [ ] Rename `MyAddon.toc` and `MyAddon.lua` to your addon's name.
- [ ] In the `.toc`, fill in `Title`, `Notes`, `Author` and `Version`, rename `MyAddonDB`, and update the `.lua` file name at the bottom.
- [ ] In `.pkgmeta`, change `package-as: MyAddon` to your addon's name.
- [ ] In the `.lua` file, rename `MyAddonDB`, `SLASH_MYADDON1`, `SlashCmdList.MYADDON` and `/myaddon`.
- [ ] Build any windows with the shared theme in `Theme.lua` (see the comment at the top of `MyAddon.lua`). Keep `Theme.lua` identical to the copy in the other ICC-Addons, so they all look the same.
- [ ] Replace this README with your own, using the outline below.
- [ ] Add your addon to the list on the ICC-Addons profile page (the `.github` repo, file `profile/README.md`).

**To test in game,** copy your addon's folder into `World of Warcraft\_forever_\Interface\AddOns\` and type `/reload`.

**To release a version,** bump `## Version:` in the `.toc`, commit, then tag and push:
```
git tag v1.0.0
git push origin v1.0.0
```
GitHub builds the zip and puts it on the repo's **Releases** page. CurseForge uploads are added later.

---

# My Addon

**One line about what the addon does.**

A short paragraph on what problem it solves and how it works.

Version 0.1.0 · By **YourName** · Made for WoW Forever (interface 16001)

## Installing

1. Download the zip from the **Releases** page and unzip it.
2. Copy the **`MyAddon`** folder into:
   ```
   World of Warcraft\_forever_\Interface\AddOns\
   ```
   It should end up as `...\Interface\AddOns\MyAddon\MyAddon.toc`.
3. Start the game (or type `/reload`), and check that **My Addon** is ticked in the AddOns list.

## Commands

| Command | What it does |
|---|---|
| `/myaddon` | Show the current status |
| `/myaddon on` · `/myaddon off` | Turn the addon on or off |
| `/myaddon config` | Open the settings window |
