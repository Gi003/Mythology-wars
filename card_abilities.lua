require("card")
local Sound = require("sound")
allcards = {}

function create_cards()
    local card_sounds = Sound.load_card_sounds()

    for i = 1, 2 do 
        -- Wood Cow
        local card = Card:constructor("Wood Cow", 1, 1, "Vanilla")
        card:load_image("img/wood.png")
        table.insert(allcards, card)
        
        -- Pegasus
        card = Card:constructor("Pegasus", 2, 5, "Vanilla")
        card:load_image("img/Pegasus.png")
        table.insert(allcards, card)
        
        -- Minotaur
        card = Card:constructor("Minotaur", 4, 9, "Vanilla")
        card:load_image("img/Minotaur.png")
        table.insert(allcards, card)
        
        -- Titan
        card = Card:constructor("Titan", 5, 12, "Vanilla")
        card:load_image("img/Titan.png")
        table.insert(allcards, card)

        -- Zeus
        card = Card:constructor("Zeus", 2, 6, "Lower the power of each card in your opponent's hand by 1.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Zeus")
            for i, opp_card in ipairs(board.players[opponent].hand.card_stack) do
                print("Zeuses hand")
                opp_card:change_power(-1)
                if opp_card.power <= 0 then
                    local dead = board.players[opponent].hand:remove(i, "single")
                    board.players[opponent].discard_pile:insert(dead)
                    board:update_position()
                end
            end
        end 
        card:load_image("img/Zeus.png")
        table.insert(allcards, card)

        -- Ares
        card = Card:constructor("Ares", 5, 8, "Gain +2 power for each enemy card here.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Ares")
            print("activated card turn")
            local location = self.location
            print(location)
            for i, opp_card in ipairs(board.players[opponent].locations[location].card_stack) do
                print("detected card")
                self:change_power(2)
            end
        end 
        card:load_image("img/Ares.png")
        table.insert(allcards, card)

        -- Cyclops
        card = Card:constructor("Cyclops", 2, 4, "When Revealed: Discard your other cards here, gain +2 power for each discarded.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Cyclops")
            local player = opponent == 1 and 2 or 1
            local location = self.location
            
            -- Create a copy of the card stack to iterate safely
            local cards_to_remove = {}
            for i, card_obj in ipairs(board.players[player].locations[location].card_stack) do
                if card_obj.name ~= "Cyclops" then
                    table.insert(cards_to_remove, {index = i, card = card_obj})
                end
            end
            
            -- Remove cards in reverse order to maintain indices
            for i = #cards_to_remove, 1, -1 do
                local dead = board.players[player].locations[location]:remove(cards_to_remove[i].index, "single")
                board.players[player].discard_pile:insert(dead)
                self:change_power(2)
            end
            board:update_position()
        end 
        card:load_image("img/Cyclops.png")
        table.insert(allcards, card)

        -- Artemis
        card = Card:constructor("Artemis", 3, 5, "When Revealed: Gain +5 power if there is exactly one enemy card here.")
        card.ability = function(self, opponent)
            local location = self.location
            if #board.players[opponent].locations[location].card_stack == 1 then
                Sound.play_card_ability_sound(card_sounds, "Artemis")
                self:change_power(5)
            end
        end 
        card:load_image("img/Artemis .png")
        table.insert(allcards, card)

        -- Demeter
        card = Card:constructor("Demeter", 2, 2, "When Revealed: Both players draw a card.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Demeter")
            -- Player 1 draws
            if #board.players[1].deck > 0 and #board.players[1].hand.card_stack < 7 then
                local c = table.remove(board.players[1].deck, 1)
                board.players[1].hand:insert(c)
                board:update_position()
                board.players[1].hand:open_cards()
            end
            -- Player 2 draws
            if #board.players[2].deck > 0 and #board.players[2].hand.card_stack < 7 then
                local c = table.remove(board.players[2].deck, 1)
                board.players[2].hand:insert(c)
                board:update_position()
                board.players[2].hand:close_cards()
            end
        end 
        card:load_image("img/Demeter (1).png")
        table.insert(allcards, card)

        -- Hades
        card = Card:constructor("Hades", 1, 1, "When Revealed: Gain +2 power for each card in your discard pile.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Hades")
            local player = opponent == 1 and 2 or 1
            local dead = #board.players[player].discard_pile.card_stack * 2
            self:change_power(dead)
        end 
        card:load_image("img/Hades (1).png")
        table.insert(allcards, card)

        -- Hercules
        card = Card:constructor("Hercules", 3, 4, "When Revealed: Doubles its power if its the strongest card here.")
        card.ability = function(self, opponent) 
            local player = opponent == 1 and 2 or 1
            local location = self.location
            local is_strongest = true
            -- Check player's own cards
            for i, card_obj in ipairs(board.players[player].locations[location].card_stack) do
                if card_obj.power > self.power and card_obj.name ~= self.name then 
                    is_strongest = false
                    break
                end
            end
            -- Check opponent's cards
            if is_strongest then
                for i, card_obj in ipairs(board.players[opponent].locations[location].card_stack) do
                    if card_obj.power > self.power then 
                        is_strongest = false
                        break
                    end
                end
            end
            if is_strongest then
                Sound.play_card_ability_sound(card_sounds, "Hercules")
                self:change_power(self.power) -- Double the power
            end
        end 
        card:load_image("img/Hercules.png")
        table.insert(allcards, card)

        -- Dionysus
        card = Card:constructor("Dionysus", 2, 1, "When Revealed: Gain +2 power for each of your other cards here.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Dionysus")
            local player = opponent == 1 and 2 or 1
            local location = self.location
            for i, card_obj in ipairs(board.players[player].locations[location].card_stack) do
                if card_obj ~= self then
                    self:change_power(2)
                end
            end
        end 
        card:load_image("img/Dionysus.png")
        table.insert(allcards, card)

        -- Midas
        card = Card:constructor("Midas", 2, 3, "When Revealed: Set ALL cards here to 3 power.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Midas")
            local player = opponent == 1 and 2 or 1
            local location = self.location
            -- Set player's cards to 3 power
            for i, card_obj in ipairs(board.players[player].locations[location].card_stack) do
                if card_obj ~= self then
                    card_obj.power = 3
                end
            end
            -- Set opponent's cards to 3 power
            for i, card_obj in ipairs(board.players[opponent].locations[location].card_stack) do
                card_obj.power = 3
            end
        end 
        card:load_image("img/Midas (1).png")
        table.insert(allcards, card)

        -- Aphrodite
        card = Card:constructor("Aphrodite", 3, 6, "When Revealed: Lower the power of each enemy card here by 1.")
        card.ability = function(self, opponent) 
            Sound.play_card_ability_sound(card_sounds, "Aphrodite")
            local location = self.location
            for i, card_obj in ipairs(board.players[opponent].locations[location].card_stack) do
                card_obj:change_power(-1)
            end
        end
        card:load_image("img/Aphrodite.png")
        table.insert(allcards, card)
    end
end