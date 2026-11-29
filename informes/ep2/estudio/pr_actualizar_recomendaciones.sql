-- MATERIAL DE ESTUDIO: objeto independiente extraido del package PKG_APOYO_EDUCATIVO.
-- No reemplaza ni modifica los archivos originales del proyecto.
-- Si se ejecuta, crea otro objeto PL/SQL fuera del package.
-- Dependencias para ejecutarlo: Funciones/procedimientos independientes: fn_clasificar_promedio y pr_ajustar_recomendacion.

CREATE OR REPLACE PROCEDURE pr_actualizar_recomendaciones (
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
/

SHOW ERRORS PROCEDURE pr_actualizar_recomendaciones;
