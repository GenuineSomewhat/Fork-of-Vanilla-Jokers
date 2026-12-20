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
        undiscorvered = {
            name = "Unread Punchcard",
            text = {
                "Discover this card by buying it in the shop."
            }
        }

    },

    collection_rows = { 6, 6},
    shop_rate = 0.6

}

load_folder("objects/jokers")
load_folder("objects/consumables")
load_folder("objects/seals")
load_folder("objects/packs")

