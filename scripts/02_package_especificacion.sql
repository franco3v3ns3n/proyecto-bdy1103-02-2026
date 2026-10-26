-- 02_package_especificacion.sql

CREATE OR REPLACE PACKAGE PKG_APOYO_EDUCATIVO IS

    -- Funcion con parametro.
    -- Devuelve:
    -- TUTORIA_Y_MATERIAL, MATERIAL_EDUCATIVO o SIN_APOYO.
    FUNCTION fn_clasificar_promedio (
        p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
    ) RETURN VARCHAR2;

    -- Funcion sin parametros.
    -- Cuenta recomendaciones, no estudiantes.
    FUNCTION fn_total_recomendaciones
        RETURN NUMBER;

    -- Procedimiento con parametros.
    -- Sincroniza exclusivamente el anio y semestre indicados.
    PROCEDURE pr_actualizar_recomendaciones (
        p_anio     IN MATRICULA.anio%TYPE,
        p_semestre IN ASIGNACION_APOYO.semestre%TYPE
    );

    -- Procedimiento sin parametros.
    -- Presenta un resumen de todas las recomendaciones registradas.
    PROCEDURE pr_resumen_recomendaciones;

END PKG_APOYO_EDUCATIVO;
/

SHOW ERRORS PACKAGE PKG_APOYO_EDUCATIVO;