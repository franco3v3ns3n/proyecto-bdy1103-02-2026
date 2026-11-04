-- 01_objetos_auxiliares.sql
-- Recrea los objetos auxiliares del proyecto.
-- ATENCION: borra el historial de AUDITORIA_ASIGNACION
-- y reinicia ambas secuencias.
-- Ejecutar despues de 00_creacion_tablas_e_inserts.sql.

DROP TABLE AUDITORIA_ASIGNACION CASCADE CONSTRAINTS;
DROP SEQUENCE SEQ_ASIGNACION_APOYO;
DROP SEQUENCE SEQ_AUDITORIA_ASIGNACION;

CREATE TABLE AUDITORIA_ASIGNACION (
    id_evento      NUMBER        PRIMARY KEY,
    operacion      VARCHAR2(10)  NOT NULL,
    fecha_evento   DATE          NOT NULL,
    usuario_bd     VARCHAR2(128) NOT NULL,

    CONSTRAINT ck_aud_asignacion_operacion
        CHECK (operacion IN ('INSERT', 'UPDATE', 'DELETE'))
);

CREATE SEQUENCE SEQ_ASIGNACION_APOYO
    START WITH 1
    INCREMENT BY 1;

CREATE SEQUENCE SEQ_AUDITORIA_ASIGNACION
    START WITH 1
    INCREMENT BY 1;

-- Alineacion inicial de la secuencia de recomendaciones.
-- Se consumen valores hasta superar cualquier ID ya registrado.
-- En la carga actual, ASIGNACION_APOYO comienza vacia.

DECLARE
    v_maximo_id NUMBER;
    v_valor     NUMBER;
BEGIN
    SELECT NVL(MAX(id_asignacion), 0)
    INTO v_maximo_id
    FROM ASIGNACION_APOYO;

    LOOP
        SELECT SEQ_ASIGNACION_APOYO.NEXTVAL
        INTO v_valor
        FROM dual;

        EXIT WHEN v_valor > v_maximo_id;
    END LOOP;
END;
/