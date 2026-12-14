local _, ns = ...

-- The settings pages (FrogPlates' window is Load.lua's; Kit puts the same pages in its own window, loaded only when
-- it opens). The controls are FrogLib's (UI.lua); every change calls ns.Refresh().
local UI = FrogLib.UI.Kit({ refresh = function() ns.Refresh() end })

local ROLES = UI.Options("auto", "Auto (tanking stance, form or aura)", "tank", "Always tanking", "damage", "Never tanking")
-- Without an outline, the text has a soft shadow.
local OUTLINES = UI.Options("", "None (soft shadow)", "SHADOW", "Drop shadow", "OUTLINE", "Outline",
    "THICKOUTLINE", "Thick outline")

-- Every page is two columns of headed groups (FrogLib's UI.Column).
local LEFT, RIGHT, COLUMN_WIDTH, INDENT = 0, 470, 430, 20

local function Help(page, place, text, height, indent)
    place(UI.Help(page, text, COLUMN_WIDTH - 10 - (indent or 0)), height, indent or 4)
end

local function Swatch(page, place, label, key, indent)
    place(UI.ColorSwatch(page, label, ns.db.colors, key), 28, indent)
end

local function BuildLook(page)
    local db = ns.db
    local place, head = UI.Column(page, LEFT, COLUMN_WIDTH)
    head("Plates")
    -- (Kit's switch starts and stops its plates part: ns.OnSwitch.)
    place(ns.OnSwitch and ns.OnSwitch(UI, page, "Restyle enemy nameplates")
        or UI.Checkbox(page, "Restyle enemy nameplates", db, "enabled"), 30)
    place(UI.Dropdown(page, "Look", UI.Options("frog", "FrogPlates (dark, minimal)", "classic", "Classic (1.x nameplates)"),
        db, "look"), 30)
    place(UI.Checkbox(page, "Classic: its own size (bar 104 x 10; off: the sizes below)", db, "classicSize"), 26, INDENT)
    place(UI.Checkbox(page, "Classic: grey stone instead of gold", db, "classicGrey"), 30, INDENT)
    place(UI.Dropdown(page, "Bar texture", function() return ns.Media:List("statusbar") end, db, "texture"), 30)
    place(UI.Dropdown(page, "Border", UI.Options("pixel", "Pixel (1px black)", "classic", "Classic stone",
        "forever", "Forever"), db, "borderStyle"), 30)
    place(UI.Stepper(page, "Forever border thickness", 1, 3, 1, db, "frameThickness"), 28, INDENT)

    head("Size")
    place(UI.Stepper(page, "Width (0 = Blizzard's)", 0, 250, 5, db, "width"), 28)
    place(UI.Stepper(page, "Height", 4, 30, 1, db, "height"), 28)
    place(UI.Stepper(page, "Scale", 0.5, 2, 0.05, db, "scale", "%.2f"), 30)
    place(UI.Checkbox(page, "Let the game dim plates behind terrain or far away", db, "gameFade"), 30)
    Help(page, place, "Friendly nameplates stay Blizzard's. The cast bar and debuffs are Blizzard's own, "
        .. "moved round ours, so they keep working where the game hides cast and aura details.", 40)

    local right, rightHead = UI.Column(page, RIGHT, COLUMN_WIDTH)
    rightHead("Text")
    right(UI.Dropdown(page, "Font", function() return ns.Media:List("font") end, db, "font"), 30)
    right(UI.Dropdown(page, "Outline", OUTLINES, db, "outline"), 30)
    right(UI.Stepper(page, "Name size", 6, 20, 1, db, "nameSize"), 28)
    right(UI.Stepper(page, "Small text size", 6, 18, 1, db, "textSize"), 30)
    right(UI.Checkbox(page, "Level before the name (\"+\" for elites)", db, "showLevel"), 26)
    right(UI.XY(page, "Classic: level nudge", db, "level", 30), 28)

    rightHead("Text in the bar")
    for _, slot in ipairs({ { "left", "Left" }, { "center", "Centre" }, { "right", "Right" } }) do
        right(UI.TextBox(page, slot[2], db.text, slot[1]), 28)
    end
    Help(page, right, "Words: |cffffd100value|r, |cffffd100max|r, |cffffd100percent|r "
        .. "(|cffffd100percent.1|r for a decimal), |cffffd100name|r, |cffffd100level|r, |cffffd100class|r. "
        .. "For example: value / max. Leave one empty to hide it.", 40)
end

local function BuildCasts(page)
    local db = ns.db
    local place, head = UI.Column(page, LEFT, COLUMN_WIDTH)
    head("Cast bar")
    place(UI.Checkbox(page, "Cast bar under the bar", db, "castBar"), 28)
    place(UI.Stepper(page, "Height", 4, 24, 1, db, "castHeight"), 28)

    head("Spell name")
    place(UI.Stepper(page, "Size (0 = small text's)", 0, 24, 1, db, "castNameSize"), 28)
    place(UI.Pair(page, "Nudge", { "x", -60, 60, db, "castNameX" }, { "y", -30, 30, db, "castNameY" }), 28)

    head("Time left")
    place(UI.Checkbox(page, "Time left on the cast", db, "castTime"), 28)
    place(UI.Stepper(page, "Size (0 = small text's)", 0, 24, 1, db, "castTimeSize"), 28, INDENT)
    place(UI.Pair(page, "Nudge", { "x", -60, 60, db, "castTimeX" }, { "y", -30, 30, db, "castTimeY" }), 28, INDENT)

    local right, rightHead = UI.Column(page, RIGHT, COLUMN_WIDTH)
    rightHead("Casts you can't interrupt")
    right(UI.Checkbox(page, "In their own colour", db, "castColor"), 26)
    Swatch(page, right, "Colour", "uninterruptible", INDENT)
    right(UI.Checkbox(page, "A shield beside them", db, "castShield"), 26)

    rightHead("Your debuffs")
    right(UI.Checkbox(page, "Your debuffs above the name", db, "auras"), 26)
    right(UI.Checkbox(page, "All of them (off: only the ones Blizzard picks)", db, "allDebuffs"), 26, INDENT)
    right(UI.Stepper(page, "Debuff size", 0.7, 1.4, 0.1,
        function() return db.auraScale or tonumber(C_CVar.GetCVar("nameplateAuraScale")) or 1 end,
        function(value) db.auraScale = value end, "%.1f"), 28, INDENT)
end

local function BuildTarget(page)
    local db = ns.db
    local highlight = db.highlight
    local place, head = UI.Column(page, LEFT, COLUMN_WIDTH)
    head("Your target")
    place(UI.Checkbox(page, "Outline", highlight, "outline"), 26)
    place(UI.Checkbox(page, "Arrows either side  > bar <", highlight, "arrows"), 26)
    place(UI.Checkbox(page, "Glow", highlight, "glow"), 28)
    place(UI.Stepper(page, "Classic glow", 0, 1, 0.05, highlight, "classicGlow", "%.2f"), 28)
    place(UI.Stepper(page, "Size", 1, 1.5, 0.05, highlight, "scale", "%.2f"), 28)
    Swatch(page, place, "Colour", "target")
    place(UI.Stepper(page, "Others while targeting", 0.2, 1, 0.05, db, "otherAlpha", "%.2f"), 30)
    Help(page, place, "Classic glow is the Classic look's own glow over the bar, at this opacity.", 24)

    local right, rightHead = UI.Column(page, RIGHT, COLUMN_WIDTH)
    rightHead("Threat")
    right(UI.Checkbox(page, "Colour by threat while you're on its threat list", db, "threat"), 28)
    right(UI.Dropdown(page, "Are you tanking?", ROLES, db, "role"), 30)
    right(UI.Checkbox(page, "Beside the bar: your lead (or how far behind), else your %", db, "threatText"), 30)
    right(UI.Checkbox(page, "... as the game's threat % (130% = 30% ahead)", db, "threatPercent"), 30)
    rightHead("Colours")
    Swatch(page, right, "Safe (on you, tanking)", "safe")
    Swatch(page, right, "Slipping / about to come", "warn")
    Swatch(page, right, "Danger", "danger")
    Swatch(page, right, "Hostile, no threat", "hostile")
    Swatch(page, right, "Neutral", "neutral")
    Swatch(page, right, "Tapped by others", "tapped")
    Help(page, right, "Tanking: safe while it's on you, the warning colour when someone's close to "
        .. "taking it, danger once it's off you. Not tanking: the warning colour when you're about to "
        .. "pull it, danger once it's on you. The lead compares you with your group and pets.", 54)
end

local function BuildExtras(page)
    local db = ns.db
    local place, head = UI.Column(page, LEFT, COLUMN_WIDTH)
    head("Execute range")
    place(UI.Checkbox(page, "Colour the bar once you can execute", db, "execute"), 26)
    Swatch(page, place, "Colour", "execute", INDENT)
    Help(page, place, "Only once you know it, and in a stance that can use it: warriors' Execute (Battle "
        .. "or Berserker Stance) and paladins' Hammer of Wrath, both below 20% health.", 40)

    head("Elites and rares")
    local dragons = db.dragons
    place(UI.Checkbox(page, "Dragons round the bar's end", dragons, "shown"), 26)
    place(UI.Checkbox(page, "Round both ends", dragons, "both"), 26, INDENT)
    place(UI.Stepper(page, "Dragon size", 0.6, 1.6, 0.1, dragons, "size", "%.1f"), 30, INDENT)
    Help(page, place, "Gold for elites (and world bosses), silver for rares, silver and winged for rare elites.", 30)

    local right, rightHead = UI.Column(page, RIGHT, COLUMN_WIDTH)
    rightHead("Quests and marks")
    right(UI.Checkbox(page, "A \"!\" before the name of enemies your quests need", db, "questMarker"), 26)
    right(UI.Checkbox(page, "Raid marks (skull, cross...) beside the bar", db, "raidMarks"), 26)
    right(UI.Stepper(page, "Raid mark size", 10, 40, 1, db, "markSize"), 28, INDENT)

    rightHead("Warriors")
    right(UI.Checkbox(page, "Demoralizing Shout on your target, beside its plate", db, "demoShout"), 26)
    right(UI.Stepper(page, "Icon size", 10, 32, 1, db, "demoSize"), 28, INDENT)
    Help(page, right, "Shows while anyone's Demoralizing Shout is on your target, with its time left, so you "
        .. "don't spend rage on another. It works in combat too: the game picks it out.", 40)
end

-- The pages, in order: { key, title, Build }.
function ns.OptionPages()
    return {
        { "look", "Look", BuildLook },
        { "casts", "Casts & debuffs", BuildCasts },
        { "target", "Target & threat", BuildTarget },
        { "extras", "Extras", BuildExtras },
    }
end
