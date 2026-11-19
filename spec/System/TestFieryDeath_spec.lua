describe("TestFieryDeath", function()
	-- Fiery Death's explosion goes off only when an Ignited enemy dies, so it counts in Full DPS only while the enemy is
	-- Ignited (Configuration), not for every skill it supports
	local function setup(ignited)
		newBuild()
		build.skillsTab:PasteSocketGroup("Spark 20/0  1\nFiery Death 1/0  1")
		build.skillsTab.socketGroupList[1].includeInFullDPS = true
		build.configTab.input.conditionEnemyIgnited = ignited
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

	it("adds nothing to Full DPS while the enemy isn't Ignited", function()
		local out = setup(false)
		local explosion = entry(out, "Fiery Death")
		assert.is_true(explosion == nil or explosion.dps == 0, explosion and tostring(explosion.dps))
		local spark = entry(out, "Spark")
		assert.is_not_nil(spark)
		assert.is_true(math.abs(out.FullDPS - spark.dps) < 0.01 * out.FullDPS, out.FullDPS .. " vs " .. spark.dps)
	end)

	it("counts its explosion while the enemy is Ignited", function()
		local out = setup(true)
		local explosion = entry(out, "Fiery Death")
		assert.is_not_nil(explosion)
		assert.is_true(explosion.dps > 0)
	end)
end)
