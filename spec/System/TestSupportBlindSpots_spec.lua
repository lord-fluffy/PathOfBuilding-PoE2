describe("TestSupportBlindSpots", function()
	-- Support stats the game gives that PoB had no rule for (exilebuild's supports census): each rule here is the
	-- game's own text for the stat. Buffs a support grants on an event are Configuration boxes, off unless set.
	local function run(groups, customMods, config)
		build.configTab.input.customMods = customMods or ""
		for k, v in pairs(config or {}) do
			build.configTab.input[k] = v
		end
		for _, g in ipairs(groups) do
			build.skillsTab:PasteSocketGroup(g)
		end
		build.mainSocketGroup = 1
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end
	local function withWeapon(base)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. base)
		build.itemsTab:AddDisplayItem()
	end
	local function near(a, b, tol)
		return math.abs(a - b) < (tol or 0.001) * math.max(1, math.abs(b))
	end
	local function slam(support, customMods, config)
		withWeapon("Marauding Mace")
		return run({ "Leap Slam 20/0  1" .. (support and ("\n" .. support .. " 20/0  1") or "") }, customMods, config)
	end

	-- Physical hits lose less to the enemy's Armour the larger they are, so each support is compared with an equal plain
	-- line on a build without it, never with a ratio
	it("Combo Finisher: Supported Skills deal more Damage", function()
		local one = slam("Combo Finisher I")
		local two = slam("Combo Finisher II")
		assert.is_true(one.TotalDPS > 0)
		-- 1.0: 40% and 50% (were 25% and 40%)
		assert.is_true(near(one.TotalDPS, slam(nil, "40% more Damage").TotalDPS))
		assert.is_true(near(two.TotalDPS, slam(nil, "50% more Damage").TotalDPS))
	end)

	it("Elemental Confluence: 5% more Attack Damage for each Elemental Ailment on the enemy", function()
		-- 1.0 renamed Elemental Armament III and made it 5% per ailment (was 12%); its 20% more Elemental Attack damage
		-- doesn't touch a Physical slam
		assert.is_true(near(slam("Elemental Confluence").TotalDPS, slam(nil).TotalDPS))
		local both = { conditionEnemyIgnited = true, conditionEnemyChilled = true }
		-- additive within the one stat: 1 + 2 x 5%
		assert.is_true(near(slam("Elemental Confluence", nil, both).TotalDPS, slam(nil, "10% more Attack Damage", both).TotalDPS))
	end)

	it("Uruk's Smelting: 5% increased Physical Damage taken per Full Break, up to 20%", function()
		local zero = slam("Uruk's Smelting")
		local two = slam("Uruk's Smelting", nil, { uruksSmeltingFullBreaks = 2 })
		local six = slam("Uruk's Smelting", nil, { uruksSmeltingFullBreaks = 6 })
		assert.is_true(zero.TotalDPS > 0)
		assert.is_true(near(two.TotalDPS / zero.TotalDPS, 1.10, 0.01), "ratio " .. (two.TotalDPS / zero.TotalDPS))
		assert.is_true(near(six.TotalDPS / zero.TotalDPS, 1.20, 0.01), "ratio " .. (six.TotalDPS / zero.TotalDPS))
		-- without the support the box does nothing
		assert.is_true(near(slam(nil, nil, { uruksSmeltingFullBreaks = 4 }).TotalDPS, slam(nil).TotalDPS))
	end)

	it("Tectonic Slams: 35% less Aftershock damage and 15% less Attack Speed", function()
		local chance = "100% chance for Slam Skills you use yourself to cause an additional Aftershock"
		local slower = slam(nil, chance .. "\n15% less Attack Speed")
		local tectonic = slam("Tectonic Slams", chance)
		assert.is_true(near(tectonic.Speed, slower.Speed))
		-- per use: the Slam plus one Aftershock at 65% (1.0; was 45% less), against the Slam plus a full one
		assert.is_true(near(tectonic.TotalDPS / slower.TotalDPS, 1.65 / 2), "ratio " .. (tectonic.TotalDPS / slower.TotalDPS))
	end)

	it("Thrill of the Kill: Attacks Gain 25% of Damage as Lightning while the buff is up", function()
		assert.is_true(near(slam("Thrill of the Kill II").TotalDPS, slam(nil).TotalDPS))
		local up = slam("Thrill of the Kill II", nil, { thrillOfTheKillActive = true })
		assert.is_true(near(up.TotalDPS, slam(nil, "Gain 25% of Damage as Extra Lightning Damage").TotalDPS), "up " .. up.TotalDPS)
	end)

	it("Practical Magic: increased Spell damage after a Heavy Stun", function()
		newBuild()
		local off = run({ "Spark 20/0  1\nPractical Magic II 20/0  1" })
		newBuild()
		local on = run({ "Spark 20/0  1\nPractical Magic II 20/0  1" }, nil, { practicalMagicActive = true })
		assert.is_true(off.TotalDPS > 0)
		assert.is_true(near(on.TotalDPS / off.TotalDPS, 1.40, 0.01), "ratio " .. (on.TotalDPS / off.TotalDPS))
	end)

	it("Bhatair's Vengeance: 1% of Damage as Cold for each 2 Rage after a Freeze", function()
		local rage = "Gain 5 Rage on Melee Hit"
		local off = slam("Bhatair's Vengeance", rage, { multiplierRage = 30 })
		local on = slam("Bhatair's Vengeance", rage, { multiplierRage = 30, shatterFangActive = true })
		assert.is_true(near(off.TotalDPS, slam(nil, rage, { multiplierRage = 30 }).TotalDPS))
		-- 30 Rage: 15% of Damage as Cold
		local plain = slam(nil, rage .. "\nGain 15% of Damage as Extra Cold Damage", { multiplierRage = 30 })
		assert.is_true(near(on.TotalDPS, plain.TotalDPS), "on " .. on.TotalDPS .. " plain " .. plain.TotalDPS)
	end)

	it("Echoing Cry: Supported Skills deal 40% less Damage", function()
		newBuild()
		run({ "Infernal Cry 20/0  1\nEchoing Cry 20/0  1" })
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.is_true(near(skill.skillModList:More(skill.skillCfg, "Damage"), 0.6))
	end)

	it("Long Fuse: Detonations deal more Damage", function()
		withWeapon("Makeshift Crossbow")
		local fuse = run({ "Explosive Grenade 20/0  1\nLong Fuse II 20/0  1" })
		withWeapon("Makeshift Crossbow")
		local plain = run({ "Explosive Grenade 20/0  1" }, "35% more Damage")
		assert.is_true(fuse.AverageDamage > 0)
		assert.is_true(near(fuse.AverageDamage, plain.AverageDamage), "fuse " .. fuse.AverageDamage .. " plain " .. plain.AverageDamage)
	end)

	it("Uhtred's Constellation: more Damage per different Skill with a Cooldown used recently", function()
		newBuild()
		local none = run({ "Frost Bomb 20/0  1\nUhtred's Constellation 1/0  1" })
		assert.is_true(none.TotalDPS > 0)
		newBuild()
		local three = run({ "Frost Bomb 20/0  1\nUhtred's Constellation 1/0  1" }, nil, { uhtredsCooldownSkillsUsed = 3 })
		-- a Cold spell: no Armour to bend the ratio. 1 + 3 x 8%
		assert.is_true(near(three.TotalDPS / none.TotalDPS, 1.24, 0.01), "ratio " .. three.TotalDPS / none.TotalDPS)
	end)

	it("Profanity: more Chaos Damage for Corpses consumed on use", function()
		newBuild()
		local alone = run({ "Chaos Bolt 20/0  1" })
		newBuild()
		local none = run({ "Chaos Bolt 20/0  1\nPervasive Profanity 20/0  1" })
		assert.is_true(alone.TotalDPS > 0)
		assert.is_true(near(none.TotalDPS, alone.TotalDPS))
		newBuild()
		local four = run({ "Chaos Bolt 20/0  1\nPervasive Profanity 20/0  1" }, nil, { profanityCorpsesConsumed = 4 })
		newBuild()
		local plain = run({ "Chaos Bolt 20/0  1" }, "20% more Chaos Damage")
		assert.is_true(near(four.TotalDPS, plain.TotalDPS), "four " .. four.TotalDPS .. " plain " .. plain.TotalDPS)
		-- at most 10 Corpses a use
		newBuild()
		local many = run({ "Chaos Bolt 20/0  1\nPervasive Profanity 20/0  1" }, nil, { profanityCorpsesConsumed = 30 })
		newBuild()
		local ten = run({ "Chaos Bolt 20/0  1" }, "50% more Chaos Damage")
		assert.is_true(near(many.TotalDPS, ten.TotalDPS))
		-- Profanity (Profanity I before 1.0): one Corpse is enough
		newBuild()
		local one = run({ "Chaos Bolt 20/0  1\nProfanity 20/0  1" }, nil, { profanityCorpsesConsumed = 1 })
		newBuild()
		local thirty = run({ "Chaos Bolt 20/0  1" }, "30% more Chaos Damage")
		assert.is_true(near(one.TotalDPS, thirty.TotalDPS))
	end)

	it("Battershout: its explosion deals 50% more Damage against Unique enemies", function()
		newBuild()
		run({ "Infernal Cry 20/0  1\nBattershout 20/0  1" }, nil, { enemyIsBoss = "Pinnacle" })
		local explosion
		for _, s in ipairs(build.calcsTab.mainEnv.player.activeSkillList) do
			if s.activeEffect.grantedEffect.id == "TriggeredBattershoutExplosionPlayer" then explosion = s end
		end
		assert.is_not_nil(explosion)
		assert.is_true(near(explosion.skillModList:More(explosion.skillCfg, "Damage"), 1.5))
	end)
end)
