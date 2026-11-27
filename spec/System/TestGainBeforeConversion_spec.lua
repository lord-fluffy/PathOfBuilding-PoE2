describe("TestGainBeforeConversion", function()
	-- Global conversion and "Gain as extra" happen at the same time, both from each type's damage after the skill's
	-- own conversion. Original Sin's 100% of Elemental converted to Chaos therefore leaves Esh's Radiance's 40% of
	-- Lightning as extra Chaos counted on the Lightning: 140% of the Lightning ends up as Chaos. PoB read gains from
	-- the damage left after global conversion, so with Original Sin on, Esh's Radiance added nothing.
	local function near(a, b)
		return math.abs(a - b) < 0.0001 * math.max(1, math.abs(b))
	end

	local function spark(mods)
		newBuild()
		build.skillsTab:PasteSocketGroup("Spark 15/0  1")
		build.configTab.input.customMods = mods
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("Spark", skill.activeEffect.grantedEffect.name)
		return build.calcsTab.mainOutput
	end

	it("gains from damage that global conversion converts away", function()
		local out = spark([[
		100% of Elemental Damage Converted to Chaos Damage
		Gain 40% of Lightning Damage as Extra Chaos Damage
		]])
		local lightning = out.LightningMinBase
		assert.is_true(lightning > 0, "Spark's base Lightning " .. tostring(lightning))
		assert.is_true(near(out.LightningSummedMinBase, 0), "Lightning left " .. out.LightningSummedMinBase)
		assert.is_true(near(out.ChaosSummedMinBase, lightning * 1.4),
			"Chaos " .. out.ChaosSummedMinBase .. ", expected 1.4 x " .. lightning)
	end)

	it("doesn't gain from damage global conversion adds to the type", function()
		-- 100% of Physical converted to Lightning arrives at the same time as the gain: only Spark's own Lightning counts
		local out = spark([[
		Adds 100 to 100 Physical Damage
		100% of Physical Damage Converted to Lightning Damage
		Gain 40% of Lightning Damage as Extra Chaos Damage
		]])
		assert.is_true(out.PhysicalMinBase > 0, "added Physical " .. tostring(out.PhysicalMinBase))
		assert.is_true(near(out.ChaosSummedMinBase, out.LightningMinBase * 0.4),
			"Chaos " .. out.ChaosSummedMinBase .. ", expected 0.4 x " .. out.LightningMinBase)
	end)

	it("gains from the skill's own conversion", function()
		-- Explosive Spear converts 60% of its Physical to Fire first: a gain from Physical sees the other 40%
		newBuild()
		build.itemsTab:CreateDisplayItemFromRaw("Rarity: RARE\nTest Spear\nHunting Spear")
		build.itemsTab:AddDisplayItem()
		build.skillsTab:PasteSocketGroup("Explosive Spear 20/0  1")
		build.configTab.input.customMods = "Gain 50% of Physical Damage as Extra Cold Damage"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local skill = build.calcsTab.mainEnv.player.mainSkill
		assert.are.equals("ExplosiveSpearPlayer", skill.activeEffect.grantedEffect.id)
		local hand = build.calcsTab.mainOutput.MainHand
		assert.is_true(hand.PhysicalMinBase > 0, "spear Physical " .. tostring(hand.PhysicalMinBase))
		assert.is_true(near(hand.ColdSummedMinBase, hand.PhysicalMinBase * 0.4 * 0.5),
			"Cold " .. hand.ColdSummedMinBase .. ", expected 0.2 x " .. hand.PhysicalMinBase)
	end)
end)
