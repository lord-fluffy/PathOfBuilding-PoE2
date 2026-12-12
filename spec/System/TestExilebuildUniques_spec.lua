describe("TestExilebuildUniques", function()
	-- Data/Uniques/Special/Exilebuild.lua: uniques the game has and PoB doesn't yet (1.0's, Dec 11), written by
	-- exilebuild's gamedata/uniques.py from the game's own unique mods. Each must load as an item on a known base, and
	-- a unique PoB's own lists hold must stay PoB's.

	it("loads every one as an item on a base PoB knows", function()
		assert.is_true(#data.uniques.exilebuild > 0)
		for _, raw in ipairs(data.uniques.exilebuild) do
			local item = new("Item"):Item(raw, "UNIQUE", true)
			assert.is_not_nil(item.base, raw:match("^%s*([^\r\n]+)"))
			assert.are.equals("UNIQUE", item.rarity)
		end
	end)

	it("reads Kaom's Roots as the game writes it", function()
		local raw
		for _, r in ipairs(data.uniques.exilebuild) do
			if r:match("^%s*Kaom's Roots") then raw = r end
		end
		if not raw then return end          -- PoB has its own now: nothing of ours to check
		local item = new("Item"):Item(raw, "UNIQUE", true)
		assert.are.equals("Monument Greaves", item.baseName)
		local text = { }
		for _, l in ipairs(item.explicitModLines) do text[#text + 1] = l.line end
		text = table.concat(text, "\n")
		assert.is_truthy(text:find("+(200-350) to maximum Life", 1, true))
		assert.is_truthy(text:find("Your speed is unaffected by Slows", 1, true))
	end)

	it("skips a unique PoB's own lists already hold", function()
		local ours = { }
		for _, r in ipairs(data.uniques.exilebuild) do ours[r:match("^%s*([^\r\n]+)")] = true end
		for kind, list in pairs(data.uniques) do
			if kind ~= "exilebuild" then
				for _, r in pairs(list) do
					local name = r:match("^%s*([^\r\n]+)")
					assert.is_nil(ours[name], name)
				end
			end
		end
	end)
end)
