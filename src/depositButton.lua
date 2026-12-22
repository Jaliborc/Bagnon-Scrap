--[[
	Copyright 2008-2026 João Cardoso
	All Rights Reserved

	feature still in development, not ready yet
--]]

local BagBrother = Bagnon or Bagnonium
if not BagBrother then return end

local L = LibStub('AceLocale-3.0'):GetLocale('Scrap2')
local C = LibStub('C_Everywhere')

local DepositButton = BagBrother.Tipped:NewClass('Scrap2DepositButton', 'Button', Bagnon and 'BagnonButtonTemplate')
DepositButton.Tags = {bank = {25, 30}, guild = {35}}
DepositButton.Tag = Scrap2.Tag

local NewFrame = BagBrother.Frame.New
function BagBrother.Frame:New(...)
	local f = NewFrame(self, ...)
	if DepositButton.Tags[f.id] then
		local GetExtraButtons = f.GetExtraButtons
		function f:GetExtraButtons()
			local buttons = GetExtraButtons(self)
			tinsert(buttons, self:GetWidget('Scrap2DepositButton'))
			return buttons
		end
	end
	return f
end


--[[ Overrides ]]--

function DepositButton:New(parent)
	local b = self:Super(DepositButton):New(parent)
	if b.Icon then
		b.Icon:SetTexture('Interface\\Addons\\Scrap2\\art\\scrap-small')
	else

	end
	return b
end

function DepositButton:OnClick(button)
	if button == 'RightButton' then
		Scrap2:ToggleWindow()
	else
		for _, id in ipairs(self.Tags[self:GetFrameID()]) do
			if self:CanDeposit(id) then
				Scrap2:UseItems(id)
			end
		end
	end
end

function DepositButton:OnEnter()
	self:RegisterEvent('BAG_UPDATE_DELAYED', 'UpdateTooltip')
	self:RegisterSignal('LIST_CHANGED', 'UpdateTooltip')
	self:RegisterSignal('TAGS_CHANGED', 'UpdateTooltip')
	self:UpdateTooltip()
end

function DepositButton:OnLeave()
	self:Super(DepositButton):OnLeave()
	self:UnregisterAll()
end


--[[ API ]]--

function DepositButton:UpdateTooltip()
	local lines = {}
	local counts = {}

	for _, id in ipairs(self.Tags[self:GetFrameID()]) do
		local stats = self:CanDeposit(id) and Scrap2:PreviewItems(id)
		if stats and stats.stacks > 0 then
			for quality, count in pairs(stats.qualities) do
				counts[quality] = (counts[quality] or 0) + count
			end
		end
	end

	for quality, count in pairs(counts) do
		local label = _G['ITEM_QUALITY' .. quality .. '_DESC']
		local color = ITEM_QUALITY_COLORS[quality].color

		tinsert(lines, color:WrapTextInColorCode(format('%s %s', FormatLargeNumber(count), label)))
	end

	self:ShowTooltip(GUILDCONTROL_DEPOSIT_ITEMS, unpack(lines))
end

function DepositButton:CanDeposit(id)
	if not self:IsCached() and Scrap2:IsTagEnabled(id) then
		if id == 35 then
			local tab = GetCurrentGuildBankTab()
			if tab and tab > 0 then
				local _, _, viewable, deposit = GetGuildBankTabInfo(tab)
				return viewable and deposit
			end
		else
			return C.Bank.CanUseBank(Scrap2.Tags[id].type)
		end
	end
end

DepositButton.OnHide = DepositButton.OnLeave