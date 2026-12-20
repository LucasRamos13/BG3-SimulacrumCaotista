-- Roda no cliente e no servidor: inclui o Caotista na lista de subclasses do Artífice (nível 3),
-- sem sobrescrever o arquivo de progressões do mod do Artífice.
local ARTIFICE_NV3 = "6dd67b34-19af-438f-8e9f-dabc19beed3a"
local SUBCLASSE = "43faf411-0ffa-4225-902a-2401c7f9f82c"

local function InjetarSubclasse()
    local prog = Ext.StaticData.Get(ARTIFICE_NV3, "Progression")
    if not prog then
        Ext.Utils.PrintWarning("[Caotista] Progressão do Artífice (nv3) não encontrada; o mod Artificer está ativo?")
        return
    end
    local lista = {}
    for _, g in ipairs(prog.SubClasses) do
        if g == SUBCLASSE then return end
        table.insert(lista, g)
    end
    table.insert(lista, SUBCLASSE)
    prog.SubClasses = lista
    Ext.Utils.Print("[Caotista] Subclasse adicionada ao Artífice.")
end

Ext.Events.StatsLoaded:Subscribe(InjetarSubclasse)
