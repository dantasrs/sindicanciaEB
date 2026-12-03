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

-- Título do PDF como texto UTF-8: desfaz a string hexadecimal (<FEFF...>, que o
-- pdfe devolve sem decodificar) ou os escapes octais e, havendo BOM, o UTF-16BE.
local function titulo_utf8(bruto)
  if not bruto then return nil end
  local s = bruto:match("^FEFF%x*$") and bruto:gsub("%x%x", function(h) return string.char(tonumber(h, 16)) end)
    or bruto:gsub("\\(%d%d?%d?)", function(o) return string.char(tonumber(o, 8)) end)
  if s:sub(1, 2) ~= "\254\255" then return s end
  local u = {}
  for i = 3, #s - 1, 2 do u[#u + 1] = utf8.char(s:byte(i) * 256 + s:byte(i + 1)) end
  return table.concat(u)
end

local function falhar(msg)
  falhas = falhas + 1
  print(msg)
end

local function conferir_pasta(cenario, pasta, esperado)
  local nomes = {}
  for i, e in ipairs(esperado) do nomes[i] = e.nome end
  local achados = arquivos_pdf(pasta)
  if table.concat(achados, " ") ~= table.concat(nomes, " ") then
    falhar(cenario .. ": esperava [" .. table.concat(nomes, " ") .. "], achou ["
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
      falhar(cenario .. "/" .. e.nome .. ": esperava " .. e.paginas .. " página(s), achou " .. paginas)
    end
    if titulo ~= e.titulo then
      falhar(cenario .. "/" .. e.nome .. ": esperava título '" .. e.titulo .. "', achou '" .. tostring(titulo) .. "'")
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
  -- 1ª compilação: o mesmo main do cenário 1 (capa e termo de abertura).
  local pasta = compilar(cenario, "pecas-cenario1", true)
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

-- Script avulso com mapas montados à mão sobre o main.pdf do cenário 1 (2 páginas),
-- para os casos que a classe não produz sozinha. Cada caso roda em build/pecas-script/<caso>.
local function separar(caso, linhas, limpar)
  local dir = "build/pecas-script/" .. caso
  if limpar ~= false then os.execute('rm -rf "' .. dir .. '"') end
  os.execute('mkdir -p "' .. dir .. '"')
  local orig = assert(io.open("build/pecas-cenario1/main.pdf", "rb"))
  local copia = assert(io.open(dir .. "/main.pdf", "wb"))
  copia:write(orig:read("a")); orig:close(); copia:close()
  local mapa = assert(io.open(dir .. "/main.pecas", "w"))
  mapa:write(table.concat(linhas, "\n"), "\n"); mapa:close()
  local erros = dir .. "-stderr.txt"
  local ok = os.execute('texlua ferramentas/separar-pecas.lua "' .. dir .. '/main.pdf" >"'
    .. erros .. '.out" 2>"' .. erros .. '"')
  local f = io.open(erros); local msg = f:read("a"); f:close()
  return ok == true or ok == 0, dir .. "/pecas", msg, dir
end

local function registro(pasta)
  local r = {}
  local f = io.open(pasta .. "/.registro")
  if f then
    for nome in f:lines() do if nome:sub(1, 1) ~= "#" then r[#r + 1] = nome end end
    f:close()
  end
  table.sort(r)
  return table.concat(r, " ")
end

do
  local antes = falhas

  -- Título com caracteres especiais do TeX (inclusive "}" sem par) não quebra o recorte.
  local titulo = "Ofício 50% #1 \\fim } {x"
  local ok, pasta, msg = separar("titulo", { "oficio|1|1|" .. titulo })
  if not ok then falhar("pecas-script/titulo: o recorte falhou: " .. msg)
  else conferir_pasta("pecas-script/titulo", pasta, { { nome = "01-oficio-1.pdf", paginas = 2, titulo = titulo } }) end

  -- Nome com caracteres fora de [%w-] no modelo: o que o script grava ele mesmo apaga depois.
  ok, pasta, msg = separar("nome", { "peca_x|1||A" })
  if not ok then falhar("pecas-script/nome (1ª): " .. msg) end
  ok, pasta, msg = separar("nome", { "outra|1||B" }, false)
  if not ok then falhar("pecas-script/nome (2ª): " .. msg) end
  if msg:find("ignorando") then falhar("pecas-script/nome: registro recusou um nome gravado: " .. msg) end
  local achados = table.concat(arquivos_pdf(pasta), " ")
  if achados ~= "01-outra.pdf" then falhar("pecas-script/nome: esperava [01-outra.pdf], achou [" .. achados .. "]") end

  -- Duas peças na mesma página: erro claro e pecas/ nem é criada.
  ok, pasta, msg = separar("mesma-pagina", { "capa|1||Capa", "termo-abertura|1||Termo" })
  if ok then falhar("pecas-script/mesma-pagina: o script aceitou intervalo invertido") end
  if not msg:find("mesma página") then falhar("pecas-script/mesma-pagina: mensagem sem 'mesma página': " .. msg) end
  if lfs.attributes(pasta) then falhar("pecas-script/mesma-pagina: pecas/ foi criada") end

  -- Colisão com arquivo do usuário: pecas/ fica exatamente como estava.
  local dir = "build/pecas-script/colisao"
  os.execute('rm -rf "' .. dir .. '"; mkdir -p "' .. dir .. '/pecas"')
  local f = assert(io.open(dir .. "/pecas/01-capa.pdf", "w")); f:write("do usuário"); f:close()
  local foto = retrato(dir .. "/pecas")
  ok, pasta, msg = separar("colisao", { "capa|1||Capa" }, false)
  if ok then falhar("pecas-script/colisao: o script aceitou a colisão") end
  if retrato(pasta) ~= foto then falhar("pecas-script/colisao: pecas/ foi alterada: " .. retrato(pasta)) end

  -- Remoção que falha (o PDF antigo virou pasta, como um arquivo preso no Windows):
  -- nada novo é movido e o registro continua listando o que ficou em pecas/.
  ok, pasta = separar("remocao", { "capa|1||Capa", "termo-abertura|2||Termo" })
  if not ok then falhar("pecas-script/remocao (1ª) falhou") end
  os.remove(pasta .. "/01-capa.pdf")
  lfs.mkdir(pasta .. "/01-capa.pdf")
  f = assert(io.open(pasta .. "/01-capa.pdf/preso", "w")); f:write("x"); f:close()
  ok, pasta, msg = separar("remocao", { "termo-abertura|1||Termo" }, false)
  if ok then falhar("pecas-script/remocao: o script ignorou a falha ao apagar") end
  achados = table.concat(arquivos_pdf(pasta), " ")
  if achados ~= "01-capa.pdf" then falhar("pecas-script/remocao: esperava [01-capa.pdf], achou [" .. achados .. "]") end
  if registro(pasta) ~= "01-capa.pdf" then falhar("pecas-script/remocao: registro [" .. registro(pasta) .. "] não bate com pecas/") end

  if falhas == antes then print("Separação confirmada: pecas-script") end
end

-- Peça cujo modelo não declara marcador: não entra no mapa, mas a classe avisa no log.
do
  compilar("pecas-sem-marcador", "pecas-sem-marcador", true)
  local f = assert(io.open("build/pecas-sem-marcador/main.log"))
  local log = f:read("a"); f:close()
  if not log:find("sem marcador", 1, true) then falhar("pecas-sem-marcador: a classe não avisou da peça sem marcador")
  else print("Aviso confirmado: pecas-sem-marcador") end
end

if falhas > 0 then os.exit(1) end
