-- Dead Drop Guide: C's Rogue chain (The Horn of Xelthos -> The Eye of Bhossca).
-- Inside dungeons the game hides the player's position, so no arrow can point there; those steps are written
-- directions plus a secure button (and a temporary macro) that targets and pickpockets the right NPC.
-- Outdoor steps hand their destination to Shortest Path Forever, whose arrow does the pointing.

local OWNER = "DeadDropGuide"
local MACRO_NAME = "DDG Action"
local MACRO_ICON = 134400 -- question mark; #showtooltip replaces it with the spell's icon

BINDING_HEADER_DEADDROPGUIDE = "Dead Drop Guide"
_G["BINDING_NAME_CLICK DeadDropGuideActionButton:LeftButton"] = "Guide action (pickpocket / sit)"

local SILVERPINE, STONETALON, TIRISFAL = 1421, 1442, 1420
local Q_HORN, Q_HORN2, Q_EYE, Q_EYE2 = 78261, 78307, 78676, 78699

-- Which "wait for C's letter" steps have seen the letter; points at the saved table once it loads.
local letters = {}

local DEAD_DROP = { map = SILVERPINE, x = 0.471, y = 0.711, title = "C's Dead Drop (Pyrewood Village)" }

local function Done(questID)
	return C_QuestLog.IsQuestFlaggedCompleted(questID)
end

local function OnQuest(questID)
	return C_QuestLog.IsOnQuest(questID)
end

local function Has(itemID)
	return (C_Item.GetItemCount(itemID) or 0) > 0
end

local function InDungeon(instanceID, name)
	local instanceName, instanceType, _, _, _, _, _, id = GetInstanceInfo()
	if instanceType ~= "party" then
		return false
	end
	return id == instanceID or (instanceName and instanceName:find(name, 1, true) ~= nil)
end

local function Pickpocket(npc)
	return {
		label = "Pick Pocket: " .. npc,
		body = "#showtooltip Pick Pocket\n/cleartarget\n/targetexact " .. npc .. "\n/cast Pick Pocket",
	}
end

-- Each step's done() is evidence that the step is behind you. The guide shows the step after the last one with
-- evidence, so items consumed later (the half-keys, the Scryer's Key) don't send it backwards.
local STEPS = {
	-- Part 1: The Horn of Xelthos (Shadowfang Keep)
	{
		part = 1,
		text = "Level 20: read C's letter in your mailbox, then loot the Dead Drop in the cabin beside Pyrewood Village (47.1, 71.1) to start |cffffd100The Horn of Xelthos|r.\n\n|cff00ff00Tip: set your Hearthstone at the Southshore inn (Hillsbrad) - it makes the back-and-forth between the Dead Drop, the dungeons and a city much easier.|r",
		nav = DEAD_DROP,
		done = function() return OnQuest(Q_HORN) or Done(Q_HORN) end,
	},
	{
		part = 1,
		text = "Get a |cffffd100Breaching Charge|r from Veenix at Windshear Crag, Stonetalon Mountains (58.2, 51.6), by killing Venture Co. goblins around him.\n\n|cff999999Level 22+? Skip this (click >): inside SFK, open Deathstalker Adamant's cell and Vanish instead.|r",
		nav = { map = STONETALON, x = 0.582, y = 0.516, title = "Veenix (Breaching Charge)" },
		done = function() return Has(210186) end,
	},
	{
		part = 1,
		text = "Enter |cffffd100Shadowfang Keep|r ALONE (not in a group). Stealth before you zone in.",
		nav = { map = SILVERPINE, x = 0.4473, y = 0.6779, title = "Shadowfang Keep entrance" },
		done = function() return InDungeon(33, "Shadowfang Keep") end,
	},
	{
		part = 1,
		text = "Get through the courtyard gate WITHOUT killing Rethilgore: use the Breaching Charge on the gate (or, at 22+, open Deathstalker Adamant's cell and Vanish). Then head for the dining hall.",
	},
	{
		part = 1,
		text = "Dining hall: |cffffd100Pick Pocket Gemela|r for the Sister's Half-Key. Stay stealthed and click the button below (or the DDG Action macro).",
		action = Pickpocket("Gemela"),
		done = function() return Has(210213) end,
	},
	{
		part = 1,
		text = "Just up the stairs from the dining hall: |cffffd100Pick Pocket Gefell|r for the Brother's Half-Key.",
		action = Pickpocket("Gefell"),
		done = function() return Has(210212) and Has(210213) end,
	},
	{
		part = 1,
		text = "Combine the two halves into the |cffffd100Twin Key|r (right-click one in your bags).\n\n|cffff6060Combining breaks stealth - do it somewhere no mobs can see you.|r",
		done = function() return Has(210209) end,
	},
	{
		part = 1,
		text = "Go to the |cffffd100stables|r and open the Ornamented Chest with the Twin Key to take the Horn of Xelthos.",
		done = function() return Has(210183) end,
	},
	{
		part = 1,
		text = "Got the Horn. |cffff9900LEAVE Shadowfang Keep|r and put the Horn into C's Dead Drop in the cabin beside Pyrewood Village (47.1, 71.1).",
		nav = DEAD_DROP,
		done = function() return Done(Q_HORN) end,
	},
	{
		part = 1,
		text = "|cffff9900Go to a capital city|r and |cffff9900wait for C's letter|r in your mailbox (it takes a little while to arrive).\n\n{CITY}\n\n|cff999999Moves on by itself when you open a mailbox with C's letter in it; or click >.|r",
		done = function() return letters.horn end,
	},
	{
		part = 1,
		text = "Got C's letter. |cffff9900Return to the Dead Drop|r in the cabin beside Pyrewood Village (47.1, 71.1) and loot it: |cffffd100The Horn of Xelthos (2)|r gives the Rune of Deadly Brew.",
		nav = DEAD_DROP,
		done = function() return Done(Q_HORN2) end,
	},
	-- Part 2: The Eye of Bhossca (Scarlet Monastery)
	{
		part = 2,
		text = "Level 25 on Forever (30 in some reports): a new letter from C arrives. Loot the Dead Drop at Pyrewood (47.1, 71.1) to start |cffffd100The Eye of Bhossca|r.\n\n|cff00ff00Tip: set your Hearthstone at the Southshore inn (Hillsbrad) - it makes the back-and-forth between the Dead Drop, Scarlet Monastery and a city much easier.|r",
		nav = DEAD_DROP,
		done = function() return OnQuest(Q_EYE) or Done(Q_EYE) end,
	},
	{
		part = 2,
		text = "Scarlet Monastery grounds, Tirisfal Glades: loot the |cffffd100Supply Locker|r in the stables near the entrance (81.2, 32.1) for the Scarlet Initiate's Uniform. Equip it before going in.",
		nav = { map = TIRISFAL, x = 0.812, y = 0.321, title = "Supply Locker (disguise)" },
		done = function() return Has(210955) end,
	},
	{
		part = 2,
		text = "Enter the |cffffd100Graveyard|r wing (leftmost portal) ALONE, wearing the uniform.\n\n|cffff6060The uniform only fools the Scarlet Crusade (living humans). Undead (zombies, ghosts) see straight through it - Stealth past them.|r Entering Stealth breaks the disguise; re-equip the uniform once you're past the undead, and again every time you enter a wing.",
		nav = { map = TIRISFAL, x = 0.8509, y = 0.3137, title = "Scarlet Monastery" },
		done = function() return InDungeon(189, "Scarlet Monastery") end,
	},
	{
		part = 2,
		text = "Graveyard, torture chamber (Chamber of Atonement) near the start: |cffffd100Pick Pocket a Scarlet Scryer|r for the Scryer's Key. If you only see torturers, check the hallway just past that room.\n\n|cff999999Scarlets here are fooled by the uniform; you don't need to go deeper toward the undead for this step.|r",
		action = Pickpocket("Scarlet Scryer"),
		done = function() return Has(210963) end,
	},
	{
		part = 2,
		text = "Got the Scryer's Key. |cffff9900LEAVE the Graveyard|r (walk back out its entrance portal), go into the main monastery building and |cffff9900enter the Library wing|r.\n\nPut the uniform back on. In the Library, go to the far end (the Athenaeum, Arcanist Doan's room): the |cffffd100Personal Letterbox|r is in the alcove on the LEFT. Open it with the Scryer's Key for a Confidential Message.",
		done = function() return Has(210967) end,
	},
	{
		part = 2,
		text = "|cffff9900LEAVE the Library|r and |cffff9900enter the Graveyard again|r (leftmost portal).\n\n|cffff6060UNDEAD IGNORE THE UNIFORM - Stealth through to the open-air graveyard and walk around patrols.|r\n\n|cffffd1001.|r Go to the actual graveyard section. Sit on the |cffff9900LEFT bench|r (/sit, button below) and wait for the first message in chat.\n|cffffd1002.|r Sit on the |cffff9900RIGHT bench|r.\n|cffffd1003.|r Get the Reliquary Key from the |cffffd100Stone Coffer|r slightly ahead on the right.",
		action = { label = "/sit", body = "/sit" },
		done = function() return Has(210968) end,
	},
	{
		part = 2,
		text = "Got the Reliquary Key. |cffff9900LEAVE the Graveyard|r, go into the main building and |cffff9900enter the Library wing again|r.\n\nPut the uniform back on. Go to the courtyard where |cffffd100Houndmaster Loksey|r is. When you leave that courtyard, heading on toward the library, the |cffffd100Padlocked Reliquary|r is in the |cffff99001st room on the LEFT|r. Open it with the Reliquary Key for the Eye of Bhossca.",
		done = function() return Has(210953) end,
	},
	{
		part = 2,
		text = "Got the Eye of Bhossca. |cffff9900LEAVE the Library|r and travel to Silverpine Forest. Put the Eye into C's Dead Drop in the cabin beside Pyrewood Village (47.1, 71.1).",
		nav = DEAD_DROP,
		done = function() return Done(Q_EYE) end,
	},
	{
		part = 2,
		text = "|cffff9900Go to a capital city|r and |cffff9900wait for C's letter|r in your mailbox (it takes a little while to arrive).\n\n{CITY}\n\n|cff999999Moves on by itself when you open a mailbox with C's letter in it; or click >.|r",
		done = function() return letters.eye end,
	},
	{
		part = 2,
		text = "Got C's letter. |cffff9900Return to the Dead Drop|r in the cabin beside Pyrewood Village (47.1, 71.1) and loot it: |cffffd100The Eye of Bhossca|r rewards the |cff0070ddRuby-Adorned Blade|r.",
		nav = DEAD_DROP,
		done = function() return Done(Q_EYE2) end,
	},
}

local PART_TITLES = { "The Horn of Xelthos", "The Eye of Bhossca" }

local db
local frame, body, title, routeButton, actionButton
local pendingSecure, updateQueued = false, false
local lastRouted

local function Print(msg)
	print("|cff33ff99Dead Drop Guide|r: " .. msg)
end

local function AutoIndex()
	local last = 0
	for i, step in ipairs(STEPS) do
		if step.done and step.done() then
			last = i
		end
	end
	return last + 1
end

local function CurrentStep()
	return STEPS[db.index]
end

---------------------------------------------------------------------------------------------------------------------
-- Shortest Path Forever routing (outdoor steps only)

local function SPF()
	local spf = _G.ShortestPathForever -- optional dependency
	return spf and spf.API
end

local function Route(force)
	local api, step = SPF(), CurrentStep()
	if not api then
		if force then
			Print("Shortest Path Forever isn't loaded, so there's no arrow. Coordinates are in the step text.")
		end
		return
	end
	if not (step and step.nav) then
		return
	end
	if IsInInstance() then
		if force then
			Print("No arrow inside a dungeon - the game hides your position there.")
		end
		return
	end
	if not force and lastRouted == db.index then
		return
	end
	local nav = step.nav
	if api.Navigate(OWNER, nav.map, nav.x, nav.y, nav.title) then
		lastRouted = db.index
	elseif force then
		Print("Shortest Path couldn't plan a route yet. Try again in a moment.")
	end
end

local function CancelRoute()
	local api = SPF()
	if api then
		api.Cancel(OWNER)
	end
	lastRouted = nil
end

---------------------------------------------------------------------------------------------------------------------
-- Secure button + temporary macro (protected: only changed out of combat)

local function SetTempMacro(action)
	local index = GetMacroIndexByName(MACRO_NAME)
	if not action then
		if index and index > 0 then
			DeleteMacro(index)
		end
		return
	end
	if index and index > 0 then
		EditMacro(index, MACRO_NAME, MACRO_ICON, action.body)
	else
		local ok = pcall(CreateMacro, MACRO_NAME, MACRO_ICON, action.body, true)
		if ok and GetMacroIndexByName(MACRO_NAME) > 0 then
			Print("Made a temporary character macro '" .. MACRO_NAME .. "'. Drag the guide's button (or the macro from /macro) to a bar if you like. It's deleted when the chain no longer needs it.")
		else
			Print("Couldn't create the temporary macro (character macro slots full?). Use the guide's button instead.")
		end
	end
end

local function UpdateSecure()
	if InCombatLockdown() then
		pendingSecure = true
		return
	end
	pendingSecure = false
	local step = CurrentStep()
	local action = step and step.action
	if action then
		actionButton:SetAttribute("type", "macro")
		actionButton:SetAttribute("macrotext", action.body)
		actionButton:SetText(action.label)
		actionButton:Show()
	else
		actionButton:SetAttribute("macrotext", nil)
		actionButton:Hide()
	end
	SetTempMacro(action)
end

---------------------------------------------------------------------------------------------------------------------
-- Display

-- The nearest capital to Silverpine differs by faction.
local function CityTip()
	if UnitFactionGroup("player") == "Horde" then
		return "|cff00ff00Nearest city: Undercity (under the ruins of Lordaeron), right next door - head north out of Silverpine into Tirisfal Glades.|r"
	end
	return "|cff00ff00City: Ironforge - take the flight from Southshore (Hillsbrad). Or, to save gold, take the free boat from Menethil Harbor to Darnassus. Set your Hearthstone at Southshore to get back quickly.|r"
end

local function Render()
	local step = CurrentStep()
	if not step then
		title:SetText("C's chain complete")
		body:SetText("All done. Enjoy the |cff0070ddRuby-Adorned Blade|r!\n\n|cff999999/ddg reset to start over, /ddg hide to close.|r")
		routeButton:Hide()
	else
		title:SetFormattedText("Part %d: %s  |cff999999(%d/%d)|r", step.part, PART_TITLES[step.part], db.index, #STEPS)
		body:SetText((step.text:gsub("{CITY}", CityTip)))
		routeButton:SetShown(step.nav ~= nil and SPF() ~= nil)
	end
	-- The secure action button makes this frame protected: size and visibility only change out of combat.
	if InCombatLockdown() then
		pendingSecure = true
		return
	end
	local height = 70 + body:GetStringHeight() + (actionButton:IsShown() and 30 or 0)
	frame:SetHeight(math.max(110, height))
end

local function SetFrameShown(shown)
	if InCombatLockdown() then
		Print("Can't show or hide the panel in combat. Try again after the fight.")
		return
	end
	db.hidden = not shown
	frame:SetShown(shown)
	if shown then
		Render()
	end
end

local function SetIndex(index)
	index = math.max(1, math.min(#STEPS + 1, index))
	local changed = index ~= db.index
	db.index = index
	if changed then
		lastRouted = nil
		if index > #STEPS then
			CancelRoute()
		end
	end
	UpdateSecure()
	Render()
	if changed then
		Route(false)
	end
end

local function Update()
	updateQueued = false
	if not db then
		return
	end
	local auto = AutoIndex()
	if auto > db.index then
		SetIndex(auto)
	else
		Render()
	end
end

local function QueueUpdate()
	if not updateQueued then
		updateQueued = true
		C_Timer.After(0.3, Update)
	end
end

local function SavePosition()
	local point, _, relativePoint, x, y = frame:GetPoint(1)
	db.point = { point, relativePoint, x, y }
end

local function CreateUI()
	frame = CreateFrame("Frame", "DeadDropGuideFrame", UIParent, "BackdropTemplate")
	frame:SetSize(320, 140)
	frame:SetFrameStrata("MEDIUM")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", function(self)
		if not InCombatLockdown() then
			self:StartMoving()
		end
	end)
	frame:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		SavePosition()
	end)
	frame:SetBackdrop({
		bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
		edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		tile = true, tileSize = 16, edgeSize = 14,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	frame:SetBackdropColor(0.05, 0.05, 0.08, 0.9)
	frame:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
	if db.point then
		frame:SetPoint(db.point[1], UIParent, db.point[2], db.point[3], db.point[4])
	else
		frame:SetPoint("RIGHT", UIParent, "RIGHT", -250, 100)
	end

	title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOPLEFT", 10, -10)
	title:SetPoint("TOPRIGHT", -30, -10)
	title:SetJustifyH("LEFT")

	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT", 2, 2)
	close:SetScript("OnClick", function()
		SetFrameShown(false)
		if db.hidden then
			Print("Hidden. /ddg to show it again.")
		end
	end)

	body = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	body:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
	body:SetWidth(300)
	body:SetJustifyH("LEFT")
	body:SetJustifyV("TOP")
	body:SetSpacing(2)

	actionButton = CreateFrame("Button", "DeadDropGuideActionButton", frame, "SecureActionButtonTemplate, UIPanelButtonTemplate")
	actionButton:SetSize(200, 24)
	actionButton:SetPoint("BOTTOMLEFT", 10, 38)
	actionButton:RegisterForClicks("AnyUp", "AnyDown")
	actionButton:RegisterForDrag("LeftButton")
	actionButton:SetScript("OnDragStart", function()
		if not InCombatLockdown() and GetMacroIndexByName(MACRO_NAME) > 0 then
			PickupMacro(MACRO_NAME)
		end
	end)
	actionButton:Hide()

	local prev = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	prev:SetSize(28, 22)
	prev:SetPoint("BOTTOMLEFT", 10, 10)
	prev:SetText("<")
	prev:SetScript("OnClick", function() SetIndex(db.index - 1) end)

	local nextButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	nextButton:SetSize(28, 22)
	nextButton:SetPoint("LEFT", prev, "RIGHT", 4, 0)
	nextButton:SetText(">")
	nextButton:SetScript("OnClick", function() SetIndex(db.index + 1) end)

	routeButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	routeButton:SetSize(90, 22)
	routeButton:SetPoint("BOTTOMRIGHT", -10, 10)
	routeButton:SetText("Arrow")
	routeButton:SetScript("OnClick", function() Route(true) end)
end

---------------------------------------------------------------------------------------------------------------------
-- Events and slash command

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event)
	if event == "PLAYER_LOGIN" then
		local _, class = UnitClass("player")
		if class ~= "ROGUE" then
			return
		end
		DeadDropGuideCharDB = DeadDropGuideCharDB or {}
		db = DeadDropGuideCharDB
		db.index = db.index or 1
		db.letters = db.letters or {}
		letters = db.letters
		CreateUI()
		db.index = math.max(db.index, AutoIndex())
		if (db.hidden or db.index > #STEPS) and not InCombatLockdown() then
			frame:Hide()
		end
		UpdateSecure()
		Render()
		for _, e in ipairs({
			"BAG_UPDATE_DELAYED", "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "PLAYER_ENTERING_WORLD",
			"ZONE_CHANGED_NEW_AREA", "PLAYER_REGEN_ENABLED", "PLAYER_LEVEL_UP", "PLAYER_EQUIPMENT_CHANGED",
			"MAIL_INBOX_UPDATE",
		}) do
			self:RegisterEvent(e)
		end
	elseif event == "MAIL_INBOX_UPDATE" then
		-- A letter from C after a turn-in is the payment letter for that job.
		for i = 1, GetInboxNumItems() do
			local _, _, sender = GetInboxHeaderInfo(i)
			if canaccessvalue(sender) and type(sender) == "string" and sender:match("^%s*C%.?%s*$") then
				if Done(Q_EYE) then
					letters.eye = true
				elseif Done(Q_HORN) then
					letters.horn = true
				end
			end
		end
		QueueUpdate()
	elseif event == "PLAYER_REGEN_ENABLED" then
		if pendingSecure then
			UpdateSecure()
			Render()
		end
	elseif event == "PLAYER_ENTERING_WORLD" or event == "ZONE_CHANGED_NEW_AREA" then
		QueueUpdate()
		-- Shortest Path needs a moment after loading screens before it can plan.
		lastRouted = nil
		C_Timer.After(3, function() Route(false) end)
	else
		QueueUpdate()
	end
end)

-- Minimap addon compartment entry (the drop-down on the minimap): toggles the panel.
function DeadDropGuide_OnAddonCompartmentClick()
	if not db then
		Print("Only loads on Rogues.")
		return
	end
	SetFrameShown(not frame:IsShown())
end

SLASH_DEADDROPGUIDE1 = "/ddg"
SlashCmdList.DEADDROPGUIDE = function(msg)
	if not db then
		Print("Only loads on Rogues.")
		return
	end
	local cmd, arg = (msg or ""):lower():match("^(%S*)%s*(.-)$")
	if cmd == "" or cmd == "show" then
		SetFrameShown(true)
	elseif cmd == "hide" then
		SetFrameShown(false)
	elseif cmd == "reset" then
		db.index = 1
		SetIndex(AutoIndex())
		SetFrameShown(true)
	elseif cmd == "step" and tonumber(arg) then
		SetIndex(tonumber(arg))
	elseif cmd == "arrow" or cmd == "route" then
		Route(true)
	elseif cmd == "clear" then
		CancelRoute()
		if InCombatLockdown() then
			Print("Leave combat first.")
		else
			SetTempMacro(nil)
			Print("Arrow cleared and temporary macro deleted.")
		end
	else
		Print("/ddg [show | hide | reset | step N | arrow | clear]")
	end
end
