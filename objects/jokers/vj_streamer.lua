local scoring_thread
local scoring_game
local wait_for_scoring = {}
local calculate_context = SMODS.calculate_context

local function update_scoring_time(extra)
    local now = G.TIMERS.TOTAL
    if G.SPEEDFACTOR > 0 then
        -- TOTAL already includes the engine speed factor.
        extra.elapsed = extra.elapsed + (now - extra.last_tick) * G.SETTINGS.GAMESPEED / G.SPEEDFACTOR
    end
    extra.last_tick = now
end

SMODS.calculate_context = function(context, ...)
    if scoring_thread and context.final_scoring_step and coroutine.running() == scoring_thread then
        -- Resume final scoring after the queued scoring animations.
        coroutine.yield(wait_for_scoring)
    end
    return calculate_context(context, ...)
end

local function resume_scoring(thread, resuming, ...)
    local manager = G.E_MANAGER
    local add_event = manager.add_event
    local queued = {}

    manager.add_event = function(self, event, queue, front)
        if self == manager and (not queue or queue == 'base') then
            queued[#queued + 1] = {event = event, front = front}
        else
            return add_event(self, event, queue, front)
        end
    end

    local ok, result = coroutine.resume(thread, ...)
    manager.add_event = add_event
    if not ok then
        scoring_thread = nil
        scoring_game = nil
        error(debug.traceback(thread, result), 0)
    end

    local waiting = coroutine.status(thread) ~= 'dead'
    if waiting then
        if result ~= wait_for_scoring then
            scoring_thread = nil
            scoring_game = nil
            error('Streamer Joker encountered an unsupported scoring coroutine yield')
        end
        queued[#queued + 1] = {event = Event({
            func = function()
                for _, card in ipairs(SMODS.find_card('j_vj_streamer', true)) do
                    local extra = card.ability.extra
                    if extra.running then
                        update_scoring_time(extra)
                        extra.running = false
                        extra.scoring_time = math.max(1, math.floor(extra.elapsed))
                    end
                end
                resume_scoring(thread, true)
                return true
            end
        })}
    else
        scoring_thread = nil
        scoring_game = nil
    end

    if not waiting and not resuming then
        for _, entry in ipairs(queued) do
            add_event(manager, entry.event, 'base', entry.front)
        end
        return result
    end

    -- Keep scoring events ahead of the already queued discard and state changes.
    local ordered = {}
    for _, entry in ipairs(queued) do
        if entry.front then
            table.insert(ordered, 1, entry.event)
        else
            ordered[#ordered + 1] = entry.event
        end
    end
    for i = #ordered, 1, -1 do
        add_event(manager, ordered[i], 'base', true)
    end
    return result
end

local evaluate_play = G.FUNCS.evaluate_play
G.FUNCS.evaluate_play = function(...)
    if scoring_thread and scoring_game ~= G.GAME then
        scoring_thread = nil
        scoring_game = nil
    end
    if not next(SMODS.find_card('j_vj_streamer')) then
        return evaluate_play(...)
    end
    assert(not scoring_thread, 'Streamer Joker scoring is already in progress')
    scoring_thread = coroutine.create(evaluate_play)
    scoring_game = G.GAME
    return resume_scoring(scoring_thread, false, ...)
end

SMODS.Atlas {
    key = 'vj_stream',
    path =  "vj_stream.png",
    px = 71,
    py = 95
}

SMODS.Joker {
    key = 'Streamer',
    atlas = 'vj_stream',
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = 'Streamer',
        text = {
            'Earns {C:mult}+1 Mult{} for each second spent {C:attention}in the scoring period.{}',
            '{C:disabled}Scales with game speed{}',
            'Earns {C:mult}+4 Mult{} if you own both {C:attention,T:j_photograph}Photograph{}',
            'and{C:attention,T:j_hanging_chad}Hanging Chad{}.'
        }
    },
    config = {
        extra = {
            scoring_time = 0,
            photochad_mult = 4,
            photochad_message = '> Looks Inside',
            elapsed = 0,
            last_tick = 0,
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
            local extra = card.ability.extra
            if not scoring_thread or scoring_game ~= G.GAME then
                extra.running = false
                return
            end
            update_scoring_time(extra)
            local second = math.floor(extra.elapsed)
            if second > extra.last_displayed then
                extra.last_displayed = second
            
                attention_text({
                    text = tostring(second),
                    major = card,
                    offset = { x = 0, y = -0.5 }
                })
            end
        end
    end,
    

    calculate = function(self, card, context)
        if context.before and not context.blueprint then
            G.E_MANAGER:add_event(Event({
                blocking = false,
                func = function()
                    card.ability.extra.elapsed = 0
                    card.ability.extra.last_tick = G.TIMERS.TOTAL
                    card.ability.extra.last_displayed = 0
                    card.ability.extra.running = true
                    return true
                end
            }))
        end

        if context.final_scoring_step then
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