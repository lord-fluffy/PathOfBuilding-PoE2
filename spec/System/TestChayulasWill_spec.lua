describe("TestChayulasWill", function()
	local spear = "Rarity: RARE\nTest Spear\nHunting Spear\nAny number of Poisons from this Weapon can affect a target at the same time"

	local function willWith(customMods, weapon)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw(weapon or spear)
		build.itemsTab:AddDisplayItem()
		-- by its skill id, as the tree grants it (1.0: no gem of that name to socket)
		build.skillsTab:PasteSocketGroup("skillId:ArchonOfChayulaPlayer Archon of Chayula 20/0  1")
		build.skillsTab.socketGroupList[1].mainActiveSkill = 2
		build.configTab.input.customMods = "100% chance to Poison on Hit\n" .. (customMods or "")
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	local function near(a, b)
		return math.abs(a - b) < 0.001 * math.max(1, math.abs(b))
	end

	it("hits once per tornado interval for every tornado up at once", function()
		local out = willWith()
		-- a tornado every 3 s, each lasting its Duration (8 s, rounded up to a server tick) and hitting every 0.2 s
		assert.is_true(near(out.Duration, 8) or out.Duration > 8 and out.Duration < 8.05)
		assert.is_true(near(out.ChayulaTornadoes, out.Duration / 3))
		assert.is_true(near(out.HitSpeed, 5 * out.Duration / 3))
		assert.is_true(out.TotalDPS > 0)
	end)

	it("keeps more tornadoes up with more skill effect duration", function()
		local base = willWith()
		local longer = willWith("50% increased Skill Effect Duration")
		local ratio = longer.Duration / base.Duration
		assert.is_true(math.abs(ratio - 1.5) < 0.01)
		assert.is_true(near(longer.HitSpeed / base.HitSpeed, ratio))
		assert.is_true(near(longer.TotalDPS / base.TotalDPS, ratio))
	end)

	it("stacks poison from every hit when poisons can stack without limit", function()
		local base = willWith()
		local longer = willWith("50% increased Skill Effect Duration")
		assert.is_true(near(longer.PoisonDPS / base.PoisonDPS, longer.HitSpeed / base.HitSpeed))
		-- without the weapon's line only the strongest poison counts, so more hits barely add
		local plain = "New Item\nHunting Spear"
		local strongest = willWith(nil, plain)
		local strongestLonger = willWith("50% increased Skill Effect Duration", plain)
		assert.is_true(strongestLonger.PoisonDPS / strongest.PoisonDPS < 1.1)
	end)

	it("does not speed up the tornadoes' hits with attack speed", function()
		local base = willWith()
		local faster = willWith("50% increased Attack Speed")
		assert.are.equals(base.HitSpeed, faster.HitSpeed)
	end)
end)
