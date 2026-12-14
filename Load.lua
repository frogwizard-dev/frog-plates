local ADDON, ns = ...

-- FrogPlates' own loading, /fp and settings window: the one file Kit's plates part doesn't take (Kit has
-- Plates/Part.lua in its place). What the files before it leave for it: ns.defaults and ns.Media (Settings.lua),
-- ns.Plates (Plates.lua), ns.OptionPages (Options.lua).

ns.Print = FrogLib.Util.Printer("FrogPlates", "7fd15f")

function ns.ToggleConfig()
    if not ns.window then
        ns.window = FrogLib.UI.Kit().Window("FrogPlatesConfig", "FrogPlates", 940, 560, ns.OptionPages(),
            { tabWidth = 130 })
        return
    end
    ns.window:SetShown(not ns.window:IsShown())
end

------------------------------------------------------------------------------
-- Loading and commands
------------------------------------------------------------------------------

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(_, event, addonName)
    if event == "ADDON_LOADED" and addonName == ADDON then
        FrogPlatesDB = FrogPlatesDB or {}
        -- A short-lived version set the game's own plate fading (to fade only behind things and
        -- far away); put those game settings back to the game's defaults, once.
        if FrogPlatesDB.behindAlpha ~= nil or FrogPlatesDB.farAlpha ~= nil then
            for _, name in ipairs({ "nameplateSelectedAlpha", "nameplateNotSelectedAlpha", "nameplateMaxAlpha",
                "nameplateMinAlpha", "nameplateOccludedAlphaMult" }) do
                local default = C_CVar.GetCVarDefault and C_CVar.GetCVarDefault(name)
                if default then SetCVar(name, default) end
            end
            FrogPlatesDB.behindAlpha, FrogPlatesDB.farAlpha = nil, nil
        end
        -- 0.1 had a single "health %" switch; it's the right-hand text now.
        if FrogPlatesDB.healthText ~= nil then
            if FrogPlatesDB.healthText == false then FrogPlatesDB.text = { left = "", center = "", right = "" } end
            FrogPlatesDB.healthText = nil
        end
        FrogLib.Util.CopyDefaults(ns.defaults, FrogPlatesDB)
        -- A Frog bar texture saved with another copy's path (FrogUI's, or another addon's FrogLib): this session's.
        FrogPlatesDB.texture = FrogLib.Media.Fix(FrogPlatesDB.texture)
        ns.db = FrogPlatesDB
    elseif event == "PLAYER_LOGIN" then
        local ok, other = ns.Plates:Init()
        if not ok then ns.Print(other .. " is already styling the nameplates; turn one of the two off.") end
    end
end)

SLASH_FROGPLATES1 = "/fp"
SLASH_FROGPLATES2 = "/frogplates"
SlashCmdList.FROGPLATES = function(input)
    if strtrim(input or ""):lower() == "threat" then
        ns.Plates:ThreatReport()
    else
        ns.ToggleConfig()
    end
end
function FrogPlates_OnCompartmentClick() ns.ToggleConfig() end

FrogLib.Options.Add("FrogPlates", ns, {
    open = function()
        if not (ns.window and ns.window:IsShown()) then ns.ToggleConfig() end
    end,
    commands = { { "/fp", "open or close the settings" },
        { "/fp threat", "what the game shows addons of the threat on your target" } },
})
