-- Separa o PDF dos autos em um PDF por peça, na pasta pecas/ ao lado dele.
-- Uso, na raiz do projeto, depois de compilar: texlua ferramentas/separar-pecas.lua [main.pdf]
-- Com --geradas (atalho da pasta do caso), as peças saem direto na pasta do main.pdf, com nome
-- <ordem>_<tipo>[_<número>].pdf (sem nome de pessoas), e nunca em uma pasta chamada assinadas.
-- O .latexmkrc chama este script sozinho após cada compilação bem-sucedida do main.tex.
--
-- Lê o mapa <nome>.pecas que a classe grava ao lado do PDF (uma linha
-- "modelo|página inicial|número|título" por peça) e extrai as páginas de cada
-- peça com pdfpages, gravando o título nos metadados. A peça termina na página
-- anterior ao início da seguinte, ou na última página do PDF; assim a juntada
-- leva junto as páginas do documento juntado. Nome: <ordem>-<modelo>[-<número>].pdf,
-- com o número só nas peças repetíveis.
--
-- Em pecas/.registro guarda a lista dos PDFs que ele próprio gerou; arquivos do
-- usuário em pecas/ nunca são tocados. Todas as peças são geradas antes na pasta
-- de trabalho <nome>.recorte/, fora de pecas/. Se o mapa for inválido, um recorte
-- falhar ou um nome novo colidir com arquivo do usuário, pecas/ não é criada nem
-- alterada (a pasta de trabalho fica, com o .log, para diagnóstico). Na troca,
-- apaga os PDFs do registro anterior e para se algum não puder ser apagado (ex.
-- aberto no leitor, no Windows), antes de mover qualquer PDF novo; depois move
-- os novos um a um. O registro é regravado a cada passo e lista sempre o que
-- de fato está em pecas/, mesmo que a troca pare no meio.

local pdf = arg[1] or "main.pdf"
local base = pdf:gsub("%.pdf$", "")
local geradas = arg[2] == "--geradas"
local pasta = (pdf:match("^(.*)/[^/]*$") or ".") .. (geradas and "" or "/pecas")
local trabalho = base .. ".recorte"

local function falhar(msg)
  io.stderr:write("separar-pecas: " .. msg .. "\n")
  os.exit(1)
end

if pasta:match("assinadas/?$") then falhar("a pasta assinadas nunca recebe arquivos gerados") end

local mapa = io.open(base .. ".pecas", "r")
if not mapa then falhar("mapa " .. base .. ".pecas não encontrado; compile o documento antes") end
local pecas = {}
for linha in mapa:lines() do
  local modelo, inicio, numero, titulo = linha:match("^([^|]+)|(%d+)|([^|]*)|(.*)$")
  if modelo then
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
  return nome:match("^[%w][%w%-_]*%.pdf$") ~= nil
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

-- Título como string hexadecimal UTF-16BE do PDF: nenhum caractere do título passa
-- pelo TeX, então "}", "%", "#" ou "\\" vindos dos dados não quebram o recorte.
local function titulo_pdf(titulo)
  local hex = { "<FEFF" }
  for _, c in utf8.codes(titulo, true) do
    if c > 0xFFFF then
      c = c - 0x10000
      hex[#hex + 1] = string.format("%04X%04X", 0xD800 + (c >> 10), 0xDC00 + (c & 0x3FF))
    else
      hex[#hex + 1] = string.format("%04X", c)
    end
  end
  return table.concat(hex) .. ">"
end

local digitos = #pecas > 99 and 3 or 2
for i, p in ipairs(pecas) do
  -- modelo e número viram só letras, dígitos e hífen, o mesmo que nome_seguro aceita
  local sep = geradas and "_" or "-"
  p.nome = string.format("%0" .. digitos .. "d" .. sep .. "%s", i, p.modelo:gsub("[^%w-]+", "-"):gsub("-", sep))
    .. (p.numero ~= "" and sep .. p.numero:gsub("[^%w-]+", "-") or "")
  if not nome_seguro(p.nome .. ".pdf") then falhar("nome de peça inválido: " .. p.nome .. ".pdf") end
  p.fim = pecas[i + 1] and pecas[i + 1].inicio - 1 or total
  if p.fim < p.inicio or p.inicio < 1 then
    falhar(string.format("a peça %s começa na página %d, na mesma página da peça seguinte ou depois dela; "
      .. "cada \\GerarDocumento precisa começar em página nova (verifique \\newpage/\\clearpage no main.tex)",
      p.nome, p.inicio))
  end
end

lfs.mkdir(trabalho)
local geradas = {}

for _, p in ipairs(pecas) do
  local nome, fim = p.nome, p.fim
  local tex = trabalho .. "/" .. nome .. ".tex"
  local f = assert(io.open(tex, "w"))
  f:write("\\documentclass{article}\n\\usepackage{pdfpages}\n",
    "\\directlua{pdf.setinfo(\"/Title ", titulo_pdf(p.titulo), "\")}\n",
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

local function gravar_registro(nomes)
  table.sort(nomes)
  local f = assert(io.open(registro, "w"))
  f:write("# PDFs gerados por ferramentas/separar-pecas.lua; apagados e refeitos a cada compilação.\n",
    table.concat(nomes, "\n"), "\n")
  f:close()
end

local presos = {}
for nome in pairs(anteriores) do
  local caminho = pasta .. "/" .. nome
  os.remove(caminho)
  if lfs.attributes(caminho) then presos[#presos + 1] = nome end
end
if #presos > 0 then
  gravar_registro(presos)
  falhar("não foi possível apagar " .. pasta .. "/" .. table.concat(presos, ", " .. pasta .. "/")
    .. " (aberto em outro programa?); feche-o e compile de novo. Nenhum PDF novo foi movido")
end

lfs.mkdir(pasta)
local movidas = {}
gravar_registro(movidas)
for _, nome in ipairs(geradas) do
  local ok, erro = os.rename(trabalho .. "/" .. nome, pasta .. "/" .. nome)
  if not ok then falhar("não foi possível mover " .. nome .. " para " .. pasta .. ": " .. tostring(erro)) end
  movidas[#movidas + 1] = nome
  gravar_registro(movidas)
end

for arquivo in lfs.dir(trabalho) do
  if arquivo ~= "." and arquivo ~= ".." then os.remove(trabalho .. "/" .. arquivo) end
end
lfs.rmdir(trabalho)
