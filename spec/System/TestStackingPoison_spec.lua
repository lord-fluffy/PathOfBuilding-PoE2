describe("TestStackingPoison", function()
	-- Full DPS kept only the strongest skill's Poison ("Best Poison DPS"). Poisons that can stack (Splinter of Lorrata:
	-- any number of Poisons from the weapon) all apply, so each such skill's Poison adds.
	local splinter = "Rarity: UNIQUE\nSplinter of Lorrata\nHardwood Spear\nVariant: Current\nImplicits: 1\nGrants Skill: Spear Throw\n"
		.. "Adds 3 to 8 Physical Damage\nDeal no Elemental Damage\n20% increased Melee Strike Range with this weapon\n"
		.. "Any number of Poisons from this Weapon can affect a target at the same time\nAlways Poison on Hit with this weapon"
	local plain = "New Item\nHardwood Spear"

	local groups
	local function setup(weapon)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw(weapon)
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Rapid Assault 20/0  1")
		build.skillsTab:PasteSocketGroup("Whirling Slash 20/0  1")
		build.configTab.input.customMods = "100% chance to Poison on Hit"
		build.configTab:BuildModList()
		-- only the two pasted groups (the spear grants skills of its own)
		local mine = { ["Rapid Assault"] = true, ["Whirling Slash"] = true }
		groups = { }
		for i, g in ipairs(build.skillsTab.socketGroupList) do
			local name = g.gemList[1] and g.gemList[1].nameSpec
			g.includeInFullDPS = mine[name] or false
			if mine[name] then table.insert(groups, i) end
		end
		assert.are.equals(2, #groups)
		build.mainSocketGroup = groups[1]
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function entry(out, name)
		for _, s in ipairs(out.SkillDPS or { }) do
			if s.name == name then return s end
		end
	end

	local function poisonOf(index)
		-- each skill alone: its own Poison, as Full DPS reads it
		for _, i in ipairs(groups) do build.skillsTab.socketGroupList[i].includeInFullDPS = i == index end
		build.mainSocketGroup = index
		build.buildFlag = true
		runCallback("OnFrame")
		local out = build.calcsTab.mainOutput
		local e = entry(out, "Stacking Poison DPS") or entry(out, "Best Poison DPS")
		return e and e.dps or 0
	end

	it("adds every skill's Poison when Poisons can stack", function()
		local out = setup(splinter)
		local stacking = entry(out, "Stacking Poison DPS")
		assert.is_not_nil(stacking)
		local total = stacking.dps
		local a, b = poisonOf(groups[1]), poisonOf(groups[2])
		assert.is_true(a > 0 and b > 0, a .. ", " .. b)
		assert.is_true(math.abs(total - (a + b)) < 0.01 * total, total .. " vs " .. a .. " + " .. b)
	end)

	it("keeps only the best Poison when they can't stack", function()
		local out = setup(plain)
		assert.is_nil(entry(out, "Stacking Poison DPS"))
		local best = entry(out, "Best Poison DPS")
		assert.is_not_nil(best)
		local a, b = poisonOf(groups[1]), poisonOf(groups[2])
		assert.is_true(math.abs(best.dps - math.max(a, b)) < 0.01 * best.dps, best.dps .. " vs " .. math.max(a, b))
	end)
end)
