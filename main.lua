--- STEAMODDED HEADER
--- MOD_NAME: Vanilla Jokers
--- MOD_ID: Vanilla_Jokers
--- MOD_AUTHOR: [Qdawg516]
--- MOD_DESCRIPTION: Adds extra custom jokers to the game.
--- PREFIX: vj

SMODS.Atlas {
    key = "vj_atlas",
    path = "Template_Xmult.png",
    px = 71,
    py = 95 -- Standard Joker height is 95
}

    SMODS.Joker { -- Template Xmult Joker
    key = 'Template_Joker_Xmult',
    atlas = 'vj_atlas',
    pos = { x = 0, y = 0 },
    loc_txt = {                     -- Tooltip text (Vanilla style)
        name = 'Template Joker Xmult',
        text = {
            "This is a template joker.",
            "{X:mult,C:mult} X#1# {} Mult"
        }
    },
    config = { extra = { x_mult = 4 } }, -- Data values used in the logic
    rarity = 4,                          -- 1=Common, 2=Uncommon, 3=Rare
    cost = 0,                            -- Price in the shop
    blueprint_compat = true,             -- Can Blueprint copy this?            

    loc_vars = function(self, info_queue, card)
    return { vars = { card.ability.extra.x_mult } }
end,

calculate = function(self, card, context)
    -- Trigger during the main scoring phase
    if context.joker_main then
        -- Check if the hand is a Straight
        if context.scoring_name == 'Straight' then
            return {
                message = 'X' .. card.ability.extra.x_mult,
                Xmult_mod = card.ability.extra.x_mult -- Note the capital X!
            }
        end
    end
end
}