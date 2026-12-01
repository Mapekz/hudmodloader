# Updating hudmenu for a new game version

`hudmenu/scripts` is the vanilla `interface/hudmenu.swf`, decompiled with FFDec, plus a small set of mod changes. To update, decompile the old and new vanilla SWFs with the same FFDec version and reapply the mod changes to the new tree. Then build by importing only the mod classes into the new vanilla SWF.

Commands are fish syntax.

## Inputs

- **NEW**: the vanilla `hudmenu.swf` for the target version.
  - PTS: `~/dev/fo76/Data/<YYYYMMDD>/interface/hudmenu.swf` from the latest snapshot. `create_esm_archive.sh` copies it from the Playtest install.
  - Live: extract it from `/mnt/apps/Fallout 76/Data/SeventySix - Interface.ba2`.
- **OLD**: the vanilla `hudmenu.swf` that the repo currently matches, which is the version from the last "Updated for game version …" commit. Until live updates, that's the live install. When the update is a live patch, copy OLD out of the live `SeventySix - Interface.ba2` before Steam installs the patch, because the patch overwrites it. In that case, put the saved copy at `$W/old/interface/hudmenu.swf` instead of running the first `ba2 extract` in step 1.
- **Version number**: `strings -el Fallout76.exe | grep -A1 '^FileVersion$'` in the matching install folder.

## Tools

| Tool | Notes |
|---|---|
| `ffdec` | 26.5.0 was used for 1.7.28.11. Use the same version for every decompile in one update. |
| `java` | Runs `tools/AddClass.java` against FFDec's jars. |
| `ba2` | From FO76-Tools, via `~/.local/bin`. |
| `7z` | `zip` is not installed. |
| playerglobal | `/mnt/data/Downloads/ffdec/flashlib/playerglobal32_0.swc`. FFDec's configured path `/opt/apache-flex-sdk/...` does not exist. |

## 1. Set up a scratch directory

```fish
set W /tmp/hudmenu-update
set REPO ~/dev/fo76/hudmodloader
set PG /mnt/data/Downloads/ffdec/flashlib/playerglobal32_0.swc
mkdir -p $W/old $W/new
ba2 extract --out $W/old --filter '*hudmenu.swf' "/mnt/apps/Fallout 76/Data/SeventySix - Interface.ba2"
cp ~/dev/fo76/Data/<YYYYMMDD>/interface/hudmenu.swf $W/new/hudmenu.swf
```

The filter also extracts `babylonhudmenu.swf` and `powerarmorhudmenu.swf`. Ignore them.

## 2. Decompile both SWFs with the same FFDec

```fish
ffdec -exportembed -export script $W/dec-old $W/old/interface/hudmenu.swf
ffdec -exportembed -export script $W/dec-new $W/new/hudmenu.swf
find $W/dec-old $W/dec-new -name '*.as' -exec sed -i 's/\r$//' '{}' +
```

- `-exportembed` produces the `[Embed(source="/_assets/assets.swf", symbol=…)]` lines and `_assets/assets.swf` that the repo uses.
- FFDec writes CRLF line endings and the repo uses LF, hence the `sed`.
- Don't use the snapshot's `interface/extracted/` scripts. They come from a different FFDec version and produce false diffs.

## 3. Confirm the baseline

```fish
diff -rq $W/dec-old/scripts $REPO/hudmenu/scripts
```

The output should list only the mod files: `HUDMenu.as`, `HUDRightMeters.as` and `fl/motion/MotionBase.as` differ, and `HUDModUserEvent.as` exists only in the repo. If hundreds of files differ, mostly in `symbolNNNN` numbers, OLD is the wrong version.

If FFDec was upgraded since the last update, a few other files can also differ in decompiler output only, such as dead `break` statements, loop forms or whitespace. Check that those diffs don't change behavior. Step 4 replaces them with the current decompiler's output. The 1.7.28.11 update did this for `EncounterMeter.as`, `HUDActiveEffectsWidget.as`, `HUDAnnounceEventWidget.as`, `HUDQuestTrackerObjective.as`, `PetNameplate.as` and `Shared/AS3/PerkVaultBoyContainer.as`.

## 4. Reapply the mod changes to the new vanilla tree

```fish
cp -r $W/dec-new/scripts $W/merged
for f in HUDMenu.as HUDRightMeters.as fl/motion/MotionBase.as
    set p $W/(basename $f .as).patch
    diff -u $W/dec-old/scripts/$f $REPO/hudmenu/scripts/$f > $p
    patch --no-backup-if-mismatch -d $W/merged $f < $p
end
cp $REPO/hudmenu/scripts/HUDModUserEvent.as $W/merged/
```

Fix any failed hunks by hand and delete the `.rej` files. Builds can rename locals and arguments. 1.7.28.8 (PTS) and 1.7.28.11 (live) ship without local names (`param1`, `_loc3_`), so the `ProcessUserEvent` hunk failed and had to be rewritten. The following list is the full set of mod changes. Use it as the reference when a hunk fails.

- **`HUDMenu.as`**
  - Adds imports for `Loader`, `UncaughtErrorEvent`, `URLRequest`, `ApplicationDomain`, `LoaderContext`, `TextField`, `TextFieldAutoSize` and `TextFormat`.
  - Removes the `[SWF(...)]` metadata line.
  - Adds the fields `__SFCodeObj`, `modLoader` and `errorMessage`.
  - The constructor starts with `this.__SFCodeObj = new Object(); this.displayFormat();`.
  - The constructor ends by loading `hudmodloader.swf` into `ApplicationDomain.currentDomain` with an uncaught-error handler.
  - Adds the methods `uncaughtErrorHandler`, `displayFormat`, `calcColor` and `displayError`.
  - In `ProcessUserEvent`, `dispatchEvent(new HUDModUserEvent(<event name arg>,<pressed arg>));` goes immediately after the handled flag is declared. Use this build's argument names; in 1.7.28.11 that's `param1,param2`.
- **`HUDRightMeters.as`**
  - Imports `flash.events.Event`.
  - Changes `PercentIndefiniteShow` from `const` to `var`.
  - Dispatches `HUD::HungerFadedIn` and `HUD::HungerFadedOut` after the `rollOn` and `rollOff` calls in the fade functions. Thirst and Feral get the same events.
  - Adds `SetPercentIndefiniteShow(param1:Number)`.
- **`fl/motion/MotionBase.as`**
  - Adds a `default:` label before `_loc13_ = _loc11_;` in the property switch.
  - This fixes a decompiler error in the source only. The vanilla bytecode is already correct, so the file is never imported. If vanilla `MotionBase` itself changes, check the fix again.

Check the result:

```fish
diff -rq $W/dec-new/scripts $W/merged
```

Exactly three files should differ, and `HUDModUserEvent.as` should exist only in `merged`.

## 5. Update the repo sources

```fish
rsync -a --delete --checksum $W/merged/ $REPO/hudmenu/scripts/
git -C $REPO add -A hudmenu
git -C $REPO diff --cached -M --stat
```

Most of the diff is renumbered `symbolNNNN` values and renamed `HUDMenu_fla/*_NNN.as` files.

## 6. Build hudmenu.swf

```fish
mkdir -p $W/import/_assets
cp $W/merged/HUDMenu.as $W/merged/HUDRightMeters.as $W/import/
cp $W/merged/_assets/assets.swf $W/import/_assets/
java -cp "/usr/share/java/ffdec/ffdec.jar:/usr/share/java/ffdec/lib/*" $REPO/tools/AddClass.java $PG $W/new/hudmenu.swf $W/merged/HUDModUserEvent.as $W/step1.swf
and ffdec -config playerLibLocation=$PG -importScript $W/step1.swf $W/hudmenu.swf $W/import
```

- Import only the three mod classes, never the whole tree. The rest of the SWF stays as vanilla bytecode.
- `ffdec -importScript` replaces existing classes but skips new ones without reporting it. That's why `HUDModUserEvent` is added first with `AddClass.java`, which makes the same FFDec library call as the GUI's "Add class" action. Adding it first also means `HUDMenu` compiles against a class that exists. `AddClass.java` exits non-zero and writes nothing unless the SWF gains exactly one new class definition that isn't an interface, so running it twice or on the wrong file can't leave a duplicate or partial output. The `and` stops the import when it fails, so a leftover `step1.swf` from an earlier run is never used.
- If you see "Boolean is not an existing type", FFDec can't find `playerglobal.swc`. Passing `-config` together with a command applies the setting to that run only and does not save it.

## 7. Verify the build

```fish
ffdec -exportembed -export script $W/dec-built $W/hudmenu.swf
find $W/dec-built -name '*.as' -exec sed -i 's/\r$//' '{}' +
diff -rq $W/dec-new/scripts $W/dec-built/scripts
grep -n 'HUDModUserEvent' $W/dec-built/scripts/HUDMenu.as
```

- Only `HUDMenu.as` and `HUDRightMeters.as` may differ, and `HUDModUserEvent.as` should exist only in the build. Stop if anything else changed.
- When you compare `dec-built` with `merged`, the expected differences are recompile artifacts: `Number(NaN)`, the retained `[SWF(...)]` line, `!x` instead of `Boolean(!x)`, and `MotionBase`.
- The build is deterministic. With the same inputs and FFDec version, the output has the same hash. Rerunning the 1.7.28.11 procedure produced `hudmenu.swf` with SHA-256 `cf1ac6509b225c0368f0c1f12aa8d208e9c18985fa02555a505c11de891401d5`.

## 8. Package

```fish
set V <version>
set OUT $REPO/dist/$V-TEST
mkdir -p $W/stage/interface $W/prev $W/zip $OUT
cp $W/hudmenu.swf $W/stage/interface/
cp $W/hudmenu.swf $OUT/
ba2 extract --out $W/prev <previous release>/HUDModLoader.ba2
cp $W/prev/interface/hudmodloader.swf $W/prev/interface/hudtools.swf $W/stage/interface/
ba2 create --from $W/stage --compress store $OUT/HUDModLoader.ba2
cp $OUT/HUDModLoader.ba2 "$REPO/Config File/hudmodloader.ini" $W/zip/
cd $W/zip; and 7z a -tzip -mx=9 $REPO/HUDModLoader-$V-TEST.zip HUDModLoader.ba2 hudmodloader.ini
```

- The BA2 must be named `HUDModLoader.ba2`, be of type GNRL and contain `interface\hudmenu.swf`, `interface\hudmodloader.swf` and `interface\hudtools.swf`.
- `--compress store` matches earlier releases. SWFs are already compressed.
- `hudmodloader.swf` and `hudtools.swf` don't depend on the game version, so reuse them from the previous release. If `hudmodloader/scripts` or `HUDTools/scripts` changed, rebuild them first (see "Rebuilding hudmodloader.swf and hudtools.swf") and stage those instead.
- Ship the INI from the repo, not your local copy.
- Pre-releases get the `-TEST` suffix. Don't commit `dist/` or the zip files.

## 9. Verify the package

```fish
mkdir -p $W/verify; and cd $W/verify
unzip -o $REPO/HUDModLoader-$V-TEST.zip
ba2 extract --out ba2x HUDModLoader.ba2
sha256sum ba2x/interface/*.swf $W/hudmenu.swf $W/stage/interface/*.swf
```

Each SWF extracted from the BA2 should have the same hash as its source.

## 10. Check for changes that break other mods

```fish
for d in dec-old dec-new
    cd $W/$d/scripts
    grep -roE 'public (static )?(var|function|const) (get |set )?[A-Za-z_0-9]+' --include='*.as' --exclude-dir=HUDMenu_fla . | sort -u > $W/$d.api
end
comm -23 $W/dec-old.api $W/dec-new.api
```

The output lists public members that were removed. For example, 1.7.28.11 removed `HUDMenu.QuestTracker`. Mention these in the release notes.

## 11. Test in game and commit

Load the BA2 in the matching client, then commit with the message `Updated for game version <V>`.

## Rebuilding hudmodloader.swf and hudtools.swf

`hudmodloader/scripts` builds `hudmodloader.swf`, and `HUDTools/scripts` builds `hudtools.swf`. Rebuild them only when those sources change. Otherwise reuse the previous release's SWFs as step 8 describes.

The build works the same way as `hudmenu.swf`. Import the scripts into the previous release's SWF, which supplies the timeline and assets.

```fish
set W /tmp/hudmodloader-rebuild
set REPO ~/dev/fo76/hudmodloader
set PG /mnt/data/Downloads/ffdec/flashlib/playerglobal32_0.swc
mkdir -p $W/prev
ba2 extract --out $W/prev <previous release>/HUDModLoader.ba2
ffdec -config playerLibLocation=$PG -importScript $W/prev/interface/hudmodloader.swf $W/hudmodloader.swf $REPO/hudmodloader/scripts
ffdec -config playerLibLocation=$PG -importScript $W/prev/interface/hudtools.swf $W/hudtools.swf $REPO/HUDTools/scripts
```

- Both commands must exit 0 without `SEVERE` lines. A compile error makes the command fail and names the file and line.
- `-importScript` skips classes that the previous SWF doesn't contain. Add each new class with `tools/AddClass.java` first, as step 6 does for `HUDModUserEvent`.

Verify by decompiling the previous and rebuilt SWFs and comparing them:

```fish
for n in hudmodloader hudtools
    ffdec -exportembed -export script $W/dec-prev-$n $W/prev/interface/$n.swf
    ffdec -exportembed -export script $W/dec-built-$n $W/$n.swf
end
find $W -name '*.as' -exec sed -i 's/\r$//' '{}' +
diff -ru $W/dec-prev-hudmodloader/scripts $W/dec-built-hudmodloader/scripts
diff -ru $W/dec-prev-hudtools/scripts $W/dec-built-hudtools/scripts
```

The diff should show your source changes plus compiler artifacts only. The shipped SWFs were compiled with Adobe's compiler, and FFDec's compiler emits slightly different bytecode, so a rebuild never matches the previous bytes. The artifacts look like `int(int(x))` becoming `int(x)`, `Number(Number(x))` becoming `Number(x)`, `NaN` becoming `Number(NaN)`, and dropped parentheses around ternaries. Rebuilding the 1.7.28.11 release SWFs from unchanged sources produced only these differences.

Then copy `$W/hudmodloader.swf` and `$W/hudtools.swf` into `$W/stage/interface/` in step 8 in place of the previous release's copies.
