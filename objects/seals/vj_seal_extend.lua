SMODS.Atlas {
    key = 'vj_seal_extend',
    path = 'vj_seal_extend.png',
    px = 71,
    py = 95
}

SMODS.Sticker {
    key = 'extend_lr',
    atlas = 'vj_seal_extend',
    pos = { x = 0, y = 0 },
    sound = { sound = 'gold_seal', per = 1.2, vol = 0.4 },
    loc_txt = {
        label = 'Blueprint Extend',
        name = 'Blueprint Extend',
        text = {
            '{X:chips,C:white}Left{} {X:chips,C:white}&{} {X:chips,C:white}Right{}',
            '',
            '{C:attention}Blueprint{} and {C:attention}Blueprint-like jokers{}',
            'will now copy Joker from the {C:attention}right{} and the {C:attention}left{}.'

        }

    },
    sets = { Joker = true }
}

SMODS.Sticker {
    key = 'extend_l',
    atlas = 'vj_seal_extend',
    pos = { x = 1, y = 0 },
    sound = { sound = 'gold_seal', per = 1.2, vol = 0.4 },
    loc_txt = {
        label = 'Blueprint Extend',
        name = 'Blueprint Extend',
        text = {
            '{X:chips,C:white}Left{} {X:chips,C:white}Only{}',
            '',
            '{C:attention}Blueprint{} and {C:attention}Blueprint-like jokers{}',
            'will now copy Jokers from the {C:attention}left{} only.'

        }

    },
    sets = { Joker = true }
}

SMODS.Sticker {
    key = 'extend_rm',
    atlas = 'vj_seal_extend',
    pos = { x = 2, y = 0 },
    sound = { sound = 'gold_seal', per = 1.2, vol = 0.4 },
    loc_txt = {
        label = 'Blueprint Extend',
        name = 'Blueprint Extend',
        text = {
            '{X:chips,C:white}Rightmost{}',
            '',
            '{C:attention}Blueprint{} and {C:attention}Blueprint-like jokers{}',
            'will now copy the rightmost Joker.'

        }

    },
    sets = { Joker = true }
}

VJ.get_joker_direction = function(card, default_direction)
    if card.ability.vj_extend_lr then
        return 'both'
    elseif card.ability.vj_extend_l then
        return 'left'
    elseif card.ability.vj_extend_rm then
        return 'rightmost'
    end
    return default_direction
end

VJ.get_blueprint_like_targets = function(card, default_direction)
    local direction = VJ.get_joker_direction(card, default_direction)
    return VJ.get_joker_targets(card, direction)
end

local original_compat_ui = G.FUNCS.blueprint_compat

G.FUNCS.blueprint_compat = function(e)
    original_compat_ui(e)

    local card = e.config.ref_table
    if card.config.center.key ~= 'j_blueprint' then return end

    local direction = VJ.get_joker_direction(card, 'right')
    if not (card.ability.vj_extend_lr or card.ability.vj_extend_l or card.ability.vj_extend_rm) then
        return
    end

    local function status(side)
        local target = VJ.get_joker_targets(card, side)[1]
        local compatible = not not (target and target.config.center.blueprint_compat)
        local text = localize(compatible and 'k_compatible' or 'k_incompatible')
        return text, compatible
    end 

    local colour
    if direction == 'both' then
        local left_text, left_ok = status('left')
        local right_text, right_ok = status('right')
        
        card.ability.blueprint_compat_ui = ' L: ' .. left_text .. '| R: ' .. right_text .. ' '

        if left_ok and right_ok then
            colour = G.C.GREEN
        elseif left_ok or right_ok then
            colour = G.C.YELLOW
        else
            colour = G.C.RED
        end
    else
        local text, compatible = status(direction)
        card.ability.blueprint_compat_ui = ' ' .. text .. ' '
        colour = compatible and G.C.GREEN or G.C.RED
    end

    e.config.colour = mix_colours(colour, G.C.JOKER_GREY, 0.8)
    card.ability.blueprint_compat_check = nil
end