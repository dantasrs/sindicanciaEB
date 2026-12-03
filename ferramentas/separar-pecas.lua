-- Separa o PDF dos autos em um PDF por peça, na pasta pecas/ ao lado dele.
-- Uso, na raiz do projeto, depois de compilar: texlua ferramentas/separar-pecas.lua [main.pdf]
-- O .latexmkrc chama este script sozinho após cada compilação bem-sucedida do main.tex.
--
-- Lê o mapa <nome>.pecas que a classe grava ao lado do PDF (uma linha
-- "modelo|página inicial|número|título" por peça) e extrai as páginas de cada
-- peça com pdfpages, gravando o título nos metadados. A peça termina na página
-- anterior ao início da seguinte, ou na última página do PDF; assim a juntada
-- leva junto as páginas do documento juntado. Nome: <ordem>-<modelo>[-<número>].pdf,
-- com o número só nas peças repetíveis.
--
-- Em pecas/.registro guarda a lista dos PDFs que ele próprio gerou. A cada
-- execução apaga só os PDFs desse registro e grava a nova leva; arquivos do
-- usuário em pecas/ nunca são tocados. Se algo falhar antes da troca, pecas/
-- fica como estava.

local pdf = arg[1] or "main.pdf"
local base = pdf:gsub("%.pdf$", "")
local pasta = (pdf:match("^(.*)/[^/]*$") or ".") .. "/pecas"

local function falhar(msg)
  io.stderr:write("separar-pecas: " .. msg .. "\n")
  os.exit(1)
end

local mapa = io.open(base .. ".pecas", "r")
if not mapa then falhar("mapa " .. base .. ".pecas não encontrado; compile o documento antes") end
local pecas = {}
for linha in mapa:lines() do
  local modelo, inicio, numero, titulo = linha:match("^([^|]+)|(%d+)|([^|]*)|(.*)$")
  if modelo then
    -- o número vem dos dados do usuário: só letras, dígitos e hífen no nome do arquivo
    numero = numero:gsub("[^%w-]+", "-")
    pecas[#pecas + 1] = { modelo = modelo, inicio = tonumber(inicio), numero = numero, titulo = titulo }
  end
end
mapa:close()

local doc = pdfe.open(pdf)
if not doc then falhar("não foi possível abrir " .. pdf) end
local total = pdfe.getnofpages(doc)
pdfe.close(doc)

-- Só aceita nomes simples gerados por este script (nada de "/", "..", "\\", ":"),
-- para que um registro adulterado não leve a apagar algo fora de pecas/.
local function nome_seguro(nome)
  return nome:match("^[%w][%w%-]*%.pdf$") ~= nil
end

local registro = pasta .. "/.registro"
local anteriores = {}
local f_reg = io.open(registro, "r")
if f_reg then
  for nome in f_reg:lines() do
    if nome_seguro(nome) then anteriores[nome] = true
    elseif nome ~= "" and nome:sub(1, 1) ~= "#" then io.stderr:write("separar-pecas: ignorando nome inválido no registro: " .. nome .. "\n") end
  end
  f_reg:close()
end

local digitos = #pecas > 99 and 3 or 2
local trabalho = pasta .. "/.recorte"
lfs.mkdir(pasta)
lfs.mkdir(trabalho)
local geradas = {}

for i, p in ipairs(pecas) do
  local fim = pecas[i + 1] and pecas[i + 1].inicio - 1 or total
  local nome = string.format("%0" .. digitos .. "d-%s", i, p.modelo)
    .. (p.numero ~= "" and "-" .. p.numero or "")
  local tex = trabalho .. "/" .. nome .. ".tex"
  local f = assert(io.open(tex, "w"))
  f:write("\\documentclass{article}\n\\usepackage{pdfpages}\n\\usepackage{hyperref}\n",
    "\\hypersetup{pdftitle={\\detokenize{", p.titulo, "}}}\n",
    "\\begin{document}\n\\includepdf[pages=", p.inicio, "-", fim, "]{", pdf, "}\n\\end{document}\n")
  f:close()
  local ok = os.execute('lualatex -interaction=batchmode -halt-on-error -output-directory="'
    .. trabalho .. '" "' .. tex .. '"')
  if ok ~= true and ok ~= 0 then falhar("falha ao gerar " .. nome .. ".pdf; veja " .. trabalho .. "/" .. nome .. ".log") end
  geradas[#geradas + 1] = nome .. ".pdf"
  print("separar-pecas: " .. pasta .. "/" .. nome .. ".pdf (págs. " .. p.inicio .. "-" .. fim .. ")")
end

-- Troca a leva: nada em pecas/ muda antes de todas as peças estarem prontas.
for _, nome in ipairs(geradas) do
  if not anteriores[nome] and lfs.attributes(pasta .. "/" .. nome) then
    falhar(pasta .. "/" .. nome .. " já existe e não foi gerado por este script; renomeie-o ou mova-o")
  end
end
for nome in pairs(anteriores) do os.remove(pasta .. "/" .. nome) end
for _, nome in ipairs(geradas) do
  assert(os.rename(trabalho .. "/" .. nome, pasta .. "/" .. nome))
end
local f_novo = assert(io.open(registro, "w"))
f_novo:write("# PDFs gerados por ferramentas/separar-pecas.lua; apagados e refeitos a cada compilação.\n",
  table.concat(geradas, "\n"), "\n")
f_novo:close()

for arquivo in lfs.dir(trabalho) do
  if arquivo ~= "." and arquivo ~= ".." then os.remove(trabalho .. "/" .. arquivo) end
end
lfs.rmdir(trabalho)
