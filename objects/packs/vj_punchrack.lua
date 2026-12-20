SMODS.Atlas {
    key = "vj_pack_punch_1",
    path = "vj_pack_punch_1.png",
    px = 71,
    py = 95
}

SMODS.Booster {
    key = "punchrack_1",
    atlas = "vj_pack_punch_1",
    pos = {x = 0, y = 0 },
    loc_txt = {
        name = "Punchcard Rack",
        label = "Punchcard Rack",
        text = {
            'Choose {C:attention}1{} of up to {C:attention}3{} {C:fa9d29}punchcards{} to be used immediately.'
        },
     },
    config = {
        extra = 3,
        choose = 1
    },
    draw_hand = true,

    discovered = true,
    create_card = function(self, card, i)
        return SMODS.create_card({
            key = "c_vj_helperfriend",
            set = 'punch',
            area = G.pack_cards,
            skip_materialize = true,
        })
    end
}