local _, ns = ...

-- FrogPlates' settings as they start (Kit's plates part lays your own values over them) and the bar textures and
-- fonts they offer: what both FrogPlates and Kit's plates part read (Kit's is built from these files by
-- _tools/build_kit.py: Settings, Plates and Options; Load.lua is FrogPlates' own).

ns.defaults = {
    enabled = true,
    -- The look: "frog" (ours) or "classic" (Classic's own nameplate art and pure red, yellow and
    -- grey); classicSize: Classic's own size (a 103.75 x 10 bar); classicGrey tints its gold grey.
    look = "frog",
    classicSize = true,
    classicGrey = false,
    texture = FrogLib.Media.Bar("Matte"),
    width = 0,     -- 0: as wide as Blizzard's plate (the nameplate size setting decides)
    scale = 1,     -- the whole plate drawn bigger or smaller (0.5 to 2), its shape kept
    height = 10,
    font = "Interface\\AddOns\\FrogUI\\Fonts\\SourceSans3.ttf",
    outline = "OUTLINE",
    nameSize = 11,
    textSize = 9,
    showLevel = true,   -- level before the name, in its difficulty colour ("+" for elites)
    levelX = 0,         -- the classic look's level (and skull) in its box: nudges, right and up positive
    levelY = 0,
    -- Text inside the bar, left / centre / right. Words (FrogLib.Unit's): value, max, percent
    -- (percent.1 for a decimal), name, level, class. Empty hides it.
    text = { left = "", center = "", right = "percent" },
    castBar = true,     -- Blizzard's cast bar, under ours
    castHeight = 10,
    castGap = 3,
    castColor = true,   -- casts you can't interrupt in colors.uninterruptible
    castShield = true,  -- and a small shield to their left
    castTime = true,    -- the time left on the cast, at the cast bar's right end
    castTimeSize = 0,   -- its text size (0: the small text's)
    castTimeX = 0,      -- and nudges, right and up positive
    castTimeY = 0,
    castNameSize = 0,   -- the spell's name on the cast bar: its size (0: the small text's)
    castNameX = 0,      -- and nudges
    castNameY = 0,
    execute = true,     -- the bar in colors.execute once the enemy is in your class's execute range
    -- Dragons round the bar's right end (both: round both ends): gold for elites and world
    -- bosses, silver for rares, silver and winged for rare elites. size: 0.6 to 1.6.
    dragons = { shown = true, both = false, size = 1 },
    questMarker = true, -- a "!" before the name of enemies your quests still need
    raidMarks = true,   -- raid marks (skull, cross...) beside the bar, markSize pixels
    markSize = 18,
    auras = true,       -- Blizzard's auras (your debuffs...), above the name
    allDebuffs = true,  -- every debuff of yours, not only the ones on Blizzard's list
    -- auraScale: their size (the game's debuff scale, 0.7 to 1.4); unset leaves the game's as is.
    threat = true,      -- colour by threat while you're on its threat list
    role = "auto",      -- "auto" (a tanking stance, form or aura), "tank" or "damage"
    threatText = true,  -- your lead (or how far behind), or your threat %, beside the bar
    threatPercent = true, -- ... as the game's own threat % instead (130% = 30% ahead while tanking)
    otherAlpha = 0.7,   -- other plates' opacity while you have a target
    -- How your target stands out, in colors.target: an outline, arrows either side ("> bar <"), a
    -- soft glow, the classic look's glow (its opacity), and its plate scaled up by `scale`.
    highlight = { outline = true, arrows = false, glow = false, scale = 1, classicGlow = 0.5 },
    borderStyle = "pixel", -- "pixel" (1px black), "classic" (the grey stone) or "forever" (our Forever frame)
    frameThickness = 1,    -- the forever frame: screen pixels per pixel of its art (1 to 3)
    gameFade = false,   -- let the game dim plates behind terrain or far away
    -- Warriors: any Demoralizing Shout on your target, an icon demoSize pixels beside its plate with its time left.
    demoShout = true,
    demoSize = 16,
    colors = {
        hostile = { r = 0.78, g = 0.26, b = 0.24 },
        neutral = { r = 0.88, g = 0.72, b = 0.28 },
        tapped = { r = 0.50, g = 0.50, b = 0.50 },
        safe = { r = 0.32, g = 0.66, b = 0.46 },   -- tanking: it's on you
        warn = { r = 0.95, g = 0.62, b = 0.22 },   -- it's slipping, or about to come to you
        danger = { r = 0.92, g = 0.24, b = 0.42 }, -- tanking: it's off you; otherwise: it's on you
        target = { r = 1.00, g = 1.00, b = 1.00 },
        uninterruptible = { r = 0.58, g = 0.58, b = 0.62 },
        execute = { r = 0.66, g = 0.38, b = 0.96 },
    },
}

-- The bar textures and fonts the settings offer, and setting a font safely (FrogLib's Media).
ns.Media = FrogLib.Media.New()

function ns.Refresh()
    ns.Plates:Refresh()
end
