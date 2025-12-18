-- Sound Module -- 
-- Manages loading, playing and backup sounds --

local Sound = {}

-- UI sounds-------------------------------------------------------------------
function Sound.load_sounds()
    local sounds = {}
    -- Try to load sound files, with fallback to generated sounds
    sounds.card_pickup = Sound.load_sound("sounds/card_pickup.wav", "pickup")
    sounds.card_place = Sound.load_sound("sounds/card_place.wav", "place")
    sounds.card_error = Sound.load_sound("sounds/card_error.wav", "error")
    sounds.button_hover = Sound.load_sound("sounds/button_hover.wav", "hover")
    sounds.button_click = Sound.load_sound("sounds/button_click.wav", "click")
    sounds.win = Sound.load_sound("sounds/win.wav", "victory")
    return sounds
end

function Sound.load_sound(filepath, sound_type)
    local sound = nil
    -- Try to load
    if love.filesystem.getInfo(filepath) then
        sound = love.audio.newSource(filepath, "static")
    else
        -- Generate fallback
        sound = Sound.generate_sound(sound_type)
    end
    return sound
end

function Sound.play_sound(sound)
    if sound then
        love.audio.stop(sound) -- Stop if already playing
        love.audio.play(sound)
    end
end

-- Function to generate simple sound effects (made with CLAUDE) --
function Sound.generate_sound(sound_type)
    local sample_rate = 44100
    local duration = 0.2
    local samples = math.floor(sample_rate * duration)
    local sound_data = love.sound.newSoundData(samples, sample_rate, 16, 1)
    
    if sound_type == "pickup" then
        -- Rising chirp sound for card pickup
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 400 + (t * 300) -- Rising from 400Hz to 700Hz
            local amplitude = 0.3 * math.exp(-t * 3) -- Decaying amplitude
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    elseif sound_type == "place" then
        -- Short satisfying "thunk" sound for card placement
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 300 - (t * 150) -- Falling from 300Hz to 150Hz
            local amplitude = 0.4 * math.exp(-t * 5) -- Quick decay
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    elseif sound_type == "error" then
        -- Buzzer-like sound for invalid moves
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 150 -- Low frequency buzz
            local amplitude = 0.3 * (1 - t / duration) -- Linear decay
            local sample = amplitude * math.sin(2 * math.pi * freq * t) * (math.sin(2 * math.pi * freq * t * 8)) -- Add some roughness
            sound_data:setSample(i, sample)
        end
        
    elseif sound_type == "hover" then
        -- Subtle UI hover sound
        duration = 0.1
        samples = math.floor(sample_rate * duration)
        sound_data = love.sound.newSoundData(samples, sample_rate, 16, 1)
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 800
            local amplitude = 0.15 * math.exp(-t * 10)
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    elseif sound_type == "click" then
        -- UI click sound
        duration = 0.15
        samples = math.floor(sample_rate * duration)
        sound_data = love.sound.newSoundData(samples, sample_rate, 16, 1)
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 600 - (t * 200)
            local amplitude = 0.25 * math.exp(-t * 8)
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    elseif sound_type == "victory" then
        -- Victo
        duration = 1.0
        samples = math.floor(sample_rate * duration)
        sound_data = love.sound.newSoundData(samples, sample_rate, 16, 1)
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq1 = 523 -- C note
            local freq2 = 659 -- E note
            local freq3 = 784 -- G note
            local amplitude = 0.2 * math.exp(-t * 2)
            local sample = amplitude * (math.sin(2 * math.pi * freq1 * t) + 
                                      math.sin(2 * math.pi * freq2 * t) + 
                                      math.sin(2 * math.pi * freq3 * t)) / 3
            sound_data:setSample(i, sample)
        end
    end
    
    return love.audio.newSource(sound_data)
end

-- Card Sounds ----------------------------------------------------------------
function Sound.load_card_sounds()
    card_sounds = {}
    local card_names = {
        "Zeus",
        "Ares",
        "Cyclops",
        "Artemis",
        "Demeter",
        "Hades",
        "Hercules",
        "Dionysus",
        "Midas",
        "Aphrodite"
    }

    for _, name in ipairs(card_names) do
        local filepath = "sounds/abilities/" .. name:lower() .. ".wav"
        if love.filesystem.getInfo(filepath) then
            card_sounds[name] = love.audio.newSource(filepath, "static")
        else
            card_sounds[name] = Sound.generate_card_sound(name)
        end
    end
    return card_sounds
end

function Sound.play_card_ability_sound(card_sounds, card_name)
    if card_sounds and card_sounds[card_name] then
        love.audio.stop(card_sounds[card_name])
        love.audio.play(card_sounds[card_name])
    end
end

function Sound.generate_card_sound(card_name)
    local sample_rate = 44100
    local duration = 0.8
    local samples = math.floor(sample_rate * duration)
    local sound_data = love.sound.newSoundData(samples, sample_rate, 16, 1)
    if card_name == "Zeus" then
        -- Thunder/lightning sound 
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local thunder_freq = 60 + math.random() * 40 -- Low rumble
            local lightning_freq = 2000 + math.random() * 1000 -- High crackle
            local amplitude = 0.4 * math.exp(-t * 1.5)
            local thunder = amplitude * 0.7 * math.sin(2 * math.pi * thunder_freq * t)
            local lightning = amplitude * 0.3 * (math.random() - 0.5) * math.exp(-t * 3) -- Crackling noise
            local sample = thunder + lightning
            sound_data:setSample(i, math.max(-1, math.min(1, sample)))
        end
        
    elseif card_name == "Ares" then
        -- War horn/battle cry 
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq1 = 200 -- Deep horn
            local freq2 = 400 -- Overtone
            local amplitude = 0.5 * (1 - t / duration) * math.sin(t * 8) -- Pulsing
            local sample = amplitude * (math.sin(2 * math.pi * freq1 * t) + 0.5 * math.sin(2 * math.pi * freq2 * t))
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Cyclops" then
        -- Heavy stone
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local base_freq = 100 + t * 50
            local amplitude = 0.4 * (1 - t / duration)
            local noise = (math.random() - 0.5) * 0.3 -- Stone grinding texture
            local sample = amplitude * (math.sin(2 * math.pi * base_freq * t) + noise)
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Artemis" then
        -- Bow string and arrow whistle
        for i = 0, samples - 1 do
            local t = i / sample_rate
            if t < 0.1 then
                -- Bow string snap
                local freq = 800 - t * 3000
                local amplitude = 0.4 * math.exp(-t * 20)
                local sample = amplitude * math.sin(2 * math.pi * freq * t)
                sound_data:setSample(i, sample)
            else
                -- Arrow whistle
                local freq = 1200 + math.sin(t * 20) * 200
                local amplitude = 0.3 * math.exp(-(t - 0.1) * 2)
                local sample = amplitude * math.sin(2 * math.pi * freq * t)
                sound_data:setSample(i, sample)
            end
        end
        
    elseif card_name == "Demeter" then
        -- Nature/growth sound
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq1 = 400 + math.sin(t * 5) * 100 -- Flowing melody
            local freq2 = 600 + math.sin(t * 7) * 80  -- Harmony
            local amplitude = 0.3 * math.sin(t * math.pi / duration) -- Bell curve
            local sample = amplitude * (math.sin(2 * math.pi * freq1 * t) + 0.6 * math.sin(2 * math.pi * freq2 * t))
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Hades" then
        -- Dark
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 150 - t * 30 -- Descending into darkness
            local amplitude = 0.5 * (1 - math.abs(t - duration/2) / (duration/2)) -- Diamond shape
            local sample = amplitude * math.sin(2 * math.pi * freq * t) * (1 + 0.3 * math.sin(2 * math.pi * freq * t * 3))
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Hercules" then
        -- Heroic
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq1 = 523 -- C note
            local freq2 = 659 -- E note  
            local freq3 = 784 -- G note
            local amplitude = 0.4 * math.sin(t * math.pi / duration) -- Rising and falling
            local sample = amplitude * (math.sin(2 * math.pi * freq1 * t) + 
                                      math.sin(2 * math.pi * freq2 * t) + 
                                      math.sin(2 * math.pi * freq3 * t)) / 3
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Dionysus" then

        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 500 + math.sin(t * 12) * 200 -- Dancing melody
            local amplitude = 0.35 * (1 + 0.5 * math.sin(t * 15)) -- Rhythmic pulsing
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Midas" then
        -- Golden chime
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq1 = 800 -- Golden chime
            local freq2 = 1200 -- Higher chime
            local freq3 = 1600 -- Highest chime
            local amplitude = 0.3 * math.exp(-t * 2) -- Quick decay like metal chime
            local sample = amplitude * (math.sin(2 * math.pi * freq1 * t) + 
                                      0.7 * math.sin(2 * math.pi * freq2 * t) + 
                                      0.5 * math.sin(2 * math.pi * freq3 * t)) / 2.2
            sound_data:setSample(i, sample)
        end
        
    elseif card_name == "Aphrodite" then
        --  mystical sound
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 700 + math.sin(t * 8) * 150 -- Flowing, seductive melody
            local amplitude = 0.35 * math.sin(t * math.pi / duration) * (1 + 0.2 * math.sin(t * 25))
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
        
    else
        -- Default ability sound
        for i = 0, samples - 1 do
            local t = i / sample_rate
            local freq = 400 + t * 200
            local amplitude = 0.3 * math.exp(-t * 3)
            local sample = amplitude * math.sin(2 * math.pi * freq * t)
            sound_data:setSample(i, sample)
        end
    end
    return love.audio.newSource(sound_data)
end

return Sound