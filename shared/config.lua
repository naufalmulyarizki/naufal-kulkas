return {
    Webhooks = {
        -- Contoh
        -- ['job'] = { 
        --     ['namestashkulkas'] = ""
        -- },

        ['restaurant'] = {
            ['kulkasrestaurant1'] = ""
        },
    },

    Job = { 
        -- ['restaurant'] = {
        --     [1] = {
        --         name = 'kulkasrestaurant1', -- name stash kulkas
        --         coords = vec3(-627.5052, 238.9928, 81.8881), -- coords stash kulkas
        --         label = 'Restaurant Freezer 1', -- label stash kulkas
        --         weight = 1000000, -- maksimum berat kulkas
        --         slots = 100, -- maksimum slot kulkas
        --         deposit = 0, -- grade yang bisa deposit
        --         withdraw = 0, -- grade yang bisa withdraw
        --         access = 0, -- grade yang bisa buka kulkas
        --         allowedItems = { -- hanya item di daftar ini yang boleh dideposit ke stash ini
        --             -- contoh: 'bread', 'water', 'weapon_pistol'
        --             'water',
        --         },
        --     },
        -- },

        ['restaurant'] = {
            [1] = {
                name = 'kulkasrestaurant1',
                coords = vec3(-627.5052, 238.9928, 81.8881),
                label = 'Restaurant Freezer 1',
                weight = 1000000,
                slots = 100,
                deposit = 0,
                withdraw = 0,
                access = 0,
                allowedItems = { -- hanya item di daftar ini yang boleh dideposit ke stash ini
                    -- contoh: 'bread', 'water', 'weapon_pistol'
                    'water',
                },
            },
        },
    }
}