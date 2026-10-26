-- 05_trigger_auditoria_sentencia.sql

CREATE OR REPLACE TRIGGER TRG_AUDITA_ASIGNACION_STMT
AFTER INSERT OR UPDATE OR DELETE ON ASIGNACION_APOYO
DECLARE
    v_operacion AUDITORIA_ASIGNACION.operacion%TYPE;
BEGIN
    IF INSERTING THEN
        v_operacion := 'INSERT';

    ELSIF UPDATING THEN
        v_operacion := 'UPDATE';

    ELSIF DELETING THEN
        v_operacion := 'DELETE';
    END IF;

    INSERT INTO AUDITORIA_ASIGNACION (
        id_evento,
        operacion,
        fecha_evento,
        usuario_bd
    )
    VALUES (
        SEQ_AUDITORIA_ASIGNACION.NEXTVAL,
        v_operacion,
        SYSDATE,
        USER
    );
END;
/

SHOW ERRORS TRIGGER TRG_AUDITA_ASIGNACION_STMT;