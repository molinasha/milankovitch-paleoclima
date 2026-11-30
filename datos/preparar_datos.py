"""Prepara los datos del explicador a partir de los archivos crudos de NOAA y de
los rásters de la práctica.

Entradas (datos/crudos/ y datos/rasters/):
  orbit91.txt           Berger y Loutre (1991): excentricidad, longitud del
                        perihelio, oblicuidad, índice de precesión, cada 1 ka
  lisiecki2005.txt      Pila LR04 de δ18O bentónico (Lisiecki y Raymo 2005)
  edc3deuttemp2007.txt  EPICA Dome C, anomalía de temperatura (Jouzel et al. 2007)
  rasters/*.tif         bio01 y bio12 de PaleoClim (presente y LGM), recortados a
                        Mesoamérica, 10 arcmin. WorldClim no se incluye: su
                        licencia no permite redistribuirlo (ver analisis/)

Salidas:
  datos/series_0_800ka.csv  todas las series en una grilla de 1 ka
  datos/mesoamerica_lgm.csv celdas del recorte con presente, LGM y delta
  explicador/datos.js       lo mismo, como objeto JavaScript para la página

Uso:  python datos/preparar_datos.py   (desde la raíz del repo)
"""
from pathlib import Path
import json
import numpy as np
import rasterio

RAIZ = Path(__file__).resolve().parent.parent
CRUDOS = RAIZ / "datos" / "crudos"
RASTERS = RAIZ / "datos" / "rasters"
T_MAX = 800  # ka


def leer_orbit91():
    filas = []
    for linea in (CRUDOS / "orbit91.txt").read_text().splitlines():
        p = linea.split()
        if len(p) == 9 and p[0].lstrip("-").isdigit():
            filas.append([float(x) for x in p])
    a = np.array(filas)
    a[:, 0] = -a[:, 0]  # el archivo usa tiempo negativo; aquí ka antes del presente
    a = a[a[:, 0] <= T_MAX]
    return a[np.argsort(a[:, 0])]


def leer_lr04():
    lineas = (CRUDOS / "lisiecki2005.txt").read_text().splitlines()
    i = next(k for k, l in enumerate(lineas) if l.strip().startswith("Time") and "d18O" in l)
    filas = []
    for l in lineas[i + 1:]:
        p = l.split()
        if len(p) != 3:
            break
        filas.append([float(x) for x in p])
    return np.array(filas)


def leer_epica():
    lineas = (CRUDOS / "edc3deuttemp2007.txt").read_text().splitlines()
    i = next(k for k, l in enumerate(lineas) if l.strip().startswith("Bag") and "Temperature" in l)
    filas = []
    for l in lineas[i + 1:]:
        p = l.split()
        if len(p) == 5:
            filas.append([float(p[2]) / 1000, float(p[4])])  # años -> ka
    return np.array(filas)


def main():
    orb = leer_orbit91()
    t = np.arange(0, T_MAX + 1)
    assert np.allclose(orb[:, 0], t), "orbit91 no está en pasos de 1 ka"
    lr = leer_lr04()
    ep = leer_epica()
    d18o = np.interp(t, lr[:, 0], lr[:, 1])
    temp = np.interp(t, ep[:, 0], ep[:, 1])

    series = {
        "t": t.tolist(),
        "ecc": orb[:, 1].round(6).tolist(),
        "omega": orb[:, 2].round(2).tolist(),
        "obl": orb[:, 3].round(3).tolist(),
        "prec": orb[:, 4].round(5).tolist(),
        "q65jul": orb[:, 5].round(2).tolist(),
        "d18o": d18o.round(3).tolist(),
        "dT": temp.round(2).tolist(),
    }
    cab = "t_ka,excentricidad,omega_grados,oblicuidad_grados,indice_precesion,insol_65N_julio_Wm2,d18O_LR04,dT_EPICA"
    np.savetxt(RAIZ / "datos" / "series_0_800ka.csv",
               np.column_stack([t, orb[:, 1:6], d18o, temp]),
               delimiter=",", header=cab, comments="", fmt="%.6g")

    # Rásters: PaleoClim (presente y LGM, mismo producto)
    def leer(nombre):
        with rasterio.open(RASTERS / f"{nombre}.tif") as r:
            a = r.read(1, masked=True).astype(float).filled(np.nan)
            return a, r.bounds, r.res

    t0, b, res = leer("bio01_paleoclim_presente")
    tl, _, _ = leer("bio01_paleoclim_lgm")
    p0, _, _ = leer("bio12_paleoclim_presente")
    pl, _, _ = leer("bio12_paleoclim_lgm")
    nf, nc = t0.shape
    valido = ~(np.isnan(t0) | np.isnan(tl) | np.isnan(p0) | np.isnan(pl))

    def lista(a, dec):
        return [None if (not v or np.isnan(x)) else round(float(x), dec) for x, v in zip(a.ravel(), valido.ravel())]

    mapa = {
        "nf": nf, "nc": nc,
        "oeste": round(b.left, 3), "este": round(b.right, 3),
        "sur": round(b.bottom, 3), "norte": round(b.top, 3),
        "t0": lista(t0, 1), "tl": lista(tl, 1), "p0": lista(p0, 0), "pl": lista(pl, 0),
    }
    filas, cols = np.nonzero(valido)
    lon = b.left + (cols + 0.5) * res[0]
    lat = b.top - (filas + 0.5) * res[1]
    np.savetxt(RAIZ / "datos" / "mesoamerica_lgm.csv",
               np.column_stack([lon, lat, t0[valido], tl[valido], t0[valido] - tl[valido],
                                p0[valido], pl[valido], p0[valido] - pl[valido]]),
               delimiter=",", comments="", fmt="%.4g",
               header="lon,lat,bio01_presente,bio01_lgm,bio01_delta,bio12_presente,bio12_lgm,bio12_delta")

    js = ("// Generado por datos/preparar_datos.py; no editar a mano.\n"
          "window.DATOS = " + json.dumps({"series": series, "mapa": mapa}, separators=(",", ":")) + ";\n")
    (RAIZ / "explicador" / "datos.js").write_text(js)

    dt = (t0 - tl)[valido]
    dp = (p0 - pl)[valido]
    print(f"Series: {len(t)} pasos de 1 ka (0–{T_MAX} ka)")
    print(f"Celdas válidas en Mesoamérica: {valido.sum()} de {nf * nc}")
    print(f"PaleoClim delta bio01 (presente − LGM): media {dt.mean():.2f} °C")
    print(f"PaleoClim delta bio12 (presente − LGM): media {dp.mean():.0f} mm, "
          f"{(dp > 0).mean() * 100:.0f} % de celdas positivas")
    print(f"LGM en LR04: δ18O máx. en 0–30 ka = {d18o[:31].max():.2f} ‰ a los {t[:31][d18o[:31].argmax()]} ka")
    print(f"EPICA ΔT a 21 ka: {temp[21]:.1f} °C")


if __name__ == "__main__":
    main()
