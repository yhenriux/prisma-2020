# prisma2020R

**Ferramentas em R para documentar revisões sistemáticas de acordo com o PRISMA 2020.**

O pacote cria checklists editáveis para o PRISMA 2020 e para o PRISMA 2020 for
Abstracts, registra fontes e estratégias de busca, organiza decisões de triagem,
valida a aritmética dos estágios de seleção e exporta um fluxograma em Mermaid.

Ele foi pensado como uma ferramenta aberta de rastreabilidade. O pacote ajuda a
relatar o que a equipe fez; não toma decisões de elegibilidade, não avalia a
qualidade científica de uma revisão e não emite certificação de conformidade.
Os registros precisam corresponder a buscas, leituras e decisões realmente
realizadas.

## Instalação

```r
install.packages("remotes")
remotes::install_github("yhenriux/prisma-2020")
library(prisma2020R)
```

Requer R 4.1.0 ou superior. O núcleo usa apenas pacotes distribuídos com R.

## Início rápido

### Checklist do manuscrito

```r
checklist <- prisma_checklist("all")
checklist <- prisma_checklist_mark(
  checklist,
  item_id = "PRISMA 2020:6",
  status = "reported",
  location = "Métodos, seção 2.2",
  evidence_note = "Bases, plataformas e datas da última busca estão descritas."
)

prisma_checklist_validate(checklist)
prisma_checklist_export(checklist, "prisma-checklist.csv", format = "csv")
prisma_checklist_export(checklist, "prisma-checklist.md", format = "markdown")
```

Os estados são `not_started`, `in_progress`, `reported` e `not_applicable`.
Quando as duas checklists são carregadas, use o `entry_id` qualificado, como
`PRISMA 2020:6` ou `PRISMA 2020 for Abstracts:6`, pois os números se repetem.
Itens marcados como não aplicáveis exigem uma justificativa. A função
`prisma_checklist("main")` retorna os itens e subitens da checklist principal;
`prisma_checklist("abstract")` retorna os 12 itens do resumo.

### Registro das buscas e triagem

```r
search_log <- prisma_search_template(n = 3)
screening <- prisma_screening_template(
  record_ids = c("rec-001", "rec-002"),
  reviewers = c("R1", "R2")
)
```

Preencha e preserve esses arquivos com os dados originais da execução. O
validador de triagem sinaliza registros sem dupla avaliação e divergências; a
resolução permanece documentada pela equipe.

```r
prisma_screening_validate(screening, require_complete = TRUE, require_dual = TRUE)
adjudication <- prisma_adjudication_template(screening)
```

### Fluxograma

```r
flow <- prisma_flow(
  databases = 510,
  registers = 0,
  other_sources = 12,
  duplicates = 41,
  removed_by_automation = 0,
  other_removed = 0,
  records_excluded = 390,
  reports_not_retrieved = 8,
  full_text_exclusions = data.frame(
    reason = c("População/contexto fora do escopo", "Tipo de publicação inelegível"),
    n = c(42, 15)
  ),
  studies_included = 26,
  reports_included = 26
)

prisma_flow_validate(flow)
prisma_flow_export(flow, "prisma-flow.mmd")
```

Os números acima são apenas didáticos. A função interrompe a execução quando
as contagens não fecham. Registros, relatórios e estudos são contados em campos
separados; um estudo pode ter mais de um relatório. O arquivo `.mmd` pode ser
visualizado no GitHub e convertido por ferramentas compatíveis com Mermaid.

## O que o pacote cobre

| Área | Recurso |
|---|---|
| Relato | Itens e subitens da checklist principal e checklist de resumo |
| Busca | Modelo para fonte, plataforma, data, consulta completa, filtros, arquivo exportado e hash |
| Seleção | Modelo de decisões por registro, etapa e revisor, com sinalização de divergências |
| Fluxograma | Contagens por fonte e etapa, motivos de exclusão em texto integral, validação aritmética e exportação Mermaid |
| Auditoria | Localização no manuscrito, notas de evidência, estado, revisor e arquivos de busca |

## Limites

- PRISMA 2020 é uma diretriz de relato. Preencher uma checklist não demonstra
  que o método foi adequado nem que os resultados são válidos.
- O pacote não executa buscas bibliográficas, não baixa PDFs, não decide
  elegibilidade e não produz avaliação de risco de viés ou síntese temática.
- A validação aritmética confirma que os totais informados fecham entre si.
  Ela não confirma que os valores correspondem ao histórico real da revisão.
- Dupla triagem, adjudicação, extração de dados, avaliação metodológica e
  interpretação substantiva precisam ser feitas e documentadas pela equipe.
- O fluxograma Mermaid é uma representação editável. Confira se a versão final
  atende à revista, ao tipo de revisão e à configuração de fontes usadas.
- A checklist para revisões de intervenções pode exigir adaptação a outros
  tipos de síntese e diretrizes complementares. PRISMA-ScR, PRISMA-S e outras
  extensões têm escopos próprios.
- O PRISMA Executive lista uma atualização parcial sobre uso de IA no processo
  de revisão entre os trabalhos em desenvolvimento. O pacote registra campos
  de automação e apoio computacional, mas não se apresenta como implementação
  dessa atualização.

## Reprodutibilidade recomendada

1. Guarde arquivos brutos exportados por cada fonte sem sobrescrevê-los.
2. Registre consulta completa, plataforma, filtros, data, total e hash de cada
   exportação.
3. Use IDs persistentes para relacionar registros, relatórios e estudos.
4. Preserve decisões individuais dos revisores e documente adjudicações.
5. Atualize o fluxograma a partir das contagens reconciliadas com esses dados.
6. Complete a checklist indicando seção/página e evidência verificável.
7. Revise o manuscrito e os suplementos com os autores antes da submissão.

## Citação e licença

O código é distribuído sob MIT. Os textos das checklists são adaptados de
materiais PRISMA distribuídos sob CC BY 4.0; a atribuição completa está em
[`LICENSE.md`](LICENSE.md). O projeto é independente e não é endossado,
certificado ou mantido pelo PRISMA Executive.

Se usar o pacote em pesquisa, cite o repositório e o artigo PRISMA 2020:

> Page MJ, McKenzie JE, Bossuyt PM, Boutron I, Hoffmann TC, Mulrow CD, et al.
> The PRISMA 2020 statement: an updated guideline for reporting systematic
> reviews. BMJ. 2021;372:n71. doi:10.1136/bmj.n71.

## Contribuições

Veja [`CONTRIBUTING.md`](CONTRIBUTING.md). Sugestões para novas extensões,
formatos de exportação e traduções são bem-vindas. O texto oficial em inglês é
mantido junto dos links para a fonte; traduções devem ser identificadas como
traduções de apoio e não como tradução oficial do PRISMA.
