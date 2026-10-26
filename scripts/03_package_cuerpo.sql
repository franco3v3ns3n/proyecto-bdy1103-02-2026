-- 03_package_cuerpo.sql

CREATE OR REPLACE PACKAGE BODY PKG_APOYO_EDUCATIVO IS

    -- Constantes privadas: limites de las reglas academicas.
    c_limite_tutoria  CONSTANT NUMBER := 4;
    c_limite_material CONSTANT NUMBER := 5;

    ------------------------------------------------------------
    -- FUNCION PUBLICA CON PARAMETRO
    ------------------------------------------------------------
    FUNCTION fn_clasificar_promedio (
        p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
    ) RETURN VARCHAR2
    IS
    BEGIN
        -- La funcion tambien puede recibir valores directamente
        -- desde SQL o PL/SQL, fuera de una fila de rendimiento.
        IF p_promedio IS NULL
           OR p_promedio < 1
           OR p_promedio > 7 THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'El promedio debe tener un valor entre 1 y 7.'
            );
        END IF;

        IF p_promedio < c_limite_tutoria THEN
            RETURN 'TUTORIA_Y_MATERIAL';

        ELSIF p_promedio < c_limite_material THEN
            RETURN 'MATERIAL_EDUCATIVO';

        ELSE
            RETURN 'SIN_APOYO';
        END IF;
    END fn_clasificar_promedio;

    ------------------------------------------------------------
    -- FUNCION PUBLICA SIN PARAMETROS
    ------------------------------------------------------------
    FUNCTION fn_total_recomendaciones
        RETURN NUMBER
    IS
        v_total NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_total
        FROM ASIGNACION_APOYO;

        RETURN v_total;
    END fn_total_recomendaciones;

    ------------------------------------------------------------
    -- PROCEDIMIENTO PRIVADO
    --
    -- Aplica una decision ya tomada por el procedimiento publico.
    -- No vuelve a evaluar notas ni diagnosticos.
    --
    -- p_requerido = 1: el apoyo corresponde.
    -- p_requerido = 0: el apoyo no corresponde.
    ------------------------------------------------------------
    PROCEDURE pr_ajustar_recomendacion (
        p_id_matricula IN ASIGNACION_APOYO.id_matricula%TYPE,
        p_semestre    IN ASIGNACION_APOYO.semestre%TYPE,
        p_id_apoyo    IN ASIGNACION_APOYO.id_apoyo%TYPE,
        p_id_actual   IN ASIGNACION_APOYO.id_asignacion%TYPE,
        p_requerido   IN NUMBER,
        p_altas       IN OUT NUMBER,
        p_bajas       IN OUT NUMBER
    )
    IS
    BEGIN
        IF p_requerido = 1 AND p_id_actual IS NULL THEN

            INSERT INTO ASIGNACION_APOYO (
                id_asignacion,
                id_matricula,
                id_apoyo,
                semestre
            )
            VALUES (
                SEQ_ASIGNACION_APOYO.NEXTVAL,
                p_id_matricula,
                p_id_apoyo,
                p_semestre
            );

            p_altas := p_altas + SQL%ROWCOUNT;

        ELSIF p_requerido = 0 AND p_id_actual IS NOT NULL THEN

            DELETE FROM ASIGNACION_APOYO
            WHERE id_asignacion = p_id_actual;

            p_bajas := p_bajas + SQL%ROWCOUNT;

        END IF;

        -- En los otros dos casos no se ejecuta ninguna modificacion.
    END pr_ajustar_recomendacion;

    ------------------------------------------------------------
    -- PROCEDIMIENTO PUBLICO CON PARAMETROS
    ------------------------------------------------------------
    PROCEDURE pr_actualizar_recomendaciones (
        p_anio     IN MATRICULA.anio%TYPE,
        p_semestre IN ASIGNACION_APOYO.semestre%TYPE
    )
    IS
        CURSOR c_matriculas IS
            SELECT id_matricula,
                   id_curso
            FROM MATRICULA
            WHERE anio = p_anio
            ORDER BY id_matricula;

        -- Una fila por apoyo del catalogo.
        -- Los LEFT JOIN permiten reconocer apoyos sin rendimiento
        -- asociado y recomendaciones que todavia no existen.
        CURSOR c_apoyos (
            p_matricula IN MATRICULA.id_matricula%TYPE,
            p_sem       IN ASIGNACION_APOYO.semestre%TYPE
        ) IS
            SELECT ae.id_apoyo,
                   ae.tipo_apoyo,
                   a.id_curso AS curso_apoyo,
                   ra.promedio,
                   aa.id_asignacion AS id_actual
            FROM APOYO_EDUCATIVO ae
                 LEFT JOIN ASIGNATURA a
                    ON a.id_asignatura = ae.id_asignatura
                 LEFT JOIN RENDIMIENTO_ACADEMICO ra
                    ON ra.id_asignatura = ae.id_asignatura
                   AND ra.id_matricula = p_matricula
                   AND ra.semestre = p_sem
                 LEFT JOIN ASIGNACION_APOYO aa
                    ON aa.id_apoyo = ae.id_apoyo
                   AND aa.id_matricula = p_matricula
                   AND aa.semestre = p_sem
            ORDER BY ae.id_apoyo;

        v_apoyo_hogar
            DIAGNOSTICO_ESTUDIANTE.nivel_apoyo_hogar%TYPE;

        v_nivel_socioeconomico
            DIAGNOSTICO_ESTUDIANTE.nivel_socioeconomico%TYPE;

        v_acceso_recursos
            DIAGNOSTICO_ESTUDIANTE.nivel_acceso_recursos%TYPE;

        v_clasificacion VARCHAR2(25);
        v_requerido    NUMBER;

        v_total_matriculas NUMBER;
        v_procesadas       NUMBER := 0;
        v_altas            NUMBER := 0;
        v_bajas            NUMBER := 0;
        v_conservadas      NUMBER := 0;
    BEGIN
        IF p_anio IS NULL THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'Debe indicar el anio que se procesara.'
            );
        END IF;

        IF p_semestre IS NULL OR p_semestre NOT IN (1, 2) THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'El semestre debe ser 1 o 2.'
            );
        END IF;

        SELECT COUNT(*)
        INTO v_total_matriculas
        FROM MATRICULA
        WHERE anio = p_anio;

        IF v_total_matriculas = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'No existen matriculas para el anio indicado.'
            );
        END IF;

        FOR m IN c_matriculas LOOP

            -- Supuesto acordado: existe el diagnostico del periodo.
            -- No se implementa un flujo de carga pendiente.
            SELECT nivel_apoyo_hogar,
                   nivel_socioeconomico,
                   nivel_acceso_recursos
            INTO v_apoyo_hogar,
                 v_nivel_socioeconomico,
                 v_acceso_recursos
            FROM DIAGNOSTICO_ESTUDIANTE
            WHERE id_matricula = m.id_matricula
              AND semestre = p_semestre;

            FOR a IN c_apoyos(m.id_matricula, p_semestre) LOOP

                v_requerido := 0;

                IF a.tipo_apoyo IN (
                    'TUTORIA',
                    'MATERIAL_EDUCATIVO'
                ) THEN

                    -- Solo se considera rendimiento de una
                    -- asignatura del curso de esta matricula.
                    IF a.curso_apoyo = m.id_curso
                       AND a.promedio IS NOT NULL THEN

                        v_clasificacion :=
                            fn_clasificar_promedio(a.promedio);

                        IF a.tipo_apoyo = 'MATERIAL_EDUCATIVO'
                           AND v_clasificacion IN (
                               'TUTORIA_Y_MATERIAL',
                               'MATERIAL_EDUCATIVO'
                           ) THEN

                            v_requerido := 1;

                        ELSIF a.tipo_apoyo = 'TUTORIA'
                              AND v_clasificacion =
                                  'TUTORIA_Y_MATERIAL' THEN

                            v_requerido := 1;
                        END IF;
                    END IF;

                ELSIF a.tipo_apoyo = 'MENTORIA' THEN

                    IF v_apoyo_hogar = 'BAJO' THEN
                        v_requerido := 1;
                    END IF;

                ELSIF a.tipo_apoyo = 'APOYO_TECNOLOGICO' THEN

                    IF v_nivel_socioeconomico = 'BAJO'
                       AND v_acceso_recursos = 'BAJO' THEN
                        v_requerido := 1;
                    END IF;

                END IF;

                IF v_requerido = 1 AND a.id_actual IS NOT NULL THEN
                    v_conservadas := v_conservadas + 1;
                END IF;

                pr_ajustar_recomendacion(
                    m.id_matricula,
                    p_semestre,
                    a.id_apoyo,
                    a.id_actual,
                    v_requerido,
                    v_altas,
                    v_bajas
                );

            END LOOP;

            v_procesadas := v_procesadas + 1;
        END LOOP;

        DBMS_OUTPUT.PUT_LINE(
            'Periodo procesado: ' || p_anio ||
            ', semestre ' || p_semestre
        );

        DBMS_OUTPUT.PUT_LINE(
            'Matriculas procesadas: ' || v_procesadas
        );

        DBMS_OUTPUT.PUT_LINE(
            'Agregadas: ' || v_altas ||
            ' | Retiradas: ' || v_bajas ||
            ' | Conservadas: ' || v_conservadas
        );

        DBMS_OUTPUT.PUT_LINE(
            'La transaccion queda pendiente de COMMIT o ROLLBACK.'
        );

        -- No se confirma la transaccion.
        -- No se capturan errores para convertirlos en mensajes
        -- de aparente exito: cualquier fallo se propaga al llamador.
    END pr_actualizar_recomendaciones;

    ------------------------------------------------------------
    -- PROCEDIMIENTO PUBLICO SIN PARAMETROS
    ------------------------------------------------------------
    PROCEDURE pr_resumen_recomendaciones
    IS
        CURSOR c_resumen IS
            SELECT m.anio,
                   aa.semestre,
                   es.id_escuela,
                   es.nombre AS escuela,
                   ae.tipo_apoyo,
                   COUNT(*) AS cantidad
            FROM ASIGNACION_APOYO aa
                 JOIN MATRICULA m
                    ON m.id_matricula = aa.id_matricula
                 JOIN ESCUELA es
                    ON es.id_escuela = m.id_escuela
                 JOIN APOYO_EDUCATIVO ae
                    ON ae.id_apoyo = aa.id_apoyo
            GROUP BY m.anio,
                     aa.semestre,
                     es.id_escuela,
                     es.nombre,
                     ae.tipo_apoyo
            ORDER BY m.anio,
                     aa.semestre,
                     es.id_escuela,
                     ae.tipo_apoyo;

        v_filas NUMBER := 0;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('RESUMEN GENERAL DE RECOMENDACIONES');

        FOR r IN c_resumen LOOP
            v_filas := v_filas + 1;

            DBMS_OUTPUT.PUT_LINE(
                'Anio: ' || r.anio ||
                ' | Semestre: ' || r.semestre ||
                ' | Escuela: ' || r.id_escuela || ' - ' || r.escuela ||
                ' | Apoyo: ' || r.tipo_apoyo ||
                ' | Cantidad: ' || r.cantidad
            );
        END LOOP;

        IF v_filas = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                'No hay recomendaciones registradas.'
            );
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            'Total general de recomendaciones: ' ||
            fn_total_recomendaciones
        );
    END pr_resumen_recomendaciones;

END PKG_APOYO_EDUCATIVO;
/

SHOW ERRORS PACKAGE BODY PKG_APOYO_EDUCATIVO;