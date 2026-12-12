describe("TestTriggerSupports", function()
	-- Supports whose effect is a triggered skill or a minion Ignite PoB had no rule for (exilebuild, Dec 9). Each rule is
	-- the game's own text: the gem descriptions and the Armour Break keyword.
	local function near(a, b, tol)
		return math.abs(a - b) < (tol or 0.001) * math.max(1, math.abs(b))
	end
	local function equip(...)
		for _, raw in ipairs({ ... }) do
			build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. raw)
			build.itemsTab:AddDisplayItem()
		end
	end
	local function bare(config)
		config.enemyIsBoss = "None"
		config.enemyFireResist, config.enemyColdResist, config.enemyLightningResist = 0, 0, 0
		return config
	end
	-- Paste `gems` as group 1, make the active skill named `skill` the main skill, and calculate.
	local function run(gems, skill, customMods, config)
		build.configTab.input.customMods = customMods or ""
		for k, v in pairs(config or {}) do
			build.configTab.input[k] = v
		end
		build.skillsTab:PasteSocketGroup(gems)
		build.mainSocketGroup = 1
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local g = build.skillsTab.socketGroupList[1]
		for j, ds in ipairs(g.displaySkillList) do
			if ds.activeEffect.grantedEffect.name == skill then
				g.mainActiveSkill = j
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv
	end

	it("parses Armour Break Duration as itself, not as Armour", function()
		newBuild()
		local _, env = run("Quarterstaff Strike 20/0  1", "Quarterstaff Strike", "100% increased Armour Break Duration")
		assert.are.equals(100, env.player.modDB:Sum("INC", nil, "ArmourBreakDuration"))
		assert.are.equals(0, env.player.modDB:Sum("INC", nil, "Armour"))
	end)

	it("Armour Explosion goes off once per Full Break, never faster than Fully Broken Armour lasts", function()
		-- "Supported Skills trigger an Explosion when they Fully Break an enemy's Armour"; the keyword: Fully Broken for
		-- 12 seconds, and Armour still Fully Broken can't be brought to 0 again
		local gems = "Quarterstaff Strike 20/0  1\nArmour Explosion 20/0  1"
		newBuild()
		equip("Wrapped Quarterstaff")
		local unset = run(gems, "Armour Explosion", nil, bare {})
		assert.is_true(unset.AverageDamage > 0)
		assert.are.equals(0, unset.TotalDPS)
		assert.are.equals(0, unset.CombinedDPS)
		newBuild()
		equip("Wrapped Quarterstaff")
		local fast = run(gems, "Armour Explosion", nil, bare { fullyBreakArmourEvery = 3 })
		assert.is_true(near(fast.HitTime, 12))
		assert.is_true(near(fast.TotalDPS, fast.AverageDamage / 12, 0.01))
		newBuild()
		equip("Wrapped Quarterstaff")
		local longer = run(gems, "Armour Explosion", "100% increased Armour Break Duration", bare { fullyBreakArmourEvery = 3 })
		assert.is_true(near(longer.HitTime, 24))
		newBuild()
		equip("Wrapped Quarterstaff")
		local slow = run(gems, "Armour Explosion", nil, bare { fullyBreakArmourEvery = 30 })
		assert.is_true(near(slow.HitTime, 30))
	end)

	it("Battershout deals 40% of the target's Armour as Physical damage, once per Full Break", function()
		-- "Deals Physical Damage equal to 40% Broken Armour of the target"; Fully Broken, so the target's Armour is 0
		-- when the hit lands. 1.0 added a flat 215-322 Physical at level 20, so the Armour part is what grows with it:
		-- the same step in Armour adds the same damage
		local gems = "Infernal Cry 20/0  1\nBattershout 20/0  1"
		newBuild()
		local a, envA = run(gems, "Battershout", nil, bare { enemyArmour = 5000, conditionEnemyArmourBroken = true, fullyBreakArmourEvery = 12 })
		newBuild()
		local b = run(gems, "Battershout", nil, bare { enemyArmour = 10000, conditionEnemyArmourBroken = true, fullyBreakArmourEvery = 12 })
		newBuild()
		local c = run(gems, "Battershout", nil, bare { enemyArmour = 15000, conditionEnemyArmourBroken = true, fullyBreakArmourEvery = 12 })
		assert.is_true(near(a.BattershoutBrokenArmour, 5000))
		assert.is_true(a.AverageDamage > 0 and b.AverageDamage > a.AverageDamage)
		assert.is_true(near(c.AverageDamage - b.AverageDamage, b.AverageDamage - a.AverageDamage, 0.01),
			"steps " .. (b.AverageDamage - a.AverageDamage) .. " " .. (c.AverageDamage - b.AverageDamage))
		assert.is_true(a.HitTime >= 12)
		newBuild()
		local unset = run(gems, "Battershout", nil, bare { enemyArmour = 5000 })
		assert.are.equals(0, unset.TotalDPS)
	end)

	it("Living Lightning attacks 3 times per Lightning Hit of its skill, at most one minion per cooldown", function()
		-- "Trigger Living Lightning on dealing Lightning Damage", "Minions disperse after 3 Attacks", 0.2 s cooldown
		local gems = "Spark 20/0  1\nLiving Lightning I 20/0  1"
		newBuild()
		local out, env = run(gems, "Living Lightning", "+200 to Spirit", bare {})
		assert.is_true(out.LivingLightningSourceRate > 0, "no Lightning source")
		local minions = math.min(out.LivingLightningSourceRate, 5)
		assert.is_true(near(out.LivingLightningAttacksPerSecond, 3 * minions, 0.01))
		assert.is_true(near(env.minion.output.HitSpeed, out.LivingLightningAttacksPerSecond, 0.01))
		newBuild()
		local capped = run(gems, "Living Lightning", "+200 to Spirit\n2000% increased Cast Speed", bare {})
		assert.is_true(capped.LivingLightningSourceRate > 5)
		assert.is_true(near(capped.LivingLightningAttacksPerSecond, 15, 0.01))
	end)

	it("Infernal Legion's minions Ignite as though dealing 10% of their Life as Fire Damage", function()
		-- "Ignite Enemies ... as though dealing Base Fire Damage equal to 10% of Minion's Maximum Life"
		local gems = "Skeletal Reaver 20/0  1\nInfernal Legion I 20/0  1"
		newBuild()
		local _, env = run(gems, "Skeletal Reaver Minion", "+200 to Spirit", bare {})
		local m = env.minion.output
		assert.is_true(m.Life > 0)
		assert.is_true(m.InfernalLegionIgniteDPS > 0)
		assert.is_true(m.IgniteDPS >= m.InfernalLegionIgniteDPS)
		-- the base is the minion's Fire Hit: 100% more Fire Damage doubles it
		newBuild()
		local _, env2 = run(gems, "Skeletal Reaver Minion", "+200 to Spirit\nMinions deal 100% more Fire Damage", bare {})
		assert.is_true(near(env2.minion.output.InfernalLegionIgniteDPS / m.InfernalLegionIgniteDPS, 2, 0.01),
			"ratio " .. env2.minion.output.InfernalLegionIgniteDPS / m.InfernalLegionIgniteDPS)
		-- without the support, no such Ignite
		newBuild()
		local _, env3 = run("Skeletal Reaver 20/0  1", "Skeletal Reaver Minion", "+200 to Spirit", bare {})
		assert.is_nil(env3.minion.output.InfernalLegionIgniteDPS)
	end)
end)
