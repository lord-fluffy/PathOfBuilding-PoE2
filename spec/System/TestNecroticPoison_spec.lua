describe("TestNecroticPoison", function()
	-- 1.0: Necrotic Poison "does not count towards the maximum number of Poisons that can simultaneously affect a
	-- target (and otherwise behaves the same as regular Poison)" (the game's keyword text)
	before_each(function()
		newBuild()
	end)

	local function slash(weapon)
		build.itemsTab:CreateDisplayItemFromRaw(weapon)
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Whirling Slash 20/0  1")
		build.configTab.input.customMods = "Adds 300 to 500 Physical Damage to Attacks\n200% increased Attack Speed"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		return build.calcsTab.mainOutput
	end

	it("Splinter of Lorrata's Necrotic Poisons all affect the target", function()
		local splinter = slash("Rarity: UNIQUE\nSplinter of Lorrata\nHardwood Spear\nImplicits: 1\nGrants Skill: Spear Throw\n"
			.. "Adds 3 to 8 Physical Damage\nDeal no Elemental Damage\n20% increased Melee Strike Range with this weapon\n"
			.. "Poison inflicted with this weapon is Necrotic\nAlways Poison on Hit with this weapon")
		newBuild()
		local plain = slash("Rarity: RARE\nTest\nHardwood Spear\nAlways Poison on Hit with this weapon")
		assert.is_true(splinter.PoisonStacksMax > 1000)
		assert.are.equals(1, plain.PoisonStacksMax)
		assert.is_true(splinter.PoisonDPS > plain.PoisonDPS * 1.5)
	end)

	it("a skill whose Poison is Necrotic stacks it", function()
		local skills = data.skills
		local nova = skills.PlagueBearerNovaPlayer.statSets[1]
		local found = false
		for _, stat in ipairs(nova.stats) do
			found = found or stat == "poisons_you_inflict_can_stack_infintely"
		end
		assert.is_true(found)
		local map = data.skillStatMap.poisons_you_inflict_can_stack_infintely
		assert.is_not_nil(map)
	end)
end)
