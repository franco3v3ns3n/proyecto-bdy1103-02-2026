-- MATERIAL DE ESTUDIO: objeto independiente extraido del package PKG_APOYO_EDUCATIVO.
-- No reemplaza ni modifica los archivos originales del proyecto.
-- Si se ejecuta, crea otro objeto PL/SQL fuera del package.
-- Dependencias para ejecutarlo: Tabla: ASIGNACION_APOYO; secuencia: SEQ_ASIGNACION_APOYO.
-- En el proyecto original este procedimiento es PRIVADO del package.

CREATE OR REPLACE PROCEDURE pr_ajustar_recomendacion (
    p_id_matricula IN ASIGNACION_APOYO.id_matricula%TYPE,
    p_semestre    IN ASIGNACION_APOYO.semestre%TYPE,
    p_id_apoyo    IN ASIGNACION_APOYO.id_apoyo%TYPE,
    p_id_actual   IN ASIGNACION_APOYO.id_asignacion%TYPE,
    p_requerido   IN NUMBER,
    p_altas       IN OUT NUMBER,
    p_bajas       IN OUT NUMBER
)
IS
BEGIN
    IF p_requerido = 1 AND p_id_actual IS NULL THEN

        INSERT INTO ASIGNACION_APOYO (
            id_asignacion,
            id_matricula,
            id_apoyo,
            semestre
        )
        VALUES (
            SEQ_ASIGNACION_APOYO.NEXTVAL,
            p_id_matricula,
            p_id_apoyo,
            p_semestre
        );

        p_altas := p_altas + SQL%ROWCOUNT;

    ELSIF p_requerido = 0 AND p_id_actual IS NOT NULL THEN

        DELETE FROM ASIGNACION_APOYO
        WHERE id_asignacion = p_id_actual;

        p_bajas := p_bajas + SQL%ROWCOUNT;

    END IF;

    -- En los otros dos casos no se ejecuta ninguna modificacion.
END pr_ajustar_recomendacion;
/

SHOW ERRORS PROCEDURE pr_ajustar_recomendacion;
