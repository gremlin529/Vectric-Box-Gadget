## Vectric Box Creator Gadget 

This is a fork of the Vectric created box gadget which has had significant enhancements provided by various users through collaborative efforts in the Vectric forums. Most notably user SharkCutUp has contributed greatly. It is now being moved to a git hub location to further foster combined efforts and gadget improvement.

## How to use it

I hope the UX is such that it's pretty straight forward, but there are some things that need explaining. Almost every field and label in the dialog has a tooltip: hover over it if something below isn't clear.

### Quick start

1. Open or create a job in VCarve. **Set the job's material thickness to the thickness of the stock you are cutting the box from**: the gadget uses it for the walls and for every joint. The job's units (inches or mm) are the units of the dialog.
2. Run the gadget (Gadgets > Simple Box Creator).
3. Enter the **External Box Dimensions** (Width = left to right, Depth = front to back, Height). These are the *outside* sizes of the finished box.
4. Pick the **Joint Type**: Box (finger joints) or Dovetail.
5. Under **Tools**, pick the cutting bit (an end mill). Without one, OK is refused unless **No toolpath** is ticked.
6. Pick a **Lid Type** and a **Bottom Type**, and fill in their options if they show any.
7. Watch the isometric preview at the top right. It redraws as you change things, so you can check the box looks right before you press OK.
8. Press **OK**. The gadget draws the parts onto one or more sheets, adds the toolpaths and lays everything out.

### Names used in the dialog

Everything is named as you look at the box from the front: **Front**, **Back**, **Left**, **Right**, **Lid** and **Bottom**. Older versions said End 1 / End 2 / Side 1 / Side 2: End 1 is now Front, End 2 is Back, Side 1 / Side 2 are Left / Right. The isometric preview is seen from the front left, so it matches these names.

### The dialog colours

- **Red**: an error. OK is refused until it is fixed, and the field's tooltip says what's wrong. A folded section's title turns red too when a field hidden in it is in error.
- **Orange**: a warning. It is allowed but probably weak or unusual, for example a groove deeper than half the wall. OK lists the warnings once and then makes the box anyway.
- **Yellow**: a notice. The value means extra work, for example a lid thinner than the material needs separate stock, or a groove narrower than the panel means a rabbet is milled. Nothing is blocked.

Error messages often suggest a size, angle or joint width that will work.

### Joint Type: Box or Dovetail

**Box** makes square finger joints. A CNC bit can't cut a square inside corner, so something has to deal with the round corners it leaves. That is what the **Dogbones** dropdown under Machining & Layout is for (it is only shown for box joints):

- **Normal**: a small dogbone is cut into each inside corner. Its size follows the bit. This is the default and the most foolproof.
- **Roundover Bit**: no dogbones. Instead the edges of the fingers are rounded over so they fit the round corners, using a roundover bit picked under Tools. Use a roundover with a radius of half the cutting bit's diameter (so with a 1/4" cutting bit use a 1/8" roundover). The **Cut Depth** box turns yellow if it is more than half the cutting bit's diameter, because that's usually a mistake. The toolpath is called "Finger Roundover".
- **Moulding** (new, still being tested): no dogbones. The finger edges are rounded with a moulding toolpath that is loaded from the gadget's `Templates` folder (`Finger Moulding.ToolpathTemplate`). It runs along both sides of every finger and is cut with the box's cutting bit. A **Finger Clearance** cut also runs across the bottom of each gap between fingers, one bit diameter out from the bottom and half a bit diameter deep. On VCarve 13 and later the gadget makes the toolpath itself, without the template: the box's cutting bit cuts it at a 10% stepover, and VCarve doesn't ask about the template. On older versions, when VCarve asks *"Would you like to apply this template to all sheets"*, answer **Yes**. If a sheet ends up without its moulding toolpath, the gadget tells you which one. Sheets without finger joints (e.g. a divider sheet) may be left with an empty toolpath group, which you can delete.
- **Ball nose** (new, still being tested): the same as Moulding, but the moulding toolpaths are cut with a ball nose bit you pick on the **Ball Nose** row under Tools. If you pick a bit that isn't a ball nose, its name turns yellow as a warning. On VCarve 13 and later the box's cutting bit roughs the edges out first, as the area clearance tool.

With Roundover Bit, Moulding and Ball nose, the finger edges are machined *before* the parts are cut out, so the parts can't move while that's done.

**Dovetail** makes dovetailed corners. Set the **Dovetail Angle** (45 to 85 degrees). If your bit won't fit the joint, the error message suggests other widths or angles that will. The dovetail sockets get a "Fluting Dovetails" toolpath on the "Fluting Vectors" layer, as well as the normal cutout. That toolpath is created with the cutting tool. Check its tool before you run it. On VCarve 13 and later the angled socket walls are cut by a **Dovetail Moulding** toolpath instead (rails on the "Dovetail Rails" layer, the wall's cross-section on "Dovetail Profile"), so the walls get the dovetail angle with the normal cutting bit. If it can't be made, a message says why and the vectors stay for making it by hand.

Dovetails come with some limitations, because some parts of a dovetailed box have to be cut from their *outside* face (the face that lies on the spoilboard is the inside):

- **No Dogbones choice.** The Dogbones dropdown and the roundover / moulding options are box joints only.
- **No Blind fingers dividers.** The blind sockets would be cut into the outside face and show. Blind fingers is taken out of the Dividers dropdown on a dovetail box. Fingers is picked instead if you had chosen it, and saved or imported settings asking for it are refused. Use Fingers, Grooved or Loose insert instead.
- **No groove in the Front for a Grooved bottom or Grooved lid**, unless you ask for one. The Front's groove would have to go into the face that lies on the spoilboard. You have two options:
  - Leave **Reverse Front for groove on own sheet** (Grooved bottom) / **Reverse Front for lid groove on own sheet** (Grooved lid) unticked. The Front gets no groove, and the panel stops at the Front's inside face instead of reaching into it.
  - Tick it. An extra sheet called **"Front Groove (flipped)"** is made. After cutting the Front, turn it over (left to right), stand it upright with its bottom edge against the left (X0) stop, push it into the sheet's lower left corner (against the Y0 stop) and run the groove toolpath there. If both the bottom and the lid groove are flipped, they are both cut on that same sheet, so you only turn the Front over once. The outline on that sheet is only for reference.
- The **Back never gets a groove** for a Grooved bottom or lid, whatever the joint type. The Back is the open end the panel slides in through (see Grooved below).

### Joint widths, allowance and layout

- **Side joints / Lid joints / Bottom joints**: the width of the fingers or tails on each set of edges. **Show all joint widths** shows the lid and bottom ones. Otherwise they follow the side joints.
- **Allowance**: extra material taken out of the joints so they fit together. At most half the bit diameter. A too-large allowance gives a warning instead of broken toolpaths.
- **Part Spacing**: the gap between parts on the sheet. Less than twice the bit diameter (including 0) uses twice the bit diameter.
- **Clamping Margin**: the strip around the edge of the sheet that is kept clear for clamps.
- **Sheet handling**: **Single** packs parts onto one sheet per material; parts that don't fit are placed *outside* the sheet boundary. **As needed** adds sheets as required. **Individual** creates a separately named sheet for each part, including each divider; existing sheet names are never reused. **Assembled** (VCarve 13 and later, with the Assembly View) lays the parts out as Individual does, then simulates each sheet, removes the waste and puts the parts together in the Assembly View as a group named "Simple Box". It needs toolpaths, and the simulation of every sheet takes a while. On older versions the option is not offered.
- **Part Layout**: **Best Fit** turns each part whichever way fits best, **Horizontal** never rotates parts, **Vertical** rotates every part 90 degrees.

With Single or As needed, additional sheets are named after the sheet you started on with "-2", "-3"... added. Individual and Assembled name each sheet after its part, adding a number when needed. If the sheet you started on is empty (no vectors and no toolpaths) it is used for one of the parts and renamed; otherwise it is left untouched. Parts that are thinner than the material (a thin bottom, lid or dividers) always go on sheets of their own. Each of those sheets is set to that thickness and gets its own cutout depth (see Lid and bottom types and Dividers).

### Faces To Machine

Untick a face to leave it out. The rest of the box is still made exactly the same size, so you can recut a single damaged part or cut a box in batches. This does **not** make a box without that part: for a box with no lid or no bottom, set **Lid Type** or **Bottom Type** to None.

**Create joints to un-checked faces** decides what happens on the edges where a missing face would have joined:

- **Ticked**: the joints are still cut there. Use this to recut a part for a box that already exists, so it fits the parts you already have.
- **Unticked**: those edges are left plain. Use this for a box that really doesn't have that face, e.g. a tray with no Front.

**Dividers** is also in this list. With dividers ticked and no box face ticked, *only the dividers* are made, still sized from the box settings. That is handy for cutting a new loose insert for a box you've already built.

### Lid and bottom types

| Type | Lid | Bottom | Notes |
|---|---|---|---|
| **Inset** | yes | yes | A panel that drops into the box, with a rabbet half the material thickness deep. |
| **Fingers** | yes | yes | A panel finger-jointed (or dovetailed) into the walls like the corners. |
| **Flat** | yes | yes | A plain panel that sits on (or under) the walls. The walls are shortened by its thickness. |
| **None** | yes | yes | No lid / no bottom. The walls are full height. |
| **Open Chamfer** | yes | no | An open box. Front and Back each get their own **height** (lower than the box makes an overhang on that side) and **chamfer angle**, so the Left and Right walls are chamfered down to them. |
| **Grooved** | yes | yes | A sliding panel in a groove. See below. |

#### Grooved bottom and Grooved lid (sliding panels)

A groove is cut into the inside of the **Left, Right and Front** walls, near the bottom edge for a bottom or near the top edge for a lid. The **Back** is left open (for a bottom) or shortened to the underside of the lid (for a lid), so the panel slides in from the back. A Grooved bottom is normally glued in once it is in place.

- **Thickness**: the bottom / lid can be thinner than the box material. It is then cut from separate stock on its own sheet ("Bottom Panel 0.25", "Lid Panel 0.125"...), which gets its own cutout depth. A bottom and lid of exactly the same thickness share one sheet ("Bottom + Lid Panel ..."). The Thickness box turns yellow to remind you that you need that stock.
- **Groove width**: the height of the slot. If the panel is thicker than the groove, a **rabbet** is milled around its edges (Left, Right and Front) down to the groove width so it still fits. For a lid the rabbet is on the *top* face, so the lid's top can sit flush with the walls. The Groove width box turns yellow and its tooltip tells you how deep that rabbet is. **Rabbet correction** fine-tunes the rabbet depth (positive = looser fit).
- **Groove depth**: how far the groove goes into the walls. Deeper than half the wall thickness gives an orange warning (the wall behind the groove gets weak). A groove that goes through the wall is an error.
- **Groove offset** and **Offset to**: where the groove sits. It is measured from the bottom edge of the walls (bottom) or the top edge (lid) to either the groove itself, or to the panel's underside (bottom, e.g. to set the clearance under a drawer) / the lid's top face (lid, 0 = flush). If 3 mm or less of wall is left beside the groove, you get an orange warning.
- **Clearance**: taken off how far the panel reaches into each groove, for an easier slide.
- With box joints the Front's groove stops half a thickness short of each corner so it doesn't break through the joint. With dovetails the Front gets no groove unless you use the flip sheet (see Dovetail above).
- **Grip** (lid only, on the Grip tab): **None** (the lid ends flush with the Back), **Finger Hole** (round or rectangular, cut through or as a recess of a set depth), **Grab Handle** (a tab that sticks out past the Back: Square, Rounded or Arc) or **Indented Handle** (a grab handle with a finger hole in it). At least 3 mm of lid has to stay behind a finger hole, and a recess deeper than half the lid gives a warning. The Grip tab's title shows which grip is chosen.

### Dividers

Tick **Dividers** under Faces To Machine and the Divider Options section opens. Set **Rows** (compartments front to back) and **Columns** (compartments left to right). The top-view drawing is to scale.

- **Sizing compartments**: type a size into any row or column box and it is **locked** (lock icon). The free rows / columns take up the difference. Click the lock to unlock it. **Space Evenly** shares the remaining space out among the unlocked ones. Changing the count, the box Width / Depth or the divider thickness spaces everything evenly again and unlocks it. A size that leaves no room for the others turns red and is explained under the drawing.
- **Count / Spacing**: Count means you set how many dividers there are. Spacing means you give the smallest gap and as many dividers as fit are made, all equal (up to 50).
- **Crossing dividers** (both rows and columns) are half-lapped where they cross: the across dividers are notched from the top, the along dividers from the bottom.
- **Thickness**: starts at the material thickness. Dividers of a different thickness go on sheets of their own, sized for that thickness, with their own cutout depth. They can share a sheet with a thin bottom / lid of the same thickness.
- **Top inset**: 0 = the dividers run right up to the lid (and finger into it). More than 0 = they stop that far below the top and no longer finger into the lid.

How the dividers are held (the **Dividers** dropdown):

| Joint | What's cut | Notes |
|---|---|---|
| **Fingers** | Through slots in the walls, and in the bottom / lid when those are Fingers, Flat or Inset. | The finger ends show on the outside of the box. Slots are always dogboned, whatever the Dogbones setting, because a divider's fingers can't be rounded on both faces. |
| **Blind fingers** | Sockets pocketed from the inside to the **Finger length** (2/3 of the thickness to start with). They don't go through. | Nothing shows outside. **Box joints only** (see Dovetail limitations). Always dogboned. |
| **Grooved** | Grooves in the inside faces, divider thickness + allowance wide, half the wall thickness deep. | A groove in the Back under a sliding lid stops at the lid's underside. |
| **Loose insert** | Nothing is cut into the box. | The dividers are only half-lapped to each other and the whole grid lifts out. You need **at least 2 rows and 2 columns**. **Clearance** makes the dividers that much shorter at each end. Top inset sets the height. You can change the layout later just by cutting a new insert. |

### Tools section

- **Cutting**: the end mill that cuts out the parts, the joints, the grooves and pockets, and the divider slots.
- **Roundover** / **Ball Nose**: only shown for those Dogbones choices.
- **No toolpath**: draws the vectors only, with no toolpaths.

While Tools is folded, its title shows the cutting tool, or turns red when a tool is missing.

### Saving, re-opening and sharing settings

- Pressing OK remembers your settings (and bits) as the gadget's defaults for next time. Cancel only keeps the window settings (zoom, dark mode, folded sections).
- The settings are also saved **in the job**. Run the gadget again in the same job and it opens with the settings that box was made with, so you can recreate or tweak it.
- **Export** writes the settings to a file (it doesn't make a box). **Import** loads them back. The file also records the material and bits, which makes it useful to attach when you report a problem.

### Dialog options (bottom of the dialog)

- **Label faces**: writes the part names (FRONT, LEFT, DIVIDER 1...) onto the parts.
- **Dark mode**.
- **Single section**: only one of the right-hand sections is open at a time. Click any blue section title to fold or unfold it. Folded titles show a summary (e.g. "LID TYPE - Grooved", "DIVIDER OPTIONS - 3x2").
- **Zoom Level**: makes the dialog bigger for high-DPI screens. Auto picks one for you.
- Pressing **Enter** in a box works like Tab (it calculates the box, so you can type formulas such as `10-2*0.75`). It doesn't press OK.

### Good to know

- Sizes are **outside** sizes. The inside is the outside less two material thicknesses (and less the lid / bottom as described above).
- Set the job's material thickness first. It is the wall thickness and drives every joint.
- Use Lid / Bottom Type **None** for an open box. Unticking Lid / Bottom under Faces To Machine only skips cutting that part.
- **Blind fingers** dividers only work with box joints.
- With dovetails, the **Front** gets no groove for a Grooved bottom or lid unless you use the "Reverse Front ... on own sheet" flip sheet. The **Back** never gets one on any box, because the panel slides in through it.
- Thin bottoms, lids and dividers go on their own sheets, set to their own thickness. Have that stock ready.
- **Moulding** and **Ball nose** are new: try them on scrap first. Before VCarve 13, answer **Yes** when VCarve asks to apply the template to all sheets.
- If the bit is too big for a joint, groove or notch, the error message says so and usually suggests a size that works.


### How can I help?

First get setup to use the git repository (repo) for development purposes, the easiest way to do this is to clone the repo into your vectric gadgets directory and from there you can work with the code directly. It is recommended that you create a branch for your work which can then be submitted back to the repository as a PR for approval and release.

To do this follow these steps

1. Install GIT on your machine, Git is available from [Git - Install for Windows](https://git-scm.com/install/windows)

2. Now that you have git installed open a PowerShell command prompt, I really like to use the Windows Terminal app available here for running my PowerShell windows [Windows Terminal installation | Microsoft Learn](https://learn.microsoft.com/en-us/windows/terminal/install)

3. I also recommending installing the code editor VSCode it makes working with Git a lot easier [Download Visual Studio Code - Mac, Linux, Windows](https://code.visualstudio.com/download)

4. use the following command if you're running VCarve Pro v12.5, change that last bit if you're using different vectric software

   `cd C:\users\public\Documents\Vectric Files\Gadgets\VCarve Pro V12.5`

5. now put the repo in this code location with the following command

   `git clone https://github.com/gremlin529/Vectric-Box-Gadget.git Simple_Box_Creator_Dev`

6. this puts a copy of the current code in your Vectric gadgets directory and you can now actually start up vectric and you'll see a new gadget called “Simple Box Creator dev” and under that you can run it

7. type `cd Simple_Box_Creator_Dev`

8. `code .`

9. Now you should have a code editor opened and can edit and view the lua file for the script and the html and stylesheets for the html

10. to create a new branch to make changes in type something like `git switch -c users/<user name>/<branchname>` where the name is something descriptive about what you are doing for instance I might have used `git switch -c users/gremlin/bottomtabs`
    
11. Now you can work on the code as you'd like making edits and such, at anytime you can create a commit back to your branch (look up the commands `git commit` and `git push` or most editors will do this for you. It's a good idea to compare the changes before you push the commit to ensure that there's no inadvertent changes included. 

It would be a good idea to watch or look up some basic tutorials on working with GIT if you don't have the experience, but using VS Code you can push code up to your branch and then from the github ux create a pull request to reintegrate that code back into the project

## How Releases work

I have created a powershell script called MakeRelease.ps1 which when run will take a version number it will generate the proper files to release a version of the gadget and places it in the releases directory where it can also be pushed for review. In doing this it will do all the work of renaming the files from _dev version to the running version for you.

It will create a `.vgadget` file in the releases directory which can then be uploaded on the git-hub releases tab for the project. It's recommended you create beta releases out of the branch they're created in with an appropriate label e.g. `12_1_beta1` Once a release is ready to finalise you can create a pull request to bring it back to main using the Git-hub ui. This pull request should be reviewed again to make sure you 
