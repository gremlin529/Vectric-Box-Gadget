## Changelog

Changes made to the Simple Box Creator gadget on the `users/hardiagithub/...` branches, newest first. Commit hashes are given where available.

### 2026-12-17 (no dogbones in the dividers' half-lap notches)

Branch `users/hardiagithub/lap-no-dogbones`, off `users/gremlin/Validation` (`c0fab40`, 12.8 RC2 + review fixes).

- **Half-lap notches of the dividers without dogbones**
  Where dividers cross they are notched halfway, and each notch runs `DividerGrooveRunOn` past the middle, so the crossing divider's corner never reaches the notch's inside corners. Still, wherever the dividers were dogboned (Dovetail, Dogbones on, and finger dividers always) those corners got a dogbone too - a small hole cut into the divider for nothing. The divider builders now keep those corners on the face (`face.lap_corners`, `DividerLapCorners` in Dividers.xlua; moved along in `TransformFace`), and `CreateDogboneProfile` / `BuildOffsetDogboneContour` (Dovetails.xlua) take an optional list of corners to leave plain. Everything else - the box joints, dovetails and the dividers' own fingers - is dogboned as before.

### 2026-12-12 (releases/12_8, PR #110 review fixes)

Fixes for the Copilot review on PR #110. None of these has been run in VCarve yet. Most only show with dividers spaced unevenly, so check them in the V13 Assembled preview with one divider moved off centre.

- **Divider slot outlines kept with "vectors only"** (not yet run in VCarve)
  With no toolpaths, the bit isn't checked against the divider slots. If it was wider than them, no slot tool path fitted, and `AddDividerSlotVectors` (Dividers.xlua) returned before putting the slot outlines on the Box layer. The outlines now always go on.

- **Grooved dividers: no grooves in a dovetail box's Fingers bottom / lid** (not yet run in VCarve)
  That bottom or lid is turned over to fit the walls' angled tails, so its cut face is on the outside, and the groove would have been pocketed there. `DividerJoints` now gives it no groove, and the divider no tongue into it; the divider just stands on the bottom / stops under the lid. Flat / Inset panels keep their grooves. The preview matches. New `DividerPanelCutFromOutside` (Dividers.xlua), the same test as `PanelCutFromOutside` in Assembly.xlua.

- **Along dividers: Front / Back slots and grooves were mirrored on box-joint boxes** (not yet run in VCarve)
  `EndX` (in `AddDividerSlotsToFaces`) always ran Front's x from Left, which is only right for dovetail ends (cut from the outside). Box-joint ends are cut inside face up, so Front runs from Right and Back from Left, as in `FacePlacement` (Assembly.xlua).

- **Dovetail box with a Fingers bottom / lid: divider slots at the wrong end** (not yet run in VCarve)
  That bottom or lid is turned over, so its drawing's y runs the other way from the usual: Front at y = depth on the bottom, at y = 0 on the lid. The across slots and the along dividers' finger slots now go through the new `PanelY`, which flips them for that case.

- **Moulding / Ball nose finger edges: material too thin for the bit is refused** (not yet run in VCarve)
  The rails are pulled back from each finger's inside corner by `G_mouldingRailInsideTrim` (half) cutting-bit diameters. With material no thicker than that (e.g. 1/8" stock, 1/4" bit), every rail was dropped and the parts were cut out with the finger edges never machined. The dialog now says so (DisplayDialog.xlua).

- **AGENTS.md** now says, as CLAUDE.md does, that a Fingers bottom or lid on a dovetail box is cut from its outside face.

### 2026-12-11

- **Moulding toolpaths through the V13 API: finger edges too, and a switch** (not yet run in VCarve)
  New `G_useMouldingApi` in `Simple_Box_Creator_dev.lua` (default true), effective on version 13 and later (`UsesMouldingApi`, Helpers.xlua). Off, or on older versions, the dovetails get the fluting toolpath and the finger edges the template, as before.
  - **Finger edges:** with it on, Moulding and Ball nose no longer load `Finger Moulding.ToolpathTemplate`. Each sheet's "Finger Moulding" toolpath is made from the same rails and profile by `CreateFingerMouldingToolpath` (FingerSides.xlua), before that sheet's cutouts, so they aren't held back. The check for a missing template is skipped.
  - **Settings:** the same as the dovetail moulding, from the shared `CreateMouldingToolpathFromSelection` (Helpers.xlua): Vary Stepover and the automatic boundary offset on, sharp corners and ramping off.
  - **Bit:** the box's bit at `G_fingerMouldingStepover` (10% of its diameter). Ball nose finishes with its own bit and stepover.
  - **Area clearance tool:** off when there is only one bit (dovetails and Moulding). With Ball nose it is the box's cutting bit, leaving `G_mouldingRoughingAllowance` (0.1 bit diameters) for the ball nose. It replaces `G_dovetailMouldingRoughingAllowance`.

- **Individual / Assembled: an empty starting sheet is used** (not yet run in VCarve)
  When the sheet the gadget starts on has no objects and no toolpaths, it takes one of the parts and is renamed after it, instead of being left over empty. It takes the first part cut from the full material thickness, because new sheets copy the starting sheet. If there is none, it takes the last part. `ActiveSheetIsEmpty` and `SheetRenameUnique` are new in SheetArrangement.xlua, `SheetMayHaveToolpaths` in FingerSides.xlua. Version 13 counts the objects on the sheet (`SheetEntry.ObjectCount`); on older versions every layer in the job has to be empty. If the sheet can't be renamed, a new one is made as before.

- **Assembled: can't switch to the Assembly View when done**
  The V13 API has no call for it. `SimulationManager:ShowSimulation` shows the toolpath preview, and `VectricJob:CaptureView` only writes a picture of the assembly to a file.

- **Machining & Layout: wider fields**
  The Allowance, Part Spacing and Clamping Margin boxes and the Dogbones, Sheet handling and Part Layout dropdowns are 20px wider (115px; `stylesheets/layout-css-8.css`, and 105px in the page's IE7-only style, where padding and borders come on top). The Joint Widths boxes (Dovetail Angle, Side / Lid / Bottom joints) get the same 115px labels and boxes (new `joint-widths` class), so they line up with the Machining & Layout ones. The Joint Widths panel is now titled **Joints**, since it holds the Dovetail Angle too. Not yet checked in IE7 (mshta).

- **Dovetails: socket walls cut by a moulding toolpath on VCarve 13** (not yet run in VCarve)
  On version 13 and later (`IsV13OrLater`, new in Helpers.xlua, by `GetAppVersion`; Assembly.xlua uses it too) the fluting vectors and "Fluting Dovetails" toolpath are replaced by a "Dovetail Moulding" toolpath (`ToolpathManager:CreateMouldingToolpath`, Dovetails.xlua). Each socket wall gets a rail on "Dovetail Rails", running with the material on its right, from `G_dovetailRailEdgeExtension` bit diameters past the edge to `G_dovetailRailDeepTrim` short of the socket's bottom, `G_dovetailMouldingClearance` (the flutes' 0.02) into the material. The profile on "Dovetail Profile", left of the job, is one line from the rail (through) up to thickness / tan(angle) into the material, so the wall gets the dovetail angle with any bit. One profile and toolpath per thickness and angle on a sheet. The cutting bit does it alone, with no clearance pass. Vary Stepover is on (`VaryStepover`), which gave a smoother wall in VCarve. There is no diagonal dogbone flute: the passes run along the wall, so each one reaches the socket's bottom. If the toolpath can't be made, a message gives the reason and the vectors stay. Older versions keep the flutes.
  - **To check in VCarve:** that the profile's low end is taken as the rail side (as with the Finger Profile arc), that the wall slopes the right way, and whether the bit cuts past the rails' ends (the deep trim assumes it reaches one radius past).

- **Moulding: Finger Clearance in the gaps at the ends of an edge** (not yet run in VCarve)
  `FingerClearanceLines` (FingerSides.xlua) left out the gaps between a part's corner, or a strip such as the sliding lid's, and the first or last finger of an edge. Those inside corners then stopped the parts going together. Any finger base corner without a line now gets one (`EndGapLine`). It runs along the floor of that gap: the outline span that leaves the corner at right angles to the finger, away from it. It is offset and extended like the other clearance lines, on the same layer and toolpath.
  - **Where the floor ends in another inside corner** (the outline turns back out towards the edge, e.g. the sliding lid's strip): both corners need clearing, so the line runs the whole floor.
  - **Where the floor runs out to the part's outside corner:** only the finger's own corner, where the parts' fingers meet, needs clearing. The line is then `G_fingerClearanceEndGapLength` bit diameters long (1.0, never longer than the gap), not out to the corner. The outlines come from the new `GetAllFingerSideOutlines` (CreateFaces.xlua), passed in through `AddFingerClearance`. The span walk uses `GetHeadPosition` / `GetNext`, which VCarve 12 has too.

- **Grooved dividers on a dovetail box: no grooves in Front / Back** (not yet run in VCarve)
  With dovetails, Front and Back are cut from their outside face, so the grooves for the along dividers ended up on the outside. Found in the assembly. `DividerAlongFloats` (Dividers.xlua) is true for Grooved dividers with dovetail joints, and then:
  - `DividerJoints` treats Front / Back as not jointed, so they get no grooves and the along dividers get no tongues there.
  - `MakeGroovedDividerFace` makes the along dividers the Clearance shorter at each end, as Loose insert does. They stand up by half lapping with the across dividers, which keep their grooves in Left / Right, the bottom and the lid.
  - `ValidateDividers` requires at least one across divider: Direction Along alone is an error. The clearance is checked as for Loose insert, against the along dividers' notches only (`DividerLooseMaxClearance` takes an axis).
  - The page shows the Clearance box in this case too, with an updated tooltip. The isometric view draws the along dividers short of Front / Back, with no groove in Back.

- **Assembly: sliding lid / bottom shown slid out**
  A Grooved lid or bottom is placed 2/3 of the box depth out through the Back (`G_assemblySlideOut` in Assembly.xlua), so the inside of the box can be seen.

- **Dovetails: "AddObject needs a CadObject" on a sheet without dovetail sockets**
  `AddFlutingVectorsForFaces` (Dovetails.xlua) made a fluting group for every face, including faces with an empty `flute_sockets` table (dividers; a lid or bottom without dovetail sockets). An empty group gives no CadObject, so `AddObject` failed. Seen with Assembled, where such a face has a sheet of its own. Such faces are now skipped, and a nil group is never added. A sheet with nothing to flute simply gets no Fluting toolpath.

- **Sheet handling: Assembled (VCarve 13 and later)** (not yet run in VCarve)
  A fourth Sheet handling choice. Each part goes on its own sheet, as with Individual. After all toolpaths are made, every part's sheet is simulated with `SimulationManager:AddSheetToAssembly`, which also removes the waste. Each part is then placed where it belongs in the box with `AssemblyManager:AddPiece`, and the pieces are grouped as "Simple Box". The box sits at the origin, or to the right of anything already in the assembly. New file `Assembly.xlua`, added to `Release.config.json`.
  - **Placement:** `TransformFace` carries two points of each part's drawing through the layout (`frame_o` / `frame_x`). The mesh is matched to the outline by their centres, and the top of the mesh is taken as the face the part is cut from. Each part's drawing is mapped into the box using the gadget's existing conventions (see the header of Assembly.xlua) and turned into a `Matrix3D` with `PointAlignmentTransform`.
  - **Assumptions:** Front and Back are taken to be cut from their inside face, so their x runs from Right / Left. With dovetails they are cut from their outside face instead.
  - **Availability:** offered on version 13 and later, decided by `GetAppVersion()` in `AssemblyAvailable()`. The new calls are checked when the assembly is built, and a missing one is named in the message. A `HasMember` check against the class hid the option on VCarve 13. The page takes the option out when Lua reports it unavailable (hidden `AssemblyAvailable` field). A saved Assembled falls back to Individual on older versions (`SheetHandlingForHost`).
  - **Problems:** the whole step runs under `pcall`. Any part that could not be simulated or placed is listed in one message, and the sheets and toolpaths stay.
  - The page's script still compiles under JScript (ES3). Not checked in mshta.

### 2026-12-10

- **Machining & Layout alignment**: aligned its edit fields and dropdowns with Sheet handling, and made the dropdown styling consistent.
- **Sheet handling**: replaces Fit to single sheet with Single, As needed and Individual. Individual makes a uniquely named sheet for every part, including dividers, using each part's material thickness; the starting sheet is left untouched. Moulding profiles remain on each sheet with rails. Existing checkbox settings and exported settings are migrated. Needs verification in VCarve.

### 2026-12-09

- **Zoom Level startup error**
  VCarve 13 showed empty dropdowns because the dialog registered them without adding their choices through `AddDropDownListValue`. All dropdowns now register their choices in the same order as the HTML, using the Vectric API. Their change handlers are attached separately from Vectric's, and the page reads option text rather than Vectric's numeric option values. The blind-finger option keeps its original value when removed and restored. A Zoom Level dropdown with no selected option selects Auto before it is read. Needs verification in VCarve.

### 2026-12-08 (moulding finger edges)

Branch `users/gremlin/Moulding`.

- **Moulding: how far Finger Clearance reaches into the fingers** (trial, not yet run in VCarve)
  New global `G_fingerClearanceIntoFingers` in Simple_Box_Creator_dev.lua sets how far the Finger Clearance cut reaches sideways into the finger on each side of the gap, times the cutting bit diameter. The default of 0.5 keeps the old cut: the line runs side to side and the bit's radius cuts past each end. At 0.25, for example, each end of the line comes in by a quarter of a bit diameter. At 0 the bit stops flush with the finger sides. A line that would come out no longer than zero is left out. `FingerClearanceLines` / `AddFingerClearance` take the end extension, which is (value − 0.5) × bit diameter. Checked offline.

- **Moulding: "Finger Rail", "Finger Profile" and the "Finger Moulding" template**
  The one rail layer and profile layer are renamed from "InsideOut Rail" / "InsideOut Profile" to **Finger Rail** / **Finger Profile**. The template loaded is now `Templates\Finger Moulding.ToolpathTemplate`, which picks its rails and profile from those two layers by name and makes a "Finger Moulding" toolpath. The geometry is unchanged. `InsideOut.ToolpathTemplate` and `OutsideIn.ToolpathTemplate` are no longer used, but still sit in Templates and so still go into a release. README updated.

- **Finger sides follow the allowance**
  The finger sides used for the roundover and the moulding rails were drawn where the outline is, but the cutout makes every edge come out the allowance further in. They are now moved first (`ApplyFingerSideAllowance`, FingerSides.xlua, called in `CreateBoxToolpaths`). Each side moves the allowance into the material: the two sides of a finger towards each other, the sides of a socket apart. Its ends move the allowance towards the base, since the edge comes in and the throat goes deeper. Checked offline against Dovetails.xlua's finger drawing for fingers and sockets. Not yet run in VCarve.

- **Moulding: one rail layer, one profile, one template** (trial)
  Both directions of rail now go on the "InsideOut Rail" layer. They still run opposite ways, so the one "InsideOut Profile" arc (180 degrees, 90 clockwise) and `InsideOut.ToolpathTemplate` do every finger side. This was tried by hand in VCarve first. The "OutsideIn Rail" / "OutsideIn Profile" layers and their contents are no longer made, and `OutsideIn.ToolpathTemplate` is no longer loaded (it stays in Templates). The sheet check only looks for the one moulding toolpath per sheet. README updated.

- **Moulding: Finger Clearance** (trial, not yet run in VCarve)
  A new "Finger Clearance" layer gets a line across the throat of each gap between fingers. That is every socket, and every gap between two neighbouring fingers on the same edge, but not the gaps at the ends of an edge. The line is set out from the throat towards the edge by `G_fingerClearanceOffset` times the cutting bit diameter: 1.0, after 0.5 put it half a bit diameter too close to the throat in VCarve. A "Finger Clearance" profile cuts ON the lines with the cutting bit, `G_fingerClearanceDepth` (0.5) times its diameter deep. Both live in Simple_Box_Creator_dev.lua. It is made per sheet before the parts are cut out (`AddFingerClearance` / `FingerClearanceLines`, FingerSides.xlua), with either Moulding choice, using the finger sides after the allowance. `CreateFingerSideToolpath` takes the toolpath name for this.

### 2026-12-04 (moulding finger edges)

Branch `users/gremlin/Moulding`.

- **README: user guide** (2026-12-05)
  The short "How to use it" section is now a full guide put together from this changelog and the commit history: quick start, dialog colours, Box vs Dovetail and the Dogbones choices (Normal / Roundover Bit / Moulding / Ball nose), joint widths and layout, Faces To Machine and "Create joints to un-checked faces", every lid / bottom type with the Grooved panel options and grips, dividers (grid, locks, Fingers / Blind fingers / Grooved / Loose insert), tools, saving / Export / Import, and the dialog options. It also spells out the limitations in one place: no Blind fingers or Dogbones choice on a dovetail box, no Front groove for a Grooved bottom / lid on a dovetail box unless the flip sheet is used, and no Back groove ever. The contributor and release sections are unchanged.

- **Merged the old `users/gremlin/Moulding` (capital M) branch**
  GitHub had both `users/gremlin/Moulding` and `users/gremlin/moulding`; Windows can't keep the two apart, so VS Code kept showing changes to sync. The capital-M branch's two Copilot Autofix commits are merged in: importing settings now starts from the Dogbones dropdown's current choice (`OnLuaButton_ImportSettings`), and the roundover empty-sheet check was already here. The capital-M branch is then deleted on GitHub.

- **Dogbones: "Moulding (Ball Nose)" is now "Ball nose"**
  The longest Dogbones choice was cut off in its 95px dropdown. Widening the dropdown (and narrowing its label) was tried and backed out; the choice is now called "Ball nose" instead, which fits at the usual size. It is saved as before (`fingerEdgeMethod = "MouldingBallNose"`), so saved defaults and exported settings are unaffected. The tool button under Tools still reads "Ball Nose".

- **Finger edges are cut before the parts are cut out**
  With no dogbones, the moulding toolpaths now come before the cutouts, so the parts can't move while their finger edges are cut. The templates are only loaded once every sheet is made (in `main`), so with either Moulding choice `CreateBoxToolpaths` hands back each sheet's cutouts (`pendingCutouts`) instead of making them. `main` makes them on their own sheets after the moulding toolpaths, also if the templates fail to load. The roundover toolpath was already made before the cutouts (with the vectors) and is unchanged. Not yet run in VCarve.

- **Part Layout: Best Fit / Horizontal / Vertical**
  The Part Layout dropdown now reads Best Fit, Horizontal and Vertical instead of Auto, Normal and Rotated (tooltip too). `options.partLayout` still holds "Auto" / "Normal" / "Rotated", so the registry, exported settings and SheetArrangement.xlua are unchanged; `PartLayoutToDialog` / `PartLayoutFromDialog` (DisplayDialog.xlua) translate, also for imported settings. Not checked in VCarve.

- **Divider Options: the explanation is the header's tooltip**
  The paragraph at the top of the open Divider Options card ("Dividers run across the width ...") is gone. Its text is now the tooltip of the Divider Options header, followed by "Click to fold or unfold this section". The fold code used to replace every section header's tooltip with that hint; it now keeps a header's own tooltip and adds the hint after it. The "Top view - Back at the top ..." caption above the divider grid drawing is gone too: it is now the drawing's tooltip (`#DividerGridBox`). The size boxes in it keep their own tooltips. Not checked in mshta.

- **Blind fingers: "Finger length" label no longer runs into its box**
  It had the same 72px no-wrap width as the shorter Top inset / Clearance labels. It now has its own `divider-fl-label` class, 108px wide. Normal flow, so the IE7 zoom applies. Not checked in mshta.

- **Merged `users/hardiagithub/loose-insert`** (loose divider insert, blind divider fingers, dividers on their own, roundover depth notice; see its section below)
  Both branches had made divider slots always dogboned and removed the dividers' finger sides. The merge keeps loose-insert's `MakeDividerFace` and this branch's `IsFingerDividerFace`, so the dividers' own cutouts stay dogboned too (Fingers, Blind and Loose insert dividers; Grooved ones not). The empty roundover toolpath guard comes from `AddFingerSideRoundover` (FingerSides.xlua). The Dogbones dropdown change also calls the new `updateRoundoverDepthNotice`.

- **Dogbones: Moulding (Ball Nose)** (trial, not yet run in VCarve)
  A fourth choice in the Dogbones dropdown. It makes the same rails, profiles and moulding toolpaths as Moulding, but the toolpaths are cut with a bit of their own, picked on a new **Ball Nose** row under Tools. That row shows only for this choice, like the roundover row. The bit is swapped into every toolpath the templates create, whatever `G_mouldingUseBoxTool` says, with the bit's own stepover rather than the template's (`CreateFingerSideMouldingToolpaths`, new `moulding_tool` argument). The picker lists ball nose, end mill and radiused end mill bits (`AddToolPickerValidToolType` once per type; without any, it showed no bits at all). One that isn't a ball nose turns its name yellow (the notice colours) with the warning as its tooltip (`WarnMouldingTool`, set by `OnLuaButton_DimensionsChanged`; the page now also polls this bit's name). OK lists it with the other warnings and goes ahead. No bit picked is an error, as with the roundover bit. The profile radius (the quarter arc) and the rail trim still come from the cutting bit, on purpose: the arc has to match the corners the cutting bit leaves. Saved as `fingerEdgeMethod = "MouldingBallNose"` (code 3), and the bit as the `MouldingBallNose` tool default. The page's script still compiles under JScript (ES3). Not checked in mshta.

- **Roundover bit: no toolpath on a sheet with no finger sides**
  `AddFingerSideRoundover` (FingerSides.xlua) skips empty finger-side groups, and makes no roundover toolpath when nothing is left. A sheet of nothing but dividers counts as Fingers but has no finger sides, and the toolpath errored with nothing selected. This is the same fix as on `users/hardiagithub/loose-insert`, in the place this branch moved that code to, so the merge conflict there is a matter of keeping this side.

- **Moulding rails reach the outside edge on every finger**
  `G_mouldingRailInsideTrim` shortened the wrong end of the rails on fingers that stick out of the part (the Left/Right walls, and the top and bottom edges of Front/Back), so they stopped short of the outside edge. On sockets (bottom, lid, the upright edges of Front/Back) it was already right. `SplitFingerSides` (FingerSides.xlua) now works out which end is the base for each finger, and only that end is trimmed. Rail directions and layers are unchanged. Not yet run in VCarve.

### 2026-12-04 (loose divider insert)

Branch `users/hardiagithub/loose-insert`, after `28fa8c8` (12.8 Beta 1). Idea from issue #103.

- **Roundover Cut Depth over half the tool: yellow**
  With box joints and no dogbones, a roundover Cut Depth more than half the cutting tool's diameter now turns the box yellow as you type, and its tooltip says this is likely an error (with the depth, the tool diameter and half of it), followed by the usual hint. It follows the tool picked and goes away when the Dogbones box is ticked. Nothing is blocked; OK still shows its existing warning.

- **Divider slots always dogboned**
  The through slots for Fingers dividers got dogbones only with the Dogbones box ticked (or on a dovetail box); otherwise their corners stayed round and the divider's fingers were rounded over like the box joints. That can't work for a divider: its fingers would need rounding on both faces. Every divider slot and blind socket is now dogboned whatever the Dogbones box says, and the dividers' fingers get no roundover. The box's own joints still follow the Dogbones box.
  A sheet of nothing but dividers then still asked for the "Finger Roundover" toolpath (the dividers count as finger-jointed parts) with no vectors for it, and it errored. The roundover toolpath is now only made on a sheet that has finger sides to round over.

- **Dividers: Blind fingers**
  A fourth choice in the Dividers dropdown, between Fingers and Grooved. The same fingers in the same places as Fingers, but the sockets don't go through: they are pocketed from the inside face of the walls, bottom and lid ("Divider Sockets" toolpath, bigger by the allowance like the through slots) to a new **Finger length**, shown only for Blind fingers (2/3 of the material thickness to start with, and again when a saved length no longer fits a thinner material). The fingers are the Finger length less the allowance. A "Divider Socket Dogbones" profile on the dogboned slot paths, cut to the same depth, always takes the corners out, like every divider slot (see "Divider slots always dogboned"). Box joints only: on a dovetail box some parts are cut from their outside face, so the option is taken out of the dropdown there (Fingers is picked instead if it was chosen) and Lua refuses it if it comes in with saved or imported settings. The dialog flags a Finger length of 0, one as thick as the material or more, and one the allowance leaves nothing of. Saved, exported and imported with the other divider settings. In the preview nothing comes through the walls or lid, and free-standing fingers (wall not made) are drawn at their shorter length.

- **Dividers: Loose insert**
  A third choice in the Dividers dropdown next to Fingers and Grooved. Nothing is cut into the walls, bottom or lid: the dividers are only half lapped to each other where they cross (the same notches as with Direction Both, one divider thickness wide). Length and height are set apart: a new **Clearance** box, shown only for Loose insert (0.5 mm / 0.02in to start with), makes them that much shorter at each end - at most so far that one divider thickness stays outside the outermost half-lap notch, the dialog says how much that is; the height is shortened by the existing **Top inset** (0 = up to the lid's underside or the top of the walls). Neither is tied to the allowance, which stays the box joints' own. The whole grid sits loose on the bottom and lifts out in one piece, so the layout can be changed later by cutting another insert. It needs dividers both ways (2 or more rows and columns) - the dialog says so otherwise; with no bottom it simply stands on whatever the box stands on. Saved as `DividerJoint = "Loose"` (code 3 in exports) and `DividerClearance`; the dropdown texts are mapped by `DividerJointText` / `DividerJointFromText` in Dividers.xlua. The preview draws the dividers as plain slabs without fingers or grooves, the Clearance short of the walls, and the divider sketch shows the Clearance as a gap between the walls and the grid, with the insert's outside size (Left to Right x Front to Back) under it.

- **Loose insert starts with at least 2 rows and 2 columns**
  Choosing Loose insert (or ticking Dividers with it already chosen) turns Rows / Columns of 1 into 2, spaced evenly. Fewer than 2 typed in afterwards is an error: the Rows / Columns box turns red, the reason shows under the sketch and OK is refused - with 1 x 1 too, which used to make no dividers without saying so. Fingers and Grooved still allow 1.

- **Ticking Dividers spaces them evenly**
  The remembered Rows and Columns came back with the sizes from the last time dividers were used, so in a box that had changed since they were uneven. Ticking Dividers now spaces them evenly for the current box.

- **Dividers on their own**
  "Select at least one face to create" no longer stops the run when dividers are being made: with no box part ticked under Faces To Machine, just the dividers are made - e.g. a new loose insert with another layout for a box that's already built. They are sized from the box's settings as always.

### 2026-12-02 (moulding finger edges)

Branch `users/gremlin/Moulding`.

- **Moulding toolpaths checked sheet by sheet**
  After the templates load and everything is recalculated, the template's toolpaths are checked against the sheets that got moulding rails (`CheckMouldingToolpathSheets`, FingerSides.xlua; `CreateBoxToolpaths` now returns those sheets' names). "Apply to all sheets" also puts them on sheets with no finger joints, such as a separate panel or divider sheet; there they're deleted. Known issue: this leaves an empty toolpath group behind on those sheets. Deleting the group by its `GroupId` (`DeleteToolpathWithId`) was tried and didn't remove it in VCarve, so it was taken out again. If a sheet with rails is missing its OutsideIn or InsideOut moulding toolpath, a message names the sheet. It asks the user to try again and answer Yes to "Would you like to apply this template to all sheets". Toolpaths are matched to sheets by `SheetId` and to templates by name. If no sheet can be read, nothing is deleted or reported.

- **Moulding toolpaths cut with the box's bit** (trial, may be backed out)
  The toolpaths the moulding templates create used the template's own bit (a 1/8" end mill). Before loading, the gadget records the ids of the toolpaths already in the job. Every toolpath that's new after both templates load, on every sheet, gets the cutting bit picked for the rest of the box (`ReplaceTool` + `ToolpathModified`), and then everything is recalculated. Each toolpath gets its own copy of that bit (`CopyToolWithStepover`), keeping the stepover of the bit the template put in as a percentage of the diameter (`ToolpathStepoverFraction`), e.g. 40% of 1/8" becomes 40% of the box's bit. If that stepover can't be read, the copy keeps the box bit's own. The box's bit itself isn't changed. A message lists any toolpath whose bit couldn't be changed. `G_mouldingUseBoxTool` in Simple_Box_Creator_dev.lua switches it off (false) to back it out.

- **Finger dividers always get dogbones**
  Finger dividers (fingers through slots) followed the Dogbones setting. On Moulding or Roundover Bit, their slots had round corners, their own cutout wasn't dogboned, and their finger sides got roundover / moulding rails. Now, whatever the setting, the slots always get corner reliefs (`AddDividerSlotVectors`) and the divider cutouts always get the dogbone offset (`CreateBoxToolpaths`, new `IsFingerDividerFace` in Dividers.xlua). The dividers carry no finger sides, so nothing rounds them over. Grooved dividers still follow the setting. Everything else is unchanged.

- **Moulding toolpaths work with several sheets**
  With several sheets, answering Yes to "Apply to all sheets" seemed to work through the sheets but left no usable toolpaths. The gadget was recalculating only the new toolpaths, one by one. It now runs one Recalculate All Toolpaths after both templates are loaded (`CreateFingerSideMouldingToolpaths`), which works in VCarve. The trial switch used to find this (`G_mouldingRecalculate`) is removed.

### 2026-12-01 (moulding finger edges)

Branch `users/gremlin/Moulding`, after `28fa8c8`.

- **Finger edges can be rounded with a moulding profile** (trial, not yet run in VCarve)
  The Create dogbones checkbox (Machining & Layout, Box joints only) is now a **Dogbones** dropdown: Normal (dogbones, the default), Moulding, or Roundover Bit (the roundover bit, as with the checkbox unticked before). The roundover tool shows only for Roundover Bit. Behind it are the same two options as before, `create_dogbones` and `fingerEdgeMethod` (`DogbonesSelectValue` / `ApplyDogbonesSelectValue` in FingerSides.xlua), so saved settings carry over. An earlier version had a separate Finger Edges dropdown under the checkbox. Checked in IE7 (mshta). For each sheet it puts the finger sides onto rail layers by direction, each running the way its layer is named: "InsideOut Rail" gets the side drawn from the base of the finger out to the edge (the first of each pair), "OutsideIn Rail" the side drawn from the edge back in. Every rail line is reversed before it's added (`AddRails`), because in VCarve the InsideOut lines started at the box's outside edge. Each line stays where it is and on its layer, but now InsideOut starts towards the inside of the box and goes out, and OutsideIn the opposite way. The rails stop short of the inside end of the finger by `G_mouldingRailInsideTrim` (in Simple_Box_Creator_dev.lua) times the cutting bit diameter. It starts at 0.5, and 0 gives the full length. The outside end doesn't move, and a rail no longer than the trim is left out. Each line is its own vector. It also draws a quarter arc onto "OutsideIn Profile" (0 degrees, 90 anti-clockwise, ending at 90) and "InsideOut Profile" (180 degrees, 90 clockwise, ending at 90). These were first drawn the other way up, ending at 270, and on each other's layer, with a radius equal to the cutting tool's radius, to the left of the job. After the last sheet, `Templates\OutsideIn.ToolpathTemplate` and `InsideOut.ToolpathTemplate` are loaded (they pick these layers by name) and their toolpaths recalculated. This happens in `main`, after `CreateBoxToolpaths` has made every sheet, vector and other toolpath. Before loading, the sheet the gadget started on is made active again and the 2D view redrawn. Loading from the last sheet added is suspected of causing a bug. If a template is missing, OK stops with a message. The choice is saved in the registry (`FingerEdgeMethod`) and in the document / exported settings.

- **Finger side roundover code moved to FingerSides.xlua**
  `CreateFingerSideToolpath` (from Helpers.xlua) and the no-dogbones block from `CreateBoxToolpaths` (now `AddFingerSideRoundover`) live in the new FingerSides.xlua, along with the moulding code. FingerSides.xlua and the Templates folder are added to `Release.config.json`.

### 2026-12-02 (dovetail corners)

Branch `users/hardiagithub/dovetail-corners`, after `28fa8c8` (12.8 Beta 1). Cut and tested on the CNC (4 mm plywood and 15 mm chipboard, 1/8in bit).

- **Cutout offset right at corners that aren't 90 degrees**
  `BuildOffsetDogboneContour` put the miter point `radius / sin(turn/2)` from the corner, where `turn` is the angle the outline turns through. The right distance is `radius / cos(turn/2)`; the two only agree at 90 degrees, so box joints were fine. At an 80 degree dovetail the cutout came 0.16 x radius too close to the tail flank at its base and 0.19 x radius too far off at its tip, so the flank came out at the wrong angle and the joint had a gap along it. It was also what made the 2.6x spike at the chamfer that `MITER_LIMIT` works around (with the right formula a 45 degree chamfer corner is 1.08 x radius). The dogbones themselves don't move: their centre was already one radius from the corner.

- **Flutes spread evenly, the last one a tool radius from the inside face**
  The fluting vectors stepped from the outer edge by the stepover for as long as they stayed inside the thickness, so the last one landed wherever the remainder fell. With a 15.2 mm board and 1.27 mm stepover it sat 1.23 mm from the inside face and the 1/8in bit cut 0.36 mm past it; with a bigger remainder it stopped short. Now they are spread evenly from the outer edge to exactly one tool radius short of the inside face (cutting edge ends on the face), never further apart than the stepover - 12 lines 1.237 mm apart in that example.

- **Dogbone for the dovetail bit**
  The straight bit's dogbones are in the socket-bottom corners where the wall is straight. On the face where the dovetail bit is widest the wall is undercut, so that corner is somewhere else and kept the dovetail bit's round; the square corner of the tail rode up on it and left a wedge-shaped gap on the outside. The last flute at each socket wall now gets a short extra flute diagonally into that corner, ending one tool radius from it, so the dovetail bit passes exactly through the corner. Same layer and fluting toolpath as the other flutes.

### 2026-11-30 (divider grid)

Branch `users/hardiagithub/collapsible-sections`, after `3cb46bd`.

- **Tools is the section open on a first run**
  With nothing saved, the dialog used to open with Faces To Machine open, as the topmost right-hand section, and Tools folded. The default for the saved folded sections (`CollapsedSections` in the registry) is now "FACES TO MACHINE", so with Single section (default on) Tools opens and Divider Options, Lid Type and Bottom Type fold. A layout already saved is kept as it was. Checked in IE7 (mshta).

- **A row or column that doesn't fit is always reported**
  Typing a size too big for the box can take another row / column to 0 or below, not only the last one. The page only checked the last one, so e.g. 12 typed into the last of two columns in a 9 wide box gave Column 1 -3.5 with no message. Every row and column is now checked (`dgBadSlot` / `dgFitMessage`): "Column 1 (from the left) comes to -3.5 - the columns don't fit in the inside width of 9. Make the other columns smaller.", the same for rows. The grid's size boxes also turn red now (`div.dgrid-lab input.invalid`): they aren't in a `.field-row`, so Lua's invalid flag on a Space box never showed. The last box, which Lua doesn't check, is flagged by the page (`dgFlagRest`). Checked in IE7 (mshta).

- **Space Evenly with nothing locked fills the last box too**
  With no size locked, Space Evenly set the Space boxes but left the last column's / row's box to the grid redraw, which skips that box while it has the focus (just typed in, or its lock just clicked). So with two columns it looked as if nothing happened. `dividerSpaceEvenlyButton` now writes the last box itself, as it already did with sizes locked. Checked in IE7 (mshta): 3 / 5.5 now becomes 4.25 / 4.25 with the last box focused.

- **Divider grid at half size again**
  The to-scale drawing is fitted into 440 x 300 px times `DGRID_SCALE` (0.5 = about 220 x 150 px), as before the size boxes moved out of it. It stays exactly to scale; the boxes beside it are pushed apart where columns or rows are narrower than a box.

### 2026-11-29 (divider grid)

Branch `users/hardiagithub/collapsible-sections`, after `0177c04`.

- **Panel and divider sheets share by thickness**
  A thinner Grooved bottom / lid and dividers of another thickness are now grouped by thickness in `LayoutFacesOnSheets`: parts of the same thickness share sheets, e.g. "Bottom Panel + Dividers (0.25)" or "Bottom + Lid Panel + Dividers (0.25)". Every such sheet gets its group's thickness. Groups without dividers keep their single sheet and old names ("Bottom Panel 0.25", "Lid Panel 0.125", "Bottom + Lid Panel 0.25"). Groups with dividers get as many sheets as they need, numbered "-2", "-3" ..., or one sheet with "Fit to single sheet". Each kind of part still has its own layers and cutout toolpath, so a shared sheet has one cutout per kind, all at the same depth.

- **Divider sheets get the dividers' thickness** (trial confirmed in VCarve)
  New sheets copy the active sheet, so the "Dividers (<thickness>)" sheets kept the material's thickness. Each one is now set to the divider thickness with `ResizeSheet` (new `SheetSetThickness` in SheetArrangement.xlua), keeping the material's width and height and without scaling the design. The material sheet is made active again afterwards, so the "Front Groove (flipped)" sheet that follows is copied from it rather than from a divider sheet.

- **Divider grid exactly to scale**
  The drawing has one scale for width and depth, fitted into about 400 x 300 px, and every column and row is as wide as its size - also a 10 mm compartment next to a 90 mm one. The size boxes are no longer part of the drawing: the column boxes sit in a strip above it, the row boxes in a strip to its left, each as close to the middle of its column / row as it can get. Where two would overlap (very narrow compartments) they are pushed apart, in order. This replaces the separate width / height scales and the 58 px / 24 px minimum sizes below.

- **Divider grid to scale again at half size**
  With `DGRID_SCALE = 0.5` every column came out narrower than its box and was clamped to the same 58 px, so typing a width changed nothing in the drawing. Now each direction gets its own scale when needed: the widths are stretched until the narrowest column fits its box (at most about 600 px across), the same for the rows (24 px, about 400 px). Within a direction the sizes stay in proportion.

- **The grid follows typing**
  Space boxes and the Rows / Columns boxes redraw the grid on every key, not only when the box is left. Rows / Columns only while the box holds a usable count; leaving it still checks it and sends it to Lua.

- **Columns 1 (or 0) allowed with a single row: no dividers**
  Rows 1 x Columns 1 no longer forces one of them back to 2. It makes no dividers - the same as unticking Dividers - while the box stays ticked and the counts, spaces and Direction are kept, so raising Rows or Columns again picks up where it was. In Lua a computed `DividersCreated(options)` (Dividers ticked and Rows or Columns over 1; `options.createDividers`) replaces `makeDividers` where dividers are counted and validated, instead of changing that logic. The Rows / Columns boxes now go to Lua (`dividerGridRows` / `dividerGridCols`, saved in the registry and Export / Import), so a 1 x 1 grid comes back as 1 x 1. Folded, the title reads "1x1, no dividers".

- **Locks: tooltips, click to unlock, Space Evenly keeps them**
  A locked size box's tooltip says it is fixed at the size entered, an unlocked one's that it is worked out from the other sizes (Lua's error message still takes over a box with a problem). A click on the lock unlocks the box: it keeps its value but may be resized again when the space is needed; the pointer turns into a hand over the lock (`dgBoxClick`, `dgOverLock` - measured as a share of the box width, so it holds at any Zoom Level). The Space Evenly buttons now share the space the locked boxes leave among the unlocked ones and keep the locked sizes exactly (`dividerSpaceEvenlyButton`); a new Rows / Columns count, box size or divider thickness still spreads them all evenly and unlocks everything.

- **Locked size boxes show a lock**
  A row / column size that was typed (locked) now shows a small lock icon at the right of its box (`Images/lock.png`, a background image on the input - normal flow, so the Zoom Level scales it), with room kept for it so the number never runs under it; the box stays the same size. The light blue stays; the dark-mode navy background is gone, as it left the black number unreadable. The caption under the grid now says "locked (lock icon)" instead of "fixed (bold)".

- **Enter no longer OKs the dialog** (trial, to be tested in VCarve)
  VCarve presses the default button (`ButtonOK`) on Enter. In a text box or dropdown, Enter is now cancelled at keydown / keypress and works like Tab: the box is computed as before, then focus moves to the next visible text box / dropdown with its text selected. On a checkbox Enter does nothing; on a button (OK, Cancel, Space Evenly, ...) it still presses it. Whether VCarve's host lets the page cancel the key needs testing there. To undo, delete the "Enter doesn't OK the dialog" block (`onEnterKeyDown` / `onEnterKeyUp`).

- **Divider Space boxes: only typing fixes a size**
  Tab, Shift, the arrows etc. released in a Space box (e.g. the box just tabbed into) marked it as a typed, fixed (bold) size; they are now ignored (`isNonTypingKey`). The calculator's Enter only counts as a change when the value differs from what the box held when it got focus, so Enter in an untouched box doesn't fix it either.

- **No remaining-space text under the divider grid**
  "Space behind divider N ..." / "Space after along divider N ..." and Spacing mode's "N dividers, gaps of ..." are gone - the last row / column box and the grid show that. The two lines under the grid now only appear for a message: Lua's divider errors, "The dividers don't fit", no divider fitting the minimum gap, or the 50-divider cap; empty, they take no room (`setDividerInfo`, `divider-info-empty`) - the section is 32 px shorter.

- **Box size change re-spaces the dividers**
  Changing Width spreads the columns evenly again, Depth the rows (each only with dividers in that direction, Count mode - Spacing mode follows the size anyway); fixed (bold) sizes are freed, as with Space Evenly (`onBoxSizeChanged`). Performance check of the live (per key) grid handlers in the IE engine: a key in a Space box costs 2-2.5 ms up to 15 x 15, a key in Rows / Columns 4.5-15 ms (rebuilding the grid's shape) - neither asks Lua or redraws the iso view, which still wait for the box to be left.

- **Grooved lid / bottom: yellow where a value means extra work**
  A new yellow "notice" state (below the orange warning and the red error, which still win). Groove width less than the lid / bottom thickness turns the Groove width yellow, its tooltip giving the rabbet that will be milled ("Groove width (0.375) is less than the lid thickness (0.5): a rabbet 0.125 deep is milled ..."). A lid / bottom thickness less than the material turns the Thickness yellow - the panel goes on a sheet of its own and needs stock that thick. Worked out on the page (`updateGroovedPanelNotices`), with the same rabbet rule as `CreateFaces.xlua`.

- **Size boxes: the number set in from the left edge**
  4 px of padding inside the row and column boxes beside the grid (they had IE's 1 px), 3 px narrower so they stay the same size overall.

- **Fixed sizes, every size typeable**
  The last row and column have a box too instead of a read-only number. A typed size stays fixed (bold, light blue); the difference goes to a free row / column - the nearest, else the one fixed longest ago, which is then free again. Emptying a box frees it: it takes what the others leave. Only the Space boxes go to Lua - the last size follows from them. Space Evenly or a new count frees them all. Count mode only; the fixes last while the dialog is open.

### 2026-11-28 (collapsible sections)

Branch `users/hardiagithub/collapsible-sections`, after `3dbbc75`.

- **Foldable dialog sections** (`046b311`)
  A click on a blue section title folds its card away; the arrow shows which way and the folded sections are remembered (`CollapsedSections`). A folded section's title turns red while its card holds an invalid field.

- **Divider grid: Rows controls styled like Columns**
  The Rows Count dropdown, box and Space Evenly button had no `field-row` styling, so IE7 drew them in its default font - far too big when zoomed, pushing the Columns row (and its Space Evenly button) off to the right.

- **Re-spacing follows the count and the thickness**
  Changing Rows or Columns spreads that axis evenly whenever the count really changes, not only on the box's change event (which IE can lose when a slow redraw hands focus back while typing). Changing the divider Thickness spreads both axes evenly again (Count mode). Hand-edited and imported spaces are kept.

- **Faster divider grid and preview**
  The grid table is only rebuilt (as one HTML string) when its shape changes; a space, width, depth or thickness change resizes it in place - a Space edit went from ~30 ms to ~1 ms at 7x7 (IE engine). The VML batching keeps a coarse spatial index per batch - same batches, about half the time; edge strips skip the convexity check.

- **Tools section in an error state without a tool**
  With no cutting tool (unless No toolpath is ticked), or no Roundover tool while its row is shown - the same rule as OK - the Tools title turns red and the missing tool's name red and bold.

- **Folded Tools title shows the cutting tool** (trial)
  While folded: "TOOLS - Cutting: <tool>", or "No cutting tool selected" / "No toolpath (vectors only)".

- **Isometric view: grooved along dividers set into Front / Back**
  Their tops now run on into the grooves by the tongue, Back's groove strip is drawn under them, the rim notches show only the gap beyond the tongue, and at rim level their tops are laid over the rims in one piece, so they pass cleanly over the crossings - the same treatment the across dividers already had in Left / Right.

- **Isometric view: divider gap numbers removed**
  The red Space numbers are gone; the grid in Divider Options shows every space.

- **"Single section" option (footer, default on)**
  With it ticked, only one of the right-hand sections (Faces To Machine and below) is open at a time: opening one by its title folds the others, and so does a section coming into view (ticking Dividers, picking a grooved lid / bottom or Open Chamfer). Ticking it keeps the topmost open section; at startup the saved layout is trimmed the same way. Saved in the registry (`SingleSection`, `options.single_section`); footer group widened to 604 px.

- **Lid Type and Bottom Type fold, with their options**
  Their titles fold like the other sections, taking their option sections with them (Open Chamfer / Grooved Lid under Lid Type, Grooved Bottom under Bottom Type) - those no longer fold on their own. Folded, the title shows the type ("LID TYPE - Grooved"), and turns red while a hidden option field is invalid. With Single section on they count as one section each: picking a type that brings its options opens the group and folds the others. Folded section titles now keep the 10 px gap their card had, so folded bars are evenly spaced.

- **Folded Divider Options shows the layout**
  While folded the title reads e.g. "DIVIDER OPTIONS - 6x1": the compartments as rows x columns (front to back x left to right) as they will be made - in Spacing mode the count that fits (`dividerHeaderText`).

- **Divider grid drawn at half size** (trial)
  `DGRID_SCALE = 0.5` in the dialog; set it back to 1 for full size. Columns stay at least as wide as their Space box.

### 2026-11-28

Branch `users/hardiagithub/dividers-test`, based on `users/gremlin/Dividers` (`c5f2366`).

- **Dividers in both directions: along dividers and crossing grids**
  Next to the dividers across the width (parallel to Front / Back) there are now dividers along the depth (parallel to Left / Right), jointed into Front and Back with the same joint (Fingers or Grooved), thickness and Top inset. In `Dividers.xlua` every spacing function takes an axis (`"across"` / `"along"`); the along dividers have their own count, Count / Spacing mode, minimum gap and spaces (`dividerAlong...` options, saved in the registry, document variables and Export / Import), and `options.dividerDirection` is Across, Along or Both. The parts are named `DividerL1`, `DividerL2`, ... (label "DIVIDER L1").

- **Half-lap notches where dividers cross**
  With both directions, the across dividers are notched from the top and the along dividers from the bottom, one divider thickness wide. Each notch goes half a tool radius past the middle, so the round inside corners left by the bit stay clear of the other divider; both still stand flush top and bottom. Fingers on a notched edge are left out within one divider thickness of a crossing, and so are their slots in the bottom / lid. A tool that does not fit the notches is reported in the dialog.

- **Slots and grooves in Front / Back, bottom and lid for the along dividers**
  `AddDividerSlotsToFaces` adds the through slots (Fingers) or grooves (Grooved) to Front and Back and the along slots / grooves to the bottom and lid. A groove in Back under a sliding lid stops at the lid's underside.

- **Dialog: divider grid instead of the Space lists**
  Rows (compartments front to back) and Columns (left to right) replace the two divider counts; they set the hidden counts and the Direction. Below them a top view of the compartments, roughly to scale, with each column's width over it and each row's depth beside it; the last row and column show what is left. Columns sits over the drawing, Rows beside it. Built from a table and the existing Space boxes (`renderDividerGrid`), normal flow only (IE7).

- **Isometric view: along dividers**
  Drawn piece by piece between the across dividers in the same back-to-front order; where they cross, the along divider's top runs on over the across one. Their finger ends show on Front's outer face and in the lid, their grooves in Back's inside face and as notches in the rims.

### 2026-10-29

- **Groove deeper than half the material thickness is a warning, not an error** (`56b317f`)
  `GrooveDepthMessage` in `DisplayDialog.xlua` now only reports real errors: a depth of 0 or less, or a groove as deep as the wall. Deeper than half the thickness, `GrooveDepthWarning` shows an orange warning with the wall that stays behind the groove; OK shows it once and still goes ahead. Applies to the bottom and the lid groove (`WarnBottomGrooveDepth` / `WarnLidGrooveDepth`).

- **Lid finger recess: depth limit is a warning, not an error** (`56b317f`)
  A finger recess (Finger Hole, not cut through) may be any depth short of the lid thickness (as deep as the lid is an error pointing to "Cut through"). Deeper than half the lid thickness, `LidRecessDepthWarning` shows an orange warning (`WarnLidHoleDepth`). Replaces the check from 10/27 (`af44d74`).

### 2026-10-28

- **Warning for a thin wall strip beside a groove** (`6f258fb`)
  When 3 mm or less stays below the bottom groove (to the walls' bottom edge) or above the lid groove (to the top edge), the Groove offset field turns orange. Allowed but fragile, so OK shows the warning once and still goes ahead (`GrooveStripWarnings`).

- **Groove depth at most half the material thickness, live validation** (`79f46ca`)
  First version of the depth limit as a hard error; relaxed to a warning on 10/29.

- **Dialog: Grooved Lid Options above Grooved Bottom Options** (`0e37f99`)

### 2026-10-27

- **Lid grip: Rectangle finger hole, through or set depth, "Indented Handle"** (`fbc9de7`, `6faa9e7`)
  Finger hole is Round or Rectangle (width across, length along the depth, corner radius), cut through or as a recess of `lidHoleDepth` in the lid's top face. Distance from the rearmost edge at least 3 mm; the hole must end before the Front's inside face and stay clear of the rabbet bands. New grip type "Indented Handle" (grip tab plus hole; the distance is then measured from the tip of the tab, and at least 3 mm of tab must stay on each side, checked against the tab shape). All hole fields are validated live. Saved "Rounded Square" becomes a square Rectangle, saved "Handle + Hole" becomes "Indented Handle".

- **Grooved Lid Options in two tabs, "Lid & Groove" and "Grip"** (`7210fa8`, `1b8e617`)
  The Grip tab label shows the selected grip ("Add a Grip" when none, otherwise "Grip: Finger Hole" etc.), so it is visible without switching tabs. A tab label turns red when a field on it is invalid while it is hidden.

- **Finger recess must leave at least 2 mm of lid** (`af44d74`)
  Replaced by a warning on 10/29.

- **Release script (gremlin529)** (`168e208`, `4d290cc`)
  `MakeRelease.ps1` used HTM instead of HTML; now checks and preserves the extension.

### 2026-10-26

- **Grip dropdown: None / Finger Hole / Grab Handle** (`78c90a7`)
  Replaces the grip tab checkbox (gremlin's suggestion). None and Finger Hole: no overhang, the lid ends flush with the Back. Finger Hole is pocketed (own toolpath "Lid Finger Hole"), so no loose slug is left. A saved "grip tab unticked" comes up as None.

- **Front/Back/Left/Right everywhere in the dialog** (`175d592`)
  Labels, tooltips, messages, comments and grip sketches use Front/Back/Left/Right instead of End 1/End 2/Side 1/Side 2, including the Grooved Bottom and Open Chamfer sections. Variable and function names in the code are unchanged. Checkbox renamed to "Grip tab overhangs the Back". Grip width is validated live (`ValidateLidGripWidth`, `InvalidLidGripWidth`): > 0 and at most the inside width minus twice the lid groove depth.
  **Renamed:** the flip sheet "End 1 Groove (flipped)" is now **"Front Groove (flipped)"**, its layer "End 1 Flip Outline" is now **"Front Flip Outline"**. Existing jobs with the old name get an additional sheet on the next run.

- **Grip tab: S-curve rounding, no dogbone offset on the lid** (`e2f70e7`)
  With a corner radius >= the overhang, each corner runs out into the back edge in an S-curve (convex arc blended into the edge by a concave fillet); the tab stays exactly `grip_width` wide at the back edge. The dogbone/dovetail offset only handles straight spans and turned the grip arcs into chords, so the Grooved lid is now offset normally. Only the Grooved lid is affected; all other parts are unchanged.

- **Shared sheet for an equally thin bottom and lid** (`fee91e7`)
  Grooved bottom and Grooved lid both thinner than the material and equally thick share one sheet "Bottom + Lid Panel <thickness>", one pair of layers and one cutout toolpath. The rabbets stay separate toolpaths. Different thicknesses, or only one of the two parts ticked under Faces To Machine, keep separate sheets.

- **Dovetails: Front lid groove on the flip sheet** (`ae3fdd8`)
  With "Reverse Front for lid groove on own sheet" the lid groove is cut on the same mirrored helper part as the bottom groove (own group, own depth), so the Front only has to be turned over once. The lid then also reaches into the Front groove (U-shaped rabbet). Unticked, the Front gets no lid groove and the lid stops at its inside face.

- **Grip tab can be switched off** (`87cc9f3`)
  Superseded the same day by the Grip dropdown.

### 2026-10-25

- **New lid type "Grooved": sliding lid with grip tab** (`1a00a46`)
  The mirror image of the Grooved bottom: grooves near the top of Left, Right and Front; the Back is shortened to the lid's underside so the lid slides in from the back. The lid reaches into the three grooves (with clearance) and ends flush with the Back; only a centred grip tab (Square, Rounded or Arc) sticks out, the rest of the overhang is cut flush. A lid thicker than the groove gets the rabbet on its top face, so the underside runs on the groove floor and the top can sit flush with the walls. Groove offset measured from the top to the groove ("Groove") or to the lid's top face ("Lid", 0 = flush). A lid thinner than the material goes on its own sheet "Lid Panel <thickness>". Own toolpaths "Lid Groove" and "Lid Rabbet". The finger pitch stays the same on every corner. All existing lid/bottom types produce the same geometry as before.

### 2026-10-15

- **Groove offset measured to the groove bottom or to the underside of the bottom panel (#86)** (`07f9037`)
  New "Offset to" choice: "Groove" (to the groove bottom) or "Bottom" (to the underside of the bottom panel, e.g. the clearance under a drawer). Older saves are converted so the groove stays where it was.

### 2026-10-09

- **Dovetails + Grooved bottom: Front groove on its own flip sheet** (`331dab7`)
  Optional mirrored helper part on a sheet of its own (upright at X0/Y0), so the Front can be turned over and the groove cut into its inside face. "Bottom same material" replaced by a free "Bottom Thickness" (default = material thickness); a rabbet only where the panel is thicker than the groove; a thinner bottom goes on its own sheet "Bottom Panel <thickness>". The rabbet is one U-shaped band instead of three overlapping rectangles (VCarve dropped the Front band).

- **Rabbet band reaches one tool diameter past the panel edge** (`894b2fd`)
  Any bit fits however narrow the groove depth; the inner edge stays exactly at the groove depth. The tool-fit check moved from groove depth to groove width (the groove in the wall is a closed slot).

- **Shared rabbet function, groove depth vs. bit check (gremlin529)** (`6acc09b`)

- **Sketch: Bottom Clearance in blue, no German terms in tooltips** (`066fa39`)

- **Open Chamfer options: Back/Front sub-panels** (`3ba6787`)

### 2026-10-07 / 2026-10-08

- **Open Chamfer and Grooved Bottom: input fields placed at the sketches** (`4f997a4`, `110d878`)
  Table layout instead of absolute positions, so the sketch zooms with the dialog.

- **gremlin529:** comment translation via GitHub Action, README updated for the new gadget name, Open Chamfer registry fix (`0ee03e7`).

### 2026-10-06

- **gremlin529: Open Chamfer as its own lid type** (`f75d16c`, `887ae96`, `de636a9`, `5033241`)
  Chamfer options split from Lid Type = None; only validated when actually used.

- **New sketch for the Grooved Bottom options** (`8153999`)
  Section through the drawer with "Detail A" of the groove at the Front.

- **Fix: chamfer check compares against the inner depth, not the inner width** (`9e33938`)
  Since the Width/Depth fix (PR #71) Left/Right run along the box depth; the check still used `inner_width`, wrongly rejecting chamfers on boxes deeper than wide.

### 2026-09-22

- **Fix: Left/Right bottom groove stops half a material thickness short of the Front corner**
  The panel only seats at the Front, it slides in at the Back, which stays open.

### 2026-09-21

- **Grooved bottom from the same material** with a rabbet on 3 sides, plus "Groove clearance" and "Rabbet correction" fields.
- **Fix: bottom panel size** along the Front/Back axis (one material thickness was missing; the panel runs out to the Back's outer face).
- **Groove offset measured to the top edge of the groove** (as in the sketch); default and validation adjusted.
- **Fix: rabbet band was shortened by the groove clearance**, leaving a full-thickness strip at the groove floor.
- **Sketch for the Grooved bottom options** (PNG, as the IE7 dialog does not render SVG).
- **Fix: notch in Left/Right at the Back corner** with a Grooved bottom; the wall now runs out to the true outer edge there.

### 2026-09-20

- **Independent end height for Front and Back** for the side top overhang.
- **Chamfer defined by an angle** instead of a width, separately for Front and Back.
- **Fix: finger offset with a Grooved bottom** (`ComputeFingerTrim` dropped partial shortfalls; trim margin drawn at the wrong end).
- **UI: chamfer angle next to the end height field.**

### 2026-09-19

- **Fix: finger size at the Grooved corner** with the side top overhang (pitch from a common reference height).
- **Fix: language-independent sheet lookup** (by sheet ID instead of the name "Sheet 1", which differs on localized VCarve).
- **Dovetails: no Front groove** (it collided with the dovetails); with Box joints the Front groove stops half a thickness short of each edge.

### 2026-09-18

- **New bottom type "Grooved" (sliding bottom):** dado grooves in Left, Right and Front, Back left open so the panel slides in from the back; own groove pocket toolpath, dialog fields, validation and registry save/load. Unknown Lid/Bottom Type values fall back to a default.
