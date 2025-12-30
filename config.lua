Config = {
    Framework = "newesx", -- esx or newesx or qb or newqb or standalone
    SQLScript = "oxmysql", -- SQL Script to create the table
    SkinScript = "skinchanger", -- qb-clothes or esx_skin or skinchanger
    _3DTextZoffset = 1.5, -- Z offset for 3D Text
    NoImage = "https://cdn.discordapp.com/attachments/736562375062192199/995301291976831026/noimage.png", -- Image to display when no image is found
    PicturePlatform = "steam", -- steam or discord
    SteamAPIKey = GetConvar("steam_webApiKey", ""), -- Steam API Key
    InputType = "keyboard",
    OpenKey = "F10", -- or false
    OpenCommand = "leaderboard",
    Peds = {
        ["kills"] = {
            enable = true,
            platformColor = "blue", -- orange, blue, green, red
            platformCoords = {
                coords = vector3(-198.8461, -1684.9210, 894.8254), 
                heading = 182.3716
            },
            pedCoords = {
                [1] = vector4(-198.7996, -1684.9257, 896.6301 - 0.98, 357.9658), 
                [2] = vector4(-197.2925, -1684.9568, 896.5220 - 0.98, 1.9435),
                [3] = vector4(-200.3917, -1684.9198, 896.3802 - 0.98, 358.0699) 
            }
        },
        ["deaths"] = {
            enable = false,
            platformColor = "red", -- orange, blue, green, red
            platformCoords = {
                coords = vector3(316.68, -207.504, 54.086),
                heading = 248.0
            },
            pedCoords = {
                [1] = vector4(0,0,0,0),
                [2] = vector4(0,0,0,0),
                [3] = vector4(0,0,0,0)
            }
        },
    },
    WeaponLabels = {
        ["none"] = "None",
        ["weapon_combatmg"] = "Combat MG",
        ["weapon_carbinerifle"] = "Carbine Rifle",
        ["weapon_assaultrifle"] = "Assault Rifle",
        ["weapon_pumpshotgun"] = "Pump Shotgun",
        ["weapon_sniperrifle"] = "Sniper Rifle",
        ["weapon_heavysniper"] = "Heavy Sniper",
        ["weapon_grenadelauncher"] = "Grenade Launcher",
        ["weapon_rpg"] = "RPG",
        ["weapon_minigun"] = "Minigun",
        ["weapon_grenade"] = "Grenade",
        ["weapon_stickybomb"] = "Sticky Bomb",
        ["weapon_smokegrenade"] = "Smoke Grenade",
        ["weapon_molotov"] = "Molotov",
        ["weapon_fireextinguisher"] = "Fire Extinguisher",
        ["weapon_petrolcan"] = "Petrol Can",
        ["weapon_ball"] = "Ball",
        ["weapon_snspistol"] = "SNS Pistol",
        ["weapon_pistol"] = "Pistol",
        ["weapon_pistol50"] = "Pistol .50",
        ["weapon_heavypistol"] = "Heavy Pistol",
        ["weapon_vintagepistol"] = "Vintage Pistol",
        ["weapon_microsmg"] = "Micro SMG",
        ["weapon_smg"] = "SMG",
        ["weapon_assaultsmg"] = "Assault SMG",
        ["weapon_combatpdw"] = "Combat PDW",
        ["weapon_machinepistol"] = "Machine Pistol",
        ["weapon_combatpistol"] = "Combat Pistol",
        ["weapon_marksmanpistol"] = "Marksman Pistol",
        ["weapon_revolver"] = "Revolver",
        ["weapon_appistol"] = "AP Pistol",
        ["weapon_pistol_mk2"] = "Pistol Mk2",
        ["weapon_smg_mk2"] = "SMG Mk2",
        ["weapon_combatmg_mk2"] = "Combat MG Mk2",
        ["weapon_assaultrifle_mk2"] = "Assault Rifle Mk2",
        ["weapon_carbinerifle_mk2"] = "Carbine Rifle Mk2",
        ["weapon_heavyshotgun"] = "Heavy Shotgun",
        ["weapon_bullpupshotgun"] = "Bullpup Shotgun",
        ["weapon_pumpshotgun_mk2"] = "Pump Shotgun Mk2",
    },
    WeaponHash = {
        [GetHashKey("weapon_pistol")] = "weapon_pistol",
        [GetHashKey("weapon_combatpistol")] = "weapon_combatpistol",
        [GetHashKey("weapon_appistol")] = "weapon_appistol",
    }
}