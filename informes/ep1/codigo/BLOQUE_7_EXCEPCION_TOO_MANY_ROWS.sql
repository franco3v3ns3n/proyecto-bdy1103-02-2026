SET SERVEROUTPUT ON;

DECLARE
    v_id_estudiante   ESTUDIANTE.id_estudiante%TYPE := 1003;
    v_anio            MATRICULA.anio%TYPE := 2026;
    v_semestre        ASIGNACION_APOYO.semestre%TYPE := 2;

    v_nombre_apoyo    APOYO_EDUCATIVO.nombre%TYPE;

BEGIN

    SELECT ae.nombre
    INTO v_nombre_apoyo
    FROM MATRICULA m
         JOIN ASIGNACION_APOYO aa
              ON m.id_matricula = aa.id_matricula
         JOIN APOYO_EDUCATIVO ae
              ON aa.id_apoyo = ae.id_apoyo
    WHERE m.id_estudiante = v_id_estudiante
      AND m.anio = v_anio
      AND aa.semestre = v_semestre
      AND aa.estado IN (
            'RECOMENDADO',
            'ASIGNADO'
          );


    DBMS_OUTPUT.PUT_LINE(
        'Apoyo encontrado: ' || v_nombre_apoyo
    );


EXCEPTION

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'El estudiante no posee apoyos '
            || 'recomendados o asignados.'
        );

    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE(
            'El estudiante posee mas de un apoyo '
            || 'recomendado o asignado.'
        );

    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Error inesperado: ' || SQLERRM
        );

END;
/