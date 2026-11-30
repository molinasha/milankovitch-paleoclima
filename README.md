# Ciclos de Milankovitch y el clima del pasado

Material didáctico para entender **por qué el clima de la Tierra alterna entre glaciaciones e interglaciares** y **qué le pasó a Mesoamérica en el Último Máximo Glacial (LGM, ~21 ka)**. Parte de las prácticas 2 y 3 de Macroecología 2026 (Escuela de Biología, USAC): la P2 presenta los ciclos de Milankovitch en los antecedentes y compara en R el clima de hoy con el del LGM; la P3 discute los refugios del Pleistoceno.

📖 **[Guía de estudio en línea](https://molinasha.github.io/milankovitch-paleoclima/)**: todo en una página, con conceptos y ecuaciones, la órbita en 3D que se gira arrastrando, los mapas del LGM y enlaces al explicador y al script de R.

![Guía: la órbita en 3D](img/guia_orbita3d.png)

Todo sale de datos reales: los parámetros orbitales de los últimos 800 000 años, dos registros paleoclimáticos y las capas ráster de la práctica.

| Pieza | Qué es | Dónde |
|---|---|---|
| **Guía de estudio** | Conceptos, ecuaciones, órbita en 3D y mapas del LGM en una sola página | [`index.html`](index.html) · [verla en línea](https://molinasha.github.io/milankovitch-paleoclima/) |
| **Explicador interactivo** | Una página en el navegador, en 8 pasos, con una escena 3D de la órbita que se gira arrastrando: la órbita, sus tres ciclos, la insolación a 65 °N, los registros de hielo y temperatura y el LGM en Mesoamérica | [`explicador/index.html`](explicador/index.html) |
| **Análisis en R** | El ejercicio de la P2 (delta presente − LGM) con un delta interno y uno mixto, para ver el sesgo de mezclar productos | [`analisis/delta_lgm_mesoamerica.R`](analisis/delta_lgm_mesoamerica.R) |
| **Datos** | Series de 0 a 800 ka cada 1 ka y celdas de Mesoamérica, en CSV | [`datos/`](datos/) |

![Explicador, paso 5: el periodograma](img/explicador_paso5.png)

## La idea en seis pasos

1. **Excentricidad (~100 y ~400 ka).** La órbita pasa de casi circular (e ≈ 0.001) a algo elíptica (e ≈ 0.05). Hoy es 0.017. Cambia cuánto varía la distancia al Sol a lo largo del año, pero casi no cambia la luz total del año.
   $$r = \frac{a(1-e^2)}{1 + e\cos\nu}$$

2. **Oblicuidad o inclinación (41 ka).** El eje oscila entre ~22.0° y 24.5° (hoy 23.44°). Con más inclinación, los veranos de las latitudes altas son más intensos y los inviernos más oscuros.
   $$\sin\delta = \sin\varepsilon \,\sin\lambda$$

3. **Precesión (23 y 19 ka).** El eje gira como un trompo y la fecha del perihelio se corre por el calendario. Hoy el perihelio cae el 3 de enero; hace ~10 ka caía en julio. Su efecto se mide con el índice $e\sin\varpi$, así que con una órbita casi circular la precesión casi no importa.

4. **Insolación de verano a 65 °N.** Las tres piezas se combinan en la luz que llega a lo alto de la atmósfera (Berger 1978). Milankovitch propuso que lo decisivo es si el verano boreal alcanza a derretir la nieve del invierno anterior. En 800 ka, el 21 de junio a 65 °N recibe entre 431 y 553 W/m² (hoy 477).
   $$Q = \frac{S_0}{\pi}\,\frac{(1+e\cos\nu)^2}{(1-e^2)^2}\,\left(H_0\sin\varphi\sin\delta + \cos\varphi\cos\delta\sin H_0\right)$$

5. **El registro.** El δ¹⁸O bentónico (LR04, hielo continental) y la temperatura de la Antártida (EPICA) tienen picos a 41 y 23 ka, los ritmos de la órbita (Hays, Imbrie y Shackleton 1976). Pero su pico mayor está a ~100 ka, y en ese periodo la insolación casi no tiene potencia (0 % frente a 100 % del hielo, según el periodograma del explicador). Las retroalimentaciones (hielo, CO₂, océano) amplifican la señal orbital. Este **problema de los 100 ka** sigue abierto.

6. **El LGM en Mesoamérica.** Con PaleoClim, la región estaba 3.4 °C más fría y 624 mm más seca que hoy (más seca en el 95 % de las celdas). La temperatura es robusta: todas las reconstrucciones coinciden en el signo. **El signo de la lluvia no lo es**: CHELSA-TraCE21k dice que el LGM fue ~1900 mm *más húmedo*, y el lago Petén Itzá tenía nivel alto durante el LGM (Hodell et al. 2008; Sylvestre et al. 2016). La aridez llegó después, en el estadial de Heinrich 1 (~18–14.7 ka). Por eso la hipótesis de los refugios pleistocénicos sigue en debate (Ramírez-Barahona y Eguiarte 2013).

![Explicador, paso 6: el LGM en Mesoamérica](img/explicador_paso6.png)

## Lo que deja el análisis en R

| Delta (presente − LGM) | ΔT media | ΔP media | Celdas más lluviosas hoy |
|---|---|---|---|
| PaleoClim − PaleoClim (interno) | +3.44 °C | +622 mm | 95 % |
| WorldClim − PaleoClim (mixto) | +3.77 °C | +587 mm | 90 % |
| CHELSA − CHELSA (interno)\* | +1.92 °C | −1935 mm | 0 % |
| WorldClim − CHELSA (mixto)\* | +2.47 °C | −1814 mm | — |

\* Valores de `generar_capas_mesoamerica.R` (material del curso). Las capas de CHELSA a 1 km no se incluyen aquí por tamaño.

En promedio, mezclar WorldClim con PaleoClim mueve el delta solo +0.33 °C y −34 mm. **En el mapa, en cambio, aparecen manchas que no son clima**, como un supuesto aumento de más de 2000 mm de lluvia en Petén. Con CHELSA el sesgo es mayor: +1.8 °C y +20 % de lluvia solo por cambiar de producto. Para proyectar al pasado, el presente y el pasado deben salir del mismo producto.

![Delta interno contra delta mixto](img/delta_lgm_mesoamerica.png)

## Cómo usarlo

**Explicador:** abre `explicador/index.html` en el navegador; funciona sin internet. Con `#s=6` en la URL abre directo en el paso 6.

**R:** desde la raíz del repo,

```r
install.packages(c("terra", "geodata"))
source("analisis/delta_lgm_mesoamerica.R")   # escribe figuras/ y resumen_deltas.csv
```

La primera vez descarga WorldClim 2.1 con `geodata` (~50 MB, requiere internet) y guarda el recorte en `datos/descargas/`. WorldClim no viene en el repo porque su licencia no permite redistribuirlo.

**Regenerar los datos del explicador** (solo si cambian los crudos):

```bash
python -m venv .venv && source .venv/bin/activate
pip install numpy rasterio
python datos/preparar_datos.py
```

## Estructura

```
explicador/index.html, datos.js     el explicador (datos.js lo genera preparar_datos.py)
analisis/delta_lgm_mesoamerica.R    el ejercicio de la P2, con delta interno y mixto
datos/crudos/                       archivos originales de NOAA (orbit91, LR04, EPICA)
datos/rasters/                      bio01 y bio12 de PaleoClim, 10′, recorte −95/−77 °O, 7/18 °N
datos/series_0_800ka.csv            series orbitales y registros cada 1 ka
datos/mesoamerica_lgm.csv           celdas con presente, LGM y delta (PaleoClim)
datos/preparar_datos.py             crudos → CSV y datos.js
figuras/                            salidas del script de R
```

## Simplificaciones

- La insolación se calcula para el día del solsticio de junio con S₀ = 1361 W/m². Los cálculos publicados suelen usar promedios mensuales o calórico-estacionales: dan números algo distintos (r = 0.89 con el promedio de julio de Berger y Loutre), pero los mismos ritmos.
- Es luz en lo alto de la atmósfera: no incluye nubes, albedo ni CO₂.
- LR04 y EPICA se interpolaron linealmente a pasos de 1 ka.
- El dibujo de la órbita exagera la excentricidad ×10.

## Fuentes

- Berger, A. (1978). Long-term variations of daily insolation and Quaternary climatic changes. *J. Atmos. Sci.* 35:2362–2367.
- Berger, A. y Loutre, M. F. (1991). Insolation values for the climate of the last 10 million years. *Quat. Sci. Rev.* 10:297–317. Datos: [NOAA](https://www.ncei.noaa.gov/pub/data/paleo/climate_forcing/orbital_variations/insolation/).
- Lisiecki, L. E. y Raymo, M. E. (2005). A Pliocene-Pleistocene stack of 57 globally distributed benthic δ¹⁸O records. *Paleoceanography* 20:PA1003. Datos: [NOAA](https://www.ncei.noaa.gov/pub/data/paleo/contributions_by_author/lisiecki2005/).
- Jouzel, J. et al. (2007). Orbital and millennial Antarctic climate variability over the past 800,000 years. *Science* 317:793–796. Datos: [NOAA](https://www.ncei.noaa.gov/pub/data/paleo/icecore/antarctica/epica_domec/).
- Hays, J. D., Imbrie, J. y Shackleton, N. J. (1976). Variations in the Earth's orbit: pacemaker of the ice ages. *Science* 194:1121–1132.
- Brown, J. L. et al. (2018). PaleoClim, high spatial resolution paleoclimate surfaces for global land areas. *Sci. Data* 5:180254.
- Fick, S. E. y Hijmans, R. J. (2017). WorldClim 2. *Int. J. Climatol.* 37:4302–4315.
- Karger, D. N. et al. (2023). CHELSA-TraCE21k. *Clim. Past* 19:439–456.
- Hodell, D. A. et al. (2008). An 85-ka record of climate change in lowland Central America. *Quat. Sci. Rev.* 27:1152–1165.
- Sylvestre, F. et al. (2016). Resumen EGU2016-11375, EGU General Assembly (niveles del lago Petén Itzá en el LGM).
- Ramírez-Barahona, S. y Eguiarte, L. E. (2013). The role of glacial cycles in promoting genetic diversity in the Neotropics. *Ecol. Evol.* 3:3216–3233.
- Chapin, F. S., Matson, P. A. y Vitousek, P. (2011). *Principles of Terrestrial Ecosystem Ecology*. Springer.

## Autor

W. Rodrigo Molina-Soto · biólogo, Guatemala. Hecho a partir de las prácticas de Macroecología 2026, con ayuda de Claude para el código.
