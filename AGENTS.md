# HUDModLoader

- `hudmenu/scripts`: vanilla `hudmenu.swf` decompiled with FFDec, plus the mod changes listed in `BUILDING.md`. Every other file there is vanilla output; don't hand-edit it.
- `hudmodloader/scripts`, `HUDTools/scripts`: sources for `hudmodloader.swf` and `hudtools.swf`. Their build is not documented. Releases reuse the SWFs from the previous release.
- `Config File/hudmodloader.ini`: the default mod list shipped in release zips.
- `tools/AddClass.java`: adds a new AS3 class to a SWF, which `ffdec -importScript` can't do.

To update for a new game version, or to build and package a release, follow `BUILDING.md`. Release artifacts (`dist/`, `*.zip`, `*.ba2`) stay out of Git.
