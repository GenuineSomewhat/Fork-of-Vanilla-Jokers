SMODS.Atlas {
    key = "vj_atlas",
    path = "vj_xmt.png",
    px = 71,
    py = 95 
}

SMODS.Joker {
    key = 'Template_Joker_Xmult',
    atlas = 'vj_atlas',
    pos = { x = 0, y = 0 },
    loc_txt = {                    
        name = 'Template Joker Xmult',
        text = {
            "This is a template joker.",
            "{X:mult,C:white}X4{} Mult"
        }
    },
    config = { extra = { x_mult = 4 } }, 
    rarity = 4,                    
    cost = 0,                    
    blueprint_compat = true,
    allow_duplicates = true,
    discovered = true,

    loc_vars = function(self, info_queue, card)
    return { vars = { card.ability.extra.x_mult } }
    end,
    calculate = function(self, card, context)
    if context.joker_main then
            return {
                message = 'X' .. card.ability.extra.x_mult,
                Xmult_mod = card.ability.extra.x_mult
            }
        end
    end
}