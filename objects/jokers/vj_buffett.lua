SMODS.Atlas {
    key = 'vj_buffett',
    path =  "vj_buffett.png",
    px = 71,
    py = 95
}

SMODS.Joker {
    key = 'buffett',
    atlas = 'vj_buffett',
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = 'Warren Buffett',
        text = {
            'Buy low',
            'Sell high',
            '(Design not finalized)'
        }
    },
    config = {
        extra = {
            sell_value = 20,
            rounds_left = 10

        }
    },
    rarity = 1,
    cost = 5,
    blueprint_compat = false,
    allow_duplicates = true,
    eternal_compat = true,

    loc_vars = function(self, info_queue, card)
        return { sell = { card.ability.extra.sell_value } }
    end,
    add_to_deck = function(self, card)
        if not from_debuff then
        card.ability.extra.rounds_left = 3
        card:set_eternal(true)
    end
end,

    calculate = function(self, card, context)

        if context.end_of_round and context.cardarea == G.jokers and not context.blueprint and card.ability.eternal then

            card:set_cost()
            card.ability.extra_value = card.ability.extra_value + card.ability.extra.sell_value
            card:set_cost()


            card.ability.extra.rounds_left = card.ability.extra.rounds_left - 1

            if card.ability.extra.rounds_left <= 0 then
                card:set_eternal(false)
                
            end
        end
    end
}