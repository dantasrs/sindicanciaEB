#!/usr/bin/perl
# Atualiza ferramentas/navegador-fixo.txt com a última release de cada repositório do ungoogled-chromium.
# Escrito por fonte: cada alvo tem o seu repositório e o seu padrão de nome de arquivo (não serve para outra variante).
# Uso: perl ferramentas/atualizar-navegador.pl [--arquivo F] [--api DIR] [--arquivos DIR]
#   --api DIR       lê <alvo>.json (resposta de releases/latest) em vez de consultar o GitHub (testes)
#   --arquivos DIR  pega os binários em DIR, pelo nome do arquivo, em vez de baixar (testes)
# Alvo sem o arquivo na release: mantém a linha anterior e avisa. Hash que não bate com o digest: mantém e sai com 1.
use strict; use warnings;
use JSON::PP; use Digest::SHA; use File::Temp qw(tempdir); use File::Copy qw(copy);
use Getopt::Long; use File::Basename qw(basename);

my $base = 'https://api.github.com/repos/ungoogled-software';
my %fonte = (
  'linux-x64'   => { repo => 'ungoogled-chromium-portablelinux', nome => qr/-x86_64_linux\.tar\.xz$/ },
  'windows-x64' => { repo => 'ungoogled-chromium-windows',       nome => qr/_windows_x64\.zip$/ },
  'macos-x64'   => { repo => 'ungoogled-chromium-macos',         nome => qr/_x86_64-macos\.dmg$/ },
);
my ($arquivo, $api, $arquivos) = ('ferramentas/navegador-fixo.txt');
GetOptions('arquivo=s' => \$arquivo, 'api=s' => \$api, 'arquivos=s' => \$arquivos) or exit 2;

sub ler { my $f = shift; open my $h, '<', $f or die "Não abri $f: $!\n"; local $/; <$h> }
sub release {
  my $alvo = shift;
  return decode_json(ler("$api/$alvo.json")) if $api;
  my @h = ('-H', 'Accept: application/vnd.github+json');
  push @h, '-H', "Authorization: Bearer $ENV{GITHUB_TOKEN}" if $ENV{GITHUB_TOKEN};
  open my $p, '-|', 'curl', '-fsSL', @h, "$base/$fonte{$alvo}{repo}/releases/latest" or die "curl: $!\n";
  local $/; my $j = <$p>; close $p or die "Falha ao consultar $alvo\n";
  decode_json($j);
}
sub sha256 {
  my ($url, $nome, $tmp) = @_;
  my $f = "$tmp/$nome";
  if ($arquivos) { copy("$arquivos/$nome", $f) or die "Falta $arquivos/$nome\n" }
  elsif (system('curl', '-fsSL', '-o', $f, '--', $url) != 0) { die "Falha ao baixar $url\n" }
  Digest::SHA->new(256)->addfile($f)->hexdigest;
}

my (@cab, %linha, @ordem);
for (split /\n/, ler($arquivo)) {
  if (/^\s*(#|$)/) { push @cab, $_; next }
  my @c = split ' ', $_; $linha{$c[0]} = \@c; push @ordem, $c[0];
}
my ($erro, $mudou) = (0, 0);
my $tmp = tempdir(CLEANUP => 1);
for my $alvo (@ordem) {
  my $f = $fonte{$alvo} or do { warn "::warning ::Alvo sem fonte conhecida: $alvo\n"; next };
  my $r = eval { release($alvo) } or do { warn "::warning ::Sem resposta para $alvo: $@"; next };
  my ($a) = grep { $_->{name} =~ $f->{nome} } @{ $r->{assets} || [] };
  unless ($a) { warn "::warning ::A release $r->{tag_name} não tem o arquivo de $alvo; mantida a versão anterior.\n"; next }
  my ($tag, $url) = ($r->{tag_name} // '', $a->{browser_download_url} // '');
  # Dados da API entram num arquivo que o pacote usa e num caminho de disco: só formatos esperados passam.
  unless ($tag =~ /^[\w.\-]+$/ && $url =~ m{^https://github\.com/ungoogled-software/\S+$}) {
    warn "::error ::$alvo: tag ou endereço fora do formato esperado (tag '$tag'); mantida a versão anterior.\n"; $erro = 1; next;
  }
  $a->{name} = basename($a->{name});
  my $ant = $linha{$alvo};
  next if $ant->[1] eq $tag && $ant->[3] eq $url;
  my $soma = eval { sha256($url, $a->{name}, $tmp) };
  unlink "$tmp/$a->{name}";
  unless (defined $soma) { warn "::error ::$alvo: $@"; $erro = 1; next }
  (my $dig = $a->{digest} // '') =~ s/^sha256://;
  if ($dig ne '' && lc $dig ne $soma) { warn "::error ::$alvo: o sha256 calculado ($soma) difere do digest do GitHub ($dig); mantida a versão anterior.\n"; $erro = 1; next }
  warn "::warning ::$alvo: a release não informa digest; vale só o hash calculado.\n" if $dig eq '';
  print "$alvo: $ant->[1] -> $tag\n";
  $linha{$alvo} = [$alvo, $tag, $soma, $url]; $mudou = 1;
}
if ($mudou) {
  open my $o, '>', $arquivo or die "Não gravei $arquivo: $!\n";
  print $o "$_\n" for @cab; print $o join(' ', @{ $linha{$_} }), "\n" for @ordem;
  close $o;
} else { print "Sem mudanças.\n" }
exit $erro;
