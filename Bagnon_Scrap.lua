--[[
	Copyright 2008-2026 João Cardoso
	All Rights Reserved
--]]

local Icons = Scrap2.Spotlight.Buttons
local Addon = Bagnon or Bagnonium
if not Addon then return end


--[[ Buttons ]]--

hooksecurefunc(Addon.Item, 'UpdateBorder', function(button)
	local icon = Icons[button]
	if icon then
		if icon:IsShown() then
			button.QuestBang:Hide()
			button.JunkIcon:Hide()
		end

		if icon.Glow:IsShown() then
			button.IconBorder:Hide()
			button.IconGlow:Hide()
			button.JunkIcon:Hide()

			--button.IconOverlay:SetDesaturated(true)
		end
	end
end)

hooksecurefunc(Addon.ContainerItem, 'UpdateGlow', 
	local icon = Icons[button]
	if icon and icon.Glow:IsShown() then
		self.NewItemTexture:SetAtlas('bags-glow-white')
	end
end)


--[[ Rules ]]--

