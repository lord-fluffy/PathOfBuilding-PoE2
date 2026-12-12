describe("TestSkillLimit", function()
	-- Limit (the game's keyword text): "Certain skills can only have a limited number of effects active at once. If a new
	-- effect is created while at the maximum number of effects, the oldest effect will disappear." A +Limit line is
	-- more effects up at once (SkillLimit), not more cooldown uses.
	local function calc(group, customMods)
		newBuild()
		build.skillsTab:PasteSocketGroup(group)
		build.configTab.input.customMods = customMods or ""
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.player.mainSkill
	end

	it("parses every Limit line as SkillLimit", function()
		for line, value in pairs({
			["Skills have +1 to Limit"] = 1,
			["+2 to Limit for Elemental Skills"] = 2,
			["Orb Skills have +1 to Limit"] = 1,
			["Storm Skills have +1 to Limit"] = 1,
			["Fissure Skills have +1 to Limit"] = 1,
		}) do
			local mods = modLib.parseMod(line)
			assert.is_not_nil(mods, line)
			assert.are.equals("SkillLimit", mods[1].name, line)
			assert.are.equals(value, mods[1].value, line)
		end
	end)

	it("gives Orb of Storms more Orbs up at once", function()
		local base = calc("Orb of Storms 20/0  1")
		assert.are.equals(1, base.OrbOfStormsOrbs)
		-- Multiplying Squalls (Stormweaver): Orb of Storms is a Lightning skill
		local squalls = calc("Orb of Storms 20/0  1", "+2 to Limit for Elemental Skills")
		assert.are.equals(3, squalls.OrbOfStormsOrbs)
		assert.is_true(squalls.TotalDPS > base.TotalDPS * 2.9)
		local orbSkills = calc("Orb of Storms 20/0  1", "Orb Skills have +1 to Limit")
		assert.are.equals(2, orbSkills.OrbOfStormsOrbs)
	end)

	it("adds no cooldown uses", function()
		-- Frost Wall has one Cooldown Use in 1.0 (was 3)
		local base = calc("Frost Wall 20/0  1")
		assert.are.equals(1, base.StoredUses)
		local out = calc("Frost Wall 20/0  1", "Skills have +1 to Limit\n+2 to Limit for Elemental Skills")
		assert.are.equals(1, out.StoredUses)
		-- a line that does give cooldown uses still does
		local uses = calc("Frost Wall 20/0  1", "+1 Cooldown Use")
		assert.are.equals(2, uses.StoredUses)
	end)
end)
