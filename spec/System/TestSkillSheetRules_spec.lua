describe("TestSkillSheetRules", function()
	-- Skill stats exilebuild's mechanic sheets found PoB had no rule for (Dec 8): each rule is the game's own text.
	local function near(a, b, tol)
		return math.abs(a - b) < (tol or 0.001) * math.max(1, math.abs(b))
	end
	local function equip(...)
		for _, raw in ipairs({ ... }) do
			build.itemsTab:CreateDisplayItemFromRaw("New Item\n" .. raw)
			build.itemsTab:AddDisplayItem()
		end
	end
	local BIG = "Adds 1000 to 1000 Physical Damage to Attacks"
	-- an enemy with no resistances or armour, so the extra damage of each type isn't mitigated differently
	local function bare(config)
		config.enemyIsBoss = "None"
		config.enemyFireResist, config.enemyColdResist, config.enemyLightningResist, config.enemyArmour = 0, 0, 0, 0
		return config
	end
	-- Paste `gem` as its own group, make its `skill` (an active skill the gem grants) the main skill, optionally pick
	-- the stat set labelled `set`, and calculate.
	local function run(gem, skill, set, customMods, config)
		build.configTab.input.customMods = customMods or ""
		for k, v in pairs(config or {}) do
			build.configTab.input[k] = v
		end
		build.skillsTab:PasteSocketGroup(gem)
		build.mainSocketGroup = 1
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		local g = build.skillsTab.socketGroupList[1]
		for j, ds in ipairs(g.displaySkillList) do
			if ds.activeEffect.grantedEffect.name == skill then
				g.mainActiveSkill = j
				if set then
					local effect = ds.activeEffect.grantedEffect
					for i, s in ipairs(effect.statSets) do
						if s.label == set then
							ds.activeEffect.srcInstance.statSet = { [effect.id] = i }
						end
					end
					build.skillsTab:ProcessSocketGroup(g)
				end
			end
		end
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("Hailstorm Rounds hits each enemy at most once every 0.2 seconds", function()
		-- "Can Hit each enemy only once every 0.2 seconds" (rain_hit_delay_ms 200)
		newBuild()
		equip("Makeshift Crossbow")
		local slow = run("Hailstorm Rounds 20/0  1", "Hailstorm Rounds")
		assert.is_true(slow.TotalDPS > 0)
		assert.is_true(slow.Speed < 5)
		-- a slower skill keeps its own rate: one Hit per bolt
		assert.is_true(near(slow.HitSpeed, slow.Speed))
		assert.is_true(near(slow.TotalDPS, slow.AverageDamage * slow.Speed, 0.01))
		newBuild()
		equip("Makeshift Crossbow")
		local fast = run("Hailstorm Rounds 20/0  1", "Hailstorm Rounds", nil,
			"1000% increased Attack Speed\n1000% increased Reload Speed")
		assert.is_true(fast.Speed > 5)
		assert.is_true(near(fast.HitSpeed, 5))
		assert.is_true(near(fast.TotalDPS, fast.AverageDamage * 5, 0.01))
	end)

	it("Shield Wall deals 100% more Damage when the player shatters it", function()
		-- "100% more Damage if destroyed by your Skills" (shield_wall_damage_+%_final_when_slammed)
		newBuild()
		equip("Splintered Tower Shield")
		local base = run("Shield Wall 20/0  1", "Shield Wall", nil, nil, bare {})
		newBuild()
		equip("Splintered Tower Shield")
		local shattered = run("Shield Wall 20/0  1", "Shield Wall", nil, nil, bare { shieldWallShatteredByYou = true })
		assert.is_true(base.AverageDamage > 0)
		-- quality adds to the same stat, 2% per quality: 100% more at quality 0, 140% at 20
		local quality = build.skillsTab.socketGroupList[1].gemList[1].quality or 0
		assert.is_true(near(shattered.AverageDamage / base.AverageDamage, 2 + 0.02 * quality, 0.01),
			"ratio " .. shattered.AverageDamage / base.AverageDamage .. " at quality " .. quality)
	end)

	it("Tempest Bell's Shockwave gains 30% of Physical as each Element matching an Ailment on the Bell", function()
		-- "Gains 30% of Physical Damage as Extra Damage of each Type matching an Elemental Ailment on the Bell"
		newBuild()
		equip("Wrapped Quarterstaff")
		local plain = run("Tempest Bell 20/0  1", "Tempest Bell", "Shockwave", BIG, bare {})
		assert.is_true(plain.AverageDamage > 0)
		assert.are.equals(0, plain.MainHand.FireHitAverage or 0)
		newBuild()
		equip("Wrapped Quarterstaff")
		local all = run("Tempest Bell 20/0  1", "Tempest Bell", "Shockwave", BIG, bare { tempestBellFireAilment = true, tempestBellColdAilment = true, tempestBellLightningAilment = true })
		-- each element 30% of the physical hit, nothing else on the build to scale it
		assert.is_true(near(all.AverageDamage / plain.AverageDamage, 1.9, 0.02), "all three: " .. all.AverageDamage / plain.AverageDamage)
		newBuild()
		equip("Wrapped Quarterstaff")
		local ignited = run("Tempest Bell 20/0  1", "Tempest Bell", "Shockwave", BIG, bare { tempestBellFireAilment = true })
		assert.is_true(near(ignited.AverageDamage / plain.AverageDamage, 1.3, 0.02), "ignited: " .. ignited.AverageDamage / plain.AverageDamage)
		-- the Bell's own impact doesn't gain it
		newBuild()
		equip("Wrapped Quarterstaff")
		local impact = run("Tempest Bell 20/0  1", "Tempest Bell", "Impact", BIG, bare {})
		newBuild()
		equip("Wrapped Quarterstaff")
		local impactAll = run("Tempest Bell 20/0  1", "Tempest Bell", "Impact", BIG, bare { tempestBellFireAilment = true, tempestBellColdAilment = true, tempestBellLightningAilment = true })
		assert.is_true(impact.AverageDamage > 0)
		assert.is_true(near(impactAll.AverageDamage, impact.AverageDamage))
	end)
end)
