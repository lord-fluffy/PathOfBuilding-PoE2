describe("TestMetaPartsItemRule", function()
	before_each(function()
		newBuild()
	end)

	local function skill(groupText, name)
		build.skillsTab:PasteSocketGroup(groupText)
		build.mainSocketGroup = #build.skillsTab.socketGroupList
		build.buildFlag = true
		runCallback("OnFrame")
		for _, activeSkill in ipairs(build.skillsTab.socketGroupList[build.mainSocketGroup].displaySkillList or {}) do
			if activeSkill.activeEffect.grantedEffect.name == name then
				return activeSkill
			end
		end
	end

	it("lets Spellslinger trigger Living Bomb, though both are flagged as from an item", function()
		-- Spellslinger by its skill id, as an item grants it (1.0: no gem of that name to socket)
		local bomb = skill("skillId:MetaSpellslingerPlayer Spellslinger 20/0  1\nLiving Bomb 20/0  1", "Living Bomb")
		assert.is_not_nil(bomb)
		assert.True(bomb.activeEffect.grantedEffect.fromItem)
		assert.True(bomb.skillTypes[SkillType.Triggered] == true)
	end)

	it("still keeps an item's own support off an item's skill", function()
		local bomb = skill("Living Bomb 20/0  1", "Living Bomb")
		local itemSupport = setmetatable({ hidden = false }, { __index = data.skills["SupportSpellslingerPlayer"] })
		assert.False(calcLib.canGrantedEffectSupportActiveSkill(itemSupport, bomb))
		assert.True(calcLib.canGrantedEffectSupportActiveSkill(data.skills["SupportSpellslingerPlayer"], bomb))
	end)
end)
