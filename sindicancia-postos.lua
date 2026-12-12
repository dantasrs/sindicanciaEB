-- Precedência hierárquica de postos e graduações do Exército (art. 7º das
-- EB10-IG-09.001). Quanto maior o número, maior a precedência; 0 = desconhecido.
local ordem = {
  {20, "general de exercito", "gen ex"},
  {19, "general de divisao", "gen div"},
  {18, "general de brigada", "gen bda"},
  {17, "coronel", "cel"},
  {16, "tenente-coronel", "tenente coronel", "ten cel", "tc"},
  {15, "major", "maj"},
  {14, "capitao", "cap"},
  {13, "1 tenente", "primeiro tenente", "1 ten"},
  {12, "2 tenente", "segundo tenente", "2 ten"},
  {11, "aspirante a oficial", "aspirante", "asp of", "asp"},
  {10, "subtenente", "st"},
  {9, "1 sargento", "primeiro sargento", "1 sgt"},
  {8, "2 sargento", "segundo sargento", "2 sgt"},
  {7, "3 sargento", "terceiro sargento", "3 sgt"},
  {6, "cabo", "cb", "cb ep", "cb ev"},
  {5, "soldado", "sd", "sd ep", "sd ev"},
}

local precedencia = {}
for _, linha in ipairs(ordem) do
  for i = 2, #linha do precedencia[linha[i]] = linha[1] end
end

local acentos = {
  ["á"] = "a", ["à"] = "a", ["â"] = "a", ["ã"] = "a", ["é"] = "e", ["ê"] = "e",
  ["í"] = "i", ["ó"] = "o", ["ô"] = "o", ["õ"] = "o", ["ú"] = "u", ["ç"] = "c",
}

local function normalizar(s)
  s = unicode.utf8.lower(s)
  for de, para in pairs(acentos) do s = s:gsub(de, para) end
  s = s:gsub("º", ""):gsub("°", ""):gsub("ª", ""):gsub("%.", "")
  return (s:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", ""))
end

function sindicancia_precedencia(posto)
  return precedencia[normalizar(posto)] or 0
end

-- Autoteste: falha na carga da classe se a tabela ou a normalização quebrar.
assert(sindicancia_precedencia("Capitão") == 14)
assert(sindicancia_precedencia(" 2º  Sgt. ") == 8)
assert(sindicancia_precedencia("Tenente-Coronel") == 16)
assert(sindicancia_precedencia("POSTO/GRADUAÇÃO") == 0)
assert(sindicancia_precedencia("Cb EP") == 6 and sindicancia_precedencia("cb ev") == 6)
assert(sindicancia_precedencia("Sd EP") == 5 and sindicancia_precedencia(" SD  EV ") == 5)
assert(sindicancia_precedencia("Sd EP") < sindicancia_precedencia("Cb EV"))
assert(sindicancia_precedencia("3º Sgt") > sindicancia_precedencia("Cb EP"))
