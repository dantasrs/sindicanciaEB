# Documentação de domínio

Como as skills devem usar a documentação de domínio deste repositório ao explorar o código.

## Antes de explorar, leia

- **`docs/GLOSSARIO.md`**: o glossário do projeto, em português. Ele faz o papel do `GLOSSARY.md` das skills: cada termo da EB10-IG-09.001 e da EB10-IG-13.002, com a citação da norma e o comando LaTeX correspondente.
- **`docs/adr/`**: leia os ADRs que tocam a área em que vai trabalhar. Eles registram as interpretações de trechos ambíguos da norma (por exemplo, o termo inicial do prazo, o texto exemplificativo dos anexos e os anexos da 13.002).
- **`docs/CONFORMIDADE-EB10-IG-09.001.md`**: o mapa de conformidade, com o que a classe valida e o que fica para conferência humana.

Se algum desses arquivos não existir, **siga em frente sem comentar**. A skill `/domain-modeling` cria esses arquivos quando um termo ou uma decisão for de fato resolvido.

## Estrutura

Contexto único:

```
/
├── docs/GLOSSARIO.md
├── docs/adr/
│   ├── 0001-termo-inicial-prazo-sindicancia.md
│   └── ...
├── sindicancia.cls
└── modelos/
```

## Use o vocabulário do glossário

Quando o seu texto citar um conceito do domínio (título de issue, proposta de refatoração, hipótese, nome de teste), use o termo como está em `docs/GLOSSARIO.md`, que segue a norma (por exemplo, "sindicante", "sindicado", "notificação prévia", "Matriz de Responsabilização"). Não troque por sinônimos.

Se o conceito ainda não estiver no glossário, é um sinal: ou você está inventando um termo que o projeto não usa (reconsidere), ou há uma lacuna real (anote-a para o `/domain-modeling`).

## Sinalize conflito com ADR

Se o seu texto contradisser um ADR existente, diga isso explicitamente em vez de sobrescrevê-lo em silêncio:

> _Contradiz o ADR 0001 (termo inicial do prazo), mas vale reabrir porque…_
