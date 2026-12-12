-- Resumo de erro em português (ferramentas/resumo-erro.lua) com logs fictícios.
-- Uso, na raiz: texlua tests/resumo-erro.test.lua
local resumo = dofile("ferramentas/resumo-erro.lua")
local falhas = 0
local function confere(nome, ok, texto)
  if not ok then falhas = falhas + 1; io.stderr:write("FALHOU: " .. nome .. "\n" .. texto .. "\n") end
end
local function tem(nome, texto, trecho) confere(nome .. " tem " .. trecho, texto:find(trecho, 1, true), texto) end
local function nao(nome, texto, trecho) confere(nome .. " não tem " .. trecho, not texto:find(trecho, 1, true), texto) end
-- O jargão só pode aparecer na linha "Detalhe técnico" e no registro.
local function principal(texto) return (texto:gsub("\nDetalhe t[^\n]*", "")) end
local function sem_jargao(nome, texto)
  local p = principal(texto):lower()
  for _, j in ipairs { "luatex", "lualatex", "tex live", "texlive", "macro", "latex", "control sequence" } do
    nao(nome .. " (jargão)", p, j)
  end
end

local juntada = [[
This is LuaTeX
./modelos/juntada.tex:46: Class sindicancia Error: 
(sindicancia)              Falta o PDF da juntada 1.
(sindicancia)              Coloque o arquivo na pasta documentos
(sindicancia)              (dentro da pasta entrada do caso)
(sindicancia)              com o nome docjuntada1.pdf
(sindicancia)              e monte de novo.
(sindicancia)              (Detalhe: arquivo de juntada nao encontrado:
(sindicancia)              documentos/docjuntada1.pdf).

See the sindicancia class documentation for explanation.
]]
local r = resumo.resumir(juntada, "/caso/geradas/main.log")
tem("juntada", r, "Falta o PDF da juntada 1.")
tem("juntada", r, "com o nome docjuntada1.pdf")
tem("juntada", r, "e monte de novo.")
tem("juntada", r, "Peça: juntada")
tem("juntada", r, "Detalhe técnico: ./modelos/juntada.tex:46: Class sindicancia Error:")
tem("juntada", r, "Registro completo: /caso/geradas/main.log")
nao("juntada", principal(r), "Detalhe: arquivo de juntada")
nao("juntada", principal(r), "Class sindicancia Error")
sem_jargao("juntada", r)

local dados = [[
! LaTeX Error: File `dados/dados-portaria.tex' not found.

Type X to quit or <RETURN> to proceed,
or enter new name. (Default extension: tex)

Enter file name: 
./main.tex:12: Emergency stop.
<read *> 
]]
r = resumo.resumir(dados, "main.log")
tem("dados", r, "Falta o arquivo de dados dados/dados-portaria.tex")
tem("dados", r, "main.tex, linha 12")
sem_jargao("dados", r)

local componente = "./modelos/capa.tex:3: LaTeX Error: File `lipsum.sty' not found.\n"
r = resumo.resumir(componente, "main.log")
tem("componente", r, "Falta um componente do programa")
tem("componente", r, "lipsum.sty")

local campo = [[
./modelos/termo-abertura.tex:8: Class sindicancia Error: Campo obrigatorio ausent
e: cidade.

See the sindicancia class documentation for explanation.
]]
r = resumo.resumir(campo, "main.log")
tem("campo", r, "O campo “cidade” está vazio")
tem("campo", r, "Peça: termo-abertura")
sem_jargao("campo", r)

local exemplo = "./tests/x.tex:8: Class sindicancia Error: Placeholder nao \nsubstituido: cidade.\n\nSee the\n"
r = resumo.resumir(exemplo, "main.log")
tem("exemplo", r, "O campo “cidade” ainda está com o texto de exemplo")

local generico = [[
./modelos/despacho.tex:21: Class sindicancia Error: Prazo de alegacoes finais invalido: 7.

See the sindicancia class documentation for explanation.
Type  H <return>  for immediate help.
]]
r = resumo.resumir(generico, "/x/main.log")
tem("genérico", r, "Peça: despacho")
tem("genérico", r, "linha 21")
tem("genérico", r, "Prazo de alegacoes finais invalido: 7.")
tem("genérico", r, "Registro completo: /x/main.log")
nao("genérico", principal(r), "Class sindicancia Error")

local latex = "./main.tex:30: Undefined control sequence.\nl.30 \\foo\n"
r = resumo.resumir(latex, "main.log")
tem("latex", r, "main.tex, linha 30")
tem("latex", r, "Detalhe técnico: ./main.tex:30: Undefined control sequence.")
sem_jargao("latex", r)

r = resumo.resumir("nada util\n", "main.log")
tem("vazio", r, "Registro completo: main.log")
tem("vazio", r, "não consegui identificar")

if falhas > 0 then os.exit(1) end
print("Resumo de erro: ok")
