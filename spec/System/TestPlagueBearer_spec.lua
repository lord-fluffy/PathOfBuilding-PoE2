describe("TestPlagueBearer", function()
	-- Plague Bearer's buff stores 4% of the Poison damage you deal, up to its cap; using the skill releases it as a nova
	-- dealing Physical damage equal to what's stored. Counted when released at full storage.
	local function setup(withSpark, inFullDPS)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nHunting Spear")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Plague Bearer 20/0  1")
		if withSpark then
			build.skillsTab:PasteSocketGroup("Spark 20/0  1")
		end
		build.configTab.input.customMods = "+200 to Spirit\n100% chance to Poison on Hit\nAll Damage from Hits Contributes to Poison Magnitude"
		build.configTab:BuildModList()
		local nova = build.skillsTab.socketGroupList[1]
		nova.mainActiveSkill = 2
		nova.includeInFullDPS = inFullDPS
		if withSpark then
			build.skillsTab.socketGroupList[2].includeInFullDPS = true
		end
		build.mainSocketGroup = 1
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function entry(out, name)
		for _, s in ipairs(out.SkillDPS or { }) do
			if s.name == name then return s end
		end
	end

	it("deals the stored cap as Physical damage, per use when nothing says how fast it fills", function()
		local out = setup(false, false)
		assert.are.equals(15257, out.PlagueBearerStored)
		assert.is_true(out.AverageDamage > 0)
		assert.is_nil(out.PlagueBearerFillTime)
	end)

	it("goes off in Full DPS each time the other skills' Poison fills its storage", function()
		local alone = setup(false, false)
		local perUse = alone.AverageDamage
		local without = setup(true, false)
		local with = setup(true, true)
		local poison = entry(with, "Best Poison DPS")
		assert.is_not_nil(poison)
		local nova = entry(with, "Plague Bearer")
		assert.is_not_nil(nova)
		local fill = math.max(15257 / (poison.dps * 0.04), 1)
		assert.is_true(math.abs(nova.dps - perUse / fill) < 0.01 * nova.dps, nova.dps .. " vs " .. perUse / fill)
		assert.is_true(with.FullDPS > without.FullDPS)
	end)
end)
