SET SERVEROUTPUT ON;

CREATE OR REPLACE PROCEDURE generar_recomendaciones_apoyo (
    p_id_matricula IN MATRICULA.id_matricula%TYPE,
    p_semestre     IN DIAGNOSTICO_ESTUDIANTE.semestre%TYPE
)
IS

    CURSOR c_rendimientos IS
        SELECT ra.promedio,
               ra.id_asignatura
        FROM RENDIMIENTO_ACADEMICO ra
        WHERE ra.id_matricula = p_id_matricula
          AND ra.semestre = p_semestre;


    v_apoyo_hogar          DIAGNOSTICO_ESTUDIANTE.nivel_apoyo_hogar%TYPE;
    v_nivel_socioeconomico DIAGNOSTICO_ESTUDIANTE.nivel_socioeconomico%TYPE;
    v_acceso_recursos      DIAGNOSTICO_ESTUDIANTE.nivel_acceso_recursos%TYPE;

    v_promedio             RENDIMIENTO_ACADEMICO.promedio%TYPE;
    v_id_asignatura        ASIGNATURA.id_asignatura%TYPE;
    v_id_apoyo             APOYO_EDUCATIVO.id_apoyo%TYPE;
    v_id_asignacion        ASIGNACION_APOYO.id_asignacion%TYPE;

    v_tipo_apoyo           VARCHAR2(25);

BEGIN

    /* Obtener diagnóstico */
    SELECT nivel_apoyo_hogar,
           nivel_socioeconomico,
           nivel_acceso_recursos
    INTO v_apoyo_hogar,
         v_nivel_socioeconomico,
         v_acceso_recursos
    FROM DIAGNOSTICO_ESTUDIANTE
    WHERE id_matricula = p_id_matricula
      AND semestre = p_semestre;


    /* Obtener siguiente ID disponible */
    SELECT NVL(MAX(id_asignacion), 0) + 1
    INTO v_id_asignacion
    FROM ASIGNACION_APOYO;


    /* Analizar rendimiento por asignatura */
    OPEN c_rendimientos;

    LOOP

        FETCH c_rendimientos
        INTO v_promedio,
             v_id_asignatura;

        EXIT WHEN c_rendimientos%NOTFOUND;


        /* La función determina la necesidad académica */
        v_tipo_apoyo :=
            determinar_apoyo_academico(v_promedio);


        /* ====================================================
           MATERIAL + TUTORIA
           ==================================================== */

        IF v_tipo_apoyo = 'TUTORIA_Y_MATERIAL' THEN

            /* Material educativo */
            SELECT id_apoyo
            INTO v_id_apoyo
            FROM APOYO_EDUCATIVO
            WHERE id_asignatura = v_id_asignatura
              AND tipo_apoyo = 'MATERIAL_EDUCATIVO';


            INSERT INTO ASIGNACION_APOYO (
                id_asignacion,
                id_matricula,
                id_apoyo,
                semestre,
                prioridad,
                estado
            )
            VALUES (
                v_id_asignacion,
                p_id_matricula,
                v_id_apoyo,
                p_semestre,
                'MEDIA',
                'RECOMENDADO'
            );

            v_id_asignacion :=
                v_id_asignacion + 1;


            /* Tutoría */
            SELECT id_apoyo
            INTO v_id_apoyo
            FROM APOYO_EDUCATIVO
            WHERE id_asignatura = v_id_asignatura
              AND tipo_apoyo = 'TUTORIA';


            INSERT INTO ASIGNACION_APOYO (
                id_asignacion,
                id_matricula,
                id_apoyo,
                semestre,
                prioridad,
                estado
            )
            VALUES (
                v_id_asignacion,
                p_id_matricula,
                v_id_apoyo,
                p_semestre,
                'ALTA',
                'RECOMENDADO'
            );

            v_id_asignacion :=
                v_id_asignacion + 1;


        /* ====================================================
           SOLO MATERIAL EDUCATIVO
           ==================================================== */

        ELSIF v_tipo_apoyo = 'MATERIAL_EDUCATIVO' THEN

            SELECT id_apoyo
            INTO v_id_apoyo
            FROM APOYO_EDUCATIVO
            WHERE id_asignatura = v_id_asignatura
              AND tipo_apoyo = 'MATERIAL_EDUCATIVO';


            INSERT INTO ASIGNACION_APOYO (
                id_asignacion,
                id_matricula,
                id_apoyo,
                semestre,
                prioridad,
                estado
            )
            VALUES (
                v_id_asignacion,
                p_id_matricula,
                v_id_apoyo,
                p_semestre,
                'MEDIA',
                'RECOMENDADO'
            );

            v_id_asignacion :=
                v_id_asignacion + 1;

        END IF;

    END LOOP;

    CLOSE c_rendimientos;


    /* ========================================================
       BAJO APOYO EN EL HOGAR
       ======================================================== */

    IF v_apoyo_hogar = 'BAJO' THEN

        SELECT id_apoyo
        INTO v_id_apoyo
        FROM APOYO_EDUCATIVO
        WHERE tipo_apoyo = 'MENTORIA';


        INSERT INTO ASIGNACION_APOYO (
            id_asignacion,
            id_matricula,
            id_apoyo,
            semestre,
            prioridad,
            estado
        )
        VALUES (
            v_id_asignacion,
            p_id_matricula,
            v_id_apoyo,
            p_semestre,
            'ALTA',
            'RECOMENDADO'
        );

        v_id_asignacion :=
            v_id_asignacion + 1;

    END IF;


    /* ========================================================
       BAJO NIVEL SOCIOECONOMICO + BAJO ACCESO
       ======================================================== */

    IF v_nivel_socioeconomico = 'BAJO'
       AND v_acceso_recursos = 'BAJO' THEN

        SELECT id_apoyo
        INTO v_id_apoyo
        FROM APOYO_EDUCATIVO
        WHERE tipo_apoyo = 'APOYO_TECNOLOGICO';


        INSERT INTO ASIGNACION_APOYO (
            id_asignacion,
            id_matricula,
            id_apoyo,
            semestre,
            prioridad,
            estado
        )
        VALUES (
            v_id_asignacion,
            p_id_matricula,
            v_id_apoyo,
            p_semestre,
            'ALTA',
            'RECOMENDADO'
        );

    END IF;


    DBMS_OUTPUT.PUT_LINE(
        'Recomendaciones generadas correctamente.'
    );


EXCEPTION

    WHEN NO_DATA_FOUND THEN

        DBMS_OUTPUT.PUT_LINE(
            'No existen los datos necesarios para generar las recomendaciones.'
        );


    WHEN DUP_VAL_ON_INDEX THEN

        DBMS_OUTPUT.PUT_LINE(
            'Una de las recomendaciones ya existe para este semestre.'
        );


    WHEN OTHERS THEN

        DBMS_OUTPUT.PUT_LINE(
            'Error: ' || SQLERRM
        );

END;
/