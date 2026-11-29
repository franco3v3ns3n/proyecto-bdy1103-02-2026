SET SERVEROUTPUT ON;

DECLARE
    TYPE t_lista_apoyos IS VARRAY(4) OF VARCHAR2(25);

    v_apoyos t_lista_apoyos := t_lista_apoyos();

    v_promedio              RENDIMIENTO_ACADEMICO.promedio%TYPE;
    v_apoyo_hogar           DIAGNOSTICO_ESTUDIANTE.nivel_apoyo_hogar%TYPE;
    v_nivel_socioeconomico  DIAGNOSTICO_ESTUDIANTE.nivel_socioeconomico%TYPE;
    v_acceso_recursos       DIAGNOSTICO_ESTUDIANTE.nivel_acceso_recursos%TYPE;

BEGIN

    SELECT ra.promedio,
           d.nivel_apoyo_hogar,
           d.nivel_socioeconomico,
           d.nivel_acceso_recursos
    INTO v_promedio,
         v_apoyo_hogar,
         v_nivel_socioeconomico,
         v_acceso_recursos
    FROM MATRICULA m
         JOIN RENDIMIENTO_ACADEMICO ra
              ON m.id_matricula = ra.id_matricula
         JOIN ASIGNATURA a
              ON ra.id_asignatura = a.id_asignatura
         JOIN DIAGNOSTICO_ESTUDIANTE d
              ON m.id_matricula = d.id_matricula
             AND ra.semestre = d.semestre
    WHERE m.id_estudiante = 1001
      AND m.anio = 2025
      AND ra.semestre = 1
      AND a.codigo = 'MAT_6B';


    /* Promedio inferior a 5.0: material educativo */
    IF v_promedio < 5.0 THEN
        v_apoyos.EXTEND;
        v_apoyos(v_apoyos.COUNT) := 'MATERIAL_EDUCATIVO';
    END IF;


    /* Promedio inferior a 4.0: además necesita tutoría */
    IF v_promedio < 4.0 THEN
        v_apoyos.EXTEND;
        v_apoyos(v_apoyos.COUNT) := 'TUTORIA';
    END IF;


    /* Bajo apoyo en el hogar: mentoría */
    IF v_apoyo_hogar = 'BAJO' THEN
        v_apoyos.EXTEND;
        v_apoyos(v_apoyos.COUNT) := 'MENTORIA';
    END IF;


    /* Vulnerabilidad económica + bajo acceso */
    IF v_nivel_socioeconomico = 'BAJO'
       AND v_acceso_recursos = 'BAJO' THEN

        v_apoyos.EXTEND;
        v_apoyos(v_apoyos.COUNT) := 'APOYO_TECNOLOGICO';

    END IF;


    DBMS_OUTPUT.PUT_LINE('APOYOS RECOMENDADOS');
    DBMS_OUTPUT.PUT_LINE('-------------------');

    IF v_apoyos.COUNT = 0 THEN

        DBMS_OUTPUT.PUT_LINE(
            'No se requieren apoyos.'
        );

    ELSE

        FOR i IN 1..v_apoyos.COUNT LOOP

            DBMS_OUTPUT.PUT_LINE(
                i || '. ' || v_apoyos(i)
            );

        END LOOP;

    END IF;

END;
/