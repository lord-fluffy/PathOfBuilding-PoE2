describe("TestAzmeriPossession", function()
	before_each(function()
		newBuild()
	end)

	-- the game's text for what each possession grants the player (KeywordPopups, SpiritOfThe<X>PossessedPlayer)
	local SPIRITS = {
		Owl = { "60% increased Energy Shield", "80% increased Damage", "Gain 20% of Damage as Extra Cold Damage" },
		Serpent = { "All Damage from Hits Contributes to Poison Magnitude", "100% chance to Poison on Hit", "80% increased Damage" },
		Primate = { "All Damage from Hits Contributes to Chill Magnitude", "60% increased Freeze Buildup", "80% increased Damage" },
		Bear = { "20% increased maximum Life", "60% increased Stun Threshold", "60% increased Stun Buildup", "20% reduced Damage taken" },
		Boar = { "Gain 20% of Damage as Extra Fire Damage", "100% chance to inflict Bleeding on Hit", "20% reduced Damage taken" },
		Ox = { "50% reduced Slowing Potency of Debuffs on You", "60% increased Elemental Ailment Threshold", "60% increased Armour", "20% reduced Damage taken" },
		Wolf = { "10% increased Skill Speed", "5% increased Movement Speed", "Break Armour equal to 10% of Hit Damage dealt" },
		Stag = { "+30% to all Elemental Resistances", "30% increased Skill Speed", "15% increased Movement Speed", "Gain 20% of Damage as Extra Lightning Damage" },
		Cat = { "60% increased Evasion Rating", "100% increased Critical Hit Chance", "30% increased Skill Speed", "15% increased Movement Speed" },
	}

	-- lines PoB has no stat for anywhere (no slow potency on the player): left out of the possession, as elsewhere
	local UNREAD = { ["50% reduced Slowing Potency of Debuffs on You"] = true }

	it("reads every line a possession grants", function()
		for spirit, lines in pairs(SPIRITS) do
			local mods = { }
			for _, line in ipairs(lines) do
				local modList, extra = modLib.parseMod(line)
				if UNREAD[line] then
					assert.is_not_nil(extra, spirit .. ": PoB reads this now: " .. line)
				else
					assert.is_nil(extra, spirit .. ": " .. line)
					assert.is_true(modList and #modList > 0, spirit .. ": " .. line)
					for _, m in ipairs(modList) do table.insert(mods, m) end
				end
			end
			local possession, extra = modLib.parseMod("Possessed by Spirit Of The " .. spirit .. " for 15 seconds on use")
			assert.is_nil(extra, spirit)
			assert.are.equals(#mods, #possession, spirit)
		end
	end)

	it("applies the possession while Rite of Passage is in use", function()
		build.itemsTab:CreateDisplayItemFromRaw([[
			Test Belt
			Linen Belt
			Implicits: 1
			Has 1 Charm Slot
		]])
		build.itemsTab:AddDisplayItem()
		build.itemsTab:CreateDisplayItemFromRaw([[
			Rarity: UNIQUE
			Rite of Passage
			Golden Charm
			Implicits: 1
			Used when you kill a Rare or Unique enemy
			Possessed by Spirit Of The Cat for 15 seconds on use
		]])
		build.itemsTab:AddDisplayItem()
		build.configTab.input.customMods = "+1000 to Evasion Rating"
		build.configTab:BuildModList()
		runCallback("OnFrame")
		local before = build.calcsTab.calcsOutput.Evasion

		build.itemsTab.slots["Charm 1"].active = true
		build.buildFlag = true
		runCallback("OnFrame")
		local after = build.calcsTab.calcsOutput.Evasion
		local slots = build.itemsTab.slots
		local where = "belt " .. tostring(slots["Belt"].selItemId) .. ", charm " .. tostring(slots["Charm 1"].selItemId) .. ", limit " .. tostring(build.calcsTab.calcsOutput.CharmLimit)
		assert.is_true(after > before * 1.5, before .. " -> " .. after .. " (" .. where .. ")")
	end)
end)
