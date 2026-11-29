SET SERVEROUTPUT ON;

DECLARE

    /* Cursor exterior */
    CURSOR c_estudiantes IS
        SELECT m.id_matricula,
               e.id_estudiante,
               e.nombres,
               e.apellidos,
               es.nombre,
               c.nombre
        FROM MATRICULA m
             JOIN ESTUDIANTE e
                  ON m.id_estudiante = e.id_estudiante
             JOIN ESCUELA es
                  ON m.id_escuela = es.id_escuela
             JOIN CURSO c
                  ON m.id_curso = c.id_curso
        WHERE m.anio = 2026
          AND e.estado = 'ACTIVO'
        ORDER BY es.nombre,
                 e.apellidos,
                 e.nombres;


    /* Cursor interior parametrizado */
    CURSOR c_rendimientos (
        p_id_matricula MATRICULA.id_matricula%TYPE,
        p_semestre     RENDIMIENTO_ACADEMICO.semestre%TYPE
    ) IS
        SELECT a.nombre,
               ra.promedio
        FROM RENDIMIENTO_ACADEMICO ra
             JOIN ASIGNATURA a
                  ON ra.id_asignatura = a.id_asignatura
        WHERE ra.id_matricula = p_id_matricula
          AND ra.semestre = p_semestre
        ORDER BY a.nombre;


    v_id_matricula      MATRICULA.id_matricula%TYPE;
    v_id_estudiante     ESTUDIANTE.id_estudiante%TYPE;
    v_nombres           ESTUDIANTE.nombres%TYPE;
    v_apellidos         ESTUDIANTE.apellidos%TYPE;
    v_nombre_escuela    ESCUELA.nombre%TYPE;
    v_nombre_curso      CURSO.nombre%TYPE;

    v_nombre_asignatura ASIGNATURA.nombre%TYPE;
    v_promedio          RENDIMIENTO_ACADEMICO.promedio%TYPE;

    v_asignaturas_bajas NUMBER := 0;

BEGIN

    OPEN c_estudiantes;

    LOOP

        FETCH c_estudiantes
        INTO v_id_matricula,
             v_id_estudiante,
             v_nombres,
             v_apellidos,
             v_nombre_escuela,
             v_nombre_curso;

        EXIT WHEN c_estudiantes%NOTFOUND;


        DBMS_OUTPUT.PUT_LINE('');
        DBMS_OUTPUT.PUT_LINE(
            '========================================'
        );

        DBMS_OUTPUT.PUT_LINE(
            'Estudiante: ' ||
            v_nombres || ' ' ||
            v_apellidos
        );

        DBMS_OUTPUT.PUT_LINE(
            'Escuela: ' || v_nombre_escuela
        );

        DBMS_OUTPUT.PUT_LINE(
            'Curso: ' || v_nombre_curso
        );

        DBMS_OUTPUT.PUT_LINE(
            'Rendimiento primer semestre:'
        );


        v_asignaturas_bajas := 0;


        OPEN c_rendimientos(
            v_id_matricula,
            1
        );

        LOOP

            FETCH c_rendimientos
            INTO v_nombre_asignatura,
                 v_promedio;

            EXIT WHEN c_rendimientos%NOTFOUND;


            DBMS_OUTPUT.PUT_LINE(
                '  ' ||
                v_nombre_asignatura ||
                ': ' ||
                v_promedio
            );


            IF v_promedio < 4.0 THEN

                DBMS_OUTPUT.PUT_LINE(
                    '  -> Rendimiento bajo'
                );

                v_asignaturas_bajas :=
                    v_asignaturas_bajas + 1;

            END IF;

        END LOOP;

        CLOSE c_rendimientos;


        DBMS_OUTPUT.PUT_LINE(
            'Asignaturas con rendimiento bajo: ' ||
            v_asignaturas_bajas
        );

    END LOOP;

    CLOSE c_estudiantes;

END;
/