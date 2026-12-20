options(warn = 2)
source("src/apriori_padaria.R", encoding = "UTF-8")

itens <- as(compras, "matrix")
stopifnot(
  length(compras) == 10,
  sum(itens[, "Pão"]) == 8,
  length(regras) == 5,
  all(size(lhs(regras)) == 1),
  all(size(rhs(regras)) == 1),
  !is.unsorted(-quality(regras)$confidence)
)

# Confira cada regra contando diretamente os cupons, sem depender da ordem.
origem <- labels(lhs(regras), setStart = "", setEnd = "")
destino <- labels(rhs(regras), setStart = "", setEnd = "")
medidas <- quality(regras)
for (i in seq_along(regras)) {
  a <- itens[, origem[i]]
  b <- itens[, destino[i]]
  juntos <- sum(a & b)
  confianca <- juntos / sum(a)
  stopifnot(
    medidas$count[i] == juntos,
    medidas$support[i] == juntos / nrow(itens),
    medidas$confidence[i] == confianca,
    isTRUE(all.equal(medidas$lift[i], confianca / mean(b)))
  )
}

# A regra Pão → Leite entra no resultado com o limite de 3/8.
rotulos <- function(x) labels(x, setStart = "", setEnd = "", ruleSep = " → ")
novas_regras <- buscar_regras(compras, confianca = 0.375)
stopifnot(
  setequal(rotulos(regras), c(
    "Manteiga → Pão", "Café → Pão", "Pão → Manteiga",
    "Leite → Pão", "Pão → Café"
  )),
  identical(setdiff(rotulos(novas_regras), rotulos(regras)), "Pão → Leite"),
  length(buscar_regras(compras, suporte = 0.60)) == 0
)

cat("\nTestes de regras, métricas e limites concluídos com sucesso.\n")
