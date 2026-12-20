source("src/apriori_padaria.R", encoding = "UTF-8")

salvar_grafico <- function(compras, regras, arquivo) {
  # O denominador da confiança muda a cada linha, mas a referência é a mesma.
  com_pao <- regras[arules::rhs(regras) %in% "Pão"]
  if (!length(com_pao)) {
    stop("Não há regras com Pão à direita para desenhar.")
  }
  com_pao <- sort(com_pao, by = "confidence", decreasing = FALSE)
  produtos <- labels(arules::lhs(com_pao), setStart = "", setEnd = "")
  medidas <- arules::quality(com_pao)
  totais <- arules::itemFrequency(compras, type = "absolute")
  referencia <- totais["Pão"] / length(compras)

  png(arquivo, width = 1560, height = 720, res = 150)
  on.exit(dev.off())
  tinta <- "#16324A"
  par(mar = c(2.6, 7.5, 5.8, 1.5), las = 1, fg = tinta, col = tinta)
  cores <- ifelse(
    medidas$lift > 1, "#00786E",
    ifelse(medidas$lift < 1, "#AB4B26", "#486380")
  )
  y <- barplot(
    medidas$confidence, names.arg = produtos, horiz = TRUE,
    col = cores, border = NA, axes = FALSE, xlim = c(0, 1.43),
    space = 0.55, xaxs = "i"
  )
  marcas <- seq(0, 1, 0.2)
  axis(1, at = marcas, labels = paste0(100 * marcas, "%"),
       col = "#B7C6D0", col.axis = "#486380", cex.axis = 0.85)
  abline(v = referencia, lty = 2, lwd = 2.5, col = tinta)
  text(0.03, y, sprintf("%.0f%%", 100 * medidas$confidence),
       adj = 0, col = "white", font = 2, cex = 1.1)
  text(1.13, y, paste(medidas$count, "de", totais[produtos]))
  lift <- formatC(medidas$lift, format = "f", digits = 2, decimal.mark = ",")
  text(1.35, y, lift, font = 2)
  mtext(c("Cupons", "Lift"), side = 3, at = c(1.13, 1.35), font = 2, cex = 0.9)
  mtext("Com que frequência a compra também inclui pão?",
        side = 3, line = 3.2, adj = 0, padj = 0, font = 2, cex = 1.35)
  legenda <- sprintf(
    "A linha tracejada indica a frequência geral de pão (%d de %d cupons).",
    totais["Pão"], length(compras)
  )
  mtext(legenda, side = 3, line = 1.6, adj = 0, padj = 0, cex = 0.88,
        col = "#486380")
}

salvar_grafico(compras, regras, "img/regrasAssociacao.png")
