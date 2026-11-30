describe("TestOrbOfStorms", function()
	-- Orb of Storms is placed and fires on its own: "a bolt every 4 seconds, and when you cast a Spell near the Orb",
	-- expiring after 6 bolts or 12 s, Limit 1 Orb. Its damage is per bolt, not per cast.
	local function orb(group, customMods, nearby)
		newBuild()
		build.skillsTab:PasteSocketGroup(group or "Orb of Storms 20/0  1")
		build.configTab.input.customMods = customMods or ""
		build.configTab.input.orbOfStormsNearbySpells = nearby
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function near(a, b)
		return math.abs(a - b) < 0.001 * math.max(1, math.abs(b))
	end

	it("fires on its timer, not at cast speed", function()
		local out = orb()
		assert.are.equals(1, out.OrbOfStormsOrbs)
		-- 3 bolts fit in its 12 s (rounded up to a server tick)
		assert.is_true(near(out.OrbOfStormsBoltsPerSecond, 3 / out.Duration))
		assert.is_true(near(out.HitTime, out.Duration / 3))
		local faster = orb(nil, "100% increased Cast Speed")
		assert.is_true(out.TotalDPS > 0)
		assert.is_true(near(faster.TotalDPS, out.TotalDPS))
	end)

	it("fires again for each Spell cast near it", function()
		local out = orb(nil, nil, 2)
		assert.is_true(near(out.OrbOfStormsBoltsPerSecond, 3 / out.Duration + 2))
		assert.is_true(near(out.OrbOfStormsTimerBoltsPerSecond, 3 / out.Duration))
	end)

	it("counts every Orb its Limit allows", function()
		local base = orb()
		local out = orb("Orb of Storms 20/0  1\nOverabundance I 20/0  1")
		assert.are.equals(2, out.OrbOfStormsOrbs)
		-- Overabundance halves the duration: 1 bolt fits in about 6 s, from each of 2 Orbs
		assert.is_true(out.Duration < base.Duration)
		local fits = math.floor(out.Duration / 4 + 1e-6)
		assert.is_true(near(out.OrbOfStormsBoltsPerSecond, 2 * fits / out.Duration))
	end)
end)
