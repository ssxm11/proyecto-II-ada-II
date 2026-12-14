% =============================================================================
% Modelo MiniZinc: Proyecto.mzn
% Problema: Minimización de la Polarización Poblacional (MinPol)
% Asignatura: Análisis de Algoritmos II - Universidad del Valle
% =============================================================================

% -----------------------------------------------------------------------------
% PARÁMETROS DE ENTRADA
% -----------------------------------------------------------------------------
int: n;  % Población total (n >= 1)
int: m;  % Número de opiniones posibles (m >= 1)
array[1..m] of int: p;       % Distribución inicial de población por opinión
array[1..m] of float: v;     % Valor real asociado a cada opinión (v_i)
array[1..m] of float: ce;    % Costo extra por mover personas a opiniones inicialmente vacías
array[1..m, 1..m] of float: c;  % Matriz de costos base c_{i,j}
float: ct;                   % Presupuesto total máximo (costo total permitido)
int: MaxMovs;                % Máximo de movimientos permitidos

% -----------------------------------------------------------------------------
% MATRIZ DE COSTOS UNITARIOS PONDERADOS
% El costo por mover 1 persona de i a j es:
% c_{i,j} * (1 + p_i / n) + (ce_j si p_j == 0)
% -----------------------------------------------------------------------------
array[1..m, 1..m] of float: costo_unitario =
  array2d(
    1..m,
    1..m,
    [
      c[i, j] * (1.0 + int2float(p[i]) / int2float(n))
      + (if p[j] == 0 then ce[j] else 0.0 endif)
      | i, j in 1..m
    ]
  );

% -----------------------------------------------------------------------------
% VARIABLES DE DECISIÓN
% -----------------------------------------------------------------------------
% x[i, j]: Número de personas que pasan de la opinión i a la opinión j
array[1..m, 1..m] of var 0..n: x;

% pf[j]: Población resultante final en la opinión j
array[1..m] of var 0..n: pf;

% med_idx: Índice de la opinión que actúa como mediana de la población final
var 1..m: med_idx;

% med: Valor real de la mediana seleccionada
var float: med;

% pol: Polarización resultante de la población (función objetivo)
var float: pol;

% -----------------------------------------------------------------------------
% RESTRICCIONES
% -----------------------------------------------------------------------------

% 1. Conservación de población de origen:
% Todas las personas en la opinión inicial i se quedan o migran a otra opinión.
constraint
  forall(i in 1..m)(
    sum(j in 1..m)(x[i, j]) == p[i]
  );

% 2. Cálculo de la población final en cada opinión j.
constraint
  forall(j in 1..m)(
    pf[j] == sum(i in 1..m)(x[i, j])
  );

% 3. Límite del número total de movimientos (|j - i| movimientos por persona).
constraint
  sum(i, j in 1..m)(x[i, j] * abs(j - i)) <= MaxMovs;

% 4. Límite de presupuesto máximo permitido.
constraint
  sum(i, j in 1..m)(
    int2float(x[i, j]) * costo_unitario[i, j]
  ) <= ct;

% 5. Definición formal de la mediana de la población final:
% La opinión med_idx deja al menos el 50% de la población acumulada a su
% izquierda y a su derecha.
constraint
  sum(j in 1..m where j <= med_idx)(pf[j]) >= (n + 1) div 2;

constraint
  sum(j in 1..m where j >= med_idx)(pf[j]) >= (n + 1) div 2;

constraint
  med == v[med_idx];

% 6. Cálculo de la polarización final:
% Pol(pf, v) = sum_j (pf_j * |v_j - med|)
constraint
  pol == sum(j in 1..m)(
    int2float(pf[j]) * abs(v[j] - med)
  );

% -----------------------------------------------------------------------------
% OBJETIVO Y RESOLUCIÓN
% -----------------------------------------------------------------------------
solve minimize pol;

% -----------------------------------------------------------------------------
% FORMATO DE SALIDA DE RESULTADOS
% -----------------------------------------------------------------------------
output [
  "=== RESULTADOS MINPOL ===\n",
  "Polarizacion Minima (pol): ",
  show(pol),
  "\n",
  "Mediana (med): ",
  show(med),
  " (Opinion ",
  show(med_idx),
  ")\n",
  "Poblacion Final (pf): ",
  show(pf),
  "\n",
  "Movimientos Totales: ",
  show(sum(i, j in 1..m)(x[i, j] * abs(j - i))),
  " / ",
  show(MaxMovs),
  "\n",
  "Costo Total Consumido: ",
  show(sum(i, j in 1..m)(
    int2float(x[i, j]) * costo_unitario[i, j]
  )),
  " / ",
  show(ct),
  "\n\n",
  "Matriz de Movimientos x[i,j]:\n",
  concat([
    show(x[i, j])
    ++ if j == m then "\n" else "\t" endif
    | i, j in 1..m
  ])
];
