SET SERVEROUTPUT ON;

DECLARE

    CURSOR c_apoyos IS
        SELECT e.id_estudiante,
               e.nombres,
               e.apellidos,
               ae.nombre,
               aa.semestre,
               aa.prioridad,
               aa.estado
        FROM ASIGNACION_APOYO aa
             JOIN MATRICULA m
                  ON aa.id_matricula = m.id_matricula
             JOIN ESTUDIANTE e
                  ON m.id_estudiante = e.id_estudiante
             JOIN APOYO_EDUCATIVO ae
                  ON aa.id_apoyo = ae.id_apoyo
        WHERE m.anio = 2026
          AND aa.estado IN ('RECOMENDADO', 'ASIGNADO')
        ORDER BY aa.prioridad,
                 e.apellidos,
                 e.nombres;


    v_id_estudiante  ESTUDIANTE.id_estudiante%TYPE;
    v_nombres        ESTUDIANTE.nombres%TYPE;
    v_apellidos      ESTUDIANTE.apellidos%TYPE;
    v_nombre_apoyo   APOYO_EDUCATIVO.nombre%TYPE;
    v_semestre       ASIGNACION_APOYO.semestre%TYPE;
    v_prioridad      ASIGNACION_APOYO.prioridad%TYPE;
    v_estado         ASIGNACION_APOYO.estado%TYPE;

BEGIN

    OPEN c_apoyos;

    LOOP

        FETCH c_apoyos
        INTO v_id_estudiante,
             v_nombres,
             v_apellidos,
             v_nombre_apoyo,
             v_semestre,
             v_prioridad,
             v_estado;

        EXIT WHEN c_apoyos%NOTFOUND;

        DBMS_OUTPUT.PUT_LINE(
            v_id_estudiante || ' - ' ||
            v_nombres || ' ' ||
            v_apellidos
        );

        DBMS_OUTPUT.PUT_LINE(
            'Apoyo: ' || v_nombre_apoyo
        );

        DBMS_OUTPUT.PUT_LINE(
            'Semestre: ' || v_semestre ||
            ' | Prioridad: ' || v_prioridad ||
            ' | Estado: ' || v_estado
        );

        DBMS_OUTPUT.PUT_LINE(
            '----------------------------------------'
        );

    END LOOP;

    CLOSE c_apoyos;

END;
/