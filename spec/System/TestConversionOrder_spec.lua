describe("TestConversionOrder", function()
	-- Explosive Spear converts 60% of its Physical to Fire. Global conversion then applies to both parts: 39% of the
	-- remaining Physical goes 13% each way, and 99% of the skill's Fire is converted again, 33% to each element. The
	-- table used to be filled in pairs() order, and an addition to Fire could be overwritten by Fire's own remainder,
	-- so the same build read Physical -> Fire 0.26 in one process and 0.20 in another.
	local spear = "Rarity: RARE\nTest Spear\nHunting Spear"

	local function conversion()
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw(spear)
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Explosive Spear 20/0  1")
		build.configTab.input.customMods = [[
		13% of Physical Damage Converted to Fire Damage
		13% of Physical Damage Converted to Cold Damage
		13% of Physical Damage Converted to Lightning Damage
		33% of Elemental Damage Converted to Fire Damage
		33% of Elemental Damage Converted to Cold Damage
		33% of Elemental Damage Converted to Lightning Damage
		]]
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("ExplosiveSpearPlayer", skill.activeEffect.grantedEffect.id)
		return skill.conversionTable.Physical
	end

	local function near(a, b)
		return math.abs(a - b) < 0.000001
	end

	it("adds global conversion of the remaining and the skill-converted part together", function()
		local physical = conversion()
		-- Fire: 60% x 1% left as Fire, + 40% x 13% from Trinity-style conversion, + 60% x 33% converted again: 25.6%
		assert.is_true(near(physical.Fire, 0.26), "Physical -> Fire " .. physical.Fire)
		-- Cold and Lightning: 40% x 13% + 60% x 33% = 25%
		assert.is_true(near(physical.Cold, 0.25), "Physical -> Cold " .. physical.Cold)
		assert.is_true(near(physical.Lightning, 0.25), "Physical -> Lightning " .. physical.Lightning)
		assert.is_true(near(physical.mult, 0.24), "Physical left " .. physical.mult)
	end)
end)
