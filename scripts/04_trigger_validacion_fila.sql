-- 04_trigger_validacion_fila.sql

CREATE OR REPLACE TRIGGER TRG_VALIDA_ASIGNACION_FILA
BEFORE INSERT OR UPDATE ON ASIGNACION_APOYO
FOR EACH ROW
BEGIN
    FOR r IN (
        SELECT m.id_curso AS curso_matricula,
               a.id_curso AS curso_apoyo
        FROM MATRICULA m
             JOIN APOYO_EDUCATIVO ae
                ON ae.id_apoyo = :NEW.id_apoyo
             JOIN ASIGNATURA a
                ON a.id_asignatura = ae.id_asignatura
        WHERE m.id_matricula = :NEW.id_matricula
    ) LOOP

        IF r.curso_matricula <> r.curso_apoyo THEN
            RAISE_APPLICATION_ERROR(
                -20010,
                'El apoyo academico no corresponde al curso ' ||
                'de la matricula.'
            );
        END IF;

    END LOOP;
END;
/

SHOW ERRORS TRIGGER TRG_VALIDA_ASIGNACION_FILA;