local joker
local cards = {}
local effects = {}
local messages = {}
local order = {}
local animation_frames = 0
local debuffed_hand = false
local hand_score
local speed_multiplier = 1

Event = function(config)
    return {
        func = config.func,
        blocking = config.blocking ~= false,
        blockable = config.blockable ~= false
    }
end

local manager = {queue = {}}
function manager:add_event(event, queue, front)
    assert(not queue or queue == 'base')
    if front then
        if self.processing then self.append_count = self.append_count + 1 end
        table.insert(self.queue, 1, event)
    else
        self.queue[#self.queue + 1] = event
    end
end

function manager:update()
    local blocked = false
    local i = 1
    while i <= #self.queue do
        local event = self.queue[i]
        self.processing = true
        self.append_count = 0
        local completed
        if not blocked or not event.blockable then
            completed = event.func()
            if not blocked and event.blocking then blocked = true end
        end
        i = i + self.append_count
        if completed then
            table.remove(self.queue, i)
        else
            i = i + 1
        end
    end
    self.processing = false
end

SMODS = {
    Atlas = function() end,
    Joker = function(definition) joker = definition end,
    find_card = function(key, include_debuffed)
        local matches = {}
        for _, card in ipairs(cards) do
            if card.key == key and (include_debuffed or not card.debuff) then
                matches[#matches + 1] = card
            end
        end
        return matches
    end,
    calculate_context = function(context)
        for _, card in ipairs(cards) do
            if card.key == 'j_vj_streamer' and not card.debuff then
                if context.before and card.blueprint then
                    joker.calculate(joker, card, {before = true, blueprint = 1})
                end
                if context.final_scoring_step and card.blueprint then
                    effects[#effects + 1] = joker.calculate(joker, card, {
                        final_scoring_step = true, blueprint = 1
                    })
                end
                local effect = joker.calculate(joker, card, context)
                if effect then effects[#effects + 1] = effect end
            end
        end
    end
}
G = {
    E_MANAGER = manager,
    SETTINGS = {GAMESPEED = 1},
    SPEEDFACTOR = 1,
    TIMERS = {TOTAL = 0},
    GAME = {},
    FUNCS = {}
}
attention_text = function(args) messages[#messages + 1] = args end

G.FUNCS.evaluate_play = function()
    if debuffed_hand then
        G.E_MANAGER:add_event(Event({func = function()
            order[#order + 1] = 'debuffed'
            return true
        end}))
        return
    end
    SMODS.calculate_context({before = true})
    G.E_MANAGER:add_event(Event({func = function()
        if animation_frames > 0 then
            animation_frames = animation_frames - 1
            return false
        end
        order[#order + 1] = 'animation'
        return true
    end}))
    SMODS.calculate_context({final_scoring_step = true})
    local mult = 2
    for _, effect in ipairs(effects) do
        mult = mult + effect.mult + (effect.extra and effect.extra.mult or 0)
    end
    hand_score = 10 * mult
    order[#order + 1] = 'score'
    G.E_MANAGER:add_event(Event({func = function()
        order[#order + 1] = 'score animation'
        return true
    end}))
end

dofile('objects/jokers/vj_streamer.lua')

local function new_streamer()
    return {
        key = 'j_vj_streamer',
        ability = {extra = {
            elapsed = 0, last_tick = 0, running = false, last_displayed = 0,
            scoring_time = 0, photochad_mult = 4,
            photochad_message = '> Looks Inside'
        }}
    }
end

local function reset()
    cards, effects, messages, order = {}, {}, {}, {}
    manager.queue = {}
    animation_frames = 0
    debuffed_hand = false
    hand_score = nil
    speed_multiplier = 1
    G.SETTINGS.GAMESPEED = 1
    G.SPEEDFACTOR = 1
    G.TIMERS.TOTAL = 0
    G.GAME = {}
end

local function tick(dt)
    G.SPEEDFACTOR = G.SETTINGS.GAMESPEED * speed_multiplier
    G.TIMERS.TOTAL = G.TIMERS.TOTAL + dt * G.SPEEDFACTOR
    manager:update()
    for _, card in ipairs(cards) do
        if card.key == 'j_vj_streamer' then joker.update(joker, card, dt * G.SPEEDFACTOR) end
    end
end

local function play()
    manager:add_event(Event({func = function()
        G.FUNCS.evaluate_play()
        return true
    end}))
    manager:add_event(Event({func = function()
        order[#order + 1] = 'discard'
        return true
    end}))
end

local function finish()
    for _ = 1, 100 do
        if #manager.queue == 0 then return end
        tick(0.25)
    end
    error('Scoring queue did not finish')
end

reset()
play()
tick(0.25)
assert(order[1] == 'score', 'normal scoring should remain synchronous')
finish()
SMODS.calculate_context({final_scoring_step = true})

reset()
cards = {new_streamer(), new_streamer(), {key = 'j_photograph'}, {key = 'j_hanging_chad'}}
cards[1].blueprint = true
G.SETTINGS.GAMESPEED = 4
animation_frames = 3
play()
tick(0.25)
assert(#effects == 0 and #order == 0, 'score must wait for the animations')
tick(0.25)
tick(0.25)
tick(0)
assert(cards[1].ability.extra.elapsed == 1, 'paused time must not count')
G.SETTINGS.GAMESPEED = 2
tick(0.75)
finish()
assert(order[1] == 'animation' and order[2] == 'score', 'score must follow animations')
assert(order[3] == 'score animation' and order[4] == 'discard', 'discard must follow scoring')
assert(#effects == 3, 'Blueprint and both Streamers must score')
for _, effect in ipairs(effects) do
    assert(effect.mult == 3, 'each effect must use the measured, speed-scaled duration')
    assert(effect.extra.mult == 4, 'Photograph and Hanging Chad bonus must remain intact')
end
assert(hand_score == 230, 'the measured Mult must affect the current hand score')
assert(messages[1] and messages[1].text == '1' and messages[1].offset.y == -0.5)
assert(not cards[1].ability.extra.running and not cards[2].ability.extra.running)

reset()
cards = {new_streamer()}
play()
finish()
assert(effects[1].mult == 1 and not effects[1].extra, 'short hands must award at least 1 Mult')
assert(hand_score == 30)

reset()
cards = {new_streamer()}
G.SETTINGS.GAMESPEED = 2
speed_multiplier = 3
animation_frames = 3
play()
finish()
assert(effects[1].mult == 2, 'extra engine speed must not multiply the timer twice')

reset()
cards = {new_streamer()}
debuffed_hand = true
play()
finish()
assert(order[1] == 'discard' and order[2] == 'debuffed',
    'a debuffed hand must retain its normal event order')

reset()
cards = {new_streamer()}
animation_frames = 10
play()
tick(0.25)
tick(0.25)
assert(cards[1].ability.extra.running)
G.GAME = {}
manager.queue = {}
joker.update(joker, cards[1], 0.25)
assert(not cards[1].ability.extra.running, 'abandoned hands must stop their timer')
play()
finish()
assert(effects[1].mult >= 1, 'a new run must not retain an abandoned scoring thread')

print('Streamer scoring tests passed')
