# Índice do manual (doc/sindicanciaEB-manual.tex) no estilo do pacote doc.
$makeindex = 'makeindex -s gind.ist %O -o %D %S';

# latexmk -c também apaga o mapa de peças (<nome>.pecas) gravado pela classe.
$clean_ext = 'pecas';

# Depois de cada compilação bem-sucedida do main.tex, separa o main.pdf em um
# PDF por peça na pasta pecas/. Outros documentos (manual, testes) não disparam.
$success_cmd = 'internal separar_pecas';
sub separar_pecas {
  return 0 unless $root_filename eq 'main' && -e 'ferramentas/separar-pecas.lua';
  my $pdf = $out_dir ? "$out_dir/main.pdf" : 'main.pdf';
  return system('texlua', 'ferramentas/separar-pecas.lua', $pdf);
}
