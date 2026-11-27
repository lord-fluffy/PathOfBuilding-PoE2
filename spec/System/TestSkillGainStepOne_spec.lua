describe("TestSkillGainStepOne", function()
	-- A skill's own gain belongs to the first of conversion's two steps (the game's hover text: "Damage Gain occurs in
	-- the same two step process as Damage Conversion"). Twister that passed over Lightning Ground gains 50% of its
	-- damage as Lightning first; gear's conversion (Original Sin) then converts that Lightning, and gear's gains read it.
	-- PoB kept one table for every gain, so the gained Lightning stayed Lightning and gear's gains never saw it.
	local function near(a, b)
		return math.abs(a - b) < 0.0001 * math.max(1, math.abs(b))
	end

	local function twister(mods)
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: RARE\nTest Spear\nHunting Spear")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Twister 20/0  1")
		build.configTab.input.twisterLightning = true
		build.configTab.input.customMods = mods or ""
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Twister", skill.activeEffect.grantedEffect.name)
		return build.calcsTab.mainOutput.MainHand
	end

	it("gains on its own as before", function()
		local hand = twister()
		assert.is_true(hand.PhysicalMinBase > 0, "spear Physical " .. tostring(hand.PhysicalMinBase))
		assert.is_true(near(hand.LightningSummedMinBase, hand.PhysicalMinBase * 0.5),
			"Lightning " .. hand.LightningSummedMinBase .. ", expected 0.5 x " .. hand.PhysicalMinBase)
	end)

	it("has what it gains converted by gear", function()
		local hand = twister("100% of Elemental Damage Converted to Chaos Damage")
		assert.is_true(near(hand.LightningSummedMinBase, 0), "Lightning left " .. hand.LightningSummedMinBase)
		assert.is_true(near(hand.ChaosSummedMinBase, hand.PhysicalMinBase * 0.5),
			"Chaos " .. hand.ChaosSummedMinBase .. ", expected 0.5 x " .. hand.PhysicalMinBase)
	end)

	it("has what it gains read by gear's gains", function()
		local hand = twister("Gain 40% of Lightning Damage as Extra Chaos Damage")
		assert.is_true(near(hand.LightningSummedMinBase, hand.PhysicalMinBase * 0.5), "Lightning " .. hand.LightningSummedMinBase)
		assert.is_true(near(hand.ChaosSummedMinBase, hand.PhysicalMinBase * 0.5 * 0.4),
			"Chaos " .. hand.ChaosSummedMinBase .. ", expected 0.2 x " .. hand.PhysicalMinBase)
	end)
end)
