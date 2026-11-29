-- MATERIAL DE ESTUDIO: objeto independiente extraido del package PKG_APOYO_EDUCATIVO.
-- No reemplaza ni modifica los archivos originales del proyecto.
-- Si se ejecuta, crea otro objeto PL/SQL fuera del package.
-- Dependencias para ejecutarlo: Tablas: RENDIMIENTO_ACADEMICO.
-- Las constantes originales del package se declaran localmente para que compile por separado.

CREATE OR REPLACE FUNCTION fn_clasificar_promedio (
    p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
) RETURN VARCHAR2
IS
    c_limite_tutoria  CONSTANT NUMBER := 4;
    c_limite_material CONSTANT NUMBER := 5;
BEGIN
    -- La funcion tambien puede recibir valores directamente
    -- desde SQL o PL/SQL, fuera de una fila de rendimiento.
    IF p_promedio IS NULL
       OR p_promedio < 1
       OR p_promedio > 7 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            'El promedio debe tener un valor entre 1 y 7.'
        );
    END IF;

    IF p_promedio < c_limite_tutoria THEN
        RETURN 'TUTORIA_Y_MATERIAL';

    ELSIF p_promedio < c_limite_material THEN
        RETURN 'MATERIAL_EDUCATIVO';

    ELSE
        RETURN 'SIN_APOYO';
    END IF;
END fn_clasificar_promedio;
/

SHOW ERRORS FUNCTION fn_clasificar_promedio;
