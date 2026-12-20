 SMODS.Atlas {
    key = "vj_atlas",
    path = "vj_xmt.png",
    px = 71,
    py = 95 
}
 
 SMODS.Consumable {
    key = 'Xmult Spawner',
    set = 'Tarot',
    loc_txt = {
        name = "Spawn XMULT",
        text = {
            "Spawn the {C:purple}Legendary{}",
            "XMULT TEMPLATE JOKER!!!"
        }
    },
    atlas = 'vj_atlas',
    pos = { x = 0, y = 0},
    unlocked = true,
    discovered = true,
    cost = 0,
     use = function(self, card, area, copier)
            local card = create_card('Joker', G.Jokers, nil, nil, nil, nil, 'Template_Joker_Xmult')
            card:add_to_deck()
            G.jokers:emplace(card)
     end
    }