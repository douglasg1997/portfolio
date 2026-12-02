# ==============================================================================
# Mapa de Vulneráveis em Alagamento | gerador da DEMONSTRAÇÃO (dados 100% fictícios)
# ------------------------------------------------------------------------------
# Este script NÃO lê nenhum banco de dados, arquivo de pacientes ou serviço externo.
# Tudo o que aparece no mapa é sorteado aqui: a geografia (uma "cidade" inventada em
# grade), as áreas, as vias, a mancha de inundação, as pessoas, os nomes e os endereços.
# A semente fixa (set.seed) faz o resultado sair igual a cada execução.
#
# Uso (na pasta do projeto):  Rscript fonte/gerar_demo.R
# Saída: index.html (arquivo único; abre direto no navegador, sem internet)
# Pacote necessário: jsonlite
# ==============================================================================
suppressPackageStartupMessages(library(jsonlite))
set.seed(2026)

arg <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
RAIZ <- if (length(arg)) dirname(dirname(normalizePath(gsub("~+~", " ", arg[1], fixed = TRUE), winslash = "/"))) else getwd()
MODELO <- file.path(RAIZ, "fonte", "modelo_mapa.html")
LEAFLET <- file.path(RAIZ, "fonte", "leaflet")
SAIDA <- file.path(RAIZ, "index.html")

N_VIVOS <- 1500L      # pessoas sorteadas para a visão principal
N_OBITOS <- 450L      # pessoas sorteadas para a visão de óbitos
N_SEM_PONTO <- 45L    # pessoas sem posição (aparecem só nos totais "fora do mapa")

# ---------------- geografia inventada: grade 6 x 4 de áreas, 3 x 2 distritos ----------------
LON0 <- -45.00; LAT0 <- -20.00; DX <- 0.030; DY <- 0.034     # cada área tem ~3 km x ~3 km
NX <- 6L; NY <- 4L
jit <- function(i, j) {   # vértices vizinhos compartilhados: as áreas ficam coladas, sem buracos
  fx <- if (i %in% c(0L, NX)) 0 else runif(1, -.28, .28) * DX
  fy <- if (j %in% c(0L, NY)) 0 else runif(1, -.28, .28) * DY
  c(LON0 + i * DX + fx, LAT0 + j * DY + fy)
}
V <- array(0, c(NX + 1L, NY + 1L, 2L))
for (i in 0:NX) for (j in 0:NY) V[i + 1L, j + 1L, ] <- jit(i, j)

BAIRROS <- c("Jardim das Acácias", "Vila Esperança", "Parque dos Ipês", "Bairro Alto Verde", "Vila Primavera", "Jardim Aurora",
  "Recanto das Palmeiras", "Vila Santa Luzia", "Parque Industrial Leste", "Jardim Botânico Sul", "Vila Nova Aliança", "Residencial Horizonte",
  "Jardim Vitória", "Vila Rio Claro", "Parque das Águas", "Bairro Campo Belo", "Vila Harmonia", "Jardim Planalto",
  "Residencial Bosque", "Vila Cruzeiro", "Parque Saturno", "Jardim Mirante", "Vila Boa Vista", "Recanto Sereno")
DISTRITOS <- c("Distrito Noroeste", "Distrito Norte", "Distrito Nordeste", "Distrito Sudoeste", "Distrito Sul", "Distrito Sudeste")

areas <- list(); k <- 0L
for (j in 0:(NY - 1L)) for (i in 0:(NX - 1L)) {
  k <- k + 1L
  anel <- rbind(V[i + 1L, j + 1L, ], V[i + 2L, j + 1L, ], V[i + 2L, j + 2L, ], V[i + 1L, j + 2L, ], V[i + 1L, j + 1L, ])
  d <- (i %/% 2L) + 3L * (j %/% 2L) + 1L
  areas[[k]] <- list(nome = sprintf("Área %02d - %s", k, BAIRROS[k]), distrito = DISTRITOS[d], anel = anel,
                     bairro = BAIRROS[k], cx = mean(anel[1:4, 1]), cy = mean(anel[1:4, 2]))
}

dentro <- function(x, y, anel) {   # ponto dentro do polígono (traçado de raio)
  n <- nrow(anel) - 1L; ok <- FALSE
  for (a in seq_len(n)) {
    b <- a + 1L
    if (((anel[a, 2] > y) != (anel[b, 2] > y)) &&
        (x < (anel[b, 1] - anel[a, 1]) * (y - anel[a, 2]) / (anel[b, 2] - anel[a, 2]) + anel[a, 1])) ok <- !ok
  }
  ok
}
ponto_na_area <- function(ar) {
  xs <- range(ar$anel[, 1]); ys <- range(ar$anel[, 2])
  repeat { x <- runif(1, xs[1], xs[2]); y <- runif(1, ys[1], ys[2]); if (dentro(x, y, ar$anel)) return(c(x, y)) }
}

# vias fictícias: as bordas da grade, duas avenidas diagonais e uma circular
linha <- function(m) list(type = "Feature", properties = setNames(list(), character(0)), geometry = list(type = "LineString", coordinates = m))
vias <- list()
for (j in 0:NY) vias[[length(vias) + 1L]] <- linha(V[, j + 1L, ])
for (i in 0:NX) vias[[length(vias) + 1L]] <- linha(V[i + 1L, , ])
t <- seq(0, 1, length.out = 40)
vias[[length(vias) + 1L]] <- linha(cbind(LON0 + t * NX * DX, LAT0 + t * NY * DY + sin(t * 9) * .006))
vias[[length(vias) + 1L]] <- linha(cbind(LON0 + t * NX * DX, LAT0 + (1 - t) * NY * DY + cos(t * 7) * .006))
ang <- seq(0, 2 * pi, length.out = 90)
vias[[length(vias) + 1L]] <- linha(cbind(LON0 + NX * DX / 2 + cos(ang) * NX * DX * .27, LAT0 + NY * DY / 2 + sin(ang) * NY * DY * .30))

# mancha de inundação fictícia: um "rio" sinuoso de oeste a leste e uma baixada ao nordeste
W <- NX * DX; H <- NY * DY; xs <- seq(LON0, LON0 + W, length.out = 80)
eixo <- LAT0 + H * (.40 + .10 * sin(2 * pi * (xs - LON0) / W * 1.6))
meia <- .0075 + .0045 * sin(2 * pi * (xs - LON0) / W * 3.1 + 1)
rio <- rbind(cbind(xs, eixo + meia), cbind(rev(xs), rev(eixo - meia))); rio <- rbind(rio, rio[1, ])
ang2 <- seq(0, 2 * pi, length.out = 40)
baixada <- cbind(LON0 + W * .82 + cos(ang2) * W * .07 * (1 + .25 * sin(3 * ang2)), LAT0 + H * .80 + sin(ang2) * H * .09 * (1 + .25 * cos(2 * ang2)))
manchas <- list(rio, baixada)
na_mancha <- function(x, y) any(vapply(manchas, function(m) dentro(x, y, m), TRUE))

# ---------------- pessoas fictícias ----------------
PRIMEIROS <- c("Maria", "José", "Ana", "João", "Antônio", "Francisca", "Carlos", "Paulo", "Lúcia", "Pedro", "Marta", "Luiz", "Rita", "Sérgio",
  "Helena", "Roberto", "Teresa", "Marcos", "Cláudia", "Fernando", "Sônia", "Rafael", "Beatriz", "Gilberto", "Vera", "Alberto", "Dulce", "Raimundo")
SEGUNDOS <- c("Aparecida", "Carlos", "da Silva", "de Souza", "Eduardo", "Maria", "Augusto", "de Fátima", "Henrique", "Cristina", "José", "Luiz")
SOBRENOMES <- c("Silva", "Souza", "Oliveira", "Santos", "Pereira", "Lima", "Ferreira", "Costa", "Rodrigues", "Almeida", "Nascimento", "Araújo",
  "Ribeiro", "Carvalho", "Campos", "Martins", "Barbosa", "Rocha", "Dias", "Moreira", "Cardoso", "Teixeira", "Mendes", "Freitas")
RUAS <- c("das Acácias", "das Flores", "dos Ipês", "das Palmeiras", "da Esperança", "do Sol", "da Paz", "das Laranjeiras", "dos Pinheiros", "do Bosque",
  "da Liberdade", "das Orquídeas", "do Comércio", "da Matriz", "dos Lírios", "das Margaridas", "da Colina", "do Rio", "das Mangueiras", "da Estação")
TIPOS <- c("Rua", "Rua", "Rua", "Avenida", "Travessa", "Alameda")
CIDS_MOB <- c("Z74.0", "Z74.1", "Z73.6", "R26.2", "R26.3")
CAUSAS <- c("I64", "I21", "I50", "J18", "J44", "C34", "C50", "N18", "E11", "G30", "A41", "I10")
nome_ficticio <- function() paste(sample(PRIMEIROS, 1), if (runif(1) < .45) sample(SEGUNDOS, 1), sample(SOBRENOMES, 1), sample(SOBRENOMES, 1))
rua_ficticia <- function() paste(sample(TIPOS, 1), sample(RUAS, 1))
data_ficticia <- function(dias_min, dias_max) format(as.Date("2026-12-01") - sample(dias_min:dias_max, 1), "%d/%m/%Y")

peso_area <- vapply(areas, function(a) exp(-(((a$cx - (LON0 + W / 2)) / W)^2 + ((a$cy - (LAT0 + H / 2)) / H)^2) * 5) + .25, 0)
sorteia_area <- function() sample(seq_along(areas), 1, prob = peso_area)

# endereços: a maioria mora sozinha num endereço; alguns prédios têm vários moradores; poucos têm dezenas (ex.: casa de repouso fictícia)
n_total <- N_VIVOS + N_OBITOS
moradores <- integer(0); enderecos <- list()
novo_endereco <- function(ar, ponto) list(area = ar, x = ponto[1], y = ponto[2], rua = rua_ficticia(), nr = sample(10:1999, 1))
while (length(moradores) < n_total) {
  r <- runif(1)
  tam <- if (r < .0035) sample(25:45, 1) else if (r < .075) sample(2:7, 1) else 1L
  ar <- sorteia_area(); enderecos[[length(enderecos) + 1L]] <- novo_endereco(ar, ponto_na_area(areas[[ar]]))
  moradores <- c(moradores, rep(length(enderecos), tam))
}
moradores <- moradores[seq_len(n_total)]
ordem <- sample(n_total)   # mistura quem é vivo e quem é óbito

linhas <- vector("list", n_total + N_SEM_PONTO)
fazer_pessoa <- function(idx, obito, com_ponto) {
  if (com_ponto) { e <- enderecos[[moradores[idx]]] } else { ar <- sorteia_area(); e <- novo_endereco(ar, c(NA, NA)) }
  ar <- areas[[e$area]]; mesmo <- sum(moradores == moradores[idx]); compl <- if (com_ponto && mesmo > 1) paste0(", Apto ", sample(11:480, 1)) else ""
  endereco <- paste0(e$rua, ", ", e$nr, compl, " - ", ar$bairro, " - CEP 00000-000")
  bits <- 0L; k <- 2L; cid <- NA_character_
  if (!obito) {
    if (runif(1) < .22) { bits <- bitwOr(bits, 1L); k <- if (runif(1) < .55) 0L else 1L }
    if (runif(1) < .10) bits <- bitwOr(bits, 2L)
    if (runif(1) < .030) bits <- bitwOr(bits, 4L)
    if (runif(1) < .006) bits <- bitwOr(bits, 8L)
    if (runif(1) < .070) bits <- bitwOr(bits, 16L)
    if (runif(1) < .55) bits <- bitwOr(bits, 32L)
    if (runif(1) < .08) { bits <- bitwOr(bits, 64L); cid <- paste0(sample(CIDS_MOB, 1), " (", data_ficticia(40, 700), ")") }
    if (bits == 0L) bits <- 32L
  } else { k <- 3L }
  idade <- if (runif(1) < .12) sample(18:59, 1) else min(104L, max(60L, round(rnorm(1, 79, 9))))
  x <- e$x; y <- e$y
  inund <- if (com_ponto) as.integer(na_mancha(x, y)) else 0L
  d_obito <- if (obito) data_ficticia(1, 900) else NA_character_
  list(sprintf("F%05d", idx), k, if (obito) 0L else bits, as.integer(idade),
       if (!obito && com_ponto && runif(1) > .08) data_ficticia(1, 700) else NA_character_,
       paste("Unidade de saúde", ar$bairro), ar$nome, if (com_ponto) round(y, 6) else NA_real_, if (com_ponto) round(x, 6) else NA_real_,
       if (com_ponto) 0L else NA_integer_,
       if (com_ponto) NA_character_ else sample(c("Sem coordenada", "Fora da área de cobertura"), 1, prob = c(.6, .4)),
       as.integer(!obito && runif(1) < .02), cid,
       if (obito) as.integer(substr(d_obito, 7, 10)) else NA_integer_, d_obito,
       if (obito) sample(CAUSAS, 1) else NA_character_, if (obito) as.integer(runif(1) < .35) else NA_integer_,
       sample(0:3, 1, prob = c(.62, .24, .09, .05)), inund, nome_ficticio(), endereco)
}
for (n in seq_len(n_total)) linhas[[n]] <- fazer_pessoa(n, ordem[n] > N_VIVOS, TRUE)
for (n in seq_len(N_SEM_PONTO)) linhas[[n_total + n]] <- fazer_pessoa(n_total + n, FALSE, FALSE)

# ---------------- monta o arquivo único ----------------
json <- function(x, ...) gsub("<", "\\u003c", as.character(toJSON(x, auto_unbox = TRUE, na = "null", digits = 6, ...)), fixed = TRUE)
ler <- function(f) paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
feat_area <- lapply(areas, function(a) list(type = "Feature", properties = list(area = a$nome, distrito = a$distrito),
                                            geometry = list(type = "Polygon", coordinates = list(a$anel))))
geo <- function(feats) list(type = "FeatureCollection", features = feats)
feat_mancha <- lapply(manchas, function(m) list(type = "Feature", properties = setNames(list(), character(0)), geometry = list(type = "Polygon", coordinates = list(m))))
html <- ler(MODELO)
trocar <- function(chave, valor) { partes <- strsplit(html, chave, fixed = TRUE)[[1]]; stopifnot(length(partes) == 2); html <<- paste0(partes[1], valor, partes[2]) }
trocar("/*LEAFLET_CSS*/", ler(file.path(LEAFLET, "leaflet.css")))
trocar("/*LEAFLET_JS*/", ler(file.path(LEAFLET, "leaflet.js")))
trocar("__AREAS__", json(geo(feat_area)))
trocar("__VIAS__", json(geo(vias)))
trocar("__MANCHA__", json(geo(feat_mancha)))
trocar("__PONTOS__", json(linhas))
trocar("__INFO__", json(list(gerado = format(Sys.Date(), "%d/%m/%Y"))))
writeLines(enc2utf8(html), SAIDA, useBytes = TRUE)
cat("Arquivo:", SAIDA, "(", round(file.size(SAIDA) / 1024), "KB )\n")
cat("Pessoas fictícias:", n_total + N_SEM_PONTO, "| endereços:", length(enderecos), "| dentro da mancha:",
    sum(vapply(linhas, function(l) isTRUE(l[[19]] == 1L), TRUE)), "\n")
