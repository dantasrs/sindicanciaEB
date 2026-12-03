-- Testes da separação do main.pdf em um PDF por peça (issue #48).
-- Compila cada main de teste com latexmk, como o usuário faz, e confere só o
-- que aparece em pecas/: nomes dos arquivos, número de páginas e título.
-- Uso, na raiz do repositório: texlua tests/pecas.test.lua

local falhas = 0

local function compilar(cenario)
  local saida = "build/" .. cenario
  os.execute('rm -rf "' .. saida .. '"')
  lfs.mkdir("build")
  local console = "build/" .. cenario .. "-console.txt"
  local ok = os.execute('latexmk -g -lualatex -interaction=nonstopmode -halt-on-error -outdir="'
    .. saida .. '" tests/' .. cenario .. '/main.tex >"' .. console .. '" 2>&1')
  if ok ~= true and ok ~= 0 then
    local f = io.open(console)
    if f then print(f:read("a")); f:close() end
    error("latexmk falhou para " .. cenario .. "; veja " .. console)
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

local function conferir(cenario, esperado)
  local antes = falhas
  local pasta = compilar(cenario)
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
  if falhas == antes then print("Separação confirmada: " .. cenario) end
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

if falhas > 0 then os.exit(1) end
