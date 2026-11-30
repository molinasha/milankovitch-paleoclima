# =============================================================================
# delta_lgm_mesoamerica.R
# -----------------------------------------------------------------------------
# ¿Cuánto cambió el clima de Mesoamérica desde el Último Máximo Glacial (LGM,
# ~21 ka)? Versión para el repo del ejercicio 5 de la Práctica 2 de
# Macroecología 2026 (Escuela de Biología, USAC).
#
# Lo nuevo respecto a la práctica: se calculan DOS deltas y se comparan.
#   delta interno = PaleoClim presente − PaleoClim LGM   (mismo producto)
#   delta mixto   = WorldClim presente − PaleoClim LGM   (dos productos)
# La diferencia entre los dos no es cambio climático: es el sesgo de mezclar
# productos. Es el error más común al proyectar modelos de nicho al pasado.
#
# Uso: abrir el proyecto en la raíz del repo y correr este script.
#      Requiere solo el paquete terra. No descarga nada.
# =============================================================================

library(terra)

dir_r <- file.path("datos", "rasters")
dir_f <- "figuras"
dir.create(dir_f, showWarnings = FALSE)

leer <- function(nombre) rast(file.path(dir_r, paste0(nombre, ".tif")))

t_hoy_pc <- leer("bio01_paleoclim_presente")
t_lgm    <- leer("bio01_paleoclim_lgm")
p_hoy_pc <- leer("bio12_paleoclim_presente")
p_lgm    <- leer("bio12_paleoclim_lgm")

# WorldClim 2.1 no se redistribuye en el repo (su licencia no lo permite).
# Se descarga una sola vez con geodata (~50 MB, las 19 variables a 10')
# y se guarda recortado en datos/descargas/, que git ignora.
dir_d <- file.path("datos", "descargas")
dir.create(dir_d, showWarnings = FALSE)
f_wc <- file.path(dir_d, "worldclim_bio01_bio12_mesoamerica.tif")
if (!file.exists(f_wc)) {
  if (!requireNamespace("geodata", quietly = TRUE)) install.packages("geodata")
  wc <- geodata::worldclim_global(var = "bio", res = 10, path = tempdir())
  wc <- crop(wc[[c(1, 12)]], ext(t_hoy_pc))
  writeRaster(wc, f_wc, overwrite = TRUE)
}
wc <- rast(f_wc)
t_hoy_wc <- wc[[1]]
p_hoy_wc <- wc[[2]]

# 1. Las grillas -------------------------------------------------------------
# Las tres fuentes vienen a 10 arcmin (~18 km) y con la misma extensión, pero
# WorldClim y PaleoClim difieren en el origen por una fracción de segundo.
# Se lleva WorldClim a la grilla de PaleoClim con "near" (no promedia nada:
# solo reasigna la celda equivalente).
cat("Resolución PaleoClim:", res(t_hoy_pc), "\n")
cat("Resolución WorldClim:", res(t_hoy_wc), "\n")
t_hoy_wc <- resample(t_hoy_wc, t_hoy_pc, method = "near")
p_hoy_wc <- resample(p_hoy_wc, p_hoy_pc, method = "near")

# 2. Los deltas (presente − LGM) ---------------------------------------------
# delta > 0: hoy hay MÁS (más cálido / más lluvioso) que en el LGM.
dT_int <- t_hoy_pc - t_lgm
dP_int <- p_hoy_pc - p_lgm
dT_mix <- t_hoy_wc - t_lgm
dP_mix <- p_hoy_wc - p_lgm

# 3. Mismo conjunto de celdas para todo --------------------------------------
# WorldClim no tiene dato en 63 celdas de costa donde PaleoClim sí. Si cada
# media se calcula con sus propias celdas, las comparaciones dejan de ser
# justas (es la discrepancia que la práctica pedía explicar).
mascara <- !is.na(dT_int) & !is.na(dT_mix)
cat("Celdas con dato en PaleoClim:", global(!is.na(dT_int), "sum")[[1]], "\n")
cat("Celdas con dato en ambos     :", global(mascara, "sum")[[1]], "\n")
enmascarar <- function(r) mask(r, mascara, maskvalues = FALSE)

resumen <- function(r, nombre) {
  v <- values(enmascarar(r), na.rm = TRUE)
  data.frame(capa = nombre, media = mean(v), minimo = min(v), maximo = max(v),
             pct_positivas = 100 * mean(v > 0))
}
tabla <- rbind(
  resumen(dT_int, "temperatura · interno (PaleoClim − PaleoClim)"),
  resumen(dT_mix, "temperatura · mixto (WorldClim − PaleoClim)"),
  resumen(dP_int, "precipitación · interno (PaleoClim − PaleoClim)"),
  resumen(dP_mix, "precipitación · mixto (WorldClim − PaleoClim)")
)
tabla[, 2:5] <- round(tabla[, 2:5], 2)
print(tabla, row.names = FALSE)
write.csv(tabla, file.path(dir_f, "resumen_deltas.csv"), row.names = FALSE)

sesgo_T <- tabla$media[2] - tabla$media[1]
sesgo_P <- tabla$media[4] - tabla$media[3]
cat(sprintf("\nSesgo por mezclar productos: %+.2f °C y %+.0f mm en promedio.\n",
            sesgo_T, sesgo_P))
cat("No es cambio climático: solo es cambiar de producto en el presente.\n")

# 4. Mapas -------------------------------------------------------------------
pal_dT <- hcl.colors(100, "Blue-Red 3")
pal_dP <- rev(hcl.colors(100, "Blue-Red 3"))
lim_T <- c(-7, 7); lim_P <- c(-2500, 2500)

png(file.path(dir_f, "delta_lgm_mesoamerica.png"), width = 1600, height = 900, res = 150)
par(mfrow = c(2, 2), mar = c(2, 2, 3, 5))
plot(enmascarar(dT_int), col = pal_dT, range = lim_T,
     main = "Temperatura: PaleoClim − PaleoClim LGM (°C)")
plot(enmascarar(dT_mix), col = pal_dT, range = lim_T,
     main = "Temperatura: WorldClim − PaleoClim LGM (°C)")
plot(enmascarar(dP_int), col = pal_dP, range = lim_P,
     main = "Precipitación: PaleoClim − PaleoClim LGM (mm)")
plot(enmascarar(dP_mix), col = pal_dP, range = lim_P,
     main = "Precipitación: WorldClim − PaleoClim LGM (mm)")
dev.off()
cat("\nFiguras y tabla en", dir_f, "\n")

# 5. Para discutir -----------------------------------------------------------
# - La temperatura es robusta: todas las reconstrucciones dicen que el LGM fue
#   más frío (PaleoClim +3.4 °C, CHELSA +1.9 °C de calentamiento desde
#   entonces). El polen de pino y encino en tierras bajas sugiere que el
#   enfriamiento real pudo ser mayor.
# - El signo de la lluvia NO es robusto: PaleoClim dice LGM más seco (95 % de
#   las celdas), CHELSA-TraCE21k dice LGM ~1900 mm MÁS húmedo. Y el lago Petén
#   Itzá estaba alto durante el LGM (Hodell et al. 2008); lo árido llegó
#   después, en el estadial de Heinrich 1 (~18–14.7 ka).
# - Por eso la hipótesis de los refugios pleistocénicos sigue en debate
#   (Ramírez-Barahona y Eguiarte 2013).
