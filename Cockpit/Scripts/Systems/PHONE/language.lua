dofile(LockOn_Options.script_path .. "Systems/PHONE/content.lua")
dofile(LockOn_Options.script_path .. "Systems/PHONE/content_pt.lua")

PHONE_LANGUAGES = {{"en", "English"}, {"pt", "Português (Brasil)"}}

local ACCENTS = {
    ["á"] = "@", ["à"] = "#", ["â"] = "$", ["ã"] = "^", ["ç"] = "&", ["é"] = "*", ["ê"] = "{", ["í"] = "}", ["ó"] = "[", ["ô"] = "]", ["õ"] = "\\", ["ú"] = "<",
    ["Á"] = ">", ["É"] = "=", ["Í"] = ";", ["Ú"] = '"', ["À"] = "A", ["Â"] = "A", ["Ã"] = "A", ["Ç"] = "C", ["Ê"] = "E", ["Ó"] = "O", ["Ô"] = "O", ["Õ"] = "O",
    ["°"] = "`", ["·"] = "|",
}
local SYMBOLS = {["&"] = "+", ["["] = "(", ["]"] = ")", ["{"] = "(", ["}"] = ")", ["<"] = "(", [">"] = ")", ["="] = "-", [";"] = ",", ['"'] = "'", ["\\"] = "/",
    ["@"] = "a", ["#"] = "n", ["$"] = "", ["^"] = "", ["*"] = "", ["~"] = "-"}
function phone_text(text)
    text = text:gsub("[\1-\31&%[%]{}<>=;\"\\@#$^*~]", function(symbol) return SYMBOLS[symbol] or " " end)
    return (text:gsub("[\194-\244][\128-\191]*", function(letter) return ACCENTS[letter] or "?" end):gsub("[\127-\255]", "?"))
end

local PT = {
    ["Situation"] = "Situação", ["Checklists"] = "Checklists", ["Airfields"] = "Aeródromos", ["Weapons"] = "Armamento", ["Notepad"] = "Notas",
    ["Map waypoint"] = "Waypoint", ["Coordinates"] = "Coordenadas", ["Settings"] = "Ajustes", ["Checklist"] = "Checklist", ["Waypoint"] = "Waypoint", ["SA"] = "SA",
    ["Nearest airfield"] = "Aeródromo mais próximo", ["Airfield"] = "Aeródromo", ["No airfield data"] = "Sem dados de aeródromos",
    ["Distance"] = "Distância", ["Bearing %03d`"] = "Rumo %03d`", ["Runway %s"] = "Pista %s", ["Tower VHF"] = "Torre VHF", ["Tower UHF"] = "Torre UHF",
    ["Elevation"] = "Elevação", ["Language"] = "Idioma", ["Brightness"] = "Brilho", ["%d of %d"] = "%d de %d", ["%d-%d of %d"] = "%d-%d de %d",
    ["SPACE"] = "ESPAÇO", ["DEL"] = "APAGAR", ["NEXT"] = "PRÓX.", ["SHOW"] = "MOSTRAR", ["TYPE"] = "DIGITAR", ["ME"] = "EU",
    ["Active: WP %02d"] = "Ativo: WP %02d", ["Go to WP %02d"] = "Ir ao WP %02d", ["Replace WP %02d"] = "Trocar WP %02d", ["Save WP %02d"] = "Salvar WP %02d",
    ["Latitude"] = "Latitude", ["Longitude"] = "Longitude", ["Format: 00 00.000"] = "Formato: 00 00.000",
    ["Check the latitude"] = "Confira a latitude", ["Check the longitude"] = "Confira a longitude", ["Not on this map"] = "Fora deste mapa",
    ["Plane"] = "Avião", ["No faults"] = "Sem panes", ["1 fault"] = "1 pane", ["%d faults"] = "%d panes", ["Faults"] = "Panes", ["Fault"] = "Pane", ["None"] = "Nenhuma",
    ["Engine"] = "Motor", ["Fuel and weight"] = "Combustível e peso", ["Systems"] = "Sistemas", ["Off"] = "Desligado", ["On"] = "Ligado", ["Fire"] = "Fogo", ["At the limit"] = "No limite",
    ["Torque"] = "Torque", ["T5"] = "T5", ["Gas generator, Ng"] = "Gerador de gases, Ng", ["Propeller, Np"] = "Hélice, Np", ["Oil pressure"] = "Pressão do óleo", ["Oil temperature"] = "Temperatura do óleo",
    ["Fuel flow"] = "Consumo", ["Reverse"] = "Reverso", ["Outside air"] = "Ar externo", ["Fuel"] = "Combustível", ["Lasts"] = "Autonomia", ["Lasts %s"] = "Autonomia de %s", ["Engine off"] = "Motor desligado",
    ["Fuel on board"] = "Combustível a bordo", ["Internal tanks"] = "Tanques internos", ["External tanks"] = "Tanques externos", ["%s, transfer off"] = "%s, sem transferir", ["Joker"] = "Joker", ["Bingo"] = "Bingo",
    ["Weight"] = "Peso", ["Aircraft"] = "Aeronave", ["Stores and crew"] = "Cargas e tripulação", ["G limit"] = "Limite de G", ["G now"] = "G agora", ["Speeds at this weight"] = "Velocidades com este peso",
    ["Rotate"] = "Rotação", ["Approach"] = "Aproximação", ["Touchdown"] = "Toque", ["Stall, flaps up"] = "Estol sem flaps", ["Stall, flaps down"] = "Estol com flaps",
    ["Master arm"] = "Master arm", ["Late arm"] = "Late arm", ["Armed"] = "Armado", ["Safe"] = "Seguro", ["Simulation"] = "Simulação", ["Stations"] = "Estações", ["Empty"] = "Vazia",
    ["Left, outer"] = "Esquerda, externa", ["Left, inner"] = "Esquerda, interna", ["Centre"] = "Central", ["Right, inner"] = "Direita, interna", ["Right, outer"] = "Direita, externa",
    ["Fuel tank"] = "Tanque", ["Other"] = "Outra", ["FLIR"] = "FLIR", ["Fitted"] = "Instalado", ["Not fitted"] = "Não instalado", ["Rounds left"] = "Munição restante", ["Left gun"] = "Metralhadora esq.", ["Right gun"] = "Metralhadora dir.",
    ["Flares"] = "Flares", ["Chaff"] = "Chaff", ["Laser"] = "Laser", ["Code"] = "Código",
    ["Position"] = "Posição", ["Landing gear"] = "Trem de pouso", ["Flaps"] = "Flaps", ["Airbrake"] = "Freio aerodinâmico", ["Canopy"] = "Canopi", ["Down"] = "Embaixo", ["Up"] = "Em cima", ["Moving"] = "Em trânsito", ["Closed"] = "Fechado", ["Open"] = "Aberto",
    ["Power and cabin"] = "Energia e cabine", ["Hydraulics"] = "Hidráulico", ["Battery"] = "Bateria", ["Main bus"] = "Barra principal", ["Cabin altitude"] = "Altitude da cabine",
    ["Lights"] = "Luzes", ["Navigation"] = "Navegação", ["Strobe"] = "Strobe", ["Beacon"] = "Beacon", ["Landing"] = "Pouso", ["Taxi"] = "Táxi",
    ["Engine fire"] = "Fogo no motor", ["Engine damaged"] = "Motor danificado", ["Propeller damaged"] = "Hélice danificada", ["Fuel leak"] = "Vazamento de combustível", ["Hydraulics failed"] = "Falha hidráulica",
    ["Autopilot failed"] = "Falha do piloto autom.", ["Landing gear damaged"] = "Trem danificado", ["Flaps jammed"] = "Flaps travados", ["Wing structure damaged"] = "Estrutura da asa",
    ["Lost"] = "Perda", ["Damaged"] = "Dano", ["Left wing"] = "Asa esquerda", ["Left wing, middle"] = "Asa esquerda, meio", ["Left wing tip"] = "Ponta da asa esq.", ["Left aileron"] = "Aileron esquerdo", ["Left flap"] = "Flap esquerdo",
    ["Right wing"] = "Asa direita", ["Right wing, middle"] = "Asa direita, meio", ["Right wing tip"] = "Ponta da asa dir.", ["Right aileron"] = "Aileron direito", ["Right flap"] = "Flap direito",
    ["Nose"] = "Nariz", ["Cockpit"] = "Cabine", ["Fuselage"] = "Fuselagem", ["Tail"] = "Cauda", ["Tail cone"] = "Cone de cauda", ["Fin"] = "Deriva", ["Rudder"] = "Leme", ["Left stabilizer"] = "Estabilizador esq.", ["Right stabilizer"] = "Estabilizador dir.",
    ["Left elevator"] = "Profundor esquerdo", ["Right elevator"] = "Profundor direito", ["Nose wheel"] = "Roda do nariz", ["Left wheel"] = "Roda esquerda", ["Right wheel"] = "Roda direita",
    ["Server"] = "Servidor", ["This server has no app yet"] = "Este servidor não tem app",
    ["Any server can add its own app,"] = "Todo servidor pode ter o seu,", ["with its map, missions and more."] = "com mapa, missões e mais.",
    ["Is it your server? The guide is"] = "O servidor é seu? O guia está", ["on the Discord of the A-29B."] = "no Discord do A-29B.", ["Join a server that has it"] = "Entre em um que já tem", ["Brazilian DCS server"] = "Servidor brasileiro",
    ["Home"] = "Início", ["Live"] = "Ao vivo", ["Mission"] = "Missão", ["Fly there"] = "Voar até lá", ["Fly to WP %02d"] = "Voar ao WP %02d", ["Saving WP %02d"] = "Salvando WP %02d",
    ["Flying to WP %02d"] = "Voando ao WP %02d", ["Waypoint set"] = "Waypoint salvo", ["Touch a point"] = "Toque em um ponto", ["Touched"] = "Escolhido",
    ["Nearest"] = "Mais próximo", ["Map point"] = "Ponto do mapa", ["Nothing on this map"] = "Nada neste mapa",
}
for english, text in pairs(PT) do PT[english] = phone_text((text:gsub("`", "°"))) end

local function converted(groups, source)
    local copy = {}
    for i, group in ipairs(groups) do
        copy[i] = {phone_text(group[1]), {}}
        for k, line in ipairs(group[2]) do
            local english = source[i][2][k]
            copy[i][2][k] = {phone_text(line[1]), line[2] and phone_text(line[2]), english[3], note = english.note}
        end
    end
    return copy
end
local GUIDES = {en = {converted(PHONE_CHECKLISTS, PHONE_CHECKLISTS), converted(PHONE_GUIDES, PHONE_GUIDES)},
    pt = {converted(PHONE_CHECKLISTS_PT, PHONE_CHECKLISTS), converted(PHONE_GUIDES_PT, PHONE_GUIDES)}}

local language, brightness = "en", PHONE_OS.LEVELS
function phone_language() return language end
function phone_tr(text) return language == "pt" and PT[text] or text end
function phone_checklists() return GUIDES[language][1] end
function phone_guides() return GUIDES[language][2] end

function phone_brightness() return brightness end

local function path() return LockOn_Options.script_path .. "PHONE/settings.txt" end
local function save_settings()
    pcall(function()
        local file = io.open(path(), "w")
        file:write("language=" .. language .. "\nbrightness=" .. brightness .. "\n")
        file:close()
    end)
end
function phone_set_language(name, save)
    language = name == "pt" and "pt" or "en"
    if save then save_settings() end
end
function phone_set_brightness(level, save)
    brightness = math.max(1, math.min(PHONE_OS.LEVELS, level))
    if save then save_settings() end
end
function phone_load_settings()
    local ok, name, level = pcall(function()
        local file = io.open(path(), "r")
        local text = file:read("*a")
        file:close()
        return text:match("language=(%a+)"), tonumber(text:match("brightness=(%d+)"))
    end)
    phone_set_language(ok and name or "en")
    phone_set_brightness(ok and level or PHONE_OS.LEVELS)
end
