-- 06_pruebas_y_demostraciones.sql
--
-- Ejecutar despues de instalar y revisar los scripts 01 a 05.
-- Usar una sesion sin cambios pendientes y sin autocommit.
-- No ejecutar DDL durante las pruebas.
--
-- La ultima prueba contiene un error de compilacion INTENCIONAL:
-- demuestra que el procedimiento privado no es accesible.
--
-- Correcciones:
-- 1. Los controles de otros periodos contienen recomendaciones
--    desactualizadas que el periodo procesado debe dejar intactas.
-- 2. El UPDATE incompatible de varias filas intenta un cambio real
--    en la fila compatible y comprueba que no quede aplicado.

SET SERVEROUTPUT ON;

---------------------------------------------------------------
-- 1. REVISION DE OBJETOS
-- Los objetos PL/SQL deben aparecer VALID.
---------------------------------------------------------------

SELECT object_name,
       object_type,
       status
FROM user_objects
WHERE object_name IN (
    'PKG_APOYO_EDUCATIVO',
    'TRG_VALIDA_ASIGNACION_FILA',
    'TRG_AUDITA_ASIGNACION_STMT',
    'AUDITORIA_ASIGNACION',
    'SEQ_ASIGNACION_APOYO',
    'SEQ_AUDITORIA_ASIGNACION'
)
ORDER BY object_type, object_name;

-- Esperado: ninguna fila.
SELECT name,
       type,
       line,
       position,
       text
FROM user_errors
WHERE name IN (
    'PKG_APOYO_EDUCATIVO',
    'TRG_VALIDA_ASIGNACION_FILA',
    'TRG_AUDITA_ASIGNACION_STMT'
)
ORDER BY name, type, sequence;

---------------------------------------------------------------
-- 2. FUNCIONES UTILIZADAS DESDE SQL
---------------------------------------------------------------

-- Esperado:
-- menor_4  = TUTORIA_Y_MATERIAL
-- limite_4 = MATERIAL_EDUCATIVO
-- menor_5  = MATERIAL_EDUCATIVO
-- limite_5 = SIN_APOYO

SELECT
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(3.99) AS menor_4,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(4.00) AS limite_4,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(4.99) AS menor_5,
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(5.00) AS limite_5
FROM dual;

SELECT
    PKG_APOYO_EDUCATIVO.fn_total_recomendaciones()
        AS total_recomendaciones
FROM dual;

-- Aplicacion de la funcion a un conjunto de rendimientos.
-- Las cantidades representan asignaturas evaluadas, no alumnos.

SELECT
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(ra.promedio)
        AS clasificacion,
    COUNT(*) AS cantidad_rendimientos
FROM RENDIMIENTO_ACADEMICO ra
     JOIN MATRICULA m
        ON m.id_matricula = ra.id_matricula
WHERE m.anio = 2026
  AND ra.semestre = 1
GROUP BY
    PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(ra.promedio)
ORDER BY clasificacion;

---------------------------------------------------------------
-- 3. PRUEBAS CONTROLADAS CON DATOS TEMPORALES
--
-- Matricula A: curso A, anio 2098.
-- Matricula B: curso B, anio 2098.
-- Matricula C: curso A, anio 2099.
--
-- Se procesa exclusivamente 2098/1.
-- Se revierten TODOS los cambios al terminar.
---------------------------------------------------------------

DECLARE
    c_matricula_a CONSTANT NUMBER := 9999999901;
    c_matricula_b CONSTANT NUMBER := 9999999902;
    c_matricula_c CONSTANT NUMBER := 9999999903;

    c_tutoria_a   CONSTANT NUMBER := 99999991;
    c_material_a CONSTANT NUMBER := 99999992;
    c_tutoria_b   CONSTANT NUMBER := 99999993;
    c_material_b CONSTANT NUMBER := 99999994;

    v_mentoria    APOYO_EDUCATIVO.id_apoyo%TYPE;
    v_tecnologico APOYO_EDUCATIVO.id_apoyo%TYPE;

    v_id_material_a    ASIGNACION_APOYO.id_asignacion%TYPE;
    v_id_tutoria_a     ASIGNACION_APOYO.id_asignacion%TYPE;
    v_id_mentoria_a    ASIGNACION_APOYO.id_asignacion%TYPE;
    v_id_tecnologico_a ASIGNACION_APOYO.id_asignacion%TYPE;
    v_id_material_b    ASIGNACION_APOYO.id_asignacion%TYPE;

    v_id_otro_semestre ASIGNACION_APOYO.id_asignacion%TYPE;
    v_id_otro_anio     ASIGNACION_APOYO.id_asignacion%TYPE;

    v_total_inicial NUMBER;
    v_audit_inicial NUMBER;
    v_audit_antes   NUMBER;
    v_audit_despues NUMBER;
    v_cantidad     NUMBER;
    v_filas        NUMBER;
    v_error        NUMBER;
    v_texto        VARCHAR2(25);

    -----------------------------------------------------------
    -- Auxiliares locales: no crean objetos almacenados.
    -----------------------------------------------------------

    PROCEDURE comprobar (
        p_obtenido IN NUMBER,
        p_esperado IN NUMBER,
        p_mensaje  IN VARCHAR2
    )
    IS
    BEGIN
        IF p_obtenido IS NULL OR p_obtenido <> p_esperado THEN
            RAISE_APPLICATION_ERROR(
                -20990,
                p_mensaje ||
                ' | Esperado: ' || p_esperado ||
                ' | Obtenido: ' || NVL(TO_CHAR(p_obtenido), 'NULL')
            );
        END IF;
    END comprobar;

    FUNCTION cantidad (
        p_matricula IN NUMBER,
        p_semestre  IN NUMBER,
        p_apoyo     IN NUMBER
    ) RETURN NUMBER
    IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_total
        FROM ASIGNACION_APOYO
        WHERE id_matricula = p_matricula
          AND semestre = p_semestre
          AND (p_apoyo IS NULL OR id_apoyo = p_apoyo);

        RETURN v_total;
    END cantidad;

    FUNCTION identificador (
        p_matricula IN NUMBER,
        p_semestre  IN NUMBER,
        p_apoyo     IN NUMBER
    ) RETURN NUMBER
    IS
        v_id ASIGNACION_APOYO.id_asignacion%TYPE;
    BEGIN
        SELECT id_asignacion
        INTO v_id
        FROM ASIGNACION_APOYO
        WHERE id_matricula = p_matricula
          AND semestre = p_semestre
          AND id_apoyo = p_apoyo;

        RETURN v_id;
    END identificador;

    FUNCTION eventos
        RETURN NUMBER
    IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_total
        FROM AUDITORIA_ASIGNACION;

        RETURN v_total;
    END eventos;

BEGIN
    -----------------------------------------------------------
    -- 3.1 Comprobar que el espacio de pruebas esta libre.
    -----------------------------------------------------------

    SELECT COUNT(*)
    INTO v_cantidad
    FROM ESCUELA
    WHERE id_escuela = 999999;

    comprobar(v_cantidad, 0,
              'El ID de escuela de prueba esta ocupado');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM ESTUDIANTE
    WHERE id_estudiante IN (99999991, 99999992);

    comprobar(v_cantidad, 0,
              'Los IDs de estudiantes estan ocupados');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM CURSO
    WHERE id_curso IN (9998, 9999)
       OR codigo IN ('P98', 'P99');

    comprobar(v_cantidad, 0,
              'Los cursos de prueba estan ocupados');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM ASIGNATURA
    WHERE id_asignatura IN (999991, 999992)
       OR codigo IN ('EP2_PRUEBA_A', 'EP2_PRUEBA_B');

    comprobar(v_cantidad, 0,
              'Las asignaturas de prueba estan ocupadas');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM APOYO_EDUCATIVO
    WHERE id_apoyo IN (
        c_tutoria_a, c_material_a,
        c_tutoria_b, c_material_b
    );

    comprobar(v_cantidad, 0,
              'Los IDs de apoyos estan ocupados');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM MATRICULA
    WHERE anio IN (2098, 2099)
       OR id_matricula IN (
           c_matricula_a,
           c_matricula_b,
           c_matricula_c
       );

    comprobar(v_cantidad, 0,
              'Los anios o matriculas de prueba estan ocupados');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM RENDIMIENTO_ACADEMICO
    WHERE id_rendimiento BETWEEN 9999999911 AND 9999999916;

    comprobar(v_cantidad, 0,
              'Los IDs de rendimientos estan ocupados');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM DIAGNOSTICO_ESTUDIANTE
    WHERE id_diagnostico BETWEEN 9999999921 AND 9999999926;

    comprobar(v_cantidad, 0,
              'Los IDs de diagnosticos estan ocupados');

    -- Se utilizan los apoyos transversales del catalogo actual.
    SELECT id_apoyo
    INTO v_mentoria
    FROM APOYO_EDUCATIVO
    WHERE tipo_apoyo = 'MENTORIA'
      AND id_asignatura IS NULL;

    SELECT id_apoyo
    INTO v_tecnologico
    FROM APOYO_EDUCATIVO
    WHERE tipo_apoyo = 'APOYO_TECNOLOGICO'
      AND id_asignatura IS NULL;

    v_total_inicial :=
        PKG_APOYO_EDUCATIVO.fn_total_recomendaciones;

    v_audit_inicial := eventos;

    -----------------------------------------------------------
    -- 3.2 Crear los datos temporales.
    -----------------------------------------------------------

    INSERT INTO ESCUELA (id_escuela, nombre)
    VALUES (999999, 'Escuela temporal EP2');

    INSERT INTO ESTUDIANTE (
        id_estudiante, nombres, apellidos
    )
    VALUES (
        99999991, 'Estudiante', 'Prueba A'
    );

    INSERT INTO ESTUDIANTE (
        id_estudiante, nombres, apellidos
    )
    VALUES (
        99999992, 'Estudiante', 'Prueba B'
    );

    INSERT INTO CURSO (id_curso, codigo, nombre)
    VALUES (9998, 'P98', 'Curso temporal A');

    INSERT INTO CURSO (id_curso, codigo, nombre)
    VALUES (9999, 'P99', 'Curso temporal B');

    INSERT INTO ASIGNATURA (
        id_asignatura, id_curso, codigo, nombre
    )
    VALUES (
        999991, 9998, 'EP2_PRUEBA_A', 'Asignatura temporal A'
    );

    INSERT INTO ASIGNATURA (
        id_asignatura, id_curso, codigo, nombre
    )
    VALUES (
        999992, 9999, 'EP2_PRUEBA_B', 'Asignatura temporal B'
    );

    INSERT INTO APOYO_EDUCATIVO (
        id_apoyo, id_asignatura, tipo_apoyo, nombre
    )
    VALUES (
        c_tutoria_a, 999991, 'TUTORIA', 'Tutoria temporal A'
    );

    INSERT INTO APOYO_EDUCATIVO (
        id_apoyo, id_asignatura, tipo_apoyo, nombre
    )
    VALUES (
        c_material_a, 999991,
        'MATERIAL_EDUCATIVO', 'Material temporal A'
    );

    INSERT INTO APOYO_EDUCATIVO (
        id_apoyo, id_asignatura, tipo_apoyo, nombre
    )
    VALUES (
        c_tutoria_b, 999992, 'TUTORIA', 'Tutoria temporal B'
    );

    INSERT INTO APOYO_EDUCATIVO (
        id_apoyo, id_asignatura, tipo_apoyo, nombre
    )
    VALUES (
        c_material_b, 999992,
        'MATERIAL_EDUCATIVO', 'Material temporal B'
    );

    INSERT INTO MATRICULA (
        id_matricula, id_estudiante, id_escuela, id_curso, anio
    )
    VALUES (
        c_matricula_a, 99999991, 999999, 9998, 2098
    );

    INSERT INTO MATRICULA (
        id_matricula, id_estudiante, id_escuela, id_curso, anio
    )
    VALUES (
        c_matricula_b, 99999992, 999999, 9999, 2098
    );

    INSERT INTO MATRICULA (
        id_matricula, id_estudiante, id_escuela, id_curso, anio
    )
    VALUES (
        c_matricula_c, 99999991, 999999, 9998, 2099
    );

    -- Todas las matriculas tienen diagnosticos completos
    -- y rendimientos para ambos semestres.
    FOR s IN 1..2 LOOP

        INSERT INTO RENDIMIENTO_ACADEMICO (
            id_rendimiento, id_matricula,
            id_asignatura, semestre, promedio
        )
        VALUES (
            9999999910 + s, c_matricula_a,
            999991, s, 5.5
        );

        INSERT INTO RENDIMIENTO_ACADEMICO (
            id_rendimiento, id_matricula,
            id_asignatura, semestre, promedio
        )
        VALUES (
            9999999912 + s, c_matricula_b,
            999992, s, 5.5
        );

        INSERT INTO RENDIMIENTO_ACADEMICO (
            id_rendimiento, id_matricula,
            id_asignatura, semestre, promedio
        )
        VALUES (
            9999999914 + s, c_matricula_c,
            999991, s, 5.5
        );

        INSERT INTO DIAGNOSTICO_ESTUDIANTE (
            id_diagnostico, id_matricula, semestre,
            nivel_apoyo_hogar,
            nivel_socioeconomico,
            nivel_acceso_recursos
        )
        VALUES (
            9999999920 + s, c_matricula_a, s,
            'ALTO', 'ALTO', 'ALTO'
        );

        INSERT INTO DIAGNOSTICO_ESTUDIANTE (
            id_diagnostico, id_matricula, semestre,
            nivel_apoyo_hogar,
            nivel_socioeconomico,
            nivel_acceso_recursos
        )
        VALUES (
            9999999922 + s, c_matricula_b, s,
            'ALTO', 'ALTO', 'ALTO'
        );

        INSERT INTO DIAGNOSTICO_ESTUDIANTE (
            id_diagnostico, id_matricula, semestre,
            nivel_apoyo_hogar,
            nivel_socioeconomico,
            nivel_acceso_recursos
        )
        VALUES (
            9999999924 + s, c_matricula_c, s,
            'ALTO', 'ALTO', 'ALTO'
        );

    END LOOP;

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 3.99
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 4.00
    WHERE id_matricula = c_matricula_b
      AND semestre = 1;

    UPDATE DIAGNOSTICO_ESTUDIANTE
    SET nivel_apoyo_hogar = 'BAJO',
        nivel_socioeconomico = 'BAJO',
        nivel_acceso_recursos = 'BAJO'
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    -- Un nivel socioeconomico bajo por si solo no basta
    -- para recomendar apoyo tecnologico.
    UPDATE DIAGNOSTICO_ESTUDIANTE
    SET nivel_socioeconomico = 'BAJO'
    WHERE id_matricula = c_matricula_b
      AND semestre = 1;

    -----------------------------------------------------------
    -- Controles de otros periodos.
    --
    -- A/semestre 2 y C/semestre 1 mantienen sus diagnosticos
    -- con todos los niveles ALTO.
    --
    -- Se insertan deliberadamente recomendaciones que ya no
    -- corresponden a esos diagnosticos. Simulan recomendaciones
    -- pendientes de reprocesar en periodos distintos de 2098/1.
    --
    -- Si el proceso invadiera esos periodos, intentaria retirarlas.
    -- Al procesar solamente 2098/1, deben permanecer intactas.
    -----------------------------------------------------------

    SELECT SEQ_ASIGNACION_APOYO.NEXTVAL
    INTO v_id_otro_semestre
    FROM dual;

    INSERT INTO ASIGNACION_APOYO (
        id_asignacion, id_matricula, id_apoyo, semestre
    )
    VALUES (
        v_id_otro_semestre, c_matricula_a, v_mentoria, 2
    );

    SELECT SEQ_ASIGNACION_APOYO.NEXTVAL
    INTO v_id_otro_anio
    FROM dual;

    INSERT INTO ASIGNACION_APOYO (
        id_asignacion, id_matricula, id_apoyo, semestre
    )
    VALUES (
        v_id_otro_anio, c_matricula_c, v_tecnologico, 1
    );

    -----------------------------------------------------------
    -- 3.3 Funcion con parametro utilizada desde PL/SQL.
    -----------------------------------------------------------

    v_texto :=
        PKG_APOYO_EDUCATIVO.fn_clasificar_promedio(3.99);

    IF v_texto IS NULL OR v_texto <> 'TUTORIA_Y_MATERIAL' THEN
        RAISE_APPLICATION_ERROR(
            -20991,
            'Clasificacion incorrecta del promedio 3.99.'
        );
    END IF;

    -----------------------------------------------------------
    -- 3.4 Primera generacion.
    --
    -- A: material, tutoria, mentoria y apoyo tecnologico.
    -- B: solo material.
    -----------------------------------------------------------

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, NULL), 4,
              'A debe tener cuatro recomendaciones');

    comprobar(cantidad(c_matricula_b, 1, NULL), 1,
              'B debe tener una recomendacion');

    comprobar(cantidad(c_matricula_a, 1, c_material_a), 1,
              'Falta material para A');

    comprobar(cantidad(c_matricula_a, 1, c_tutoria_a), 1,
              'Falta tutoria para A');

    comprobar(cantidad(c_matricula_a, 1, v_mentoria), 1,
              'Falta mentoria para A');

    comprobar(cantidad(c_matricula_a, 1, v_tecnologico), 1,
              'Falta apoyo tecnologico para A');

    comprobar(cantidad(c_matricula_b, 1, c_material_b), 1,
              'B con promedio 4.0 debe recibir material');

    comprobar(cantidad(c_matricula_b, 1, c_tutoria_b), 0,
              'B con promedio 4.0 no debe recibir tutoria');

    comprobar(cantidad(c_matricula_b, 1, v_tecnologico), 0,
              'Un solo nivel bajo no justifica apoyo tecnologico');

    comprobar(eventos, v_audit_antes + 5,
              'La primera generacion debe producir cinco INSERT');

    comprobar(
        PKG_APOYO_EDUCATIVO.fn_total_recomendaciones,
        v_total_inicial + 7,
        'El total debe incluir cinco nuevas y dos de otros periodos'
    );

    v_id_material_a :=
        identificador(c_matricula_a, 1, c_material_a);

    v_id_tutoria_a :=
        identificador(c_matricula_a, 1, c_tutoria_a);

    v_id_mentoria_a :=
        identificador(c_matricula_a, 1, v_mentoria);

    v_id_tecnologico_a :=
        identificador(c_matricula_a, 1, v_tecnologico);

    v_id_material_b :=
        identificador(c_matricula_b, 1, c_material_b);

    DBMS_OUTPUT.PUT_LINE('OK: primera generacion y cuatro reglas.');

    -----------------------------------------------------------
    -- 3.5 Repeticion sin cambios.
    -----------------------------------------------------------

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(eventos, v_audit_antes,
              'La repeticion no debe generar auditoria adicional');

    comprobar(
        identificador(c_matricula_a, 1, c_material_a),
        v_id_material_a,
        'Debe conservarse el ID del material A'
    );

    comprobar(
        identificador(c_matricula_a, 1, c_tutoria_a),
        v_id_tutoria_a,
        'Debe conservarse el ID de la tutoria A'
    );

    comprobar(
        identificador(c_matricula_a, 1, v_mentoria),
        v_id_mentoria_a,
        'Debe conservarse el ID de la mentoria A'
    );

    comprobar(
        identificador(c_matricula_a, 1, v_tecnologico),
        v_id_tecnologico_a,
        'Debe conservarse el ID del apoyo tecnologico A'
    );

    comprobar(
        identificador(c_matricula_b, 1, c_material_b),
        v_id_material_b,
        'Debe conservarse el ID del material B'
    );

    comprobar(cantidad(c_matricula_a, 1, NULL), 4,
              'No deben duplicarse las recomendaciones de A');

    comprobar(cantidad(c_matricula_b, 1, NULL), 1,
              'No deben duplicarse las recomendaciones de B');

    DBMS_OUTPUT.PUT_LINE('OK: repeticion sin cambios ni nuevos IDs.');

    -----------------------------------------------------------
    -- 3.6 Correccion a 4.0: retirar solo la tutoria.
    -----------------------------------------------------------

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 4.00
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, c_tutoria_a), 0,
              'La tutoria debe retirarse al llegar a 4.0');

    comprobar(
        identificador(c_matricula_a, 1, c_material_a),
        v_id_material_a,
        'El material debe conservar su ID al llegar a 4.0'
    );

    comprobar(cantidad(c_matricula_a, 1, NULL), 3,
              'A debe conservar material y los dos apoyos transversales');

    comprobar(eventos, v_audit_antes + 1,
              'Debe existir solamente una eliminacion');

    -----------------------------------------------------------
    -- 3.7 Correccion a 4.99: no cambia ninguna recomendacion.
    -----------------------------------------------------------

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 4.99
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(eventos, v_audit_antes,
              'Pasar de 4.0 a 4.99 no debe modificar recomendaciones');

    comprobar(
        identificador(c_matricula_a, 1, c_material_a),
        v_id_material_a,
        'El material debe conservar el mismo ID con 4.99'
    );

    -----------------------------------------------------------
    -- 3.8 Correccion a 5.0: retirar el material.
    -----------------------------------------------------------

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 5.00
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, c_material_a), 0,
              'El material debe retirarse al llegar a 5.0');

    comprobar(cantidad(c_matricula_a, 1, NULL), 2,
              'A debe conservar solamente los apoyos transversales');

    comprobar(
        identificador(c_matricula_a, 1, v_mentoria),
        v_id_mentoria_a,
        'La mentoria debe conservar su ID'
    );

    comprobar(
        identificador(c_matricula_a, 1, v_tecnologico),
        v_id_tecnologico_a,
        'El apoyo tecnologico debe conservar su ID'
    );

    comprobar(eventos, v_audit_antes + 1,
              'Al llegar a 5.0 debe retirarse solo el material');

    DBMS_OUTPUT.PUT_LINE('OK: limites 4.0 y 5.0 y conservacion de IDs.');

    -----------------------------------------------------------
    -- 3.9 Correccion del diagnostico.
    --
    -- Acceso bajo con nivel socioeconomico alto:
    -- no corresponde apoyo tecnologico.
    -- Hogar alto: no corresponde mentoria.
    -----------------------------------------------------------

    UPDATE DIAGNOSTICO_ESTUDIANTE
    SET nivel_apoyo_hogar = 'ALTO',
        nivel_socioeconomico = 'ALTO',
        nivel_acceso_recursos = 'BAJO'
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, NULL), 0,
              'Deben retirarse los dos apoyos transversales');

    comprobar(eventos, v_audit_antes + 2,
              'Deben registrarse dos eliminaciones');

    -- Nivel socioeconomico bajo y acceso alto:
    -- tampoco corresponde apoyo tecnologico.
    UPDATE DIAGNOSTICO_ESTUDIANTE
    SET nivel_socioeconomico = 'BAJO',
        nivel_acceso_recursos = 'ALTO'
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, NULL), 0,
              'Un solo nivel bajo no debe generar apoyo tecnologico');

    comprobar(eventos, v_audit_antes,
              'No debe existir DML si no cambian las recomendaciones');

    -----------------------------------------------------------
    -- 3.10 Volver a necesitar los cuatro apoyos.
    -----------------------------------------------------------

    UPDATE RENDIMIENTO_ACADEMICO
    SET promedio = 3.99
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    UPDATE DIAGNOSTICO_ESTUDIANTE
    SET nivel_apoyo_hogar = 'BAJO',
        nivel_socioeconomico = 'BAJO',
        nivel_acceso_recursos = 'BAJO'
    WHERE id_matricula = c_matricula_a
      AND semestre = 1;

    v_audit_antes := eventos;

    PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2098, 1);

    comprobar(cantidad(c_matricula_a, 1, NULL), 4,
              'Deben incorporarse nuevamente los cuatro apoyos');

    comprobar(eventos, v_audit_antes + 4,
              'Deben registrarse cuatro nuevas inserciones');

    -- Los apoyos retirados y luego incorporados son nuevas filas.
    -- El material B nunca dejo de corresponder: conserva su ID.
    comprobar(
        identificador(c_matricula_b, 1, c_material_b),
        v_id_material_b,
        'La recomendacion de B debe conservar su ID en todo el proceso'
    );

    DBMS_OUTPUT.PUT_LINE('OK: cambios de diagnostico e incorporaciones.');

    -----------------------------------------------------------
    -- 3.11 Proteccion de otros semestres y anios.
    --
    -- Aunque los diagnosticos de estos controles no justifican
    -- sus recomendaciones, procesar 2098/1 no debe retirarlas.
    -----------------------------------------------------------

    comprobar(cantidad(c_matricula_a, 2, NULL), 1,
              'El segundo semestre de A debe permanecer intacto');

    comprobar(
        identificador(c_matricula_a, 2, v_mentoria),
        v_id_otro_semestre,
        'Debe conservarse el ID del otro semestre'
    );

    comprobar(cantidad(c_matricula_c, 1, NULL), 1,
              'La recomendacion del anio 2099 debe permanecer intacta');

    comprobar(
        identificador(c_matricula_c, 1, v_tecnologico),
        v_id_otro_anio,
        'Debe conservarse el ID del otro anio'
    );

    DBMS_OUTPUT.PUT_LINE('OK: otros anios y semestres protegidos.');

    -----------------------------------------------------------
    -- 3.12 INSERT incompatible: debe fallar por el trigger de fila.
    -----------------------------------------------------------

    v_audit_antes := eventos;
    v_error := 0;

    BEGIN
        INSERT INTO ASIGNACION_APOYO (
            id_asignacion, id_matricula, id_apoyo, semestre
        )
        VALUES (
            SEQ_ASIGNACION_APOYO.NEXTVAL,
            c_matricula_a,
            c_tutoria_b,
            1
        );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20010 THEN
                v_error := 1;
                DBMS_OUTPUT.PUT_LINE(
                    'OK: el trigger rechazo un apoyo de otro curso.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    comprobar(v_error, 1,
              'El INSERT incompatible debia ser rechazado');

    comprobar(cantidad(c_matricula_a, 1, c_tutoria_b), 0,
              'El apoyo incompatible no debe quedar registrado');

    comprobar(eventos, v_audit_antes,
              'La operacion rechazada no debe dejar auditoria');

    comprobar(cantidad(c_matricula_a, 1, v_mentoria), 1,
              'El trigger debe permitir mentoria transversal');

    comprobar(cantidad(c_matricula_a, 1, v_tecnologico), 1,
              'El trigger debe permitir apoyo tecnologico transversal');

    -----------------------------------------------------------
    -- 3.13 Una sentencia que afecta cinco filas.
    --
    -- UPDATE deliberadamente sin cambiar el valor para demostrar
    -- los niveles de ejecucion de los triggers.
    -- El procedimiento de negocio no realiza este UPDATE.
    -----------------------------------------------------------

    v_audit_antes := eventos;

    UPDATE ASIGNACION_APOYO
    SET semestre = semestre
    WHERE id_matricula IN (c_matricula_a, c_matricula_b)
      AND semestre = 1;

    v_filas := SQL%ROWCOUNT;

    comprobar(v_filas, 5,
              'La sentencia debe afectar cinco filas');

    comprobar(eventos, v_audit_antes + 1,
              'Cinco filas en una sentencia generan un evento');

    DBMS_OUTPUT.PUT_LINE(
        'OK: cinco filas validadas y un evento de auditoria.'
    );

    -----------------------------------------------------------
    -- 3.14 Una sentencia que afecta cero filas.
    -----------------------------------------------------------

    v_audit_antes := eventos;

    UPDATE ASIGNACION_APOYO
    SET semestre = semestre
    WHERE 1 = 0;

    v_filas := SQL%ROWCOUNT;

    comprobar(v_filas, 0,
              'La sentencia debe afectar cero filas');

    comprobar(eventos, v_audit_antes + 1,
              'Una sentencia con cero filas tambien genera un evento');

    DBMS_OUTPUT.PUT_LINE(
        'OK: cero filas afectadas y un evento por sentencia.'
    );

    -----------------------------------------------------------
    -- 3.15 UPDATE de varias filas con una combinacion invalida.
    --
    -- Fila A:
    -- intenta trasladar su tutoria del semestre 1 al semestre 2.
    -- Es compatible con el curso y no existe esa combinacion.
    --
    -- Fila B:
    -- intenta cambiar su material por la tutoria del curso A
    -- y trasladarlo al semestre 2. El curso es incompatible.
    --
    -- La sentencia debe rechazarse completamente.
    -- No se presupone en que orden Oracle visita las filas.
    -----------------------------------------------------------

    -- La tutoria A fue retirada y reincorporada en pruebas previas.
    -- Se obtiene su identificador actual para comprobarlo despues.
    v_id_tutoria_a :=
        identificador(c_matricula_a, 1, c_tutoria_a);

    comprobar(cantidad(c_matricula_a, 2, c_tutoria_a), 0,
              'No debe existir tutoria A en el segundo semestre');

    v_audit_antes := eventos;
    v_error := 0;

    BEGIN
        UPDATE ASIGNACION_APOYO
        SET id_apoyo = c_tutoria_a,
            semestre = 2
        WHERE semestre = 1
          AND (
              (id_matricula = c_matricula_a
               AND id_apoyo = c_tutoria_a)
              OR
              (id_matricula = c_matricula_b
               AND id_apoyo = c_material_b)
          );

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20010 THEN
                v_error := 1;
                DBMS_OUTPUT.PUT_LINE(
                    'OK: rechazo de UPDATE con una fila incompatible.'
                );
            ELSE
                RAISE;
            END IF;
    END;

    comprobar(v_error, 1,
              'El UPDATE incompatible debia ser rechazado');

    comprobar(
        identificador(c_matricula_a, 1, c_tutoria_a),
        v_id_tutoria_a,
        'La tutoria A debe conservar su ID y su semestre original'
    );

    comprobar(cantidad(c_matricula_a, 2, c_tutoria_a), 0,
              'No debe quedar aplicado el traslado de la tutoria A');

    comprobar(
        identificador(c_matricula_b, 1, c_material_b),
        v_id_material_b,
        'El material B debe conservar su ID y su semestre original'
    );

    comprobar(cantidad(c_matricula_b, 2, c_tutoria_a), 0,
              'B no debe recibir una tutoria del curso A');

    comprobar(
        identificador(c_matricula_a, 2, v_mentoria),
        v_id_otro_semestre,
        'El control del segundo semestre debe permanecer intacto'
    );

    comprobar(eventos, v_audit_antes,
              'El UPDATE rechazado no debe dejar auditoria');

    DBMS_OUTPUT.PUT_LINE(
        'OK: la sentencia rechazada no dejo cambios parciales.'
    );

    -----------------------------------------------------------
    -- 3.16 Procedimiento publico sin parametros desde PL/SQL.
    -----------------------------------------------------------

    PKG_APOYO_EDUCATIVO.pr_resumen_recomendaciones;

    -----------------------------------------------------------
    -- 3.17 Restaurar todos los datos de esta prueba.
    -----------------------------------------------------------

    ROLLBACK;

    comprobar(
        PKG_APOYO_EDUCATIVO.fn_total_recomendaciones,
        v_total_inicial,
        'El total original debe restaurarse'
    );

    v_audit_despues := eventos;

    comprobar(v_audit_despues, v_audit_inicial,
              'La auditoria de prueba debe revertirse');

    SELECT COUNT(*)
    INTO v_cantidad
    FROM MATRICULA
    WHERE id_matricula IN (
        c_matricula_a,
        c_matricula_b,
        c_matricula_c
    );

    comprobar(v_cantidad, 0,
              'Las matriculas temporales deben desaparecer');

    DBMS_OUTPUT.PUT_LINE(
        'PRUEBAS CONTROLADAS COMPLETADAS. DATOS RESTAURADOS.'
    );

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

---------------------------------------------------------------
-- 4. PROCEDIMIENTOS PUBLICOS MEDIANTE CALL
--
-- El modelo revisado contiene matriculas del anio 2026.
-- Esta seccion trabaja temporalmente sobre esos datos.
-- La segunda llamada debe informar:
-- Agregadas: 0 | Retiradas: 0.
---------------------------------------------------------------

CALL PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2026, 1);

CALL PKG_APOYO_EDUCATIVO.pr_actualizar_recomendaciones(2026, 1);

CALL PKG_APOYO_EDUCATIVO.pr_resumen_recomendaciones();

SELECT
    PKG_APOYO_EDUCATIVO.fn_total_recomendaciones()
        AS total_durante_la_prueba
FROM dual;

SELECT operacion,
       COUNT(*) AS eventos_registrados
FROM AUDITORIA_ASIGNACION
GROUP BY operacion
ORDER BY operacion;

-- Revierte las recomendaciones y la auditoria generadas
-- por las demostraciones CALL.
ROLLBACK;

---------------------------------------------------------------
-- 5. ACCESO A UN COMPONENTE PRIVADO
--
-- PRUEBA NEGATIVA INTENCIONAL, UBICADA AL FINAL.
-- Debe aparecer PLS-00302 indicando que el componente
-- PR_AJUSTAR_RECOMENDACION debe declararse.
--
-- No debe ejecutarse el procedimiento ni modificarse datos.
---------------------------------------------------------------

DECLARE
    v_altas NUMBER := 0;
    v_bajas NUMBER := 0;
BEGIN
    PKG_APOYO_EDUCATIVO.pr_ajustar_recomendacion(
        NULL,
        1,
        NULL,
        NULL,
        0,
        v_altas,
        v_bajas
    );
END;
/