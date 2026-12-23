SMODS.Atlas {
    key = "vj_punch_glasses",
    path = "vj_punch_glasses.png",
    px = 71,
    py = 95
}

SMODS.Consumable {
    key = "glasses1",
    set = 'punch',
    atlas = "vj_punch_glasses",
    pos = { x = 0, y = 0 },
    loc_txt = {
        name = 'glasses.f',
        text = {
            'Add an {C:attention}Extend Seal{} - {C:chips}Left to Right Edition{}',
            'to a {C:attention}Blueprint{} or {C:attention}Blueprint-Like Joker{}.'
        },
    },

    config = {
        max_highlighted = 1
    },

    can_use = function(self, card)
        local highlighted = G.jokers and G.jokers.highlighted
        return highlighted and #highlighted == 1 and VJ.is_blueprint_like(highlighted[1])
    end,

    use = function(self, card, area, copier)
        local target = G.jokers.highlighted[1]
        VJ.apply_joker_seal(target, 'vj_extend_lr')
    end,


}

SMODS.Consumable {
    key = "glasses2",
    set = 'punch',
    atlas = "vj_punch_glasses",
    pos = { x = 1, y = 0 },
    loc_txt = {
        name = 'glasses.f',
        text = {
            'Add an {C:attention}Extend Seal{} - {C:chips}Left Only Edition{}',
            'to a {C:attention}Blueprint{} or {C:attention}Blueprint-Like Joker{}.'
        },
    },

    config = {
        max_highlighted = 1
    },

    can_use = function(self, card)
        local highlighted = G.jokers and G.jokers.highlighted
        return highlighted and #highlighted == 1 and VJ.is_blueprint_like(highlighted[1])
    end,

    use = function(self, card, area, copier)
        local target = G.jokers.highlighted[1]
        VJ.apply_joker_seal(target, 'vj_extend_l')
    end,

}

SMODS.Consumable {
    key = "glasses3",
    set = 'punch',
    atlas = "vj_punch_glasses",
    pos = { x = 2, y = 0 },
    loc_txt = {
        name = 'glasses.f',
        text = {
            'Add an {C:attention}Extend Seal{} - {C:chips}Rightmost Edition{}',
            'to a {C:attention}Blueprint{} or {C:attention}Blueprint-Like Joker{}.'
        },
    },

    config = {
        max_highlighted = 1
    },

    can_use = function(self, card)
        local highlighted = G.jokers and G.jokers.highlighted
        return highlighted and #highlighted == 1 and VJ.is_blueprint_like(highlighted[1])
    end,

    use = function(self, card, area, copier)
        local target = G.jokers.highlighted[1]
        VJ.apply_joker_seal(target, 'vj_extend_rm')
    end,


}