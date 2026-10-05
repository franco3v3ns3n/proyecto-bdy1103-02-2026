SET SERVEROUTPUT ON;

DECLARE

    ex_apoyo_curso_invalido EXCEPTION;

    v_id_matricula     MATRICULA.id_matricula%TYPE := 2002;
    v_id_apoyo         APOYO_EDUCATIVO.id_apoyo%TYPE := 6013;

    v_curso_matricula  CURSO.id_curso%TYPE;
    v_curso_apoyo      CURSO.id_curso%TYPE;
    v_nombre_apoyo     APOYO_EDUCATIVO.nombre%TYPE;

BEGIN

    /* Obtener el curso del estudiante */
    SELECT m.id_curso
    INTO v_curso_matricula
    FROM MATRICULA m
    WHERE m.id_matricula = v_id_matricula;


    /* Obtener el curso al que pertenece el apoyo */
    SELECT a.id_curso,
           ae.nombre
    INTO v_curso_apoyo,
         v_nombre_apoyo
    FROM APOYO_EDUCATIVO ae
         LEFT JOIN ASIGNATURA a
              ON ae.id_asignatura = a.id_asignatura
    WHERE ae.id_apoyo = v_id_apoyo;


    /*
       Mentoría y apoyo tecnológico tienen
       v_curso_apoyo = NULL, porque son transversales.

       Solo validamos los apoyos asociados
       a una asignatura.
    */

    IF v_curso_apoyo IS NOT NULL
       AND v_curso_matricula <> v_curso_apoyo THEN

        RAISE ex_apoyo_curso_invalido;

    END IF;


    DBMS_OUTPUT.PUT_LINE(
        'El apoyo es valido para la matricula.'
    );


EXCEPTION

    WHEN ex_apoyo_curso_invalido THEN
        DBMS_OUTPUT.PUT_LINE(
            'Error: el apoyo "'
            || v_nombre_apoyo
            || '" no corresponde al curso '
            || 'del estudiante.'
        );

    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE(
            'No se encontro la matricula o el apoyo.'
        );

    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE(
            'Error inesperado: ' || SQLERRM
        );

END;
/