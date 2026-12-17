SMODS.Atlas({
	key = "modicon",
	path = "vj_modicon.png",
	px = 32,
	py = 32
})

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

---- STREAMER JOKER ----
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
            '{C:a8a8a8}Scales with game speed{}',
            'Earns {C:mult}more mult{} if you own both {C:attention}Photograph{} and {C:attention}Hanging Chad{}.'
        }
    },
    config = {
        extra = {
            scoring_time = 0,
            photochad_mult = 4,
            photochad_message = '> Looks Inside',
            }
    },
    rarity = 3,
    cost = 7,
    blueprint_compat = true,
    allow_duplicates = true,      
    discovered = true,
    
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.scoring_time, card.ability.extra.photochad_mult } }
    end,

    calculate = function(self, card, context)
        if context.before then
            card.ability.extra.scoring_time = love.timer.getTime() --this records the time at the start of the scoring period
        end
        if context.final_scoring_step then --when everything else is done triggering... 
            card.ability.extra.scoring_time = math.max(1, math.floor(love.timer.getTime() - card.ability.extra.scoring_time) * G.SETTINGS.GAMESPEED) --take the time the scoring period ends, make it whole, and scale it by the game speed. if its less than 1, just give 1 mult.
            if next(SMODS.find_card('j_photograph')) and next(SMODS.find_card('j_hanging_chad')) then --if you have photochad...
                return {mult = card.ability.extra.scoring_time, 
                extra = {
                    mult = card.ability.extra.photochad_mult,
                    extra = { message = card.ability.extra.photochad_message },
                }}
            end

            return {mult = card.ability.extra.scoring_time} --if you dont have photochad
        end
    end
    

}
---- END OF STREAMER JOKER ----