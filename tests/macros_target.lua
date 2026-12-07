-- Macros pinned to consumable slots, and clicking an orb to target yourself.
local count = 0
local function check(ok, message) assert(ok, message); count = count + 1 end
local saved = { slots = O.db.slots, healthSlots = O.db.healthSlots, locked = O.db.locked }
bag, cooldownEnabled = { 118, 858, 117, 159 }, true
O.Change("slots", true)
O.Change("healthSlots", 2)
local b = O.buttons.health1
-- A macro dragged from the Macros window runs from the slot.
macros = { { "Bandage", 133690, 118 }, { "Shout", 132333 } }
cursorMacro = 1; b.scripts.OnReceiveDrag()
check(O.db.macros.health1 == "Bandage" and O.db.pins.health1 == nil and cursorMacro == nil, "drag pins a macro by name")
check(b.attributes.type1 == "macro" and b.attributes.macro1 == "Bandage" and b.attributes.item1 == nil, "slot runs the macro")
check(b.icon.texture == 133690, "slot shows the macro icon")
check(b.count.text == 3, "macro that uses an item shows its count")
check(b.cooldown.cooldown ~= nil, "macro that uses an item shows its cooldown")
-- A macro with no item shows only its icon.
O.PinMacro("health2", "Shout")
local s = O.buttons.health2
check(s.attributes.type1 == "macro" and s.count.text == "" and s.cooldown.cooldown == nil, "plain macro has no count or cooldown")
-- Deleting the macro falls back to Auto without forgetting the name.
table.remove(macros, 2); fire("UPDATE_MACROS"); flush()
check(s.macro == nil and s.attributes.type1 == "item" and s.itemID == 117, "missing macro falls back to Auto")
check(O.db.macros.health2 == "Shout", "missing macro stays saved")
-- Macro indexes shift; the pin follows the name.
table.insert(macros, 1, { "Other", 1 }); fire("UPDATE_MACROS"); flush()
check(b.attributes.macro1 == "Bandage", "pin survives index shifts")
-- Hidden slots never get an action.
O.Change("healthSlots", 1)
check(s.attributes.type1 == nil and not s.shown, "hidden macro slot has no secure action")
O.Change("healthSlots", 2)
-- Pinning an item replaces the macro, and shift-right-click returns to Auto.
cursorItem = 858; b.scripts.OnReceiveDrag()
check(O.db.pins.health1 == 858 and O.db.macros.health1 == nil and b.attributes.type1 == "item", "item replaces macro")
O.PinMacro("health1", "Bandage")
shift = true; b.scripts.PostClick(b, "RightButton", false); shift = false
check(O.db.pins.health1 == nil and O.db.macros.health1 == nil and b.macro == nil, "shift-right clears a macro")
-- Pinning in combat waits until it ends.
combat = true
O.PinMacro("health1", "Bandage")
check(b.attributes.type1 == "item" and O.pending, "combat macro pin deferred")
combat = false; fire("PLAYER_REGEN_ENABLED")
check(b.attributes.type1 == "macro", "macro applied after combat")
O.Pin("health1", nil)
-- Clicking a locked orb targets you.
local h = O.orbs.health
O.Change("locked", true)
check(h.click.protected and h.click.attributes.type1 == "target" and h.click.attributes.unit == "player", "orb click targets you")
check(h.click.shown and not h.mouse, "locked orb takes clicks through its target button")
O.Change("locked", false)
check(not h.click.shown and h.mouse, "unlocked orb drags instead")
O.Change("locked", true)
O.Change("clickTarget", false)
check(not h.click.shown and not O.orbs.power.click.shown, "option turns it off")
O.Change("clickTarget", true)
check(h.click.attributes.useOnKeyDown == false, "orb click fires on release")
for k, v in pairs(saved) do O.Change(k, v) end
return count
