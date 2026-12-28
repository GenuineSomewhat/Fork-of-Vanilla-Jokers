SMODS.Atlas {
    key = "vj_plasmaball",
    path = "vj_placeholder.png",
    px = 71,
    py = 95
}

SMODS.Joker {
    key = "plasmaball",
    atlas = "vj_plasmaball", 
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = 'Plasma Ball',
        text = {
            'Balances {C:chips}Chips{} and {C:mult}Mult{}.'
        }
    },
    rarity = 2,
    cost = 6,
    discovered = true,

    calculate = function(self, card, context)
        if context.joker_main then
            return { balance = true }
        end
    end
}