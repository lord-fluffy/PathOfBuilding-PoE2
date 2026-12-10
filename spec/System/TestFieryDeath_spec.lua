describe("TestFieryDeath", function()
	-- Fiery Death's explosion goes off only when an Ignited enemy dies, so it counts in Full DPS only while the enemy is
	-- Ignited and as often as enemies die (both Configuration), not for every skill it supports
	local function setup(ignited, kills)
		newBuild()
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\nFiery Death 1/0  1")
		build.skillsTab.socketGroupList[1].includeInFullDPS = true
		build.configTab.input.conditionEnemyIgnited = ignited
		build.configTab.input.enemiesKilledPerSecond = kills
		build.configTab:BuildModList()
		build.mainSocketGroup = 1
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function entry(out, name)
		for _, s in ipairs(out.SkillDPS or { }) do
			if s.name == name then return s end
		end
	end

	it("adds nothing to Full DPS while no enemy dies", function()
		local explosion = entry(setup(true), "Fiery Death")
		assert.is_true(explosion == nil or explosion.dps == 0, explosion and tostring(explosion.dps))
	end)

	it("adds nothing to Full DPS while the enemy isn't Ignited", function()
		local out = setup(false, 2)
		local explosion = entry(out, "Fiery Death")
		assert.is_true(explosion == nil or explosion.dps == 0, explosion and tostring(explosion.dps))
		local spark = entry(out, "Spark")
		assert.is_not_nil(spark)
		assert.is_true(math.abs(out.FullDPS - spark.dps) < 0.01 * out.FullDPS, out.FullDPS .. " vs " .. spark.dps)
	end)

	it("counts its explosion while Ignited enemies die", function()
		local out = setup(true, 2)
		local explosion = entry(out, "Fiery Death")
		assert.is_not_nil(explosion)
		assert.is_true(explosion.dps > 0)
	end)
end)
