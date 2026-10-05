SET SERVEROUTPUT ON;

DECLARE
    TYPE t_reporte_estudiante IS RECORD (
        id_estudiante          ESTUDIANTE.id_estudiante%TYPE,
        nombres                ESTUDIANTE.nombres%TYPE,
        apellidos              ESTUDIANTE.apellidos%TYPE,
        nombre_escuela         ESCUELA.nombre%TYPE,
        nombre_curso           CURSO.nombre%TYPE,
        nombre_asignatura      ASIGNATURA.nombre%TYPE,
        promedio               RENDIMIENTO_ACADEMICO.promedio%TYPE,
        nivel_apoyo_hogar      DIAGNOSTICO_ESTUDIANTE.nivel_apoyo_hogar%TYPE,
        nivel_socioeconomico   DIAGNOSTICO_ESTUDIANTE.nivel_socioeconomico%TYPE,
        nivel_acceso_recursos  DIAGNOSTICO_ESTUDIANTE.nivel_acceso_recursos%TYPE
    );

    v_reporte t_reporte_estudiante;

BEGIN
    SELECT e.id_estudiante,
           e.nombres,
           e.apellidos,
           es.nombre,
           c.nombre,
           a.nombre,
           ra.promedio,
           d.nivel_apoyo_hogar,
           d.nivel_socioeconomico,
           d.nivel_acceso_recursos
    INTO v_reporte
    FROM ESTUDIANTE e
         JOIN MATRICULA m
              ON e.id_estudiante = m.id_estudiante
         JOIN ESCUELA es
              ON m.id_escuela = es.id_escuela
         JOIN CURSO c
              ON m.id_curso = c.id_curso
         JOIN RENDIMIENTO_ACADEMICO ra
              ON m.id_matricula = ra.id_matricula
         JOIN ASIGNATURA a
              ON ra.id_asignatura = a.id_asignatura
         JOIN DIAGNOSTICO_ESTUDIANTE d
              ON m.id_matricula = d.id_matricula
             AND ra.semestre = d.semestre
    WHERE e.id_estudiante = 1001
      AND m.anio = 2025
      AND ra.semestre = 1
      AND a.codigo = 'MAT_6B';

    DBMS_OUTPUT.PUT_LINE('REPORTE DEL ESTUDIANTE');
    DBMS_OUTPUT.PUT_LINE('----------------------');

    DBMS_OUTPUT.PUT_LINE(
        'Estudiante: ' ||
        v_reporte.nombres || ' ' ||
        v_reporte.apellidos
    );

    DBMS_OUTPUT.PUT_LINE(
        'Escuela: ' || v_reporte.nombre_escuela
    );

    DBMS_OUTPUT.PUT_LINE(
        'Curso: ' || v_reporte.nombre_curso
    );

    DBMS_OUTPUT.PUT_LINE(
        'Asignatura: ' || v_reporte.nombre_asignatura
    );

    DBMS_OUTPUT.PUT_LINE(
        'Promedio: ' || v_reporte.promedio
    );

    DBMS_OUTPUT.PUT_LINE(
        'Apoyo en el hogar: ' ||
        v_reporte.nivel_apoyo_hogar
    );

    DBMS_OUTPUT.PUT_LINE(
        'Nivel socioeconomico: ' ||
        v_reporte.nivel_socioeconomico
    );

    DBMS_OUTPUT.PUT_LINE(
        'Acceso a recursos: ' ||
        v_reporte.nivel_acceso_recursos
    );
END;
/