CREATE OR REPLACE PACKAGE pkg_apoyos_educativos
IS

    FUNCTION clasificar_apoyo (
        p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
    )
    RETURN VARCHAR2;


    PROCEDURE generar_recomendaciones (
        p_id_matricula IN MATRICULA.id_matricula%TYPE,
        p_semestre     IN DIAGNOSTICO_ESTUDIANTE.semestre%TYPE
    );

END pkg_apoyos_educativos;
/

CREATE OR REPLACE PACKAGE BODY pkg_apoyos_educativos
IS

    FUNCTION clasificar_apoyo (
        p_promedio IN RENDIMIENTO_ACADEMICO.promedio%TYPE
    )
    RETURN VARCHAR2
    IS
    BEGIN

        RETURN determinar_apoyo_academico(p_promedio);

    END clasificar_apoyo;


    PROCEDURE generar_recomendaciones (
        p_id_matricula IN MATRICULA.id_matricula%TYPE,
        p_semestre     IN DIAGNOSTICO_ESTUDIANTE.semestre%TYPE
    )
    IS
    BEGIN

        generar_recomendaciones_apoyo(
            p_id_matricula,
            p_semestre
        );

    END generar_recomendaciones;


END pkg_apoyos_educativos;
/