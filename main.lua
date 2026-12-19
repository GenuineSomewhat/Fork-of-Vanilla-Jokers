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
            starting_time = 0,
            second = 0,
            last_displayed = 0,
            running = false,
            }
    },
    rarity = 3,
    cost = 7,
    blueprint_compat = true,
    allow_duplicates = true,
    
    loc_vars = function(self, info_queue, card)
        return { vars = { card.ability.extra.scoring_time, card.ability.extra.photochad_mult } }
    end,

    update = function(self, card, dt)
        if card.ability.extra.running then
        card.ability.extra.second = math.floor(love.timer.getTime() - card.ability.extra.starting_time)
            if card.ability.extra.second > card.ability.extra.last_displayed then
                card.ability.extra.last_displayed = card.ability.extra.second
            
                attention_text({
                    text = tostring(card.ability.extra.second),
                    major = card,
                    offset = { x = 0, y = -50 }
                })
            end
        end
    end,
    

    calculate = function(self, card, context)
        if context.before then
            card.ability.extra.scoring_time = love.timer.getTime() --this records the time at the start of the scoring period
            G.E_MANAGER:add_event(Event({
                func = function()
                    card.ability.extra.last_displayed = 0
                    card.ability.extra.starting_time = love.timer.getTime()
                    card.ability.extra.running = true
                    return true
                end
            }))
        end

        if context.final_scoring_step then --when everything else is done triggering... 

            G.E_MANAGER:add_event(Event({
                func = function()
                    card.ability.extra.running = false
                    return true
                end
            }))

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

---- BUFFETT JOKER ----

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

---- END OF BUFFETT JOKER ----

---- JI JOKER ----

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
            'No Text Yet'
        }
    },
    config = {
        extra = {
        }
    },
    rarity = 4,
    cost = 20,
    blueprint_compat = true,
    allow_duplicates = true,
    eternal_compat = true,
}