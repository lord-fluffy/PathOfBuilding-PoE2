describe("TestRepulsionWave", function()
	-- Repulsion's wave: triggered by hitting an enemy Repulsion cursed. After a wave the curse can't be applied to that
	-- enemy for 1 s, then takes its Curse delay (1.5 s) to land, so on one target a wave goes off every 2.5 s.
	local function waveWith(group, customMods)
		newBuild()
		build.skillsTab:PasteSocketGroup(group or "Repulsion 20/0  1")
		build.configTab.input.customMods = customMods or ""
		build.configTab:BuildModList()
		runCallback("OnFrame")       -- the group's skill list exists after a calculation
		local g = build.skillsTab.socketGroupList[1]
		local found, seen = false, {}
		for i, skill in ipairs(g.displaySkillList or {}) do
			table.insert(seen, skill.activeEffect.grantedEffect.id)
			if skill.activeEffect.grantedEffect.id == "CurseOfRepulsionShockwavePlayer" then
				g.mainActiveSkill = i
				found = true
			end
		end
		assert.is_true(found, "no Repulsion Wave in the group: " .. table.concat(seen, ", "))
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function near(a, b)
		return math.abs(a - b) < 0.001 * math.max(1, math.abs(b))
	end

	-- 1 s when the curse can't land again, then its delay rounded up to a server tick (33 ms), as PoB's Curse Delay is
	local function cycle(delay)
		return 1 + math.ceil(delay * data.misc.ServerTickRate) / data.misc.ServerTickRate
	end

	it("goes off once per curse cycle on one target", function()
		local out = waveWith()
		assert.is_true(near(out.RepulsionCurseCycle, cycle(1.5)))
		assert.is_true(near(out.HitTime, cycle(1.5)))
		assert.is_true(out.AverageDamage > 0)
		assert.is_true(near(out.TotalDPS, out.AverageDamage / cycle(1.5)))
	end)

	it("waits longer when the curse takes longer to land", function()
		local out = waveWith("Repulsion 20/0  1\nRitualistic Curse 20/0  1")
		assert.is_true(near(out.RepulsionCurseCycle, cycle(1.5 * 1.3)))     -- 30% more curse delay
	end)

	it("is never faster than its cooldown", function()
		local out = waveWith(nil, "100% faster Curse Activation")
		assert.is_true(out.HitTime >= out.Cooldown)
		assert.is_true(near(out.RepulsionCurseCycle, cycle(1.5 / 2)))      -- curses land twice as fast
	end)
end)
