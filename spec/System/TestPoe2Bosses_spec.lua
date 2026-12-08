describe("TestPoe2Bosses", function()
	-- The "Guardian/Pinnacle Boss" enemy (every build's default) was built from Path of Exile 1's bosses: +50% to each
	-- elemental resistance, and 100% + their armour/evasion share of the monster tables (150% / 125%). It now reads
	-- PoE2's pinnacle bosses from the game's files (Export/Scripts/bosses.lua): the MonsterVarieties with the
	-- PinnacleAtlasBoss mod, their MonsterTypes share of armour and evasion, and their own resistances.

	local function near(a, b)
		return math.abs(a - b) < 0.01
	end

	it("holds PoE2's pinnacle bosses, not PoE1's", function()
		assert.is_not_nil(data.bosses["The Arbiter of Ash"])
		assert.is_not_nil(data.bosses["Xesht, We That Are One"])
		assert.is_nil(data.bosses["Sirus"])
		assert.is_nil(data.bosses["Shaper"])
		local ash = data.bosses["The Arbiter of Ash"]
		assert.are.equals(20, ash.armourMult)
		assert.are.equals(45, ash.fireResist)
		assert.are.equals(-15, ash.coldResist)
	end)

	it("averages them as shares of the monster tables", function()
		-- six bosses: armour 80, 20, 40, 42.5 (the King's two forms), 15, 0; evasion only the King's 20
		assert.is_true(near(197.5 / 6, data.bossStats.PinnacleArmourMean))
		assert.is_true(near(20 / 6, data.bossStats.PinnacleEvasionMean))
		assert.is_true(near(7.5, data.bossStats.PinnacleResist.Fire))
		assert.is_true(near(7.5, data.bossStats.PinnacleResist.Cold))
		assert.is_true(near(10, data.bossStats.PinnacleResist.Lightning))
		assert.is_true(near(0, data.bossStats.PinnacleResist.Chaos))
		-- no uber pinnacles in PoE2 yet: Uber reads the same bosses rather than dividing by none
		assert.is_true(near(data.bossStats.PinnacleArmourMean, data.bossStats.UberArmourMean))
	end)

	it("gives the default enemy those values", function()
		newBuild()
		runCallback("OnFrame")
		local vc = build.configTab.varControls
		assert.are.equals(8, tonumber(vc.enemyFireResist.placeholder))
		assert.are.equals(8, tonumber(vc.enemyColdResist.placeholder))
		assert.are.equals(10, tonumber(vc.enemyLightningResist.placeholder))
		assert.are.equals(0, tonumber(vc.enemyChaosResist.placeholder))
		local level = build.configTab.enemyLevel
		assert.are.equals(round(data.monsterArmourTable[level] * data.bossStats.PinnacleArmourMean / 100), tonumber(vc.enemyArmour.placeholder))
		assert.are.equals(round(data.monsterEvasionTable[level] * data.bossStats.PinnacleEvasionMean / 100), tonumber(vc.enemyEvasion.placeholder))
		local enemy = build.calcsTab.mainEnv.enemyDB
		assert.are.equals(8, enemy:Sum("BASE", nil, "FireResist"))
		assert.are.equals(10, enemy:Sum("BASE", nil, "LightningResist"))
	end)
end)
