############################################################
# HilogramaR - Motor Geométrico Interno (17 figuras)
# Autor: Ivo Moreira Barbosa (2026)
#
# Este arquivo substitui completamente a dependência externa
# do antigo pacote stringArt. Todas as 17 funções retornam
# uma lista padronizada com:
#   - pegs         : data.frame com as coordenadas dos pregos
#   - connections  : data.frame com todas as ligações
#   - total_length : comprimento total de barbante (numérico)
#   - audit        : vetor de texto com o resumo matemático
#
# Parâmetros comuns suportados por todas as funções:
#   n, k, col, lwd, plot, show_points, show_labels,
#   verbose, template, main
############################################################

# ==========================================================
# FUNÇÕES AUXILIARES INTERNAS
# ==========================================================

# Máximo divisor comum (algoritmo de Euclides)
.hilo_gcd <- function(a, b) {
  a <- abs(as.integer(a))
  b <- abs(as.integer(b))
  if (is.na(a) || is.na(b)) return(1L)
  while (b != 0L) {
    tmp <- b
    b <- a %% b
    a <- tmp
  }
  max(1L, a)
}

# Rotação bidimensional em radianos
.hilo_rotate_xy <- function(x, y, angle = 0) {
  if (is.null(angle) || angle == 0) {
    return(list(x = x, y = y))
  }
  ca <- cos(angle)
  sa <- sin(angle)
  list(
    x = x * ca - y * sa,
    y = x * sa + y * ca
  )
}

# Constrói o data.frame padronizado de conexões
.hilo_build_connections <- function(pegs, from, to, extra = NULL) {
  from <- as.integer(from)
  to <- as.integer(to)
  m <- length(from)

  if (m == 0L) {
    con <- data.frame(
      connection_index = integer(0),
      from = integer(0),
      to = integer(0),
      x_from = numeric(0),
      y_from = numeric(0),
      x_to = numeric(0),
      y_to = numeric(0),
      length = numeric(0),
      stringsAsFactors = FALSE
    )
    if (!is.null(extra) && is.list(extra)) {
      for (nm in names(extra)) {
        con[[nm]] <- extra[[nm]][integer(0)]
      }
    }
    return(con)
  }

  x_from <- pegs$x[from]
  y_from <- pegs$y[from]
  x_to <- pegs$x[to]
  y_to <- pegs$y[to]
  len <- sqrt((x_to - x_from)^2 + (y_to - y_from)^2)

  con <- data.frame(
    connection_index = seq_len(m),
    from = from,
    to = to,
    x_from = x_from,
    y_from = y_from,
    x_to = x_to,
    y_to = y_to,
    length = len,
    stringsAsFactors = FALSE
  )

  if (!is.null(extra) && is.list(extra)) {
    for (nm in names(extra)) {
      con[[nm]] <- extra[[nm]]
    }
  }
  con
}

# Amostra n pontos uniformemente por comprimento de arco ao longo de uma polilinha
.hilo_sample_polyline <- function(vx, vy, n, closed = TRUE) {
  n <- max(2L, as.integer(n))
  if (closed) {
    px <- c(vx, vx[1])
    py <- c(vy, vy[1])
  } else {
    px <- vx
    py <- vy
  }

  dx <- diff(px)
  dy <- diff(py)
  segs <- sqrt(dx^2 + dy^2)
  cum <- c(0, cumsum(segs))
  total <- cum[length(cum)]

  if (total == 0) {
    return(list(
      x = rep(vx[1], n),
      y = rep(vy[1], n),
      side = rep(1L, n),
      perimeter = 0
    ))
  }

  if (closed) {
    targets <- seq(0, total, length.out = n + 1L)[-(n + 1L)]
  } else {
    targets <- seq(0, total, length.out = n)
  }

  xs <- numeric(n)
  ys <- numeric(n)
  sides <- integer(n)
  n_segs <- length(segs)

  for (idx_t in seq_len(n)) {
    tval <- targets[idx_t]
    s <- findInterval(tval, cum, rightmost.closed = TRUE)
    if (s < 1L) s <- 1L
    if (s > n_segs) s <- n_segs
    frac <- if (segs[s] > 0) (tval - cum[s]) / segs[s] else 0
    xs[idx_t] <- px[s] + frac * dx[s]
    ys[idx_t] <- py[s] + frac * dy[s]
    sides[idx_t] <- s
  }

  list(x = xs, y = ys, side = sides, perimeter = total)
}

# Amostra n pontos uniformemente por comprimento de arco em uma curva paramétrica
.hilo_sample_curve <- function(x_dense, y_dense, n, closed = TRUE) {
  res <- .hilo_sample_polyline(x_dense, y_dense, n = n, closed = closed)
  list(x = res$x, y = res$y, arc_length = res$perimeter)
}

# Função central de desenho gráfico no R base
.hilo_plot_art <- function(pegs,
                           connections,
                           col = "#b22222",
                           lwd = 1.2,
                           show_points = FALSE,
                           show_labels = FALSE,
                           template = FALSE,
                           main = "",
                           outline_list = NULL,
                           extra_center = NULL,
                           label_values = NULL) {
  op <- par(mar = c(1.2, 1.2, 2.8, 1.2), bg = "white")
  on.exit(par(op), add = TRUE)

  all_x <- pegs$x
  all_y <- pegs$y
  if (!is.null(extra_center)) {
    all_x <- c(all_x, extra_center$x)
    all_y <- c(all_y, extra_center$y)
  }

  rx <- range(all_x, na.rm = TRUE)
  ry <- range(all_y, na.rm = TRUE)
  span <- max(diff(rx), diff(ry))
  if (!is.finite(span) || span == 0) span <- 1
  pad <- span * if (isTRUE(show_labels)) 0.16 else 0.11

  xlim <- c(rx[1] - pad, rx[2] + pad)
  ylim <- c(ry[1] - pad, ry[2] + pad)

  plot_main <- if (isTRUE(template) && nzchar(main)) {
    paste0(main, " (Gabarito)")
  } else {
    main
  }

  plot(
    NA,
    xlim = xlim,
    ylim = ylim,
    asp = 1,
    xlab = "",
    ylab = "",
    axes = FALSE,
    main = plot_main,
    cex.main = 1.15
  )

  # Desenha contornos ou guias auxiliares (quando aplicável)
  if (!is.null(outline_list) && length(outline_list) > 0L) {
    for (ol in outline_list) {
      lines(
        ol$x,
        ol$y,
        col = if (!is.null(ol$col)) ol$col else "#bbbbbb",
        lwd = if (!is.null(ol$lwd)) ol$lwd else 1,
        lty = if (!is.null(ol$lty)) ol$lty else 2
      )
    }
  }

  # Desenha os segmentos de barbante (omitidos no modo gabarito)
  if (!isTRUE(template) && nrow(connections) > 0L) {
    if ("color" %in% names(connections) && length(col) == 1L) {
      seg_col <- connections$color
    } else if (length(col) > 1L) {
      seg_col <- rep_len(col, nrow(connections))
    } else {
      seg_col <- col
    }
    segments(
      x0 = connections$x_from,
      y0 = connections$y_from,
      x1 = connections$x_to,
      y1 = connections$y_to,
      col = seg_col,
      lwd = lwd
    )
  }

  # Ponto central opcional (ex.: figura Radial)
  if (!is.null(extra_center)) {
    points(
      extra_center$x,
      extra_center$y,
      pch = 19,
      col = if (!is.null(extra_center$col)) extra_center$col else "black",
      cex = if (!is.null(extra_center$cex)) extra_center$cex else 0.9
    )
  }

  # Desenha os pregos (sempre visíveis no modo gabarito)
  if (isTRUE(show_points) || isTRUE(template)) {
    n_pegs <- nrow(pegs)
    pt_cex <- if (isTRUE(template)) {
      if (n_pegs > 150L) 0.55 else 0.85
    } else {
      if (n_pegs > 150L) 0.45 else 0.65
    }
    points(pegs$x, pegs$y, pch = 19, col = "#222222", cex = pt_cex)
  }

  # Desenha os rótulos deslocados radialmente para fora do centro
  if (isTRUE(show_labels) && nrow(pegs) > 0L) {
    cx <- mean(pegs$x, na.rm = TRUE)
    cy <- mean(pegs$y, na.rm = TRUE)
    dx <- pegs$x - cx
    dy <- pegs$y - cy
    dist <- sqrt(dx^2 + dy^2)
    dist[dist == 0] <- 1
    offset <- span * 0.045
    lx <- pegs$x + (dx / dist) * offset
    ly <- pegs$y + (dy / dist) * offset
    lbls <- if (!is.null(label_values)) label_values else pegs$index
    lbl_cex <- if (nrow(pegs) > 120L) 0.45 else if (nrow(pegs) > 60L) 0.58 else 0.72
    text(lx, ly, labels = lbls, cex = lbl_cex, col = "#1a1a1a")
  }
}

# Empacota o resultado padrão e imprime resumo opcional no console
.hilo_finalize <- function(pegs, connections, audit, verbose = FALSE) {
  total_length <- if (nrow(connections) > 0L) sum(connections$length, na.rm = TRUE) else 0
  if (isTRUE(verbose)) {
    cat(paste(audit, collapse = "\n"), "\n")
  }
  invisible(list(
    pegs = pegs,
    connections = connections,
    total_length = total_length,
    audit = audit
  ))
}

# ==========================================================
# 1. CÍRCULO (stcircle)
# ==========================================================
stcircle <- function(n = 30, k = 5, r = 5,
                     col = "#b22222", lwd = 1.2, plot = TRUE,
                     show_points = FALSE, show_labels = FALSE,
                     verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  theta <- seq(0, 2 * pi, length.out = n + 1L)[-(n + 1L)]
  pegs <- data.frame(
    index = seq_len(n),
    x = r * cos(theta),
    y = r * sin(theta),
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  audit <- c(
    sprintf("Figura: Círculo (raio = %.2f)", r),
    sprintf("MDC(n, k) = MDC(%d, %d) = %d", n, k, d),
    sprintf("Número de ciclos fechados: %d (com %d pregos cada)", d, as.integer(n / d)),
    sprintf("Total de segmentos: %d", nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 2. CARDIOIDE (stcardioid)
# ==========================================================
stcardioid <- function(n = 80, k = 2, r = 4, rotate = 0,
                       col = "#b22222", lwd = 1.2, plot = TRUE,
                       show_points = FALSE, show_labels = FALSE,
                       verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  theta <- rotate + seq(0, 2 * pi, length.out = n + 1L)[-(n + 1L)]
  pegs <- data.frame(
    index = seq_len(n),
    x = r * cos(theta),
    y = r * sin(theta),
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((k * (from - 1L)) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  n_visiveis <- sum(from != to)
  tipo_env <- if (k == 2L) "Cardioide clássica" else if (k == 3L) "Nefroide" else sprintf("Envoltória com %d cúspide(s)", max(1L, k - 1L))
  audit <- c(
    sprintf("Figura: %s (fator multiplicativo k = %d)", tipo_env, k),
    sprintf("Raio = %.2f | Rotação = %.2f rad", r, rotate),
    sprintf("Total de conexões: %d (%d segmentos não nulos)", nrow(connections), n_visiveis)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 3. ELIPSE (stellipse)
# ==========================================================
stellipse <- function(n = 60, k = 15, a = 4, b = 2.5,
                      col = "#b22222", lwd = 1.2, plot = TRUE,
                      show_points = FALSE, show_labels = FALSE,
                      verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  t_dense <- seq(0, 2 * pi, length.out = 2001L)
  sampled <- .hilo_sample_curve(a * cos(t_dense), b * sin(t_dense), n = n, closed = TRUE)

  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  ecc <- sqrt(max(0, 1 - (min(a, b) / max(a, b))^2))
  audit <- c(
    sprintf("Figura: Elipse (a = %.2f, b = %.2f)", a, b),
    sprintf("Excentricidade: %.4f | Perímetro aprox.: %.2f", ecc, sampled$arc_length),
    sprintf("MDC(n, k) = %d | Ciclos: %d", d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 4. TRIÂNGULO EQUILÁTERO (sttriangle)
# ==========================================================
sttriangle <- function(n = 36, k = 10, side = 5,
                       col = "#b22222", lwd = 1.2, plot = TRUE,
                       show_points = FALSE, show_labels = FALSE,
                       verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  R <- side / sqrt(3)
  angles <- pi / 2 + 2 * pi * (0:2) / 3
  vx <- R * cos(angles)
  vy <- R * sin(angles)

  sampled <- .hilo_sample_polyline(vx, vy, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    side = sampled$side,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  audit <- c(
    sprintf("Figura: Triângulo equilátero (lado = %.2f)", side),
    sprintf("Perímetro: %.2f | Altura: %.2f", 3 * side, side * sqrt(3) / 2),
    sprintf("MDC(n, k) = %d | Ciclos: %d", d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 5. POLÍGONO REGULAR (stpolygon)
# ==========================================================
stpolygon <- function(n = 60, k = 7, sides = 5, radius = 4, rotate = pi / 2,
                      col = "#b22222", lwd = 1.2, plot = TRUE,
                      show_points = FALSE, show_labels = FALSE,
                      verbose = FALSE, template = FALSE, main = "") {
  n <- max(5L, as.integer(n))
  k <- max(1L, as.integer(k))
  sides <- max(3L, as.integer(sides))

  angles <- rotate + 2 * pi * (0:(sides - 1L)) / sides
  vx <- radius * cos(angles)
  vy <- radius * sin(angles)

  sampled <- .hilo_sample_polyline(vx, vy, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    side = sampled$side,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  ang_central <- 360 / sides
  ang_interno <- (sides - 2) * 180 / sides
  audit <- c(
    sprintf("Figura: Polígono regular de %d lados (raio = %.2f)", sides, radius),
    sprintf("Ângulo central: %.2f graus | Ângulo interno: %.2f graus", ang_central, ang_interno),
    sprintf("Perímetro: %.2f | MDC(n, k) = %d | Ciclos: %d", sampled$perimeter, d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 6. ESTRELA / POLÍGONO ESTRELADO (ststar)
# ==========================================================
ststar <- function(n = 5, k = 2, radius = 4, rotate = pi / 2,
                   draw_polygon = FALSE,
                   col = "#b22222", lwd = 1.2, plot = TRUE,
                   show_points = FALSE, show_labels = FALSE,
                   verbose = FALSE, template = FALSE, main = "") {
  n <- max(5L, as.integer(n))
  k <- max(2L, min(as.integer(k), floor((n - 1L) / 2L)))

  theta <- rotate + seq(0, 2 * pi, length.out = n + 1L)[-(n + 1L)]
  pegs <- data.frame(
    index = seq_len(n),
    x = radius * cos(theta),
    y = radius * sin(theta),
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  periodo <- as.integer(n / d)
  tipo <- if (d == 1L) "Ciclo único contínuo" else sprintf("Estrela composta (%d polígonos sobrepostos)", d)
  audit <- c(
    sprintf("Notação de Schläfli: {%d/%d}", n, k),
    sprintf("MDC(%d, %d) = %d | Período: %d arestas por ciclo", n, k, d, periodo),
    sprintf("Estrutura: %s", tipo)
  )

  outlines <- if (isTRUE(draw_polygon) && !isTRUE(template)) {
    list(list(x = c(pegs$x, pegs$x[1]), y = c(pegs$y, pegs$y[1]), col = "#cccccc", lty = 2, lwd = 1))
  } else {
    NULL
  }

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main, outline_list = outlines
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 7. PARÁBOLA (stparabola)
# ==========================================================
stparabola <- function(n = 30, k = 1, width = 6, height = 6,
                       show_envelope = FALSE,
                       col = "#b22222", lwd = 1.2, plot = TRUE,
                       show_points = FALSE, show_labels = FALSE,
                       verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  # Eixo horizontal: da extremidade direita (width) até a origem (0)
  hx <- seq(width, 0, length.out = n) - width / 2
  hy <- rep(-height / 2, n)

  # Eixo vertical: da origem (0) até o topo (height)
  vx <- rep(-width / 2, n)
  vy <- seq(0, height, length.out = n) - height / 2

  pegs <- data.frame(
    index = seq_len(2L * n),
    x = c(hx, vx),
    y = c(hy, vy),
    axis = c(rep("horizontal", n), rep("vertical", n)),
    local_index = c(seq_len(n), seq_len(n)),
    stringsAsFactors = FALSE
  )

  # Para k = 1 produz a envoltória parabólica clássica; k > 1 desloca o índice no eixo vertical
  from <- seq_len(n)
  to_local <- ((from - 1L + (k - 1L)) %% n) + 1L
  to <- n + to_local
  connections <- .hilo_build_connections(pegs, from, to)

  outlines <- list(
    list(x = c(-width / 2, width / 2), y = c(-height / 2, -height / 2), col = "#bbbbbb", lty = 1, lwd = 1),
    list(x = c(-width / 2, -width / 2), y = c(-height / 2, height / 2), col = "#bbbbbb", lty = 1, lwd = 1)
  )
  if (isTRUE(show_envelope) && !isTRUE(template)) {
    s <- seq(0, 1, length.out = 200L)
    p0 <- c(width / 2, -height / 2)
    p1 <- c(-width / 2, -height / 2)
    p2 <- c(-width / 2, height / 2)
    env_x <- (1 - s)^2 * p0[1] + 2 * (1 - s) * s * p1[1] + s^2 * p2[1]
    env_y <- (1 - s)^2 * p0[2] + 2 * (1 - s) * s * p1[2] + s^2 * p2[2]
    outlines[[length(outlines) + 1L]] <- list(x = env_x, y = env_y, col = "#333333", lty = 2, lwd = 1.5)
  }

  audit <- c(
    sprintf("Figura: Parábola (largura = %.2f, altura = %.2f)", width, height),
    sprintf("Pregos por eixo: %d (total = %d)", n, 2L * n),
    sprintf("Deslocamento aplicado (k - 1): %d", k - 1L),
    sprintf("Total de segmentos: %d", nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main, outline_list = outlines
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 8. REDE / CURVA GENERALIZADA (stnet)
# ==========================================================
stnet <- function(n = 30, k = 1, length1 = 6, length2 = 6,
                  angle = pi / 2, rotate = 0, show_envelope = FALSE,
                  col = "#b22222", lwd = 1.2, plot = TRUE,
                  show_points = FALSE, show_labels = FALSE,
                  verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  d1 <- seq(length1, 0, length.out = n)
  d2 <- seq(0, length2, length.out = n)

  r1x <- d1 * cos(rotate)
  r1y <- d1 * sin(rotate)
  r2x <- d2 * cos(rotate + angle)
  r2y <- d2 * sin(rotate + angle)

  all_x <- c(r1x, r2x)
  all_y <- c(r1y, r2y)
  cx <- mean(range(all_x))
  cy <- mean(range(all_y))
  r1x <- r1x - cx
  r1y <- r1y - cy
  r2x <- r2x - cx
  r2y <- r2y - cy

  pegs <- data.frame(
    index = seq_len(2L * n),
    x = c(r1x, r2x),
    y = c(r1y, r2y),
    ray = c(rep(1L, n), rep(2L, n)),
    local_index = c(seq_len(n), seq_len(n)),
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to_local <- ((from - 1L + (k - 1L)) %% n) + 1L
  to <- n + to_local
  connections <- .hilo_build_connections(pegs, from, to)

  ox <- -cx
  oy <- -cy
  outlines <- list(
    list(x = c(ox, r1x[1]), y = c(oy, r1y[1]), col = "#bbbbbb", lty = 1, lwd = 1),
    list(x = c(ox, r2x[n]), y = c(oy, r2y[n]), col = "#bbbbbb", lty = 1, lwd = 1)
  )
  if (isTRUE(show_envelope) && !isTRUE(template)) {
    s <- seq(0, 1, length.out = 200L)
    env_x <- (1 - s)^2 * r1x[1] + 2 * (1 - s) * s * ox + s^2 * r2x[n]
    env_y <- (1 - s)^2 * r1y[1] + 2 * (1 - s) * s * oy + s^2 * r2y[n]
    outlines[[length(outlines) + 1L]] <- list(x = env_x, y = env_y, col = "#333333", lty = 2, lwd = 1.5)
  }

  audit <- c(
    sprintf("Figura: Rede (L1 = %.2f, L2 = %.2f, ângulo = %.1f graus)", length1, length2, angle * 180 / pi),
    sprintf("Pregos por semirreta: %d (total = %d)", n, 2L * n),
    sprintf("Deslocamento aplicado (k - 1): %d", k - 1L)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main, outline_list = outlines
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 9. HEXAFLOWER (sthexaflower)
# ==========================================================
sthexaflower <- function(n = 30, k = 5, r = 3,
                         scale_mid = 0.72, scale_inner = 0.42,
                         offset_mid = 0, offset_inner = 0,
                         col = "#b22222", lwd = 1.2, plot = TRUE,
                         show_points = FALSE, show_labels = FALSE,
                         verbose = FALSE, template = FALSE, main = "") {
  n <- max(6L, as.integer(round(as.integer(n) / 6) * 6))
  k <- max(1L, as.integer(k))

  make_hex <- function(rad, offset) {
    ang <- pi / 2 + offset + 2 * pi * (0:5) / 6
    .hilo_sample_polyline(rad * cos(ang), rad * sin(ang), n = n, closed = TRUE)
  }

  h_out <- make_hex(r, 0)
  h_mid <- make_hex(r * scale_mid, offset_mid)
  h_inn <- make_hex(r * scale_inner, offset_inner)

  pegs <- data.frame(
    index = seq_len(3L * n + 1L),
    x = c(h_out$x, h_mid$x, h_inn$x, 0),
    y = c(h_out$y, h_mid$y, h_inn$y, 0),
    layer = c(rep("externo", n), rep("intermediario", n), rep("interno", n), "centro"),
    local_index = c(seq_len(n), seq_len(n), seq_len(n), 1L),
    stringsAsFactors = FALSE
  )

  # Bloco 1: contorno externo
  b1_from <- seq_len(n)
  b1_to <- (b1_from %% n) + 1L

  # Bloco 2: salto k no circuito intermediário
  b2_local <- seq_len(n)
  b2_from <- n + b2_local
  b2_to <- n + ((b2_local + k - 1L) %% n) + 1L

  # Bloco 3: salto k no circuito interno
  b3_local <- seq_len(n)
  b3_from <- 2L * n + b3_local
  b3_to <- 2L * n + ((b3_local + k - 1L) %% n) + 1L

  # Bloco 4: 6 vértices externos ligados ao centro
  step_v <- as.integer(n / 6L)
  b4_from <- seq(1L, by = step_v, length.out = 6L)
  b4_to <- rep(3L * n + 1L, 6L)

  from <- c(b1_from, b2_from, b3_from, b4_from)
  to <- c(b1_to, b2_to, b3_to, b4_to)
  blocos <- c(
    rep("Bloco 1 - Contorno externo", length(b1_from)),
    rep("Bloco 2 - Circuito intermediário", length(b2_from)),
    rep("Bloco 3 - Circuito interno", length(b3_from)),
    rep("Bloco 4 - Vértices ao centro", length(b4_from))
  )

  extra <- list(block = blocos)
  if (length(col) > 1L) {
    pal <- rep_len(col, 4L)
    extra$color <- c(
      rep(pal[1], length(b1_from)),
      rep(pal[2], length(b2_from)),
      rep(pal[3], length(b3_from)),
      rep(pal[4], length(b4_from))
    )
    plot_col <- extra$color
  } else {
    plot_col <- col
  }

  connections <- .hilo_build_connections(pegs, from, to, extra = extra)

  audit <- c(
    sprintf("Figura: Hexaflower (raio externo = %.2f)", r),
    sprintf("Pregos por circuito: %d | Total de pregos (com centro): %d", n, nrow(pegs)),
    sprintf("Blocos: contorno (%d), intermediário (%d), interno (%d), raios centrais (6)", n, n, n)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = plot_col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 10. RADIAL (stradial)
# ==========================================================
stradial <- function(n = 30, k = 5, m = 6, r = 1.2, spread = pi / 5,
                     rotate = 0, show_center = TRUE,
                     center_col = "black", center_cex = 0.9,
                     col = "#b22222", lwd = 1.2, plot = TRUE,
                     show_points = FALSE, show_labels = FALSE,
                     verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))
  m <- max(1L, as.integer(m))

  pegs_list <- vector("list", m)
  from_vec <- integer(0)
  to_vec <- integer(0)
  mod_vec <- integer(0)
  lf_vec <- integer(0)
  lt_vec <- integer(0)
  col_vec <- character(0)
  pal <- rep_len(col, m)

  for (g in seq_len(m)) {
    ang_g <- rotate + 2 * pi * (g - 1L) / m
    vx <- c(0, r * cos(ang_g - spread / 2), r * cos(ang_g + spread / 2))
    vy <- c(0, r * sin(ang_g - spread / 2), r * sin(ang_g + spread / 2))
    sampled <- .hilo_sample_polyline(vx, vy, n = n, closed = TRUE)

    offset_idx <- (g - 1L) * n
    pegs_list[[g]] <- data.frame(
      index = offset_idx + seq_len(n),
      x = sampled$x,
      y = sampled$y,
      module = g,
      group = g,
      local_index = seq_len(n),
      stringsAsFactors = FALSE
    )

    lf <- seq_len(n)
    lt <- ((lf + k - 1L) %% n) + 1L
    from_vec <- c(from_vec, offset_idx + lf)
    to_vec <- c(to_vec, offset_idx + lt)
    mod_vec <- c(mod_vec, rep(g, n))
    lf_vec <- c(lf_vec, lf)
    lt_vec <- c(lt_vec, lt)
    col_vec <- c(col_vec, rep(pal[g], n))
  }

  pegs <- do.call(rbind, pegs_list)
  extra <- list(
    module = mod_vec,
    group = mod_vec,
    local_from = lf_vec,
    local_to = lt_vec
  )
  if (length(col) > 1L) {
    extra$color <- col_vec
  }
  connections <- .hilo_build_connections(pegs, from_vec, to_vec, extra = extra)

  extra_center <- if (isTRUE(show_center)) {
    list(x = 0, y = 0, col = center_col, cex = center_cex)
  } else {
    NULL
  }

  audit <- c(
    sprintf("Figura: Radial (%d módulos triangulares, raio = %.2f)", m, r),
    sprintf("Pregos por módulo: %d | Total de pregos: %d", n, nrow(pegs)),
    sprintf("Total de conexões: %d", nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = if (length(col) > 1L) col_vec else col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main, extra_center = extra_center,
      label_values = pegs$local_index
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 11. LÓTUS (stlotus)
# ==========================================================
stlotus <- function(n = 30, k = 5, petals = 5,
                    outer_radius = 4, petal_radius = 1.35,
                    petal_center_radius = 1.35, inner_radius = 0.7,
                    rotate = 0,
                    col = "#b22222", lwd = 1.2, plot = TRUE,
                    show_points = FALSE, show_labels = FALSE,
                    verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))
  petals <- max(2L, as.integer(petals))

  n_mods <- petals + 2L
  centers_x <- numeric(n_mods)
  centers_y <- numeric(n_mods)
  radii <- numeric(n_mods)
  layers <- character(n_mods)

  # Módulo 1: círculo externo
  centers_x[1] <- 0
  centers_y[1] <- 0
  radii[1] <- outer_radius
  layers[1] <- "externo"

  # Módulos intermediários: pétalas circulares
  for (p in seq_len(petals)) {
    ang_p <- rotate + 2 * pi * (p - 1L) / petals
    centers_x[p + 1L] <- petal_center_radius * cos(ang_p)
    centers_y[p + 1L] <- petal_center_radius * sin(ang_p)
    radii[p + 1L] <- petal_radius
    layers[p + 1L] <- "petala"
  }

  # Último módulo: núcleo central
  centers_x[n_mods] <- 0
  centers_y[n_mods] <- 0
  radii[n_mods] <- inner_radius
  layers[n_mods] <- "nucleo"

  pegs_list <- vector("list", n_mods)
  from_vec <- integer(0)
  to_vec <- integer(0)
  mod_vec <- integer(0)
  layer_vec <- character(0)
  lf_vec <- integer(0)
  lt_vec <- integer(0)

  theta <- seq(0, 2 * pi, length.out = n + 1L)[-(n + 1L)]

  for (g in seq_len(n_mods)) {
    offset_idx <- (g - 1L) * n
    px <- centers_x[g] + radii[g] * cos(theta)
    py <- centers_y[g] + radii[g] * sin(theta)

    pegs_list[[g]] <- data.frame(
      index = offset_idx + seq_len(n),
      x = px,
      y = py,
      module = g,
      group = g,
      layer = layers[g],
      local_index = seq_len(n),
      stringsAsFactors = FALSE
    )

    lf <- seq_len(n)
    lt <- ((lf + k - 1L) %% n) + 1L
    from_vec <- c(from_vec, offset_idx + lf)
    to_vec <- c(to_vec, offset_idx + lt)
    mod_vec <- c(mod_vec, rep(g, n))
    layer_vec <- c(layer_vec, rep(layers[g], n))
    lf_vec <- c(lf_vec, lf)
    lt_vec <- c(lt_vec, lt)
  }

  pegs <- do.call(rbind, pegs_list)
  connections <- .hilo_build_connections(
    pegs, from_vec, to_vec,
    extra = list(
      module = mod_vec,
      group = mod_vec,
      layer = layer_vec,
      local_from = lf_vec,
      local_to = lt_vec
    )
  )

  audit <- c(
    sprintf("Figura: Lótus (%d pétalas, %d módulos circulares)", petals, n_mods),
    sprintf("Raios -> externo: %.2f | pétala: %.2f | núcleo: %.2f", outer_radius, petal_radius, inner_radius),
    sprintf("Total de pregos: %d | Total de segmentos: %d", nrow(pegs), nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main,
      label_values = pegs$local_index
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 12. ROSA / ROSÁCEA (strose)
# ==========================================================
strose <- function(n = 80, k = 15, petals = 6, amplitude = 4, rotate = 0,
                   col = "#b22222", lwd = 1.2, plot = TRUE,
                   show_points = FALSE, show_labels = FALSE,
                   verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  t_dense <- seq(0, 2 * pi, length.out = 3001L)
  rad_dense <- amplitude * abs(cos((petals / 2) * t_dense))
  x_dense <- rad_dense * cos(t_dense + rotate)
  y_dense <- rad_dense * sin(t_dense + rotate)

  sampled <- .hilo_sample_curve(x_dense, y_dense, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  audit <- c(
    sprintf("Figura: Rosácea (%d pétalas, amplitude = %.2f)", petals, amplitude),
    sprintf("Comprimento aprox. da curva: %.2f", sampled$arc_length),
    sprintf("MDC(n, k) = %d | Ciclos: %d", d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 13. ESPIRAL DE ARQUIMEDES (stspiral)
# ==========================================================
stspiral <- function(n = 80, k = 15, turns = 3, spacing = 1.2,
                     inner_radius = 0, rotate = 0,
                     col = "#b22222", lwd = 1.2, plot = TRUE,
                     show_points = FALSE, show_labels = FALSE,
                     verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  t_max <- 2 * pi * turns
  t_dense <- seq(0, t_max, length.out = 3000L)
  rad_dense <- inner_radius + (spacing / (2 * pi)) * t_dense
  x_dense <- rad_dense * cos(t_dense + rotate)
  y_dense <- rad_dense * sin(t_dense + rotate)

  sampled <- .hilo_sample_curve(x_dense, y_dense, n = n, closed = FALSE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  audit <- c(
    sprintf("Figura: Espiral de Arquimedes (voltas = %s, espaçamento = %.2f)", turns, spacing),
    sprintf("Raio inicial: %.2f | Raio final: %.2f", inner_radius, inner_radius + spacing * turns),
    sprintf("Comprimento aprox. da espiral: %.2f", sampled$arc_length)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 14. CURVA DE LISSAJOUS (stlissajous)
# ==========================================================
stlissajous <- function(n = 80, k = 15, a = 3, b = 2, phase = pi / 2,
                        amplitude_x = 4, amplitude_y = 4, rotate = 0,
                        col = "#b22222", lwd = 1.2, plot = TRUE,
                        show_points = FALSE, show_labels = FALSE,
                        verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  t_dense <- seq(0, 2 * pi, length.out = 3001L)
  raw_x <- amplitude_x * sin(a * t_dense + phase)
  raw_y <- amplitude_y * sin(b * t_dense)
  rot <- .hilo_rotate_xy(raw_x, raw_y, rotate)

  sampled <- .hilo_sample_curve(rot$x, rot$y, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  audit <- c(
    sprintf("Figura: Curva de Lissajous (a = %s, b = %s, fase = %.2f rad)", a, b, phase),
    sprintf("Amplitudes: Ax = %.2f, Ay = %.2f", amplitude_x, amplitude_y),
    sprintf("MDC(n, k) = %d | Ciclos: %d", d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 15. REGIÃO FECHADA (stregion)
# ==========================================================
stregion <- function(n = 80, k = 1, contour = NULL,
                     col = "#b22222", lwd = 1.2, plot = TRUE,
                     show_points = FALSE, show_labels = FALSE,
                     verbose = FALSE, template = FALSE, main = "") {
  n <- max(4L, as.integer(n))
  k <- max(1L, as.integer(k))

  if (is.null(contour)) {
    t_dense <- seq(0, 2 * pi, length.out = 1001L)
    rad_dense <- 3.2 + 0.75 * cos(2 * t_dense) + 0.4 * sin(3 * t_dense)
    cx <- rad_dense * cos(t_dense)
    cy <- rad_dense * sin(t_dense)
    tipo_contorno <- "Contorno orgânico padrão"
  } else {
    cmat <- as.matrix(contour)
    cx <- as.numeric(cmat[, 1])
    cy <- as.numeric(cmat[, 2])
    tipo_contorno <- "Contorno personalizado"
  }

  sampled <- .hilo_sample_polyline(cx, cy, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    stringsAsFactors = FALSE
  )

  # Deslocamento relativo ao ponto oposto (k = 1 conecta exatamente ao oposto)
  offset_val <- k - 1L
  from <- seq_len(n)
  to <- ((from - 1L + floor(n / 2) + offset_val) %% n) + 1L
  connections <- .hilo_build_connections(
    pegs, from, to,
    extra = list(offset = rep(offset_val, n))
  )

  outlines <- list(list(x = c(cx, cx[1]), y = c(cy, cy[1]), col = "#bbbbbb", lty = 2, lwd = 1))
  audit <- c(
    sprintf("Figura: Região (%s)", tipo_contorno),
    sprintf("Pregos no contorno: %d | Deslocamento após oposto: %d", n, offset_val),
    sprintf("Total de cordas: %d", nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main, outline_list = outlines
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 16. GRADE RETANGULAR (stgrid)
# ==========================================================
stgrid <- function(n = 40, k = 10, width = 6, height = 4, rotate = 0,
                   col = "#b22222", lwd = 1.2, plot = TRUE,
                   show_points = FALSE, show_labels = FALSE,
                   verbose = FALSE, template = FALSE, main = "") {
  n <- max(3L, as.integer(n))
  k <- max(1L, as.integer(k))

  vx <- c(-width / 2, width / 2, width / 2, -width / 2)
  vy <- c(-height / 2, -height / 2, height / 2, height / 2)
  rot <- .hilo_rotate_xy(vx, vy, rotate)

  sampled <- .hilo_sample_polyline(rot$x, rot$y, n = n, closed = TRUE)
  pegs <- data.frame(
    index = seq_len(n),
    x = sampled$x,
    y = sampled$y,
    side = sampled$side,
    stringsAsFactors = FALSE
  )

  from <- seq_len(n)
  to <- ((from + k - 1L) %% n) + 1L
  connections <- .hilo_build_connections(pegs, from, to)

  d <- .hilo_gcd(n, k)
  audit <- c(
    sprintf("Figura: Grade retangular (largura = %.2f, altura = %.2f)", width, height),
    sprintf("Perímetro: %.2f | MDC(n, k) = %d | Ciclos: %d", sampled$perimeter, d, d)
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points, show_labels = show_labels,
      template = template, main = main
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}

# ==========================================================
# 17. EXPANSÃO DECIMAL DE FRAÇÃO (stdecimal)
# ==========================================================
stdecimal <- function(n = 10, k = 2, numerator = 1, denominator = 7,
                      radius = 4, rotate = pi / 2, include_integer_part = TRUE,
                      col = "#b22222", lwd = 1.2, plot = TRUE,
                      show_points = FALSE, show_labels = FALSE,
                      verbose = FALSE, template = FALSE, main = "") {
  base <- max(2L, min(10L, as.integer(n)))
  reps <- max(1L, as.integer(k))
  num <- abs(as.integer(numerator))
  den <- max(1L, abs(as.integer(denominator)))

  # Posicionamento em sentido horário começando pelo topo (como relógio)
  digits <- 0:(base - 1L)
  angles <- rotate - 2 * pi * digits / base
  pegs <- data.frame(
    index = seq_len(base),
    x = radius * cos(angles),
    y = radius * sin(angles),
    digit = digits,
    stringsAsFactors = FALSE
  )

  # Divisão longa exata em base arbitrária (evita erros de ponto flutuante)
  q0 <- num %/% den
  rem <- num %% den

  int_digits <- integer(0)
  if (isTRUE(include_integer_part)) {
    if (q0 == 0L) {
      int_digits <- 0L
    } else {
      tmp <- q0
      while (tmp > 0L) {
        int_digits <- c(tmp %% base, int_digits)
        tmp <- tmp %/% base
      }
    }
  }

  seen_rems <- integer(0)
  frac_digits <- integer(0)
  repeat_start <- NA_integer_

  while (rem != 0L) {
    pos_seen <- match(rem, seen_rems)
    if (!is.na(pos_seen)) {
      repeat_start <- pos_seen
      break
    }
    seen_rems <- c(seen_rems, rem)
    rem <- rem * base
    d_val <- rem %/% den
    rem <- rem %% den
    frac_digits <- c(frac_digits, d_val)
  }

  if (is.na(repeat_start)) {
    pre_digits <- frac_digits
    rep_digits <- integer(0)
    seq_digits <- c(int_digits, pre_digits)
    exp_str <- paste0(
      if (length(int_digits) > 0L) paste(int_digits, collapse = "") else "",
      ".",
      if (length(pre_digits) > 0L) paste(pre_digits, collapse = "") else "0",
      " (exata)"
    )
  } else {
    pre_digits <- if (repeat_start > 1L) frac_digits[1:(repeat_start - 1L)] else integer(0)
    rep_digits <- frac_digits[repeat_start:length(frac_digits)]
    seq_digits <- c(int_digits, pre_digits, rep(rep_digits, reps))
    exp_str <- paste0(
      if (length(int_digits) > 0L) paste(int_digits, collapse = "") else "",
      ".",
      paste(pre_digits, collapse = ""),
      "(",
      paste(rep_digits, collapse = ""),
      ")"
    )
  }

  if (length(seq_digits) >= 2L) {
    d_from <- seq_digits[-length(seq_digits)]
    d_to <- seq_digits[-1L]
    from <- d_from + 1L
    to <- d_to + 1L
    extra <- list(
      digit_from = d_from,
      digit_to = d_to,
      position = seq_len(length(from))
    )
  } else {
    from <- integer(0)
    to <- integer(0)
    extra <- list(
      digit_from = integer(0),
      digit_to = integer(0),
      position = integer(0)
    )
  }

  connections <- .hilo_build_connections(pegs, from, to, extra = extra)

  outlines <- list(
    list(
      x = radius * cos(seq(0, 2 * pi, length.out = 200L)),
      y = radius * sin(seq(0, 2 * pi, length.out = 200L)),
      col = "#d0d0d0", lty = 2, lwd = 1
    )
  )

  audit <- c(
    sprintf("Figura: Expansão decimal de %d/%d na base %d", num, den, base),
    sprintf("Representação: %s", exp_str),
    sprintf("Tamanho do período: %d | Repetições exibidas (k): %d", length(rep_digits), reps),
    sprintf("Transições desenhadas: %d", nrow(connections))
  )

  if (isTRUE(plot)) {
    .hilo_plot_art(
      pegs, connections, col = col, lwd = lwd,
      show_points = show_points || isTRUE(template),
      show_labels = TRUE,
      template = template, main = main,
      outline_list = outlines,
      label_values = pegs$digit
    )
  }
  .hilo_finalize(pegs, connections, audit, verbose)
}
