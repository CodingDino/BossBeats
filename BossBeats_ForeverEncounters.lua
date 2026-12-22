
local addon = LibStub("AceAddon-3.0"):GetAddon("BossBeats")



function addon:GetForeverDungeons()

    local instances = {

        -- The Hall of Thanes
        {
            name = "The Hall of Thanes",
            encounters = {
                { id = 3493, name = "Faldrim Anvilmar" },
                { id = 3495, name = "Infurnus" },
                { id = 3494, name = "Plunder" },
                { id = 3496, name = "Durgen Dirgehammer" },
            }
        },

        -- Ragefire Chasm
        {
            name = "Ragefire Chasm",
            encounters = {
                { id = 2732, name = "Oggleflint" },
                { id = 2733, name = "Taragaman the Hungerer" },
                { id = 2734, name = "Jergosh the Invoker" },
                { id = 2735, name = "Bazzalan" },
            }
        },

        -- Ruins of Lordaeron
        {
            name = "Ruins of Lordaeron",
            encounters = {
                { id = 3353, name = "Witherfang" },
                { id = 3357, name = "The Abandoned" },
                { id = 3355, name = "The Butcher" },
                { id = 3408, name = "Lordaeron Captain" },
                { id = 3411, name = "Viktor the Vile" },
                { id = 3412, name = "Bjork" },
                { id = 3354, name = "Rath'mael" },
            }
        },

        -- Wailing Caverns
        {
            name = "Wailing Caverns",
            encounters = {
                { id = 585, name = "Lady Anacondra" },
                { id = 586, name = "Lord Cobrahn" },
                { id = 587, name = "Kresh" },
                { id = 588, name = "Lord Pythas" },
                { id = 589, name = "Skum" },
                { id = 590, name = "Lord Serpentis" },
                { id = 591, name = "Verdan the Everliving" },
                { id = 592, name = "Mutanus the Devourer" },
            }
        },

        -- Deadmines
        {
            name = "Deadmines",
            encounters = {
                { id = 2741, name = "Rhahk'Zor" },
                { id = 2742, name = "Sneed" },
                { id = 3676, name = "Miner Johnson" },
                { id = 2743, name = "Gilnid" },
                { id = 2744, name = "Captain Greenskin" },
                { id = 2745, name = "Mr. Smite" },
                { id = 2746, name = "Cookie" },
                { id = 2747, name = "Edwin VanCleef" },
            }
        },

        -- Shadowfang Keep
        {
            name = "Shadowfang Keep",
            encounters = {
                { id = 2748, name = "Rethilgore" },
                { id = 2749, name = "Razorclaw the Butcher" },
                { id = 2750, name = "Baron Silverlaine" },
                { id = 2751, name = "Commander Springvale" },
                { id = 2752, name = "Odo the Blindwatcher" },
                { id = 2753, name = "Fenrus the Devourer" },
                { id = 2754, name = "Wolf Master Nandos" },
                { id = 2755, name = "Archmage Arugal" },
            }
        },

        -- Stormwind Stockade
        {
            name = "Stormwind Stockade",
            encounters = {
                { id = 2756, name = "Targorr the Dread" },
                { id = 2757, name = "Kam Deepfury" },
                { id = 2758, name = "Hamhock" },
                { id = 2759, name = "Dextren Ward" },
                { id = 2760, name = "Bazil Thredd" },
            }
        },

        -- Blackfathom Deeps
        {
            name = "Blackfathom Deeps",
            encounters = {
                { id = 2916, name = "Ghamoo-ra" },
                { id = 2915, name = "Lady Sarevess" },
                { id = 2914, name = "Geilhast" },
                { id = 2913, name = "Lorgus Jett" },
                { id = 2912, name = "Old Serra'kis" },
                { id = 2911, name = "Twilight Lord Kelris" },
                { id = 2910, name = "Aku'mai" },
            }
        },

        -- Excavation Site: Wetlands
        {
            name = "Excavation Site: Wetlands",
            encounters = {
                { id = 3480, name = "Saltspine" },
                { id = 3481, name = "Shadetooth" },
                { id = 3644, name = "Highland Horror" },
                { id = 3482, name = "Relic Guardian" },
            }
        },

        -- City of Dalaran
        {
            name = "City of Dalaran",
            encounters = {
                { id = 3298, name = "Arcane Anomaly" },
                { id = 3299, name = "Fel Ancient" },
                { id = 3300, name = "Mana Devourer" },
                { id = 3301, name = "Mana Elemental" },
                { id = 3302, name = "Unstable Sentinel" },
                { id = 3310, name = "Lyn the Ignored" },
                { id = 3311, name = "Atrexis the Grave Knight" },
                { id = 3312, name = "Mana Wraith" },
                { id = 3303, name = "Shade of the Archmage" },
            }
        },

        -- Razorfen Kraul
        {
            name = "Razorfen Kraul",
            encounters = {
                { id = 2773, name = "Roogug" },
                { id = 2774, name = "Aggem Thorncurse" },
                { id = 2775, name = "Death Speaker Jargba" },
                { id = 2776, name = "Overlord Ramtusk" },
                { id = 2777, name = "Agathelos the Raging" },
                { id = 2778, name = "Charlga Razorflank" },
            }
        },

        -- Gnomeregan
        {
            name = "Gnomeregan",
            encounters = {
                { id = 2768, name = "Grubbis" },
                { id = 2769, name = "Viscous Fallout" },
                { id = 2770, name = "Electrocutioner 6000" },
                { id = 2771, name = "Crowd Pummeler 9-60" },
                { id = 2772, name = "Mekgineer Thermaplugg" },
            }
        },

        -- Scarlet Monastery
        {
            name = "Scarlet Monastery",
            encounters = {
                { id = 444, name = "Interrogator Vishas" },
                { id = 2779, name = "Bloodmage Thalnos" },
                { id = 446, name = "Houndmaster Loksey" },
                { id = 447, name = "Arcanist Doan" },
                { id = 448, name = "Herod" },
                { id = 449, name = "High Inquisitor Fairbanks" },
                { id = 450, name = "High Inquisitor Whitemane" },
            }
        },

        -- The Drowned City
        {
            name = "The Drowned City",
            encounters = {
                { id = 3474, name = "Zul'Alai" },
                { id = 3475, name = "Var'Taka" },
                { id = 3476, name = "Captain Dreadrise" },
                { id = 3478, name = "Deathless Guardians" },
                { id = 3511, name = "Primeval Elemental" },
                { id = 3479, name = "Min'loth the Serpent" },
            }
        },

        -- Razorfen Downs
        {
            name = "Razorfen Downs",
            encounters = {
                { id = 2780, name = "Tuten'kash" },
                { id = 2781, name = "Plaguemaw the Rotting" },
                { id = 2782, name = "Mordresh Fire Eye" },
                { id = 2783, name = "Ragglesnout" },
                { id = 2784, name = "Glutton" },
                { id = 2785, name = "Amnennar the Coldbringer" },
            }
        },

        -- Krol'dok Stronghold
        {
            name = "Krol'dok Stronghold",
            encounters = {
                { id = 3450, name = "Slavecrusher Grox" },
                { id = 3452, name = "Twilight Commander Zarmok" },
                { id = 3453, name = "Handler Ashka" },
                { id = 3449, name = "Nar'gurk" },
                { id = 3451, name = "Overseer Mugg" },
            }
        },

        -- Uldaman
        {
            name = "Uldaman",
            encounters = {
                { id = 547, name = "Revelosh" },
                { id = 548, name = "The Lost Dwarves" },
                { id = 549, name = "Ironaya" },
                { id = 1887, name = "Obsidian Sentinel" },
                { id = 551, name = "Ancient Stone Keeper" },
                { id = 552, name = "Galgann Firehammer" },
                { id = 553, name = "Grimlok" },
                { id = 554, name = "Archaedas" },
            }
        },

        -- Zul'Farrak
        {
            name = "Zul'Farrak",
            encounters = {
                { id = 593, name = "Hydromancer Velratha" },
                { id = 594, name = "Gahz'rilla" },
                { id = 595, name = "Antu'sul" },
                { id = 596, name = "Theka the Martyr" },
                { id = 597, name = "Witch Doctor Zum'rah" },
                { id = 598, name = "Nekrum Gutchewer" },
                { id = 599, name = "Shadowpriest Sezz'ziz" },
                { id = 600, name = "Chief Ukorz Sandscalp" },
            }
        },

        -- Maraudon
        {
            name = "Maraudon",
            encounters = {
                { id = 422, name = "Noxxion" },
                { id = 423, name = "Razorlash" },
                { id = 427, name = "Tinkerer Gizlock" },
                { id = 424, name = "Lord Vyletongue" },
                { id = 425, name = "Celebras the Cursed" },
                { id = 426, name = "Landslide" },
                { id = 428, name = "Rotgrip" },
                { id = 429, name = "Princess Theradras" },
            }
        },

        -- Alcaz Prison
        {
            name = "Alcaz Prison",
            encounters = {
                { id = 3403, name = "Overseer Wrex" },
                { id = 3410, name = "Tidemistress Ca'zass" },
                { id = 3418, name = "Katerina the Cleaner" },
                { id = 3415, name = "The Questioner" },
                { id = 3409, name = "Blazeroar" },
            }
        },

        -- Sunken Temple
        {
            name = "Sunken Temple",
            encounters = {
                { id = 3582, name = "Atal'alarion" },
                { id = 3583, name = "Avatar of Hakkar" },
                { id = 3584, name = "Shade of Eranikus" },
                { id = 3585, name = "Hazzas" },
                { id = 3586, name = "Morphaz" },
                { id = 3587, name = "Weaver" },
                { id = 3588, name = "Dreamscythe" },
                { id = 3589, name = "Jammal'an the Prophet" },
            }
        },

        -- Blackrock Depths
        {
            name = "Blackrock Depths",
            encounters = {
                { id = 227, name = "High Interrogator Gerstahn" },
                { id = 228, name = "Lord Roccor" },
                { id = 229, name = "Houndmaster Grebmar" },
                { id = 230, name = "Ring of Law" },
                { id = 231, name = "Pyromancer Loregrain" },
                { id = 232, name = "Lord Incendius" },
                { id = 233, name = "Warder Stilgiss" },
                { id = 234, name = "Fineous Darkvire" },
                { id = 235, name = "Bael'Gar" },
                { id = 236, name = "General Angerforge" },
                { id = 237, name = "Golem Lord Argelmach" },
                { id = 238, name = "Hurley Blackbreath" },
                { id = 239, name = "Phalanx" },
                { id = 240, name = "Ribbly Screwspigot" },
                { id = 241, name = "Plugger Spazzring" },
                { id = 2791, name = "The Vault" },
                { id = 242, name = "Ambassador Flamelash" },
                { id = 243, name = "The Seven" },
                { id = 244, name = "Magmus" },
                { id = 2789, name = "Princess Moira Bronzebeard" },
                { id = 2790, name = "Emperor Dagran Thaurissan" },
            }
        },

        -- Dire Maul
        {
            name = "Dire Maul",
            encounters = {
                { id = 343, name = "Zevrim Thornhoof" },
                { id = 344, name = "Hydrospawn" },
                { id = 345, name = "Lethtendris" },
                { id = 2792, name = "Pusillin" },
                { id = 346, name = "Alzzin the Wildshaper" },
                { id = 350, name = "Tendris Warpwood" },
                { id = 347, name = "Illyanna Ravenoak" },
                { id = 348, name = "Magister Kalendris" },
                { id = 349, name = "Immol'thar" },
                { id = 361, name = "Prince Tortheldrin" },
                { id = 362, name = "Guard Mol'dar" },
                { id = 363, name = "Stomper Kreeg" },
                { id = 364, name = "Guard Fengus" },
                { id = 365, name = "Guard Slip'kik" },
                { id = 366, name = "Captain Kromcrush" },
                { id = 367, name = "Cho'Rush the Observer" },
                { id = 368, name = "King Gordok" },
                { id = 2793, name = "Lord Hel'nurath" },
                { id = 2794, name = "Tsu'zee" },
            }
        },

        -- Blackrock Spire
        {
            name = "Blackrock Spire",
            encounters = {
                { id = 267, name = "Highlord Omokk" },
                { id = 268, name = "Shadow Hunter Vosh'gajin" },
                { id = 269, name = "War Master Voone" },
                { id = 270, name = "Mother Smolderweb" },
                { id = 271, name = "Urok Doomhowl" },
                { id = 272, name = "Quartermaster Zigris" },
                { id = 274, name = "Halycon" },
                { id = 273, name = "Gizrul the Slavener" },
                { id = 275, name = "Overlord Wyrmthalak" },
                { id = 3062, name = "Pyroguard Emberseer" },
                { id = 3063, name = "Warchief Rend Blackhand" },
                { id = 3068, name = "The Beast" },
                { id = 3069, name = "General Drakkisath" },
                { id = 3070, name = "Lord Valthalak" },
            }
        },

        -- Blackmaw Hold
        {
            name = "Blackmaw Hold",
            encounters = {
                { id = 3315, name = "Withermaw" },
                { id = 3316, name = "Impaan the Imprisoner" },
                { id = 3327, name = "Elder Shaman Bloodmane" },
                { id = 3322, name = "Bonesnout the Unbroken" },
                { id = 3334, name = "Varrox Bleakhoof" },
                { id = 3323, name = "Blackmaw Behemoth" },
                { id = 3336, name = "Unbound Spirit" },
            }
        },

        -- The Shaper's Terrace
        {
            name = "The Shaper's Terrace",
            encounters = {
                { id = 3498, name = "Titanosaur" },
                { id = 3499, name = "Ravasaur Hunters" },
                { id = 3500, name = "Thunderhoof" },
                { id = 3501, name = "Venomridge" },
                { id = 3507, name = "Direhorn Matriarch" },
                { id = 3503, name = "Cinder" },
                { id = 3504, name = "King Op" },
                { id = 3597, name = "Snowtalon" },
                { id = 3505, name = "Bolt" },
                { id = 3600, name = "Vitrix" },
                { id = 3502, name = "Nanaya" },
            }
        },

        -- Stratholme
        {
            name = "Stratholme",
            encounters = {
                { id = 473, name = "Hearthsinger Forresten" },
                { id = 474, name = "Timmy the Cruel" },
                { id = 476, name = "Malor the Zealous" },
                { id = 475, name = "Cannon Master Willey" },
                { id = 477, name = "Archivist Galford" },
                { id = 478, name = "Balnazzar" },
                { id = 472, name = "The Unforgiven" },
                { id = 479, name = "Baroness Anastari" },
                { id = 480, name = "Nerub'enkan" },
                { id = 481, name = "Maleki the Pallid" },
                { id = 482, name = "Magistrate Barthilas" },
                { id = 483, name = "Ramstein the Gorger" },
                { id = 484, name = "Baron Rivendare" },
                { id = 2795, name = "Black Guard Swordsmith" },
                { id = 2796, name = "Crimson Hammersmith" },
                { id = 2797, name = "Ezra Grimm" },
                { id = 2798, name = "Postmaster Malown" },
                { id = 2799, name = "Skul" },
                { id = 2800, name = "Stonespine" },
            }
        },

        -- Scholomance
        {
            name = "Scholomance",
            encounters = {
                { id = 2805, name = "Kirtonos" },
                { id = 2804, name = "Jandice Barov" },
                { id = 2811, name = "Rattlegore" },
                { id = 2809, name = "Marduk Blackpool" },
                { id = 2813, name = "Vectus" },
                { id = 3055, name = "Kormok" },
                { id = 2810, name = "Ras Frostwhisperer" },
                { id = 2803, name = "Instructor Malicia" },
                { id = 2802, name = "Doctor Theolen Krastinov" },
                { id = 2808, name = "Lorekeeper Polkelt" },
                { id = 2812, name = "The Ravenian" },
                { id = 2807, name = "Lord Alexei Barov" },
                { id = 2806, name = "Lady Illucia Barov" },
                { id = 2801, name = "Darkmaster Gandling" },
            }
        }

    }

    return instances;
end 

function addon:GetForeverRaids()
    local instances = {

        -- Barrow Deeps
        {
            name = "Barrow Deeps",
            encounters = {
                { id = 3491, name = "Chillhowl" },
                { id = 3483, name = "Well of Sorrow" },
                { id = 3484, name = "Amethrax" },
                { id = 3489, name = "Khalith the Dreadspinner" },
                { id = 3486, name = "Elder Tangleclaw" },
                { id = 3485, name = "Ravus and Darlissa" },
                { id = 3487, name = "Del'lynar Songwood" },
                { id = 3490, name = "Sonya Darkhallow" },
            }
        },

        -- Hyjal Summit
        {
            name = "Hyjal Summit",
            encounters = {
                { id = 3337, name = "Bandalar, Summit Guardian" },
                { id = 3338, name = "Old Gloomlurker" },
                { id = 3339, name = "Time-Lost Battalion" },
                { id = 3340, name = "Sylvestris and Stormwraith" },
                { id = 3341, name = "Priestess of the Eclipse" },
                { id = 3342, name = "The Restoration of Ala'ro" },
                { id = 3343, name = "Tracker Stillwind" },
                { id = 3344, name = "Ancient of Decay" },
                { id = 3345, name = "Gharalis the Abyssal" },
                { id = 3346, name = "Kathris the Haunted" },
                { id = 3347, name = "Council of Thorns" },
                { id = 3348, name = "Nythus the Dreambound" },
                { id = 3349, name = "The Wild King" },
            }
        },

        -- Onyxia's Lair
        {
            name = "Onyxia's Lair",
            encounters = {
                { id = 1084, name = "Onyxia" },
            }
        },

    }

    return instances;
end