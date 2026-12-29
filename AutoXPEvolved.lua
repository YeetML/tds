local TDS = shared.TDSTable
if not TDS then return end

local useTimescale = Globals.AutoXPEvolvedTimescale ~= false

TDS:Loadout("EvolvedMechaBase", "EvolvedOperator", "EvolvedEnforcer", "EvolvedKingpin", "Pyromancer")
TDS:Mode("Hardcore")
TDS:GameInfo("Wretched Front", {})

TDS:Place("Pyromancer", -6.397292137145996, 0.9560042023658752, -31.795866012573242)
TDS:Place("EvolvedOperator", -3.621048927307129, 0.9720020294189453, -31.85306739807129)

TDS:Loadout("EvolvedMechaBase", "Gatling Gun", "EvolvedEnforcer", "EvolvedKingpin", "EvolvedJuggernaut")
TDS:Ready()

if useTimescale then
    pcall(function()
        if TDS.UnlockTimeScale then TDS:UnlockTimeScale() end
        if TDS.TimeScale then TDS:TimeScale(2) end
    end)
end

-- [ Wave 1 ]
TDS:Upg(1)

-- [ Wave 3 ]
TDS:Upg(1)
TDS:Upg(2)

-- [ Wave 4 ]
TDS:Upg(2)

-- [ Wave 10 ]
TDS:Place("Gatling Gun", -10.297649383544922, 2.629821300506592, -3.681396961212158)

-- [ Wave 13 ]
TDS:Place("EvolvedKingpin", -1.166651725769043, 0.857194721698761, -24.911510467529297)

-- [ Wave 15 ]
TDS:Upg(1)

-- [ Wave 17 ]
TDS:Upg(3)

-- [ Wave 19 ]
TDS:Place("EvolvedEnforcer", -5.5049848556518555, 0.9950031638145447, -35.57476043701172)
TDS:Upg(5)
TDS:Upg(5)

-- [ Wave 23 ]
TDS:Upg(3)

-- [ Wave 24 ]
TDS:Place("EvolvedJuggernaut", -0.8018169403076172, 0.31056302785873413, -15.444969177246094)

-- [ Wave 27 ]
TDS:Place("EvolvedMechaBase", 3.6725006103515625, 1.2620224952697754, 19.977705001831055)
