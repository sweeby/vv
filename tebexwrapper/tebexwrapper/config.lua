Config = {}

Config.Webhook = "JOUW_DISCORD_WEBHOOK_URL"

Config.Logs = {
    maxEntries = 250,
    discordName = 'Amsterdam RP Store',
    avatarUrl = 'https://media.discordapp.net/attachments/1465093239936782336/1516798554713362534/amsterdamlogo.png?ex=6a33f43c&is=6a32a2bc&hm=3d64ac0a1ff154ba8a19a2bb69ba2703eb49d077fad0b98d869f6b6032295388&=&format=webp&quality=lossless',
}

Config.Admin = {
    enabled = true,
    discordResource = 'amrp_discordperms',
    discordRole = 'storeadmin',
}

-- Discord bot API (alleen via discord-bot/bot.mjs — geen in-game commands)
Config.DiscordApi = {
    enabled = true,
    secret = 'JOUW_STORE_API_SECRET',
    guildId = '1416816652644909109', -- zelfde als amrp_discordperms Config.GuildID
    botToken = 'JOUW_DISCORD_BOT_TOKEN', -- zelfde als amrp_discordperms
    storeAdminRoleId = '1502448726676078704',
}

Config.CoinsStorage = {
    table = 'vx_tebexwrapper_coins',
}

-- /redeem fallback als Tebex coins niet automatisch binnenkomen (code = tbx-... uit e-mail)
Config.Redeem = {
    enabled = true,
    command = 'redeem',
    requireMatchingFivem = false,
    -- Tebex package ID -> coins (vul aan met IDs uit je Tebex panel)
    packages = {
        [7515793] = 5, -- test pakket
        [7515916] = 5, -- Coinsv2
    },
    -- Fallback op pakketnaam (kleine letters, deelmatch)
    packageNames = {
        coinsv2 = 5,
        coins = 5,
    },
    -- Fallback: Tebex EUR prijs -> coins (1 coin = €1, zelfde als webstore/Tebex)
    prices = {
        ['5.00'] = 5,
        ['15.00'] = 15,
        ['20.00'] = 20,
        ['35.00'] = 35,
        ['50.00'] = 50,
        ['75.00'] = 75,
        ['100.00'] = 100,
        ['150.00'] = 150,
        ['300.00'] = 300,
        ['600.00'] = 600,
    },
}

-- Website bestellingen: /redeem ARP-XXXX-YYYY (bestelcode van webstore)
Config.WebsiteRedeem = {
    enabled = true,
    -- Optioneel: HTTP fallback als redeem-bestand ontbreekt (host je website publiek)
    apiUrl = 'http://localhost:8080',
    secret = 'JOUW_WEBSITE_REDEEM_SECRET',
    requireMatchingPlayer = false,
}

--[[

    matrixwrapper:sendProduct {id} {packageId} {price} {transaction}

    Variabelen (Tebex vult deze zelf in):
    {id}          = FiveM ID van koper
    {packageId}   = Tebex pakket ID → coins via Config.Redeem.packages
    {price}       = betaald bedrag
    {transaction} = tbx-code (voorkomt dubbel /redeem)

    Alternatief met vast aantal coins:
    matrixwrapper:sendProduct {id} 5 {price} {transaction}
]]

-- Store thema: default | christmas | summer (alleen aanpasbaar via admin menu)
Config.Theme = {
    default = 'christmas',
    allowPlayerSwitch = false,
    available = { 'default', 'christmas', 'summer' },
}

Config.GlobalDiscount = {
    enabled = false,
    percent = 0,
    bannerText = 'SPECIALE AANBIEDING',
}

-- Automatisch Discord rol toekennen bij store aankoop
Config.DiscordRoleGrants = {
    enabled = true,
    byProductId = {
        vip = '1502448724700430456',

        -- Pakketten
        ['20k_pack'] = '1517077593827049503',           -- 20K Package
        ['offer_pack'] = '1517077596045840564',         -- Offer Package
        ['captain_pack'] = '1517077594724368505',       -- Captain Package
        ['luitenand_pack'] = '1517077596720861264',     -- Luitenand Package
        ['diamond_pack'] = '1517077595462697050',       -- Diamond Package
        ['king_pack'] = '1517077970580406283',          -- King Package
        ['og_pack'] = '1517077967266779196',            -- OG Package
        ['prime_pack'] = '1517077969821106197',         -- Prime Package
        ['bronze_pack'] = '1517077969313468436',        -- Bronze Package
        ['admirar_pack'] = '1517077968218886275',       -- Admirar Package
        ['silver1year_pack'] = '1517077968571207832',   -- Silver 1 Year Package
        ['colonel_pack'] = '1517078300587982909',       -- Colonel Package
        ['silver_pack'] = '1517078301296820224',        -- Silver 3 Year Package
        ['legendary_pack'] = '1517078303050039406',     -- Legendary Package
        ['suikerfeest_pack'] = '1517078302194536478',   -- Suikerfeest Package
        ['absolute_pack'] = '1517078542104530944',      -- Absolute Package
        ['collecter_pack'] = '1517078543165554719',    -- Collecter Package
        ['beast_pack'] = '1517078544197488679',         -- Beast Package
        ['vip_pack'] = '1517078541530038392',           -- Outplayed Package
        ['starter_pack'] = '1517078544004550676',       -- MIDNIGHT HORROR
        ['startt_pack'] = '1517078544864510063',        -- HERFST PACKAGE
        ['kerstt_pack'] = '1517078846115942540',        -- KERST PACKAGE
    },
}

Config.StoreData = {
    categories = {
        -- crates = {
        --     title = "Mysterie Crates",
        --     description = "Open mysterie pakketten voor willekeurige beloningen!",
        --     icon = "https://png.pngtree.com/png-vector/20231102/ourmid/pngtree-wooden-crate-wood-png-image_10416605.png",
        --     products = {
        --            {
        --             id = "matrix_crate",
        --             name = "Matrix Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 50,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_M4A5V2", name = "WEAPON M4A5V2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "ammo_medium", name = "9mm Ammo", amount = 1000, probability = 35, type = "ammo" },
        --                 { id = "WEAPON_FOOLV2", name = "WEAPON FOOLV2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "RTGM8", name = "MXK 8 Speed", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "OG_crate",
        --             name = "OG Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 60,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "rhinea19x", name = "Vindicator", amount = 1, probability = 35, type = "car" },
        --                 { id = "rwagvenm", name = "Torrenza", amount = 1, probability = 25, type = "car" },
        --                 { id = "rs666mini", name = "Mini Beast 6", amount = 1, probability = 15, type = "car" },
        --                 { id = "rmodlego2", name = " Astrion", amount = 1, probability = 25, type = "car" }
        --             }
        --         },
        --         {
        --             id = "Collecter_crate",
        --             name = "Collecter Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 30,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "scr765LT", name = "Bravado Striker", amount = 1, probability = 15, type = "car" },
        --                 { id = "ammo_medium", name = "9mm Ammo", amount = 100, probability = 35, type = "ammo" },
        --                 { id = "WEAPON_FOOLV2", name = "WEAPON FOOLV2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON FAMAS YELLOW L", name = "WEAPON FAMAS YELLOW L", amount = 1, probability = 25, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "Absolute_crate",
        --             name = "Collecter Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 45,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_M4A5V2", name = "WEAPON M4A5V2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_GRU2", name = "WEAPON GRU2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_BULLPUP_SMG", name = "WEAPON BULLPUP SMG", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_FAMAS_YELLOW", name = "WEAPON FAMAS YELLOW L", amount = 1, probability = 25, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "Suikerfeest_crate",
        --             name = "Suikerfeest Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 35,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_GYSV2", name = "WEAPON GYSV2 L", amount = 1, probability = 35, type = "weapon" },
        --                 { id = "ammo_medium", name = "WEAPON GRU2", amount = 100, probability = 25, type = "ammo" },
        --                 { id = "DBg634x4byv", name = "10 Persoons Super", amount = 1, probability = 25, type = "car" },
        --                 { id = "rolls6x6", name = "[SUPER BEAST] 6X6", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "bronze_crate",
        --             name = "Bronze Mystery Crate",
        --             description = "Een basis crate met verschillende beloningen",
        --             price = 10,
        --             images = {
        --                 "https://i.postimg.cc/43G1CrGX/bronzemysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_HFSMGV2", name = "WEAPON HFSMGV2", amount = 1, probability = 40, type = "weapon" },
        --                 { id = "WEAPON_GRU2", name = "WEAPON GRU2", amount = 1, probability = 30, type = "weapon" },
        --                 { id = "weapon_ump45", name = "UMP-45", amount = 1, probability = 20, type = "weapon" },
        --                 { id = "WEAPON_M4_TACTICAL_RED", name = "WEAPON M4 TACTICAL RED", amount = 1, probability = 10, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "silver_crate",
        --             name = "Silver Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 15,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "cyphx", name = "Ravager", amount = 1, probability = 15, type = "car" },
        --                 { id = "rhinea19x", name = "Vindicator", amount = 1, probability = 45, type = "car" },
        --                 { id = "WEAPON_M4_TACTICAL_RED_R", name = "WEAPON M4 TACTICAL RED R", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_ULLPUP_MG", name = "WEAPON BULLPUP SMG", amount = 1, probability = 15, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "golden_crate",
        --             name = "Golden Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 30,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "rs666mini", name = "Mini Beast 6", amount = 1, probability = 35, type = "car" },
        --                 { id = "dubmono", name = "Dominex", amount = 1, probability = 15, type = "car" },
        --                 { id = "torosven", name = "Aetheron", amount = 1, probability = 25, type = "car" },
        --                 { id = "WEAPON_AWP_ASIIMOV", name = "AWP ASIIMOV L", amount = 1, probability = 25, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "diamond_crate",
        --             name = "Diamond Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 40,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "dubmono", name = "Dominex", amount = 1, probability = 35, type = "car" },
        --                 { id = "kcjub", name = "Overdrive", amount = 1, probability = 25, type = "car" },
        --                 { id = "torosven", name = "Aetheron", amount = 1, probability = 25, type = "car" },
        --                 { id = "hycwagen", name = "Spectra", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "platinum_crate",
        --             name = "Platinum Mystery Cratplatinum",
        --             description = "Een premium crate met betere beloningen",
        --             price = 45,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "rhinea19x", name = "Vindicator", amount = 1, probability = 35, type = "car" },
        --                 { id = "dubmono", name = "Dominex", amount = 1, probability = 25, type = "car" },
        --                 { id = "weapon_rifle", name = "AK-47", amount = 1, probability = 25, type = "car" },
        --                 { id = "rs666mini", name = "Mini Beast 6", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "beast_crate",
        --             name = "Beast Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 60,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "sou_23s63T", name = "Rocket X", amount = 1, probability = 15, type = "car" },
        --                 { id = "25c8suv", name = "Envora Flash", amount = 1, probability = 25, type = "car" },
        --                 { id = "q8prior6", name = "Zentrix 6X6", amount = 1, probability = 25, type = "car" },
        --                 { id = "scr765LT", name = "Bravado Striker", amount = 1, probability = 35, type = "car" }
        --             }
        --         },
        --         {
        --             id = "legendary_crate",
        --             name = "Legendary Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 35,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_AWP_ASIIMOV", name = "AWP ASIIMOV L", amount = 1, probability = 35, type = "weapon" },
        --                 { id = "RTGM8", name = "MXK 8 Speed", amount = 1, probability = 25, type = "car" },
        --                 { id = "mrwheelchair", name = "Mexc Bodykit XXL", amount = 1, probability = 25, type = "car" },
        --                 { id = "sou_23s63T", name = "Rocket X", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "Colonel_crate",
        --             name = "Beast Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 55,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "sou_23s63t", name = "Rocket X", amount = 1, probability = 15, type = "car" },
        --                 { id = "ammo_medium", name = "9mm Ammo", amount = 100, probability = 35, type = "ammo" },
        --                 { id = "WEAPON_AKPUV2", name = "WEAPON AKPUV2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "hycbuff", name = "Ignis", amount = 1, probability = 25, type = "car" }
        --             }
        --         },
        --         {
        --             id = "King_crate",
        --             name = "King Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 60,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "torosven", name = "Aetheron", amount = 1, probability = 25, type = "car" },
        --                 { id = "cometven", name = "Veyronix", amount = 1, probability = 25, type = "car" },
        --                 { id = "hycwagen", name = "Spectra", amount = 1, probability = 25, type = "car" },
        --                 { id = "strcoupe", name = "MirageX", amount = 1, probability = 25, type = "car" }
        --             }
        --         },
        --         {
        --             id = "Outplayed_crate",
        --             name = "Outplayed Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 35,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_HFSMGV2", name = "WEAPON HFSMGV2 L", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_SCEVO", name = "WEAPON SCEVO L", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_GRU2", name = "WEAPON GRU2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "WEAPON_AKPUV2", name = "WEAPON AKPUV2", amount = 1, probability = 25, type = "weapon" }
        --             }
        --         },
        --         {
        --             id = "Offer_crate",
        --             name = "Offer Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 40,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_GALILARV2", name = "WEAPON GALILARV2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "ammo_medium", name = "9mm Ammo", amount = 100, probability = 35, type = "ammo" },
        --                 { id = "WEAPON_FOOLV2", name = "WEAPON FOOLV2", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "nov", name = "Vintari H1X", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --         {
        --             id = "20K_crate",
        --             name = "20K Mystery Crate",
        --             description = "Een premium crate met betere beloningen",
        --             price = 50,
        --             images = {
        --                 "https://i.postimg.cc/5tmSfn9Q/zilveremysterybox.webp"
        --             },
        --             type = "crate",
        --             rewards = {
        --                 { id = "WEAPON_M4_TACTICAL_RED", name = "WEAPON M4 TACTICAL RED R", amount = 1, probability = 25, type = "weapon" },
        --                 { id = "ammo_medium", name = "9mm Ammo", amount = 100, probability = 35, type = "ammo" },
        --                 { id = "cyphx", name = "Ravager", amount = 1, probability = 25, type = "car" },
        --                 { id = "scrgtrv2", name = "XS Dubbel Speed", amount = 1, probability = 15, type = "car" }
        --             }
        --         },
        --     }
        -- },
        killmessages = {
            title = 'Kill Messages',
            description = 'Zorg ervoor dat iemand een mededeling in zijn scherm krijgt wanneer je iemand vermoord!',
            icon = "https://i.postimg.cc/qBN6D622/388cf485-08f8-4035-8617-0e005580fec1-removalai-preview.png",
            products = {     
                {
                    id = 'vip',
                    name = 'Kill messages - VIP',
                    description = 'Iemand vermoord in de stad? Jouw custom tekst komt in iedereen zijn beeld die je vermoord. /killmessage om het te activeren!',
                    amount = 1,
                    price = 15,
                    images = {
                        'https://i.postimg.cc/tJZgq45C/vip.png'
                    },
                    type = "killmessage"
                },
                {
                     id = 'patron',
                    name = 'Kill messages - Patron',
                    description = 'Iemand vermoord in de stad? Jouw custom tekst komt in iedereen zijn beeld die je vermoord. /killmessage om het te activeren!',
                    amount = 1,
                    price = 20,
                    images = {
                        'https://i.postimg.cc/L6PsGh5c/patron.png'
                    },
                    type = "killmessage"
                },
                {
                    id = 'master',
                    name = 'Kill messages - Master',
                    description = 'Iemand vermoord in de stad? Jouw custom tekst komt in iedereen zijn beeld die je vermoord. /killmessage om het te activeren!',
                    amount = 1,
                    price = 25,
                    images = {
                        'https://i.postimg.cc/qRmtBYHK/master.png'
                    },
                    type = "killmessage"
                },
                {
                    id = 'thelegend',
                    name = 'Kill messages - The Legend',
                    description = 'Iemand vermoord in de stad? Jouw custom tekst komt in iedereen zijn beeld die je vermoord. /killmessage om het te activeren!',
                    amount = 1,
                    price = 30,
                    images = {
                        'https://i.postimg.cc/tT7qk48t/thelegend.png'
                    },
                    type = "killmessage"
                },
            }
        },
        fireworks = {
            title = 'Vuurwerk',
            description = 'Vuurwerk!',
            icon = "https://i.postimg.cc/qvj78zPp/c2e50120-a57b-4521-9893-7ca80d9d490d-removalai-preview.png",
            products = {     
                {
                    id = 'fireworks_solar_flare',
                    name = 'Hand Vuurwerk 8 shots',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 3,
                    images = {
                        'https://i.postimg.cc/g0qSNLV3/fireworks-solar-flare.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_rocket',
                    name = 'Vuurwerk Pijl',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 2,
                    images = {
                        'https://i.postimg.cc/15QfGxjN/fireworks-rocket.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_small',
                    name = 'Harde Knal',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 1,
                    images = {
                        'https://i.postimg.cc/nhMZ70pQ/fireworks-pyro-small.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_ruglong',
                    name = 'Nitraat Mat',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 3,
                    images = {
                        'https://i.postimg.cc/B6mMxcqQ/fireworks-pyro-ruglong.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_box_mega',
                    name = 'Korte Knal Mat',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 2,
                    images = {
                        'https://i.postimg.cc/FKZZ4gkg/fireworks-pyro-rug.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_pirate',
                    name = 'Knal Rotje',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 1,
                    images = {
                        'https://i.postimg.cc/g2ptb0tC/fireworks-pyro-pirate.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_mega',
                    name = 'MEGA Vuurwerk Knal',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 2,
                    images = {
                        'https://i.postimg.cc/nhMZ70pQ/fireworks-pyro-small.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_medium',
                    name = 'Medium Vuurwerk Knal',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 1,
                    images = {
                        'https://i.postimg.cc/nhMZ70pQ/fireworks-pyro-small.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_fontain',
                    name = 'Fontein',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 4,
                    images = {
                        'https://i.postimg.cc/6pQRZJ8q/fireworks-pyro-fontain.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_flare3',
                    name = 'Rookbom Blauw',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 5,
                    images = {
                        'https://i.postimg.cc/BZYJvrfR/8a62399a-f63b-4b26-b700-a59569a7dffc-removalai-preview.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_flare2',
                    name = 'Rookbom Rood',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 5,
                    images = {
                        'https://i.postimg.cc/fbfJq8SW/11137526-bf2f-4379-bbd4-2d1e5577f365-removalai-preview.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_pyro_flare1',
                    name = 'Rookbom Paars',
                    description = 'Vuurwerk producten zijn enkel beschikbaar T/M 31 December!',
                    amount = 1,
                    price = 5,
                    images = {
                        'https://i.postimg.cc/t4DKrPC0/c8f9398a-d6a0-4e57-91db-66bc309a1a05-removalai-preview.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_box_normal',
                    name = 'Normaal vuurwerk box',
                    description = 'Normaal vuurwerk box 16 shots!',
                    amount = 1,
                    price = 5,
                    images = {
                        'https://i.postimg.cc/prD7K51B/fireworks-box-ultimate.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_box_mega',
                    name = 'MEGA vuurwerk box',
                    description = 'MEGA vuurwerk box 50 shots!',
                    amount = 1,
                    price = 10,
                    images = {
                        'https://i.postimg.cc/prD7K51B/fireworks-box-ultimate.png'
                    },
                    type = "firework"
                },
                {
                    id = 'fireworks_box_ultimate',
                    name = 'Ultimate vuurwerk box',
                    description = 'Ultimate vuurwerk box 75 shots!',
                    amount = 1,
                    price = 15,
                    images = {
                        'https://i.postimg.cc/prD7K51B/fireworks-box-ultimate.png'
                    },
                    type = "firework"
                },
            }
        },
        vip = {
            title = "VIP",
            description = "Word VIP en ontvang een speciale melding wanneer je joint! Iedereen ziet dat jij bent gejoined met een exclusieve VIP-announce waarin je naam verschijnt. Laat zien dat jij een echte VIP bent!",
            products = {
                {
                    id = 'vip',
                    name = "VIP",
                    description = "Je krijgt een melding in-game voor iedereen te zien waar je naam bij staat!",
                    amount = 1,
                    price = 15,
                    images = {
                        'https://i.postimg.cc/zvLNbCJT/aedaecfa-ac5c-4063-a687-82cd6cb69db6.png'
                    },
                    type = "vip"
                },
                {
                    id = 'patron',
                    name = "Patron",
                    description = "Je krijgt een melding in-game voor iedereen te zien waar je naam bij staat!",
                    amount = 1,
                    price = 20,
                    images = {      
                        'https://i.postimg.cc/zDkX9jQk/af782202-e3c6-485c-8732-9bef5dae39d2.png'
                    },
                    type = "vip"
                },
                {
                    id = 'master',
                    name = "Master",
                    description = "Je krijgt een melding in-game voor iedereen te zien waar je naam bij staat!",
                    amount = 1,
                    price = 25,
                    images = {
                        'https://i.postimg.cc/qqFF9WH4/1a7ebb02-8ae2-409e-9f3e-b081c4b130cc.png'
                    },
                    type = "vip"
                },
                {
                    id = 'thelegend',
                    name = "The Legend",
                    description = "Je krijgt een melding in-game voor iedereen te zien waar je naam bij staat!",
                    amount = 1,
                    price = 30,
                    images = {
                        'https://i.postimg.cc/wBWnX14w/8c854546-8a53-41a3-9bd5-8d2099c66ba8.png'
                    },
                    type = "vip"
                }
            }
        },
        autos = {
            title = "Speciale Voertuigen",
            description = "Ontdek een exclusieve collectie auto's in onze shop, zorgvuldig geselecteerd voor de ultieme rijbeleving. Van razendsnelle supercars tot robuuste SUVs – luxe en prestaties waren nog nooit zo bereikbaar!",
            icon = "https://png.pngtree.com/png-vector/20221022/ourmid/pngtree-porsche-911-carrera-s-ilustrasi-vector-kartun-png-image_6382619.png",
            products = {
                -- {
                --     id = "cyphx",
                --     name = "Ravager",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/1511yhrf/cyphx.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "cazadortcr",
                --     name = "Driftor",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 30,
                --     images = {
                --         "https://i.postimg.cc/RVhKCySc/cazadortcr.png"
                --     },
                --     type = "car"
                -- },
                {
                    id = "rhinea19x",
                    name = "Vindicator",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/qM6q5TBS/rhinea19x.png",
                        "https://i.postimg.cc/g0D5QwLT/cc282417b807e4698793a326f7039728fc205fb1.png",
                        "https://i.postimg.cc/V6kT8Yjs/5ba6ddbb03e4365bce602813c175c08a94a777f6.png",
                        "https://i.postimg.cc/zB2QD9jW/5f6d78ca02334f319d5a4a0439a7ba5463c44316.png",
                    },
                    type = "car"
                },
                {
                    id = "hycenty",
                    name = "Sentraxx",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 45,
                    images = {
                        "https://i.postimg.cc/hGvtVWwK/hycenty.png",
                        "https://i.postimg.cc/02wYrLfF/850ce7842527113eb72119896356a03df7c6f40e.png",
                        "https://i.postimg.cc/7ZrgzmtL/5167e08a4cf5774644c70da067e2e8bb425c7a98.png",
                        "https://i.postimg.cc/pd2zGyHM/6aead52cffc4c5dc3514c21e009bed998542c900.png",
                    },
                    type = "car"
                },
                {
                    id = "rwagvenm",
                    name = "Torrenza",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/02Ck3yRB/rwagvenm.png",
                        "https://i.postimg.cc/0QC8t2Pt/5113d83eb7a76f543a1a74c3a31245f61123a9b1.png",
                        "https://i.postimg.cc/T1YTBMPw/d5b48e3950310863ea454c919d1945f518cd8c39.png",
                    },
                    type = "car"
                },
                {
                    id = "kcjub",
                    name = "Overdrive",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/g2rCDzYs/kcjub.png",
                        "https://i.postimg.cc/YSPpZyWz/9f52b6d95ebdd4ecc3e8529870599187cbbba6dd.png",
                        "https://i.postimg.cc/430JqF90/8a926a063943f5e73dfea2554f836978dd35524d.png",
                        "https://i.postimg.cc/FRJ94gyP/9329327bc069f1e1a9af8621c9abd7bc13956dc1.png",
                        "https://i.postimg.cc/XJyVbcKb/f36be8b844cd2c789b70f6655e1959ed72593fe4.png",
                    },
                    type = "car"
                },
                {
                    id = "dubmono",
                    name = "Dominex",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 50,
                    images = {
                        "https://i.postimg.cc/YCmX0h2r/dubmono.png",
                        "https://i.postimg.cc/zf2B5G9f/ed4a920322862319292f8dae3b382438df69a3f9.png",
                        "https://i.postimg.cc/g0tJd2fq/230d895183ab4ae507180e06835f474baa010fee.png",
                        "https://i.postimg.cc/rpZmcwvZ/4cb6c2b4fae8e0ccde01c8f1e372db1923d47249.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "hycgaunt",
                --     name = "Crescenta",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/BnDgskNf/hycgaunt.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "hycbuff",
                --     name = "Ignis",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/pLNf0kxR/hycbuff.png"
                --     },
                --     type = "car"
                -- },
                {
                    id = "hycwagen",
                    name = "Spectra",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 45,
                    images = {
                        "https://i.postimg.cc/NG5z9gxk/hycwagen.png",
                        "https://i.postimg.cc/1zmP81pJ/ba10df232c2e42b8c0d0d550e697e6ffd21555b4.png",
                        "https://i.postimg.cc/fb8sXqK2/1a0d2e6dc6e0fb6acaab6d6ff5b29b6235f07d1a.png",
                        "https://i.postimg.cc/tgBbPvk1/438ca77281b1fd3e003262dfd4b7a877d3cc5278.png",
                    },
                    type = "car"
                },
                {
                    id = "torosven",
                    name = "Aetheron",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 40,
                    images = {
                        "https://i.postimg.cc/c1pXvfCx/torosven.png",
                        "https://i.postimg.cc/VsMvt1xr/d49545fc9115d79f8dbceb018456345fcea637cd.png",
                        "https://i.postimg.cc/qMTRXSrQ/1ff3eebcf0dd8d6d1ac118cdb0ae63aa0bbf4296.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "zentven",
                --     name = "Ferox",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 50,
                --     images = {
                --         "https://i.postimg.cc/c47M6jPg/zentven.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "cometven",
                --     name = "Veyronix",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/PfY1F9Xy/cometven.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "ballvenm",
                --     name = "Oxira",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 35,
                --     images = {
                --         "https://i.postimg.cc/0yWSwqnc/ballvenm.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "strwag",
                --     name = "Stalloris",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/J4T0T5kx/strwag.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "strcoupe",
                --     name = "MirageX",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 30,
                --     images = {
                --         "https://i.postimg.cc/85VzFy2b/strcoupe.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "flashgrs",
                --     name = "Furion",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/x1Jf6DYM/flashgrs.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "dawn",
                --     name = "Apexra",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/L5QSVvbD/dawn.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "tailgatersr",
                --     name = "Falcron",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/43Qr5BKS/tailgatersr.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "cazador",
                --     name = "Novaro",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/yNjb9x5j/cazador.jpg"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "rsxven",
                --     name = "Ravaro",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/kM27JP6Y/rsxven.png"
                --     },
                --     type = "car"
                -- },
                {
                    id = "gazatar",
                    name = "Crysera",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/wxftH0dp/e24720dabaaccbb90025b6f44cd9fbd3aed8fc29.png",
                        "https://i.postimg.cc/gkxx08Y8/f0612c7b3e8ff3d5752e739359c707172e1204f7.png",
                        "https://i.postimg.cc/xTBcN8Ch/5787d4ea3e315e1f272d862acbdf57c7fdfc662b.png",
                        "https://i.postimg.cc/RZfq7mJq/edf36c5b45a14e35c5175e51746e1f4c4622c38d.png",
                    },
                    type = "car"
                },
                {
                    id = "sr8elem",
                    name = "Zeraxa",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/wBTR5PX8/7e3a6dae0858f8e1ce9dc9e22185753dd8e2987d.png",
                        "https://i.postimg.cc/5tNQ5GBW/31a8d4960f3af85d1bc25a945431f819c921653b.png",
                        "https://i.postimg.cc/8CPfd3RV/d0000ff1f064aa4384191168fb531199a3769adc.png",
                        "https://i.postimg.cc/R0VJ18c2/92c6f3e147fd4c2bd16b224ad51ac8fc05cd57df.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "cazadortcr",
                --     name = "Arclite",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/fyfGHCqq/thraxven.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "torosven",
                --     name = "Verrano",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 30,
                --     images = {
                --         "https://i.postimg.cc/43Sy634B/d8f3ae3539d2f0a3a49b2697ca7415f29e9349bd.png",
                --         "https://i.postimg.cc/kGr5HhbW/41d9104465a77d62cbc115e9dd980a998dffc005.png",
                --         "https://i.postimg.cc/VsMvt1xr/d49545fc9115d79f8dbceb018456345fcea637cd.png",
                --         "https://i.postimg.cc/qMTRXSrQ/1ff3eebcf0dd8d6d1ac118cdb0ae63aa0bbf4296.png",
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "turisgt3",
                --     name = "Cindrix",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/vBBx82f9/turisgt3.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "zentven",
                --     name = "Talonis",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 35,
                --     images = {
                --         "https://i.postimg.cc/wvLMBK3f/zentven.png",
                --         "https://i.postimg.cc/J44rfH3c/b98991f1-99c2-463d-8ced-60b75b63c995.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "hycgaunt",
                --     name = "Voltra",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 10,
                --     images = {
                --         "https://i.postimg.cc/Gtf5gfJz/b455cda5-53aa-47ca-9cb3-b68df7629a3d.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "temphyc",
                --     name = "Axora",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 40,
                --     images = {
                --         "https://i.postimg.cc/xCB6QzhG/b4b44d7e-188c-4988-9f9c-eb26278b62a5.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "dawn",
                --     name = "Noxen",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 10,
                --     images = {
                --         "https://i.postimg.cc/2SGXP3wn/378b856c-894e-4c25-a9aa-4d42c27b5516.png"
                --     },
                --     type = "car"
                -- },
                {
                    id = "cyphx",
                    name = "Serrato",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/pdwxV5LH/f9f417aa993e957b962033f72017cb46eaf59877.png",
                        "https://i.postimg.cc/d1GFhQh7/093e38dbbd84b24580cfe892d6eb709130717e38.png",
                        "https://i.postimg.cc/QCs31L76/9c819ba7ee9eb7aeab60190b9fb8ecf4f2807709.png",
                        "https://i.postimg.cc/44bZZdC2/0c11195b0ad4cd2c3164af2535fdded9d5df52e2.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "hycenty",
                --     name = "Savro Glide",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 30,
                --     images = {
                --         "https://i.postimg.cc/NFWRp4gd/71bbee5f4fe2cc38270ffbf9a1c4b30c41734b88.png",
                --         "https://i.postimg.cc/02wYrLfF/850ce7842527113eb72119896356a03df7c6f40e.png",
                --         "https://i.postimg.cc/7ZrgzmtL/5167e08a4cf5774644c70da067e2e8bb425c7a98.png",
                --         "https://i.postimg.cc/pd2zGyHM/6aead52cffc4c5dc3514c21e009bed998542c900.png",
                --     },
                --     type = "car"
                -- },
                {
                    id = "hycenty",
                    name = "Valtu NXT",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/NFWRp4gd/71bbee5f4fe2cc38270ffbf9a1c4b30c41734b88.png",
                        "https://i.postimg.cc/02wYrLfF/850ce7842527113eb72119896356a03df7c6f40e.png",
                        "https://i.postimg.cc/7ZrgzmtL/5167e08a4cf5774644c70da067e2e8bb425c7a98.png",
                        "https://i.postimg.cc/pd2zGyHM/6aead52cffc4c5dc3514c21e009bed998542c900.png",
                    },
                    type = "car"
                },
                {
                    id = "torosven",
                    name = "Kairox Uno",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 40,
                    images = {
                        "https://i.postimg.cc/43Sy634B/d8f3ae3539d2f0a3a49b2697ca7415f29e9349bd.png",
                        "https://i.postimg.cc/kGr5HhbW/41d9104465a77d62cbc115e9dd980a998dffc005.png",
                        "https://i.postimg.cc/VsMvt1xr/d49545fc9115d79f8dbceb018456345fcea637cd.png",
                        "https://i.postimg.cc/qMTRXSrQ/1ff3eebcf0dd8d6d1ac118cdb0ae63aa0bbf4296.png",
                    },
                    type = "car"
                },
                {
                    id = "clubrhyc",
                    name = "Orixa Volt",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/QdMW1wkC/8891e305261ebec1a55b7a7aa0f25ecff399e2cf.png",
                        "https://i.postimg.cc/P5Fv4y23/6958c3d9024188a10bc1d0efa80e39deb7f7e588.png",
                        "https://i.postimg.cc/fbGt4L4W/7beb45baee2012ae6014e2d676eb802d452e065f.png",
                        "https://i.postimg.cc/d3vh1xtS/c28181b3cc09be23728fc4bfb346f93291f618bb.png",
                        "https://i.postimg.cc/0jfbJ0zz/9d0014aff49a50893e7baf27a84f4c58d1947f0f.png",
                    },
                    type = "car"
                },
                {
                    id = "rwagvenm",
                    name = "Daxon ZR",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/mD4LNFfC/43d078394b9034a8fccb93b104eb726d4b493941.png",
                        "https://i.postimg.cc/0QC8t2Pt/5113d83eb7a76f543a1a74c3a31245f61123a9b1.png",
                        "https://i.postimg.cc/T1YTBMPw/d5b48e3950310863ea454c919d1945f518cd8c39.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "rwagvenm",
                --     name = "Tavra XR",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 30,
                --     images = {
                --         "https://i.postimg.cc/mD4LNFfC/43d078394b9034a8fccb93b104eb726d4b493941.png",
                --         "https://i.postimg.cc/0QC8t2Pt/5113d83eb7a76f543a1a74c3a31245f61123a9b1.png",
                --         "https://i.postimg.cc/T1YTBMPw/d5b48e3950310863ea454c919d1945f518cd8c39.png",
                --     },
                --     type = "car"
                -- },
                {
                    id = "sent5bxane",
                    name = "Rovik Pulse",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 25,
                    images = {
                        "https://i.postimg.cc/Rq5XN9nM/493a7f35baa23e260cb21d1a66a46b1769bc0768.png",
                        "https://i.postimg.cc/7PG4GV2w/e35c670a5691e26c9ac6ff04adac09826b0f3679.png",
                        "https://i.postimg.cc/X790xYLs/382e8344710484bdb64623d0dc2dcf016887775d.png",
                        "https://i.postimg.cc/nhZfWfwh/7dcb2a3eb363055dc77046200e2c74953451cbd6.png",
                    },
                    type = "car"
                },
                {
                    id = "sr8elem",
                    name = "Arqon",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/qBnYHZKy/07d5480ffe6fb14dee816351df6b1bba73ee530a.png",
                        "https://i.postimg.cc/15Qdmc0Y/97f7394e2a480ff10657d119f1c52f9e0e7f33d4.png",
                        "https://i.postimg.cc/SNfvJ2VP/c7df93e9cac033f9ef3e807e40880ba37f78454d.png",
                        "https://i.postimg.cc/L840f9b6/dc380cc16d1240bf70f524e0d795a360e974101a.png",
                    },
                    type = "car"
                },
                {
                    id = "strman",
                    name = "Velra Flux",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 50,
                    images = {
                        "https://i.postimg.cc/TY0tR833/8fd8c88fb3783bb9641682156bb571cf23222450.png",
                        "https://i.postimg.cc/rwpQshDD/8121e5e7101fcf615fddb448f0df02d8dacedbeb.png",
                        "https://i.postimg.cc/8zCtcy7n/68a9c5ca3f88a37cf585677e7a47441c194d9f2f.png",
                        "https://i.postimg.cc/qvZQ38nH/52515baceedb87640796019ece4fb69081893502.png",
                    },
                    type = "car"
                },
                {
                    id = "reblax",
                    name = "Rysa",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 45,
                    images = {
                        "https://i.postimg.cc/k4CS64Tz/caf1324de4827d5a45b8947df3d66450f34de623.png",
                        "https://i.postimg.cc/85GvJ5Z2/c7c528b068b832e1b37531e3acbcbbf5e962148d.png",
                        "https://i.postimg.cc/vBvVWsjY/6fa564f6aecd602761d9c07e1ade94ad2e3b9750.png",
                    },
                    type = "car"
                },
                -- {
                --     id = "cometven",
                --     name = "Kratosh",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/J42sKQwH/a1d83aa0-413b-4618-9f6b-3d8f77ef9bb7.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "cazadortcr",
                --     name = "Dynara",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/sXHzyw4H/2541c268-6816-4ad1-aa91-0c21676fb3c9.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "cazador",
                --     name = "Falvion",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 10,
                --     images = {
                --         "https://i.postimg.cc/CKPMLhF1/ab97168c-0d27-4cc3-920a-6909fcfdcc8e.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "abfbuff",
                --     name = "Orionix",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/0N6FDPYS/853017b6-f9ff-4f88-9f29-6e033194c816.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "rsxven",
                --     name = "Cortexa",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/B6mF39z5/f1bdb40c-da83-4332-9a49-2d8325476bbb.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "strcoupe",
                --     name = "Zephyra",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 35,
                --     images = {
                --         "https://i.postimg.cc/vHrV8VC1/268a539a-c9c1-4ad2-b2bd-672511407cb7.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "strmark",
                --     name = "Tremora",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 45,
                --     images = {
                --         "https://i.postimg.cc/4x4mJFzj/7ff0bf93-c237-4c2d-bbbb-30c88c41079f.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "strwag",
                --     name = "Veltrix",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 10,
                --     images = {
                --         "https://i.postimg.cc/vBbKjfRf/d13fb9d6-773c-4361-b775-020301dbe299.png"
                --     },
                --     type = "car"
                -- },
                -- {
                --     id = "tailgatersr",
                --     name = "Scytheon",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 25,
                --     images = {
                --         "https://i.postimg.cc/jjsQYX5t/57725f54-b183-4e37-82cf-fbc6cfebd291.png"
                --     },
                --     type = "car"
                -- },
            }
        },
        wapens = {
            title = "Wapens",
            description = "Geen zin in eindeloos grinden? Ontdek onze webshop voor handige wapens en bewapen jezelf met stijl.",
            icon = "assets/categories/wapens.png",
            products = {
                {
                    id = "WEAPON_HFSMGV2",
                    name = "WEAPON HFSMGV2 L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/Rh5wX5W3/dailyee-pack71.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_HFSMGV2", amount = 1, type = "weapon", name = "HFSMGV2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_SCEVO",
                    name = "WEAPON SCEVO L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/3xsryKVr/dailyee-pack67.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_SCEVO", amount = 1, type = "weapon", name = "SCEVO L"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_AWP_ASIIMOV",
                    name = "AWP ASIIMOV L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/6QVKyCdx/dailyee-pack66.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_AWP_ASIIMOV", amount = 1, type = "weapon", name = "ASIIMOV L"},
                        {id = "ammo-sniper", amount = 50, type = "item", name = "Sniper Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_GRU2",
                    name = "WEAPON GRU2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/yd6Mxt1c/dailyee-pack72.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_GRU2", amount = 1, type = "weapon", name = "GRU2"},
                        {id = "ammo-rifle", amount = 20, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_AKPUV2",
                    name = "WEAPON AKPUV2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/43sM2q9C/dailyee-pack68.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_AKPUV2", amount = 1, type = "weapon", name = "AKPUV2"},
                        {id = "ammo-rifle", amount = 20, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_FOOLV2",
                    name = "WEAPON FOOLV2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/05h9X55J/dailyee-pack73.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_FOOLV2", amount = 1, type = "weapon", name = "FOOLV2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M4_TACTICAL_RED",
                    name = "WEAPON M4 TACTICAL RED R",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/Px9n7KHj/dailyee-pack69.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M4_TACTICAL_RED", amount = 1, type = "weapon", name = "M4 TACTICAL RED R"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M4A5V2",
                    name = "WEAPON M4A5V2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/Y06DxxCw/dailyee-pack65.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M4A5V2", amount = 1, type = "weapon", name = "M4A5V2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_BULLPUP_SMG",
                    name = "WEAPON BULLPUP SMG",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/YSL33xdL/dailyee-pack64.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_BULLPUP_SMG", amount = 1, type = "weapon", name = "BULLPUP SMG"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_FAMAS_YELLOW",
                    name = "WEAPON FAMAS YELLOW L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/4NhxX720/dailyee-pack74.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_FAMAS_YELLOW", amount = 1, type = "weapon", name = "FAMAS YELLOW L"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_GYSV2",
                    name = "WEAPON GYSV2 L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/GtTd3VKS/dailyee-pack70.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_GYSV2", amount = 1, type = "weapon", name = "GYSV2 L"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_GALILARV2",
                    name = "WEAPON GALILARV2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/YCzGwLjZ/dailyee-pack75.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_GALILARV2", amount = 1, type = "weapon", name = "GALILARV2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_L85_CHRISTMAS",
                    name = "WEAPON CHRISTMAS",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/dt0r13ks/WEAPON-L85-CHRISTMAS-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_L85_CHRISTMAS", amount = 1, type = "weapon", name = "L85 CHRISTMAS"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_NVRIFLE_PURPLE",
                    name = "WEAPON NVRIFLE PURPLE",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/vmym42qS/WEAPON-NVRIFLE-PURPLE-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_NVRIFLE_PURPLE", amount = 1, type = "weapon", name = "NVRIFLE PURPLE"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M4A5V2",
                    name = "WEAPON_M4A5V2 L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/4dD4T898/WEAPON-M4A5V2-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M4A5V2", amount = 1, type = "weapon", name = "M4A5V2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_SCEVO",
                    name = "SCEVO",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/gJPBF806/WEAPON-SCEVO-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_SCEVO", amount = 1, type = "weapon", name = "SCEVO"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_PISTOL50",
                    name = "DESERT_EAGLE_L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/KzFQsb95/DESERT-EAGLE-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_PISTOL50", amount = 1, type = "weapon", name = "EAGLE"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_BERYL_762",
                    name = "BERYL_762",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/Kcprtty4/WEAPON-BERYL-762-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_BERYL_762", amount = 1, type = "weapon", name = "BERYL_762"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_AK47_NIGHTWISH",
                    name = "AK47_NIGHTWISH",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/hGCbMm7r/WEAPON-AK47-NIGHTWISH-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_AK47_NIGHTWISH", amount = 1, type = "weapon", name = "NIGHTWISH"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_BAS_P_RED",
                    name = "BAS_P_RED",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/QCT2KYQK/WEAPON-BAS-P-RED-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_BAS_P_RED", amount = 1, type = "weapon", name = "BAS_P_RED"},
                        {id = "ammo-9", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_BULLPUP_SMG",
                    name = "BULLPUP_SMG",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/y8VG78bJ/WEAPON-BULLPUP-SMG-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_BULLPUP_SMG", amount = 1, type = "weapon", name = "BULLPUP_SMG"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_FAMAS",
                    name = "FAMAS",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/Y0H38XcG/WEAPON-FAMAS-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_FAMAS", amount = 1, type = "weapon", name = "FAMAS"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_HK516V2",
                    name = "HK516V2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/x1wbKXVC/WEAPON-HK516V2-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_HK516V2", amount = 1, type = "weapon", name = "HK516V2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_HOWAT20",
                    name = "HOWAT20",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/FsfRDhZG/WEAPON-HOWAT20-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_HOWAT20", amount = 1, type = "weapon", name = "HOWAT20"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_LMTM4R",
                    name = "LMTM4R",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/ydbKZS2w/WEAPON-LMTM4R-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_LMTM4R", amount = 1, type = "weapon", name = "LMTM4R"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M4_A_W",
                    name = "M4_A_W",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/VLy6G3HV/WEAPON-M4-A-W-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M4_A_W", amount = 1, type = "weapon", name = "M4_A_W"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M4_HALLOWEEN",
                    name = "M4_HALLOWEEN",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/8PVpBL7S/WEAPON-M4-HALLOWEEN-L-1.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M4_HALLOWEEN", amount = 1, type = "weapon", name = "M4_HALLOWEEN"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M47V2",
                    name = "M47V2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/rsNv90HD/WEAPON-M47V2-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M47V2", amount = 1, type = "weapon", name = "M47V2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M82V2",
                    name = "M82V2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/W3RCLwLV/WEAPON-M82V2-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M82V2", amount = 1, type = "weapon", name = "M82V2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_MP5",
                    name = "MP5",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/nLKYr491/WEAPON-MP5-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_MP5", amount = 1, type = "weapon", name = "MP5"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_NVRIFLE",
                    name = "NVRIFLE",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/vmvfbGC4/WEAPON-NVRIFLE-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_NVRIFLE", amount = 1, type = "weapon", name = "NVRIFLE"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_P20_ASIIMOV",
                    name = "P20_ASIIMOV",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/dV2TjqQs/WEAPON-P20-ASIIMOV-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_P20_ASIIMOV", amount = 1, type = "weapon", name = "P20_ASIIMOV"},
                        {id = "ammo-45", amount = 50, type = "item", name = "SMG Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_SCAR-L",
                    name = "SCAR-L",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 40,
                    images = {
                        "https://i.postimg.cc/Xv2K9VLT/WEAPON-SCAR-L-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_SCAR-L", amount = 1, type = "weapon", name = "SCAR-L"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_VECTOR",
                    name = "VECTOR",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/KcTL8rX8/WEAPON-VECTOR-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_VECTOR", amount = 1, type = "weapon", name = "VECTOR"},
                        {id = "ammo-45", amount = 50, type = "item", name = "SMG Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_XM7_6_8",
                    name = "XM7_6_8",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/jjW2kttt/WEAPON-XM7-6-8-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_XM7_6_8", amount = 1, type = "weapon", name = "XM7_6_8"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_M270D",
                    name = "M270D",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/6qWHtHHs/WEAPON-M270D-L.webp"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_M270D", amount = 1, type = "weapon", name = "M270D"},
                        {id = "ammo-45", amount = 50, type = "item", name = "SMG Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                },
                {
                    id = "WEAPON_FOOLV2",
                    name = "WEAPON FOOLV2",
                    description = "Unieke Wapen",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/05h9X55J/dailyee-pack73.png"
                    },
                    type = "pack",
                    items = {
                        {id = "WEAPON_FOOLV2", amount = 1, type = "weapon", name = "FOOLV2"},
                        {id = "ammo-rifle", amount = 50, type = "item", name = "Rifle Ammo"},
                        {id = "ammo-rifle", amount = 0, type = "item", name = "Deze wapen mag niet afgepakt worden"},
                    }
                }
            }
        },
        geld = {
            title = "Geld",
            description = "Koop in-game geld met je coins.",
            icon = "https://gallery.yopriceville.com/downloadfullsize/send/6534",
            products = {
                {
                    id = "money",
                    name = "Money Bag 50 Mil",
                    description = "Tas met geld",
                    amount = 50000000,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/C1sg76Hw/d7bbe592-2951-4239-82ac-6cfcc582652d.png"
                    },
                    type = "item"
                },
                {
                    id = "money",
                    name = "Money Bag 30 Mil",
                    description = "Tas met geld",
                    amount = 30000000,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/Cx5fHrdj/46d4e5bf-6d19-487b-88b9-2b3fac0e2d43.png"
                    },
                    type = "item"
                },
                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 20000000,
                    price = 20,
                    images = {
                        "https://i.postimg.cc/qvmSJ64y/4b32eb52-144c-4640-9108-0706ef1beb78.png"
                    },
                    type = "item"
                },
                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 5000000,
                    price = 8,
                    images = {
                        "https://i.postimg.cc/02hKLcJ7/b4884447-c7a5-4ecb-a600-dcb694b4620f.png"
                    },
                    type = "item"
                },
                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 2500000,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/4NjwBvfb/99674a9a-d703-4e2b-9918-22046afa7891.png"
                    },
                    type = "item"
                },
                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 1000000,
                    price = 3,
                    images = {
                        "https://i.postimg.cc/gJwDP4KR/cac4d9a9-1b82-4186-9711-5f59875d941d.png"
                    },
                    type = "item"
                },

                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 500000,
                    price = 2,
                    images = {
                        "https://i.postimg.cc/V6BN5P4P/63141e02-df21-47e2-8f82-85711ee1dfed.png"
                    },
                    type = "item"
                },

                {
                    id = "money",
                    name = "Contant geld",
                    description = "Tas met geld",
                    amount = 200000,
                    price = 1,
                    images = {
                        "https://i.postimg.cc/FsfQBQSw/a0fa1c26-ba50-45ec-b283-d94315b13026.png"
                    },
                    type = "item"
                },
            }
        },
        ammo = {
            title = "Ammo",
            description = "Ammo packs.",
            icon = "https://i.postimg.cc/mkrvzjnV/28618b67-70cd-49c2-8676-ace74f4486a7.png",
            products = {
                {
                    id = "ammo-9",
                    name = "9mm Ammo",
                    description = "Genoeg ammo om stad ophol te zetten",
                    amount = 1000,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/7Zf9ddvJ/ammo-9.png"
                    },
                    type = "item",
                },
                {
                    id = "ammo-45",
                    name = "45 APC Ammo",
                    description = "Genoeg ammo om stad ophol te zetten",
                    amount = 1000,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/X7hdGvhV/ammo-45.png"
                    },
                    type = "item",
                },
                {
                    id = "ammo-shotgun",
                    name = "Shotgun Ammo",
                    description = "Genoeg ammo om stad ophol te zetten",
                    amount = 1000,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/9FvwXnRM/ammo-shotgun.png"
                    },
                    type = "item",
                },
                {
                    id = "ammo-rifle",
                    name = "Rifle Ammo",
                    description = "Genoeg ammo om stad ophol te zetten",
                    amount = 1000,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/sX61k6Cz/ammo-rifle.png"
                    },
                    type = "item",
                },
                {
                    id = "mixed-ammo",
                    name = "Mixed Ammo",
                    description = "Genoeg ammo om stad ophol te zetten",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/7Zf9ddvJ/ammo-9.png",
                        "https://i.postimg.cc/X7hdGvhV/ammo-45.png",
                        "https://i.postimg.cc/9FvwXnRM/ammo-shotgun.png",
                        "https://i.postimg.cc/sX61k6Cz/ammo-rifle.png"
                    },
                    type = "pack",
                    items = {
                        {id = "ammo-9", amount = 1000, type = "item", name = "1000x 9mm Ammo"},
                        {id = "ammo-45", amount = 1000, type = "item", name = "1000x 45 APC Ammo"},
                        {id = "ammo-shotgun", amount = 1000, type = "item", name = "1000x Shotgun Ammo"},
                        {id = "ammo-rifle", amount = 1000, type = "item", name = "1000x Rifle Ammo"},
                    }
                }
            }
        },
        LimiedEdition = {
            title = "Limited Edition",
            description = "Hieronder vind je alle limited edition voertuigen die je kan kopen.",
            icon = "https://i.postimg.cc/mrFtvN2s/Blue-star-icon-stylized.png",
            products = {
                -- {
                --     id = "a19express",
                --     name = "Kerst Trein 8 Persoons NIEUW",
                --     description = "Let op: Bij het testritten krijgt u enkel de voorkant. Dit voertuig gekocht? Automatisch wordt de achterkant toegevoegd in je garage.",
                --     amount = 1,
                --     price = 15,
                --     images = {
                --         "https://i.postimg.cc/FRdkYWSY/c693173e382841e302fe98f7d30d3acb799a9586.png",
                --         "https://i.postimg.cc/yYz3NT8R/9dc7d13d441caa28441444e703ce608fccc9bb7e.png",
                --         "https://i.postimg.cc/y81JmY9x/5c8267dd571bc27097c00075ae24d8b224059be3.png",
                --         "https://i.postimg.cc/Dzm8NjBP/9702e6a8ce04ba5fbf030f68dceb951d1ad4caf0.png",
                --         "https://i.postimg.cc/pXYCVrRP/0e7df01d2b5164f2eb93d32cadbbdfd7e76d4957.png",
                --         "https://i.postimg.cc/6qxqy9wY/2cd93aa939e4e1122c1c63f21e7b886addc43484.png",
                --     },
                --     type = "car"                  
                -- },
                {
                    id = "tmans",
                    name = "Vapid Outlaw X",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 50,
                    images = {
                        "https://i.postimg.cc/26k3LXT0/f14bb38555aa84b49c83f4464716331a1d3de750.png",
                        "https://i.postimg.cc/v8SDDhnB/5c2b4ebc795c14a7cfb4f379eb01ef9405a76e6c.png",
                        "https://i.postimg.cc/T1yZ8vvr/16b999d4a6413eef4545c7799c9215ab704fc70a.png",
                        "https://i.postimg.cc/wjYnrrfs/5c70c80969b5b551d711963e98c686c2b39daae0.png",
                        "https://i.postimg.cc/Tw1smv1T/b9d390bce7bf5a3b1e8c64048504ac5208409860.png",
                        "https://i.postimg.cc/c1pssX9z/ea29b733c7561fd66f6fe2a81e98849c5668e49e.png",
                    },
                    type = "car"                  
                },
                {
                    id = "mansdubc",
                    name = "Vapid Outlaw X",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 50,
                    images = {
                        "https://i.postimg.cc/3xfPjnbW/dd8d17eb302c670b070689a78bae6e5bf99343be.png",
                        "https://i.postimg.cc/Vv47fkxm/f5d3c4b533e02726ec777be2244bc0de3d9b9c32.png",
                        "https://i.postimg.cc/ZKK7f6dQ/cfc486b0582aaf8cc326280e65babb8063b8f9ba.png",
                        "https://i.postimg.cc/Gh7M69Px/b7a3d94af98bbb96a99e269d3b1afa1060c52972.png",
                        "https://i.postimg.cc/wjnwTPGt/b24693927be5f1d9b958e908c6faed4239caa0a3.png",
                    },
                    type = "car"                  
                },
                {
                    id = "thraxven",
                    name = "Truffade 1071 KM/U | Snelste Auto Ingame!",
                    description = "Dit is de snelste donatie auto ingame! Plakt extreem goed op de weg, perfect in bochten! Dit voertuig is ideaal voor achtervolgingen of shoutouts ✨",
                    amount = 1,
                    price = 95,
                    images = {
                        "https://i.postimg.cc/5tynr9Cw/f6f5e6320cc92538f91cae64083bd4a06469ca27.png",
                        "https://i.postimg.cc/cH8TsDTq/27935cdff2b810d2cd4104eedcf6689840d7fa58.png",
                        "https://i.postimg.cc/yx4jWFr3/cf7e74ec2f3f9c8c3e3e2d925a566602babdae51.png",
                        "https://i.postimg.cc/kGQcSB09/7b7c589323667a5c80dd8cfcb14d220d0aff00cc.png",
                    },
                    type = "car"                  
                },
                {
                    id = "cavax",
                    name = "Snelste optrekkende 5 persoons auto NIEUW! ",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 45,
                    images = {
                        "https://i.postimg.cc/4304G9v6/4cfb4d6b042a27cf9a2889fd7d1ad598046ab6cc.png",
                        "https://i.postimg.cc/wM86yYG6/4ede35936858aeac6793ec71eeb9800324a29d5d.png",
                        "https://i.postimg.cc/28xz6JFj/77f70903db68e394c700343e5b3df84a6f20a241.png",
                        "https://i.postimg.cc/tgsyBg0T/961fb8cf5c406bf644fbb3967c8b2a78b6e6c24d.png",
                        "https://i.postimg.cc/RhLzW6tk/bf56975eda04cc165af42d733f7499b688c78a29.png",
                        "https://i.postimg.cc/JznWhhhC/ceadd39e26d3eaa2e58cc06c240b74aea3ce5663.png",
                    },
                    type = "car"                  
                },
                {
                    id = "tailgatersr",
                    name = "795 KM/U Obey Tailgater SR ",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/FsZbLcXn/8e10acd94b101455ca95a1577dc9f79b44a42cd2.png",
                        "https://i.postimg.cc/5tH8TRYS/f17f690fbb2c00e64ab47c5eda80dfe2826b85a8.png",
                        "https://i.postimg.cc/Lsrjp3j5/5887d0010f67caa199defa71ae2213d7ec8eb95a.png",
                        "https://i.postimg.cc/J08Jy7Tq/a3582a4d782b185ced55beaa5e3aa217bc741620.png",
                    },
                    type = "car"                  
                },
                {
                    id = "a19express",
                    name = "Kerst Trein 8 Persoons NIEUW",
                    description = "Let op: Bij het testritten krijgt u enkel de voorkant. Dit voertuig gekocht? Automatisch wordt de achterkant toegevoegd in je garage.",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/FRdkYWSY/c693173e382841e302fe98f7d30d3acb799a9586.png",
                        "https://i.postimg.cc/yYz3NT8R/9dc7d13d441caa28441444e703ce608fccc9bb7e.png",
                        "https://i.postimg.cc/y81JmY9x/5c8267dd571bc27097c00075ae24d8b224059be3.png",
                        "https://i.postimg.cc/Dzm8NjBP/9702e6a8ce04ba5fbf030f68dceb951d1ad4caf0.png",
                        "https://i.postimg.cc/pXYCVrRP/0e7df01d2b5164f2eb93d32cadbbdfd7e76d4957.png",
                        "https://i.postimg.cc/6qxqy9wY/2cd93aa939e4e1122c1c63f21e7b886addc43484.png",
                    },
                    type = "pack",
                    items = {
                        {id = "a19express", amount = 1, type = "car", name = "Voorkant van de trein"},
                        {id = 'a19carriage', amount = 1, type = "car", name = "Achterkant van de trein"}
                    },
                },
                {
                    id = "kerosenesr6",
                    name = "895 KM/U Sport Auto NIEUW",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 100,
                    images = {
                        "https://i.postimg.cc/Zqnqq7S8/bdacf8795d6701379bce86a79c98d8d217424bb6.png",
                        "https://i.postimg.cc/vmKZxrYq/f45ad976cef5fcd4a8b05611e73a0dc9acce29a2.png",
                        "https://i.postimg.cc/0QJ2Yzrr/6024745c5db581ed58e8923a3a28cf9a829acb5d.png",
                        "https://i.postimg.cc/NF6snZ1T/5e209555762b4abd22eb510ab086b60a2f1a858f.png",
                        "https://i.postimg.cc/8kMzsfqv/0322409e35d5150b9b68c024d42626abbf1b299a.png",
                        "https://i.postimg.cc/QxDx7x3k/ce5506834b95a12aaaa5b511a3a3a257eaae992f.png",
                    },
                    type = "car"                  
                },
                {
                    id = "sr3",
                    name = "870 KM/U Luxe Auto NIEUW",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 35,
                    images = {
                        "https://i.postimg.cc/y83vzwqP/9e5b019e70bdaef2bbb198965458e768a0dfca85.png",
                        "https://i.postimg.cc/cJQhvwLY/575d3de912767ad82077c180b375742f0ff26c0b.png",
                        "https://i.postimg.cc/qR4LyqtT/2fb419c41a7a0295bff33c1b669562ea0b2c3df1.png",
                        "https://i.postimg.cc/tJgNvct2/63deca2c9a905a2f833e765fb1207100b02f3e93.png",
                        "https://i.postimg.cc/05tfK8PW/40f099fc1c35151cbb50ae885d7628d522348de7.png",
                        "https://i.postimg.cc/HsR93BJt/6639f267be9a462b21d2733ecd426d60014e9061.png",
                    },
                    type = "car"                  
                },
              --  {
              --      id = "DRcF150x",
                --    name = "800 KM/U Crimineel Auto",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
                --    price = 40,
                --    images = {
                 --       "https://i.postimg.cc/FRcyF4zM/image.png",
                 --       "https://i.postimg.cc/kg4W68Bn/image33.png",
                  --      "https://i.postimg.cc/0QpSR0Hp/imag45.png",
                  --      "https://i.postimg.cc/xTsz2Cg5/image482.png",
                 --   },
                 --   type = "car"                  
             --   },
                {
                    id = "scr765LT",
                    name = "Bravado Striker",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 40,
                    images = {
                        "https://i.postimg.cc/fT1TjQ5W/7c37b701d7261fa7b7b7d1cce4d957ea316fcede.webp"
                    },
                    type = "car"                  
                },
             --   {
             --       id = "rolls6x6",
             --       name = "[SUPER BEAST] 6X6",
             --       description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
              --      amount = 1,
              --      price = 35,
              --      images = {
              --          "https://i.postimg.cc/MZbFm7DQ/78684c2bda39cd851892877930a82d4fe5d99f9f.webp"
              --      },
              --      type = "car"             
               -- },
               -- {
               --     id = "sou_23s63T",
                --    name = "Rocket X",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
                 --   price = 65,
                 --   images = {
                   --     "https://i.postimg.cc/yxvn4TQw/84d609e3e5c1b36869246d8f5175a83fa6364ab6.webp"
                  --  },
                  --  type = "car"                
              --  },
              --  {
              --      id = "q8prior6",
               --     name = "Zentrix 6X6",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
               --     price = 50,
               --     images = {
                --        "https://i.postimg.cc/xdMRTQpF/5a2f8a3b329c66e9529a8d39fb7867db41b818eb.webp"
               --     },
                --    type = "car"                  
              --  },
                {
                    id = "scrgtrv2",
                    name = "XS Dubbel Speed",
                    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                    amount = 1,
                    price = 30,
                    images = {
                        "https://i.postimg.cc/6q3nRxz9/78bfb97e11e040e6134575911acc7212fad828ad.webp"
                    },
                    type = "car"                  
                },
                -- {
                --     id = "25c8suv",
                --     name = "Envora Flash",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 35,
                --     images = {
                --         "https://i.postimg.cc/s24hNg0b/5f9be8b346b4345ad1a5cb98cbcf25f507e249cd.webp"
                --     },
                --     type = "car"                  
                -- },
            --    {
               --     id = "mrwheelchair",
               --     name = "Mexc Bodykit XXL",
              --      description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
              --      amount = 1,
              --      price = 25,
              --      images = {
              --          "https://i.postimg.cc/mrjPS6Pk/0f506e4cd83f08a0b2371dce5c2a9b8208977fb9.webp"
              --      },
              --      type = "car"                  
              --  },
--                {
                  --  id = "scrq7",
                   -- name = "Titanis Xtreme (NIEUW) SUPER SNEL",
                  --  description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                  --  amount = 1,
                  --  price = 20,
                  --  images = {
                  --      "https://i.postimg.cc/CMX43JNS/0db4bba6c4331a86609bebafd677318b6cd44c0c.webp"
                  --  },
                --    type = "car"                  
               -- },
              --  {
              --      id = "nov",
              --      name = "Vintari H1X",
               --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                 --   amount = 1,
                --    price = 30,
                --    images = {
                --        "https://i.postimg.cc/CMBGskVs/aa2a8202e5667f98b972fd37abe3987e5e88338a.webp"
                --    },
                --    type = "car"                  
             --   },
             --   {
                 --   id = "rsq3mnsry",
                 --   name = "S3 UNDERCOVER",
                 --   description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
                --    price = 25,
               --     images = {
                --        "https://i.postimg.cc/7ZV0ZNgZ/224bd7ec133d8e0234d9e3d06a1d8e40e51d1a6c.webp"
                --    },
               --     type = "car"                  
             --   },
              --  {
                  --  id = "RTGM8",
                --    name = "MXK 8 Speed",
                  --  description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                  --  amount = 1,
                  --  price = 40,
                  --  images = {
                  --      "https://i.postimg.cc/bw3Shwhq/6e261e5ed4cd24d725ac80b8a78a2a6509e25a40.webp"
                  --  },
                  --  type = "car"                  
             --   },
              --  {
              --      id = "DMx5m",
                --    name = "MX8 X5",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                 --   amount = 1,
                  --  price = 20,
                 --   images = {
                 --       "https://i.postimg.cc/4NX3xRwK/1a0ed521a04f7d1ae7729457c3a4f12ad5a32537.webp"
                  --  },
                  --  type = "car"                  
              --  },
             --   {
                   -- id = "mk8r",
                --    name = "MX8 R +",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                 --   amount = 1,
                 --   price = 30,
                 --   images = {
                   --     "https://i.postimg.cc/xdNf4fjB/859d28612e0ef7d72f9dab8ac7733de00935a139.webp"
                 --   },
                  --  type = "car"                  
             --   },
             --   {
              --      id = "rs666mini",
               --     name = "MXK 8 Speed",
               --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
               --     amount = 1,
               --     price = 15,
                  --  images = {
               --         "https://i.postimg.cc/KvcZyrv5/a1f4785f76b350c92311435c697d3657c26aed45.webp"
                --    },
                 --   type = "car"                  
              --  },
               -- {
               --     id = "rs666mini",
                 --   name = "Mini Beast 6",
                  --  description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                   -- amount = 1,
                    -- price = 15,
                   -- images = {
                --        "https://i.postimg.cc/85VSXL0W/9d0fb29b9df5c52f26088931d4fda2aeb8e3b4a0.webp"
                --    },
                --   type = "car"                  
                -- },
            --    {
            --        id = "gstramv1",
             --       name = "Beast Trucker",
             --       description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
             --       amount = 1,
               --     price = 15,
               --     images = {
                --        "https://i.postimg.cc/CKTXwSsZ/01a9467aa842ec48184aaf1238c53a8933fa5d71.webp"
               --     },
                --    type = "car"                  
              --  },
              --  {
               --     id = "rmodlego2",
               --     name = "Astrion",
               --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
                --    price = 20,
                --    images = {
              --          "https://i.postimg.cc/nVCyKRz6/c9fed9dd660488cfe33e0d1c4b86187eb117ad62.webp"
               --     },
              --      type = "car"                  
             --   },
            --    {
                --    id = "5ifty6x6T",
                --    name = "Performa 6X6 [BEAST]",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --    amount = 1,
                --    price = 15,
                --    images = {
                --        "https://i.postimg.cc/fLFggsyW/e4c2ffaa6cffbc0d0b859fe2233b7ac19e5682db.webp"
               --     },
              --      type = "car"                  
              --  },
             --   {
                  --  id = "DBg634x4byv",
                  --  name = "10 Persoons Super",
                  --  description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                  --  amount = 1,
                  --  price = 30,
                  --  images = {
                  --      "https://i.postimg.cc/LXrN3VQ6/628391e30d50fbba0e7b0617a44be265427e20c9.webp"
                 --   },
                --    type = "car"                  
              --  },
              --  {
                 --   id = "huracanpriorbeast",
                 --   name = "Furiano (Speciale Versie)",
                --    description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
               --     amount = 1,
               --     price = 25,
               --     images = {
               --         "https://i.postimg.cc/0QJCjwkY/874313f56dd605ae429f05b8771571a33d6e9470.webp"
               --     },
              --      type = "car"                  
             --   },
            --    {
               --     id = "jdap6x6g",
               --     name = "Mavora",
               --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
               --     amount = 1,
               --     price = 20,
               --     images = {
               --         "https://i.postimg.cc/FHsgcqFD/bd7178992bb57bf0a8ce99ea6a958e6dafd63b25.webp"
               --     },
               --     type = "car"                  
              --  },
              --  {
              --     id = "centuria",
               --     name = "Zentara XXL",
               --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
               --     amount = 1,
               --     price = 15,
               --     images = {
               --         "https://i.postimg.cc/QM7BWk77/421bd896f25344b4a774007e4f686386754112f1.webp"
               --     },
                --    type = "car"                  
            --    },
                -- {
                --     id = "ftb_ouxiv8",
                --     name = "[SUPER SNEL] ELEKTRISCHE MOTOR/FIETS",
                --     description = "Al onze voertuigen zijn speciaal geoptimaliseerd door onze developers en rijden enorm fijn en snel!",
                --     amount = 1,
                --     price = 20,
                --     images = {
                --         "https://i.postimg.cc/vmwYCR1Q/ad6df1277866fb1452d62032e17be9f49d10fcaf.webp"
                --     },
                --     type = "car"                  
                -- },
            }
        },
        -- drugsloodsen = {
        --     title = "Drugsloodsen",
        --     description = "Drugsloodsen.",
        --     icon = "https://cdn-icons-png.freepik.com/512/3774/3774880.png",
        --     products = {
        --         {
        --             id = "coke",
        --             name = "Coke Loods",
        --             description = "Stock coke loods (level 0)",
        --             amount = 1,
        --             price = 500,
        --             images = {
        --                 "https://gowarehouse.io/wp-content/uploads/2021/05/pharmaceutical-storage-2.1.png"
        --             },
        --             type = "drugsloods"
        --         }
        --     }
        -- },

        taken = {
            title = "Taken wegkopen",
            description = 'Hiermee koop je alle taken weg, je taakstraf wordt meteen verwijdert bij het aanschaffen!',
            icon = "https://i.postimg.cc/bNK04pWJ/image-removebg-preview.png",
            products = { 
                {
                    id = 'taken_wegkopen',
                    name = "Taken wegkopen",
                    description = 'Hiermee koop je alle taken weg, je taakstraf wordt meteen verwijdert bij het aanschaffen!',
                    amount = 1,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/cLwGCLNm/674543c0-bf50-4b43-acc6-773385b0f467.png",

                    },
                    type = "takenwegkopen"
                }
            }
        },
        wapenloodsen = {
            title = "Gangs",
            description = "Opzoek naar een gang binnen Amsterdam? Profiteer van de mooie prijzen en begin je eigen officiele gang!",
            icon = "https://i.postimg.cc/g0Q7zQ6t/3784182.png",
            products = {
                {
                    id = "1",
                    name = "Officiële Gang [MEGA]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 245,
                    images = {
                        "https://i.postimg.cc/FRPm2bL7/Schermafbeelding-2025-10-23-182931.png",
                        "https://i.postimg.cc/YCckKChw/Schermafbeelding-2025-10-23-183304.png",
                        "https://i.postimg.cc/25rDy9dk/Schermafbeelding-2025-10-23-183236.png",
                        "https://i.postimg.cc/WpCcg16L/Schermafbeelding-2025-10-23-183357.png",
                        "https://i.postimg.cc/cHCPtpvs/Schermafbeelding-2025-10-23-183216.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang [MANSION]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 150,
                    images = {
                        "https://i.postimg.cc/Wzqmw3Xk/Schermafbeelding-2025-10-12-204700.png",
                        "https://i.postimg.cc/pLZf9jdz/Schermafbeelding-2025-10-12-204912.png",
                        "https://i.postimg.cc/NMymPPkb/Schermafbeelding-2025-10-12-204825.png",
                        "https://i.postimg.cc/8zDdP4Nx/Schermafbeelding-2025-10-12-204856.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang [XXL MANSION]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 65,
                    images = {
                        "https://i.postimg.cc/pd5dNN3L/Schermafbeelding-2025-10-12-205253.png",
                        "https://i.postimg.cc/BQNbHBx4/Schermafbeelding-2025-10-12-205406.png",
                        "https://i.postimg.cc/DZVwnjK9/Schermafbeelding-2025-10-12-205337.png",
                        "https://i.postimg.cc/kGqMt2GK/Schermafbeelding-2025-10-12-205357.png",
                    },
                    type = "wapenloods"
                },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 21 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 70,
                --     images = {
                --         "https://i.postimg.cc/L5X77S0D/Schermafbeelding-2025-10-12-205516.png",
                --         "https://i.postimg.cc/G3Xnj7S6/Schermafbeelding-2025-10-12-205551.png",
                --         "https://i.postimg.cc/q7VP79z0/Schermafbeelding-2025-10-12-205528.png",
                --     },
                --     type = "wapenloods"
                -- },
                {
                    id = "1",
                    name = "Officiële Gang 45 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/wTfLWyKT/gangfoot1.png",
                        "https://i.postimg.cc/xC2zkLHY/gangfoot2.png",
                        "https://i.postimg.cc/7hBGQcRq/gangfoot3.png",
                        "https://i.postimg.cc/L6bgtcfB/gangfoot4.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 46 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 125,
                    images = {
                        "https://i.postimg.cc/4Nqn7zkV/foto10.png",
                        "https://i.postimg.cc/MpBHyvzp/foto11.png",
                        "https://i.postimg.cc/yNzdnsNj/foto12.png",
                        "https://i.postimg.cc/MT9pWBm7/foto13.png",
                        "https://i.postimg.cc/gJz0Fs82/foto14.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 47 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 90,
                    images = {
                        "https://i.postimg.cc/7b88DPdQ/foto21.png",
                        "https://i.postimg.cc/MTLJPmDw/foto20.png",
                        "https://i.postimg.cc/v8pcDrdt/foto22.png",
                        "https://i.postimg.cc/c4w63vx4/foto23.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 48 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 85,
                    images = {
                        "https://i.postimg.cc/L8m4ZvQz/foto31.png",
                        "https://i.postimg.cc/FKBh8vrG/foto30.png",
                        "https://i.postimg.cc/Xqw3ryfM/foto32.png",
                        "https://i.postimg.cc/3JTYPnTf/foto33.png",
                        "https://i.postimg.cc/7YnwD0P0/foto34.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 48 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 100,
                    images = {
                        "https://i.postimg.cc/nLsysDxQ/foto40.png",
                        "https://i.postimg.cc/wMzZb4mF/foto41.png",
                        "https://i.postimg.cc/Dy2RrDFn/foto42.png",
                        "https://i.postimg.cc/xTthtRTB/foto43.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 49 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/RhvpT3kT/foto50.png",
                        "https://i.postimg.cc/7hXstHDT/foto51.png",
                        "https://i.postimg.cc/sDD0Qh9f/foto52.png",
                        "https://i.postimg.cc/0yzWZ1BL/foto53.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 50 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 105,
                    images = {
                        "https://i.postimg.cc/tghzmqN9/foto60.png",
                        "https://i.postimg.cc/VvH9bdmt/foto61.png",
                        "https://i.postimg.cc/qMzxHXxQ/foto62.png",
                        "https://i.postimg.cc/W4PGrRLn/foto64.png",
                    },
                    type = "wapenloods"
                },
                {
                    id = "1",
                    name = "Officiële Gang 50 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 75,
                    images = {
                        "https://i.postimg.cc/xTwMDrCL/foto70.png",
                        "https://i.postimg.cc/KYFTjnB9/foto71.png",
                        "https://i.postimg.cc/85zrBNyf/foto72.png",
                        "https://i.postimg.cc/76tJKdd5/foto73.png",
                    },
                    type = "wapenloods"
                },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 25 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 55,
                --     images = {
                --         "https://i.postimg.cc/Y2GWLVLL/98f7681e412f775556348c305a4136114ae3afab.webp",
                --         "https://i.postimg.cc/tJYSk5sj/Schermafbeelding-2025-10-12-205705.png",
                --         "https://i.postimg.cc/5yYgL2Rr/Schermafbeelding-2025-10-12-205726.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 14 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 60,
                --     images = {
                --         "https://i.postimg.cc/0Q33LFRr/Schermafbeelding-2025-10-12-205851.png",
                --         "https://i.postimg.cc/htBFDkJh/Schermafbeelding-2025-10-12-210034.png",
                --         "https://i.postimg.cc/5N8GRsPd/Schermafbeelding-2025-10-12-205906.png",
                --         "https://i.postimg.cc/0NXHwFNM/Schermafbeelding-2025-10-12-205928.png",
                --         "https://i.postimg.cc/FFLnYPXk/Schermafbeelding-2025-10-12-210001.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 19 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 45,
                --     images = {
                --         "https://i.postimg.cc/fW9VR91J/fbdd919ecdbac3b0684613f26b60c41fb79b3413.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 24 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 75,
                --     images = {
                --         "https://i.postimg.cc/nrbcD3Nz/5a37627c19d38a93ced00495bf6fb4ad8e5e8820.webp",
                --         "https://i.postimg.cc/nzQTQLgc/Schermafbeelding-2025-10-12-210205.png",
                --         "https://i.postimg.cc/zGXjF76M/Schermafbeelding-2025-10-12-210223.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang [XXL]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 85,
                --     images = {
                --         "https://i.postimg.cc/ZqXJGfbX/a2e214d5b8c2189b5a08dc61a5686c7a46351cb6.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang [LUXE HOTEL]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 125,
                --     images = {
                --         "https://i.postimg.cc/JnJcz2Hk/Schermafbeelding-2025-10-12-210311.png",
                --         "https://i.postimg.cc/J4K30J0Z/Schermafbeelding-2025-10-12-210352.png",
                --         "https://i.postimg.cc/SsWChYHG/Schermafbeelding-2025-10-12-210453.png",
                --         "https://i.postimg.cc/c4DY0SkK/Schermafbeelding-2025-10-12-210333.png",
                --     },
                --     type = "wapenloods"
                -- },
                {
                    id = "1",
                    name = "Officiële Gang [BEACH MANSION]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 90,
                    images = {
                        "https://i.postimg.cc/1RBVrSS4/Schermafbeelding-2025-10-12-210519.png",
                        "https://i.postimg.cc/TwRYKypj/Schermafbeelding-2025-10-12-210628.png",
                        "https://i.postimg.cc/SsqjcTtS/Schermafbeelding-2025-10-12-210600.png",
                        "https://i.postimg.cc/X7hJs7zS/Schermafbeelding-2025-10-12-210613.png",
                        "https://i.postimg.cc/Zqzqhsmj/Schermafbeelding-2025-10-12-210538.png",
                    },
                    type = "wapenloods"
                },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 11 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 55,
                --     images = {
                --         "https://i.postimg.cc/pX9V5MXK/Schermafbeelding-2025-10-12-211019.png",
                --         "https://i.postimg.cc/50NbxZRm/Schermafbeelding-2025-10-12-211118.png",
                --         "https://i.postimg.cc/x8XQmLYz/Schermafbeelding-2025-10-12-211054.png",
                --         "https://i.postimg.cc/ncQZcK3t/Schermafbeelding-2025-10-12-211032.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 20 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 60,
                --     images = {
                --         "https://i.postimg.cc/D04V0FdW/Schermafbeelding-2025-10-12-211205.png",
                --         "https://i.postimg.cc/66Fq0pSx/Schermafbeelding-2025-10-12-211258.png",
                --         "https://i.postimg.cc/RZB0kb4w/Schermafbeelding-2025-10-12-211353.png",
                --         "https://i.postimg.cc/G2H3FWxd/Schermafbeelding-2025-10-12-211222.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang [XL BEACH MANSION]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 40,
                --     images = {
                --         "https://i.postimg.cc/15xRFYgT/Schermafbeelding-2025-10-12-211727.png",
                --         "https://i.postimg.cc/kgqn16vh/Schermafbeelding-2025-10-12-211738.png",
                --         "https://i.postimg.cc/QMMjD2Pf/Schermafbeelding-2025-10-12-211850.png",
                --         "https://i.postimg.cc/wvCzh7Bh/Schermafbeelding-2025-10-12-211755.png",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang [ZWEMBAD XXL]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 90,
                --     images = {
                --         "https://i.postimg.cc/XJgDfJz5/7243d9007df7432845fd9417092d92fb106891a8.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang [LINKER SNELWEG]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 45,
                --     images = {
                --         "https://i.postimg.cc/fbnH1m4X/91992cc0b5df0cd4fbeaa9037f06cf890d408ddb.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 6 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 70,
                --     images = {
                --         "https://i.postimg.cc/XvkghPkX/c0476849d1404029937cf6c9fa46f1374df5e133.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 22 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 45,
                --     images = {
                --         "https://i.postimg.cc/pLNYdv0b/6f5a20f0ff8a5af430cf564ac0fc873dbefadc71.webp",
                --     },
                --     type = "wapenloods"
                -- },
                -- {
                --     id = "1",
                --     name = "Officiële Gang 18 [CUSTOM NAAM]",
                --     description = "👉 Bestel nu en start vandaag nog je gang!",
                --     amount = 1,
                --     price = 40,
                --     images = {
                --         "https://i.postimg.cc/wTdHMyZx/Schermafbeelding-2025-10-12-212017.png",
                --         "https://i.postimg.cc/1z412pnW/Schermafbeelding-2025-10-12-212031.png",
                --         "https://i.postimg.cc/cCRpwh2r/Schermafbeelding-2025-10-12-212048.png",
                --         "https://i.postimg.cc/L86cgzTJ/Schermafbeelding-2025-10-12-212105.png",
                --     },
                --     type = "wapenloods"
                -- },
                {
                    id = "1",
                    name = "Officiële Gang 15 [CUSTOM NAAM]",
                    description = "👉 Bestel nu en start vandaag nog je gang!",
                    amount = 1,
                    price = 60,
                    images = {
                        "https://i.postimg.cc/85NPP2t7/image.png",
                    },
                    type = "wapenloods"
                },
            }
        },
        drugsloodslevels = {
            title = "Drugsloods",
            description = "Updrade Jouw drugs loods.",
            icon = "https://cdn-icons-png.freepik.com/512/3774/3774880.png",
            products = {
                {
                    id = "1",
                    name = "Loods Upgrade naar Level 1",
                    description = "Loods naar keuze die jij beheerd upgraden naar level 1. Gekocht? Open een donatie-ticket",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://gowarehouse.io/wp-content/uploads/2021/05/pharmaceutical-storage-2.1.png"
                    },
                    type = "loodsen"
                },
                {
                    id = "2",
                    name = "Loods Upgrade naar Level 2",
                    description = "Loods naar keuze die jij beheerd upgraden naar level 2. Gekocht? Open een donatie-ticket",
                    amount = 2,
                    price = 25,
                    images = {
                        "https://gowarehouse.io/wp-content/uploads/2021/05/pharmaceutical-storage-2.1.png"
                    },
                    type = "loodsen"
                },
                {
                    id = "3",
                    name = "Loods Upgrade naar Level 3",
                    description = "Loods naar keuze die jij beheerd upgraden naar level 3. Gekocht? Open een donatie-ticket",
                    amount = 3,
                    price = 40,
                    images = {
                        "https://gowarehouse.io/wp-content/uploads/2021/05/pharmaceutical-storage-2.1.png"
                    },
                    type = "loodsen"
                }
            }
        },
        tunership = {
            title = "Pops & Bangs",
            description = "Opzoek naar pops & bangs onder jouw auto? Dit is de juiste categorie.",
            icon = "https://i.postimg.cc/RFdRYy4W/tunerchip1.png",
            products = {
                {
                    id = "tunerchip1",
                    name = "Level 1 Pops & Bangs",
                    description = "Level 1 Pops & Bangs onder jouw auto! Uitzetten? Command /pops",
                    amount = 1,
                    price = 5,
                    images = {
                        "https://i.postimg.cc/RFdRYy4W/tunerchip1.png"
                    },
                    type = "item",
                },
                {
                    id = "tunerchip2",
                    name = "Level 2 Pops & Bangs",
                    description = "Level 2 Pops & Bangs onder jouw auto! Uitzetten? Command /pops",
                    amount = 1,
                    price = 10,
                    images = {
                        "https://i.postimg.cc/sxBhJNXC/tunerchip2.png"
                    },
                    type = "item",
                },
                {
                    id = "tunerchip3",
                    name = "Level 3 Pops & Bangs",
                    description = "Level 3 Pops & Bangs onder jouw auto! Uitzetten? Command /pops",
                    amount = 1,
                    price = 15,
                    images = {
                        "https://i.postimg.cc/xj7Hdnxg/tunerchip3.png"
                    },
                    type = "item",
                }
            }
        },
        packs = {
        title = "Pakketten",
        description = "Hieronder vind je alle complete pakketten die je kan kopen met een donatiepakket.",
        icon = "https://i.postimg.cc/SskxXbmF/541415.png",
        products = {
            {
                id = "kerstt_pack",
                name = "✨ KERST PACKAGE ✨",
                description = "EXCLUSIEF KERST PAKKET 4 TOP AUTO'S ALLEEN BESCHIKBAAR TOT 31 DECEMBER!",
                price = 85,
                images = {
                    "https://i.postimg.cc/05BLTt0S/5a4b7d4d600207fe9a2f13116702de69e937b709.png",
                    "https://i.postimg.cc/0yghQb3t/fbaff083f593d077726c52734718c6e22f2eac56.png",
                    "https://i.postimg.cc/Zq4g8XJZ/48ffe4953fd109a61b01f9aec326cff0646f9254.png",
                    "https://i.postimg.cc/d06f4n08/2bf4825ec2ac1385ee27443c7f6eb64a0be74858.png",
                    "https://i.postimg.cc/TwH4Xwgn/05236630ae35e8d8cf6ed4229eedddb7dcf4f6ba.png",
                    "https://i.postimg.cc/2ys9VKH8/d6f4ed76a7b5276c020e742c1b3663e9dfefaf0f.png",
                },
                type = "pack",
                items = {
                    {id = "ildrrhinexmas", amount = 1, type = "car", name = "Kerst Auto 1 800 KM/U"},
                    {id = "semicerbxmas", amount = 1, type = "car", name = "Kerst Auto 2 815 KM/U"},
                    {id = "torosutexmas", amount = 1, type = "car", name = "Kerst Auto 3 825 KM/U"},
                    {id = "turiskyzxmas", amount = 1, type = "car", name = "Kerst Auto 4 840 KM/U"},
                    {id = "money", amount = 10000000, type = "item", name = "Contant geld"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"}
                },
            },
            {
                id = "startt_pack",
                name = "HERFST PACKAGE",
                description = "35 STUKS BESCHIKBAAR OP = OP!!",
                price = 70,
                images = {
                    "https://i.postimg.cc/xdFf1SdN/7b90e3c7-111e-4b92-bf70-3a90cf47fb65.png",
                    "https://i.postimg.cc/d3jgD8Bc/9d9f62cb4ca2255304a727ab28ec40386be0466b.png",
                    "https://i.postimg.cc/nV4ydJtw/9cc2995a381ac67045cad57b7bb9caf2b61eec22.png",
                    "https://i.postimg.cc/L6vrp358/ba91b6095d8b8dff5b12263ff5c4996b7a9252e4.png",
                    "https://i.postimg.cc/Tw8s9k7j/9dbc9dda6981e98ffa1ecf6c0bde45c4c41ed823.png",
                    "https://i.postimg.cc/brpBXZjm/c7c528b068b832e1b37531e3acbcbbf5e962148d-1.png",
                    "https://i.postimg.cc/SK9TJ6Sc/6958c3d9024188a10bc1d0efa80e39deb7f7e588-1.png",
                    "https://i.postimg.cc/26F0xCBb/7beb45baee2012ae6014e2d676eb802d452e065f-1.png",
                    "https://i.postimg.cc/J0pK9Kx8/c28181b3cc09be23728fc4bfb346f93291f618bb-1.png",
                    "https://i.postimg.cc/zXfxnZDK/9d0014aff49a50893e7baf27a84f4c58d1947f0f-1.png",
                },
                type = "pack",
                items = {
                    {id = "outlaw4d", amount = 1, type = "car", name = "Helix NIEUWE AUTO!!"},
                    {id = "clubrhyc", amount = 1, type = "car", name = "Orixa Volt"},
                    {id = "reblax", amount = 1, type = "car", name = "Rysa"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 10000000, type = "item", name = "Contant geld"}
                },
            },
            {
                id = "starter_pack",
                name = "MIDNIGHT HORROR",
                description = "45 STUKS BESCHIKBAAR OP = OP!!",
                price = 65,
                images = {
                    "https://i.postimg.cc/FRXGsrnw/dc18bdf5-eae4-4891-ae95-169ea06c4479.png",
                    "https://i.postimg.cc/MZbFm7DQ/78684c2bda39cd851892877930a82d4fe5d99f9f.webp",
                    "https://i.postimg.cc/yYXKqHvT/q8prior6.png",
                    "https://i.postimg.cc/zXBcXYk9/sou-23s63-T.webp",
                    "https://i.postimg.cc/YCmX0h2r/dubmono.png",
                    "https://i.postimg.cc/g2rCDzYs/kcjub.png",
                    "https://i.postimg.cc/s24hNg0b/5f9be8b346b4345ad1a5cb98cbcf25f507e249cd.webp",
                },
                type = "pack",
                items = {
                    {id = "q8prior6", amount = 1, type = "car", name = "Zentrix 6X6"},
                    {id = "rolls6x6", amount = 1, type = "car", name = "[SUPER BEAST] 6X6"},
                    {id = "sou_23s63T", amount = 1, type = "car", name = "ROCKET X (SNELSTE AUTO)"},
                    {id = "dubmono", amount = 1, type = "car", name = "Dominex EXTREME"},
                    {id = "kcjub", amount = 1, type = "car", name = "Overdrive ABSOLUTE"},
                    {id = "25c8suv", amount = 1, type = "car", name = "Envora Flash"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 10000000, type = "item", name = "Contant geld"}
                },
            },

            -- ↓ Tweede pakket
            {
                id = "vip_pack",
                name = "Outplayed Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 95,
                images = {
                    "https://i.postimg.cc/fTtfrzCM/c06d152edf44a9a1dcf55944c0732b76c51fb9ba-1.webp",
                    "https://i.postimg.cc/P5Mym6Kx/mrwheelchair.webp",
                    "https://i.postimg.cc/cCqfqYXJ/rsq3mnsry.webp",
                    "https://i.postimg.cc/zXBcXYk9/sou-23s63-T.webp",
                },
                type = "pack",
                items = {
                    {id = "mrwheelchair", amount = 1, type = "car", name = "Mexc Bodykit XXL"},
                    {id = "rsq8m", amount = 1, type = "car", name = "S3 UNDERCOVER"},
                    {id = "sou_23s63T", amount = 1, type = "car", name = "Rocket X"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },
            

            -- ↓ Derde pakket
            {
                id = "beast_pack",
                name = "Beast Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 90,
                images = {
                    "https://i.postimg.cc/B67WgTcD/8422d8c2f1923da92df8bfb0fd044a5d2ce25309.webp",
                    "https://i.postimg.cc/QxTLQWBx/6x6urus.webp",
                    "https://i.postimg.cc/L6tSd1mB/ikx3devel22.webp",
                    "https://i.postimg.cc/hG5W880G/pv-jeep.webp",
                },
                type = "pack",
                items = {
                    {id = "6X6", amount = 1, type = "car", name = "Mexc Bodykit XXL"},
                    {id = "ikx3devel22", amount = 1, type = "car", name = "Driver"},
                    {id = "pv_jeep", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "collecter_pack",
                name = "Collecter Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 85,
                images = {
                    "https://i.postimg.cc/Y96R2Mjt/a76c980f0b6c21efb891455fdb092bcbed037457.webp",
                    "https://i.postimg.cc/5NNg1cJb/DBhycgle.webp",
                    "https://i.postimg.cc/DZTQMH6Q/rmodlegoporsche.webp",
                    "https://i.postimg.cc/1RM0vWFx/mvisiongt.webp",
                },
                type = "pack",
                items = {
                    {id = "DBhycgle", amount = 1, type = "car", name = "XL Rocket"},
                    {id = "rmodlegoporsche", amount = 1, type = "car", name = "Exclusive Ton"},
                    {id = "mvisiongt", amount = 1, type = "car", name = "Vision Clean"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "absolute_pack",
                name = "Absolute Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 80,
                images = {
                    "https://i.postimg.cc/kGwk4xDB/e013e560b519895fc85781199dd5053db88994f9.webp",
                    "https://i.postimg.cc/yYQMCXw5/Rolls6x6.webp",
                    "https://i.postimg.cc/JnLg5Tkw/pv-sianr.webp",
                    "https://i.postimg.cc/59pG8SNy/bentaygast.webp",
                },
                type = "pack",
                items = {
                    {id = "rolls6x6", amount = 1, type = "car", name = "[SUPER BEAST] 6X6"},
                    {id = "pv_sianr", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "bentaygast", amount = 1, type = "car", name = "Zentara XXL"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "suikerfeest_pack",
                name = "Suikerfeest Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 80,
                images = {
                    "https://i.postimg.cc/yYLDqt1Q/d73d0393fa35555c6a3fb97a010bbb252aa6d5c0.webp",
                    "https://i.postimg.cc/DzLfzMTC/RTGM8.webp",
                    "https://i.postimg.cc/RVYvLBCX/DBg634x4byv.webp",
                    "https://i.postimg.cc/yN4B2yZn/tmax.webp",
                },
                type = "pack",
                items = {
                    {id = "RTGM8", amount = 1, type = "car", name = "MXK 8 Speed"},
                    {id = "DBg634x4byv", amount = 1, type = "car", name = "10 Persoons Auto"},
                    {id = "tmax", amount = 1, type = "car", name = "Motor"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "legendary_pack",
                name = "Legendary Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 75,
                images = {
                    "https://i.postimg.cc/c4fNw8jD/ac38826d8a19017cc606b644ec0b10d3878d4717.webp",
                    "https://i.postimg.cc/cJkq07gW/jdap6x6g-1.webp",
                    "https://i.postimg.cc/SQM0bMmd/centuria-1.webp",
                },
                type = "pack",
                items = {
                    {id = "centuria", amount = 1, type = "car", name = "[SUPER BEAST] 6X6"},
                    {id = "jdap6x6g", amount = 1, type = "car", name = "Zentara XXL"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "silver_pack",
                name = "Silver 3 Year Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 80,
                images = {
                    "https://i.postimg.cc/T1GJsFd5/3dcbfb6eab602ad8fb44fa0f5edaa7496203bd90.webp",
                    "https://i.postimg.cc/zXBcXYk9/sou-23s63-T.webp",
                    "https://i.postimg.cc/zfgwG83Z/audiq7.webp",
                    "https://i.postimg.cc/XqV9L5LY/mk8r.webp",
                },
                type = "pack",
                items = {
                    {id = "DBgt63beast", amount = 1, type = "car", name = "Rocket X"},
                    {id = "audiq7", amount = 1, type = "car", name = "Xalor"},
                    {id = "mk8r", amount = 1, type = "car", name = "MX8 R +"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "colonel_pack",
                name = "Colonel Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 70,
                images = {
                    "https://i.postimg.cc/q7xRL555/f9e9fe9da9b260392ea2aa9261e5aca53560dadd.webp",
                    "https://i.postimg.cc/7hdYh85Z/gstramv1.webp",
                    "https://i.postimg.cc/fR4Rhs4p/RRazirrisa.webp",
                },
                type = "pack",
                items = {
                    {id = "gstramv1", amount = 1, type = "car", name = "Xalor"},
                    {id = "RRazirrisa", amount = 1, type = "car", name = "Super Auto"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "silver1year_pack",
                name = "Silver 1 Year Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 68,
                images = {
                    "https://i.postimg.cc/9Qp0PkS8/silver1yearpackage-1.webp",
                    "https://i.postimg.cc/G3ypgtVv/abhawk-1.webp",
                    "https://i.postimg.cc/sgwfGhQc/DMx5m-1.webp",
                    "https://i.postimg.cc/59pG8SNy/bentaygast.webp",
                },
                type = "pack",
                items = {
                    {id = "abhawk", amount = 1, type = "car", name = "Extreme Auto"},
                    {id = "DMx5m", amount = 1, type = "car", name = "MX8 X5"},
                    {id = "bentaygast", amount = 1, type = "car", name = "Zentara XXL"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "admirar_pack",
                name = "Admirar Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 68,
                images = {
                    "https://i.postimg.cc/5NKkH99q/32b67e5cd33d73c88f8d52904ecf44936acdf218.webp",
                    "https://i.postimg.cc/bNrmjX0H/rmodlego2.webp",
                    "https://i.postimg.cc/SspVbwZj/biome.webp",
                },
                type = "pack",
                items = {
                    {id = "rmodlego2", amount = 1, type = "car", name = "Astrion"},
                    {id = "rrazirrisa", amount = 1, type = "car", name = "Rrazirrisa"},
                    {id = "biome", amount = 1, type = "car", name = "Super Voertuig"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "bronze_pack",
                name = "Bronze Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 65,
                images = {
                    "https://i.postimg.cc/VvV2nXQD/c4448037e4ba96c42f98c3216d1e87c853a4df7e.webp",
                    "https://i.postimg.cc/bN4Kv0Rx/5ifty6x6-T-1.webp",
                    "https://i.postimg.cc/BZB74nft/rs666mini.webp",
                    "https://i.postimg.cc/yN4B2yZn/tmax.webp",
                },
                type = "pack",
                items = {
                    {id = "5ifty6x6T", amount = 1, type = "car", name = "Performa 6X6 [BEAST]"},
                    {id = "rs666mini", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "tmax", amount = 1, type = "car", name = "Super Motor"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "prime_pack",
                name = "Prime Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 65,
                images = {
                    "https://i.postimg.cc/zDHmYPCB/2982b8f1fb5f8c3316e0baa43046743cbcc581f6.webp",
                    "https://i.postimg.cc/DzLfzMTC/RTGM8.webp",
                    "https://i.postimg.cc/SsXPqJzM/huracanpriorbeast.webp",
                    "https://i.postimg.cc/P5Mym6Kx/mrwheelchair.webp",
                },
                type = "pack",
                items = {
                    {id = "RTGM8", amount = 1, type = "car", name = "MXK 8 Speed"},
                    {id = "huracanpriorbeast", amount = 1, type = "car", name = "Furiano (Speciale Versie)"},
                    {id = "mrwheelchair", amount = 1, type = "car", name = "Mexc Bodykit XXL"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "og_pack",
                name = "OG Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 60,
                images = {
                    "https://i.postimg.cc/V6BCJFMk/8c28856cc628c10c69186645ded28e92f28bd6d1.webp",
                    "https://i.postimg.cc/RVYvLBCX/DBg634x4byv.webp",
                    "https://i.postimg.cc/bJ8Gf2MZ/rmodlegosenna-1.webp",
                    "https://i.postimg.cc/m2hP44dZ/scrq7.webp",
                },
                type = "pack",
                items = {
                    {id = "DBg634x4byv", amount = 1, type = "car", name = "10 Persoons Super"},
                    {id = "rmodlegosenna", amount = 1, type = "car", name = "Astrion"},
                    {id = "scrq7", amount = 1, type = "car", name = "Titanis Xtreme (NIEUW) SUPER SNEL"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "king_pack",
                name = "King Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 60,
                images = {
                    "https://i.postimg.cc/FR8HsdC5/5826d56f2f5898acd91021f5b7a4f91de253c18f.webp",
                    "https://i.postimg.cc/4xsNdTPW/rmodlego1.webp",
                    "https://i.postimg.cc/JnLg5Tkw/pv-sianr.webp",
                    "https://i.postimg.cc/wjwHjR71/rmodlego3.webp",
                },
                type = "pack",
                items = {
                    {id = "rmodlego1", amount = 1, type = "car", name = "Vintari H1X"},
                    {id = "pv_sianr", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "rmodlego3", amount = 1, type = "car", name = "Schattige Super Auto"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "diamond_pack",
                name = "Diamond Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 55,
                images = {
                    "https://i.postimg.cc/T1tQDxmR/bf13cfd34f43b317eb0d07dd859d063a42ac2a0c-1.webp",
                    "https://i.postimg.cc/7hdYh85Z/gstramv1.webp",
                    "https://i.postimg.cc/501mKySb/DBpbbmwm3.webp",
                },
                type = "pack",
                items = {
                    {id = "gstramv1", amount = 1, type = "car", name = "Beast Trucker"},
                    {id = "DBpbbmwm3", amount = 1, type = "car", name = "Blue Monster Auto"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "luitenand_pack",
                name = "Luitenand Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 50,
                images = {
                    "https://i.postimg.cc/v8xW7Wst/luitenandpackage.webp",
                    "https://i.postimg.cc/yYQMCXw5/Rolls6x6.webp",
                    "https://i.postimg.cc/hG5W880G/pv-jeep.webp",
                },
                type = "pack",
                items = {
                    {id = "Rolls6x6", amount = 1, type = "car", name = "[SUPER BEAST] 6X6"},
                    {id = "pv_jeep", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "captain_pack",
                name = "Captain Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 45,
                images = {
                    "https://i.postimg.cc/vHMc19Ht/6884af646357cb0cac3d1098990136f8db739870.webp",
                    "https://i.postimg.cc/JnLg5Tkw/pv-sianr.webp",
                    "https://i.postimg.cc/XqV9L5LY/mk8r.webp",
                },
                type = "pack",
                items = {
                    {id = "pv_sianr", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "mk8r", amount = 1, type = "car", name = "MX8 R +"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "20k_pack",
                name = "20K Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 40,
                images = {
                    "https://i.postimg.cc/x8jVQ0nT/f3e6b8999f2996d8b420f47e08d8c34310f755f9.webp",
                    "https://i.postimg.cc/sgwfGhQc/DMx5m-1.webp",
                    "https://i.postimg.cc/zfgwG83Z/audiq7.webp",
                },
                type = "pack",
                items = {
                    {id = "DMx5m", amount = 1, type = "car", name = "[SUPER BEAST] 6X6"},
                    {id = "audiq7", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },

            {
                id = "offer_pack",
                name = "Offer Package",
                description = "Complete pakket met allerlei speciale producten!",
                price = 35,
                images = {
                    "https://i.postimg.cc/SsDtWcbC/ac984f478d5a6c12f1bbc64cfe852c098b6d5179.webp",
                    "https://i.postimg.cc/JnLg5Tkw/pv-sianr.webp",
                    "https://i.postimg.cc/BZB74nft/rs666mini.webp",
                },
                type = "pack",
                items = {
                    {id = "pv_sianr", amount = 1, type = "car", name = "Mini Beast"},
                    {id = "rs666mini", amount = 1, type = "car", name = "Super Beast Mini"},
                    {id = "weapon_ak47", amount = 1, type = "weapon", name = "AK-47"},
                    {id = "ammo-rifle", amount = 200, type = "item", name = "Rifle Ammo"},
                    {id = "money", amount = 1000000, type = "item", name = "Contant geld"}
                },
            },
        },
        crates = {
            title = "Crates",
            description = "Open crates voor willekeurige beloningen!",
            icon = "https://openaparty.com/open-a-party-shop/images/SonicLootBox%20copy.png",
            products = {
                {
                    id = "basic_crate",
                    name = "Basic Crate",
                    description = "Een basis crate met verschillende beloningen",
                    price = 20,
                    images = {
                        "https://openaparty.com/open-a-party-shop/images/SonicLootBox%20copy.png"
                    },
                    type = "crate",
                    rewards = {
                        { id = "money", name = "Contant geld", amount = 500000, probability = 40, type = "money" },
                        { id = "ammo-9", name = "9mm Ammo", amount = 50, probability = 30, type = "ammo" },
                        { id = "weapon_ump45", name = "UMP-45", amount = 1, probability = 20, type = "weapon" },
                        { id = "adder", name = "Adder", amount = 1, probability = 10, type = "car" }
                    }
                },
                {
                    id = "premium_crate",
                    name = "Premium Crate",
                    description = "Een premium crate met betere beloningen",
                    price = 100,
                    images = {
                        "https://openaparty.com/open-a-party-shop/images/SonicLootBox%20copy.png"
                    },
                    type = "crate",
                    rewards = {
                        { id = "money_medium", name = "Contant geld", amount = 250000, probability = 35, type = "money" },
                        { id = "ammo_medium", name = "9mm Ammo", amount = 100, probability = 25, type = "ammo" },
                        { id = "weapon_rifle", name = "AK-47", amount = 1, probability = 25, type = "weapon" },
                        { id = "car_premium", name = "Premium Car", amount = 1, probability = 15, type = "car" }
                    }
                },
                {
                    id = "legendary_crate",
                    name = "Legendary Crate",
                    description = "Een legendarische crate met de beste beloningen",
                    price = 200,
                    images = {
                        "https://openaparty.com/open-a-party-shop/images/SonicLootBox%20copy.png"
                    },
                    type = "crate",
                    rewards = {
                        { id = "money_large", name = "Contant geld", amount = 1000000, probability = 30, type = "money" },
                        { id = "helicopter", name = "Super Volito", amount = 1, probability = 20, type = "helicopter" },
                        { id = "car_legendary", name = "Porsche GT3RS", amount = 1, probability = 25, type = "car" },
                        { id = "drugsloods", name = "Coke Loods", amount = 1, probability = 15, type = "drugsloods" },
                        { id = "wapenloods", name = "Wapenloods 7 dagen", amount = 1, probability = 10, type = "wapenloods" }
                    }
                }
            },
            }
        },
    }
}

-- Config.DiscountCodes = {
--     ["WELCOME10"] = {
--         percentage = 10,
--         description = "10% korting voor nieuwe spelers"
--     },
--     ["SAVE20"] = {
--         percentage = 20,
--         description = "20% korting op je bestelling"
--     },
--     ["MEGA50"] = {
--         percentage = 50,
--         description = "50% MEGA korting!"
--     }
-- }

---@param player [PLAYER ID]
---@param title [Title of the notify]
---@param description [Description of the notify]
---@param icon [Notify Icon]
function Notify(player, title, description, icon)
   TriggerClientEvent('ox_lib:notify', player, {
        title = title,
        description = description,
        icon = icon,
        duration = 5000,
   })
end

---@param player [PLAYER ID]
---@param type [Product Type]
---@param productname [Product ID] 
---@param amount [Product Amount]
function GiveProduct(player, type, productname, amount)
    print(player, productname, amount)
    if type == "weapon" or type == "item" then 
        exports.ox_inventory:AddItem(player, productname, amount) 
        return true

    elseif type == "car" then 
        giveVehicle(player, productname, 'car')
        return true

    elseif type == "killmessage" then
        exports['ocean_killmessages']:givePlayerAccess(player, productname)
        return true
    
    elseif type == "loods" then
        exports['vx_loodsen']:createLoods(player, 'coke', amount)

    elseif type == "vip" then
        exports['amrp_vipmsg']:addVipPlayer(player, productname)
        return true

    elseif type == 'firework' then
        exports['ox_inventory']:AddItem(player, productname, 1)
        return true
        
    elseif type == "air" then 
        giveVehicle(player, productname, 'air')
        return true

    elseif type == "takenwegkopen" then
        exports['vx_comserve']:removeCommunityService(player)
        return true

    elseif type == "boat" then 
        giveVehicle(player, productname, 'boat')
        return true

    elseif type == "drugsloods" then 
        local xPlayer = ESX.GetPlayerFromId(player)
        local coords = xPlayer.getCoords(true)
        local radius = 20.0
        if exports["matrix_drugsloods"]:isLoodsNearby(coords, radius) then 
            TriggerClientEvent('ox_lib:notify', player, {
                title = 'Er is al een loods in de buurt, probeer het ergens anders',
                type = 'error'
            })
            return false 
        end

        exports["matrix_drugsloods"]:createLoods(xPlayer.identifier, 0, 'Met Coins Gekocht', productname, coords)
        return true

    elseif type == "drugsloodslevel" then 
        local xPlayer = ESX.GetPlayerFromId(player)

        local loods = exports["matrix_drugsloods"]:chooseFromOwnedLoodsen(xPlayer.identifier)

        if not loods then 
            TriggerClientEvent('ox_lib:notify', player, {
                title = 'Je hebt geen loods op jouw naam!',
                type = 'error'
            })
            return false
        end

        exports["matrix_drugsloods"]:upgradeLoods(loods, productname)
        return true

    elseif type == "wapenloods" then 
        local xPlayer = ESX.GetPlayerFromId(player)

        exports["matrix_wapenloods"]:makeLoods(player, productname)
        return true


    elseif type == "wapenloodslevel" then 
        local xPlayer = ESX.GetPlayerFromId(player)

        local loods = exports["matrix_wapenloods"]:chooseFromOwnedWapenLoodsen(xPlayer.identifier)

        if not loods then 
            TriggerClientEvent('ox_lib:notify', player, {
                title = 'Je hebt geen loods op jouw naam!',
                type = 'error'
            })
            return false
        end

        exports["matrix_wapenloods"]:upgradeWapenLoods(loods, productname)
        return true

    end

    return false 
end