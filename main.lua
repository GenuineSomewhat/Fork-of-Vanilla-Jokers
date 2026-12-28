SMODS.Atlas({
	key = "modicon",
	path = "vj_modicon.png",
	px = 32,
	py = 32
})

local function load_folder(folder)
    local files = SMODS.NFS.getDirectoryItems(SMODS.current_mod.path .. folder)
    table.sort(files)

    for _, file in ipairs(files) do
        if file:match("%.lua$") then
            assert(SMODS.load_file(folder .. "/" .. file))()
        end
    end
end

SMODS.ConsumableType {
    key = "punch",
    primary_colour = HEX("ffd89e"),
    secondary_colour = HEX("fa9d29"),
    loc_txt = {
        name = "Punchcard",
        collection = "Punchcards",
        undiscovered = {
            name = "Unread Punchcard",
            text = {
                "Discover this card by buying it in the shop."
            }
        }

    },

    collection_rows = { 6, 6},
    shop_rate = 0.6

}

VJ = VJ or {}

VJ.blueprint_like = {
    j_blueprint = true,
    j_vj_bluestop = true
}

VJ.is_blueprint_like = function(card)
    local center = card and card.config and card.config.center
    return center ~= nil and VJ.blueprint_like[center.key] == true
end

VJ.get_joker_targets = function(card, dir)
    local targets = {}
    if not G.jokers then return targets end
    local cards = G.jokers.cards

    for i, joker in ipairs(cards) do
        if joker == card then
            local function add_target(target)
                if target and target ~= card then
                    targets[#targets +1] = target
                end
            end

            if dir == 'left' then
                add_target(cards[i - 1])
            elseif dir == 'right' then
                add_target(cards[i + 1])
                elseif dir == 'both' then
                    add_target(cards[i - 1])
                    add_target(cards[i + 1])
                elseif dir == 'rightmost' then
                    add_target(cards[#cards])
                else
                    error('Unknown Joker target direction: ' .. tostring(dir))
            end

            break
        end
    end
    return targets
end

VJ.apply_joker_seal = function(target, new_seal)
    local seals = {
        'vj_extend_lr',
        'vj_extend_l',
        'vj_extend_rm'
    }

    target:add_sticker(new_seal, true)
    assert(target.ability[new_seal], 'Failed to apply joker seal: ' .. new_seal)

    for _, seal in ipairs(seals) do
        if seal ~= new_seal and target.ability[seal] then
            target:remove_sticker(seal)
        end
    end
end

load_folder("objects/jokers")
load_folder("objects/consumables")
load_folder("objects/seals")
load_folder("objects/packs")
load_folder("objects/decks")
