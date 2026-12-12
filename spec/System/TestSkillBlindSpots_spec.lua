describe("TestSkillBlindSpots", function()
	-- Skill stats the game gives that PoB had no rule for (Dec 7, exilebuild's mechanic sheets): each rule here is the
	-- game's own text for the stat.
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

	it("Sundered Armour: an additional 25% Physical damage taken from Hits on Fully Broken Armour, for every skill", function()
		-- "increases the Physical damage they take from Hits by an additional 25%. This effect stacks with the target's
		-- normal Fully Broken Armour" (keyword SunderedArmour, 1.0; Fully Broken Armour is 25% too)
		withWeapon("Marauding Mace")
		local alone = run({ "Leap Slam 20/0  1" }, nil, { conditionEnemyArmourBroken = true })
		withWeapon("Marauding Mace")
		local beside = run({ "Leap Slam 20/0  1", "Sunder 20/0  1" }, nil, { conditionEnemyArmourBroken = true })
		assert.is_true(alone.TotalDPS > 0)
		assert.is_true(near(beside.TotalDPS / alone.TotalDPS, 1.5 / 1.25))
		-- nothing without Fully Broken Armour
		withWeapon("Marauding Mace")
		local unbroken = run({ "Leap Slam 20/0  1" })
		withWeapon("Marauding Mace")
		local unbrokenBeside = run({ "Leap Slam 20/0  1", "Sunder 20/0  1" })
		assert.is_true(near(unbrokenBeside.TotalDPS, unbroken.TotalDPS))
	end)

	it("Ember Fusillade: 5% more for each previous Ember, averaged over a full Fusillade when the player says so", function()
		newBuild()
		local single = run({ "Ember Fusillade 20/0  1" })
		assert.are.equals(10, single.EmberFusilladeEmbers)
		newBuild()
		local full = run({ "Ember Fusillade 20/0  1" }, nil, { fullFusillade = true })
		-- 10 Embers: 0, 5, ..., 45% more, 22.5% on average
		assert.is_true(near(full.TotalDPS / single.TotalDPS, 1.225, 0.01)) -- PoB rounds each hit
		-- "Modifiers to number of Projectiles instead apply to number of Embers accumulated"
		newBuild()
		local twelve = run({ "Ember Fusillade 20/0  1" }, "100% chance for Spell Skills to fire 2 additional Projectiles", { fullFusillade = true })
		assert.are.equals(12, twelve.EmberFusilladeEmbers)
		newBuild()
		local twelveSingle = run({ "Ember Fusillade 20/0  1" }, "100% chance for Spell Skills to fire 2 additional Projectiles")
		assert.is_true(near(twelve.TotalDPS / twelveSingle.TotalDPS, 1.275, 0.01))
	end)

	it("His Scattering Calamity: 10% more for each previous Wellsprite", function()
		newBuild()
		local single = run({ "skillId:ScatteringCalamityPlayer His Scattering Calamity 20/0  1" })
		newBuild()
		local full = run({ "skillId:ScatteringCalamityPlayer His Scattering Calamity 20/0  1" }, nil, { fullFusillade = true })
		assert.is_true(single.TotalDPS > 0)
		assert.is_true(near(full.TotalDPS / single.TotalDPS, 1.45, 0.01))
	end)

	it("Heat: grenades gain 50% of damage as Fire when there is Heat to consume", function()
		withWeapon("Makeshift Crossbow")
		local cold = run({ "Explosive Grenade 20/0  1" })
		withWeapon("Makeshift Crossbow")
		local hot = run({ "Explosive Grenade 20/0  1" }, nil, { heatToConsume = true })
		assert.is_true(cold.AverageDamage > 0)
		-- all of its damage gains 50% as extra Fire: the extra Fire is scaled like Fire, so at least 1.5 times with
		-- nothing else on the build
		assert.is_true(hot.AverageDamage > cold.AverageDamage * 1.49)
		assert.is_true(build.configTab.input.heatToConsume)
	end)
	local function part(index)
		local gem = build.skillsTab.socketGroupList[1].gemList[1]
		local id = gem.gemData.grantedEffect.id
		gem.statSet = { [id] = index }
		gem.statSetCalcs = { [id] = index }
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("Rake: up to 100% more over the distance travelled (the stat PoB mapped had been renamed)", function()
		withWeapon("Hardwood Spear")
		local near0 = run({ "Rake 20/0  1" }, "+100000 to Accuracy Rating", { enemyDistance = 0 })
		withWeapon("Hardwood Spear")
		local far = run({ "Rake 20/0  1" }, "+100000 to Accuracy Rating", { enemyDistance = 50 })
		assert.is_true(near0.TotalDPS > 0)
		assert.is_true(near(far.TotalDPS / near0.TotalDPS, 2, 0.03)) -- PoB rounds each hit (a low-level spear)
	end)

	it("Enfeeble: its less Damage applies to Unique enemies too", function()
		newBuild()
		run({ "Enfeeble 20/0  1" }, nil, { enemyIsBoss = "Pinnacle" })
		-- PoB lowers curse effect on bosses; before, the curse did nothing at all to a Unique enemy
		assert.is_true(build.calcsTab.mainEnv.enemyDB:More(nil, "Damage") < 0.9)
		newBuild()
		run({ "Enfeeble 20/0  1" }, nil, { enemyIsBoss = "None" })
		assert.is_true(near(build.calcsTab.mainEnv.enemyDB:More(nil, "Damage"), 0.71))
	end)

	it("Shattering Spite: 20% more per Bloodstone Lance on the enemy, 50% less Magnitude of damaging Ailments", function()
		-- no enemy Armour: a Physical hit 3 times as big loses less to Armour, and the test is about the multiplier
		withWeapon("Hardwood Spear")
		local none = run({ "skillId:ShatteringSpitePlayer Shattering Spite 20/0  1" }, nil, { enemyArmour = 0 })
		withWeapon("Hardwood Spear")
		local ten = run({ "skillId:ShatteringSpitePlayer Shattering Spite 20/0  1" }, nil, { bloodstoneLances = 10, enemyArmour = 0 })
		assert.is_true(none.TotalDPS > 0)
		assert.is_true(near(ten.TotalDPS / none.TotalDPS, 3, 0.01))
		local mods = build.calcsTab.mainEnv.player.mainSkill.skillModList
		assert.is_true(near(mods:More({ keywordFlags = KeywordFlag.Bleed }, "AilmentMagnitude"), 0.5))
	end)

	it("Thrashing Vines: Overgrown vines deal 50% more", function()
		withWeapon("Hardwood Spear")
		local overgrown = run({ "Thrashing Vines 20/0  1" }, nil, { vinesOvergrown = true })
		-- the same as any 50% more Damage (Physical hits gain a little more: the enemy's Armour stops less of a bigger hit)
		withWeapon("Hardwood Spear")
		local more = run({ "Thrashing Vines 20/0  1" }, "50% more Damage")
		assert.is_true(overgrown.TotalDPS > 0)
		assert.is_true(near(overgrown.TotalDPS, more.TotalDPS))
	end)

	it("Crushing Fear: its Shockwave deals 10% more per Power of the killed target", function()
		withWeapon("Wrapped Quarterstaff")
		run({ "skillId:CrushingFearPlayer Crushing Fear 20/0  1" }, "200% more Damage")
		local more = part(2)
		withWeapon("Wrapped Quarterstaff")
		run({ "skillId:CrushingFearPlayer Crushing Fear 20/0  1" }, nil, { crushingFearCulledPower = 20 })
		local unique = part(2)
		-- a Unique monster has 20 Power: 200% more
		assert.is_true(unique.TotalDPS > 0)
		assert.is_true(near(unique.TotalDPS, more.TotalDPS))
	end)

	it("Bonestorm: 200% more Impale Magnitude", function()
		newBuild()
		run({ "Bonestorm 20/0  1" })
		local mods = build.calcsTab.mainEnv.player.mainSkill.skillModList
		assert.is_true(near(mods:More(nil, "ImpaleEffect"), 3))
	end)

	it("Firestorm: a Fire Infusion grants 100% increased Damage and 100% increased bolt frequency", function()
		newBuild()
		local plain = run({ "Firestorm 20/0  1" })
		newBuild()
		local infused = run({ "Firestorm 20/0  1" }, nil, { firestormFireInfused = true })
		assert.is_true(plain.TotalDPS > 0)
		-- bolts every 0.1 s instead of 0.2, but each enemy can be Hit only once every 0.15 s
		assert.is_true(near(plain.HitTime, 0.2))
		assert.is_true(near(infused.HitTime, 0.15))
		assert.is_true(near(infused.TotalDPS / plain.TotalDPS, 2 * 0.2 / 0.15, 0.01))
	end)

	it("Projectile Speed applies to a bow Projectile's Damage once, with Feathered Fletching and Ballistics (Projectile Acceleration III before 1.0)", function()
		-- both say "Increases and Reductions to Projectile Speed also apply to Damage": which modifiers count, not a copy each
		local function gain(fletching)
			local mods = "+100000 to Accuracy Rating" .. (fletching and (string.char(10) .. "Increases and Reductions to Projectile Speed also apply to Damage with Bows") or "")
			withWeapon("Crude Bow")
			local base = run({ "Ice Shot 20/0  1" .. string.char(10) .. "Ballistics 20/0  1" }, mods)
			withWeapon("Crude Bow")
			local faster = run({ "Ice Shot 20/0  1" .. string.char(10) .. "Ballistics 20/0  1" }, mods .. string.char(10) .. "40% increased Projectile Speed")
			return faster.TotalDPS / base.TotalDPS
		end
		assert.is_true(gain(false) > 1.01)
		assert.is_true(near(gain(true), gain(false)))
	end)

	it("Hammer of the Gods: used at most once per hammer, 2.5 s whatever the Duration (no Glory while it falls)", function()
		-- 1.0: "Hammerfall delay is 2.5 seconds" (skill_unscalable_fall_time_ms), no longer its Duration
		withWeapon("Marauding Mace")
		local out = run({ "Hammer of the Gods 20/0  1" }, "500% increased Attack Speed")
		local lock = (out.MainHand or out).GloryLockout
		assert.is_true(lock and near(lock, 2.5))
		assert.is_true(near(out.Speed, 1 / lock))
		withWeapon("Marauding Mace")
		local longer = run({ "Hammer of the Gods 20/0  1" }, "500% increased Attack Speed" .. string.char(10) .. "100% increased Skill Effect Duration")
		assert.is_true(near((longer.MainHand or longer).GloryLockout, 2.5))
		assert.is_true(near(longer.TotalDPS, out.TotalDPS, 0.01))
	end)

	it("Dark Consequences: one explosion per Witchtoad, 4 a second in each Cursed Ground, not faster with Cast Speed", function()
		newBuild()
		local one = run({ "Despair 20/0  1" .. string.char(10) .. "Doedre's Undoing 1/0  1" })
		-- the explosion is the group's second skill
		build.skillsTab.socketGroupList[1].mainActiveSkill = 2
		build.buildFlag = true
		runCallback("OnFrame")
		one = build.calcsTab.mainOutput
		assert.are.equals(4, one.WitchtoadExplosionsPerSecond)
		assert.is_true(near(one.HitTime, 0.25))
		newBuild()
		run({ "Despair 20/0  1" .. string.char(10) .. "Doedre's Undoing 1/0  1" }, "100% increased Cast Speed", { doedreCursedGroundAreas = 2 })
		build.skillsTab.socketGroupList[1].mainActiveSkill = 2
		build.buildFlag = true
		runCallback("OnFrame")
		local two = build.calcsTab.mainOutput
		assert.are.equals(8, two.WitchtoadExplosionsPerSecond)
		assert.is_true(near(two.TotalDPS, one.TotalDPS * 2, 0.01))
	end)

end)
