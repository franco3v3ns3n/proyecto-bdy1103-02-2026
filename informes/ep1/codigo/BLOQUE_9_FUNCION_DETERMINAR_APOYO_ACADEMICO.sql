CREATE OR REPLACE FUNCTION determinar_apoyo_academico (
    p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
)
RETURN VARCHAR2
IS

    v_resultado VARCHAR2(25);

BEGIN

    IF p_promedio < 4.0 THEN

        v_resultado := 'TUTORIA_Y_MATERIAL';

    ELSIF p_promedio < 5.0 THEN

        v_resultado := 'MATERIAL_EDUCATIVO';

    ELSE

        v_resultado := 'SIN_APOYO';

    END IF;


    RETURN v_resultado;

END;
/