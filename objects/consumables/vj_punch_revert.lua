SMODS.Atlas {
    key = 'vj_punch_revert',
    path =  "vj_punch_revert.png",
    px = 71,
    py = 95
}

SMODS.Consumable {
    key = 'revert',
    set = 'punch',
    atlas = 'vj_punch_revert',
    loc_txt = {
        name = 'revert.f',
        text = {
            'Remove {C:attention}all enhancements, editions and seals{} from {C:attention}1{} of your cards.',
            '{C:inactive}(This also includes debuffed cards.){}'
        }
    },
    config = {
        max_highlighted = 1,
        extra = {}
    },

        use = function(self, card, area, copier)
        for _, target in ipairs(G.hand.highlighted) do
            target:set_seal(nil, false, false)
            target:set_edition(nil, false, false)
            target:set_ability(G.P_CENTERS.c_base)
            target:set_debuff(false)

        end
    end,

    can_use = function(self, card)
        return G.hand and #G.hand.highlighted >= 1
            and #G.hand.highlighted <= card.ability.max_highlighted
    end,

}