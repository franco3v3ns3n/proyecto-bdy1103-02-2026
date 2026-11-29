-- MATERIAL DE ESTUDIO: objeto independiente extraido del package PKG_APOYO_EDUCATIVO.
-- No reemplaza ni modifica los archivos originales del proyecto.
-- Si se ejecuta, crea otro objeto PL/SQL fuera del package.
-- Dependencias para ejecutarlo: Funcion independiente: fn_total_recomendaciones.

CREATE OR REPLACE PROCEDURE pr_resumen_recomendaciones
IS
    CURSOR c_resumen IS
        SELECT m.anio,
               aa.semestre,
               es.id_escuela,
               es.nombre AS escuela,
               ae.tipo_apoyo,
               COUNT(*) AS cantidad
        FROM ASIGNACION_APOYO aa
             JOIN MATRICULA m
                ON m.id_matricula = aa.id_matricula
             JOIN ESCUELA es
                ON es.id_escuela = m.id_escuela
             JOIN APOYO_EDUCATIVO ae
                ON ae.id_apoyo = aa.id_apoyo
        GROUP BY m.anio,
                 aa.semestre,
                 es.id_escuela,
                 es.nombre,
                 ae.tipo_apoyo
        ORDER BY m.anio,
                 aa.semestre,
                 es.id_escuela,
                 ae.tipo_apoyo;

    v_filas NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('RESUMEN GENERAL DE RECOMENDACIONES');

    FOR r IN c_resumen LOOP
        v_filas := v_filas + 1;

        DBMS_OUTPUT.PUT_LINE(
            'Anio: ' || r.anio ||
            ' | Semestre: ' || r.semestre ||
            ' | Escuela: ' || r.id_escuela || ' - ' || r.escuela ||
            ' | Apoyo: ' || r.tipo_apoyo ||
            ' | Cantidad: ' || r.cantidad
        );
    END LOOP;

    IF v_filas = 0 THEN
        DBMS_OUTPUT.PUT_LINE(
            'No hay recomendaciones registradas.'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE(
        'Total general de recomendaciones: ' ||
        fn_total_recomendaciones
    );
END pr_resumen_recomendaciones;
/

SHOW ERRORS PROCEDURE pr_resumen_recomendaciones;
