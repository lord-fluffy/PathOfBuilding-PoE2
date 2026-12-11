describe("TestTraps", function()
	before_each(function()
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: RARE\nTest Trap\nHeavy Trap")
		build.itemsTab:AddDisplayItem()
	end)

	local function trap(gem, customMods)
		build.skillsTab:PasteSocketGroup(gem .. " 20/0  1")
		build.configTab.input.customMods = customMods or ""
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("uses the Trap weapon's damage", function()
		assert.are.equals("TrapTool", build.itemsTab.items[1].base.type)
		assert.True(trap("Fire Trap").AverageDamage > 100)
	end)

	it("goes off once a throw, at the throw's cooldown", function()
		local output = trap("Fire Trap")
		assert.True(math.abs(output.HitSpeed - 1 / 6) < 0.01)
		assert.True(math.abs(output.TotalDPS - output.AverageDamage * output.HitSpeed) < 0.5)
	end)

	it("is thrown more often with Cooldown Recovery Rate", function()
		local output = trap("Fire Trap", "100% increased Cooldown Recovery Rate")
		assert.True(math.abs(output.HitSpeed - 1 / 3) < 0.01)
	end)
end)
