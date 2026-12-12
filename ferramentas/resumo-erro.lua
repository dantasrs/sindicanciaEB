-- Resumo em português do erro de uma compilação, lido do registro (compilacao.log ou main.log).
-- Uso: texlua ferramentas/resumo-erro.lua <registro> [caminho-do-registro-a-mostrar]
-- Chamado pelos atalhos de compilação (compilar.sh, compilar.bat) e pelos testes.
-- O texto principal fala a língua de quem usa o programa; o detalhe técnico vem em linha à parte.
local M = {}

local function linhas(texto)
  local t = {}
  for l in (texto:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do t[#t + 1] = l end
  -- O TeX quebra as linhas em 79 colunas; uma linha cheia continua na seguinte (caminhos longos).
  local u = {}
  for _, l in ipairs(t) do
    if #u > 0 and #u[#u].cru >= 79 and not l:match("^%(") and l ~= "" then u[#u].cru = u[#u].cru .. l; u[#u].txt = u[#u].txt .. l
    else u[#u + 1] = { cru = l, txt = l } end
  end
  for i, x in ipairs(u) do t[i] = x.txt end
  for i = #t, #u + 1, -1 do t[i] = nil end
  return t
end

-- Primeira linha "arquivo:linha: mensagem" e suas continuações (a mensagem pode ocupar várias linhas;
-- o TeX quebra as linhas em 79 colunas sem espaço, e as quebras do programa vêm com o prefixo "(sindicancia)").
local function localizar(t)
  for i, l in ipairs(t) do
    local arq, lin, msg = l:match("^(%S+):(%d+): (.*)$")
    if arq and not msg:find("==> Fatal", 1, true) then
      local partes, ant = { msg }, l
      for j = i + 1, #t do
        local c = t[j]
        if c == "" or c:match("^l%.%d") or c:match("^See the ") or c:match("^<") then break end
        local semprefixo = c:gsub("^%(%S+%)%s+", "")
        if #ant >= 79 or ant:match("%s$") then partes[#partes] = partes[#partes] .. semprefixo else partes[#partes + 1] = semprefixo end
        ant = c
      end
      return arq, tonumber(lin), partes, l
    end
  end
end

local function onde(arq, lin)
  arq = arq:match("(modelos/[^/]+)$") or arq:match("(anexos/[^/]+)$") or arq:match("(dados/[^/]+)$") or arq:gsub("^%./", "")
  local peca = arq:match("^modelos/(.+)%.tex$") or arq:match("^anexos/(.+)%.tex$")
  if peca then return ("Peça: %s (arquivo %s, linha %d)."):format(peca, arq, lin) end
  if arq:match("^dados/") then return ("Arquivo de dados: %s, linha %d."):format(arq, lin) end
  return ("Em %s, linha %d."):format(arq, lin)
end

function M.resumir(texto, registro)
  local t = linhas(texto)
  local arq, lin, partes = localizar(t)
  local msg = table.concat(partes or {}, " "):gsub("^Class sindicancia Error:%s*", ""):gsub("^%s+", "")
  local corpo
  local falta = texto:match("File `([^']+)' not found")
  if falta then
    if falta:match("%.[a-z]+$") and not falta:match("%.tex$") then
      corpo = ("Falta um componente do programa (o arquivo %s).\nA pasta do programa parece incompleta: extraia o pacote de novo e tente outra vez."):format(falta)
    else
      corpo = ("Falta o arquivo de dados %s.\nEle deveria estar na pasta entrada do caso. Grave os arquivos do caso de novo pelo assistente e tente outra vez."):format(falta)
    end
  elseif partes and partes[1]:find("Falta o PDF da juntada", 1, true) or (partes and partes[2] and partes[2]:find("Falta o PDF da juntada", 1, true)) then
    local util = {}
    for _, p in ipairs(partes) do
      if p:find("^%(Detalhe") then break end
      p = p:gsub("^Class sindicancia Error:%s*", "")
      if p ~= "" then util[#util + 1] = p end
    end
    corpo = table.concat(util, "\n")
  elseif msg:match("^Campo obrigatorio ausente:") then
    corpo = ("O campo “%s” está vazio e esta peça precisa dele.\nPreencha-o no assistente, grave o caso de novo e dê dois cliques no atalho outra vez."):format(msg:match(":%s*([^%.]+)"))
  elseif msg:match("^Placeholder nao substituido:") then
    corpo = ("O campo “%s” ainda está com o texto de exemplo.\nTroque-o pelo valor real no assistente, grave o caso de novo e dê dois cliques no atalho outra vez."):format(msg:match(":%s*([^%.]+)"))
  elseif msg:match("^Undefined control sequence") then
    corpo = "Um dos arquivos do caso tem um comando que o programa não conhece.\nConfira o arquivo indicado abaixo; se não o alterou à mão, grave os arquivos do caso de novo pelo assistente."
  elseif arq then
    corpo = ("O programa parou com este aviso: %s\nCorrija o dado indicado no assistente, grave o caso de novo e dê dois cliques no atalho outra vez."):format(msg)
  else
    return ("A montagem dos documentos parou, mas não consegui identificar o erro.\n\nRegistro completo: %s\n"):format(registro)
  end
  local saida = { "A montagem dos documentos parou por um erro.", "", corpo }
  saida[#saida + 1] = onde(arq, lin)
  saida[#saida + 1] = ""
  saida[#saida + 1] = "Detalhe técnico: " .. (arq .. ":" .. lin .. ": " .. table.concat(partes, " ")):gsub("%s+", " "):gsub(" $", "")
  saida[#saida + 1] = "Registro completo: " .. registro
  return table.concat(saida, "\n") .. "\n"
end

if arg and arg[0] and arg[0]:match("resumo%-erro%.lua$") then
  local f = io.open(arg[1] or "", "rb")
  if not f then io.stderr:write("Registro não encontrado: " .. tostring(arg[1]) .. "\n"); os.exit(2) end
  local texto = f:read("a"); f:close()
  io.write(M.resumir(texto, arg[2] or arg[1]))
  os.exit(0)
end
return M
