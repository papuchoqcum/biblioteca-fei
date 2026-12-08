# Checklist de entrega · 35 puntos

Ponderación oficial confirmada por el docente el 20 de noviembre. El desglose de este
archivo corresponde al del `README.md`; la versión anterior de 35→40 puntos quedó sin efecto.

| | Fase | Pts | Requisito | Estado |
| :-: | :--- | :-: | :--- | :--- |
| [x] | **1. Análisis y modelado** | 5 | Matriz de requerimientos, reglas de negocio, diccionario de datos, diagrama de Chen con agregación, modelo relacional inicial y modelo normalizado hasta 4FN justificado. | Completo |
| [x] | **2. DDL** | 2 | Base, tablas, PK/FK, `CHECK` y `UNIQUE`; tablas *Plural PascalCase*, atributos *camelCase*, foráneas con sufijo `_FK` y restricciones nombradas. | Completo: 19 tablas, 73 restricciones nombradas |
| [~] | **3. DML vía SP** | 12 | Recursos verídicos; entrevistas a 10 estudiantes ajenos al equipo y 5 maestros; préstamos del 15 nov al 15 dic de 2026; actualización con `GETDATE()` y sanciones mediante procedimientos. | Implementado. Estudiantes: 13 de 10. **Docentes: 3 de 5** |
| [x] | **4. DQL vía SP** | 8 | Historial y conteo por usuario; circulación e inventario por clasificación; auditoría y adeudos totales de estudiantes. Con `JOIN`, agregaciones y `GROUP BY` / `HAVING`. | Completo: 3 procedimientos `sps_` ejecutados |
| [x] | **5. Seguridad (DCL)** | 2 | Usuarios, roles y permisos; pruebas permitidas y denegadas de los tres perfiles. | Completo: 3 roles, 3 usuarios `WITHOUT LOGIN` |
| [x] | **6. Reporte final** | 6 | PDF con los siete apartados oficiales, logotipos institucionales y evidencias legibles. | Completo: 22 páginas, con logos y las 2 capturas |

## Requisitos de cierre

- [x] Tres notebooks ejecutados con outputs visibles y errores esperados identificados (79 celdas, sin fallos inesperados).
- [x] Ningún marcador `[Completar]` ni `TODO` pendiente en el repositorio.
- [x] Logotipos oficiales de la UV y de la FEI en PNG, en la portada del reporte.
- [x] Captura de Docker con `sql_server_fei` en *running* y captura de VS Code ejecutando los procedimientos (figuras 18 y 19).
- [ ] Rol y responsabilidad concreta de los integrantes 4 (Sair) y 5 (Santiago).
- [ ] Reflexión individual de los integrantes 4 (Sair) y 5 (Santiago) (apartado 7.3 del reporte).
- [x] Entorno reproducible y repositorio sin credenciales (`.env` y `.env.*` en `.gitignore`).
- [ ] Sacar el archivo `.env` de la carpeta compartida de Drive: trae la contraseña de SQL Server.

## Cantidades ejecutadas

El README no fija cuántas actualizaciones ni cuántas sanciones se evalúan. Lo entregado es:

- **Actualización masiva con `GETDATE()`:** alcanzó 5 ejemplares, registrando la fecha real de
  ejecución sin alterar el reloj del sistema.
- **Sanciones:** 5 registradas, por un total de $22.00. El reporte de adeudos muestra
  4 sanciones y $19.00 porque la quinta corresponde a un docente y ese reporte filtra
  estudiantes con `INNER JOIN Estudiantes`, tal como pide el enunciado.
