import os


def formato_float(valor):
    return f"{round(valor, 2):.2f}"


def valores_equiespaciados(cantidad):
    return [round(i / (cantidad - 1), 2) for i in range(cantidad)]


def matriz_costos(valores):
    return [
        [round(abs(valor_j - valor_i) * 2.0, 2) for valor_j in valores]
        for valor_i in valores
    ]


def crear_contenido(instancia):
    n = instancia["n"]
    m = len(instancia["p"])
    p = instancia["p"]
    v = instancia["v"]
    ce = instancia["ce"]
    c = instancia["c"]

    if sum(p) != n:
        raise ValueError(f"La distribución p de {instancia['nombre']} no suma n.")
    if len(v) != m or len(ce) != m or len(c) != m:
        raise ValueError(f"Las dimensiones de {instancia['nombre']} no coinciden.")
    if any(len(fila) != m for fila in c):
        raise ValueError(f"La matriz c de {instancia['nombre']} no es cuadrada.")
    if any(v[i] >= v[i + 1] for i in range(m - 1)):
        raise ValueError(f"Los valores v de {instancia['nombre']} no son crecientes.")

    lineas = [
        str(n),
        str(m),
        ",".join(str(valor) for valor in p),
        ",".join(formato_float(valor) for valor in v),
        ",".join(formato_float(valor) for valor in ce),
    ]
    lineas.extend(
        ",".join(formato_float(valor) for valor in fila)
        for fila in c
    )
    lineas.extend(
        [
            formato_float(instancia["ct"]),
            str(instancia["MaxMovs"]),
        ]
    )
    return "\n".join(lineas) + "\n"


def main():
    os.makedirs("MisInstancias", exist_ok=True)

    v2 = [0.0, 0.25, 0.5, 0.75, 1.0]
    v3 = valores_equiespaciados(8)
    v4 = valores_equiespaciados(10)
    v5 = valores_equiespaciados(15)

    instancias = [
        {
            "nombre": "instancia1.mpl",
            "n": 15,
            "p": [10, 0, 5],
            "v": [0.0, 0.5, 1.0],
            "ce": [1.5, 2.0, 1.5],
            "c": matriz_costos([0.0, 0.5, 1.0]),
            "ct": 15.0,
            "MaxMovs": 10,
        },
        {
            "nombre": "instancia2.mpl",
            "n": 40,
            "p": [18, 2, 0, 2, 18],
            "v": v2,
            "ce": [1.0, 2.0, 1.0, 2.0, 1.0],
            "c": matriz_costos(v2),
            "ct": 35.0,
            "MaxMovs": 25,
        },
        {
            "nombre": "instancia3.mpl",
            "n": 80,
            "p": [10, 10, 10, 10, 10, 10, 10, 10],
            "v": v3,
            "ce": [1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5, 3.0],
            "c": matriz_costos(v3),
            "ct": 60.0,
            "MaxMovs": 40,
        },
        {
            "nombre": "instancia4.mpl",
            "n": 200,
            "p": [50, 30, 0, 10, 0, 20, 40, 0, 10, 40],
            "v": v4,
            "ce": [1.0, 1.5, 2.0, 2.5, 3.0, 2.5, 2.0, 1.5, 1.0, 1.5],
            "c": matriz_costos(v4),
            "ct": 120.0,
            "MaxMovs": 80,
        },
        {
            "nombre": "instancia5.mpl",
            "n": 500,
            "p": [34, 34, 34, 34, 34, 33, 33, 33, 33, 33, 33, 33, 33, 33, 33],
            "v": v5,
            "ce": [2.0] * 15,
            "c": matriz_costos(v5),
            "ct": 250.0,
            "MaxMovs": 150,
        },
    ]

    for instancia in instancias:
        ruta = os.path.join("MisInstancias", instancia["nombre"])
        with open(ruta, "w", encoding="utf-8", newline="\n") as archivo:
            archivo.write(crear_contenido(instancia))

    print("Se crearon correctamente los 5 archivos en MisInstancias/.")


if __name__ == "__main__":
    main()
