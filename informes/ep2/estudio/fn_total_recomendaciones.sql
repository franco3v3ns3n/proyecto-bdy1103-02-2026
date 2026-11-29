-- MATERIAL DE ESTUDIO: objeto independiente extraido del package PKG_APOYO_EDUCATIVO.
-- No reemplaza ni modifica los archivos originales del proyecto.
-- Si se ejecuta, crea otro objeto PL/SQL fuera del package.
-- Dependencias para ejecutarlo: Tabla: ASIGNACION_APOYO.

CREATE OR REPLACE FUNCTION fn_total_recomendaciones
    RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_total
    FROM ASIGNACION_APOYO;

    RETURN v_total;
END fn_total_recomendaciones;
/

SHOW ERRORS FUNCTION fn_total_recomendaciones;
