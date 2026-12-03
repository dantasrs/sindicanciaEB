-- Testes da separação do main.pdf em um PDF por peça (issue #48).
-- Compila cada main de teste com latexmk, como o usuário faz, e confere só o
-- que aparece em pecas/: nomes dos arquivos, número de páginas e título.
-- Uso, na raiz do repositório: texlua tests/pecas.test.lua

local falhas = 0

-- Compila tests/<fonte>/main.tex em build/<cenario>; só limpa a saída se pedido,
-- para que etapas seguintes recompilem sobre a mesma pecas/.
local function compilar(cenario, fonte, limpar, deve_falhar)
  local saida = "build/" .. cenario
  if limpar then os.execute('rm -rf "' .. saida .. '"') end
  lfs.mkdir("build")
  local console = "build/" .. cenario .. "-console.txt"
  local ok = os.execute('latexmk -g -lualatex -interaction=nonstopmode -halt-on-error -outdir="'
    .. saida .. '" tests/' .. fonte .. '/main.tex >"' .. console .. '" 2>&1')
  ok = ok == true or ok == 0
  if ok == not not deve_falhar then
    local f = io.open(console)
    if f then print(f:read("a")); f:close() end
    error("latexmk " .. (ok and "aceitou" or "falhou para") .. " " .. fonte .. "; veja " .. console)
  end
  return saida .. "/pecas"
end

local function arquivos_pdf(pasta)
  local lista = {}
  if lfs.attributes(pasta, "mode") == "directory" then
    for nome in lfs.dir(pasta) do
      if nome:match("%.pdf$") then lista[#lista + 1] = nome end
    end
  end
  table.sort(lista)
  return lista
end

-- Título do PDF como texto UTF-8: desfaz os escapes octais e, havendo BOM, o UTF-16BE.
local function titulo_utf8(bruto)
  if not bruto then return nil end
  local s = bruto:gsub("\\(%d%d?%d?)", function(o) return string.char(tonumber(o, 8)) end)
  if s:sub(1, 2) ~= "\254\255" then return s end
  local u = {}
  for i = 3, #s - 1, 2 do u[#u + 1] = utf8.char(s:byte(i) * 256 + s:byte(i + 1)) end
  return table.concat(u)
end

local function conferir_pasta(cenario, pasta, esperado)
  local nomes = {}
  for i, e in ipairs(esperado) do nomes[i] = e.nome end
  local achados = arquivos_pdf(pasta)
  if table.concat(achados, " ") ~= table.concat(nomes, " ") then
    falhas = falhas + 1
    print(cenario .. ": esperava [" .. table.concat(nomes, " ") .. "], achou ["
      .. table.concat(achados, " ") .. "]")
    return
  end
  for _, e in ipairs(esperado) do
    local doc = pdfe.open(pasta .. "/" .. e.nome)
    local paginas = pdfe.getnofpages(doc)
    local info = pdfe.getinfo(doc)
    local titulo = titulo_utf8(info and info.Title)
    pdfe.close(doc)
    if paginas ~= e.paginas then
      falhas = falhas + 1
      print(cenario .. "/" .. e.nome .. ": esperava " .. e.paginas .. " página(s), achou " .. paginas)
    end
    if titulo ~= e.titulo then
      falhas = falhas + 1
      print(cenario .. "/" .. e.nome .. ": esperava título '" .. e.titulo .. "', achou '" .. tostring(titulo) .. "'")
    end
  end
end

local function conferir(cenario, esperado)
  local antes = falhas
  conferir_pasta(cenario, compilar(cenario, cenario, true), esperado)
  if falhas == antes then print("Separação confirmada: " .. cenario) end
end

-- Nome, tamanho e data de cada arquivo da pasta (inclusive ocultos), para comparar antes/depois.
local function retrato(pasta)
  local r = {}
  for nome in lfs.dir(pasta) do
    local a = lfs.attributes(pasta .. "/" .. nome)
    if nome ~= "." and nome ~= ".." then r[#r + 1] = nome .. ":" .. a.size .. ":" .. a.modification end
  end
  table.sort(r)
  return table.concat(r, " ")
end

local function falhar(msg)
  falhas = falhas + 1
  print(msg)
end

conferir("pecas-cenario1", {
  { nome = "01-capa.pdf", paginas = 1, titulo = "Capa - Autos de Sindicância" },
  { nome = "02-termo-abertura.pdf", paginas = 1, titulo = "Termo de Abertura" },
})

-- Cada juntada: 1 página do termo + as 3 de documentos/docjuntada1.pdf.
conferir("pecas-cenario2", {
  { nome = "01-juntada-1.pdf", paginas = 4, titulo = "Juntada 1" },
  { nome = "02-juntada-2.pdf", paginas = 4, titulo = "Juntada 2" },
  { nome = "03-matriz-responsabilizacao.pdf", paginas = 1, titulo = "Matriz de Responsabilização" },
})

-- Cenário 3 (#51): recompilar sem a capa apaga só o que o script gerou antes;
-- uma compilação com falha não mexe em pecas/.
do
  local cenario, antes = "pecas-cenario3", falhas
  local pasta = compilar(cenario, cenario .. "/1-com-capa", true)
  conferir_pasta(cenario .. " (1ª)", pasta, {
    { nome = "01-capa.pdf", paginas = 1, titulo = "Capa - Autos de Sindicância" },
    { nome = "02-termo-abertura.pdf", paginas = 1, titulo = "Termo de Abertura" },
  })
  -- Arquivo do usuário: uma cópia da capa com outro nome, que o script não gerou.
  local orig = assert(io.open(pasta .. "/01-capa.pdf", "rb"))
  local copia = assert(io.open(pasta .. "/meu-documento.pdf", "wb"))
  copia:write(orig:read("a")); orig:close(); copia:close()

  compilar(cenario, cenario .. "/2-sem-capa")
  conferir_pasta(cenario .. " (2ª)", pasta, {
    { nome = "01-termo-abertura.pdf", paginas = 1, titulo = "Termo de Abertura" },
    { nome = "meu-documento.pdf", paginas = 1, titulo = "Capa - Autos de Sindicância" },
  })

  local foto = retrato(pasta)
  compilar(cenario, cenario .. "/3-falha", false, true)
  if retrato(pasta) ~= foto then falhar(cenario .. ": a compilação com falha alterou pecas/") end
  if falhas == antes then print("Separação confirmada: " .. cenario) end
end

if falhas > 0 then os.exit(1) end
