if (!requireNamespace("arules", quietly = TRUE)) {
  stop("Para instalar arules, execute source('environment/installLibs.R').")
}
suppressPackageStartupMessages(library(arules))

# Cada linha é uma compra. Comprar duas unidades de um item conta uma vez.
compras <- read.transactions(
  "dados/compras.txt", format = "basket", sep = ",",
  rm.duplicates = TRUE, encoding = "UTF-8"
)

buscar_regras <- function(compras, suporte = 0.30, confianca = 0.50) {
  # Exatamente dois itens por regra, um de cada lado da seta.
  regras <- apriori(
    compras,
    parameter = list(
      target = "rules", minlen = 2, maxlen = 2,
      support = suporte, confidence = confianca
    ),
    control = list(verbose = FALSE)
  )
  sort(regras, by = "confidence", decreasing = TRUE)
}

cat("Número de compras por produto em", length(compras), "cupons\n")
print(itemFrequency(compras, type = "absolute"))

regras <- buscar_regras(compras)
if (length(regras) > 0) {
  cat("\nRegras em ordem decrescente de confiança\n")
  inspect(regras)
} else {
  message("Nenhuma regra atingiu os limites de suporte e confiança.")
}
