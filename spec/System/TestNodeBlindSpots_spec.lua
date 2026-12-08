describe("TestNodeBlindSpots", function()
	-- Ascendancy node lines the game gives that PoB had no rule for (exilebuild's keystone and ascendancy census): each
	-- rule is the game's own text. A state the player is in (Mountain's Teachings) is a Configuration box, off unless set.
	before_each(function()
		newBuild()
	end)

	local function ascend(className, ascName)
		build.spec:SelectClass(build.spec.tree.classNameMap[className])
		for ascendClassId, ascendClass in pairs(build.spec.curClass.classes) do
			if ascendClass.name == ascName then
				build.spec:SelectAscendClass(ascendClassId)
				break
			end
		end
	end
	local function take(nodeId)
		build.spec:AllocNode(build.spec.nodes[nodeId])
		assert.is_true(build.spec.allocNodes[nodeId] ~= nil, "node " .. nodeId .. " not taken")
	end
	local function calc()
		build.configTab:BuildModList()
		build.buildFlag = true
		runCallback("OnFrame")
		return build.calcsTab.mainOutput, build.calcsTab.mainEnv.modDB
	end
	local function near(a, b, tol)
		return math.abs(a - b) < (tol or 0.001) * math.max(1, math.abs(b))
	end

	it("Crystalline Phylactery: 100% increased Effect of bonuses gained from the Socketed Jewel", function()
		local PHYLACTERY = 17788
		ascend("Witch", "Lich")
		take(PHYLACTERY)
		local _, modDB = calc()
		local before = modDB:Sum("BASE", nil, "Life")
		local item = new("Item"):Item([[
Rarity: MAGIC
Healthy Ruby
Ruby
--------
Item Level: 80
--------
+40 to maximum Life
]])
		build.itemsTab:AddItem(item, true)
		build.spec.jewels[PHYLACTERY] = item.id
		build.itemsTab.sockets[PHYLACTERY]:SetSelItemId(item.id)
		local _, after = calc()
		assert.are.equals(80, after:Sum("BASE", nil, "Life") - before)
	end)

	it("Way of the Mountain: Mountain's Teachings, 15% more damage with Attacks you use yourself", function()
		local WAY_OF_THE_MOUNTAIN = 51546
		local function slam(withNode, teachings, customMods)
			newBuild()
			ascend("Monk", "Martial Artist")
			if withNode then take(WAY_OF_THE_MOUNTAIN) end
			build.itemsTab:CreateDisplayItemFromRaw("New Item\nMarauding Mace")
			build.itemsTab:AddDisplayItem()
			build.configTab.input.customMods = customMods or ""
			build.configTab.input.conditionMountainsTeachings = teachings or nil
			build.skillsTab:PasteSocketGroup("Leap Slam 20/0  1")
			build.mainSocketGroup = 1
			return calc()
		end
		local off, offDB = slam(true, false)
		assert.is_true(offDB:Flag(nil, "CanGainMountainsTeachings"), "the node's flag")
		local plain = slam(false, false, "15% more Damage")
		local on, modDB = slam(true, true)
		assert.is_true(off.TotalDPS > 0)
		assert.is_true(near(on.TotalDPS, plain.TotalDPS))
		assert.is_false(near(on.TotalDPS, off.TotalDPS))
		assert.are.equals(50, modDB:Sum("MORE", nil, "StunThreshold"))
	end)
end)
