SMODS.Atlas {
    key = 'vj_ji',
    path =  "vj_ji.png",
    px = 71,
    py = 95
}

SMODS.Joker {
    key = 'ji',
    atlas = 'vj_ji',
    pos = { x = 0, y = 0 },
    soul_pos = { x = 0, y = 1 },
    loc_txt = {
        name = 'JI',
        text = {
            'Gives {X:mult,C:white}X#1#{} mult for every scoring {C:diamonds}Diamond{} card.',
            '{C:green,E:1}#2# in #3#{} chance to randomize all of its and played diamond cards\' values.',
            'Disables {C:attention}The Water{}.'
        }
    },
    config = {
        extra = {
            xmult = 3,
            odds = 7
        }
    },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, card.ability.extra.odds, 'vj_ji')
        return {
            vars = {
                card.ability.extra.xmult, numerator, denominator
            }
        }
    end,

    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    allow_duplicates = true,
    eternal_compat = true,

    calculate = function(self, card, context)
        if context.individual and context.cardarea == G.play and context.other_card:is_suit('Diamonds') then
            return {
                x_mult = card.ability.extra.xmult
            }
        end
        if context.before and not context.blueprint then
            if SMODS.pseudorandom_probability(card, 'vj_ji', 1, card.ability.extra.odds, 'vj_ji') then
                card.ability.extra.xmult = pseudorandom('vj_ji_xmult', 1, 60)
                card.ability.extra.odds = pseudorandom('vj_ji_odds', 1, 60)

                for _, played_card in ipairs(context.full_hand) do
                    if played_card:is_suit('Diamonds') then
                        played_card:set_seal('vj_ji_generated', false, false)
                    end
                end
            end
        end
        if context.setting_blind and not context.blueprint then
            local blind = G.GAME.blind
            if blind.config.blind.key =='bl_water' and not blind.disabled then
                blind:disable()
            end
        end


        return
    end


}