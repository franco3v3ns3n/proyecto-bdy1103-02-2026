SET SERVEROUTPUT ON;

DECLARE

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


    v_nombre_asignatura ASIGNATURA.nombre%TYPE;
    v_promedio          RENDIMIENTO_ACADEMICO.promedio%TYPE;

BEGIN

    DBMS_OUTPUT.PUT_LINE(
        'RENDIMIENTO MATRICULA 2002 - SEMESTRE 1'
    );

    DBMS_OUTPUT.PUT_LINE(
        '---------------------------------------'
    );

    OPEN c_rendimientos(2002, 1);

    LOOP

        FETCH c_rendimientos
        INTO v_nombre_asignatura,
             v_promedio;

        EXIT WHEN c_rendimientos%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            v_nombre_asignatura ||
            ' - Promedio: ' ||
            v_promedio
        );

    END LOOP;

    CLOSE c_rendimientos;

END;
/