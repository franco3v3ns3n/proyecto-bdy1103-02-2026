/* ============================================================
   ELIMINACION DE TABLAS
   ============================================================ */

DROP TABLE ASIGNACION_APOYO CASCADE CONSTRAINTS;
DROP TABLE RENDIMIENTO_ACADEMICO CASCADE CONSTRAINTS;
DROP TABLE DIAGNOSTICO_ESTUDIANTE CASCADE CONSTRAINTS;
DROP TABLE APOYO_EDUCATIVO CASCADE CONSTRAINTS;
DROP TABLE ASIGNATURA CASCADE CONSTRAINTS;
DROP TABLE MATRICULA CASCADE CONSTRAINTS;
DROP TABLE CURSO CASCADE CONSTRAINTS;
DROP TABLE ESTUDIANTE CASCADE CONSTRAINTS;
DROP TABLE ESCUELA CASCADE CONSTRAINTS;

COMMIT;


/* ============================================================
   CREACION DE TABLAS
   ============================================================ */


/* ============================================================
   ESCUELA
   ============================================================ */

CREATE TABLE ESCUELA (
    id_escuela      NUMBER(6)      PRIMARY KEY,
    nombre          VARCHAR2(100)  NOT NULL
);


/* ============================================================
   ESTUDIANTE
   ============================================================ */

CREATE TABLE ESTUDIANTE (
    id_estudiante    NUMBER(8)      PRIMARY KEY,
    nombres          VARCHAR2(80)   NOT NULL,
    apellidos        VARCHAR2(80)   NOT NULL,
    fecha_nacimiento DATE,
    estado           VARCHAR2(15)   DEFAULT 'ACTIVO' NOT NULL,

    CONSTRAINT ck_estudiante_estado
        CHECK (
            estado IN (
                'ACTIVO',
                'EGRESADO',
                'RETIRADO'
            )
        )
);


/* ============================================================
   CURSO
   ============================================================ */

CREATE TABLE CURSO (
    id_curso        NUMBER(4)      PRIMARY KEY,
    codigo          VARCHAR2(5)    NOT NULL,
    nombre          VARCHAR2(30)   NOT NULL,

    CONSTRAINT uq_curso_codigo
        UNIQUE (codigo)
);


/* ============================================================
   MATRICULA
   ============================================================ */

CREATE TABLE MATRICULA (
    id_matricula    NUMBER(10)     PRIMARY KEY,
    id_estudiante   NUMBER(8)      NOT NULL,
    id_escuela      NUMBER(6)      NOT NULL,
    id_curso        NUMBER(4)      NOT NULL,
    anio            NUMBER(4)      NOT NULL,

    CONSTRAINT fk_matricula_estudiante
        FOREIGN KEY (id_estudiante)
        REFERENCES ESTUDIANTE(id_estudiante),

    CONSTRAINT fk_matricula_escuela
        FOREIGN KEY (id_escuela)
        REFERENCES ESCUELA(id_escuela),

    CONSTRAINT fk_matricula_curso
        FOREIGN KEY (id_curso)
        REFERENCES CURSO(id_curso),

    CONSTRAINT uq_matricula_estudiante_anio
        UNIQUE (
            id_estudiante,
            anio
        )
);


/* ============================================================
   ASIGNATURA
   ============================================================ */

CREATE TABLE ASIGNATURA (
    id_asignatura   NUMBER(6)      PRIMARY KEY,
    id_curso        NUMBER(4)      NOT NULL,
    codigo          VARCHAR2(20)   NOT NULL,
    nombre          VARCHAR2(80)   NOT NULL,

    CONSTRAINT fk_asignatura_curso
        FOREIGN KEY (id_curso)
        REFERENCES CURSO(id_curso),

    CONSTRAINT uq_asignatura_codigo
        UNIQUE (codigo)
);


/* ============================================================
   RENDIMIENTO ACADEMICO
   ============================================================ */

CREATE TABLE RENDIMIENTO_ACADEMICO (
    id_rendimiento  NUMBER(10)     PRIMARY KEY,
    id_matricula    NUMBER(10)     NOT NULL,
    id_asignatura   NUMBER(6)      NOT NULL,
    semestre        NUMBER(1)      NOT NULL,
    promedio        NUMBER(5,2)    NOT NULL,

    CONSTRAINT fk_rendimiento_matricula
        FOREIGN KEY (id_matricula)
        REFERENCES MATRICULA(id_matricula),

    CONSTRAINT fk_rendimiento_asignatura
        FOREIGN KEY (id_asignatura)
        REFERENCES ASIGNATURA(id_asignatura),

    CONSTRAINT ck_rendimiento_semestre
        CHECK (
            semestre IN (1, 2)
        ),

    CONSTRAINT ck_rendimiento_promedio
        CHECK (
            promedio BETWEEN 1 AND 7
        ),

    CONSTRAINT uq_rendimiento
        UNIQUE (
            id_matricula,
            id_asignatura,
            semestre
        )
);


/* ============================================================
   DIAGNOSTICO ESTUDIANTE
   ============================================================ */

CREATE TABLE DIAGNOSTICO_ESTUDIANTE (
    id_diagnostico          NUMBER(10)     PRIMARY KEY,
    id_matricula            NUMBER(10)     NOT NULL,
    semestre                NUMBER(1)      NOT NULL,
    nivel_apoyo_hogar       VARCHAR2(10)   NOT NULL,
    nivel_socioeconomico    VARCHAR2(10)   NOT NULL,
    nivel_acceso_recursos   VARCHAR2(10)   NOT NULL,

    CONSTRAINT fk_diagnostico_matricula
        FOREIGN KEY (id_matricula)
        REFERENCES MATRICULA(id_matricula),

    CONSTRAINT ck_diagnostico_semestre
        CHECK (
            semestre IN (1, 2)
        ),

    CONSTRAINT ck_diagnostico_apoyo
        CHECK (
            nivel_apoyo_hogar IN (
                'BAJO',
                'MEDIO',
                'ALTO'
            )
        ),

    CONSTRAINT ck_diagnostico_socioeconomico
        CHECK (
            nivel_socioeconomico IN (
                'BAJO',
                'MEDIO',
                'ALTO'
            )
        ),

    CONSTRAINT ck_diagnostico_acceso
        CHECK (
            nivel_acceso_recursos IN (
                'BAJO',
                'MEDIO',
                'ALTO'
            )
        ),

    CONSTRAINT uq_diagnostico
        UNIQUE (
            id_matricula,
            semestre
        )
);


/* ============================================================
   APOYO EDUCATIVO
   ============================================================ */

CREATE TABLE APOYO_EDUCATIVO (
    id_apoyo         NUMBER(8)       PRIMARY KEY,
    id_asignatura    NUMBER(6),
    tipo_apoyo       VARCHAR2(25)    NOT NULL,
    nombre           VARCHAR2(100)   NOT NULL,
    descripcion      VARCHAR2(250),

    CONSTRAINT fk_apoyo_asignatura
        FOREIGN KEY (id_asignatura)
        REFERENCES ASIGNATURA(id_asignatura),

    CONSTRAINT ck_apoyo_tipo
        CHECK (
            tipo_apoyo IN (
                'TUTORIA',
                'MATERIAL_EDUCATIVO',
                'MENTORIA',
                'APOYO_TECNOLOGICO'
            )
        ),

    CONSTRAINT ck_apoyo_asignatura
        CHECK (
            (
                tipo_apoyo IN (
                    'TUTORIA',
                    'MATERIAL_EDUCATIVO'
                )
                AND id_asignatura IS NOT NULL
            )
            OR
            (
                tipo_apoyo IN (
                    'MENTORIA',
                    'APOYO_TECNOLOGICO'
                )
                AND id_asignatura IS NULL
            )
        )
);


/* ============================================================
   ASIGNACION APOYO
   ============================================================ */

CREATE TABLE ASIGNACION_APOYO (
    id_asignacion    NUMBER(10)     PRIMARY KEY,
    id_matricula     NUMBER(10)     NOT NULL,
    id_apoyo         NUMBER(8)      NOT NULL,
    semestre         NUMBER(1)      NOT NULL,
    prioridad        VARCHAR2(10)   NOT NULL,
    estado           VARCHAR2(15)   DEFAULT 'RECOMENDADO' NOT NULL,

    CONSTRAINT fk_asignacion_matricula
        FOREIGN KEY (id_matricula)
        REFERENCES MATRICULA(id_matricula),

    CONSTRAINT fk_asignacion_apoyo
        FOREIGN KEY (id_apoyo)
        REFERENCES APOYO_EDUCATIVO(id_apoyo),

    CONSTRAINT ck_asignacion_semestre
        CHECK (
            semestre IN (1, 2)
        ),

    CONSTRAINT ck_asignacion_prioridad
        CHECK (
            prioridad IN (
                'BAJA',
                'MEDIA',
                'ALTA'
            )
        ),

    CONSTRAINT ck_asignacion_estado
        CHECK (
            estado IN (
                'RECOMENDADO',
                'ASIGNADO',
                'FINALIZADO',
                'CANCELADO'
            )
        ),

    CONSTRAINT uq_asignacion_apoyo
        UNIQUE (
            id_matricula,
            id_apoyo,
            semestre
        )
);

/* ============================================================
   INSERTS - ESCUELA
   ============================================================ */

INSERT INTO ESCUELA (id_escuela, nombre)
VALUES (1, 'Escuela Publica Horizonte');

INSERT INTO ESCUELA (id_escuela, nombre)
VALUES (2, 'Escuela Publica Nueva Esperanza');

INSERT INTO ESCUELA (id_escuela, nombre)
VALUES (3, 'Escuela Publica Valle Verde');


/* ============================================================
   INSERTS - ESTUDIANTE
   ============================================================ */

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1001, 'Amina', 'Kamara', DATE '2013-05-14', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1002, 'Daniel', 'Mensah', DATE '2012-09-02', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1003, 'Mariam', 'Diallo', DATE '2011-12-20', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1004, 'Samuel', 'Kofi', DATE '2012-03-11', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1005, 'Grace', 'Ndlovu', DATE '2011-07-08', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1006, 'Kwame', 'Boateng', DATE '2010-11-30', 'ACTIVO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1007, 'Fatima', 'Traore', DATE '2007-06-19', 'EGRESADO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1008, 'Joseph', 'Okoro', DATE '2010-01-25', 'RETIRADO');

INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1009, 'Esther', 'Adebayo', DATE '2012-02-10', 'ACTIVO');


/* Nia: estudiante de 3 Basico */
INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1010, 'Nia', 'Mbeki', DATE '2017-08-21', 'ACTIVO');

/* Ibrahim: estudiante de 3 Medio */
INSERT INTO ESTUDIANTE
    (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES
    (1011, 'Ibrahim', 'Sesay', DATE '2009-04-12', 'ACTIVO');


/* ============================================================
   INSERTS - CURSO
   ============================================================ */

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (1, '1B', '1 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (2, '2B', '2 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (3, '3B', '3 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (4, '4B', '4 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (5, '5B', '5 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (6, '6B', '6 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (7, '7B', '7 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (8, '8B', '8 Basico');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (9, '1M', '1 Medio');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (10, '2M', '2 Medio');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (11, '3M', '3 Medio');

INSERT INTO CURSO (id_curso, codigo, nombre)
VALUES (12, '4M', '4 Medio');


/* ============================================================
   INSERTS - MATRICULA
   ============================================================ */

/* Amina: progresion normal de 6B a 7B */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2001, 1001, 1, 6, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2002, 1001, 1, 7, 2026);


/* Daniel: progresion normal de 7B a 8B */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2003, 1002, 1, 7, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2004, 1002, 1, 8, 2026);


/* Mariam: pasa de 8B a 1M */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2005, 1003, 2, 8, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2006, 1003, 2, 9, 2026);


/* Samuel: repite 7B */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2007, 1004, 2, 7, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2008, 1004, 2, 7, 2026);


/* Grace: cambia de escuela al pasar a 1M */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2009, 1005, 1, 8, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2010, 1005, 3, 9, 2026);


/* Kwame: pasa de 1M a 2M */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2011, 1006, 3, 9, 2025);

INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2012, 1006, 3, 10, 2026);


/* Fatima: egresa desde 4M en 2025 */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2013, 1007, 3, 12, 2025);


/* Joseph: se retira durante 2026 */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2014, 1008, 2, 9, 2026);


/* Esther: ingresa al conjunto de datos en 2026 */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2015, 1009, 1, 8, 2026);


/* Nia: 3 Basico - 2026 */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2016, 1010, 2, 3, 2026);

/* Ibrahim: 3 Medio - 2026 */
INSERT INTO MATRICULA
    (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES
    (2017, 1011, 3, 11, 2026);


/* ============================================================
   INSERTS - ASIGNATURA
   ============================================================ */

/* 1 Basico */
INSERT INTO ASIGNATURA VALUES (1, 1, 'MAT_1B', 'Matematica 1 Basico');
INSERT INTO ASIGNATURA VALUES (2, 1, 'LEN_1B', 'Lenguaje 1 Basico');

/* 2 Basico */
INSERT INTO ASIGNATURA VALUES (3, 2, 'MAT_2B', 'Matematica 2 Basico');
INSERT INTO ASIGNATURA VALUES (4, 2, 'LEN_2B', 'Lenguaje 2 Basico');

/* 3 Basico */
INSERT INTO ASIGNATURA VALUES (5, 3, 'MAT_3B', 'Matematica 3 Basico');
INSERT INTO ASIGNATURA VALUES (6, 3, 'LEN_3B', 'Lenguaje 3 Basico');

/* 4 Basico */
INSERT INTO ASIGNATURA VALUES (7, 4, 'MAT_4B', 'Matematica 4 Basico');
INSERT INTO ASIGNATURA VALUES (8, 4, 'LEN_4B', 'Lenguaje 4 Basico');

/* 5 Basico */
INSERT INTO ASIGNATURA VALUES (9, 5, 'MAT_5B', 'Matematica 5 Basico');
INSERT INTO ASIGNATURA VALUES (10, 5, 'LEN_5B', 'Lenguaje 5 Basico');

/* 6 Basico */
INSERT INTO ASIGNATURA VALUES (11, 6, 'MAT_6B', 'Matematica 6 Basico');
INSERT INTO ASIGNATURA VALUES (12, 6, 'LEN_6B', 'Lenguaje 6 Basico');

/* 7 Basico */
INSERT INTO ASIGNATURA VALUES (13, 7, 'MAT_7B', 'Matematica 7 Basico');
INSERT INTO ASIGNATURA VALUES (14, 7, 'LEN_7B', 'Lenguaje 7 Basico');

/* 8 Basico */
INSERT INTO ASIGNATURA VALUES (15, 8, 'MAT_8B', 'Matematica 8 Basico');
INSERT INTO ASIGNATURA VALUES (16, 8, 'LEN_8B', 'Lenguaje 8 Basico');

/* 1 Medio */
INSERT INTO ASIGNATURA VALUES (17, 9, 'MAT_1M', 'Matematica 1 Medio');
INSERT INTO ASIGNATURA VALUES (18, 9, 'LEN_1M', 'Lenguaje 1 Medio');

/* 2 Medio */
INSERT INTO ASIGNATURA VALUES (19, 10, 'MAT_2M', 'Matematica 2 Medio');
INSERT INTO ASIGNATURA VALUES (20, 10, 'LEN_2M', 'Lenguaje 2 Medio');

/* 3 Medio */
INSERT INTO ASIGNATURA VALUES (21, 11, 'MAT_3M', 'Matematica 3 Medio');
INSERT INTO ASIGNATURA VALUES (22, 11, 'LEN_3M', 'Lenguaje 3 Medio');

/* 4 Medio */
INSERT INTO ASIGNATURA VALUES (23, 12, 'MAT_4M', 'Matematica 4 Medio');
INSERT INTO ASIGNATURA VALUES (24, 12, 'LEN_4M', 'Lenguaje 4 Medio');


/* ============================================================
   INSERTS - RENDIMIENTO_ACADEMICO
   ============================================================ */

/* Amina - 6 Basico - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4001, 2001, 11, 1, 3.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4002, 2001, 12, 1, 4.9);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4003, 2001, 11, 2, 4.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4004, 2001, 12, 2, 5.2);

/* Amina - 7 Basico - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4005, 2002, 13, 1, 3.9);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4006, 2002, 14, 1, 5.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4007, 2002, 13, 2, 4.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4008, 2002, 14, 2, 5.4);


/* Daniel - 7 Basico - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4009, 2003, 13, 1, 5.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4010, 2003, 14, 1, 5.2);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4011, 2003, 13, 2, 5.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4012, 2003, 14, 2, 5.5);

/* Daniel - 8 Basico - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4013, 2004, 15, 1, 5.7);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4014, 2004, 16, 1, 5.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4015, 2004, 15, 2, 5.9);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4016, 2004, 16, 2, 5.6);


/* Mariam - 8 Basico - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4017, 2005, 15, 1, 4.1);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4018, 2005, 16, 1, 3.7);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4019, 2005, 15, 2, 4.5);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4020, 2005, 16, 2, 4.2);

/* Mariam - 1 Medio - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4021, 2006, 17, 1, 3.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4022, 2006, 18, 1, 4.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4023, 2006, 17, 2, 4.3);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4024, 2006, 18, 2, 4.6);


/* Samuel - 7 Basico - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4025, 2007, 13, 1, 3.3);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4026, 2007, 14, 1, 3.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4027, 2007, 13, 2, 3.5);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4028, 2007, 14, 2, 3.9);

/* Samuel repite 7 Basico - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4029, 2008, 13, 1, 4.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4030, 2008, 14, 1, 4.2);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4031, 2008, 13, 2, 4.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4032, 2008, 14, 2, 4.7);


/* Grace - 8 Basico - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4033, 2009, 15, 1, 5.1);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4034, 2009, 16, 1, 5.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4035, 2009, 15, 2, 5.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4036, 2009, 16, 2, 5.9);

/* Grace - 1 Medio - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4037, 2010, 17, 1, 5.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4038, 2010, 18, 1, 5.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4039, 2010, 17, 2, 5.3);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4040, 2010, 18, 2, 5.8);


/* Kwame - 1 Medio - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4041, 2011, 17, 1, 4.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4042, 2011, 18, 1, 4.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4043, 2011, 17, 2, 4.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4044, 2011, 18, 2, 4.7);

/* Kwame - 2 Medio - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4045, 2012, 19, 1, 3.9);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4046, 2012, 20, 1, 4.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4047, 2012, 19, 2, 4.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4048, 2012, 20, 2, 4.8);


/* Fatima - 4 Medio - 2025 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4049, 2013, 23, 1, 6.1);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4050, 2013, 24, 1, 6.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4051, 2013, 23, 2, 6.3);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4052, 2013, 24, 2, 6.2);


/* Joseph - 1 Medio - 2026.
   Solo posee informacion del primer semestre porque se retira. */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4053, 2014, 17, 1, 3.2);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4054, 2014, 18, 1, 3.5);


/* Esther - 8 Basico - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4055, 2015, 15, 1, 5.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4056, 2015, 16, 1, 4.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4057, 2015, 15, 2, 6.0);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4058, 2015, 16, 2, 4.5);


/* Nia - 3 Basico - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4059, 2016, 5, 1, 5.6);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4060, 2016, 6, 1, 5.3);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4061, 2016, 5, 2, 5.8);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4062, 2016, 6, 2, 5.5);

/* Ibrahim - 3 Medio - 2026 */
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4063, 2017, 21, 1, 5.2);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4064, 2017, 22, 1, 5.7);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4065, 2017, 21, 2, 5.4);
INSERT INTO RENDIMIENTO_ACADEMICO VALUES (4066, 2017, 22, 2, 5.8);


/* ============================================================
   INSERTS - DIAGNOSTICO_ESTUDIANTE
   ============================================================ */

/* Amina */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5001, 2001, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5002, 2001, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5003, 2002, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5004, 2002, 2, 'MEDIO', 'BAJO', 'ALTO');


/* Daniel */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5005, 2003, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5006, 2003, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5007, 2004, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5008, 2004, 2, 'ALTO', 'ALTO', 'ALTO');


/* Mariam */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5009, 2005, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5010, 2005, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5011, 2006, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5012, 2006, 2, 'MEDIO', 'BAJO', 'MEDIO');


/* Samuel */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5013, 2007, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5014, 2007, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5015, 2008, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5016, 2008, 2, 'MEDIO', 'BAJO', 'MEDIO');


/* Grace */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5017, 2009, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5018, 2009, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5019, 2010, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5020, 2010, 2, 'ALTO', 'MEDIO', 'ALTO');


/* Kwame */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5021, 2011, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5022, 2011, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5023, 2012, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5024, 2012, 2, 'MEDIO', 'BAJO', 'MEDIO');


/* Fatima */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5025, 2013, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5026, 2013, 2, 'ALTO', 'MEDIO', 'ALTO');


/* Joseph: solo existe diagnostico del primer semestre */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5027, 2014, 1, 'BAJO', 'BAJO', 'BAJO');


/* Esther:
   posee bajo apoyo en el hogar y bajo acceso a recursos,
   pero una situacion socioeconomica alta. */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5028, 2015, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5029, 2015, 2, 'MEDIO', 'ALTO', 'MEDIO');


/* Nia - 3 Basico - 2026 */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5030, 2016, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5031, 2016, 2, 'ALTO', 'MEDIO', 'ALTO');

/* Ibrahim - 3 Medio - 2026 */
INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5032, 2017, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE
VALUES (5033, 2017, 2, 'MEDIO', 'MEDIO', 'ALTO');


/* ============================================================
   INSERTS - APOYO_EDUCATIVO
   ============================================================ */


/* ============================================================
   6 BASICO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6001, 11, 'TUTORIA',
     'Tutoria Matematica 6 Basico',
     'Tutoria academica para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6002, 11, 'MATERIAL_EDUCATIVO',
     'Material Matematica 6 Basico',
     'Material complementario para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6003, 12, 'TUTORIA',
     'Tutoria Lenguaje 6 Basico',
     'Tutoria academica para Lenguaje de 6 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6004, 12, 'MATERIAL_EDUCATIVO',
     'Material Lenguaje 6 Basico',
     'Material complementario para Lenguaje de 6 Basico');


/* ============================================================
   7 BASICO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6005, 13, 'TUTORIA',
     'Tutoria Matematica 7 Basico',
     'Tutoria academica para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6006, 13, 'MATERIAL_EDUCATIVO',
     'Material Matematica 7 Basico',
     'Material complementario para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6007, 14, 'TUTORIA',
     'Tutoria Lenguaje 7 Basico',
     'Tutoria academica para Lenguaje de 7 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6008, 14, 'MATERIAL_EDUCATIVO',
     'Material Lenguaje 7 Basico',
     'Material complementario para Lenguaje de 7 Basico');


/* ============================================================
   8 BASICO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6009, 15, 'TUTORIA',
     'Tutoria Matematica 8 Basico',
     'Tutoria academica para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6010, 15, 'MATERIAL_EDUCATIVO',
     'Material Matematica 8 Basico',
     'Material complementario para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6011, 16, 'TUTORIA',
     'Tutoria Lenguaje 8 Basico',
     'Tutoria academica para Lenguaje de 8 Basico');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6012, 16, 'MATERIAL_EDUCATIVO',
     'Material Lenguaje 8 Basico',
     'Material complementario para Lenguaje de 8 Basico');


/* ============================================================
   1 MEDIO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6013, 17, 'TUTORIA',
     'Tutoria Matematica 1 Medio',
     'Tutoria academica para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6014, 17, 'MATERIAL_EDUCATIVO',
     'Material Matematica 1 Medio',
     'Material complementario para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6015, 18, 'TUTORIA',
     'Tutoria Lenguaje 1 Medio',
     'Tutoria academica para Lenguaje de 1 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6016, 18, 'MATERIAL_EDUCATIVO',
     'Material Lenguaje 1 Medio',
     'Material complementario para Lenguaje de 1 Medio');


/* ============================================================
   2 MEDIO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6017, 19, 'TUTORIA',
     'Tutoria Matematica 2 Medio',
     'Tutoria academica para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6018, 19, 'MATERIAL_EDUCATIVO',
     'Material Matematica 2 Medio',
     'Material complementario para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6019, 20, 'TUTORIA',
     'Tutoria Lenguaje 2 Medio',
     'Tutoria academica para Lenguaje de 2 Medio');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6020, 20, 'MATERIAL_EDUCATIVO',
     'Material Lenguaje 2 Medio',
     'Material complementario para Lenguaje de 2 Medio');


/* ============================================================
   APOYOS TRANSVERSALES
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6021, NULL, 'MENTORIA',
     'Programa de Mentoria',
     'Acompanamiento y orientacion para estudiantes con bajo apoyo en el hogar');

INSERT INTO APOYO_EDUCATIVO
    (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES
    (6022, NULL, 'APOYO_TECNOLOGICO',
     'Apoyo Tecnologico Temporal',
     'Prestamo temporal de dispositivo y/o acceso a conectividad segun la necesidad del estudiante');

/* ============================================================
   INSERTS - ASIGNACION_APOYO
   ============================================================ */


/* ============================================================
   AMINA - 6 BASICO - 2025 - SEMESTRE 1

   Matematica: 3.8
       -> material + tutoria

   Lenguaje: 4.9
       -> material

   Apoyo hogar: BAJO
       -> mentoria

   Socioeconomico BAJO + acceso BAJO
       -> apoyo tecnologico
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7001, 2001, 6002, 1, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7002, 2001, 6001, 1, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7003, 2001, 6004, 1, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7004, 2001, 6021, 1, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7005, 2001, 6022, 1, 'ALTA', 'FINALIZADO');


/* Amina - semestre 2
   Matematica: 4.4 -> material */

INSERT INTO ASIGNACION_APOYO
VALUES (7006, 2001, 6002, 2, 'MEDIA', 'FINALIZADO');


/* ============================================================
   MARIAM - 8 BASICO - 2025 - SEMESTRE 1

   Matematica: 4.1 -> material
   Lenguaje:   3.7 -> material + tutoria
   Apoyo hogar: BAJO -> mentoria
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7007, 2005, 6010, 1, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7008, 2005, 6012, 1, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7009, 2005, 6011, 1, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7010, 2005, 6021, 1, 'ALTA', 'FINALIZADO');


/* Mariam - semestre 2
   Matematica: 4.5 -> material
   Lenguaje:   4.2 -> material
   Apoyo hogar: BAJO -> mentoria */

INSERT INTO ASIGNACION_APOYO
VALUES (7011, 2005, 6010, 2, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7012, 2005, 6012, 2, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7013, 2005, 6021, 2, 'ALTA', 'FINALIZADO');


/* ============================================================
   SAMUEL - 7 BASICO - 2025 - SEMESTRE 2

   Matematica: 3.5 -> material + tutoria
   Lenguaje:   3.9 -> material + tutoria
   Apoyo hogar: BAJO -> mentoria
   Socioeconomico BAJO + acceso BAJO -> tecnologico
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7014, 2007, 6006, 2, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7015, 2007, 6005, 2, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7016, 2007, 6008, 2, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7017, 2007, 6007, 2, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7018, 2007, 6021, 2, 'ALTA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7019, 2007, 6022, 2, 'ALTA', 'FINALIZADO');


/* ============================================================
   AMINA - 7 BASICO - 2026 - SEMESTRE 2

   Matematica: 4.8 -> solo material
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7020, 2002, 6006, 2, 'MEDIA', 'ASIGNADO');


/* ============================================================
   MARIAM - 1 MEDIO - 2026 - SEMESTRE 1

   Matematica: 3.6 -> material + tutoria
   Lenguaje:   4.0 -> material
   Apoyo hogar: BAJO -> mentoria
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7021, 2006, 6014, 1, 'MEDIA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7022, 2006, 6013, 1, 'ALTA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7023, 2006, 6016, 1, 'MEDIA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7024, 2006, 6021, 1, 'ALTA', 'ASIGNADO');


/* Mariam - semestre 2
   Matematica: 4.3 -> material
   Lenguaje:   4.6 -> material */

INSERT INTO ASIGNACION_APOYO
VALUES (7025, 2006, 6014, 2, 'MEDIA', 'RECOMENDADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7026, 2006, 6016, 2, 'MEDIA', 'RECOMENDADO');


/* ============================================================
   SAMUEL - REPITE 7 BASICO - 2026 - SEMESTRE 2

   Matematica: 4.6 -> material
   Lenguaje:   4.7 -> material
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7027, 2008, 6006, 2, 'MEDIA', 'FINALIZADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7028, 2008, 6008, 2, 'MEDIA', 'FINALIZADO');


/* ============================================================
   KWAME - 2 MEDIO - 2026 - SEMESTRE 1

   Matematica: 3.9 -> material + tutoria
   Lenguaje:   4.6 -> material
   Socioeconomico BAJO + acceso BAJO -> tecnologico
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7029, 2012, 6018, 1, 'MEDIA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7030, 2012, 6017, 1, 'ALTA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7031, 2012, 6020, 1, 'MEDIA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7032, 2012, 6022, 1, 'ALTA', 'ASIGNADO');


/* Kwame - semestre 2
   Matematica: 4.4 -> material
   Lenguaje:   4.8 -> material */

INSERT INTO ASIGNACION_APOYO
VALUES (7033, 2012, 6018, 2, 'MEDIA', 'RECOMENDADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7034, 2012, 6020, 2, 'MEDIA', 'RECOMENDADO');


/* ============================================================
   JOSEPH - 1 MEDIO - 2026 - SEMESTRE 1

   Matematica: 3.2 -> material + tutoria
   Lenguaje:   3.5 -> material + tutoria
   Apoyo hogar: BAJO -> mentoria
   Socioeconomico BAJO + acceso BAJO -> tecnologico

   Como el estudiante se retira, los apoyos quedan CANCELADOS.
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7035, 2014, 6014, 1, 'MEDIA', 'CANCELADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7036, 2014, 6013, 1, 'ALTA', 'CANCELADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7037, 2014, 6016, 1, 'MEDIA', 'CANCELADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7038, 2014, 6015, 1, 'ALTA', 'CANCELADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7039, 2014, 6021, 1, 'ALTA', 'CANCELADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7040, 2014, 6022, 1, 'ALTA', 'CANCELADO');


/* ============================================================
   ESTHER - 8 BASICO - 2026

   Semestre 1:
   Lenguaje: 4.0 -> material
   Apoyo hogar: BAJO -> mentoria

   Nivel socioeconomico ALTO + acceso BAJO:
   no se prioriza apoyo tecnologico.
   ============================================================ */

INSERT INTO ASIGNACION_APOYO
VALUES (7041, 2015, 6012, 1, 'MEDIA', 'ASIGNADO');

INSERT INTO ASIGNACION_APOYO
VALUES (7042, 2015, 6021, 1, 'ALTA', 'ASIGNADO');


/* Esther - semestre 2
   Lenguaje: 4.5 -> material */

INSERT INTO ASIGNACION_APOYO
VALUES (7043, 2015, 6012, 2, 'MEDIA', 'RECOMENDADO');


COMMIT;