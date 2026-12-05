--!strict
local Lighting = game:GetService("Lighting")

local DAY_LENGTH_SECONDS = 1200
local HOURS_PER_SECOND = 24 / DAY_LENGTH_SECONDS

local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
if not atmosphere then
    atmosphere = Instance.new("Atmosphere")
    atmosphere.Parent = Lighting
end

atmosphere.Density = 0.28
atmosphere.Offset = 0.18
atmosphere.Color = Color3.fromRGB(157, 197, 205)
atmosphere.Decay = Color3.fromRGB(69, 91, 112)
atmosphere.Glare = 0.15
atmosphere.Haze = 1.2

local colorCorrection = Lighting:FindFirstChild("IonCoreColorGrade") or Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "IonCoreColorGrade"
colorCorrection.Saturation = -0.08
colorCorrection.Contrast = 0.08
colorCorrection.TintColor = Color3.fromRGB(215, 235, 239)
colorCorrection.Parent = Lighting

local bloom = Lighting:FindFirstChild("IonCoreBloom") or Instance.new("BloomEffect")
bloom.Name = "IonCoreBloom"
bloom.Intensity = 0.22
bloom.Size = 20
bloom.Threshold = 1.4
bloom.Parent = Lighting

local function smoothstep(value: number): number
    local t = math.clamp(value, 0, 1)
    return t * t * (3 - 2 * t)
end

while true do
    task.wait(1)
    Lighting.ClockTime = (Lighting.ClockTime + HOURS_PER_SECOND) % 24

    local hour = Lighting.ClockTime
    local nightDistance = math.min(math.abs(hour - 0), math.abs(hour - 24))
    local nightFactor = 1 - smoothstep(math.clamp((hour - 5) / 2, 0, 1))
    if hour >= 17 and hour <= 20 then
        nightFactor = smoothstep((hour - 17) / 3)
    elseif hour > 20 or hour < 5 then
        nightFactor = 1
    elseif hour >= 7 and hour <= 16 then
        nightFactor = 0
    end

    Lighting.Brightness = 2 - nightFactor * 0.9
    Lighting.Ambient = Color3.fromRGB(100, 126, 145):Lerp(Color3.fromRGB(35, 49, 68), nightFactor)
    Lighting.OutdoorAmbient = Color3.fromRGB(125, 145, 160):Lerp(Color3.fromRGB(24, 36, 53), nightFactor)
    Lighting.FogColor = Color3.fromRGB(104, 151, 164):Lerp(Color3.fromRGB(32, 62, 91), nightFactor)
    Lighting.FogStart = 260 - nightFactor * 70
    Lighting.FogEnd = 850 - nightFactor * 260
    colorCorrection.TintColor = Color3.fromRGB(215, 235, 239):Lerp(Color3.fromRGB(139, 172, 204), nightFactor)
end
