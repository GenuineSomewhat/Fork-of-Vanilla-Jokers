SMODS.Atlas {
    key = "vj_seal_ji",
    path = "vj_seal_ji.png",
    px = 71,
    py = 95
}

SMODS.Seal {
    key = "ji_generated",
    atlas = "vj_seal_ji",
    pos = {x = 0, y = 0 },
    sound = {sound = "gold_seal", per = 1.2, vol = 0.4},
    loc_txt = {
        name = "JI Generated",
        label = "JI Generated",
        text = {
            'Randomizes all values of this card'
        }
    }


}


local original_set_seal = Card.set_seal
Card.set_seal = function(self, seal, ...)
    local had_ji = self.seal == "vj_ji_generated"
    if had_ji and seal ~= "vj_ji_generated" then
        local saved = self.ability.seal.vj_original
        if saved and saved.center_key == self.config.center.key then
            self.ability.bonus = saved.bonus
            self.ability.mult = saved.mult
            self.ability.p_dollars = saved.p_dollars
        end
        if saved and saved.rank == self.base.value then
            self.base.nominal = saved.base_chips
        end
        self.ability.perma_bonus = 0
    end
    if had_ji and seal == "vj_ji_generated" then
        return
    end
    local result = original_set_seal(self, seal, ...)
    if not had_ji and self.seal == "vj_ji_generated" then
        self.ability.seal.vj_original = {
            bonus = self.ability.bonus,
            center_key = self.config.center.key,
            mult = self.ability.mult,
            base_chips = self.base.nominal,
            rank = self.base.value,
            p_dollars = self.ability.p_dollars,
        }
        if self.ability.bonus and self.ability.bonus ~= 0 then
            self.ability.bonus = pseudorandom("vj_ji_bonus", 1, 60)
        end

                if self.ability.mult and self.ability.mult ~= 0 then
            self.ability.mult = pseudorandom("vj_ji_mult", 1, 60)
        end

        if self.ability.perma_bonus and self.ability.perma_bonus ~= 0 then
            self.ability.perma_bonus = pseudorandom("vj_ji_perma", 1, 60)
        end

        if self.base.nominal and self.base.nominal ~= 0 then
            self.base.nominal = pseudorandom("vj_ji_base_chips", 1, 60)
        end
                if self.ability.p_dollars and self.ability.p_dollars ~= 0 then
            self.ability.p_dollars = pseudorandom("vj_ji_p_dollars", 1, 60)
        end
            self.ability.seal.vj_lucky_mult_odds = pseudorandom("vj_ji_lucky_mult", 1, 60)
            self.ability.seal.vj_lucky_money_odds = pseudorandom("vj_ji_lucky_money", 1, 60)
    end
    return result
end

local original_get_probability_vars = SMODS.get_probability_vars
SMODS.get_probability_vars = function(trigger_obj, numerator, denominator, identifier, ...)
    if type(trigger_obj) == "table" and trigger_obj.seal == "vj_ji_generated" then
        if identifier == "lucky_mult" then
            denominator = trigger_obj.ability.seal.vj_lucky_mult_odds
        elseif identifier == "lucky_money" then
            denominator = trigger_obj.ability.seal.vj_lucky_money_odds
        end
    end
    return original_get_probability_vars(trigger_obj, numerator, denominator, identifier, ...)
end
