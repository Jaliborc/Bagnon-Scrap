--[[
	Copyright 2008-2026 João Cardoso
	All Rights Reserved
--]]

local BagBrother = Bagnon or Bagnonium
if not BagBrother then return end

local Plugin = Scrap2:NewModule('BagBrother')
local Spotlight, Sorting, Rules = Scrap2.Spotlight, BagBrother.Sorting, BagBrother.Rules


--[[ Item Buttons ]]--

local GetItem = Spotlight.GetItem
function Spotlight:GetItem(button)
	if button.GetSlot == BagBrother.Item.GetSlot then
		local id = button.info and button.info.itemID
		if id and not button:IsCached() and button.__index == BagBrother.ContainerItem then
			return id, ItemLocation:CreateFromBagAndSlot(button:GetSlot())
		end
		return id
	end
	return GetItem(self, button)
end

hooksecurefunc(BagBrother.Item, 'UpdateBorder', function(button)
	local icon = Spotlight.Buttons[button]
	if icon then
		button.IconBorder:SetAlpha(icon.Glow:IsShown() and 0 or 1)
		button.IconGlow:SetAlpha(icon.Glow:IsShown() and 0 or 1)
		button.QuestBang:SetAlpha(icon:IsShown() and 0 or 1)
	end
end)

hooksecurefunc(BagBrother.ContainerItem, 'UpdateGlow', function(button)
	local icon = Spotlight.Buttons[button]
	if icon and icon.Glow:IsShown() then
		button.NewItemTexture:SetAtlas('bags-glow-white')
	end
end)


--[[ Sorting ]]--

local GetSpaces = Sorting.GetSpaces
tinsert(Sorting.Properties, 1, 'scrapTag')

function Sorting:GetSpaces(...)
	local spaces = GetSpaces(self, ...)
	for _, space in ipairs(spaces) do
		local item = space.item
		if item.itemID then
			local tag = Scrap2:GetTag(item.itemID, ItemLocation:CreateFromBagAndSlot(space.bag, space.slot))
			item.scrapTag = tag == 0 and math.huge or tag
		end
	end
	return spaces
end


--[[ Rules ]]--

local Label = '|TInterface/Addons/Scrap2/art/scrap-small:16:16|t Scrap2'
local function RefreshRules()
	for id, rule in Rules:Iterate() do
		if rule.group == Label then
			Rules:Unregister(id)
		end
	end

	for id, tag in Scrap2:IterateTags() do
		if id > 0 and Scrap2:IsTagEnabled(id) then
			Rules:Register {
				id = 'scrap#' .. id,
				group = Label,
				title = tag.name,
				icon = tag.icon or tag.atlas,
				macro = format('return Scrap2:GetTag(info.itemID) == %d', id)
			}
		end
	end
end

Plugin:ContinueOn('PLAYER_ENTERING_WORLD', RefreshRules)
Plugin:RegisterSignal('TAGS_CHANGED', RefreshRules)