SMODS.Atlas {
    key = "vj_bluestop",
    path = "vj_bluestop.png",
    px = 71,
    py = 95
}

local disable_atlas = SMODS.Atlas {
    key = 'vj_bluestop_disable',
    path = "vj_bluestop_disable.png",
    px = 71,
    py = 95
}

local blue_stop = SMODS.Joker {
    key = "vj_bluestop",
    atlas = "vj_bluestop",
    pos = {x = 0, y = 0},
    loc_txt = {
        name = "Blue Stop Sign",
        text = {
            "Stops {C:attention}Joker{} to the",
            "right from triggering"
        }
    },
    config = {
        extra = {

        }
    },
    
    rarity = 3,
    cost = 10,
    blueprint_compatable = false,
    allow_duplicates = true,


}

local source = 'vj_bluestop'

local original_ability_ui = Card.generate_UIBox_ability_table

function Card:generate_UIBox_ability_table(vars_only, ...)
    local sources = self.ability.debuff_sources
    if vars_only or not self.debuff or not sources or not sources[source] then
        return original_ability_ui(self, vars_only, ...)
    end

    local ui = original_ability_ui(self, vars_only, ...)

    for i = #ui.main, 1, -1 do
        ui.main[i] = nil
    end

    ui.main[1] = SMODS.localize_box(
        loc_parse_string('This card cannot trigger'), {vars ={}}
    )

    ui.main[2] = SMODS.localize_box(
        loc_parse_string('{C:attention}at all{}.'), {vars = {}}
    )

    return ui
end

local original_debug_draw = SMODS.DrawSteps.debuff.func

SMODS.DrawSteps.debuff.func = function(card, ...)
    local sources = card.ability.debuff_sources
    if sources and sources[source] then
        return
    end

return original_debug_draw(card, ...)
end

local disable_sprite
local sprite_atlas

SMODS.DrawStep {
    key = 'vj_bluestop_disable',
    order = 75,
    conditions = {
        vortex = false,
        facing = 'front'
    },

    func = function(card)
        local sources = card.ability.debuff_sources
        if not card.debuff or card.delay_debuff or not sources or not sources[source] then
            return
        end

        local atlas = G.ASSET_ATLAS[disable_atlas.key]
        if atlas ~= sprite_atlas then
            sprite_atlas = atlas
            disable_sprite = Sprite(0, 0, G.CARD_W, G.CARD_H, atlas, { x = 0, y = 0})
        end

        disable_sprite.role.draw_major = card
        disable_sprite:draw_shader('dissolve', nil, nil, nil, card.children.center)
    end

}

local tracked = {}
local tracked_game

local function set_blue_stop_debuff(card, should_debuff)
    local sources = card.ability.debuff_sources
    local has_source = sources and sources[source] == true

    if (not not has_source) ~= should_debuff then
        SMODS.debuff_card(card, should_debuff, source)
    end
end

local function refresh_blue_stops()
    if tracked_game ~= G.GAME then
        tracked_game = G.GAME
        tracked = {}
    end

    if G.STAGE ~= G.STAGES.RUN or not G.jokers or not G.GAME or not G.GAME.blind then
        return
    end

    local cards = G.jokers.cards
    local present = {}

    for _, card in ipairs(cards) do
        present[card] = true
    end

    for card in pairs(tracked) do
        if not present[card] then
            set_blue_stop_debuff(card, false)
        end
    end

    tracked = {}

    local desired = {}

    for _, card in ipairs(cards) do
        local should_debuff = desired[card] == true
        set_blue_stop_debuff(card, should_debuff)

        if should_debuff then
            tracked[card] = true
        end

        if card.config.center == blue_stop and not card.debuff then
            local targets = VJ.get_joker_targets(card, 'right')

            for _, target in ipairs(targets) do
                desired[target] = true
            end
        end
    end
end

local original_update = Game.update
function Game:update(dt)
    original_update(self, dt)
    refresh_blue_stops()
end