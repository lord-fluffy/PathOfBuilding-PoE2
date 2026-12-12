describe("TestPyromanticPact", function()
	before_each(function()
		newBuild()
	end)

	teardown(function()
		-- newBuild() takes care of resetting everything in setup()
	end)

	local function withMods(customMods)
		build.configTab.input.customMods = customMods
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	-- 1.0: the node grants the Pyromantic Pact skill. "Causes your Non-Channelling Spells to cost additional mana based on
	-- your maximum Mana and deal extra Fire damage based on your current Mana, both doubled while you have High Mana"
	local function fireball(manaPercent, withPact)
		newBuild()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		if withPact then
			build.skillsTab:PasteSocketGroup("Pyromantic Pact 20/0  1")
		end
		build.mainSocketGroup = 1
		build.configTab.input.customMods = "+1000 to maximum Mana"
		build.configTab.input.multiplierCurrentManaPercentage = manaPercent
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("gives Non-Channelling Spells Fire per 100 current Mana and costs them more, doubled on High Mana", function()
		local plain = fireball(100, false)
		local none = fireball(0, true)
		assert.are.equals(plain.TotalDPS, none.TotalDPS)
		local half = fireball(50, true)
		local full = fireball(100, true)
		assert.is_true(half.TotalDPS > plain.TotalDPS)
		-- 65% or more is High Mana: twice the gain per 100 Mana, so full Mana gains more than twice what half does
		assert.is_true(full.TotalDPS - plain.TotalDPS > 2 * (half.TotalDPS - plain.TotalDPS))
		-- the cost: level 20's share of maximum Mana, twice on High Mana
		local share = 610 / 10000
		assert.is_true(math.abs((half.ManaCost - plain.ManaCost) - math.floor(full.Mana) * share) < 2, "half " .. (half.ManaCost - plain.ManaCost))
		assert.is_true(math.abs((full.ManaCost - plain.ManaCost) - 2 * math.floor(full.Mana) * share) < 2, "full " .. (full.ManaCost - plain.ManaCost))
	end)

	it("replaces maximum Mana with twice as much maximum Infernal Flame", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		local mana = withMods("").Mana
		assert.True(mana > 0)
		local output = withMods("Maximum Mana is replaced by twice as much Maximum Infernal Flame")
		assert.are.equals(0, output.Mana)
		assert.are.equals(mana * 2, output.MaximumInfernalFlame)
	end)

	it("turns Mana costs into Infernal Flame gained", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		local manaCost = withMods("").ManaCost
		assert.True(manaCost > 0)
		local output = withMods("Gain Infernal Flame instead of spending Mana for Skill costs")
		assert.are.equals(0, output.ManaCost)
		assert.False(output.ManaHasCost)
		assert.are.equals(manaCost, output.InfernalFlameCost)
		assert.True(output.InfernalFlameHasCost)
	end)

	it("leaves Mana alone without Pyromantic Pact", function()
		build.skillsTab:PasteSocketGroup("Fireball 20/0  1")
		local output = withMods("")
		assert.is_nil(output.MaximumInfernalFlame)
		assert.is_nil(output.InfernalFlameCost)
	end)
end)
