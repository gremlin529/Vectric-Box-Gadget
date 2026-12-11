-- Run from the repository root with Lua 5.1 or later.
package.preload.strict = function() return true end
dofile("Helpers.xlua")
dofile("SheetArrangement.xlua")
dofile("Simple_Box_Creator_dev.lua")

FaceType = { Bottom = 1, Lid = 2, Side = 3, End = 4, Divider = 5 }
FaceJointType = { Grooved = 5 }
function DividerThickness(options) return options.dividerThickness end

local arranged = {}
function ArrangeContours(faces, gap, width, height, margin, mode)
  assert(#faces == 1 and gap == 0.5 and width == 48 and height == 24)
  assert(margin == 1 and mode == "Rotated")
  arranged[#arranged + 1] = faces[1].name
  return faces
end
function MakeFrontGrooveFlipFace()
  return { name = "flip", is_flip_helper = true, facetype = FaceType.End }
end
function DisplayMessageBox(message) error(message) end

local manager = {
  ActiveSheetId = 1,
  items = {
    { name = "Stock", thickness = 0.75 },
    { name = "FRONT", thickness = 0.75 },
    { name = "DIVIDER 1", thickness = 0.75 }
  }
}
function manager:GetSheetIds()
  local i = 0
  return function()
    i = i + 1
    if self.items[i] then return i end
  end
end
function manager:GetSheetName(id) return self.items[id].name end
function manager:CreateNewSheet(name)
  assert(self.ActiveSheetId == 1)
  self.items[#self.items + 1] = { name = name, thickness = self.items[1].thickness }
  return #self.items
end
function manager:ResizeSheet(id, width, height, thickness, scale)
  assert(width == 48 and height == 24 and scale == false)
  self.items[id].thickness = thickness
end

local job = { XLength = 48, YLength = 24, SheetManager = manager }
local options = {
  sheetHandling = "Individual", thickness = 0.75,
  bottomType = 5, bottomThickness = 0.25, lidType = 5, lidThickness = 0.5,
  dividerThickness = 0.375, partSpacing = 0, clampingMargin = 1, partLayout = "Rotated"
}
local faces = {
  { name = "EndFace1", facetype = FaceType.End, flip_groove_contours = {} },
  { name = "BottomFace", facetype = FaceType.Bottom },
  { name = "Lid", facetype = FaceType.Lid },
  { name = "Divider1", facetype = FaceType.Divider },
  { name = "SideFace1", facetype = FaceType.Side }
}
local result, count, names = LayoutFacesOnSheets(job, options, faces, 0.25, 1, "Stock")
local expected = { "FRONT-2", "BOTTOM", "LID", "DIVIDER 1-2", "LEFT", G_flipSheetName }
local thicknesses = { 0.75, 0.25, 0.5, 0.375, 0.75, 0.75 }
assert(count == 6 and #arranged == 5 and #result == 6)
for i = 1, count do
  assert(names[i] == expected[i] and result[i].sheet_number == i)
  local id = SheetFindId(job, names[i])
  assert(id and manager.items[id].thickness == thicknesses[i])
end
assert(manager.ActiveSheetId == 1)
print("PASS individual sheets, collisions, material thicknesses and flip helper")

local loadOptions, enumIndex
for i = 1, 100 do
  local name, value = debug.getupvalue(main, i)
  if not name then break end
  if name == "LoadOptionsFromDocumentVariables" then loadOptions = value end
  if name == "documentEnumFields" then enumIndex = i end
end
assert(loadOptions and enumIndex)
debug.setupvalue(main, enumIndex, { sheetHandling = SheetHandlingCodes })

local function checkDocument(values, initial, expectedMode)
  local doc = { values = values }
  function doc:DocumentVariableExists(key) return self.values[key] ~= nil end
  function doc:GetDocumentVariable(key) return self.values[key] end
  local saved = { sheetHandling = initial, useSingleSheet = false, facesToMake = {} }
  assert(loadOptions(doc, saved))
  assert(saved.sheetHandling == expectedMode)
  assert(saved.useSingleSheet == (expectedMode == "Single"))
end
checkDocument({ SimpleBoxCreatorBox = 1, SimpleBoxCreator_useSingleSheet = 1 }, "Individual", "Single")
checkDocument({ SimpleBoxCreatorBox = 1, SimpleBoxCreator_useSingleSheet = 0 }, "Individual", "As needed")
checkDocument({ SimpleBoxCreatorBox = 1, SimpleBoxCreator_useSingleSheet = 1,
  SimpleBoxCreator_sheetHandling = 3 }, "Single", "Individual")
checkDocument({ SimpleBoxCreatorBox = 1 }, "Individual", "Individual")
print("PASS old and new document settings")

dofile("FingerSides.xlua")
FaceJointType.Inset = 1
FaceJointType.Fingers = 2
local mouldingManager = { ActiveSheetId = 1, names = { "Stock", "LEFT", "RIGHT", "LID" } }
function mouldingManager:GetSheetIds()
  local i = 0
  return function()
    i = i + 1
    if self.names[i] then return i end
  end
end
function mouldingManager:GetSheetName(id) return self.names[id] end
local objects = {}
local layers = {}
function layers:GetLayerWithName(name)
  return { AddObject = function()
    local key = mouldingManager.ActiveSheetId .. ":" .. name
    objects[key] = (objects[key] or 0) + 1
  end }
end
function Point2D(x, y) return { x = x, y = y } end
function Contour() return { AppendPoint = function() end, ArcTo = function() end } end
function CreateCadContour(contour) return contour end
function SplitFingerSides(groups)
  if groups[1] then
    return { { line = { Reverse = function() end }, base_at_start = false } }, {}
  end
  return {}, {}
end
function GetAllFingerSides(sheetFaces) return { sheetFaces[1].has_fingers } end
function ApplyFingerSideAllowance(groups) return groups end
function DividersOnSeparateSheets() return false end
function IsFingerDividerFace() return false end
function GetAllProfileCadContours() return {} end
function GetAllProfileContours() return { Offset = function() return {} end } end
function CreateTabbedCadContours() return {} end
function AddCadListToJob() return nil end
function AddDividerSlotVectors() return nil end
function AddFingerClearance() end
G_mouldingRailInsideTrim = 0
local mouldingJob = { SheetManager = mouldingManager, LayerManager = layers, MinX = 0, MinY = 0 }
local mouldingOptions = {
  create_dogbones = false, dovetailJoint = false, fingerEdgeMethod = "Moulding",
  no_toolpath = true, label_faces = false, allowance = 0, bottomType = 2, lidType = 2, thickness = 0.75
}
local mouldingFaces = {
  { sheet_number = 1, facetype = FaceType.Side, jointtype = 2, has_fingers = true },
  { sheet_number = 2, facetype = FaceType.Side, jointtype = 2, has_fingers = true },
  { sheet_number = 3, facetype = FaceType.Lid, jointtype = 2, has_fingers = false }
}
local ok, mouldingSheets = CreateBoxToolpaths(mouldingJob, mouldingOptions, mouldingFaces, 3,
  { bottom = true, lid = true }, 0.25, "Stock", { "LEFT", "RIGHT", "LID" })
assert(ok and #mouldingSheets == 2 and mouldingSheets[1] == "LEFT" and mouldingSheets[2] == "RIGHT")
assert(objects["2:Finger Profile"] == 1 and objects["3:Finger Profile"] == 1)
assert(objects["2:Finger Rail"] == 1 and objects["3:Finger Rail"] == 1)
assert(not objects["4:Finger Profile"])
print("PASS moulding profiles and rails on each sheet with fingers")
