-- Lógica dos surtos do Caotista (só servidor).
-- Fluxo: a passiva Caotista_NucleoInstavel aplica CAOTISTA_GATILHO no alvo de todo acerto com arma
-- de fogo; aqui reagimos a esse status, sabendo quem atirou (causee) e em quem.

local S = {
    GATILHO = "CAOTISTA_GATILHO",
    INSTAVEL = "CAOTISTA_INSTAVEL",
    ESCOLHA = "CAOTISTA_ESCOLHA",
    SURTO_SELVAGEM = "CAOTISTA_SURTO_SELVAGEM", -- tabela completa, em quem atirou
    SURTO_POS = "CAOTISTA_SURTO_POS",           -- tabela positiva, em quem atirou
    SURTO_NEG = "CAOTISTA_SURTO_NEG",           -- tabela negativa, lançada pelo alvo nele mesmo
    RICOCHETE = "CAOTISTA_RICOCHETE",
}
local P = {
    NUCLEO = "Caotista_NucleoInstavel",
    RICOCHETE = "Caotista_Ricochete",
    CAOS = "Caotista_CaosControlado",
    CRITICO = "Caotista_NucleoCritico",
}

local function Log(msg) Ext.Utils.Print("[Caotista] " .. msg) end
local function Rolar(n) return math.random(1, n) end
local function TemPassiva(c, p) return Osi.HasPassive(c, p) == 1 end
local function TemStatus(c, s) return Osi.HasActiveStatus(c, s) == 1 end

-- Listas filtradas pelo que existe de fato (se o Wild Magic D100 faltar, sobra só o do jogo base).
local filtradas = {}
local function Lista(nome)
    if not filtradas[nome] then
        local ok = {}
        for _, s in ipairs(Caotista[nome]) do
            if Ext.Stats.Get(s, nil, false) then table.insert(ok, s) end
        end
        filtradas[nome] = ok
        Log(string.format("Tabela %s: %d de %d feitiços disponíveis.", nome, #ok, #Caotista[nome]))
    end
    return filtradas[nome]
end

-- Escolhas pendentes do Caos Controlado: personagem -> {feitiço A, feitiço B}.
-- Fica em PersistentVars para sobreviver a salvar/carregar.
local function Pendentes()
    PersistentVars = PersistentVars or {}
    PersistentVars.Escolhas = PersistentVars.Escolhas or {}
    return PersistentVars.Escolhas
end

local function LimparEscolha(c)
    local p = Pendentes()[c]
    if not p then return end
    for _, s in ipairs(p) do Osi.RemoveSpell(c, s, 0) end
    Osi.RemoveStatus(c, S.ESCOLHA)
    Pendentes()[c] = nil
end

local function OferecerEscolha(c, estavel)
    local pool = Lista(estavel and "POSITIVO" or "COMPLETA")
    if #pool == 0 then return end
    LimparEscolha(c)
    local a = pool[Rolar(#pool)]
    local b = a
    if #pool > 1 then
        repeat b = pool[Rolar(#pool)] until b ~= a
    end
    Osi.AddSpell(c, a, 0, 0)
    if b ~= a then Osi.AddSpell(c, b, 0, 0) end
    Osi.ApplyStatus(c, S.ESCOLHA, -1, 1, c)
    Pendentes()[c] = { a, b }
    Log(string.format("Caos Controlado: %s ou %s", a, b))
end

Ext.Osiris.RegisterListener("StatusApplied", 4, "after", function(alvo, status, atirador, _)
    if status ~= S.GATILHO then return end
    Osi.RemoveStatus(alvo, S.GATILHO)
    if not atirador or atirador == "" or not TemPassiva(atirador, P.NUCLEO) then return end

    local temCritico = TemPassiva(atirador, P.CRITICO)
    local instavel = temCritico and TemStatus(atirador, S.INSTAVEL)
    local estavel = temCritico and not instavel

    -- Instável: todo acerto surta (metade das vezes negativo no alvo, metade positivo em quem atirou).
    if instavel then
        if Rolar(2) == 1 then
            Osi.ApplyStatus(alvo, S.SURTO_NEG, 0, 1, atirador)
        else
            Osi.ApplyStatus(atirador, S.SURTO_POS, 0, 1, atirador)
        end
    end

    -- Núcleo Instável: d20, surta no 1.
    if Rolar(20) ~= 1 then return end
    if TemPassiva(atirador, P.RICOCHETE) then
        Osi.ApplyStatus(alvo, S.RICOCHETE, 0, 1, atirador)
    end
    if TemPassiva(atirador, P.CAOS) then
        OferecerEscolha(atirador, estavel)
    else
        Osi.ApplyStatus(atirador, estavel and S.SURTO_POS or S.SURTO_SELVAGEM, 0, 1, atirador)
    end
end)

-- Ao lançar um dos dois surtos oferecidos, o outro some.
Ext.Osiris.RegisterListener("CastedSpell", 5, "after", function(c, feitico, _, _, _)
    local p = Pendentes()[c]
    if p and (feitico == p[1] or feitico == p[2]) then LimparEscolha(c) end
end)
