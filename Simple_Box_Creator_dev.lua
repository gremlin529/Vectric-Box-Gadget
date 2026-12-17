-- VECTRIC LUA SCRIPT
-------------------------------------------------------------------------------------------------------------------------------------------
-- Gadgets are an entirely optional software add-in to Vectric's core software products. 
-- They are provided 'as-is', without any express or implied warranty, and you make use of them entirely at your own risk.
-- In no event will Vectric Ltd. be held liable for any damages arising from their use.

-- Modification and re-use of the gadget source may or may not be allowed by the gadget author. Please read carefully any copyright notices -- included in the gadget source.

-- The notice at the head of the gadget source files may not be removed or altered from any source distribution.
-------------------------------------------------------------------------------------------------------------------------------------------
-- 
-- Want to Contribue to this gadget or learn more about it? 
--
--                       
-- █▀▀ █ ▀█▀ █░█ █░█ █▄▄       https://github.com/gremlin529/Vectric-Box-Gadget
-- █▄█ █ ░█░ █▀█ █▄█ █▄█
--
-- this repository contains the latest version of the gadget, and is where you can submit issues or pull requests to contribute to the project.
-- also includes the readme file on how to contribute to the project and how to build the gadget from source.
--
-------------------------------------------------------------------------------------------------------------------------------------------
-- Added Disclaimer Information Above                                                                   -- by Sharkcutup 11/10/2023
-- Added "Allowance" to the Registry Load and Save Dialog                                               -- by Sharkcutup 11/10/2023
-- Changed the Select Tool (in .html file) to where tool info shows next to button instead of under it. -- by Sharkcutup 11/10/2023
-- Added Images Folder put all Images in it and Updated .html file to recognize them.                   -- by Sharkcutup 11/10/2023 
-- Changed Version to 1.5                                                                               -- by Sharkcutup 11/10/2023
-- Added Notes at appropriate lines marked by Sharkcutup (line numbers change with revisions)           -- by Sharkcutup 11/11/2023
-- Changed Joint Type Names to "Finger Joint" and "Dovetail Joint" also added to Joint Width:--(Centre to Centre)-- by Sharkcutup 09/09/2025
-- Added User-defined Material Edge Distance for parts Location applied to Material Sheet               -- by Sharkcutup 11/4/2025
-- Added some error-trapping into the gadget too                                                        -- by Sharkcutup 11/4/2025
-- Changed Warning Messaage when not enough Material for Parts.                                         -- by Sharkcutup 11/14/2025
-- Changed up the User Interface a bit by colorizing and defining lines of images                       -- by Sharkcutup 11/23/2025
-- Added a separate field for the width of the bottom tabs vs side tabs                                 -- by Gremlin 2/27/2026
-- Renamed the Gadget and stopping the upkeep of these comments as we're in GitHub now and the history is preserved there.    2/27/2026     
-- June 21st, just to give proper credit Gremlin ported Sharkcutup's amazing fluting dovetail code to the project, per github history (see above)
-------------------------------------------------------------------------------------------------------------------------------------------
-- It is provided 'as-is' with changes made, without any express or implied warranty, and you make use of them entirely at your own risk.
-- In no event will "Sharkcutup" be held liable for any damages arising from this gadgets use.
-- In no event will "Gremlin" be held liable for any damages arising from this gadgets use.

-------------------------- Sharkcutup is NOT The Origianl Owner/Writer of this Gadget 11/23/2025  -----------------------------------------
---------------------------- Gremlin is NOT The Origianl Owner/Writer of this Gadget 2/272026  --------------------------------------------
-------------------------------------------------------------------------------------------------------------------------------------------

-- remove this line before shipping it's to use the ZeroBrane studio debugger per https://www.jimandi.com/SDK/index.php/ZeroBrane_Studio_Setup
-- require("mobdebug").start()
-- want to turn this on but there's several bits of code that 
-- need addressing first
require("strict")

G_version = "dev"                                                 
G_subVersion = "development"                                      
G_title = "Simple Box Creator"
G_width = 1240
G_height = 940                                               
G_htmlFile = "Simple_Box_Creator_" .. G_version .. ".html"       
G_fingerSideLayerName = "Finger Roundover"
G_boxLayerName = "Box"
G_labelsLayerName = "Labels"
G_cutoutLayerName = "CutOut"
G_bottomLayerName = "Bottom Panel"              -- Grooved bottom thinner than the material: its own layers + cutout toolpath -- by Claude 10/9/2026
G_bottomCutoutLayerName = "CutOut Bottom"
G_lidLayerName = "Lid Panel"                    -- Grooved lid thinner than the material: its own layers + cutout toolpath -- by Claude 10/25/2026
G_lidCutoutLayerName = "CutOut Lid"
G_flipOutlineLayerName = "Front Flip Outline"   -- Dovetail + Grooved: End 1 turned over, groove cut on its own sheet -- by Claude 10/9/2026
G_flipSheetName = "Front Groove (flipped)"
G_doveTailAngleDegrees = 80
G_scriptPath = ""                               -- set in main(), the moulding templates are under it -- by Claude 12/1/2026
-- Moulding finger edges: how much the rails (finger sides) stop short of the
-- inside end of the finger, times the cutting bit diameter. 0 = full length,
-- 0.5 = half a bit diameter shorter at the inside end; the outside end stays.
-- Change freely (FingerSides.xlua, AddRails).                   -- by Claude 12/1/2026
G_mouldingRailInsideTrim = 0.5
-- Moulding finger edges, Finger Clearance (FingerSides.xlua): a line across the
-- throat of each gap between fingers, this far out from the throat, cut ON the
-- line by the cutting bit this deep. Both times the cutting bit diameter.
--                                                               -- by Claude 12/8/2026
-- Offset was 0.5; the line belongs another 0.5 bit diameters further out
-- (checked in VCarve).                                          -- by Claude 12/8/2026
G_fingerClearanceOffset = 0.5
G_fingerClearanceDepth = 0.5
-- How far the Finger Clearance cut reaches sideways into the finger on each side
-- of the gap, times the cutting bit diameter. 0.5 = the line runs side to side
-- (the bit's radius past each end); less pulls the line's ends in, more pushes
-- them out; 0 = the bit stops flush with the finger sides.     -- by Claude 12/8/2026
G_fingerClearanceIntoFingers = 0.25
-- Finger Clearance in the gap at the end of an edge that runs out to the part's
-- outside corner: only the finger's own inside corner needs clearing, so the
-- line is this long from the finger side, times the cutting bit diameter (never
-- longer than the gap). A gap that ends in another inside corner (e.g. the
-- sliding lid's strip) gets a line its whole length (FingerSides.xlua,
-- EndGapLine).                                                  -- by Claude 12/11/2026
G_fingerClearanceEndGapLength = 1.0
-- Moulding finger edges (trial): true = the toolpaths the templates create get
-- the cutting bit used for the rest of the box, swapped in before the
-- recalculate; false = they keep the template's own bit (FingerSides.xlua).
--                                                               -- by Claude 12/2/2026
G_mouldingUseBoxTool = true
-- Moulding toolpaths made through the API, on VCarve 13 and later. true = the
-- dovetail socket walls are cut by a Dovetail Moulding toolpath, and the Moulding
-- and Ball nose finger edges get their toolpath from the API too. false (and
-- always before version 13) = the dovetails get the fluting toolpath and the
-- finger edges the template in Templates (UsesMouldingApi in Helpers.xlua).
--                                                               -- by Claude 12/11/2026
G_useMouldingApi = true
-- Finger edges made through the API: the moulding toolpath's stepover, times the
-- cutting bit diameter. The Ball nose bit keeps its own stepover. The API
-- always uses the box's bit for Moulding, whatever G_mouldingUseBoxTool says.
--                                                               -- by Claude 12/11/2026
G_fingerMouldingStepover = 0.1
-- Dovetail Moulding (VCarve 13 and later, Dovetails.xlua): the angled socket
-- walls are cut by a moulding toolpath with the cutting bit instead of flutes.
-- The rails start this far past the part's edge and stop this far short of the
-- socket's bottom, both times the cutting bit diameter (0.5 = the bit's edge
-- ends on the socket's bottom, as the last flute did). The wall sits
-- G_dovetailMouldingClearance into the material (the 0.02 the flutes used).
--                                                               -- by Claude 12/11/2026
G_dovetailRailEdgeExtension = 0.5
G_dovetailRailDeepTrim = 0.5
G_dovetailMouldingClearance = 0.02
-- Moulding through the API with a second bit (Ball nose): the cutting bit is the
-- area clearance tool and leaves this much for the finishing bit, times the
-- cutting bit diameter. With one bit there is no clearance pass. -- by Claude 12/11/2026
G_mouldingRoughingAllowance = 0.1

local libraryModule

-- Document variables are numeric only. Keep the option names and any
-- string-to-number mappings together so the document can restore the dialog.
local documentOptionFields = {
  "width", "height", "depth", "InMM",
  "useAllJointWidths", "sideOrAllTabWidth", "bottomTabWidth", "lidTabWidth",
  "allowance", "partSpacing", "clampingMargin", "dovetailJoint", "dovetailAngleDegrees",
  "bottomGrooveWidth", "bottomGrooveOffsetInput", "bottomGrooveDepth", "bottomFrontGrooveFlip",
  "bottomThickness", "bottomGrooveClearance", "bottomRabbetDepthCorrection",
  "lidThickness", "lidGrooveWidth", "lidGrooveDepth", "lidGrooveClearance",
  "lidRabbetDepthCorrection", "lidFrontGrooveFlip", "lidHoleSize", "lidHoleLength",
  "lidHoleThrough", "lidHoleDepth", "lidHoleDistance", "lidHoleRadius",
  "lidGripOverhang", "lidGripWidth", "lidGripRadius", "end1Height", "end2Height",
  "end1ChamferAngle", "end2ChamferAngle", "label_faces", "no_toolpath",
  "create_dogbones", "useSingleSheet", "roundover_cut_depth",
  "create_tabs_for_missing_faces"
  -- the divider options are appended in main(), once Dividers.xlua is loaded -- by Claude 11/26/2026
}

local documentEnumFields = {}

local function SaveOptionsToDocumentVariables(doc_vars, options)
  for _, name in ipairs(documentOptionFields) do
    local value = options[name]
    if type(value) == "boolean" then value = value and 1 or 0 end
    if type(value) == "number" then AddDocumentVariable(doc_vars, "SimpleBoxCreator_" .. name, value) end
  end
  for name, mapping in pairs(documentEnumFields) do
    local value = mapping[options[name]]
    if value then AddDocumentVariable(doc_vars, "SimpleBoxCreator_" .. name, value) end
  end
  for _, name in ipairs({ "lid", "bottom", "side1", "side2", "end1", "end2" }) do
    AddDocumentVariable(doc_vars, "SimpleBoxCreator_face_" .. name, options.facesToMake[name] and 1 or 0)
  end
  AddDocumentVariable(doc_vars, "SimpleBoxCreatorBox", 1)
end

local function LoadOptionsFromDocumentVariables(doc_vars, options)
  if GetDocumentVariable(doc_vars, "SimpleBoxCreatorBox") ~= 1 then return false end
  for _, name in ipairs(documentOptionFields) do
    local value = GetDocumentVariable(doc_vars, "SimpleBoxCreator_" .. name)
    if value ~= nil then
      if type(options[name]) == "boolean" then value = value ~= 0 end
      options[name] = value
    end
  end
  for name, mapping in pairs(documentEnumFields) do
    local saved = GetDocumentVariable(doc_vars, "SimpleBoxCreator_" .. name)
    if saved ~= nil then
      for value, code in pairs(mapping) do if code == saved then options[name] = value; break end end
    end
  end
  if GetDocumentVariable(doc_vars, "SimpleBoxCreator_sheetHandling") == nil then
    local legacySingleSheet = GetDocumentVariable(doc_vars, "SimpleBoxCreator_useSingleSheet")
    if legacySingleSheet ~= nil then
      options.sheetHandling = legacySingleSheet ~= 0 and "Single" or "As needed"
    end
  end
  options.useSingleSheet = options.sheetHandling == "Single"
  for _, name in ipairs({ "lid", "bottom", "side1", "side2", "end1", "end2" }) do
    local value = GetDocumentVariable(doc_vars, "SimpleBoxCreator_face_" .. name)
    if value ~= nil then options.facesToMake[name] = value ~= 0 end
  end
  return true
end

-- MotazA 16/9/2020 check if job Exists 
---
--- Main Function for Gadget 
---
---@param script_path any
---@diagnostic disable-next-line: lowercase-global
function main(script_path)
  local libraryModule = assert(loadfile(script_path .. "\\Helpers.xlua"))(libraryModule)
  libraryModule = assert(loadfile(script_path .. "\\Dovetails.xlua"))(libraryModule)
  libraryModule = assert(loadfile(script_path .. "\\SheetArrangement.xlua"))(libraryModule)
  libraryModule = assert(loadfile(script_path .. "\\CreateFaces.xlua"))(libraryModule)
  libraryModule = assert(loadfile(script_path .. "\\Dividers.xlua"))(libraryModule)   -- after CreateFaces, before DisplayDialog -- by Claude 11/26/2026
  libraryModule = assert(loadfile(script_path .. "\\FingerSides.xlua"))(libraryModule)   -- finger side roundover / moulding -- by Claude 12/1/2026
  libraryModule = assert(loadfile(script_path .. "\\Assembly.xlua"))(libraryModule)   -- sheet handling Assembled (VCarve 13+) -- by Claude 12/11/2026
  G_scriptPath = script_path   -- for the moulding templates (FingerSides.xlua) -- by Claude 12/1/2026
  libraryModule = assert(loadfile(script_path .. "\\DisplayDialog.xlua"))(libraryModule)

  -- the divider options are saved with the document too -- by Claude 11/26/2026
  for _, name in ipairs(DividerDocumentFieldNames()) do
    documentOptionFields[#documentOptionFields + 1] = name
  end

  -- FaceJointType is provided by the loaded gadget modules, so build mappings
  -- that reference it only after those modules have initialized.
  documentEnumFields = {
    lidType = { [FaceJointType.Inset] = 1, [FaceJointType.Fingers] = 2, [FaceJointType.None] = 3,
      [FaceJointType.OpenChamfer] = 4, [FaceJointType.Grooved] = 5, [FaceJointType.Flat] = 6 },
    bottomType = { [FaceJointType.Fingers] = 1, [FaceJointType.Flat] = 2,
      [FaceJointType.None] = 3, [FaceJointType.Grooved] = 4 },
    bottomGrooveOffsetRef = { Groove = 1, Bottom = 2 },
    lidGrooveOffsetRef = { Groove = 1, Lid = 2 },
    lidGripType = { None = 1, ["Finger Hole"] = 2, ["Grab Handle"] = 3, ["Indented Handle"] = 4 },
    lidHoleShape = { Round = 1, Rectangle = 2 },
    lidGripShape = { Square = 1, Rounded = 2, Arc = 3 },
    partLayout = { Auto = 1, Normal = 2, Rotated = 3 },
    sheetHandling = SheetHandlingCodes,
    fingerEdgeMethod = FingerEdgeMethodCodes,   -- Roundover / Moulding (FingerSides.xlua) -- by Claude 12/1/2026
    ZoomLevel = { Auto = 1, ["100%"] = 2, ["125%"] = 3, ["150%"] = 4,
      ["175%"] = 5, ["200%"] = 6, ["225%"] = 7, ["250%"] = 8 },
    dividerJoint = DividerJointCodes,  -- Dividers.xlua -- by Claude 11/26/2026
    dividerMode = DividerModeCodes,    -- Count / Spacing -- by Claude 11/27/2026
    dividerDirection = DividerDirectionCodes,   -- Across / Along / Both -- by Claude 11/27/2026 (hardi)
    dividerAlongMode = DividerModeCodes
  }

  local job = VectricJob()
  local mtl_block = MaterialBlock()

  if not job.Exists then
    DisplayMessageBox("No job loaded.")
    return false
  end

  -- Sample code to iterate through document variables
  -- and see all that exist
  local doc_vars = job.DocumentVariables

  -- Remember which sheet was active when the gadget started, so all of the
  -- gadget's sheets get named after it (this exact name for the first sheet,
  -- then "<name>-2", "-3", ... for any additional ones) instead of always
  -- assuming a sheet literally named "Sheet 1" exists.
  local base_sheet_id = job.SheetManager.ActiveSheetId
  local base_sheet_name = job.SheetManager:GetSheetName(base_sheet_id)

  ----------------------- Gadget Options Default Settings --------------------------------
  local options = {}

  options.width = 18                        --- width  default               
  options.height = 12                       --- height default              
  options.depth = 14                        --- depth default   
  options.InMM = false                      --- These are in mm or inches

  options.start_point = Point2D(0,0)
  options.thickness = mtl_block.Thickness;

  options.useAllJointWidths = false         --- show all joint width options (if false then only show one joint width option and use it for all joints)
  options.sideOrAllTabWidth = 0.3                --- all or side widths depending on the above
  options.bottomTabWidth = 1.0              --- joint width for the bottom (as a separate value)   
  options.lidTabWidth = 1.0                 --- joint width for the top (as a separate value)

  options.allowance = 0.0                   --- allowance default 
  options.partSpacing = 0.0                 --- spacing between parts
  options.clampingMargin = 0.75             --- edge margin default

  options.dovetailJoint = false             --- if false means we're making box joints, true dovetails
  options.dovetailAngleDegrees = G_doveTailAngleDegrees --- angle of the dovetail joint in degrees, only used/shown when dovetailJoint is true
  options.lidType = FaceJointType.Inset -- default lid type is inset
  options.bottomType = FaceJointType.Fingers -- default bottom type is tabbed
  options.bottomGrooveWidth = options.thickness --- Grooved bottom only: width of the groove slot (defaults to material thickness, set independently for e.g. a thinner slide-in panel) -- by Claude 9/18/2026
  options.bottomGrooveOffset = 0.25 + options.bottomGrooveWidth --- Grooved bottom only: distance from the wall's outer bottom edge up to the TOP of the groove (must be >= groove width)      -- by Claude 9/18/2026, updated 9/21/2026
  options.bottomGrooveOffsetRef = "Groove"    --- Grooved bottom only: what the groove offset in the dialog is measured to - "Groove" (bottom of the groove) or "Bottom" (underside of the bottom panel). Internally options.bottomGrooveOffset stays "to the TOP of the groove" (#86) -- by Claude 10/15/2026
  options.bottomGrooveOffsetInput = 0.25      --- Grooved bottom only: the groove offset as entered in the dialog, see bottomGrooveOffsetRef -- by Claude 10/15/2026
  options.bottomGrooveDepth = 0.125         --- Grooved bottom only: how deep the groove is plowed into Side1/Side2/End1              -- by Claude 9/18/2026
  options.bottomFrontGrooveFlip = false    --- Grooved bottom + Dovetail joints only: cut End 1's groove from the other side, on its own sheet (End 1 turned over, lower left corner against the sheet's X0/Y0 stops) -- by Claude 10/9/2026
  options.bottomThickness = 0               --- Grooved bottom only: thickness of the bottom panel. 0 (nothing saved yet) or anything thicker than the material means "use the material thickness" (resolved below, before the dialog opens). A rabbet (Falz) is milled along Side 1/Side 2/End 1's edges only where the panel is thicker than the groove width -- by Claude 10/9/2026 (replaces bottomSameMaterial)
  options.bottomGrooveClearance = 0.01      --- Grooved bottom only: clearance ("Luft") subtracted from how far the panel reaches into each of the 3 grooves, for an easier slide fit -- by Claude 9/21/2026
  options.bottomRabbetDepthCorrection = 0   --- Grooved bottom only: fine-tune correction added to the computed rabbet depth (thickness minus groove width) -- by Claude 9/21/2026
  -- Grooved (sliding) lid: the mirror image of the Grooved bottom - grooves near the top edge of Left,
  -- Right and Front, the Back shortened to the lid's underside so the lid slides in from the back, with a
  -- grip tab sticking out past the Back.                                                        -- by Claude 10/25/2026
  options.lidThickness = 0                  --- Grooved lid only: lid thickness. 0 or thicker than the material = material thickness (resolved below)
  options.lidGrooveWidth = options.thickness --- Grooved lid only: width of the lid groove slot
  options.lidGrooveDepth = 0.125            --- Grooved lid only: how deep the lid groove is cut into Left/Right/Front
  options.lidGrooveOffsetRef = "Groove"     --- Grooved lid only: the offset in the dialog is measured from the top edge to the top of the groove ("Groove") or to the top face of the lid ("Lid")
  options.lidGrooveOffsetInput = 0.25       --- Grooved lid only: the offset as entered, see lidGrooveOffsetRef. Internally options.lidGrooveOffset = top edge down to the groove's lower edge
  options.lidGrooveOffset = options.lidGrooveOffsetInput + options.lidGrooveWidth
  options.lidGrooveClearance = 0.01         --- Grooved lid only: clearance subtracted from how far the lid reaches into each groove
  options.lidRabbetDepthCorrection = 0      --- Grooved lid only: correction added to the rabbet depth (lid thickness minus groove width)
  options.lidFrontGrooveFlip = false        --- Grooved lid + Dovetail joints only: cut Front's lid groove from the other side, on the flip sheet (like bottomFrontGrooveFlip) -- by Claude 10/26/2026
  options.lidGripType = "Grab Handle"       --- Grooved lid only: "None", "Finger Hole", "Grab Handle" (grip tab that overhangs the Back) or "Indented Handle" (tab with a hole, may sit in the overhang) -- by Claude 10/26/2026, 10/27/2026
  options.lidHoleShape = "Round"            --- Grooved lid, Finger Hole: "Round" or "Rectangle"
  options.lidHoleSize = 1.0                 --- Grooved lid, Finger Hole: diameter of a Round hole / width (across the lid) of a Rectangle
  options.lidHoleLength = 0.75              --- Grooved lid, Finger Hole: length (along the depth) of a Rectangle hole -- by Claude 10/27/2026
  options.lidHoleDistance = options.thickness + 0.25  --- Grooved lid, Finger Hole: from the lid's rearmost edge (back edge, or tip of the grip tab) to the near edge of the hole, min 3 mm
  options.lidHoleRadius = 0.25              --- Grooved lid, Finger Hole: corner radius of a Rectangle hole
  options.lidHoleThrough = true             --- Grooved lid, Finger Hole: cut right through the lid (false = recess lidHoleDepth deep in the top face) -- by Claude 10/27/2026
  options.lidHoleDepth = 0.25               --- Grooved lid, Finger Hole: depth of the recess when not cut through
  options.lidGripOverhang = 0.75            --- Grooved lid only: how far the grip tab sticks out past the Back (0 = no grip tab)
  options.lidGripWidth = 3                  --- Grooved lid only: width of the grip tab
  options.lidGripShape = "Rounded"          --- Grooved lid only: "Square", "Rounded" or "Arc"
  options.lidGripRadius = 0.5               --- Grooved lid only: corner radius for the "Rounded" grip tab
  options.end1Height = options.height       --- "Side Overhang": End 1's own height. Equal to options.height by default (no overhang). Set it lower than
  options.end2Height = options.height       --- the box height and Side 1/Side 2 (always cut "height" tall) will overhang End 1/End 2 by their own difference,
                                             --- independently - so Front and Back can each have their own overhang. Only used when Lid Type = Open Chamfer. -- by Claude 9/20/2026
  options.end1ChamferAngle = 45             --- "Side Overhang": angle (degrees, measured from vertical) of End 1 (Front)'s own chamfer; 45 = classic symmetric chamfer (its horizontal run is derived from this angle and the actual overhang, not typed in directly) -- by Claude 9/20/2026
  options.end2ChamferAngle = 45             --- "Side Overhang": angle (degrees, measured from vertical) of End 2 (Back)'s own chamfer, independently of End 1's -- by Claude 9/20/2026
  options.label_faces   = true        --- default to labelling face vectors
  options.no_toolpath = false
  options.create_dogbones = true
  options.useSingleSheet = false --- if true, pack everything onto one sheet and let non-fitting pieces overhang instead of creating new sheets
  options.sheetHandling = "As needed"
  options.partLayout = "Auto"    --- "Auto" picks whichever orientation fits each part best, "Normal" never rotates parts, "Rotated" always rotates every part 90 degrees
  options.roundover_cut_depth = 0.125      --- cut depth for the finger roundover tool (box joints, no dogbones only)
  options.fingerEdgeMethod = "Roundover"   --- box joints, no dogbones: "Roundover" (roundover bit), "Moulding" (moulding templates) or "MouldingBallNose" (templates, own bit) -- by Claude 12/1/2026, 12/4/2026

  options.ZoomLevel = "Auto"
  options.dark_mode     = true        --- default to dark mode on


  options.window_width = G_width
  options.window_height = G_height

  options.facesToMake = {}

  options.facesToMake.lid = true                   --- lid checkbox default       
  options.facesToMake.bottom = true                --- bottom checkbox default     
  options.facesToMake.side1 = true                 --- side 1 checkbox default    
  options.facesToMake.side2 = true                 --- side 2 checkbox default     
  options.facesToMake.end1 =  true                 --- end 1 checkbox default      
  options.facesToMake.end2 = true                  --- end 2 checkbox default      
  options.create_tabs_for_missing_faces = true  --- create tabs for missing faces (if false then dont create the tabs on edges for faces not selected)

  InitDividerOptions(options)   -- dividers across the width, see Dividers.xlua -- by Claude 11/26/2026

-----------------------------------------------------------------------------------------------------------------------------------------

  local dovetails = ContourGroup(true)

  local sideDoveTail = {}
  sideDoveTail.angle = math.rad(G_doveTailAngleDegrees)
  sideDoveTail.min_width = 1.5 -- not sure why this is called min_width it's actually the width of the dovetail.
  sideDoveTail.depth = options.thickness

  -- added by Gremlin to allow for separate widths on bottom vs side tabs
  local bottomDoveTail = {}   
  bottomDoveTail.angle = math.rad(G_doveTailAngleDegrees)
  bottomDoveTail.min_width = 1.5
  bottomDoveTail.depth = options.thickness

  local lidDoveTail = {}   
  lidDoveTail.angle = math.rad(G_doveTailAngleDegrees)
  lidDoveTail.min_width = 1.5
  lidDoveTail.depth = options.thickness

  LoadDefaultsFromRegistry(options, sideDoveTail, bottomDoveTail, lidDoveTail)
  -- A box marker means this document owns its settings; they take precedence
  -- over the machine-wide registry defaults.
  LoadOptionsFromDocumentVariables(doc_vars, options)

  -- Registry may have loaded a saved dovetail angle, so refresh the angle
  -- used by each dovetail table (min_width/max_width are refreshed later,
  -- once the dialog has actually run, in ReadOptionsFromDialog).
  sideDoveTail.angle = math.rad(options.dovetailAngleDegrees)
  bottomDoveTail.angle = math.rad(options.dovetailAngleDegrees)
  lidDoveTail.angle = math.rad(options.dovetailAngleDegrees)

  -- Check to see if the previous set of dimensions were in Inches and now we're in mm or viceversa
  -- and do the appropriate conversions if needed so we display reasonable values
  if (options.InMM ~= job.InMM) then
    local multiplier = job.InMM and 25.4 or (1/25.4)
    options.width = Truncate(options.width * multiplier, 2)
    options.height = Truncate(options.height * multiplier, 2)
    options.depth = Truncate(options.depth * multiplier, 2)
    options.sideOrAllTabWidth = Truncate(options.sideOrAllTabWidth * multiplier, 2)
    options.bottomTabWidth = Truncate(options.bottomTabWidth * multiplier, 2)
    options.lidTabWidth = Truncate(options.lidTabWidth * multiplier, 2)
    options.allowance = Truncate(options.allowance * multiplier, 2)
    options.clampingMargin = Truncate(options.clampingMargin * multiplier, 2)
    options.partSpacing = Truncate(options.partSpacing * multiplier, 2)
    options.roundover_cut_depth = Truncate(options.roundover_cut_depth * multiplier, 2)
    options.bottomGrooveOffset = Truncate(options.bottomGrooveOffset * multiplier, 2)
    options.bottomGrooveOffsetInput = Truncate(options.bottomGrooveOffsetInput * multiplier, 2)  -- by Claude 10/15/2026
    options.bottomGrooveDepth = Truncate(options.bottomGrooveDepth * multiplier, 2)
    options.bottomGrooveWidth = Truncate(options.bottomGrooveWidth * multiplier, 2)
    options.bottomGrooveClearance = Truncate(options.bottomGrooveClearance * multiplier, 2)
    options.bottomRabbetDepthCorrection = Truncate(options.bottomRabbetDepthCorrection * multiplier, 2)
    options.bottomThickness = Truncate(options.bottomThickness * multiplier, 2)
    options.lidThickness = Truncate(options.lidThickness * multiplier, 2)                          -- Grooved lid, by Claude 10/25/2026
    options.lidGrooveWidth = Truncate(options.lidGrooveWidth * multiplier, 2)
    options.lidGrooveDepth = Truncate(options.lidGrooveDepth * multiplier, 2)
    options.lidGrooveOffsetInput = Truncate(options.lidGrooveOffsetInput * multiplier, 2)
    options.lidGrooveClearance = Truncate(options.lidGrooveClearance * multiplier, 2)
    options.lidRabbetDepthCorrection = Truncate(options.lidRabbetDepthCorrection * multiplier, 2)
    options.lidGripOverhang = Truncate(options.lidGripOverhang * multiplier, 2)
    options.lidGripWidth = Truncate(options.lidGripWidth * multiplier, 2)
    options.lidGripRadius = Truncate(options.lidGripRadius * multiplier, 2)
    options.lidHoleSize = Truncate(options.lidHoleSize * multiplier, 2)          -- by Claude 10/26/2026
    options.lidHoleLength = Truncate(options.lidHoleLength * multiplier, 2)      -- by Claude 10/27/2026
    options.lidHoleDepth = Truncate(options.lidHoleDepth * multiplier, 2)
    options.lidHoleDistance = Truncate(options.lidHoleDistance * multiplier, 2)
    options.lidHoleRadius = Truncate(options.lidHoleRadius * multiplier, 2)
    options.end1Height = Truncate(options.end1Height * multiplier, 2)
    options.end2Height = Truncate(options.end2Height * multiplier, 2)
    -- end1ChamferAngle/end2ChamferAngle are in degrees, not a length, so they
    -- don't get rescaled when switching between inches and mm.  -- by Claude 9/20/2026
    ConvertDividerUnits(options, multiplier)   -- Dividers.xlua -- by Claude 11/26/2026
    options.InMM = job.InMM
  end

  -- Dividers: an even spacing if the saved one doesn't fit this box -- by Claude 11/26/2026
  ResolveDividerSpacing(options)

  -- Bottom Thickness defaults to the material thickness: when nothing has been saved yet (0)
  -- or the saved value is thicker than the current material, use the material thickness.
  --                                                                       -- by Claude 10/9/2026
  -- Also whenever the bottom type we just loaded from the registry isn't Grooved: the field
  -- only ever applies to a Grooved bottom, so a value saved alongside some earlier grooved
  -- box is stale by the time the user comes back with a Flat/Inset/Fingers/None bottom.
  -- Switching Bottom type over to Grooved should then start from the material thickness
  -- rather than silently inheriting that leftover.                         -- by Claude 10/9/2026
  if (options.bottomType ~= FaceJointType.Grooved
      or options.bottomThickness == nil or options.bottomThickness <= 0
      or options.bottomThickness > options.thickness + 0.0001) then
    options.bottomThickness = options.thickness
  end

  -- Lid Thickness: same rule for a Grooved (sliding) lid.  -- by Claude 10/25/2026
  if (options.lidType ~= FaceJointType.Grooved
      or options.lidThickness == nil or options.lidThickness <= 0
      or options.lidThickness > options.thickness + 0.0001) then
    options.lidThickness = options.thickness
  end

  local tool = Tool("0.25 Inch End Mill", Tool.END_MILL)
  tool.ToolDia = 0.25
  tool.InMM = false

  options.tool = tool

  local roundover_tool = Tool("0.125 Inch Round Over", Tool.FORM_TOOL)
  roundover_tool.ToolDia = 0.125
  roundover_tool.InMM = false

  options.roundover_tool = roundover_tool

  -- Ball nose: the bit the moulding toolpaths are cut with -- by Claude 12/4/2026
  local moulding_tool = Tool("0.125 Inch Ball Nose", Tool.BALL_NOSE)
  moulding_tool.ToolDia = 0.125
  moulding_tool.InMM = false
  options.moulding_tool = moulding_tool

  -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
  local dialog_displayed = DisplayDialog(script_path, options, sideDoveTail, bottomDoveTail, lidDoveTail)
  if (not dialog_displayed) then
    return false
  end
  -- Assembled only where there is an Assembly View (Helpers.xlua) -- by Claude 12/11/2026
  options.sheetHandling = SheetHandlingForHost(options.sheetHandling)

  -- Gremlin added extra dovetail parameters for bottom and top which are the same as the side dovetail except for 
  -- the depth which is just the thickness of the material since we are only cutting one face for those
  sideDoveTail.depth = options.thickness
  sideDoveTail.start_z = mtl_block:CalcAbsoluteZFromDepth(0)
  sideDoveTail.start_depth = 0
  sideDoveTail.cut_z = mtl_block:CalcAbsoluteZFromDepth(options.thickness)

  bottomDoveTail.depth = options.thickness
  bottomDoveTail.start_z = mtl_block:CalcAbsoluteZFromDepth(0)
  bottomDoveTail.start_depth = 0
  bottomDoveTail.cut_z = mtl_block:CalcAbsoluteZFromDepth(options.thickness)

  lidDoveTail.depth = options.thickness
  lidDoveTail.start_z = mtl_block:CalcAbsoluteZFromDepth(0)
  lidDoveTail.start_depth = 0
  lidDoveTail.cut_z = mtl_block:CalcAbsoluteZFromDepth(options.thickness) 

  -- based on options we need a local version of some of the options
  -- if there's no lid or bottom made, we should make the face no
  -- matter what the boxes says, nor should we machine the edges for it so count that
  -- as flat

  -- need to shallow copy these as we're overwriting them
  local computedFacesToMake = {}
  computedFacesToMake.lid = options.facesToMake.lid
  computedFacesToMake.bottom = options.facesToMake.bottom
  computedFacesToMake.side1 = options.facesToMake.side1
  computedFacesToMake.side2 = options.facesToMake.side2
  computedFacesToMake.end1 = options.facesToMake.end1
  computedFacesToMake.end2 = options.facesToMake.end2

  if IsOpenLidType(options.lidType) then
    -- if we aren't making a lid then we shouldn't make tabs for the lid since there won't be a lid to fit them
    computedFacesToMake.lid = false
  end

  if options.bottomType == FaceJointType.None then
    -- if we aren't making a bottom then we shouldn't make tabs for the bottom since there won't be a bottom to fit them
    computedFacesToMake.bottom = false
  end

  if options.lidType ~= FaceJointType.OpenChamfer then
    -- "Side Overhang" only makes sense with the Open Chamfer lid type (see DisplayDialog
    -- validation) - for any other lid, ignore any stale/leftover end1Height/end2Height
    -- value (e.g. from the registry) rather than silently shrinking End 1/End 2. -- by Claude 9/20/2026
    options.end1Height = options.height
    options.end2Height = options.height
  end

  local faces = CreateBoxFaces(options, sideDoveTail, bottomDoveTail, lidDoveTail, computedFacesToMake)

  -- Arrange the contours across as many sheets as required.
  -- All existing geometry and machining rules below remain unchanged;
  -- they are simply applied to one sheet's faces at a time.
  local converted_tool_diameter = 0.25
  if Tool_ok(options.tool) then
    converted_tool_diameter = ConvertUnitsFrom(options.tool.ToolDia, options.tool, mtl_block)
  end

  local required_sheets, sheet_names
  faces, required_sheets, sheet_names = LayoutFacesOnSheets(job, options, faces, converted_tool_diameter, base_sheet_id, base_sheet_name)
  if not required_sheets then
    return false
  end
  -- Individual / Assembled rename an empty starting sheet after the part put on it -- by Claude 12/11/2026
  base_sheet_name = job.SheetManager:GetSheetName(base_sheet_id)

  local _, mouldingSheets, pendingCutouts = CreateBoxToolpaths(job, options, faces, required_sheets, computedFacesToMake, converted_tool_diameter, base_sheet_name, sheet_names)

  SetSheet(job, base_sheet_name)

  -- Moulding profile finger edges: only after every sheet, vector and other
  -- toolpath is made. Individual mode starts the template on a sheet with rails;
  -- the other modes start on the original sheet. Redraw after switching sheets.
  -- The templates pick up every sheet's rails and profiles by layer name and are
  -- recalculated (FingerSides.xlua). Afterwards the toolpaths are checked against
  -- the sheets that should have them: removed from others, a warning when one is
  -- missing.                                                    -- by Claude 12/1/2026, 12/2/2026
  if mouldingSheets and #mouldingSheets > 0 and not options.no_toolpath then
    if UsesIndividualSheets(options) and not SetSheet(job, mouldingSheets[1]) then
      return false
    end
    pcall(function() job:Refresh2DView() end)
    -- box's bit: G_mouldingUseBoxTool -- by Claude 12/2/2026; Ball nose: its own bit -- by Claude 12/4/2026
    CreateFingerSideMouldingToolpaths(job, G_scriptPath, options.tool, mouldingSheets,
      UsesMouldingBallNose(options) and options.moulding_tool or nil)
    if UsesIndividualSheets(options) and not SetSheet(job, base_sheet_name) then
      return false
    end
  end

  -- Moulding: the cutouts were held back so they come after the moulding
  -- toolpaths - the parts stay put while the finger edges are cut. Each on its
  -- own sheet, then back to the starting sheet.               -- by Claude 12/4/2026
  if pendingCutouts and #pendingCutouts > 0 then
    for i = 1, #pendingCutouts do
      if SetSheet(job, pendingCutouts[i].sheet) then
        pendingCutouts[i].make()
      end
    end
    SetSheet(job, base_sheet_name)
  end

  -- Sheet handling Assembled: simulate every part's sheet and put the parts
  -- together in the Assembly View, once all toolpaths exist (Assembly.xlua).
  --                                                             -- by Claude 12/11/2026
  if options.sheetHandling == "Assembled" then
    BuildBoxAssembly(job, options, faces, sheet_names)
    SetSheet(job, base_sheet_name)
  end

  SaveDefaultsToRegistry(options, false)
  SaveOptionsToDocumentVariables(doc_vars, options)
  job:Refresh2DView()
  return true

end -- main

--[[  -------------- CreateBoxFaces --------------------------------------------------
|
|  Build the box faces (bottom, sides, ends, lid) selected by the dialog options.
|  Returns the list of faces, still positioned at their own local origins -
|  layout onto sheets happens separately in LayoutFacesOnSheets.
|
]]
function CreateBoxFaces(options, sideDoveTail, bottomDoveTail, lidDoveTail, computedFacesToMake)
  -- Make the bottom face
  local cad_list = CadObjectList(true)
-- local dovetail_markers = {}
  local faces = {}

  if computedFacesToMake.bottom then
    -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
    -- the bottom face is only the bottom so we didn't need to add
    -- a separate value to it, just pass it the bottom value
    local bottom_face = MakeBottomFaceContour(options,
      bottomDoveTail,
      computedFacesToMake,
      "BottomFace")
    faces[#faces + 1] = bottom_face
  end

  -- -- -- Make sides
  if computedFacesToMake.side1 then
    -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
    local sideface1 = MakeSideFace(options,
      sideDoveTail,
      bottomDoveTail,
      lidDoveTail,
      computedFacesToMake,
      true,  -- is_side1
      "SideFace1")
    faces[#faces + 1] = sideface1
  end

  if computedFacesToMake.side2 then
    -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
    local sideface2 = MakeSideFace(options,
      sideDoveTail,
      bottomDoveTail,
      lidDoveTail,
      computedFacesToMake,
      false,  -- is_side1 (so this is side2)
      "SideFace2")
    faces[#faces + 1] = sideface2
  end

  -- -- -- Make ends
  if computedFacesToMake.end1 then
    -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
    local endface1 = MakeEndFace(options,
      sideDoveTail,
      bottomDoveTail,
      lidDoveTail,
      computedFacesToMake,
      true,  -- is_end1 ("Side Overhang": End 1 uses its own (possibly shorter) height, independent of End 2 -- by Claude 9/20/2026)
      "EndFace1")
    faces[#faces + 1] = endface1
  end

  if computedFacesToMake.end2 then
    -- Gremlin added bottomDoveTail seperation from side which is just sideDoveTail
    local endface2 = MakeEndFace(options,
      sideDoveTail,
      bottomDoveTail,
      lidDoveTail,
      computedFacesToMake,
      false,  -- is_end1 (so this is end2; "Side Overhang": End 2 uses its own (possibly shorter) height, independent of End 1 -- by Claude 9/20/2026)
      "EndFace2")
    faces[#faces + 1] = endface2
  end

  -- Make lid
  if (computedFacesToMake.lid and not IsOpenLidType(options.lidType)) then
    local lid = MakeLid(options,
      lidDoveTail,
      computedFacesToMake,
      "Lid"
    )
    faces[#faces + 1] = lid
  end

  -- Dividers: slots / grooves in the walls, bottom and lid they joint into, then
  -- the dividers themselves (Dividers.xlua).                -- by Claude 11/26/2026
  AddDividersToFaces(faces, options, computedFacesToMake)

  return faces
end -- CreateBoxFaces

--[[  -------------- LayoutFacesOnSheets --------------------------------------------------
|
|  Arrange the given faces across as many material sheets as required (or onto a
|  single sheet if options.useSingleSheet is set), then make sure each sheet the
|  layout used actually exists in the job's Sheet Manager.
|
|  Individual / Assembled: an empty starting sheet is used for one of the parts
|  and renamed after it.
|
|  Returns the (now positioned) faces and the number of sheets used, or nil, nil
|  if a required sheet could not be created.
|
]]
function LayoutFacesOnSheets(job, options, faces, converted_tool_diameter, base_sheet_id, base_sheet_name)
  local part_gap = math.max(2 * converted_tool_diameter, options.partSpacing)
  -- Honour the Clamping Margin the user actually set - only they know what their
  -- hold-down needs, and the dialog already accepts anything >= 0 (see
  -- ValidateBoxDimensions/ReadOptionsFromDialog). This used to be floored at 0.75,
  -- which silently ate 1.5 off the usable height: on a narrow board (e.g. 42 x 6)
  -- that left only 4.5 of usable height, so every 5-tall side/end face failed to
  -- fit and got stacked up as an overhang in single-sheet mode - or pushed onto a
  -- fresh sheet of its own in multi-sheet mode, one sheet per part. The 0.0 floor
  -- is kept purely so a stray negative can't grow the usable area past the
  -- material.                                                  -- by Claude 10/30/2026
  local clampingMargin = math.max(options.clampingMargin or 0.0, 0.0)
  local required_sheets = 1

  -- A Grooved bottom thinner than the material is cut from separate stock, so it is
  -- laid out on a sheet of its own ("Bottom Panel <thickness>") after the normal sheets.  -- by Claude 10/9/2026
  -- Dovetail End 1 groove to be cut from the other side: build the helper part now,
  -- while End 1 is still in its original (unarranged) position.  -- by Claude 10/9/2026
  local flip_face = nil
  for i = 1, #faces do
    if faces[i].flip_groove_contours ~= nil or faces[i].flip_lid_groove_contours ~= nil then  -- lid groove too, by Claude 10/26/2026
      flip_face = MakeFrontGrooveFlipFace(faces[i])
      break
    end
  end

  if UsesIndividualSheets(options) then   -- Individual or Assembled -- by Claude 12/11/2026
    local sheet_names = {}
    local sheet_width, sheet_height = job.XLength, job.YLength

    local function FaceStock(face)
      if face.facetype == FaceType.Bottom and IsSeparateBottom(options) then
        return options.bottomThickness
      elseif face.facetype == FaceType.Lid and IsSeparateLid(options) then
        return options.lidThickness
      elseif face.facetype == FaceType.Divider then
        return DividerThickness(options)
      end
      return options.thickness
    end

    -- Started on an empty sheet: it takes one of the parts and is renamed after
    -- it, instead of being left over. New sheets copy the starting sheet, so that
    -- is the first part cut from the full material thickness; if there is none,
    -- the last part, when no more sheets are to be copied.    -- by Claude 12/11/2026
    local reuse_index = nil
    job.SheetManager.ActiveSheetId = base_sheet_id
    if #faces > 0 and ActiveSheetIsEmpty(job) then
      reuse_index = #faces
      for i = 1, #faces do
        if FaceStock(faces[i]) == options.thickness then
          reuse_index = i
          break
        end
      end
    end

    for i = 1, #faces do
      local face = faces[i]
      if options.sheetHandling == "Assembled" then
        MarkFaceFrame(face, options)   -- Assembly.xlua -- by Claude 12/11/2026
      end
      ArrangeContours({face}, part_gap, sheet_width, sheet_height, clampingMargin, options.partLayout)
      job.SheetManager.ActiveSheetId = base_sheet_id
      local name = nil
      if i == reuse_index then
        name = SheetRenameUnique(job, base_sheet_id, GetFriendlyFaceLabel(face))
      end
      if name == nil then   -- not the reused sheet, or it could not be renamed
        name = SheetCreateUnique(job, GetFriendlyFaceLabel(face), 1, true)
      end
      if name == nil then return nil end
      local thickness = FaceStock(face)
      if thickness ~= options.thickness and not SheetSetThickness(job, name, sheet_width, sheet_height, thickness) then
        DisplayMessageBox("Unable to set the thickness of sheet: " .. name)
        return nil
      end
      sheet_names[i] = name
      face.sheet_number = i
    end
    if flip_face ~= nil then
      job.SheetManager.ActiveSheetId = base_sheet_id
      local name = SheetCreateUnique(job, G_flipSheetName, 1, true)
      if name == nil then return nil end
      sheet_names[#sheet_names + 1] = name
      flip_face.sheet_number = #sheet_names
      faces[#faces + 1] = flip_face
    end
    job.SheetManager.ActiveSheetId = base_sheet_id
    return faces, #sheet_names, sheet_names
  end

  local bottom_faces = {}
  local lid_faces = {}   -- Grooved lid thinner than the material -> "Lid Panel <thickness>" sheet -- by Claude 10/25/2026
  local separateBottom = IsSeparateBottom(options)
  local separateLid = IsSeparateLid(options)
  if separateBottom or separateLid then
    local main_faces = {}
    for i = 1, #faces do
      if separateBottom and faces[i].facetype == FaceType.Bottom then
        bottom_faces[#bottom_faces + 1] = faces[i]
      elseif separateLid and faces[i].facetype == FaceType.Lid then
        lid_faces[#lid_faces + 1] = faces[i]
      else
        main_faces[#main_faces + 1] = faces[i]
      end
    end
    faces = main_faces
  end
  -- Dividers on sheets of their own ("Dividers on separate sheet", or another
  -- thickness than the material): laid out after the panels, below.  -- by Claude 11/27/2026
  local divider_faces
  faces, divider_faces = SplitOffDividerFaces(faces, options)
  if options.useSingleSheet then
    -- Best effort: pack everything onto the starting sheet. Pieces that don't
    -- fit are still laid out (overhanging the material) rather than opening
    -- a new sheet.
    faces = ArrangeContours(faces, part_gap, job.XLength, job.YLength, clampingMargin, options.partLayout)
    for i = 1, #faces do
      faces[i].sheet_number = 1
    end
  else
    faces, required_sheets = ArrangeContoursToSheets(faces, part_gap, job.XLength, job.YLength, clampingMargin, options.partLayout)
  end

  -- The first sheet is the one the gadget started on; every other sheet is a new
  -- one, numbered on from it and skipping any name already in the job (e.g.
  -- "Sheet 2" from an earlier run -> "Sheet 3").               -- by Claude 12/9/2026
  local sheet_names = {}
  local next_index = 2
  for sheet_num = 1, required_sheets do
    if sheet_num == 1 then
      job.SheetManager.ActiveSheetId = base_sheet_id
      sheet_names[1] = base_sheet_name
    else
      local name, used = SheetCreateUnique(job, base_sheet_name, next_index)
      if name == nil then
        return nil
      end
      sheet_names[sheet_num] = name
      next_index = used + 1
    end
  end

  -- Parts cut from other stock than the material - a Grooved bottom / lid thinner
  -- than the material, dividers of another thickness - go on sheets of their own,
  -- set to that stock's thickness. Parts of the same thickness share: bottom and
  -- lid ("Bottom + Lid Panel <t>"), and either with the dividers ("Bottom Panel +
  -- Dividers (<t>)"). Groups without dividers keep their one sheet (anything that
  -- doesn't fit overhangs it) and their old names; groups with dividers get as many
  -- sheets as they need ("... (<t>)", then "-2", "-3" ...), or one with "Fit to
  -- single sheet".               -- by Claude 10/26/2026, groups by Claude 11/29/2026
  local stock_groups = {}
  local function AddToStockGroup(group_faces, thickness, label, is_dividers)
    if #group_faces == 0 then
      return
    end
    local group = nil
    for g = 1, #stock_groups do
      if math.abs(stock_groups[g].thickness - thickness) < 0.0001 then
        group = stock_groups[g]
        break
      end
    end
    if group == nil then
      group = { thickness = thickness, faces = {}, panel_labels = {}, has_dividers = false }
      stock_groups[#stock_groups + 1] = group
    end
    for i = 1, #group_faces do
      group.faces[#group.faces + 1] = group_faces[i]
    end
    if is_dividers then
      group.has_dividers = true
    else
      group.panel_labels[#group.panel_labels + 1] = label
    end
  end
  AddToStockGroup(bottom_faces, options.bottomThickness, "Bottom", false)
  AddToStockGroup(lid_faces, options.lidThickness, "Lid", false)
  AddToStockGroup(divider_faces, DividerThickness(options), "Dividers", true)

  -- New sheets copy the active sheet: keep the material's width and height and
  -- set the thickness with ResizeSheet.                         -- by Claude 11/29/2026
  local sheet_width, sheet_height = job.XLength, job.YLength
  for g = 1, #stock_groups do
    local group = stock_groups[g]
    -- "Bottom Panel", "Lid Panel", "Bottom + Lid Panel", then "+ Dividers"
    local label = ""
    if #group.panel_labels > 0 then
      label = table.concat(group.panel_labels, " + ") .. " Panel"
    end
    if group.has_dividers then
      if label == "" then
        label = "Dividers"
      else
        label = label .. " + Dividers"
      end
    end

    if #faces == 0 then
      required_sheets = 0  -- only these parts are being made: they get the only sheets
    end
    local group_faces = group.faces
    local group_sheets = 1
    local sheet_base
    if group.has_dividers and not options.useSingleSheet then
      group_faces, group_sheets = ArrangeContoursToSheets(group_faces, part_gap, sheet_width, sheet_height, clampingMargin, options.partLayout)
    else
      group_faces = ArrangeContours(group_faces, part_gap, sheet_width, sheet_height, clampingMargin, options.partLayout)
      for i = 1, #group_faces do
        group_faces[i].sheet_number = 1
      end
    end
    if group.has_dividers then
      -- in brackets, so SheetNameForIndex numbers more sheets "-2", "-3" instead
      -- of counting up the thickness at the end
      sheet_base = string.format("%s (%g)", label, group.thickness)
    else
      sheet_base = string.format("%s %g", label, group.thickness)
    end

    -- append_only: the trailing number is the thickness, not a counter, so a
    -- taken name goes on "-2", "-3" ...                        -- by Claude 12/9/2026
    local next_k = 1
    for k = 1, group_sheets do
      local name, used = SheetCreateUnique(job, sheet_base, next_k, true)
      if name == nil then
        return nil
      end
      next_k = used + 1
      sheet_names[required_sheets + k] = name
      SheetSetThickness(job, name, sheet_width, sheet_height, group.thickness)
    end
    for i = 1, #group_faces do
      group_faces[i].sheet_number = required_sheets + (group_faces[i].sheet_number or 1)
      faces[#faces + 1] = group_faces[i]
    end
    required_sheets = required_sheets + group_sheets
  end
  if #stock_groups > 0 then
    -- Later sheets (the flip sheet) copy the active sheet: start them from the
    -- material sheet again, not from a thinner one.            -- by Claude 11/29/2026
    job.SheetManager.ActiveSheetId = base_sheet_id
  end

  if flip_face ~= nil then
    local flip_sheet_num = required_sheets + 1
    local flip_name = SheetCreateUnique(job, G_flipSheetName, 1)
    if flip_name == nil then
      return nil
    end
    sheet_names[flip_sheet_num] = flip_name
    flip_face.sheet_number = flip_sheet_num
    faces[#faces + 1] = flip_face
    required_sheets = flip_sheet_num
  end

  return faces, required_sheets, sheet_names
end

--[[  -------------- MakeFrontGrooveFlipFace --------------------------------------------------
|
|  Dovetail + Grooved bottom: End 1's groove belongs on the face that lies down on
|  the spoilboard when End 1 is cut, so it is cut in a second setup instead: End 1
|  is turned over (about its vertical axis) and pushed into the sheet's lower left
|  corner (X0/Y0 stops). This helper part is End 1's bounding rectangle at (0,0),
|  with the groove mirrored left/right to match the turned-over part. Its outline
|  is reference only (no cutout); only the groove is machined.  -- by Claude 10/9/2026
|  The part stands upright on that sheet (turned 270 degrees): End 1's bottom
|  edge lies against the left (X0) stop.                          -- by Claude 10/9/2026
|
]]
function MakeFrontGrooveFlipFace(front)
  local fb = front.contour.BoundingBox2D
  local fx1 = fb.MaxX
  local fy0 = fb.MinY
  local part_w = fb.MaxX - fb.MinX
  local part_h = fb.MaxY - fb.MinY

  -- turn 270 degrees (counter-clockwise) and keep the lower left corner at (0,0):
  -- (x, y) -> (y, part_w - x), so the part is part_h wide and part_w tall
  local function Upright(x, y)
    return y, part_w - x
  end

  local outline = Contour(0.0)
  outline:AppendPoint(Point2D(0, 0))
  outline:LineTo(Point2D(part_h, 0))
  outline:LineTo(Point2D(part_h, part_w))
  outline:LineTo(Point2D(0, part_w))
  outline:LineTo(Point2D(0, 0))

  -- Bottom groove and (Grooved lid) lid groove are mirrored the same way, but kept
  -- in separate groups: they are cut in separate passes at their own depths.
  --                                                             -- by Claude 10/26/2026
  local function MirrorGrooves(source)
    if source == nil then
      return nil
    end
    local grooves = ContourGroup(true)
    local pos = source:GetHeadPosition()
    while pos ~= nil do
      local c
      c, pos = source:GetNext(pos)
      local b = c.BoundingBox2D
      -- mirror x about the part's own centre line, then move its lower left to (0,0)
      local ax, ay = Upright(fx1 - b.MaxX, b.MinY - fy0)
      local bx, by = Upright(fx1 - b.MinX, b.MaxY - fy0)
      local gx0 = math.min(ax, bx)
      local gx1 = math.max(ax, bx)
      local gy0 = math.min(ay, by)
      local gy1 = math.max(ay, by)
      local g = Contour(0.0)
      g:AppendPoint(Point2D(gx0, gy0))
      g:LineTo(Point2D(gx1, gy0))
      g:LineTo(Point2D(gx1, gy1))
      g:LineTo(Point2D(gx0, gy1))
      g:LineTo(Point2D(gx0, gy0))
      grooves:AddTail(g)
    end
    return grooves
  end

  local f = Face(outline, nil, {}, {}, "End1GrooveFlip", FaceType.End, FaceJointType.Grooved, {}, nil, MirrorGrooves(front.flip_groove_contours))
  f.lid_groove_contours = MirrorGrooves(front.flip_lid_groove_contours)
  f.is_flip_helper = true
  return f
end

-- Grooved bottom and Grooved lid both thinner than the material and equally thick:
-- they share one sheet, one pair of layers and one cutout toolpath.  -- by Claude 10/26/2026
function IsSharedPanelSheet(options)
  return IsSeparateBottom(options) and IsSeparateLid(options)
    and math.abs(options.bottomThickness - options.lidThickness) < 0.0001
end

-- Grooved (sliding) lid thinner than the material: same as the bottom.  -- by Claude 10/25/2026
function IsSeparateLid(options)
  return (options.lidType == FaceJointType.Grooved)
    and (options.lidThickness ~= nil)
    and (options.lidThickness < options.thickness - 0.0001)
end

-- Grooved bottom thinner than the material: cut from separate stock, so it gets its own
-- sheet, its own layers and its own (shallower) cutout toolpath.  -- by Claude 10/9/2026
function IsSeparateBottom(options)
  return (options.bottomType == FaceJointType.Grooved)
    and (options.bottomThickness ~= nil)
    and (options.bottomThickness < options.thickness - 0.0001)
end

--[[  -------------- CreateBoxToolpaths --------------------------------------------------
|
|  Walk each sheet in turn, adding the profile/cutout geometry, part labels, and
|  finger-side/fluting vectors for that sheet's faces, then (unless the user asked
|  to skip toolpaths) create the pocket, fluting and cutout toolpaths for it.
|
]]
function CreateBoxToolpaths(job, options, faces, required_sheets, computedFacesToMake, converted_tool_diameter, base_sheet_name, sheet_names)
  local offset_radius = 0.5 * converted_tool_diameter - options.allowance
  local mouldingSheets = {}   -- names of the sheets that got moulding rails for finger joints -- by Claude 12/1/2026, list 12/2/2026
  local pendingCutouts = {}   -- Moulding: { sheet =, make = } per sheet, made by main() after the moulding -- by Claude 12/4/2026

  -- Grooved bottom thinner than the material: it has to be cut from separate stock,
  -- so its vectors go on their own layers with their own (shallower) cutout toolpath
  -- (and LayoutFacesOnSheets already put it on its own sheet).
  -- Same thickness as the material -> everything stays on the normal layers as before.  -- by Claude 10/9/2026
  local separateBottom = IsSeparateBottom(options)
  local separateLid = IsSeparateLid(options)   -- by Claude 10/25/2026
  -- Shared bottom + lid sheet: the lid joins the bottom's group (same depth), on
  -- combined layer and toolpath names.                         -- by Claude 10/26/2026
  local sharedPanels = IsSharedPanelSheet(options) and computedFacesToMake.bottom and computedFacesToMake.lid
  local panelLayerName = G_bottomLayerName
  local panelCutoutLayerName = G_bottomCutoutLayerName
  local panelCutoutName = string.format("Cut Out Bottom (%g)", options.bottomThickness or 0)
  if sharedPanels then
    panelLayerName = "Bottom + Lid Panel"
    panelCutoutLayerName = "CutOut Bottom + Lid"
    panelCutoutName = string.format("Cut Out Bottom + Lid (%g)", options.bottomThickness)
  end

  for sheet_num = 1, required_sheets do
    local sheet_name = (sheet_names and sheet_names[sheet_num]) or SheetNameForIndex(base_sheet_name, sheet_num)
    if not SetSheet(job, sheet_name) then
      return false
    end

    -- I really wanted this to be a bit field but this version
    -- of lua doesn't support bitwise operations so I'm using a table of booleans instead
    -- this is so we can decide which tool paths to create
    local jointsOnSheet = {false, false, false, false}

    local finger_moulding = nil   -- rails + profile for the API's moulding toolpath -- by Claude 12/11/2026
    local sheet_faces = {}
    local main_faces = {}    -- everything cut from the full material thickness
    local bottom_faces = {}  -- a Grooved bottom thinner than the material (own layers + own cutout depth)
    local lid_faces = {}     -- a Grooved lid thinner than the material (own layers + own cutout depth)
    local divider_faces = {} -- dividers on sheets of their own (own layers + own cutout depth) -- by Claude 11/27/2026
    local separateDividers = DividersOnSeparateSheets(options)
    local real_faces = {}    -- everything except the End 1 flip helper (labels, fluting)
    local flip_faces = {}    -- End 1 flip helper: outline for reference + groove only
    for i = 1, #faces do
      if (faces[i].sheet_number or 1) == sheet_num then
        sheet_faces[#sheet_faces + 1] = faces[i]
        jointsOnSheet[faces[i].jointtype] = true
        if not faces[i].is_flip_helper then
          real_faces[#real_faces + 1] = faces[i]
        end
        if faces[i].is_flip_helper then
          flip_faces[#flip_faces + 1] = faces[i]
        elseif separateBottom and faces[i].facetype == FaceType.Bottom then
          bottom_faces[#bottom_faces + 1] = faces[i]
        elseif sharedPanels and faces[i].facetype == FaceType.Lid then
          bottom_faces[#bottom_faces + 1] = faces[i]
        elseif separateLid and faces[i].facetype == FaceType.Lid then
          lid_faces[#lid_faces + 1] = faces[i]
        elseif separateDividers and faces[i].facetype == FaceType.Divider then
          divider_faces[#divider_faces + 1] = faces[i]
        else
          main_faces[#main_faces + 1] = faces[i]
        end
      end
    end

    if #sheet_faces > 0 then
      -- Original 12.3 Beta3 geometry logic, now scoped to this sheet's faces.
      -- Finger sides moved by the allowance, to where the parts' edges really
      -- end up (roundover, moulding rails, Finger Clearance; FingerSides.xlua).
      --                                                         -- by Claude 12/8/2026
      local fingerSideContours = ApplyFingerSideAllowance(GetAllFingerSides(sheet_faces), options.allowance)

      -- Profile vectors + tabbed cutout vectors for a group of faces on the given layers.
      -- Returns the cutout objects (for the cutout toolpath), or nil if the group is empty.
      local function AddProfileAndCutoutVectors(group_faces, profile_layer, cutout_layer)
        if #group_faces == 0 then
          return nil
        end
        local cdcontours = GetAllProfileCadContours(group_faces)
        local cutout_cadcontours
        -- Finger dividers are dogboned whatever the Dogbones setting (Dividers.xlua,
        -- IsFingerDividerFace); without dogbones everything else is offset plainly,
        -- as before.                                           -- by Claude 12/2/2026
        local dogbone_all = options.create_dogbones or options.dovetailJoint
        local any_dogbones = dogbone_all
        for i = 1, #group_faces do
          if IsFingerDividerFace(group_faces[i], options) then any_dogbones = true end
        end
        if any_dogbones then
          -- A Grooved (sliding) lid has no joints to dogbone, and the dogbone offset
          -- only handles straight spans - it turned the grip tab's arcs into chords
          -- and notched the tab's inner corners. Offset the lid normally instead,
          -- everything else exactly as before.                -- by Claude 10/26/2026
          local dogbone_contours, plain_contours = ContourGroup(true), ContourGroup(true)
          local no_dogbone = {}   -- dividers' half-lap notch corners -- by Claude 12/17/2026 (hardi)
          for i = 1, #group_faces do
            local face = group_faces[i]
            for _, p in ipairs(face.lap_corners or {}) do no_dogbone[#no_dogbone + 1] = p end
            if group_faces[i].facetype == FaceType.Lid and group_faces[i].jointtype == FaceJointType.Grooved then
              plain_contours:AddTail(face.contour:Clone())
            elseif dogbone_all or IsFingerDividerFace(group_faces[i], options) then
              dogbone_contours:AddTail(face.contour:Clone())
            else
              plain_contours:AddTail(face.contour:Clone())   -- no dogbones: plain offset -- by Claude 12/2/2026
            end
          end
          local offset_contours = ContourGroup(true)
          local function AppendAll(group)
            local pos = group:GetHeadPosition()
            while pos ~= nil do
              local c
              c, pos = group:GetNext(pos)
              offset_contours:AddTail(c:Clone())
            end
          end
          if dogbone_contours:GetHeadPosition() ~= nil then
            AppendAll(CreateDogboneProfile(dogbone_contours, offset_radius, no_dogbone))
          end
          if plain_contours:GetHeadPosition() ~= nil then
            AppendAll(plain_contours:Offset(offset_radius, 0, 1, true))
          end
          cutout_cadcontours = CreateTabbedCadContours(offset_contours, cdcontours)
        else
          local vdcontours = GetAllProfileContours(group_faces)
          local offset_contours = vdcontours:Offset(offset_radius, 0, 1, true)
          cutout_cadcontours = CreateTabbedCadContours(offset_contours, cdcontours)
        end
        AddCadListToJob(job, cdcontours, profile_layer)
        return AddCadListToJob(job, cutout_cadcontours, cutout_layer)
      end

      local cutout_objects = AddProfileAndCutoutVectors(main_faces, G_boxLayerName, G_cutoutLayerName)
      local bottom_cutout_objects = AddProfileAndCutoutVectors(bottom_faces, panelLayerName, panelCutoutLayerName)
      local lid_cutout_objects = AddProfileAndCutoutVectors(lid_faces, G_lidLayerName, G_lidCutoutLayerName)
      local divider_cutout_objects = AddProfileAndCutoutVectors(divider_faces, G_dividerLayerName, G_dividerCutoutLayerName)   -- by Claude 11/27/2026

      -- Divider slots (Finger dividers): outlines on the Box layer, tool paths on
      -- their own layer for the "Divider Slots" toolpath below (Dividers.xlua). -- by Claude 11/26/2026
      local slot_objects = AddDividerSlotVectors(job, options, main_faces, offset_radius, G_boxLayerName)

      -- End 1 flip helper: outline only as a placement reference, no cutout
      if #flip_faces > 0 then
        AddCadListToJob(job, GetAllProfileCadContours(flip_faces), G_flipOutlineLayerName)
      end

      -- Box joints without dogbones: finger sides rounded by the roundover bit or
      -- the moulding profile (FingerSides.xlua). Moulding toolpaths are loaded once,
      -- after the last sheet.                                  -- by Claude 12/1/2026
      if not options.create_dogbones and not options.dovetailJoint then
        if UsesMouldingFingerEdges(options) then
          local moulding_objects = AddFingerSideMouldingVectors(job, fingerSideContours, 0.5 * converted_tool_diameter)
          if moulding_objects and jointsOnSheet[FaceJointType.Fingers] then
            if UsesMouldingApi() then
              finger_moulding = moulding_objects   -- made below, no template -- by Claude 12/11/2026
            else
              mouldingSheets[#mouldingSheets + 1] = sheet_name   -- by Claude 12/2/2026
            end
          end
          -- Finger Clearance: across the throat of each gap between fingers,
          -- cut with the cutting bit before the parts are cut out (with
          -- Moulding the cutouts come later, in main()).        -- by Claude 12/8/2026
          -- each end moved out by the reach less the bit radius (G_fingerClearanceIntoFingers) -- by Claude 12/8/2026
          AddFingerClearance(job, options, fingerSideContours,
            G_fingerClearanceOffset * converted_tool_diameter,
            G_fingerClearanceDepth * converted_tool_diameter,
            (not options.no_toolpath) and jointsOnSheet[FaceJointType.Fingers],
            (G_fingerClearanceIntoFingers - 0.5) * converted_tool_diameter,
            GetAllFingerSideOutlines(sheet_faces),   -- the gaps at the ends of an edge too -- by Claude 12/11/2026
            G_fingerClearanceEndGapLength * converted_tool_diameter)
        else
          AddFingerSideRoundover(job, options, fingerSideContours,
            (not options.no_toolpath) and jointsOnSheet[FaceJointType.Fingers])
        end
      end

      if options.label_faces then
        if #real_faces > 0 then
          AddPartsLabelsToJob(job, real_faces, G_labelsLayerName, options.thickness)
        end
      end

      -- Dovetail walls: a moulding toolpath on V13 and later, the fluting
      -- vectors before that (Dovetails.xlua).                   -- by Claude 12/11/2026
      local fluting_objects = nil
      local dovetail_moulding = nil
      if options.dovetailJoint and #real_faces > 0 then
        if UsesDovetailMoulding() then
          dovetail_moulding = AddDovetailMouldingVectorsForFaces(
            job, real_faces, converted_tool_diameter)
        else
          fluting_objects = AddFlutingVectorsForFaces(
            job, real_faces, FLUTE_LAYER_NAME, options.tool)
        end
      end

      if (not options.no_toolpath) then
        if jointsOnSheet[FaceJointType.Inset] then
          assert(((computedFacesToMake.lid and options.lidType == FaceJointType.Inset) or
          (computedFacesToMake.bottom and options.bottomType == FaceJointType.Inset)),
           "Expected that if there are inset joints on this sheet, then at least one of the lid or bottom faces should be present and have an inset joint type.")
          CreateInsetPocketToolpath(job, options, sheet_faces, options.tool, "Pockets")
        end

        -- Grooved (slide-in) bottom: the groove geometry lives on Side1/Side2/End1,
        -- not on the Bottom face itself, so this goes by what this sheet's own
        -- faces actually carry rather than by jointsOnSheet (which only tracks the
        -- Bottom/Lid face's joint type and could miss a sheet split across multiple
        -- material sheets). Both of these now no-op on their own when this sheet
        -- carries no such bands, so there's no pre-scan to do here.
        -- by Claude 9/18/2026, pre-scans folded into the toolpath helper 10/9/2026
        CreateGroovePocketToolpath(job, options, sheet_faces, options.tool, "Bottom Groove")

        -- "Bottom aus gleichem Material": rabbet (Falz) milled along the bottom
        -- panel's own Side 1/Side 2/End 1 edges, separate pass from the wall
        -- grooves above since it's cut to a different depth.  -- by Claude 9/21/2026
        CreateBottomRabbetToolpath(job, options, sheet_faces, options.tool, "Bottom Rabbet")

        -- Grooved (sliding) lid: grooves near the top of Left/Right/Front and the
        -- rabbet on the lid's top face - each its own pass/depth.  -- by Claude 10/25/2026
        CreateLidGroovePocketToolpath(job, options, sheet_faces, options.tool, "Lid Groove")
        CreateLidRabbetToolpath(job, options, sheet_faces, options.tool, "Lid Rabbet")
        CreateLidFingerHoleToolpath(job, options, sheet_faces, options.tool, "Lid Finger Hole")  -- by Claude 10/26/2026
        CreateDividerGrooveToolpath(job, options, sheet_faces, options.tool, "Divider Grooves")  -- Dividers: Groove -- by Claude 11/26/2026

        if options.dovetailJoint and fluting_objects ~= nil then
          if SelectExactObjects(job, fluting_objects) then
            CreateFlutingToolpath(
              "Fluting Dovetails", 0.0, options.thickness, options.tool)
          end
        end
        if options.dovetailJoint and dovetail_moulding ~= nil and #dovetail_moulding > 0 then
          local problems = CreateDovetailMouldingToolpaths(
            job, dovetail_moulding, options.tool, sheet_name)
          if #problems > 0 then
            DisplayMessageBox("The dovetail moulding toolpath could not be made:\n" ..
              table.concat(problems, "\n") ..
              "\n\nThe rails and profile are on the \"" .. G_dovetailRailLayerName ..
              "\" and \"" .. G_dovetailProfileLayerName .. "\" layers, to make it by hand.")
          end
        end

        -- Divider slots, cut right through before the parts are cut free (Dividers.xlua) -- by Claude 11/26/2026
        CreateDividerSlotToolpath(job, options, slot_objects, sheet_faces)   -- sheet_faces: blind sockets -- by Claude 12/04/2026

        -- Finger edges through the V13 API: made here, on the sheet itself, so
        -- the cutouts can follow right away (FingerSides.xlua). -- by Claude 12/11/2026
        if finger_moulding ~= nil then
          CreateFingerMouldingToolpath(job, finger_moulding, options.tool,
            UsesMouldingBallNose(options) and options.moulding_tool or nil, sheet_name)
        end

        -- The cutouts come last, after anything that rounds the finger edges, so
        -- the parts aren't cut free (and can't move) before that is cut. The
        -- roundover toolpath is already made above, with the vectors. The
        -- moulding toolpaths only come from the templates in main(), after every
        -- sheet, so with those the cutouts are handed back (pendingCutouts)
        -- and main() makes them after the moulding.             -- by Claude 12/4/2026
        local function MakeCutouts()
        if cutout_objects ~= nil then
          CreateCutoutToolpath(
            options.tool,
            job,
            options.thickness,
            options.sideOrAllTabWidth,
            G_cutoutLayerName,
            cutout_objects)
        end

        -- Thinner bottom panel: separate cutout, only as deep as the bottom is thick
        if bottom_cutout_objects ~= nil then
          CreateCutoutToolpath(
            options.tool,
            job,
            options.bottomThickness,
            options.sideOrAllTabWidth,
            panelCutoutLayerName,
            bottom_cutout_objects,
            panelCutoutName)
        end

        -- Thinner lid panel: separate cutout, only as deep as the lid is thick -- by Claude 10/25/2026
        if lid_cutout_objects ~= nil then
          CreateCutoutToolpath(
            options.tool,
            job,
            options.lidThickness,
            options.sideOrAllTabWidth,
            G_lidCutoutLayerName,
            lid_cutout_objects,
            string.format("Cut Out Lid (%g)", options.lidThickness))
        end

        -- Dividers on sheets of their own: separate cutout, as deep as they are
        -- thick (Dividers.xlua)                              -- by Claude 11/27/2026
        if divider_cutout_objects ~= nil then
          CreateCutoutToolpath(
            options.tool,
            job,
            DividerThickness(options),
            options.sideOrAllTabWidth,
            G_dividerCutoutLayerName,
            divider_cutout_objects,
            DividerCutoutName(options))
        end
        end -- MakeCutouts
        if UsesMouldingFingerEdges(options) and not UsesMouldingApi() then
          pendingCutouts[#pendingCutouts + 1] = { sheet = sheet_name, make = MakeCutouts }   -- by Claude 12/4/2026
        else
          MakeCutouts()
        end
      end -- not options.no_toolpath

    end -- if #sheet_faces > 0 then
  end -- for sheet_num = 1, required_sheets do

  -- Moulding templates are loaded by main() once everything is made; this only
  -- says which sheets got moulding rails (so the template's toolpaths can be
  -- checked against them).                                   -- by Claude 12/1/2026, 12/2/2026
  -- pendingCutouts: with Moulding, each sheet's cutouts, for main() to make once
  -- the moulding toolpaths are in.                            -- by Claude 12/4/2026
  return true, mouldingSheets, pendingCutouts
end
