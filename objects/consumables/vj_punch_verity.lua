SMODS.Atlas {
    key = "vj_punch_verity",
    path = "vj_punch_verity.png",
    px = 71,
    py = 95
}

SMODS.Consumable {
    key = "helperfriend",
    set = "punch",
    atlas = "vj_punch_verity",
    pos = {x = 0, y = 0 },
    loc_txt = {
        name = "helperfriend.f",
        text = {
            'Add an {C:attention}AI Generated Seal{} to {C:attention}2{} of your cards.'
        }
    },
    config = {
        max_highlighted = 2,
        extra = {

        }
    },
    discovered = true,

    use = function(self, card, area, copier)
        for _, target in ipairs(G.hand.highlighted) do
            target:set_seal("vj_ji_generated", false, false)

        end
    end,

    can_use = function(self, card)
        return G.hand and #G.hand.highlighted >= 1
            and #G.hand.highlighted <= card.ability.max_highlighted
    end,
}
