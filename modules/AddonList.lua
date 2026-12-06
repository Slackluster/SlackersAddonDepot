------------------------------------------
-- Slacker's Addon Depot: AddonList.lua --
------------------------------------------

local appName, app = ...
local api = app.api
local L = app.locales

-------------
-- ON LOAD --
-------------

app.Event:Register("ADDON_LOADED", function(addOnName, containsBindings)
	if addOnName ~= appName then return end

	app.Flag.Changed = {}
	app.Flag.Search = ""

	app:CreateAddonList()
	app:HookGameMenu()
end)

----------------
-- ADDON LIST --
----------------

function app:CreateAddonList()
	app.AddonListFrame = CreateFrame("Frame", "SlackersAddonDepotAddonList", UIParent, "DefaultPanelTemplate")
	app.AddonListFrame:SetSize(600, 600)
	app.AddonListFrame:SetPoint("CENTER")
	app.AddonListFrame:SetFrameStrata("HIGH")
	app.AddonListFrame:EnableMouse(true)
	app.AddonListFrame:SetMovable(true)
	app.AddonListFrame:RegisterForDrag("LeftButton")
	app.AddonListFrame:SetClampedToScreen(true)
	local inset = 300
	app.AddonListFrame:SetClampRectInsets(app.AddonListFrame:GetWidth()-inset, -(app.AddonListFrame:GetWidth()-inset), -(app.AddonListFrame:GetHeight()-inset), app.AddonListFrame:GetHeight()-inset)
	app.AddonListFrame:Hide()
	table.insert(UISpecialFrames, "SlackersAddonDepotAddonList")
	app.AddonListFrame:SetScript("OnMouseDown", function() app.AddonListFrame:SetToplevel(true) end)
	app.AddonListFrame:SetScript("OnDragStart", function() app:StartMoving() end)
	app.AddonListFrame:SetScript("OnDragStop", function()	app:StopMoving() end)

	app.AddonListFrame.TitleContainer.TitleText:SetText(app.NameLong)
	app.AddonListFrame.CloseButton = CreateFrame("Button", nil, app.AddonListFrame, "UIPanelCloseButtonDefaultAnchors")

	app.AddonListFrame.SettingsButton = CreateFrame("Button", nil, app.AddonListFrame, "UIPanelCloseButton")
	app.AddonListFrame.SettingsButton:SetPoint("TOPRIGHT", app.AddonListFrame.CloseButton, "TOPLEFT", -2, 0)
	app.AddonListFrame.SettingsButton:SetNormalTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.SettingsButton:GetNormalTexture():SetTexCoord(112/256, 148/256, 1/128, 39/128)
	app.AddonListFrame.SettingsButton:SetDisabledTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.SettingsButton:GetDisabledTexture():SetTexCoord(112/256, 148/256, 41/128, 79/128)
	app.AddonListFrame.SettingsButton:SetPushedTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.SettingsButton:GetPushedTexture():SetTexCoord(112/256, 148/256, 81/128, 119/128)
	app.AddonListFrame.SettingsButton:SetScript("OnClick", function()
		app:OpenSettings()
	end)
	app.AddonListFrame.SettingsButton:SetScript("OnEnter", function(self)
		GameTooltip:ClearLines()
		GameTooltip:SetOwner(self)
		GameTooltip:AddLine(L.OPEN_SETTINGS)
		GameTooltip:Show()
	end)
	app.AddonListFrame.SettingsButton:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	app.AddonListFrame.List = CreateFrame("Frame", nil, app.AddonListFrame, "InsetFrameTemplate")
	app.AddonListFrame.List:SetPoint("TOPLEFT", app.AddonListFrame, 10, -54)
	app.AddonListFrame.List:SetPoint("BOTTOMRIGHT", app.AddonListFrame, -6, 34)
	app.AddonListFrame.List.Background = app.AddonListFrame.List:CreateTexture(nil, "BACKGROUND")
	app.AddonListFrame.List.Background:SetAllPoints()
	app.AddonListFrame.List.Background:SetAtlas("CreditsScreen-Background-2")

	app.AddonListFrame.DeleteCharButton = CreateFrame("Button", nil, app.AddonListFrame, "UIPanelCloseButton")
	app.AddonListFrame.DeleteCharButton:SetPoint("TOPLEFT", 11, -26)
	app.AddonListFrame.DeleteCharButton:SetNormalTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.DeleteCharButton:GetNormalTexture():SetTexCoord(1/256, 37/256, 1/128, 39/128)
	app.AddonListFrame.DeleteCharButton:SetDisabledTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.DeleteCharButton:GetDisabledTexture():SetTexCoord(1/256, 37/256, 41/128, 79/128)
	app.AddonListFrame.DeleteCharButton:SetPushedTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\buttons.blp")
	app.AddonListFrame.DeleteCharButton:GetPushedTexture():SetTexCoord(1/256, 37/256, 81/128, 119/128)
	app.AddonListFrame.DeleteCharButton:SetScript("OnClick", function()
		StaticPopup_Show("SLACKERSADDONDEPOT_DELETECHARACTER")
	end)
	app.AddonListFrame.DeleteCharButton:SetScript("OnEnter", function(self)
		GameTooltip:ClearLines()
		GameTooltip:SetOwner(self)
		GameTooltip:AddLine(L.DELETE_CHARACTER)
		GameTooltip:Show()
	end)
	app.AddonListFrame.DeleteCharButton:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	local function charListGenerator(owner, rootDescription)
		local classSort = {}
		for i, class in ipairs(app.Classes) do
			classSort[class.classFile] = i
		end

		local function sortChars(tableName)
			if app.Settings.charListSort == 1 then
				table.sort(tableName, function(a, b)
					if a.name == b.name then
						return (a.realmNorm) < (b.realmNorm)
					end
					return a.name < b.name
				end)
			elseif app.Settings.charListSort == 2 then
				table.sort(tableName, function(a, b)
					local class1 = classSort[a.class] or 999
					local class2 = classSort[b.class] or 999
					if class1 ~= class2 then
						return class1 < class2
					end
					if a.name ~= b.name then
						return a.name < b.name
					end
            	return (a.realmNorm) < (b.realmNorm)
				end)
			end
		end

		local function addChars(table, realmSuffix)
			for _, char in ipairs(table) do
				local label
				if realmSuffix then
					label = "|c" .. char.classColor .. char.name .. "-" .. char.realmNorm
				else
					label = "|c" .. char.classColor .. char.name
				end
				rootDescription:CreateButton(label, function(data)
					owner:SetDefaultText("|c" .. char.classColor .. char.name .. "-" .. char.realmNorm)
					app.Flag.SelectedCharacter = char.guid
					app.Flag.Changed = {}
					app:UpdateAddonList()
				end)
			end
		end

		rootDescription:SetGridMode(MenuConstants.VerticalGridDirection)
		rootDescription:CreateButton(L.ALL, function(data)
			owner:SetDefaultText(L.ALL)
			app.Flag.SelectedCharacter = L.ALL
			app.Flag.Changed = {}
			app:UpdateAddonList()
		end)

		if app.Settings.charListRealm and app.Retail then
			local realms = {}
			local seen = {}
			for _, char in pairs(app.Data.Characters) do
				if not seen[char.realm] then
					table.insert(realms, { realm = char.realm, characters = {} })
					seen[char.realm] = true
				end
				for _, realm in ipairs(realms) do
					if realm.realm == char.realm then
						table.insert(realm.characters, char)
					end
				end
			end
			table.sort(realms, function(a, b) return a.realm < b.realm end)

			for _, realm in ipairs(realms) do
				sortChars(realm.characters)
				rootDescription:CreateTitle(realm.realm)
				addChars(realm.characters)
			end
		elseif app.Settings.charListRealm and app.Forever then
			local rulesets = {}
			local seen = {}
			for _, char in pairs(app.Data.Characters) do
				if not seen[char.ruleset] then
					table.insert(rulesets, { ruleset = char.ruleset, characters = {} })
					seen[char.ruleset] = true
				end
				for _, ruleset in ipairs(rulesets) do
					if ruleset.ruleset == char.ruleset then
						table.insert(ruleset.characters, char)
					end
				end

			end
			table.sort(rulesets, function(a, b) return a.ruleset < b.ruleset end)

			for _, ruleset in ipairs(rulesets) do
				sortChars(ruleset.characters)
				rootDescription:CreateTitle(L.RULESET[ruleset.ruleset])
				addChars(ruleset.characters)
			end
		else
			local characters = {}
			for _, char in pairs(app.Data.Characters) do
				table.insert(characters, char)
			end
			sortChars(characters)
			addChars(characters, app.Retail)
		end
	end
	app.AddonListFrame.CharListDropdown = CreateFrame("DropdownButton", nil, app.AddonListFrame, "WowStyle1DropdownTemplate")
	app.AddonListFrame.CharListDropdown:SetWidth(200)
	app.AddonListFrame.CharListDropdown:SetPoint("LEFT", app.AddonListFrame.DeleteCharButton, "RIGHT", 4, 0)

	local function isSelected(index)
		return app.Settings.headerStyle == index
	end
	local function setSelected(index)
		app.Settings.headerStyle = index
		app:UpdateAddonList()
	end
	local function listStyleGenerator(owner, rootDescription)
		rootDescription:CreateRadio(L.ALPHABETICAL, isSelected, setSelected, 1)
		rootDescription:CreateRadio(L.CATEGORIES, isSelected, setSelected, 2)
		rootDescription:CreateRadio(L.CATEGORIES_WIKI, isSelected, setSelected, 3)
		rootDescription:CreateRadio(L.ENABLESTATE, isSelected, setSelected, 4)
	end
	app.AddonListFrame.ListStyleDropdown = CreateFrame("DropdownButton", nil, app.AddonListFrame, "WowStyle1DropdownTemplate")
	app.AddonListFrame.ListStyleDropdown:SetWidth(120)
	app.AddonListFrame.ListStyleDropdown:SetPoint("TOPRIGHT", -7, -26)
	app.AddonListFrame.ListStyleDropdown:SetupMenu(listStyleGenerator)

	local function profilesGenerator(owner, rootDescription)
		local function makeProfileEntry(profileNo, profileInfo)
			local profileColor = ""
			if profileInfo.enabled == false then profileColor = "|cff9D9D9D" end
			local profile = rootDescription:CreateButton(profileColor .. profileInfo.name)
			if profileInfo.type == "Login" then
				profile:CreateButton(L.SET_LOAD_CONDITIONS, function()
					app.Flag.SelectedProfile = profileNo
					app.LoadConditionsPanel:Show()
				end)
			end
			profile:CreateButton(L.ENABLE_ADDONS, function()
				for i, addon in ipairs(app.Info.AddonList) do
					if profileInfo.addons[addon.name] then
						if addon.enabled ~= 2 then
							app.Flag.Changed[i] = true
						else
							app.Flag.Changed[i] = nil
						end
					end
				end
				app.AddonListFrame.SearchBar:SetText("")
				app:UpdateAddonList()
			end)
			local label
			if app.Flag.SelectedCharacter == "All" then
				label = L.ALL
			elseif app.Retail then
				label = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name .. "-" .. app.Data.Characters[app.Flag.SelectedCharacter].realmNorm
			else
				label = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name
			end
			profile:CreateButton(string.format(L.APPLY_PROFILE, label), function()
				app.Flag.Changed = {}
				for i, addon in ipairs(app.Info.AddonList) do
					if profileInfo.addons[addon.name] and addon.enabled ~= 2 then
						app.Flag.Changed[i] = true
					elseif not profileInfo.addons[addon.name] and addon.enabled ~= 0 then
						app.Flag.Changed[i] = false
					end
				end
				app.AddonListFrame.SearchBar:SetText("")
				app:UpdateAddonList()
			end)
			profile:CreateDivider()
			local addonCount = 0
			for name, _ in pairs(profileInfo.addons) do
				if app.Data.AddonHistory[name] then
					addonCount = addonCount + 1
				end
			end
			profile:CreateButton(string.format(L.SAVE_ADDONS, app.Flag.SelectedNo), function()
				profileInfo.addons = {}
				for i, state in pairs(app.Flag.Changed) do
					if state then
						profileInfo.addons[app.Info.AddonList[i].name] = { title = app.Info.AddonList[i].title }
					end
				end
				for i, addon in ipairs(app.Info.AddonList) do
					if addon.enabled == 2 and app.Flag.Changed[i] == nil then
						profileInfo.addons[addon.name] = { title = addon.title }
					end
				end
				if profileInfo.type == "Login" then
					app:ApplyLoadConditions(true)
				end
				app:UpdateAddonList()
			end)
			local addons = profile:CreateButton(L.ADDONS .. " (" .. addonCount .. ")")
			profile:CreateDivider()
			if profileInfo.type == "Login" then
				local function isSelected(index)
					if app.Data.Profiles[index].enabled == nil then app.Data.Profiles[index].enabled = true end
					return app.Data.Profiles[index].enabled
				end
				local function setSelected(index)
					if not app.Data.Profiles[index].enabled then
						app.Data.Profiles[index].enabled = true
					else
						app.Data.Profiles[index].enabled = false
					end
					app:ApplyLoadConditions(true)
				end
				profile:CreateCheckbox(L.ENABLE_PROFILE, isSelected, setSelected, profileNo)
			end
			profile:CreateButton(L.RENAME_PROFILE, function() StaticPopup_Show("SLACKERSADDONDEPOT_RENAMEPROFILE", nil, nil, profileNo) end)
			profile:CreateButton(L.DELETE_PROFILE, function() StaticPopup_Show("SLACKERSADDONDEPOT_DELETEPROFILE", nil, nil, profileNo) end)

			local addonsList = {}
			for name, addon in pairs(profileInfo.addons) do
				if app.Data.AddonHistory[name] then
					table.insert(addonsList, { name = name, title = addon.title })
				end
			end
			table.sort(addonsList, function(a, b) return a.title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") < b.title:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") end) -- Strip colour codes before sorting
			for _, addon in ipairs(addonsList) do
				addons:CreateButton(addon.title)
			end

			if #addonsList > 20 then
				addons:SetGridMode(MenuConstants.VerticalGridDirection)
			end
		end

		local login, standard = false, false
		for profileNo, profileInfo in ipairs(app.Data.Profiles) do
			if profileInfo.type == "Login" then
				if not login then
					rootDescription:CreateTitle(L.LOGIN_PROFILES)
					login = true
				end
				makeProfileEntry(profileNo, profileInfo)
			end
		end
		for profileNo, profileInfo in ipairs(app.Data.Profiles) do
			if profileInfo.type == "Standard" then
				if not standard then
					rootDescription:CreateTitle(L.STANDARD_PROFILES)
					standard = true
				end
				makeProfileEntry(profileNo, profileInfo)
			end
		end

		rootDescription:CreateDivider()
		rootDescription:CreateButton(L.NEW_PROFILE, function()
			app.NewProfilePanel:Show()
		end)
	end
	local profilesMenu
	app.AddonListFrame.ProfilesButton = app:MakeButton(app.AddonListFrame, L.PROFILES)
	app.AddonListFrame.ProfilesButton:SetPoint("LEFT", app.AddonListFrame.CharListDropdown, "RIGHT", 6, 0)
	app.AddonListFrame.ProfilesButton:SetScript("OnClick", function(self)
		profilesMenu = MenuUtil.CreateContextMenu(self, profilesGenerator)
		profilesMenu:ClearAllPoints()
		profilesMenu:SetPoint("TOPLEFT", self, "BOTTOMLEFT")
	end)

	app.AddonListFrame.SearchBar = CreateFrame("EditBox", nil, app.AddonListFrame, "SearchBoxTemplate")
	app.AddonListFrame.SearchBar:SetSize(160, 20)
	app.AddonListFrame.SearchBar:SetPoint("RIGHT", app.AddonListFrame.ListStyleDropdown, "LEFT", -6, 0)
	app.AddonListFrame.SearchBar:SetPoint("LEFT", app.AddonListFrame.ProfilesButton, "RIGHT", 10, 0)
	app.AddonListFrame.SearchBar:SetAutoFocus(false)
	app.AddonListFrame.SearchBar:SetCursorPosition(0)
	app.AddonListFrame.SearchBar:HookScript("OnTextChanged", function(self)
		app.Flag.Search = self:GetText()
		app.UpdateAddonList()
	end)
	app.AddonListFrame.SearchBar:SetScript("OnEnterPressed", function(self)
		self:ClearFocus()
	end)
	app.AddonListFrame.SearchBar:SetScript("OnEscapePressed", function(self)
		self:SetText("")
		self:ClearFocus()
	end)

	app.AddonListFrame.RevertOrCancelButton = app:MakeButton(app.AddonListFrame, "")
	app.AddonListFrame.RevertOrCancelButton:SetPoint("BOTTOMRIGHT", app.AddonListFrame, -6, 8)
	app.AddonListFrame.RevertOrCancelButton:SetScript("OnClick", function()
		local next = next
		if next(app.Flag.Changed) == nil then
			app.AddonListFrame:Hide()
		else
			app.Flag.Changed = {}
			app:UpdateAddonList()
		end
	end)

	app.AddonListFrame.ApplyButton = app:MakeButton(app.AddonListFrame, "")
	app.AddonListFrame.ApplyButton:SetPoint("RIGHT", app.AddonListFrame.RevertOrCancelButton, "LEFT", -2, 0)
	app.AddonListFrame.ApplyButton:SetScript("OnClick", function()
		local guid = app.Flag.SelectedCharacter
		if app.Flag.SelectedCharacter == "All" then
			guid = nil
		end
		for i, state in pairs(app.Flag.Changed) do
			if state then
				C_AddOns.EnableAddOn(i, guid)
			else
				C_AddOns.DisableAddOn(i, guid)
			end
		end
		if app.Flag.SelectedCharacter == app.Info.GUID or app.Flag.SelectedCharacter == "All" then
			ReloadUI()
		else
			app.Flag.Changed = {}
			app:UpdateAddonList()
		end
	end)

	local function sendChangesAll(checkboxState)
		for i, addon in ipairs(app.Info.AddonList) do
			if addon.enabled == 1 or (addon.enabled == 0 and checkboxState == true) or (addon.enabled == 2 and checkboxState == false) then
				app.Flag.Changed[i] = checkboxState
			else
				app.Flag.Changed[i] = nil
			end
		end

		app:UpdateAddonList()
	end

	app.AddonListFrame.EnableAllButton = app:MakeButton(app.AddonListFrame, L.ENABLE_ALL)
	app.AddonListFrame.EnableAllButton:SetPoint("BOTTOMLEFT", app.AddonListFrame, 10, 8)
	app.AddonListFrame.EnableAllButton:SetScript("OnClick", function()
		sendChangesAll(true)
	end)

	app.AddonListFrame.DisableAllButton = app:MakeButton(app.AddonListFrame, L.DISABLE_ALL)
	app.AddonListFrame.DisableAllButton:SetPoint("LEFT", app.AddonListFrame.EnableAllButton, "RIGHT", 2, 0)
	app.AddonListFrame.DisableAllButton:SetScript("OnClick", function()
		sendChangesAll(false)
	end)

	app.AddonListFrame.ReapplyButton = app:MakeButton(app.AddonListFrame, L.REAPPLY)
	app.AddonListFrame.ReapplyButton:SetPoint("LEFT", app.AddonListFrame.DisableAllButton, "RIGHT", 2, 0)
	app.AddonListFrame.ReapplyButton:SetScript("OnClick", function()
		api:ApplyLoginProfiles()
	end)
	app.AddonListFrame.ReapplyButton:SetScript("OnEnter", function(self)
		GameTooltip:ClearLines()
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L.APPLY_PROFILES)
		GameTooltip:Show()
	end)
	app.AddonListFrame.ReapplyButton:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	local scrollBox = CreateFrame("Frame", nil, app.AddonListFrame.List, "WowScrollBoxList")
	scrollBox:SetPoint("TOPLEFT", app.AddonListFrame.List, 2, -6)
	scrollBox:SetPoint("BOTTOMRIGHT", app.AddonListFrame.List, -18, 4)
	scrollBox:EnableMouse(true)
	scrollBox:RegisterForDrag("LeftButton")
	scrollBox:SetScript("OnDragStart", function() app:StartMoving() end)
	scrollBox:SetScript("OnDragStop", function() app:StopMoving() end)

	local scrollBar = CreateFrame("EventFrame", nil, app.AddonListFrame.List, "MinimalScrollBar")
	scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT")
	scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT")

	app.AddonList = CreateScrollBoxListTreeListView()
	ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, app.AddonList)

	local function headerInitializer(listItem, node)
		listItem:EnableMouse(true)
		listItem:RegisterForDrag("LeftButton")
		listItem:SetScript("OnDragStart", function() app:StartMoving() end)
		listItem:SetScript("OnDragStop", function() app:StopMoving() end)

		local data = node:GetData()
		local function updateToggleButton()
			if node:IsCollapsed() then
				listItem.toggleButton.texture:SetTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\button-right.png")
			else
				listItem.toggleButton.texture:SetTexture("Interface\\AddOns\\SlackersAddonDepot\\assets\\button-down.png")
			end
		end
		local function toggleHeader()
			node:ToggleCollapsed()
			app.Info.CollapsedHeaders[data.title] = node:IsCollapsed() or nil
			updateToggleButton()
		end

		if not listItem.toggleButton then
			listItem.toggleButton = CreateFrame("Button", nil, listItem)
			listItem.toggleButton:SetSize(22, 22)
			listItem.toggleButton:SetFrameLevel(listItem:GetFrameLevel() + 1)
			listItem.toggleButton:SetHighlightAtlas("common-button-collapseExpand-hover")
			listItem.toggleButton:SetPropagateMouseClicks(false)
			listItem.toggleButton.texture = listItem.toggleButton:CreateTexture(nil, "ARTWORK")
			listItem.toggleButton.texture:SetAllPoints()
		end
		updateToggleButton()
		listItem.toggleButton:Show()
		listItem.toggleButton:ClearAllPoints()
		listItem.toggleButton:SetPoint("LEFT", listItem, "LEFT", 2, 1)
		listItem.toggleButton:SetScript("OnClick", toggleHeader)
		listItem:SetScript("OnClick", toggleHeader)

		listItem.Text1:SetText("|cffFFFFFF" .. data.title)
	end

	local function addonInitializer(listItem, node)
		listItem:EnableMouse(true)
		listItem:RegisterForDrag("LeftButton")
		listItem:SetScript("OnDragStart", function() app:StartMoving() end)
		listItem:SetScript("OnDragStop", function() app:StopMoving() end)

		local data = node:GetData()

		local function sendChanges(i, checkboxState)
			if app.Info.AddonList[i].enabled == 1 or (app.Info.AddonList[i].enabled == 0 and checkboxState == true) or (app.Info.AddonList[i].enabled == 2 and checkboxState == false) then
				app.Flag.Changed[i] = checkboxState
			else
				app.Flag.Changed[i] = nil
			end
			app:UpdateAddonList()
		end
		if data.enabled == 1 and app.Flag.Changed[data.id] == nil then
			listItem.Checkbox:SetCheckedTexture("checkmark-minimal-disabled")
		else
			listItem.Checkbox:SetCheckedTexture("checkmark-minimal")
		end
		if app.Flag.Changed[data.id] ~= nil then
			listItem.Checkbox:SetChecked(app.Flag.Changed[data.id])
		elseif data.enabled == 1 or data.enabled == 2 then
			listItem.Checkbox:SetChecked(true)
		elseif data.enabled == 0 then
			listItem.Checkbox:SetChecked(false)
		end
		listItem.Checkbox:SetScript("OnClick", function(self)
			local index = listItem:GetElementDataIndex()
			local checked = self:GetChecked()

			app.Flag.LastClicked = { id = index, enabled = checked }
			sendChanges(data.id, checked)
		end)

		listItem:SetScript("OnClick", function(self, button)
			if not data.id then return end

			if IsShiftKeyDown() and app.Flag.LastClicked then
				local oldIndex = app.Flag.LastClicked.id
				local newIndex = listItem:GetElementDataIndex()
				if newIndex == app.Flag.LastClicked.id then return end
				app.Flag.LastClicked.id = newIndex

				local a = math.min(oldIndex, newIndex)
				local b = math.max(oldIndex, newIndex)

				for i = a, b do
					local id = app.AddonList:FindElementData(i).data.id
					if id then
						sendChanges(id, app.Flag.LastClicked.enabled)
					end
				end
			else
				listItem.Checkbox:Click()
			end
			app:UpdateAddonList()
		end)

		if data.iconTexture then
			listItem.Icon:SetText(CreateSimpleTextureMarkup(data.iconTexture, 18, 18))
		elseif data.iconAtlas then
			listItem.Icon:SetText(CreateAtlasMarkup(data.iconAtlas, 18, 18))
		else
			listItem.Icon:SetText(CreateSimpleTextureMarkup(app.IconNone, 18, 18))
		end

		listItem.Text1:SetText(data.title)

		local login = {}
		local standard = {}
		for profileNo, profileInfo in ipairs(app.Data.Profiles) do
			if profileInfo.addons[data.name] then
				if profileInfo.type == "Login" then
					table.insert(login, profileInfo.name)
				elseif profileInfo.type == "Standard" then
					table.insert(standard, profileInfo.name)
				end
			end
		end

		listItem.ProfileButton:Hide()
		if #login > 0 then
			listItem.ProfileButton:SetNormalTexture(6031079)
			listItem.ProfileButton:Show()
		elseif #standard > 0 then
			listItem.ProfileButton:SetNormalTexture(6031077)
			listItem.ProfileButton:Show()
		end

		local tooltipText = ""
		if #login > 0 then
			tooltipText = tooltipText .. L.LOGIN_PROFILES
			for _, profile in ipairs(login) do
				tooltipText = tooltipText .. "\n|cffFFFFFF" .. profile .. "|r"
			end
		end
		if #standard > 0 then
			if #login > 0 then tooltipText = tooltipText .. "\n\n" end
			tooltipText = tooltipText .. L.STANDARD_PROFILES
			for _, profile in ipairs(standard) do
				tooltipText = tooltipText .. "\n|cffFFFFFF" .. profile .. "|r"
			end
		end
		listItem.ProfileButton:SetScript("OnEnter", function()
			GameTooltip:ClearLines()
			GameTooltip:SetOwner(listItem.ProfileButton, "ANCHOR_LEFT")
			GameTooltip:AddLine(tooltipText)
			GameTooltip:Show()
		end)
		listItem.ProfileButton:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)

		local _, _, _, interfaceVersion = GetBuildInfo()
		local dependencyData = app.AddonList:FindElementDataByPredicate(function(elementData)
			return elementData.data and elementData.data.name == data.dependencies
		end)
		local dependencyID, dependencyEnabled
		if dependencyData then
			dependencyID = dependencyData.data.id
			dependencyEnabled = dependencyData.data.enabled
		end

		if (app.Retail and data.interface < 119999) or data.interface > interfaceVersion then
			listItem.Text2:SetText("|cffFF0000" .. L.INCOMPATIBLE)
		elseif data.dependencies and app.Info.InstalledAddonsByName[data.dependencies] == nil then
			listItem.Text2:SetText("|cffFF0000" .. L.DEPENDENCY_MISSING)
		elseif data.interface < interfaceVersion and not app.Settings.loadOutOfDate then
			listItem.Text2:SetText("|cffFF0000" .. L.OUT_OF_DATE)
		elseif data.dependencies and app.Flag.Changed[data.id] ~= false and (data.enabled ~= 0 or app.Flag.Changed[data.id]) and ((dependencyEnabled == 0 and app.Flag.Changed[dependencyID] ~= true) or (dependencyEnabled ~= 0 and app.Flag.Changed[dependencyID] == false)) then
			listItem.Text2:SetText("|cffFF0000" .. L.DEPENDENCY_DISABLED)
		elseif app.Flag.Changed[data.id] ~= nil then
			if app.Flag.SelectedCharacter == app.Info.GUID or app.Flag.SelectedCharacter == "All" then
				listItem.Text2:SetText("|cffFF0000" .. L.REQUIRES_RELOAD)
			else
				listItem.Text2:SetText("|cffFF0000" .. L.CHANGE_PENDING)
			end
		elseif data.interface < interfaceVersion then
			listItem.Text2:SetText("|cff9D9D9D" .. L.OUT_OF_DATE)
		else
			listItem.Text2:SetText("")
		end

		listItem:SetScript("OnEnter", function()
			local major = math.floor(data.interface / 10000)
			local minor = math.floor(data.interface / 100) % 100
			local patch = data.interface % 100

			GameTooltip:ClearLines()
			GameTooltip:ClearAllPoints()
			GameTooltip:SetOwner(UIParent, "ANCHOR_NONE")
			GameTooltip:AddDoubleLine(data.title, data.version)
			GameTooltip:AddDoubleLine(data.author or L.NOT_APPLICABLE, major .. "." .. minor .. "." .. patch)
			if data.dependencies or data.notes then
				GameTooltip:AddLine(" ")
			end
			if data.dependencies then
				GameTooltip:AddLine(L.DEPENDENCIES .. " " .. data.dependencies)
			end
			GameTooltip:AddLine(data.notes, 1, 1, 1, true)
			if app.AddonListFrame:GetCenter() < GetScreenWidth() / 2 then
				GameTooltip:SetPoint("LEFT", app.AddonListFrame, "RIGHT", 5, 0)
			else
				GameTooltip:SetPoint("RIGHT", app.AddonListFrame, "LEFT", -5, 0)
			end
			GameTooltip:Show()
		end)
		listItem:SetScript("OnLeave", function()
			GameTooltip:Hide()
		end)
	end

	app.AddonList:SetElementFactory(function(factory, node)
		local data = node:GetData()

		if data.nodeType == "header" then
			factory("SlackersAddonDepot_AddonListHeader", headerInitializer)
		elseif data.nodeType == "addon" then
			factory("SlackersAddonDepot_AddonListAddon", addonInitializer)
		elseif data.nodeType == "dependency" then
			factory("SlackersAddonDepot_AddonListDependency", addonInitializer)
		end
	end)

	app.AddonListFrame:SetScript("OnShow", function()
		app.AddonListFrame:ClearAllPoints()
		app.AddonListFrame:SetPoint("CENTER")
		C_Timer.After(1, function() app.Gravity:StartGravity(app.AddonListFrame) end)

		app.Flag.SelectedCharacter = app.Info.GUID
		local displayName
		if app.Retail then
			displayName = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name .. "-" .. app.Data.Characters[app.Flag.SelectedCharacter].realmNorm
		elseif app.Forever then
			displayName = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name
		end
		app.AddonListFrame.CharListDropdown:SetDefaultText(displayName)
		app.AddonListFrame.CharListDropdown:SetupMenu(charListGenerator)

		app.AddonListFrame.SearchBar:SetText("")

		app:UpdateAddonList()
	end)
	app.AddonListFrame:SetScript("OnHide", function()
		app.Flag.Changed = {}
	end)
	app.AddonListFrame:SetFlattensRenderLayers(true)

	StaticPopupDialogs["SLACKERSADDONDEPOT_DELETECHARACTER"] = {
		text = "",
		button1 = YES,
		button2 = NO,
		whileDead = true,
		hasEditBox = false,
		OnShow = function(dialog, data)
			dialog:ClearAllPoints()
			dialog:SetPoint("CENTER", UIParent)

			local char = app.Data.Characters[app.Flag.SelectedCharacter]
			StaticPopup1Text:SetText(string.format(L.DELETE_NAME_Q, "|c" .. char.classColor .. char.name .. "-" .. char.realmNorm))
		end,
		OnAccept = function(dialog, data)
			app.Data.Characters[app.Flag.SelectedCharacter] = nil
			app.Flag.SelectedCharacter = app.Info.GUID
			local char = app.Data.Characters[app.Flag.SelectedCharacter]
			local displayName
			if app.Retail then
				displayName = "|c" .. char.classColor .. char.name .. "-" .. char.realmNorm
			elseif app.Forever then
				displayName = "|c" .. char.classColor .. char.name
			end
			app.AddonListFrame.CharListDropdown:OverrideText(displayName)
			app:UpdateAddonList()
		end,
	}
end

function app:StartMoving()
	app.AddonListFrame:StartMoving()
	app.Gravity:StartDragging(app.AddonListFrame)
end

function app:StopMoving()
	app.AddonListFrame:StopMovingOrSizing()
	app.Gravity:StopDragging(app.AddonListFrame)
end

function app:UpdateAddonList()
	local function addonSearch(addon, search)
		if search == "" then
			return true
		end

		search = search:lower()

		return not not (addon.title:lower():find(search, 1, true) or addon.title:lower():gsub("|cff%x%x%x%x%x%x", ""):gsub("|r", ""):find(search, 1, true) or addon.name:lower():find(search, 1, true) or addon.author:lower():find(search, 1, true))
	end

	if app.Data.Characters[app.Flag.SelectedCharacter] then
		local displayName
		if app.Retail then
			displayName = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name .. "-" .. app.Data.Characters[app.Flag.SelectedCharacter].realmNorm
		elseif app.Forever then
			displayName = "|c" .. app.Data.Characters[app.Flag.SelectedCharacter].classColor .. app.Data.Characters[app.Flag.SelectedCharacter].name
		end
		app.AddonListFrame.CharListDropdown:SetDefaultText(displayName)
	else
		app.AddonListFrame.CharListDropdown:SetDefaultText(L.ALL)
	end

	if app.Settings.headerStyle == 1 then
		app.AddonListFrame.ListStyleDropdown:SetDefaultText(L.ALPHABETICAL)
	elseif app.Settings.headerStyle == 2 then
		app.AddonListFrame.ListStyleDropdown:SetDefaultText(L.CATEGORIES)
	elseif app.Settings.headerStyle == 3 then
		app.AddonListFrame.ListStyleDropdown:SetDefaultText(L.CATEGORIES_WIKI)
	elseif app.Settings.headerStyle == 4 then
		app.AddonListFrame.ListStyleDropdown:SetDefaultText(L.ENABLESTATE)
	end

	local next = next
	if next(app.Flag.Changed) == nil then
		app.AddonListFrame.ApplyButton:Disable()
		app:UpdateButton(app.AddonListFrame.RevertOrCancelButton, L.CANCEL)
	else
		app.AddonListFrame.ApplyButton:Enable()
		app:UpdateButton(app.AddonListFrame.RevertOrCancelButton, L.REVERT .. "  " .. CreateAtlasMarkup("common-icon-undo"))
	end

	if app.Flag.SelectedCharacter == app.Info.GUID or app.Flag.SelectedCharacter == "All" then
		app:UpdateButton(app.AddonListFrame.ApplyButton, L.RELOADUI)
		app.AddonListFrame.DeleteCharButton:Disable()
	else
		app:UpdateButton(app.AddonListFrame.ApplyButton, L.APPLY_CHANGES)
		app.AddonListFrame.DeleteCharButton:Enable()
	end

	app.Flag.SelectedNo = 0
	for _, addon in ipairs(app.Info.AddonList) do
		if app.Flag.SelectedCharacter == "All" then
			addon.enabled = C_AddOns.GetAddOnEnableState(addon.id)
		else
			addon.enabled = C_AddOns.GetAddOnEnableState(addon.id, app.Flag.SelectedCharacter)
		end
		if addon.enabled == 2 and app.Flag.Changed[addon.id] == nil then
			app.Flag.SelectedNo = app.Flag.SelectedNo + 1
		end
	end
	for _, state in pairs(app.Flag.Changed) do
		if state then
			app.Flag.SelectedNo = app.Flag.SelectedNo + 1
		end
	end

	-- Check for uninstalled or filtered dependencies
	app.Info.InstalledAddonsByName = {}
	app.Info.EnableStateForAddonsByName = {}
	for i, addon in ipairs(app.Info.AddonList) do
		app.Info.InstalledAddonsByName[addon.name] = addonSearch(addon, app.Flag.Search)
		app.Info.EnableStateForAddonsByName[addon.name] = addon.enabled
	end

	app.Info.CollapsedHeaders = app.Info.CollapsedHeaders or {}

	local addonList = {}
	local DataProvider = CreateTreeDataProvider()

	if app.Settings.headerStyle == 1 then -- Alphabetical
		for i, addon in ipairs(app.Info.AddonList) do
			if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies]) and addonSearch(addon, app.Flag.Search) then
				table.insert(addonList, { addon = addon, children = {} })
			end
		end

		for i, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, child in ipairs(addonList) do
					if addon.dependencies == child.addon.name then
						table.insert(child.children, { addon = addon, children = {} })
					end
				end
			end
		end

		for i, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, child in ipairs(addonList) do
					for _, child2 in ipairs(child.children) do
						if addon.dependencies == child2.addon.name then
							table.insert(child2.children, { addon = addon })
						end
					end
				end
			end
		end

		for _, addon1 in ipairs(addonList) do
			local addon = addon1.addon
			local row1 = DataProvider:Insert({ id = addon.id, nodeType = "addon", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
			for _, addon2 in ipairs(addon1.children) do
				local addon = addon2.addon
				local row2 = row1:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
				for _, addon3 in ipairs(addon2.children) do
					local addon = addon3.addon
					row2:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
				end
			end
		end
	elseif app.Settings.headerStyle == 2 then -- Categories
		local seen = {}

		for i, addon in ipairs(app.Info.AddonList) do
			if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies]) and addon.category and not seen[addon.category] then
				table.insert(addonList, { category = addon.category, children = {} })
				seen[addon.category] = true
			end
		end
		table.sort(addonList, function(a, b) return a.category < b.category end)
		table.insert(addonList, { category = L.UNCATEGORIZED, children = {} })

		for _, header in ipairs(addonList) do
			for i, addon in ipairs(app.Info.AddonList) do
				if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies]) and addonSearch(addon, app.Flag.Search) then
					if (not addon.category and header.category == L.UNCATEGORIZED) or addon.category == header.category then
						table.insert(header.children, { addon = addon, children = {} })
					end
				end
			end
		end

		for _, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						if addon.dependencies == child.addon.name then
							table.insert(child.children, { addon = addon, children = {} })
						end
					end
				end
			end
		end

		for _, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						for _, child2 in ipairs(child.children) do
							if addon.dependencies == child2.addon.name then
								table.insert(child2.children, { addon = addon })
							end
						end
					end
				end
			end
		end

		for _, header in ipairs(addonList) do
			local next = next
			if next(header.children) ~= nil then
				local row1 = DataProvider:Insert({ nodeType = "header", title = header.category })
				if app.Info.CollapsedHeaders[header.category] then
					row1:SetCollapsed(true)
				end
				for _, addon1 in ipairs(header.children) do
					local addon = addon1.addon
					local row2 = row1:Insert({ id = addon.id, nodeType = "addon", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
					for _, addon2 in ipairs(addon1.children) do
						local addon = addon2.addon
						local row3 = row2:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						for _, addon3 in ipairs(addon2.children) do
							local addon = addon3.addon
							row3:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						end
					end
				end
			end
		end
	elseif app.Settings.headerStyle == 3 then -- Categories (Wiki)
		local seen = {}

		for i, addon in ipairs(app.Info.AddonList) do
			if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies]) and addon.category and app.WikiCategories[GetLocale()][addon.category] and not seen[addon.category] then
				table.insert(addonList, { category = addon.category, children = {} })
				seen[addon.category] = true
			end
		end
		table.sort(addonList, function(a, b) return a.category < b.category end)
		table.insert(addonList, { category = L.UNCATEGORIZED, children = {} })

		for _, header in ipairs(addonList) do
			for i, addon in ipairs(app.Info.AddonList) do
				if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies]) and addonSearch(addon, app.Flag.Search) then
					if ((not addon.category or not app.WikiCategories[GetLocale()][addon.category]) and header.category == L.UNCATEGORIZED) or addon.category == header.category then
						table.insert(header.children, { addon = addon, children = {} })
					end
				end
			end
		end

		for _, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						if addon.dependencies == child.addon.name then
							table.insert(child.children, { addon = addon, children = {} })
						end
					end
				end
			end
		end

		for _, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						for _, child2 in ipairs(child.children) do
							if addon.dependencies == child2.addon.name then
								table.insert(child2.children, { addon = addon })
							end
						end
					end
				end
			end
		end

		for _, header in ipairs(addonList) do
			local next = next
			if next(header.children) ~= nil then
				local row1 = DataProvider:Insert({ nodeType = "header", title = header.category })
				if app.Info.CollapsedHeaders[header.category] then
					row1:SetCollapsed(true)
				end
				for _, addon1 in ipairs(header.children) do
					local addon = addon1.addon
					local row2 = row1:Insert({ id = addon.id, nodeType = "addon", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
					for _, addon2 in ipairs(addon1.children) do
						local addon = addon2.addon
						local row3 = row2:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						for _, addon3 in ipairs(addon2.children) do
							local addon = addon3.addon
							row3:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						end
					end
				end
			end
		end
	elseif app.Settings.headerStyle == 4 then -- Enable State
		table.insert(addonList, { category = L.ENABLED, children = {} })
		table.insert(addonList, { category = L.DISABLED, children = {} })

		for _, addon in ipairs(app.Info.AddonList) do
			if (not addon.dependencies or not app.Info.InstalledAddonsByName[addon.dependencies] or (addon.dependencies and addon.enabled ~= app.Info.EnableStateForAddonsByName[addon.dependencies])) and addonSearch(addon, app.Flag.Search) then
				if addon.enabled == 0 then
					table.insert(addonList[2].children, { addon = addon, children = {} })
				else
					table.insert(addonList[1].children, { addon = addon, children = {} })
				end
			end
		end

		for i, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						if addon.dependencies == child.addon.name and ((header.category == L.ENABLED and addon.enabled ~= 0) or (header.category == L.DISABLED and addon.enabled == 0)) then
							table.insert(child.children, { addon = addon, children = {} })
						end
					end
				end
			end
		end

		for i, addon in ipairs(app.Info.AddonList) do
			if addon.dependencies and addonSearch(addon, app.Flag.Search) then
				for _, header in ipairs(addonList) do
					for _, child in ipairs(header.children) do
						for _, child2 in ipairs(child.children) do
							if addon.dependencies == child2.addon.name and ((header.category == L.ENABLED and addon.enabled ~= 0) or (header.category == L.DISABLED and addon.enabled == 0)) then
								table.insert(child2.children, { addon = addon })
							end
						end
					end
				end
			end
		end

		for _, header in ipairs(addonList) do
			local next = next
			if next(header.children) ~= nil then
				local row1 = DataProvider:Insert({ nodeType = "header", title = header.category })
				if app.Info.CollapsedHeaders[header.category] then
					row1:SetCollapsed(true)
				end
				for _, addon1 in ipairs(header.children) do
					local addon = addon1.addon
					local row2 = row1:Insert({ id = addon.id, nodeType = "addon", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
					for _, addon2 in ipairs(addon1.children) do
						local addon = addon2.addon
						local row3 = row2:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						for _, addon3 in ipairs(addon2.children) do
							local addon = addon3.addon
							row3:Insert({ id = addon.id, nodeType = "dependency", iconTexture = addon.iconTexture, iconAtlas = addon.iconAtlas, name = addon.name, title = addon.title, notes = addon.notes, interface = addon.interface, version = addon.version, author = addon.author, dependencies = addon.dependencies, enabled = addon.enabled })
						end
					end
				end
			end
		end
	end

	app.AddonList:SetDataProvider(DataProvider, true)
end

function api:ToggleAddonList()
	if app.AddonListFrame:IsVisible() then
		app.AddonListFrame:Hide()
	else
		app.AddonListFrame:Show()
	end
end

--------------------
-- GAME MENU HOOK --
--------------------

function app:HookGameMenu()
	if not app.Flag.AddonButtonHooked then
		local originalOnClick
		GameMenuFrame:HookScript("OnShow", function()
			for button in GameMenuFrame.buttonPool:EnumerateActive() do
				if button:GetText() == ADDONS then
					if not originalOnClick then
						originalOnClick = button:GetScript("OnClick")
					end
					if app.Settings.replaceMenuButton then
						button:SetScript("OnClick", function()
							HideUIPanel(GameMenuFrame)
							app.AddonListFrame:Show()
						end)
					else
						 button:SetScript("OnClick", originalOnClick)
					end
					break
				end
			end
		end)
		app.Flag.AddonButtonHooked = true
	end
end
