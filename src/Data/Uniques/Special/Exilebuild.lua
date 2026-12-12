-- Item data (c) Grinding Gear Games
-- Uniques the game has and PoB doesn't yet, made by exilebuild's `python -m gamedata uniques` (gamedata/uniques.py):
-- each line is the game's own unique mod, matched from poe2db's or the wiki's text. Don't edit by hand: run it again.
-- A unique PoB's own lists already hold is skipped, so PoB's version replaces ours.
local have = { }
for _, list in pairs(data.uniques) do
	for _, raw in pairs(list) do
		local name = raw:match("^%s*([^\r\n]+)")
		if name then have[name] = true end
	end
end
data.uniques.exilebuild = { }
for _, raw in ipairs({[=[
Abyssus
Goliath Greathelm
(200-300)% increased Armour
(30-40)% increased Critical Hit Chance
+(10-20) to all Attributes
Every Rage also grants 1 to 3 Added Physical Damage to Melee Attacks
Every Rage also grants 1% increased physical Damage Taken
Every Rage also grants 1 Life gained per enemy killed
Extra gore
]=],[=[
Agnar
Vampiric Longsword
Implicits: 2
Grants Skill: Level (1-20) Fangs of Agnar
Leeches (8-12)% of Physical Damage as Life
Hits with this Weapon have (2-4) to (5-7) Added Cold Damage per Player Level
+(10-15)% to Critical Hit Chance
+(10-20)% to Critical Damage Bonus
Hits with this Weapon Penetrate 50% Cold Resistance against Frozen Enemies
(50-100)% increased Immobilisation Buildup
]=],[=[
Ako's Answer
Barrier Quarterstaff
Implicits: 1
+(12-18)% to Block chance
(130-180)% increased Physical Damage
50% increased Stun Buildup
+(1-3) to Level of all Melee Skills
Strike skills which create Bells are Ancestrally Boosted
Skills which create Bells have +2 to Limit
Bells you create are Immune to Elemental Ailments
Hits with this weapon do not count towards the number of Hits Bells take to destroy
]=],[=[
Ashcaller
Searing Wand
Implicits: 2
Grants Skill: Level (1-20) Burning Effigy
Grants Skill: Level (1-20) Spirit of Ngamahu
Gain 50% of Damage as Extra Fire Damage
(49-59)% more Spell Fire Damage
The next (2-3) Fire Spells you cast after gaining a Fire Infusion are Ancestrally Boosted
Ancestral Boost has (15-25)% increased effect on your skills per summoned Spirit of Ngamahu
+1 to maximum Fire Infusions
]=],[=[
Belmund's Bane
Winged Dagger
Implicits: 2
Grants Skill: Level (1-20) Batwing Brume
Projectile Attacks Chain an additional time
(200-300)% increased Physical Damage
+(5-7)% to Critical Hit Chance
Hits with this Weapon Impale 5 times
Extracting Impales causes you to recover 1% of Extracted damage as life over 4 seconds
Targets you have Extracted Impale from cannot ever recover life
Projectiles from Spells Chain +1 times
]=],[=[
Benevolence
Commander Sword
Implicits: 2
Grants Skill: Level (1-20) Tear Through Reality
Rallies for (10-12)% of Weapon Damage
(200-300)% increased Magnitude of Ignite inflicted with this weapon
Chaos Incarnate
Adds (73-157) to (271-367) Chaos damage
]=],[=[
Bluetongue
Shortsword
Adds (6-8) to (10-12) Physical Damage
+10% to Critical Hit Chance
Insufficient Mana doesn't prevent your Sword Skills
]=],[=[
Bonemeld
Gold Amulet
Implicits: 1
(12-20)% increased Rarity of Items found
+(1-2) to Level of all Minion Skills
+(10-15) to all Attributes
+1% Chance to Block per Undead Minion
Minions Revive (30-50)% slower
+50 to Armour per Undead Minion
]=],[=[
Daresso's Defiance
Gladiator Armour
Implicits: 1
Generate 1 Glory when Hit by an Enemy
(120-160)% increased Armour and Evasion
+(10-20) to Strength and Dexterity
Gain 1 Daresso's Dance whenever you Consume a Frenzy Charge
Lose 1 Daresso's Dance when you take damage from a Hit
+5% of Armour also applies to Elemental Damage per 5% Chance to Deflect that Hit
]=],[=[
Death's Hand
Clasped Sceptre
Implicits: 2
Grants Skill: Level (1-20) Heart of Ice
Grants Skill: Level (1-20) Heart of Ice
(30-50)% increased Spirit
Minions have (15-30)% reduced maximum Life
Grants Skill: Level (1-20) Heart of Ice
Gain Unholy Might for 10 seconds when your Minions Revive
Your Minions Gain Unholy Might for 10 seconds when they Revive
Minions Revive (15-25)% faster
All Damage dealt by Minions Contributes to Freeze Buildup
]=],[=[
Dreadroar
Bloodstone Amulet
Implicits: 2
Grants Skill: Level (1-20) Maul
+(30-40) to maximum Life
Adds (8-13) to (17-22) Physical Damage to Attacks
(30-40)% increased Armour
+(60-80) to maximum Life
(30-40)% increased Stun Buildup
Lose all Rage when you use a Warcry to empower 1 additional Attack per 15 Rage Lost
Recover 1% of maximum Life per maximum Rage over 4 seconds when you Warcry while at maximum Rage
Feral
]=],[=[
Dreamer's Benediction
Spiral Wraps
Implicits: 1
Grants Skill: Level (1-20) Chayula's Grasp
+(40-70) to Evasion Rating
+(60-100) to maximum Energy Shield
100% increased Attribute Requirements
(10-15)% increased Cast Speed
(40-60)% increased Mana Cost Efficiency of Curses
Curse Skills have (30-50)% increased Skill Effect Duration
]=],[=[
Duskblight
Bold Sabatons
Implicits: 1
Grants Skill: Level (1-20) Impurity
(20-25)% increased Movement Speed
(120-150)% increased Armour and Evasion
(20-30)% increased Light Radius
+(40-50)% of Armour also applies to Chaos Damage
(40-50)% of Evasion Rating also grants Chaos Damage reduction
Grants Skill: Level (1-20) Impurity
]=],[=[
Edge of Confluence
Arced Blade
(80-120)% increased Physical Damage
(10-20)% increased Attack Speed
Hits from your Sand Disks inflict 1 Wind Blades
Hits which inflict Wind Blades on Unique targets inflict +1 Wind Blades
Gain Sand-Ingrained after inflicting a total of 50 Wind Blades
]=],[=[
Elysium
Sickle Sword
Implicits: 2
Grants Skill: Level (1-20) Siege of Sands
25% increased Melee Strike Range with this weapon
Adds (26-32) to (40-48) Physical Damage
+(200-300) to Accuracy Rating
(10-15)% increased Attack Speed
(20-30)% increased Area of Effect
Gain Sand-Ingrained after using a Skill from Ready Stance
Breaks (100-150) Armour on Hit
]=],[=[
Ervig's Cane
Druidic Staff
Implicits: 2
Grants Skill: Level (1-20) Crushing Earth
Grants Skill: Level (1-20) Fungal Terrain
+20 Strength Requirement
(49-61)% more Spell Physical Damage
(70-100)% increased Stun Buildup
(5-10)% increased Cast Speed
(10-20)% increased Area of Effect
Cannot be Light Stunned while Channeling
Enemies you Heavy Stun are permanently Crushed
Enemies you Hinder are Dazed
]=],[=[
Fellflight
Stellar Amulet
Implicits: 2
Grants Skill: Level (1-20) Rend
+(5-7) to all Attributes
Adds (5-8) to (11-15) Fire damage to Attacks
Adds 1 to (17-21) Lightning damage to Attacks
(30-40)% increased Flammability Magnitude
(20-30)% increased chance to Shock
Gain a Power Charge every 3 seconds while Sprinting
Gain 2 Rage per second while Sprinting
Feral
]=],[=[
Fidelio
Shaded Mask
Implicits: 1
Grants Skill: Level (1-20) Curtain Call
Chance to Deflect Hits is Lucky if Stealth has broken Recently
Surprise enemies in your Presence when you break Stealth
Trigger Curtain Call when your Marks Activate
116% increased Evasion and Energy Shield
+17 to Dexterity and Intelligence
]=],[=[
Grasp of Undeath
Galvanic Wand
Implicits: 2
Grants Skill: Level (1-20) Galvanic Field
Grants Skill: Level (1-20) Raise Husk
+2 to Level of all Spell Skills
15% increased Cast Speed
Minions have 50% reduced maximum Life
Spells you cast remove 100% of your maximum Life from a nearby
Minion to deal (40-60)% more Damage
Trigger Raise Husk if a Minion is killed this way
]=],[=[
Greentusk
Sanctuary Sword
Implicits: 1
Parried Debuff lasts for an additional +1 second
Adds (8-12) to (14-20) Physical Damage
(10-15)% increased Attack Speed
+(10-20) to Dexterity
Engage applies Parried on Hit while in Off-hand
Hits do not remove the Parried Debuff while in your Main Hand
All Hits count as Consuming the Parried Debuff while in your Main Hand
]=],[=[
Hand of Weeping Black
Rattling Sceptre
Implicits: 1
Grants Skill: Level (1-20) Skeletal Warrior
Has No Spirit
Allies in your Presence deal (6-10) to (12-17) added Attack Physical Damage
Raise Zombie does not Consume a Corpse or Power Charge
Take Physical Damage equal to 20% of your maximum Life plus maximum Energy Shield when you Raise a Zombie
Raised Zombies are always empowered
Raised Zombies have infinite Duration
]=],[=[
Hiltless
Arced Blade
(90-130)% increased Physical Damage
(8-12)% increased Attack Speed
You are Blood-Soaked
Attacks that consume Blood-Soaked deal 3 to 6 Added Physical
Damage per 10 Blood Loss on you
Take Physical Damage equal to 8% of your maximum Life when you use an Attack
Physical damage taken this way causes Blood Loss
]=],[=[
Horns of Brynden
Rusted Greathelm
+20 to Armour
(5-15)% increased Rarity of Items found
+(20-30) to Strength
Every Rage also grants 1% increased Armour
Gain 1 Rage on Melee Hit
]=],[=[
Kaom's Roots
Monument Greaves
Implicits: 1
Grants Skill: Level (1-20) Mountain's Wake
+(200-350) to maximum Life
Cannot be Knocked Back
Cannot be Light Stunned
Your speed is unaffected by Slows
Gain 1 Crushing Pressure every 0.25 seconds while stationary, up to a maximum of 15
Consume 1 Crushing Pressure to Trigger Mountain's Wake every 0.2 seconds while moving
]=],[=[
Molten Tenet
Plate Belt
Implicits: 2
Has (1-3) Charm Slots
+(140-180) to Armour
Gain 10% of Physical Damage as Extra Fire Damage
+(10-20) to Strength
+(25-50)% to Fire Resistance
+(25-50)% of Armour also applies to Fire Damage
Enemies in your Presence Gain 10% of their Physical Damage as Extra Fire Damage
10% of Fire Damage prevented Recouped as Life
]=],[=[
Nighthowl
Lunar Amulet
Implicits: 2
Grants Skill: Level (1-20) Shred
+(20-30) to maximum Energy Shield
Adds (8-13) to (19-25) Cold damage to Attacks
+(40-60) to maximum Life
+(30-42)% to Cold Resistance
Hits that Freeze targets always inflict Bleeding
Every Rage also Grants 2% increased Freeze Buildup
10% increased Movement Speed while Sprinting
Feral
]=],[=[
Nightwalker
Frayed Shoes
Implicits: 1
Grants Skill: Level (1-20) Shadowstep
10% increased Movement Speed
+20 to Evasion Rating
+(15-25) to maximum Energy Shield
(20-30)% increased Damage with Ambushing Skills
10% increased Movement Speed while in Stealth
+23 to Evasion Rating
]=],[=[
Oro's Sacrifice
Twilight Longsword
Implicits: 2
Grants Skill: Level (1-20) Infernal Step
Bejewelled
No Physical Damage
Adds (234-268) to (332-410) Fire Damage
Hits with this Weapon always Ignite targets that are on Full Life
Gain 12% of Damage as Extra Fire Damage per Sacrificial Flame
Gain 1 Frenzy Charge every 1 second while at maximum Sacrificial Flame
21% increased Attack Speed
]=],[=[
Pledge of Absolution
Burnished Gauntlets
(80-120)% increased Armour and Evasion
(8-14)% increased Attack Speed
Gain Deflection Rating equal to 100% of Missing Armour
(80-100)% increased Armour Break Duration
Break your Armour equal to 1% of Physical Damage you deal with Hits
You have Divine Strikes while your Armour is Fully Broken
Hits against you Break Armour equal to (40-60)% of Physical Damage
]=],[=[
Redbeak
Shortsword
Adds (13-16) to (21-24) Physical Damage
+5% to Critical Hit Chance
You count as on Low Life if you reached Low Life in the past 20 seconds
]=],[=[
Riptide
Seaglass Spear
Implicits: 3
Grants Skill: Level (1-20) Spear Throw
Grants Skill: Level (1-20) Tasalio's Charge
Strikes are Ancestrally Boosted, no more than once every 6 seconds
Adds (118-138) to (212-242) Cold Damage
Gain (15-25)% of Damage as Extra Cold Damage against Frozen targets
+(5-7)% to Critical Hit Chance
+(20-30) to Dexterity
(200-300)% increased Freeze Buildup inflicted on Parried targets
]=],[=[
Screamcatcher
Roaring Staff
Implicits: 2
Grants Skill: Level (1-20) Unleash
Grants Skill: Level (1-20) Eternal Screams
(83-97)% more Spell Damage
+30 to Intelligence
+3 to Level of all Physical Spell Skills
Debuffs you inflict have (20-30)% increased Slow Magnitude
Deal no Elemental Damage
Enemies Pinned by you are Pacified
50% increased Pin Buildup
Trigger Eternal Screams when you Pin a target
]=],[=[
Seske's Spoon
Crone Knife
Implicits: 1
local weapon implicit hidden % base damage is cold [25]
Adds (6-9) to (11-16) Physical Damage
+8% to Critical Hit Chance
100% increased Critical Hit chance with Ambushing Skills
Hits Daze enemies that are on full life
Recover (22-33) Mana when you Kill an Enemy with a Critical Hit
]=],[=[
Shattered Moon
Frigid Wand
Implicits: 2
Grants Skill: Level (1-20) Shard of Winter
Grants Skill: Level (1-20) Bloodmoon Crystals
Trigger Blood Moon Crystals on Hitting a Bleeding and Frozen target
(51-63)% more Spell Cold Damage
(25-50)% chance to inflict Bleeding on Critical Hit with Spells
Cold Damage also Contributes to Bleeding Magnitude
Aggravate Bleeding on targets you Freeze
]=],[=[
Shiversting
Bastard Sword
Implicits: 1
Grants Skill: Level (1-20) Arctic Cyclone
(60-90)% increased Physical Damage
Adds (15-20) to (30-40) Cold Damage
Leeches (8-10)% of Physical Damage as Mana
50% increased Freeze Buildup
Cannot be Frozen
]=],[=[
Siegebreaker
Ornate Belt
Implicits: 3
Grants Skill: Level (1-20) Bunkerbuster
Has (1-3) Charm Slots
(10-15)% reduced Charm Charges used
+(60-100) to maximum Life
+(20-30) to Strength
Minions have (20-30)% increased maximum Life
Minions Regenerate (1-2)% of maximum Life per second
-1.5 seconds to Minion Revival timer when you cast Bunkerbuster
]=],[=[
Solerai's Radiance
Plate Belt
Implicits: 3
Grants Skill: Level (1-20) Blazing Glare
Has (1-3) Charm Slots
+(140-180) to Armour
+(30-50)% to Fire Resistance
(10-20)% increased Light Radius
Ignites you inflict on Blinded targets deal Damage (80-100)% faster
Targets Blinded by you cannot inflict Damaging Ailments
]=],[=[
Stalwart Ode
Laminate Buckler
+(80-120) to maximum Energy Shield
(80-120)% increased Evasion Rating
+(10-15)% to all Elemental Resistances
Prevent +(5-10)% of Damage from Deflected Hits while you have a Magic Barrier
Gain 1 Magic Barrier when you inflict Parried
]=],[=[
The Biting Gale
Full Plate
(70-100)% increased Armour
+(60-80) to maximum Life
+(10-15)% to all Elemental Resistances
Deflect all Hits you take while you have Endurance Charges
-10% to amount of Damage Prevented by Deflection
Lose 1 Endurance Charge when you take Damage from a Deflected Hit
]=],[=[
The Flame of Hope
Tribal Bow
Implicits: 2
Grants Skill: Level (1-20) Blazing Vortex
Targets can be affected by +1 of your Poisons at the same time
Adds (152-195) to (449-517) Fire Damage
(13-18)% increased Attack Speed
Ignites inflicted with this Weapon Spread to other
Enemies that stay within 2 metres for 0.5 seconds
Modifiers which make Ignite deal damage faster also affect how quickly it Spreads
Ignites you inflict deal Damage (50-100)% faster
Avatar of Fire
]=],[=[
The Leviathan
Chieftain Cuirass
230% increased Armour
+30 to Spirit
+(35-50)% to Fire and Cold Resistances
Gain 1 Leviathan Scale every 4 seconds
Gain 3 Leviathan Scales for each Endurance Charge you consume
You have no Lightning Resistance
]=],[=[
The Wanderer
Leather Vest
+(100-150) to Ailment Threshold
20% increased Experience gain
1% reduced Experience gained per 5 Player levels
Ignore all Movement Penalties from Armour
You cannot increase the Rarity of Items found
Wayfarer
]=],[=[
The Watcher in the Dark
Rotwood Oar
Implicits: 2
Grants Skill: Level (1-20) Abyssal Pact
Grants Skill: Level (1-20) Lightless Stalker
+(1-2) to Level of all Minion Skills
Minions explode on death, dealing (8-12)% of their maximum
life as Physical Damage to enemies within 2 metres
Minions deal (80-120)% increased Damage
18% reduced Cast Speed
]=],[=[
Torchoak Step
Reefsteel Greaves
(15-20)% increased Movement Speed
(60-80)% increased Armour
+(15-25)% to Fire Resistance
(20-30)% increased Totem Placement speed
Totems gain Fire Thorns damage equal to (80-100)% of their maximum Life
Your Totems Ignite Enemies within a radius of 2 metres as though dealing Base Fire Damage equal to (160-200)% of their maximum Life
]=],[=[
Viper's Pledge
Bloodletting Dagger
Implicits: 3
Grants Skill: Level (1-20) Blood Sacrifice
Ambushing Hits with this Weapon inflict Corrupted Blood on
Hit equal to (21-37)% of Damage dealt
(120-140)% increased Physical Damage
(30-60)% increased Presence Area of Effect
+(3-6)% to Critical Hit Chance
Regenerate 0.33 Life per second per 10 Corrupted Blood removed by your Hits Recently
50% chance to inflict Bleeding on Hit
Projectiles from Dagger Skills can Chain from any number of Bleeding targets
]=],[=[
Vow of Naoma
Wayfarer Jacket
Implicits: 1
Grants Skill: Level (1-20) Dancing Mirages
(150-200)% increased Evasion and Energy Shield
+(20-30)% to Lightning Resistance
20% less Damage taken if you have not been Hit Recently
100% increased Evasion Rating if you have been Hit Recently
]=],[=[
Windripper
Double Limb Bow
Implicits: 2
Grants Skill: Level (1-20) Perfect Squall
Repeatable Attacks have (20-25)% chance to Repeat an additional time
Hits with this weapon Penetrate infinite Lightning Resistance of Shocked monsters
Hits with this weapon Penetrate infinite Cold Resistance of Chilled monsters
(30-50)% increased Magnitude of Non-Damaging Ailments you inflict
Gain 30% of Damage as Extra Lightning Damage
Gain 30% of Damage as Extra Cold Damage
100% increased Physical Damage
12% increased Attack Speed
]=],[=[
Winter's Bite
Glass Shank
Hits with this Weapon Impale Frozen Enemies 5 times
Treat Cold Damage as though it was Physical for determining Impale Magnitude
Freezes targets with Opening Blows
(40-50)% less Freeze Duration on Enemies
]=]}) do
	if not have[raw:match("^%s*([^\r\n]+)")] then table.insert(data.uniques.exilebuild, raw) end
end
