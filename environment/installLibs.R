if (!requireNamespace("arules", quietly = TRUE)) {
  install.packages("arules", repos = "https://cloud.r-project.org")
}

if (!requireNamespace("arules", quietly = TRUE)) {
  stop("Falha ao carregar 'arules'. Confira a versão do R e a instalação.")
}

message("arules disponível na versão ", packageVersion("arules"))
