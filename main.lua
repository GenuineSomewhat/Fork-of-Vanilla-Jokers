--- STEAMODDED HEADER
--- MOD_NAME: Vanilla Jokers
--- MOD_ID: Vanilla_Jokers
--- MOD_AUTHOR: [Qdawg516]
--- MOD_DESCRIPTION: Adds extra custom jokers to the game.
--- PREFIX: vj


---- XMULT JOKER ----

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
    allow_duplicates,      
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

---- END OF XMULT JOKER ----


---- XMULT TAROT ----


 SMODS.Consumable {
    key = 'Xmult Spawner',
    set = 'Tarot',
    loc_txt = {
        name = "Spawn XMULT",
        text = {
            "Spawn the {C:purple}Legendary{}",
            "XMULT TEMPLATE JOKER!!!"
        }
    },
    atlas = 'vj_atlas',
    pos = { x = 0, y = 0},
    unlocked = true,
    discovered = true,
    cost = 0,
     use = function(self, card, area, copier)
            local card = create_card('Joker', G.Jokers, nil, nil, nil, nil, 'Template_Joker_Xmult')
            card:add_to_deck()
            G.jokers:emplace(card)
     end
    }

---- END OF XMULT TAROT ----

SMODS.Atlas {
    key = 'vj_stream',
    path =  "vj_stream.png",
    px = 71,
    py = 95
}

SMODS.Joker {
    key = 'streamer',
    atlas = 'vj_stream',
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = 'Streamer Joker',
        text = {
            'Earns {C:mult}mult{} for each second spent {C:attention}in the scoring period.{}',
            '{C:grey}Scales with game speed{}',
            'Earns {C:mult}more mult{} if you own both {C:attention}Photoprint{} and {C:attention}Hanging Chad{}.'
        }
    
        
    }
}
