-- ===========================
-- SimpleClassicThreatNameplates-TBC
-- ===========================

-- === Color Schemes ===
local colorSchemes = {
	tank = {
		[0] = {1, 0, 0},			-- red // no aggro // Blizzard: not tanking anything
		[1] = {1, 0, 0},            -- red // No aggro // Blizzard: not tanking, higher threat than tank
		[2] = {1, 0.50196078431373, 0},        	-- orange // Close to losing aggro // Blizzard: insecurely tanking, another unit have higher threat but not tanking {1, 0.502, 0}
		[3] = {1, 1, 0},      		-- yellow // Starting to lose aggro // Blizzard: securely tanking, highest threat {1, 1, 0}
		[4] = {0, 0, 1},            -- blue // Off-tank has aggro
		[5] = {0, 1, 0},       		-- green // Aggro
		[6] = {0, 0.659, 0.667},  	-- cyan // Pet tanking
		[7] = {0, 1, 0}				-- always green, helper color for the case when off-tank color is disabled
	},
	dps = {
		[0] = {0, 1, 0},			-- green // not tanking anything
		[1] = {1, 1, 0},			-- yellow // gaining aggro// Blizzard: not tanking, higher threat than tank
		[2] = {1, 0, 0},			-- red // aggro
		[3] = {1, 0, 0},			-- red // aggro
		[4] = {0, 0, 1},			-- blue // Off-tank has aggro
		[5] = {1, 0, 0},			-- red // aggro
		[6] = {0, 0.659, 0.667},	-- cyan // Pet tanking
		[7] = {0, 1, 0}				-- always green, helper color for the case when off-tank color is disabled
	}
}

-- === Compatibility Helpers (TBC + Classic Era) ===
local unpack = unpack or table.unpack
local IsInRaidCompat = IsInRaid or function()
	return (GetNumRaidMembers and GetNumRaidMembers() or 0) > 0
end
local IsInGroupCompat = IsInGroup or function()
	return IsInRaidCompat() or ((GetNumPartyMembers and GetNumPartyMembers() or 0) > 0)
end
local function GetNumSubgroupMembersCompat()
	if GetNumSubgroupMembers then
		return GetNumSubgroupMembers()
	end
	return (GetNumPartyMembers and GetNumPartyMembers() or 0)
end
local function GetNumGroupMembersCompat()
	if GetNumGroupMembers then
		return GetNumGroupMembers()
	end
	local raidMembers = GetNumRaidMembers and GetNumRaidMembers() or 0
	if raidMembers > 0 then
		return raidMembers
	end
	local partyMembers = GetNumPartyMembers and GetNumPartyMembers() or 0
	return partyMembers + (partyMembers > 0 and 1 or 0)
end

local function IsForbiddenFrame(frame)
	return frame and frame.IsForbidden and frame:IsForbidden()
end

local function GetNamePlatesCompat()
	if C_NamePlate and C_NamePlate.GetNamePlates then
		return C_NamePlate.GetNamePlates()
	end
	return {}
end

local function AbbreviateNumbersCompat(value)
	if AbbreviateNumbers then
		return AbbreviateNumbers(value)
	end
	local absValue = math.abs(value)
	if absValue >= 1000000 then
		local n = math.floor((value / 1000000) * 10 + 0.5) / 10
		return (("%0.1fm"):format(n)):gsub("%.0m$", "m")
	elseif absValue >= 1000 then
		local n = math.floor((value / 1000) * 10 + 0.5) / 10
		return (("%0.1fk"):format(n)):gsub("%.0k$", "k")
	end
	return tostring(value)
end

local function ForEachNameplateUnitFrame(callback)
	if type(callback) ~= "function" then
		return
	end
	for _, plate in ipairs(GetNamePlatesCompat()) do
		local uf = plate and plate.UnitFrame
		if uf and not IsForbiddenFrame(uf) then
			callback(uf)
		end
	end
end

local function HookIfPresent(functionName, handler)
	if type(_G[functionName]) == "function" then
		hooksecurefunc(functionName, handler)
	end
end

-- === Apply Default Blizzard Nameplate CVARs ===
local function applyBlizzardDefaultsForNameplates()
	local cvars = {
		nameplateOtherTopInset = 0.08,
		nameplateOverlapH = 0.8,
		nameplateOverlapV = 1.1,
		NameplatePersonalHideDelayAlpha = 0.45,
		NameplatePersonalHideDelaySeconds = 3.0,
		NameplatePersonalShowAlways = 0,
		NameplatePersonalShowInCombat = 1,
		NameplatePersonalShowWithTarget = 0,
		nameplateSelectedAlpha = 1.0,
		nameplateSelectedScale = 1.0,
		nameplateSelfAlpha = 0.75,
		nameplateSelfBottomInset = 0.2,
		nameplateSelfScale = 1.0,
		nameplateClassResourceTopInset = 0.03,
		nameplateGameObjectMaxDistance = 30,
		nameplateGlobalScale = 1.0,
		nameplateHideHealthAndPower = 0,
		NamePlateHorizontalScale = 1.0,
		nameplateLargeBottomInset = 0.15,
		nameplateLargerScale = 1.2,
		nameplateLargeTopInset = 0.1,
		nameplateMaxAlpha = 1.0,
		nameplateMaxAlphaDistance = 40,
		nameplateMaxDistance = 20,
		NamePlateMaximumClassificationScale = 1.25,
		nameplateMaxScale = 1.0,
		nameplateMaxScaleDistance = 10,
		nameplateMinAlpha = 1.0,
		nameplateMinAlphaDistance = 10,
		nameplateMinScale = 1.0,
		nameplateMinScaleDistance = 10,
		nameplateMotionSpeed = 0.025,
		nameplateOccludedAlphaMult = 1.0,
		nameplateOtherAtBase = 0,
		nameplateOtherBottomInset = 0.1
	}
	for k, v in pairs(cvars) do
		SetCVar(k, v)
	end
end

-- === Default Config ===
local defaultConfig = {
	secureThreatValue = 10000,
	colorvariant = 1,
	colornameplates = true,
	showNegativeSymbol = true,
	petColorChange = false,
	offtankColorChange = false,
	showThreatNumberNameplate = {
		solo = false,
		pet = true,
		group = true,
		raid = true
	},
	showTheatValues = true,
	nameplatemotion = 2,
	loginmessage = false,
	colorthreatvalues = true
}

-- === Helpers ===
local function DeepCopy(src)
	local dest = {}
	for k, v in pairs(src) do
		dest[k] = type(v) == "table" and DeepCopy(v) or v
	end
	return dest
end

local function InitConfig()
	if not SimpleClassicThreatNameplatesConfig then
		SimpleClassicThreatNameplatesConfig = DeepCopy(defaultConfig)
	else
		for k, v in pairs(defaultConfig) do
			if type(v) == "table" then
				SimpleClassicThreatNameplatesConfig[k] = SimpleClassicThreatNameplatesConfig[k] or {}
				for subk, subv in pairs(v) do
					if SimpleClassicThreatNameplatesConfig[k][subk] == nil then
						SimpleClassicThreatNameplatesConfig[k][subk] = subv
					end
				end
			elseif SimpleClassicThreatNameplatesConfig[k] == nil then
				SimpleClassicThreatNameplatesConfig[k] = v
			end
		end
	end

	if SimpleClassicThreatNameplatesConfig.nameplatemotion ~= 3 then
		SetCVar("nameplateMotion", SimpleClassicThreatNameplatesConfig.nameplatemotion - 1)
	end
end

-- Converts RGB (0–1) + text into a WoW colorized string with full alpha
local function ColorizeText(rgb, text)
    local r = math.floor(rgb[1] * 255 + 0.5)
    local g = math.floor(rgb[2] * 255 + 0.5)
    local b = math.floor(rgb[3] * 255 + 0.5)
    return string.format("|cFF%02X%02X%02X%s|r", r, g, b, text)
end

-- === UI Builder ===
local function BuildConfigUI()
	local config = SimpleClassicThreatNameplatesConfig
	local frameTemplate = BackdropTemplateMixin and "BackdropTemplate" or nil
	local frame = CreateFrame("Frame", "SCTNPConfigFrame", UIParent, frameTemplate)
	frame:SetSize(360, 570)
	frame:SetPoint("CENTER")
	if frame.SetBackdrop then
		frame:SetBackdrop({
			bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
			edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
			edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 }
		})
	end
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetScript("OnHide", function()
		if config.nameplatemotion ~= 3 and not InCombatLockdown() then
			SetCVar("nameplateMotion", config.nameplatemotion - 1)
		elseif config.nameplatemotion ~= 3 then
			-- Queue the CVar change for after combat
			local combatFrame = CreateFrame("Frame")
			combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
			combatFrame:SetScript("OnEvent", function()
				SetCVar("nameplateMotion", config.nameplatemotion - 1)
				combatFrame:UnregisterAllEvents()
			end)
		end
	end)
	frame:Hide()

	local yOffset = -30
	local function AddLabel(text)
		local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		label:SetPoint("TOPLEFT", 20, yOffset)
		label:SetText(text)
		yOffset = yOffset - 20
	end
	
	local function AddIntro(introText)
		local intro = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		intro:SetPoint("TOPLEFT", 20, yOffset)
		intro:SetText(introText)
		intro:SetJustifyH("LEFT")
		yOffset = yOffset - 20
	end

	local function AddCheckbox(text, configKey, subKey, xOffset, deltaY)
		local cb = CreateFrame("CheckButton", nil, frame, "ChatConfigCheckButtonTemplate")
		cb:SetPoint("TOPLEFT", xOffset or 20, (deltaY ~= nil) and yOffset+deltaY or yOffset)
		cb.Text:SetText(text)
		cb:SetScript("OnClick", function(self)
			if InCombatLockdown() then
				print("Cannot change settings during combat. Change will apply after combat.")
					local function ApplyChange()
						if subKey then
							config[configKey][subKey] = self:GetChecked()
						else
							config[configKey] = self:GetChecked()
						end
						ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
					end
				local combatFrame = CreateFrame("Frame")
				combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
				combatFrame:SetScript("OnEvent", function()
					ApplyChange()
					combatFrame:UnregisterAllEvents()
				end)
				return
			end
				if subKey then
					config[configKey][subKey] = self:GetChecked()
				else
					config[configKey] = self:GetChecked()
				end
				ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
			end)
		if subKey then
			cb:SetChecked(config[configKey][subKey])
		else
			cb:SetChecked(config[configKey])
		end
		yOffset = yOffset + ((deltaY ~= nil) and deltaY or 0) - 30
	end

	local function AddDropdown(labelText, introText, configKey, options, tooltipText)
		AddLabel(labelText)
		if introText and introText ~= "" then AddIntro(introText) end
		
		local dropdownName = "SCTNP_Dropdown_" .. configKey
		local dropdown = CreateFrame("Frame", dropdownName, frame, "UIDropDownMenuTemplate")
		dropdown:SetPoint("TOPLEFT", 20, yOffset)
		
		-- Tooltip handlers
		local button = _G[dropdown:GetName().."Button"]
		button:HookScript("OnEnter", function()
			GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
			GameTooltip:SetText(tooltipText or labelText, 1, 1, 1, true)
		end)
		button:HookScript("OnLeave", function()
			GameTooltip:Hide()
		end)

		UIDropDownMenu_Initialize(dropdown, function(_, level)
			for _, opt in ipairs(options) do
				local info = UIDropDownMenu_CreateInfo()
				info.text = opt.text
				info.value = opt.value
				info.func = function()
					if InCombatLockdown() then
						print("Cannot change settings during combat. Change will apply after combat.")
							local function ApplyChange()
								UIDropDownMenu_SetSelectedValue(dropdown, opt.value)
								config[configKey] = opt.value
								ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
							end
						local combatFrame = CreateFrame("Frame")
						combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
						combatFrame:SetScript("OnEvent", function()
							ApplyChange()
							combatFrame:UnregisterAllEvents()
						end)
						return
					end
						UIDropDownMenu_SetSelectedValue(dropdown, opt.value)
						config[configKey] = opt.value
						ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
					end
					UIDropDownMenu_AddButton(info, level)
				end
			end)
		UIDropDownMenu_SetSelectedValue(dropdown, config[configKey])
		yOffset = yOffset - 40
	end

	local function AddSlider(labelText, configKey, minVal, maxVal, step)
		local slider = CreateFrame("Slider", nil, frame, "OptionsSliderTemplate")
			slider:SetWidth(300)
			slider:SetMinMaxValues(minVal, maxVal)
			slider:SetValueStep(step)
			if slider.SetObeyStepOnDrag then
				slider:SetObeyStepOnDrag(true)
			end
		slider:SetPoint("TOPLEFT", 20, yOffset-20)
		slider:SetValue(config[configKey])

		local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		label:SetPoint("TOPLEFT", slider, "TOPLEFT", 0, 20)
		label:SetText(labelText .. ": " .. config[configKey])

		-- Shared combat frame and state for debouncing
		local combatFrame = CreateFrame("Frame")
		local pendingValue = nil
		local hasPrintedWarning = false

		slider:SetScript("OnValueChanged", function(_, value)
			local val = math.floor(value)
			if InCombatLockdown() then
				if not hasPrintedWarning then
					print("Cannot change settings during combat. Change will apply after combat.")
					hasPrintedWarning = true
				end
				-- Store the latest value and update label immediately
				pendingValue = val
				label:SetText(labelText .. ": " .. val .. " (pending)")
				-- Register the event only once
				if not combatFrame:GetScript("OnEvent") then
					combatFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
					combatFrame:SetScript("OnEvent", function()
							if pendingValue then
								config[configKey] = pendingValue
								label:SetText(labelText .. ": " .. pendingValue)
								ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
							end
						combatFrame:UnregisterAllEvents()
						combatFrame:SetScript("OnEvent", nil)
						pendingValue = nil
						hasPrintedWarning = false
					end)
				end
				return
			end
			-- Non-combat: apply immediately
				config[configKey] = val
				label:SetText(labelText .. ": " .. val)
				ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
			end)

		yOffset = yOffset - 60
	end

	-- UI Elements
	AddLabel("Enable/Disable Features")
	AddCheckbox("Show Threat Values", "showTheatValues")
	AddCheckbox("Color Healthbars", "colornameplates", nil, 180, 30)
	
	local tooltipTextColors = "TANK: \n"
	.. ColorizeText(colorSchemes.tank[5], "Green: ") .. "Securely tanking, highest threat > Secure Threat Value\n"
	.. ColorizeText(colorSchemes.tank[3], "Yellow: ") .. "Securely tanking, highest threat\n"
	.. ColorizeText(colorSchemes.tank[2], "Orange: ") .. "Insecurely, another unit has higher threat but not tanking\n"
	.. ColorizeText(colorSchemes.tank[1], "Red: ") .. "Not tanking\n\n"
	.. "DPS/HEALER: \n"
	.. ColorizeText(colorSchemes.dps[0], "Green: ") .. "No aggro\n"
	.. ColorizeText(colorSchemes.dps[1], "Yellow: ") .. "Not tanking, you have higher threat than tank\n"
	.. ColorizeText(colorSchemes.dps[2], "Red: ") .. "Aggro\n\n"
	.. "OPTIONAL: \n"
	.. ColorizeText(colorSchemes.tank[4], "Blue: ") .. "MAINTANK/MAINASSIST tanking\n"
	.. ColorizeText(colorSchemes.tank[6], "Cyan: ") .. "Pet is tanking\n"

	local introTextColors = "For explanation see tooltip!"

	--local introTextColors = " between"
	AddDropdown("Role / Colors (Healtbar + Threat Value)", introTextColors, "colorvariant", {
		{ text = "Tank", value = 1 },
		{ text = "DPS / Healer", value = 2 }
	}, tooltipTextColors)
	AddCheckbox("Separate Color for MAINTANK/MAINASSIST (blue)", "offtankColorChange")
	AddCheckbox("Separate Color for Pet Aggro (cyan)", "petColorChange")
	
	AddLabel("Threat Values: Options")
	AddCheckbox("Color Threat Value", "colorthreatvalues")
	AddCheckbox("Threat Value +/- prefix", "showNegativeSymbol", nil, 180, 30)

	AddLabel("Threat Values: Show in these situations")
	AddCheckbox("  Solo", "showThreatNumberNameplate", "solo")
	AddCheckbox("  Pet", "showThreatNumberNameplate", "pet")
	AddCheckbox("  Group", "showThreatNumberNameplate", "group", 180, 60)
	AddCheckbox("  Raid", "showThreatNumberNameplate", "raid", 180)

	AddSlider("Secure Threat Value", "secureThreatValue", 1000, 20000, 500)
	
	AddLabel("Additional options")
	AddCheckbox("Show addon login message", "loginmessage")
	
	AddDropdown("Nameplate Motion", "", "nameplatemotion", {
		{ text = "Overlapping", value = 1 },
		{ text = "Stacking", value = 2 },
		{ text = "UI Settings", value = 3 }
	})

	local resetAddonBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	resetAddonBtn:SetSize(140, 24)
	resetAddonBtn:SetPoint("BOTTOM", -80, 20)
	resetAddonBtn:SetText("Reset Addon Defaults")
	resetAddonBtn:SetScript("OnClick", function()
		SimpleClassicThreatNameplatesConfig = DeepCopy(defaultConfig)
		ReloadUI()
	end)

	local resetCvarsBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	resetCvarsBtn:SetSize(160, 24)
	resetCvarsBtn:SetPoint("BOTTOM", 80, 20)
	resetCvarsBtn:SetText("Reset Nameplate CVARs")
	resetCvarsBtn:SetScript("OnClick", function()
		applyBlizzardDefaultsForNameplates()
		ReloadUI()
	end)

	local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	closeBtn:SetPoint("TOPRIGHT", -4, -4)

	SLASH_SCTNP1 = "/sctnp"
	SlashCmdList["SCTNP"] = function()
		frame:SetShown(not frame:IsShown())
	end
end

-- === On Login Init ===
local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function()
	InitConfig()
	BuildConfigUI()
	-- Force initial nameplate threat/color update after login/reload
	C_Timer.After(0.5, function()
		ForEachNameplateUnitFrame(CompactUnitFrame_UpdateHealthColor)
	end)
	
	if SimpleClassicThreatNameplatesConfig.loginmessage then
		print("|cff00ff00SimpleClassicThreatNameplates-TBC loaded.|r Type |cffffff00/sctnp|r to open config.")
	end
end)

-- === Threat Display Logic ===
local function showThreatLabelActive()
	local cfg = SimpleClassicThreatNameplatesConfig or defaultConfig
	local inGroup, inRaid, hasPet = IsInGroupCompat(), IsInRaidCompat(), UnitExists("pet")
	return cfg.showTheatValues and ((cfg.showThreatNumberNameplate.solo and not inGroup and not inRaid and not hasPet)
		or (cfg.showThreatNumberNameplate.pet and hasPet)
		or (cfg.showThreatNumberNameplate.group and inGroup and not inRaid)
		or (cfg.showThreatNumberNameplate.raid and inRaid))
end

-- === Group Iteration Helper ===
local function IterateGroupMembers(reversed, forceParty)
	local unit = (not forceParty and IsInRaidCompat()) and "raid" or "party"
	local numGroupMembers = (forceParty and GetNumSubgroupMembersCompat() or GetNumGroupMembersCompat()) - (unit == "party" and 1 or 0)
	local i = reversed and numGroupMembers or (unit == "party" and 0 or 1)
	return function()
		local ret
		if i == 0 and unit == "party" then
			ret = "player"
		elseif i <= numGroupMembers and i > 0 then
			ret = unit .. i
		end
		i = i + (reversed and -1 or 1)
		return ret
	end
end

-- === Threat Calculation ===
local function ThreatFunc(unit)
	if type(UnitDetailedThreatSituation) ~= "function" or type(UnitThreatSituation) ~= "function" then
		return nil, nil, nil, nil
	end
    local topThreats = {}
    for member in IterateGroupMembers() do
        for _, unitID in ipairs({member, member .. "pet"}) do
            if UnitExists(unitID) and UnitCanAttack("player", unit) then
                local threat = select(5, UnitDetailedThreatSituation(unitID, unit))
                local status = UnitThreatSituation(unitID, unit)
                if threat and status then
                    topThreats[#topThreats + 1] = { unitID, threat }
                end
            end
        end
    end
    table.sort(topThreats, function(a, b) return a[2] > b[2] end)
    return topThreats[1] and topThreats[1][1], topThreats[1] and topThreats[1][2],
           topThreats[2] and topThreats[2][1], topThreats[2] and topThreats[2][2]
end

local function ThreatStatus(unit)
	local cfg = SimpleClassicThreatNameplatesConfig or defaultConfig
	if type(UnitDetailedThreatSituation) ~= "function" then
		return nil, nil
	end
	local isTanking, threatStatus, _, _, threatValue = UnitDetailedThreatSituation("player", unit)
	-- Special Case: DPS/Healer mode and threatStatus 1
	-- in this case multiple DPS/Healer can be above tanks on the threat table
	-- only color, if PLAYER is target
	if (cfg.colorvariant == 2) and (threatStatus == 1) and not UnitIsUnit(unit .. "target", "player") then
		--print("Special Case")
		threatStatus = 0
	end
	
	threatValue = (threatValue or 0) / 100
	local firstUnit, firstThreat, _, secondThreat = ThreatFunc(unit)
	
	firstThreat, secondThreat = (firstThreat or 0) / 100, (secondThreat or 0) / 100
	local displayValue = threatValue - (isTanking and secondThreat or firstThreat)
	local displayedValue = cfg.showNegativeSymbol and math.floor(displayValue) or math.abs(math.floor(displayValue))
	local petIsTanking = firstUnit and UnitIsUnit(firstUnit, "pet")
	if isTanking and math.abs(displayValue) > cfg.secureThreatValue then
		threatStatus = 5
	elseif firstUnit and UnitExists(firstUnit) and not UnitIsUnit(firstUnit, "player")
		and GetPartyAssignment and GetPartyAssignment("MAINTANK", firstUnit) then
		--threatStatus = 4
		threatStatus = cfg.offtankColorChange and 4 or 7
	elseif petIsTanking and cfg.petColorChange then
		threatStatus = 6
	end
	
	--print(unit.." - "..tostring(threatStatus))
	return threatStatus, displayedValue
end

local function ColorFunc(threatStatus)
	local cfg = SimpleClassicThreatNameplatesConfig or defaultConfig
	local schemeKey = (cfg.colorvariant == 2) and "dps" or "tank"
	local scheme = colorSchemes[schemeKey] or colorSchemes.tank
	return scheme[threatStatus] or {1, 0, 0}
end

-- === Nameplate Threat Update ===
local function CUF_UpdateHealthColorOverride(self)
	local cfg = SimpleClassicThreatNameplatesConfig or defaultConfig
	local unit = self.displayedUnit or self.unit

	if not UnitIsPlayer(unit) and UnitCanAttack("player", unit) then
		local threatStatus, displayValue = ThreatStatus(unit)
		local color = ColorFunc(threatStatus)
		if not self.threatText then
			self.threatText = self:CreateFontString(nil, "OVERLAY")
			self.threatText:SetFont("Fonts\\FRIZQT__.TTF", 14, "OUTLINE")
			self.threatText:SetPoint("LEFT", self.healthBar, "RIGHT", 25, 0)
			self.threatText:SetJustifyH("LEFT")
		end
		if threatStatus and displayValue then
			--threatStatus = min(1, threatStatus)
				local textValue
				if displayValue < 0 then
					textValue = "-" .. AbbreviateNumbersCompat(math.abs(displayValue))
				elseif displayValue > 0 then
					local prefix = cfg.showNegativeSymbol and "+" or ""
					textValue = prefix .. AbbreviateNumbersCompat(displayValue)
			else
				textValue = "!!!"
			end
			self.threatText:SetText(textValue)
			if cfg.colorthreatvalues then
				self.threatText:SetTextColor(unpack(color))
			end
			if showThreatLabelActive() then
				self.threatText:Show()
			end
				if cfg.colornameplates then
					self.healthBar:SetStatusBarColor(unpack(color))
					self.healthBar.r, self.healthBar.g, self.healthBar.b = unpack(color)
				end
			return true
		else
			if self.threatText then
				self.threatText:Hide()
			end
		end
	end
	if self.threatText then
		self.threatText:Hide()
	end
	return false
end

-- === Hooks ===
-- Paint after Blizzard updates the health color; only touch nameplates
HookIfPresent("CompactUnitFrame_UpdateHealthColor", function(self)
    if not self or IsForbiddenFrame(self) then return end
    local unit = self.displayedUnit or self.unit
    if not unit or not string.find(unit, "nameplate", 1, true) then return end

    local cfg = SimpleClassicThreatNameplatesConfig or defaultConfig
    if showThreatLabelActive() or cfg.colornameplates then
        CUF_UpdateHealthColorOverride(self)
	end
end)

HookIfPresent("CompactUnitFrame_UpdateUnitEvents", function(self)
	if IsForbiddenFrame(self) then return end
	if not self.unit or not string.find(self.unit, "nameplate", 1, true) then return end -- Only nameplates
	self:RegisterUnitEvent("UNIT_THREAT_LIST_UPDATE", self.unit,
		self.unit ~= self.displayedUnit and self.displayedUnit or nil)
	self:RegisterUnitEvent("UNIT_THREAT_SITUATION_UPDATE", self.unit,
		self.unit ~= self.displayedUnit and self.displayedUnit or nil)
	self:RegisterEvent("PLAYER_TARGET_CHANGED") -- NEW: Update threat when target changes
end)

HookIfPresent("CompactUnitFrame_OnEvent", function(self, event, ...)
	if IsForbiddenFrame(self) then return end
	if not self.unit or not string.find(self.unit, "nameplate", 1, true) then return end -- Only nameplates
	if event == "PLAYER_TARGET_CHANGED" then
		CompactUnitFrame_UpdateHealthColor(self)
	elseif (event == "UNIT_THREAT_LIST_UPDATE" or event == "UNIT_THREAT_SITUATION_UPDATE")
		and ((...) == self.unit or (...) == self.displayedUnit) then
		CompactUnitFrame_UpdateHealthColor(self)
	end
end)
