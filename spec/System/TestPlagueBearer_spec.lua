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

	it("counts its own Poison beside Poisons that stack", function()
		-- Splinter of Lorrata's Poisons stack and add up; the nova isn't the weapon, so its Poison takes the ordinary slot.
		-- Full DPS added the stacking ones in before the nova and compared its Poison with that sum: it never counted.
		local splinter = "Rarity: UNIQUE\nSplinter of Lorrata\nHardwood Spear\nVariant: Current\nImplicits: 1\nGrants Skill: Spear Throw\n"
			.. "Adds 3 to 8 Physical Damage\nDeal no Elemental Damage\n20% increased Melee Strike Range with this weapon\n"
			.. "Any number of Poisons from this Weapon can affect a target at the same time\nAlways Poison on Hit with this weapon"
		local function run(novaInRotation)
			newBuild()
			build.itemsTab:CreateDisplayItemFromRaw(splinter)
			build.itemsTab:AddDisplayItem()
			build.skillsTab:PasteSocketGroup("Plague Bearer 20/0  1")
			build.skillsTab:PasteSocketGroup("Whirling Slash 20/0  1")
			-- enough Poison that storage fills faster than the nova's 1 s use: it goes off once a second, its Poison always up
			build.configTab.input.customMods = "+200 to Spirit\n100% chance to Poison on Hit\nAdds 3000 to 5000 Physical Damage to Attacks"
			build.configTab:BuildModList()
			local nova, slash
			for i, g in ipairs(build.skillsTab.socketGroupList) do
				local name = g.gemList[1] and g.gemList[1].nameSpec
				if name == "Plague Bearer" then nova = i elseif name == "Whirling Slash" then slash = i end
				g.includeInFullDPS = false
			end
			build.skillsTab.socketGroupList[nova].mainActiveSkill = 2
			build.skillsTab.socketGroupList[slash].includeInFullDPS = true
			build.skillsTab.socketGroupList[nova].includeInFullDPS = novaInRotation
			build.mainSocketGroup = nova
			runCallback("OnFrame")
			return build.calcsTab.mainOutput
		end
		local without = run(false)
		local with = run(true)
		local stackingBefore = entry(without, "Stacking Poison DPS")
		local stackingAfter = entry(with, "Stacking Poison DPS")
		local nova = entry(with, "Plague Bearer")
		assert.is_not_nil(stackingBefore)
		assert.is_not_nil(nova)
		-- the nova's own Poison, one at a time (read with it as the main skill), up for its duration after each release
		local novaPoison, duration = with.PoisonDPS, with.PoisonDuration
		assert.is_true(novaPoison > 0 and duration > 0)
		local fill = math.max(with.PlagueBearerStored / (stackingBefore.dps * 0.04), 1)
		local counted = novaPoison * math.min(1, duration / fill)
		local added = stackingAfter.dps - stackingBefore.dps
		assert.is_true(math.abs(added - counted) < 0.02 * counted, added .. " added vs " .. counted .. " (fill " .. fill .. " s)")
		assert.is_true(math.abs(with.FullDPS - without.FullDPS - nova.dps - added) < 0.001 * with.FullDPS)
	end)
end)
