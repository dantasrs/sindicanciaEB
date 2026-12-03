-- Lista os arquivos de dados/ no apêndice do manual (compilar a partir da raiz).
local arquivos = {}
for f in lfs.dir("dados") do
  if (f:sub(1, 6) == "dados-" or f == "controle-expedientes.tex") and f:sub(-4) == ".tex" then
    table.insert(arquivos, f)
  end
end
assert(#arquivos > 0, "nenhum arquivo em dados/: compile o manual a partir da raiz do repositório")
table.sort(arquivos)
for _, f in ipairs(arquivos) do
  tex.sprint("\\subsection*{\\texttt{dados/" .. f .. "}}")
  tex.sprint("\\addcontentsline{toc}{subsection}{\\texttt{" .. f .. "}}")
  tex.sprint("\\lstinputlisting[language={[LaTeX]TeX}]{dados/" .. f .. "}")
end
