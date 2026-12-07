-- Macros pinned to consumable slots, and clicking an orb to target yourself.
local count = 0
local function check(ok, message) assert(ok, message); count = count + 1 end
local saved = { size = O.db.size, slots = O.db.slots, healthSlots = O.db.healthSlots, locked = O.db.locked }
local savedBag, savedCooldown = bag, cooldownEnabled
bag, cooldownEnabled = { 118, 858, 117, 159 }, true
O.Change("slots", true)
O.Change("healthSlots", 2)
local b = O.buttons.health1
-- A macro dragged from the Macros window runs from the slot.
macros = { { "Bandage", 133690, 118 }, { "Shout", 132333 }, { "Pot", 134400, 858 }, { " ", 1 }, { " ", 2 }, { "1", 3 } }
cursorMacro = 1; b.scripts.OnReceiveDrag()
check(O.db.macros.health1.name == "Bandage" and O.db.pins.health1 == nil and cursorMacro == nil, "drag pins a macro")
check(b.attributes["*type1"] == "macro" and b.attributes["*macro1"] == 1 and b.attributes["*item1"] == nil, "slot runs the macro")
check(b.icon.texture == 133690, "slot shows the macro icon")
check(b.count.text == 3, "macro that uses an item shows its count")
check(b.cooldown.cooldown ~= nil, "macro that uses an item shows its cooldown")
-- A #showtooltip macro with the question-mark icon shows its item's icon.
O.PinMacro("health1", 3)
check(b.icon.texture == 134400 and b.macroName == "Pot", "question-mark macro falls back to the item icon")
-- Duplicate and numeric names run the macro that was dragged.
O.PinMacro("health1", 5)
check(b.attributes["*macro1"] == 5 and O.MacroLabel(b.macroName) == "Unnamed macro", "second of two blank-named macros")
O.PinMacro("health1", 6)
check(b.attributes["*macro1"] == 6 and b.icon.texture == 3, "macro named 1 is not macro #1")
-- A macro with no item shows only its icon.
O.PinMacro("health1", 1)
O.PinMacro("health2", 2)
local s = O.buttons.health2
check(s.attributes["*type1"] == "macro" and s.count.text == "" and s.cooldown.cooldown == nil, "plain macro has no count or cooldown")
-- Macro indexes shift; the pin follows the name.
table.insert(macros, 1, { "Other", 1 }); fire("UPDATE_MACROS"); flush()
check(b.attributes["*macro1"] == 2 and s.attributes["*macro1"] == 3, "pin survives index shifts")
-- Deleting the macro falls back to Auto and says so.
table.remove(macros, 3); fire("UPDATE_MACROS"); flush()
check(s.macro == nil and s.attributes["*type1"] == "item" and s.itemID == 117, "missing macro falls back to Auto")
check(s.missingMacro == "Shout" and O.db.macros.health2.name == "Shout", "missing macro stays saved and is flagged")
-- Hidden slots never get an action.
O.Change("healthSlots", 1)
check(s.attributes["*type1"] == nil and not s.shown, "hidden macro slot has no secure action")
O.Change("healthSlots", 2)
-- Pinning an item replaces the macro, and shift-right-click returns to Auto.
cursorItem = 858; b.scripts.OnReceiveDrag()
check(O.db.pins.health1 == 858 and O.db.macros.health1 == nil and b.attributes["*type1"] == "item", "item replaces macro")
O.PinMacro("health1", 2)
shift = true; b.scripts.PostClick(b, "RightButton", false); shift = false
check(O.db.pins.health1 == nil and O.db.macros.health1 == nil and b.macro == nil, "shift-right clears a macro")
-- Pinning in combat waits until it ends.
combat = true
O.PinMacro("health1", 2)
check(b.attributes["*type1"] == "item" and O.pending, "combat macro pin deferred")
combat = false; fire("PLAYER_REGEN_ENABLED")
check(b.attributes["*type1"] == "macro", "macro applied after combat")
-- Holding a modifier can change what a conditional macro uses.
macros[2][3] = 858; O.RefreshSlotVisuals(); local before = b.cooldown.cooldown
macros[2][3] = nil; fire("MODIFIER_STATE_CHANGED")
check(before ~= nil and b.cooldown.cooldown == nil, "modifier change refreshes the macro's item")
O.Pin("health1", nil); O.Pin("health2", nil)
-- Clicking a locked orb targets you.
local h = O.orbs.health
O.Change("locked", true)
check(h.click.protected and h.click.attributes["*type1"] == "target" and h.click.attributes.unit == "player", "orb click targets you")
check(h.click.shown and not h.mouse, "locked orb takes clicks through its target button")
O.Change("locked", false)
check(not h.click.shown and h.mouse, "unlocked orb drags instead")
O.Change("locked", true)
O.Change("clickTarget", false)
check(not h.click.shown and not O.orbs.power.click.shown, "option turns it off")
O.Change("clickTarget", true)
check(h.click.attributes.useOnKeyDown == false, "orb click fires on release")
check(h.click.passThrough and h.click.passThrough[1] == "RightButton", "right-click passes through for the camera")
local inset = h.click.hitInsets and h.click.hitInsets[1]
check(inset and inset == math.floor(O.db.size * O.db.scale * 0.15 + 0.5), "click area trimmed to the round orb")
O.Change("size", 200)
check(h.click.hitInsets[1] == math.floor(200 * O.db.scale * 0.15 + 0.5), "click area follows orb size")
for k, v in pairs(saved) do O.Change(k, v) end
macros, bag, cooldownEnabled = {}, savedBag, savedCooldown
O.RefreshSlots()
return count
