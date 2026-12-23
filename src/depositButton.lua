--[[
	Copyright 2008-2026 João Cardoso
	All Rights Reserved
--]]

local BagBrother = Bagnon or Bagnonium
if not BagBrother then return end

local Deposit = Scrap2:NewModule('BagBrotherDeposit', BagBrother.Tipped:NewClass('Scrap2Deposit', 'Button', Bagnon and 'BagnonButtonTemplate' or 'BagnoniumSortButtonTemplate'))
Deposit.Tags = {bank = {25, 30}, guild = {35}}

local L = LibStub('AceLocale-3.0'):GetLocale('Scrap2')
local C = LibStub('C_Everywhere')


--[[ Construct ]]--

function Deposit:OnLoad()
	self:RegisterEvent('ADDON_LOADED', function(self, addon)
		if addon == (BagBrother.Name .. '_Bank') then
			BagBrother.Bank.MenuButtons[2] = function(f) return f.profile.deposit and self(f) end
		elseif addon == (BagBrother.Name .. '_GuildBank') then
			tinsert(BagBrother.Guild.MenuButtons, self)
		end
	end)
end

function Deposit:New(parent)
	local b = self:Super(Deposit):New(parent)
	if b.Icon then
		b.Icon:SetTexture('Interface\\Addons\\Bagnon_Scrap\\art\\deposit')
	else
		b:SetNormalTexture('Interface\\Addons\\Bagnon_Scrap\\art\\deposit-box')
		b:SetPushedTexture('Interface\\Addons\\Bagnon_Scrap\\art\\deposit-box-pushed')
		b:GetNormalTexture():SetSize(27, 27)
		b:GetPushedTexture():SetSize(27, 27)
	end
	return b
end


--[[ Interaction ]]--

function Deposit:OnClick(button)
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

function Deposit:OnEnter()
	self:RegisterEvent('BAG_UPDATE_DELAYED', 'UpdateTooltip')
	self:RegisterSignal('LIST_CHANGED', 'UpdateTooltip')
	self:RegisterSignal('TAGS_CHANGED', 'UpdateTooltip')
	self:UpdateTooltip()
end

function Deposit:OnLeave()
	self:Super(Deposit):OnLeave()
	self:UnregisterAll()
end


--[[ API ]]--

function Deposit:UpdateTooltip()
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

function Deposit:CanDeposit(id)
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

Deposit.OnHide = Deposit.OnLeave