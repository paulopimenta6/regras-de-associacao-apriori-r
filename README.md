# Regras de associação com Apriori em R

**Quem compra café também leva pão?** Em uma padaria fictícia, 4 das 5 compras com café incluem pão. Parece uma associação forte, até contarmos quantas compras levam pão no total. São 8 de 10, os mesmos 80%.

O exemplo usa o algoritmo Apriori para descobrir quais produtos aparecem juntos. Com apenas [dez cupons](dados/compras.txt), dá para conferir cada resultado à mão.

![Frequência de pão nas compras com manteiga (100%), café (80%) e leite (60%). A frequência geral é 80%.](img/regrasAssociacao.png)

## Como executar

Abra [regrasAssociacao01.Rproj](regrasAssociacao01.Rproj) no RStudio e rode no console do R. O [instalador](environment/installLibs.R) só instala o pacote `arules` se ele estiver ausente.

```r
source("environment/installLibs.R")
source("src/apriori_padaria.R")
```

Pelo terminal, use os comandos abaixo na raiz do projeto.

```bash
Rscript environment/installLibs.R
Rscript src/apriori_padaria.R
```

O exemplo foi testado com R 4.6.2 e as versões 1.7.14 e 1.7.15 do `arules`. Ambas requerem R 4.5.0 ou posterior.

## Como ler uma regra

Em **Manteiga → Pão**, olhamos os cupons com manteiga e perguntamos quantos também têm pão. A seta indica qual grupo usamos para a comparação. Ela não indica a ordem em que os itens foram comprados.

No [arquivo de compras](dados/compras.txt), cada linha representa um cupom. Os cupons 1, 3, 4, 7 e 8 têm manteiga. Todos os cinco têm pão.

| Medida | Pergunta | Cálculo para Manteiga → Pão |
| --- | --- | --- |
| Suporte | Qual fração de todos os cupons contém os dois produtos? | 5 / 10 = **50%** |
| Confiança | Entre os cupons com manteiga, qual fração contém pão? | 5 / 5 = **100%** |
| Lift | Como a confiança se compara à frequência geral de pão? | 1,00 / 0,80 = **1,25** |

Se invertermos a seta, **Pão → Manteiga** tem confiança de **62,5%**. Agora contamos os mesmos 5 cupons entre os 8 que têm pão. O suporte e o lift continuam iguais.

## As cinco regras encontradas

O [script](src/apriori_padaria.R) pede ao Apriori um produto de cada lado da seta (`minlen = 2` e `maxlen = 2`). O par precisa aparecer em pelo menos 3 dos 10 cupons (suporte de 30%). Entre as compras com o primeiro produto, pelo menos metade deve conter o segundo (confiança de 50%).

| Regra | Cupons com ambos | Suporte | Confiança | Lift |
| --- | ---: | ---: | ---: | ---: |
| Manteiga → Pão | 5 | 50% | 100% | 1,25 |
| Café → Pão | 4 | 40% | 80% | 1,00 |
| Pão → Manteiga | 5 | 50% | 62,5% | 1,25 |
| Leite → Pão | 3 | 30% | 60% | 0,75 |
| Pão → Café | 4 | 40% | 50% | 1,00 |

Use os 80% de frequência geral do pão como referência para ler o gráfico.

- **Com manteiga**, o pão aparece mais vezes que a média (100%, lift de 1,25).
- **Com café**, a frequência permanece igual (80%, lift de 1,00).
- **Com leite**, ela cai para 60% (lift de 0,75).

São dez compras fictícias. Mesmo 100% de confiança nessa amostra não garante o resultado da próxima compra nem demonstra causa e efeito.

## Experimente mudar a confiança mínima

Por que **Leite → Pão** aparece na tabela e **Pão → Leite** fica de fora? Dos 8 cupons com pão, 3 têm leite. A confiança de 3 / 8 = 37,5% fica abaixo do limite de 50%.

Depois de executar o exemplo no R, reduza o limite e inspecione apenas as regras que começam com pão.

```r
novas_regras <- buscar_regras(compras, confianca = 0.375)
inspect(subset(novas_regras, lhs %in% "Pão"))
```

Agora aparecem três regras com pão à esquerda, incluindo **Pão → Leite**. Para consultar as regras com pão à direita, troque `lhs` por `rhs`.

## Gráficos e testes

Para recriar o gráfico acima e conferir as métricas por contagem direta dos cupons, execute na raiz do projeto.

```bash
Rscript src/grafico.R
Rscript tests/test_apriori.R
```

Para explorar as cinco regras em um grafo no RStudio, instale o pacote opcional `arulesViz` uma vez e use o objeto `regras` do exemplo.

```r
install.packages("arulesViz", repos = "https://cloud.r-project.org")
library(arulesViz)
plot(regras, method = "graph")
```

## Referências

- Rakesh Agrawal e Ramakrishnan Srikant (1994). [Fast Algorithms for Mining Association Rules](https://www.vldb.org/conf/1994/P487.PDF). VLDB, p. 487–499.
- [Pacote arules no CRAN](https://cran.r-project.org/package=arules).
- [Pacote arulesViz no CRAN](https://cran.r-project.org/package=arulesViz).
