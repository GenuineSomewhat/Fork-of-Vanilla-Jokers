SMODS.Atlas {
    key = "vj_deck_wee",
    path = "vj_deck_wee.png",
    px = 71,
    py = 95
}

SMODS.Back {
    key = "wee_deck",
    atlas = "vj_deck_wee",
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = "Wee Deck",
        text = {
            '{C:attention}All drawn cards{} have a',
            '{C:green,E:1}#1# in #2#{} chance to be',
            '{C:red,E:2}destroyed{}.'
        }
    },

    config = {
        numerator = 1,
        denominator = 20
    },

    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, self.config.numerator, self.config.denominator)
        return { vars = { numerator, denominator} }
    end, 

    display_size = { w = 71 * 0.7, h = 95 * 0.7 },

    apply = function(self, back)
        G.GAME.vj_small_playing_cards = true
    end,

    calculate = function(self, back, context)
        local drawn_cards = context.hand_drawn or context.other_drawn
        if drawn_cards then
            for _, drawn_card in ipairs(drawn_cards) do
                if SMODS.pseudorandom_probability(back, 'vj_wee_deck_draw', back.effect.config.numerator, back.effect.config.denominator) then
                    SMODS.destroy_cards(drawn_card)
                end
            end
        end
    end,
}

local original_card_init = Card.init

function Card:init(x, y, w, h, card, center, params)
    if G.GAME and G.GAME.vj_small_playing_cards and params and params.playing_card then
        w = w * 0.7
        h = h * 0.7
    end

    return original_card_init(self, x, y, w, h, card, center, params)
end

local original_card_load = Card.load

function VJ.shrink_wee_card(card)
    if not (G.GAME and G.GAME.vj_small_playing_cards and card.playing_card) then
        return
    end

    local w, h = G.CARD_W * 0.7, G.CARD_H * 0.7
    card.T.w, card.T.h = w, h
    card:hard_set_VT()

    for _, name in ipairs({"front", "center", "back"}) do
        local sprite = card.children[name]
        if sprite then
            sprite.T.w, sprite.T.h = w, h
        end
    end
end

local original_card_load = Card.load

function Card:load(card_table)
    original_card_load(self, card_table)
    VJ.shrink_wee_card(self)
end