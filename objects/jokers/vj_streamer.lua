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