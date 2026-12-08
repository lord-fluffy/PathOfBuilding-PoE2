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
		assert.is_true(near(one.TotalDPS, slam(nil, "25% more Damage").TotalDPS))
		assert.is_true(near(two.TotalDPS, slam(nil, "40% more Damage").TotalDPS))
	end)

	it("Elemental Armament III: 12% more Attack Damage for each Elemental Ailment on the enemy", function()
		assert.is_true(near(slam("Elemental Armament III").TotalDPS, slam(nil).TotalDPS))
		local both = { conditionEnemyIgnited = true, conditionEnemyChilled = true }
		-- additive within the one stat: 1 + 2 x 12%
		assert.is_true(near(slam("Elemental Armament III", nil, both).TotalDPS, slam(nil, "24% more Attack Damage", both).TotalDPS))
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

	it("Tectonic Slams: 45% less Aftershock damage and 15% less Attack Speed", function()
		local chance = "100% chance for Slam Skills you use yourself to cause an additional Aftershock"
		local slower = slam(nil, chance .. "\n15% less Attack Speed")
		local tectonic = slam("Tectonic Slams", chance)
		assert.is_true(near(tectonic.Speed, slower.Speed))
		-- per use: the Slam plus one Aftershock at 55%, against the Slam plus a full one
		assert.is_true(near(tectonic.TotalDPS / slower.TotalDPS, 1.55 / 2), "ratio " .. (tectonic.TotalDPS / slower.TotalDPS))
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
end)
