# Dónde me quedé — 7 de diciembre de 2026

Pausa a mitad de la sesión. Esto es el estado real, verificado contra la base,
no lo que pensaba hacer.

---

## 1. Revisión del Drive (terminado)

El equipo **reorganizó** la carpeta `Bases de datos`. Ahora hay:

- `biblioteca-fei-main/biblioteca-fei-main/` — el repo completo espejeado, con
  `01_modelado`, `02_programmability`, `03_notebooks`, `04_entrega_final`,
  `docs`, `README.md`, `.gitignore`. Mis `01_create_database.sql`,
  `02_create_tables.sql` y los tres `.ipynb` los movieron ahí dentro.
  **Nadie los editó**: pesan exactamente lo mismo que mis copias locales.
- `Laboratorios SQL/`
- En la raíz: mi zip y mis cuatro `.md`, más cosas nuevas del equipo:
  `MatrizREQ_13-09-26 (1).xlsx`, `Analisis_Critico_AlexanderCastillo.pdf`,
  `BibliotecaFEIRelacion.drawio`, `Biblioteca.drawio (1)`,
  `Biblioteca.drawio (1).pdf`, `docker-compose.yml` y **`.env`**.

Hallazgos que importan:

- **Sigue sin aparecer el acervo real** de libros, videos, libros de
  referencia, de literatura y material complementario. Es lo único que mantiene
  la Fase 3 incompleta en datos.
- `01_modelado` y `04_entrega_final` sólo tienen los PDF de plantilla que vienen
  del repo del profesor (generados por él el 19 de noviembre). La Fase 1 y la
  Fase 6 siguen sin contenido propio del equipo ahí.
- **Aviso de seguridad:** el `.env` está subido a una carpeta compartida. Ese
  archivo trae la contraseña del `sa` de SQL Server. Conviene sacarlo del Drive
  y **jamás** subirlo al repositorio público; el `docker-compose.yml` sin el
  `.env` es suficiente para que cualquiera levante el contenedor.

Dos documentos del equipo que ya leí y que sirven para la Fase 1:

- La **MatrizREQ** trae los requerimientos `REQ-01` a `REQ-12` con sus reglas de
  negocio (límites de préstamo, multa de $1 por día, 7 días base y 14 si el
  material viene de otra facultad, enumerados de tipo de recurso y de usuario).
- El **Análisis Crítico de Alexander Castillo** justifica la normalización y
  **coincide con el modelo que implementé**: `DetallesPrestamos` con clave
  compuesta, y `Editoriales` y `Carreras` extraídas como catálogos para romper
  dependencias transitivas.

---

## 2. Datos nuevos aplicados (terminado y verificado)

| Qué | Cómo quedó |
| --- | --- |
| Carrera | Los 13 estudiantes en `Lic. en Ingenieria de Software` |
| Semestre | 9 en 3.º (generación `S25014xxx`) y 4 en 5.º (`S25024908`, `S25011153`, `S24013264`, `S23014037`) |
| Estudiantes sin carrera o sin semestre | 0 |
| Docentes | 3: Cerdán (13155), Fernández Haddad (29095) y **Hernández Calderón** |
| Actualización masiva con `GETDATE()` | **5** renglones marcados |
| Sanciones | **5**, por un total de **$18.00** |

El criterio del semestre lo deduje de la generación que trae la matrícula, tal
como me lo dijiste. Está escrito en el notebook por si hay que corregir a alguien.

La circulación se rearmó en dos vueltas sobre los 5 ejemplares reales: cuatro
folios que salen y se devuelven dentro del periodo (tres a tiempo, uno con 4
días de retraso) y cinco ejemplares que siguen fuera con la fecha límite
vencida. Son 9 folios y 10 renglones de detalle. El folio del 24 de noviembre
lleva dos ejemplares, que es donde se ve la relación M:N y que la sanción se
calcula por folio y no por ejemplar.

**Un dato pendiente, a propósito:** el número de personal de José Guillermo
Hernández Calderón no venía en lo que me pasaste y es la llave primaria de
`Profesores`. Lo cargué como `SIN-DATO` en lugar de inventar un número, para que
se vea a simple vista en cualquier consulta. Hay que sustituirlo.

---

## 3. Notebooks (terminado, pero hay que rehacerlos)

Los tres se reescribieron y ahora **traen los resultados reales guardados
dentro de cada celda**, que era el hueco que quedaba. Se ejecutaron celda por
celda contra `sql_server_fei` con **0 fallos**: 23, 17 y 39 celdas.

En la cabecera de cada notebook queda dicho que los resultados se capturaron con
`sqlcmd` y no con el kernel de VS Code, para que nadie se confunda con el
formato.

**Ojo:** hay que volver a correr el generador por los arreglos del punto 4.

---

## 4. Dos errores que encontré en los reportes

**Reporte 1 — `sps_reporte_prestamos_usuario`. Ya corregido en el archivo, aún
no reejecutado.**
Los usuarios sin préstamos salían con `ejemplaresSinDevolver = 1` y con
`tipoUsuario = 'Sin prestamos'`. Eran dos cosas: el renglón fantasma que deja el
`LEFT JOIN` se estaba contando como ejemplar sin devolver, y el tipo de usuario
se tomaba del préstamo en vez de la ficha de la persona. Ahora el contador exige
que exista renglón en `DetallesPrestamos` y el tipo se deduce de
`Estudiantes`/`Profesores`.

**Reporte 3 — `sps_reporte_adeudos_alumnos`. Detectado, SIN corregir.**
`@adeudoMinimo` sólo filtra el primer conjunto. Con `@adeudoMinimo = 5.00` el
resumen baja a 2 estudiantes, pero el detalle sigue listando las 5 sanciones
(incluidas las de $4 y $1) y los totales siguen diciendo 4 y $16. Los conjuntos
2 y 3 necesitan el mismo filtro, con un `HAVING` por estudiante o un CTE con los
que pasan el mínimo.

Nota: que el reporte muestre 4 sanciones y $16 en vez de 5 y $18 **no es un
error**. La quinta sanción es de la docente Cerdán y el reporte es de adeudos de
estudiantes; el `INNER JOIN` con `Estudiantes` la deja fuera a propósito.

---

## 5. Lo que falta, en orden

1. Corregir el filtro `@adeudoMinimo` del Reporte 3.
2. Volver a correr el generador para que los notebooks recojan los dos arreglos:
   `python build_all.py` en el scratchpad de la sesión.
3. Rellenar las celdas markdown que todavía dicen `[Completar después de
   ejecutar]` con la lectura real de cada resultado. Son 1 en el notebook 01,
   6 en el 02 y 2 en el 03.
4. Escribir los entregables de **Fase 1** apoyados en la MatrizREQ del equipo:
   matriz de requerimientos, reglas de negocio y diccionario de datos. El
   diccionario conviene generarlo consultando la base, que es la fuente
   autoritativa. Hay que documentar en qué se separan las reglas preliminares de
   la MatrizREQ y las políticas reales de `Politicas_de_Circulacion.xlsx`, que
   son las que manda el modelo (por ejemplo, la matriz dice 7/14 días por
   facultad y la política real da 7 días para electrónico y 45 para literatura).
5. Actualizar `docs/estado-del-proyecto.md`, que quedó desfasado.
6. Subir todo al Drive, a `biblioteca-fei-main/biblioteca-fei-main/`.
7. Armar la lista de requisitos cumplidos y el mensaje para el equipo.

## 6. Lo que sigue necesitando al equipo

- El acervo real de los otros 6 tipos de recurso (`docs/plantilla-carga-acervo.sql`
  ya tiene las llamadas listas con sólo los huecos).
- ~~2 docentes más para llegar a los 5 del enunciado.~~ **Listo:** Lizbeth
  Alejandra Hernández González (88022) y Ana Luz Polo Estrella (76395) se
  cargaron el 8 de diciembre. La base quedó en 18 personas.
- El número de personal de Hernández Calderón.
- ~~Integrantes, matrículas, roles, grupo, docente y fecha de entrega.~~ **Listo:** el equipo
  los entregó en el Doc compartido y ya están puestos en el `README.md`, en las cabeceras de los
  dos scripts DDL y en los tres notebooks. Faltan sólo el rol y la responsabilidad concreta de
  los integrantes 3, 4 y 5.
- Sacar el `.env` del Drive.
- ~~Los dos logos y las dos capturas.~~ **Listo:** el equipo los subió el 7 de
  diciembre y ya están en el reporte y en `04_entrega_final/evidencias/`.
