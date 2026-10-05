SET SERVEROUTPUT ON;

DECLARE
    v_id_estudiante          ESTUDIANTE.id_estudiante%TYPE := 1008;
    v_anio                   MATRICULA.anio%TYPE := 2026;
    v_semestre               DIAGNOSTICO_ESTUDIANTE.semestre%TYPE := 2;

    v_apoyo_hogar            DIAGNOSTICO_ESTUDIANTE.nivel_apoyo_hogar%TYPE;
    v_nivel_socioeconomico   DIAGNOSTICO_ESTUDIANTE.nivel_socioeconomico%TYPE;
    v_acceso_recursos        DIAGNOSTICO_ESTUDIANTE.nivel_acceso_recursos%TYPE;

BEGIN

    SELECT d.nivel_apoyo_hogar,
           d.nivel_socioeconomico,
           d.nivel_acceso_recursos
    INTO v_apoyo_hogar,
         v_nivel_socioeconomico,
         v_acceso_recursos
    FROM MATRICULA m
         JOIN DIAGNOSTICO_ESTUDIANTE d
              ON m.id_matricula = d.id_matricula
    WHERE m.id_estudiante = v_id_estudiante
      AND m.anio = v_anio
      AND d.semestre = v_semestre;


    DBMS_OUTPUT.PUT_LINE(
        'Apoyo hogar: ' || v_apoyo_hogar
    );

    DBMS_OUTPUT.PUT_LINE(
        'Nivel socioeconomico: ' ||
        v_nivel_socioeconomico
    );

    DBMS_OUTPUT.PUT_LINE(
        'Acceso recursos: ' ||
        v_acceso_recursos
    );


EXCEPTION

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'No existe diagnostico para el estudiante '
            || v_id_estudiante
            || ' en el semestre '
            || v_semestre
            || ' del anio '
            || v_anio
        );

    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Error inesperado: ' || SQLERRM
        );

END;
/