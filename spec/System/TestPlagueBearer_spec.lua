describe("TestPlagueBearer", function()
	-- Plague Bearer's buff (1.0) "Stores 6% of damage per second of Poisons", from the Poisons affecting their targets, up
	-- to its cap (22886 at level 20); using the skill releases it as a nova dealing unscalable Physical damage equal to
	-- what's stored. Counted when released at full storage.
	local function setup(withSpark, inFullDPS, releaseEvery, extraMods)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\nHunting Spear")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Plague Bearer 20/0  1")
		if withSpark then
			build.skillsTab:PasteSocketGroup("Spark 20/0  1")
		end
		build.configTab.input.customMods = "+200 to Spirit\n100% chance to Poison on Hit\nAll Damage from Hits Contributes to Poison Magnitude" .. (extraMods or "")
		build.configTab.input.plagueBearerReleaseEvery = releaseEvery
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
		assert.are.equals(22886, out.PlagueBearerStored)
		assert.is_true(out.AverageDamage > 0)
		assert.is_nil(out.PlagueBearerFillTime)
	end)

	it("deals unscalable damage: modifiers to damage don't change the nova's hit", function()
		local plain = setup(false, false).AverageDamage
		local boosted = setup(false, false, nil, "\n300% increased Physical Damage\n50% more Damage").AverageDamage
		assert.is_true(plain > 0)
		assert.is_true(math.abs(boosted - plain) < 0.001 * plain, boosted .. " vs " .. plain)
	end)

	-- Spark's own Poison figures, read with it as the main skill
	local function sparkPoison(extraMods)
		setup(true, true, nil, extraMods)
		build.mainSocketGroup = 2
		build.buildFlag = true
		runCallback("OnFrame")
		local out = build.calcsTab.mainOutput
		return out.PoisonDPS, out.PoisonStackPotential, out.PoisonStacksMax
	end

	it("goes off in Full DPS each time the other skills' Poison fills its storage", function()
		local alone = setup(false, false)
		local perUse = alone.AverageDamage
		local without = setup(true, false)
		local with = setup(true, true)
		local nova = entry(with, "Plague Bearer")
		assert.is_not_nil(nova)
		local dps, potential = sparkPoison()
		local fill = math.max(22886 / (dps * 0.06), 1)
		assert.is_true(math.abs(nova.dps - perUse / fill) < 0.01 * nova.dps, nova.dps .. " vs " .. perUse / fill)
		assert.is_true(with.FullDPS > without.FullDPS)
	end)

	it("stores from the Poisons affecting the target, not those past the Poison limit", function()
		-- 1.0: "stores Poison over time based on the magnitudes of the Poisons you have inflicted which are affecting their
		-- targets" (0.5 stored from every Poison inflicted). With a limit of 1 and more Poisons inflicted than that, only
		-- the one dealing damage fills the store
		local faster = "\n200% increased Cast Speed"
		local dps, potential, limit = sparkPoison(faster)
		assert.are.equals(1, limit)
		assert.is_true(potential > 1.5, "stack potential " .. potential)
		local perUse = setup(false, false, nil, faster).AverageDamage
		local nova = entry(setup(true, true, nil, faster), "Plague Bearer")
		local dealt = math.max(22886 / (dps * 0.06), 1)
		assert.is_true(math.abs(nova.dps - perUse / dealt) < 0.01 * nova.dps, nova.dps .. " vs " .. perUse / dealt)
	end)

	it("has no Incubating / Infecting state in Configuration (the game has none: nothing read it)", function()
		newBuild()
		build.skillsTab:PasteSocketGroup("Plague Bearer 20/0  1")
		runCallback("OnFrame")
		assert.is_nil(build.configTab.varControls.plagueBearerState)
		assert.is_not_nil(build.configTab.varControls.plagueBearerReleaseEvery)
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
		local best = entry(without, "Best Poison DPS")
		local fill = math.max(with.PlagueBearerStored / ((stackingBefore.dps + (best and best.dps or 0)) * 0.06), 1)
		local counted = novaPoison * math.min(1, duration / fill)
		local added = stackingAfter.dps - stackingBefore.dps
		assert.is_true(math.abs(added - counted) < 0.02 * counted, added .. " added vs " .. counted .. " (fill " .. fill .. " s)")
		assert.is_true(math.abs(with.FullDPS - without.FullDPS - nova.dps - added) < 0.001 * with.FullDPS)
	end)

	it("goes off no more often than the player releases it (Configuration)", function()
		-- Full DPS took the nova as released each time its storage is full; a player who releases it every 5 s gets a
		-- fifth as many, each the full stored amount (Dec 4: +1 Poison limit passives read +17% on that assumption)
		-- enough Poison that storage fills in under 5 s (the nova isn't a Spell: its own hit doesn't change)
		local boost = "\nAdds 300000 to 500000 Lightning Damage to Spells"
		local perUse = setup(false, false, nil, boost).AverageDamage
		local fast = setup(true, true, nil, boost)
		local slow = setup(true, true, 5, boost)
		local fastNova, slowNova = entry(fast, "Plague Bearer"), entry(slow, "Plague Bearer")
		assert.is_not_nil(slowNova)
		local poison = entry(slow, "Best Poison DPS")
		local fill = 22886 / (poison.dps * 0.06)
		assert.is_true(fill < 5, "fill " .. fill)
		assert.is_true(math.abs(slowNova.dps - perUse / 5) < 0.01 * slowNova.dps, slowNova.dps .. " vs " .. perUse / 5)
		assert.is_true(fastNova.dps > slowNova.dps)
		-- a release every 0 s is the same as not set: each time it's full
		local zero = setup(true, true, 0, boost)
		assert.is_true(math.abs(entry(zero, "Plague Bearer").dps - fastNova.dps) < 0.001 * fastNova.dps)
	end)
end)
