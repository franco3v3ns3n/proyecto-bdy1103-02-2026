# Sistema de recomendaciones de apoyo educativo — BDY1103

Proyecto académico de Taller de Base de Datos, Evaluación Parcial 3 (EP3). Utiliza Python y MongoDB para registrar antecedentes académicos y sociales de estudiantes y generar recomendaciones de apoyo educativo por año y semestre.

Esta guía permite a los integrantes del grupo ejecutar el proyecto en su propio computador con Windows y PowerShell. Cada integrante utiliza su propia base de datos local.

## 1. Requisitos e instalación

Versiones con las que se comprobó el proyecto:

| Herramienta | Versión comprobada | Instalación |
| --- | --- | --- |
| Python | 3.14.7 | [Python para Windows](https://www.python.org/downloads/windows/) |
| MongoDB Community Server | 9.0.8 | [Descargar MongoDB Community](https://www.mongodb.com/try/download/community) |
| PyMongo | 4.20.2 | Se instala con pip en el paso 3. |
| Mongosh (opcional) | 2.14.3 | [Descargar MongoDB Shell](https://www.mongodb.com/try/download/shell) |
| MongoDB Compass (opcional, recomendado) | — | [Descargar MongoDB Compass](https://www.mongodb.com/try/download/compass) |
| Git | — | [Git para Windows](https://git-scm.com/download/win) |

Se recomienda utilizar las versiones comprobadas o versiones compatibles. No es necesario instalar Oracle ni MongoDB Atlas. MongoDB Compass es una herramienta gráfica opcional y recomendada para explorar la base de datos. Tanto Compass como Mongosh permiten realizar consultas manuales, pero ninguno es necesario para ejecutar Python.

1. Instala Python y comprueba que el comando `python` esté disponible en PowerShell. Si utilizas el instalador clásico, habilita la opción de agregar Python al PATH cuando aparezca.
2. Descarga MongoDB Community Server para Windows (MSI) e instálalo como servicio de Windows (opción **Install MongoD as a Service**), con el nombre de servicio predeterminado `MongoDB`. Consulta la [guía oficial de instalación](https://www.mongodb.com/docs/manual/administration/install-community-windows/) si necesitas más detalles.
3. Si quieres consultar los documentos desde la consola, instala Mongosh por separado y asegúrate de que esté disponible en el PATH.
4. Si quieres explorar la base mediante una interfaz gráfica, instala MongoDB Compass desde el enlace de la tabla. Si ya lo instalaste junto con MongoDB Community Server, no es necesario volver a instalarlo.
5. Instala Git si no lo tienes. Debes disponer de acceso al repositorio privado con tu cuenta de GitHub.

Abre una nueva ventana de PowerShell y comprueba:

```powershell
python --version
python -m pip --version
git --version
Get-Service -Name MongoDB
```

El servicio debe estar en estado `Running`. Si aparece como `Stopped`, abre PowerShell como administrador y ejecuta:

```powershell
Start-Service -Name MongoDB
```

Si instalaste Mongosh, puedes comprobarlo con `mongosh --version`.

La aplicación utiliza `mongodb://127.0.0.1:27017` y la base `apoyo_educativo_ep3`, configuradas en `mongodb/conexion.py`. La configuración académica es local, sin credenciales: mantén el servidor limitado a localhost y no expongas el puerto a Internet ni a otras redes.

## 2. Obtener el proyecto

Desde la carpeta donde quieras guardar el repositorio:

```powershell
git clone --branch ep3 https://github.com/franco3v3ns3n/proyecto-bdy1103-02-2026.git
cd proyecto-bdy1103-02-2026
git branch --show-current
```

La rama debe ser `ep3`. Si ya tienes el repositorio clonado, entra a su carpeta, comprueba que no tengas cambios locales pendientes y ejecuta:

```powershell
git switch ep3
git pull --ff-only origin ep3
```

Los comandos de las siguientes secciones se ejecutan desde la raíz del repositorio.

## 3. Instalar PyMongo

```powershell
python -m pip install pymongo==4.20.2
python -c "import pymongo; print(pymongo.version)"
```

El segundo comando debe mostrar `4.20.2`. PyMongo es el controlador que permite a Python comunicarse con MongoDB. No hay otras dependencias que debas instalar manualmente.

## 4. Conectar, cargar y verificar los datos iniciales

Ejecuta los comandos uno por uno. Si alguno falla, resuelve el error antes de continuar.

```powershell
python -B mongodb/conexion.py
python -B mongodb/cargar_datos.py
python -B mongodb/verificar_datos.py
```

El primer comando debe informar que el ping es correcto. El segundo crea y carga las seis colecciones desde los JSON incluidos en el repositorio. El tercero comprueba la carga inicial.

| Colección | Documentos iniciales |
| --- | ---: |
| escuelas | 3 |
| estudiantes | 195 |
| asignaturas | 36 |
| apoyos | 74 |
| matriculas | 351 |
| recomendaciones | 0 |
| **Total** | **659** |

Las matrículas contienen 2.106 rendimientos y 702 diagnósticos embebidos.

**La carga inicial se realiza una sola vez en una base vacía.** El cargador rechaza bases que ya contienen documentos o colecciones inesperadas y no sobrescribe información. No es necesario ejecutarlo al volver a abrir el proyecto.

**La verificación inicial se ejecuta antes de generar recomendaciones o modificar los datos.** Comprueba la igualdad con los JSON originales, incluida la colección vacía de recomendaciones; por lo tanto, no sirve como verificación general de una base que ya está en uso.

## 5. Generar y consultar recomendaciones

El proyecto no incluye una interfaz gráfica propia ni un menú de aplicación. Las operaciones se ejecutan llamando a las funciones de los módulos Python.

Desde PowerShell, copia y ejecuta todo el bloque siguiente, incluidas las líneas que abren y cierran la cadena. Envía un pequeño programa Python al intérprete sin crear un archivo adicional:

```powershell
@'
from mongodb.conexion import conectar
from mongodb.recomendaciones import generar_recomendaciones, resumen_recomendaciones
from mongodb.crud import total_recomendaciones

cliente, base = conectar()
with cliente:
    for anio in (2025, 2026):
        for semestre in (1, 2):
            print(anio, semestre, generar_recomendaciones(base, anio, semestre))
    print("Total:", total_recomendaciones(base))
    print("Resumen 2025-S1:", resumen_recomendaciones(base, 2025, 1))
'@ | python -B -
```

Con los datos iniciales sin modificar, la primera ejecución debe incorporar:

| Período | Tutorías | Materiales | Mentorías | Apoyos tecnológicos | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| 2025-S1 | 93 | 299 | 59 | 21 | 472 |
| 2025-S2 | 92 | 292 | 49 | 17 | 450 |
| 2026-S1 | 103 | 297 | 50 | 17 | 467 |
| 2026-S2 | 112 | 290 | 47 | 14 | 463 |
| **Total** | **400** | **1.178** | **205** | **69** | **1.852** |

Si vuelves a ejecutar el bloque sin modificar los antecedentes, no se incorporarán ni eliminarán recomendaciones: se conservarán las existentes y sus ObjectId. Si cambias un rendimiento o un diagnóstico, debes ejecutar de nuevo la generación del año y semestre correspondientes para actualizar los apoyos.

Las recomendaciones quedan almacenadas en MongoDB aun después de cerrar Python.

## 6. Practicar operaciones CRUD

Puedes usar Python en modo interactivo. Desde la raíz del repositorio, ejecuta:

```powershell
python -B
```

Introduce las siguientes instrucciones en la consola de Python (sin escribir el indicador `>>>`):

```python
from mongodb.conexion import conectar
from mongodb import crud
from mongodb import recomendaciones as rec

cliente, base = conectar()

crud.listar_escuelas(base)
crud.buscar_matricula(base, 20002)
crud.consultar_rendimientos(base, 20002, 1)
rec.consultar_recomendaciones(base, 20002, 1)
rec.resumen_recomendaciones(base, 2025, 1)
```

Para practicar creación, lectura, actualización y eliminación sin alterar los estudiantes originales, utiliza un estudiante temporal. Comprueba primero que el identificador esté libre:

```python
crud.buscar_estudiante(base, 900000001)
```

Si el resultado es `None` (en la consola interactiva no se imprime ningún valor), ejecuta estas instrucciones una por una. Si ya existe, elige otro identificador positivo libre y úsalo en todas las instrucciones siguientes.

```python
crud.crear_estudiante(base, 900000001, "Estudiante", "Temporal", "2008-05-10")
crud.buscar_estudiante(base, 900000001)
crud.actualizar_estudiante(base, 900000001, nombres="Nombre actualizado")
crud.buscar_estudiante(base, 900000001)
crud.eliminar_estudiante(base, 900000001)
crud.buscar_estudiante(base, 900000001)
```

El identificador se devuelve al crear, la actualización y eliminación devuelven `1` cuando modifican o eliminan un documento, y la última búsqueda devuelve `None`. No elimines estudiantes originales ni uses datos temporales en otras operaciones si solo estás practicando este ejemplo.

Al terminar, cierra la conexión y sal del intérprete:

```python
cliente.close()
exit()
```

## 7. Consultas manuales con Mongosh (opcional)

Desde PowerShell:

```powershell
mongosh "mongodb://127.0.0.1:27017/apoyo_educativo_ep3"
```

En la consola de Mongosh:

```javascript
show collections
db.estudiantes.countDocuments({})
db.matriculas.findOne({_id: 20002})
db.recomendaciones.countDocuments({})
db.recomendaciones.findOne({id_matricula: 20002, semestre: 1})
exit
```

La cantidad de recomendaciones será 0 antes de generarlas y 1852 después de generar los cuatro períodos con los datos originales. Utiliza Mongosh principalmente para consultar; las funciones de Python incorporan las reglas de integridad del proyecto.

## 8. Exploración de datos con MongoDB Compass (opcional)

MongoDB Compass permite visualizar los documentos almacenados en MongoDB sin utilizar la consola. Se recomienda para familiarizarse con el modelo documental y comprobar los resultados de las operaciones realizadas desde Python.

1. Comprueba que el servicio MongoDB esté iniciado y que hayas realizado la carga inicial de la sección 4.
2. Abre MongoDB Compass y crea una conexión con la URI `mongodb://127.0.0.1:27017`.
3. Pulsa **Connect** y selecciona la base de datos `apoyo_educativo_ep3`.
4. Abre cualquiera de las seis colecciones y utiliza la pestaña **Documents** para explorar sus documentos. En `matriculas`, expande el campo `semestres` y los documentos `s1` y `s2` para observar los diagnósticos y arreglos de rendimientos embebidos.
5. Si ya generaste las recomendaciones mediante Python (sección 5), abre la colección `recomendaciones` para consultar los apoyos almacenados. Actualiza la vista si has realizado cambios desde Python.

Para buscar documentos, selecciona la colección indicada, introduce el filtro en el campo **Filter** y pulsa **Find**.

| Colección | Filtro | Resultado esperado |
| --- | --- | --- |
| `matriculas` | `{"_id": 20002}` | Matrícula y antecedentes académicos y sociales de ambos semestres. |
| `matriculas` | `{"anio": 2025, "id_escuela": 1}` | Matrículas de la escuela 1 durante 2025. |
| `matriculas` | `{"semestres.s1.rendimientos.promedio": {"$lt": 4}}` | Matrículas con al menos un promedio inferior a 4 en el primer semestre. |
| `recomendaciones` | `{"id_matricula": 20002, "semestre": 1}` | Recomendaciones almacenadas para esa matrícula y semestre, una vez generadas. |

Utiliza Compass principalmente para consultar y visualizar los datos. Las modificaciones directas desde Compass pueden omitir las validaciones de integridad y las reglas de negocio implementadas en Python. Para crear, actualizar o eliminar información del proyecto, utiliza las funciones descritas en la sección 6.

## 9. Estructura del proyecto

| Ruta | Responsabilidad |
| --- | --- |
| `mongodb/conexion.py` | Conexión a MongoDB y comprobación del ping. |
| `mongodb/cargar_datos.py` | Carga inicial de los JSON en la base vacía. |
| `mongodb/verificar_datos.py` | Comprobación de la carga inicial. |
| `mongodb/crud.py` | Creación, lectura, actualización y eliminación; filtros y validaciones. |
| `mongodb/recomendaciones.py` | Cálculo, generación, reprocesamiento y resumen de apoyos. |
| `mongodb/datos/` | Seis archivos JSON con los datos iniciales. |
| `informes/ep1/`, `informes/ep2/` | Entregas anteriores del proyecto. |
| `material_academico/ep3/` | Material de referencia de la evaluación. |

## 10. Problemas frecuentes

| Problema | Solución |
| --- | --- |
| No se reconoce `python` o `git`. | Comprueba la instalación y el PATH; abre una nueva terminal. Si Python está disponible mediante `py`, puedes utilizar ese comando en lugar de `python`. |
| `ModuleNotFoundError: No module named 'pymongo'` | Ejecuta `python -m pip install pymongo==4.20.2` con el mismo intérprete que utilizarás para ejecutar el proyecto. |
| Error de conexión o tiempo de espera agotado. | Comprueba que el servicio MongoDB esté iniciado y escuche en el puerto local 27017. |
| No se reconoce `mongosh`. | Instala MongoDB Shell por separado y comprueba el PATH. No impide ejecutar los scripts Python. |
| GitHub rechaza el acceso. | Comprueba que tu cuenta tenga permiso en el repositorio privado y que Git esté autenticado. |
| La carga informa que ya existen documentos. | La base no está vacía. Si ya fue cargada correctamente, omite la carga. No borres datos para forzarla. Si la carga anterior quedó incompleta, revisa el estado de la base antes de continuar. |
| La verificación inicial falla después de generar recomendaciones. | Es normal que los datos operativos ya no coincidan con la carga inicial. Utiliza las consultas y resúmenes para revisar el estado operativo. |
| Se produce un error durante la generación. | Revisa el mensaje y los antecedentes. Si falta un diagnóstico, debe registrarse antes de generar. Un fallo durante las escrituras puede dejar un período parcialmente procesado; una vez resuelto, vuelve a ejecutar ese período. |

Para retomar el proyecto otro día, basta con iniciar el servicio MongoDB si está detenido, abrir PowerShell en el repositorio y ejecutar las consultas o funciones necesarias. No hace falta volver a instalar, cargar los JSON ni generar recomendaciones que ya están almacenadas.

El proyecto está diseñado para uso académico local con escrituras secuenciales, no para un entorno de producción concurrente.
