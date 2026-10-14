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
        ),

    CONSTRAINT uq_apoyo_asignatura_tipo
        UNIQUE (
            id_asignatura,
            tipo_apoyo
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

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1012, 'Ayodele', 'Adeniran', DATE '2007-01-05', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1013, 'Farai', 'Chigova', DATE '2007-01-29', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1014, 'Themba', 'Mthethwa', DATE '2007-02-20', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1015, 'Rehema', 'Mwakipesile', DATE '2007-03-16', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1016, 'Temitope', 'Balogun', DATE '2007-04-09', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1017, 'Emeka', 'Umeh', DATE '2007-05-03', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1018, 'Zodwa', 'Mhlongo', DATE '2007-05-27', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1007, 'Fatima', 'Traore', DATE '2007-06-19', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1019, 'Nolwazi', 'Zulu', DATE '2007-07-14', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1020, 'Bukola', 'Akinola', DATE '2007-08-07', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1021, 'Modupe', 'Salami', DATE '2007-08-31', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1022, 'Kalkidan', 'Hagos', DATE '2007-09-24', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1023, 'Nnamdi', 'Madu', DATE '2007-10-18', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1024, 'Yonatan', 'Wolde', DATE '2007-11-11', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1025, 'Ato', 'Quartey', DATE '2007-12-05', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1026, 'Abebe', 'Desta', DATE '2008-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1027, 'Adjoa', 'Nyarko', DATE '2008-01-29', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1028, 'Saba', 'Tesfaye', DATE '2008-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1029, 'Yaa', 'Opoku', DATE '2008-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1030, 'Munashe', 'Mangwende', DATE '2008-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1031, 'Binta', 'Diarra', DATE '2008-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1032, 'Hamisi', 'Kimaro', DATE '2008-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1033, 'Henok', 'Tekle', DATE '2008-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1034, 'Kelechi', 'Udeh', DATE '2008-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1035, 'Onyeka', 'Nwankwo', DATE '2008-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1036, 'Zuberi', 'Mrema', DATE '2008-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1037, 'Ngozi', 'Chukwu', DATE '2008-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1038, 'Hamisi', 'Bakari', DATE '2008-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1039, 'Salim', 'Mussa', DATE '2008-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1040, 'Esi', 'Danso', DATE '2008-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1041, 'Zuberi', 'Suleiman', DATE '2009-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1042, 'Uche', 'Ekwueme', DATE '2009-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1043, 'Asha', 'Mhando', DATE '2009-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1044, 'Thandiwe', 'Tshabalala', DATE '2009-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1011, 'Ibrahim', 'Sesay', DATE '2009-04-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1045, 'Ibrahima', 'Diallo', DATE '2009-04-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1046, 'Akosua', 'Acheampong', DATE '2009-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1047, 'Subira', 'Suleiman', DATE '2009-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1048, 'Asha', 'Rashidi', DATE '2009-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1049, 'Aminata', 'Fall', DATE '2009-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1050, 'Dawit', 'Haile', DATE '2009-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1051, 'Rahel', 'Ayele', DATE '2009-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1052, 'Nnamdi', 'Okonkwo', DATE '2009-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1053, 'Sekou', 'Traore', DATE '2009-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1054, 'Amani', 'Mrema', DATE '2009-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1055, 'Femi', 'Ajayi', DATE '2010-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1069, 'Funmilayo', 'Falade', DATE '2010-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1056, 'Chinonso', 'Onoh', DATE '2010-02-08', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1057, 'Subira', 'Hamisi', DATE '2010-03-04', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1058, 'Henok', 'Mekonnen', DATE '2010-03-28', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1059, 'Neema', 'Mwakyembe', DATE '2010-04-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1060, 'Eden', 'Abraha', DATE '2010-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1061, 'Abena', 'Antwi', DATE '2010-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1062, 'Takudzwa', 'Chikore', DATE '2010-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1063, 'Mandla', 'Cele', DATE '2010-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1064, 'Nahom', 'Alemu', DATE '2010-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1065, 'Chiamaka', 'Nwosu', DATE '2010-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1066, 'Poku', 'Frimpong', DATE '2010-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1006, 'Kwame', 'Boateng', DATE '2010-11-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1067, 'Malaika', 'Kweka', DATE '2010-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1068, 'Araba', 'Asante', DATE '2011-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1008, 'Joseph', 'Okoro', DATE '2011-01-25', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1070, 'Kehinde', 'Ojo', DATE '2011-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1071, 'Kelechi', 'Kalu', DATE '2011-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1072, 'Tapiwa', 'Mupfumi', DATE '2011-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1073, 'Nuru', 'Mrema', DATE '2011-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1074, 'Henok', 'Berhane', DATE '2011-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1005, 'Grace', 'Ndlovu', DATE '2011-07-08', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1075, 'Uche', 'Okonkwo', DATE '2011-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1076, 'Sena', 'Asante', DATE '2011-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1077, 'Yared', 'Bekele', DATE '2011-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1078, 'Modupe', 'Akande', DATE '2011-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1079, 'Saida', 'Hamisi', DATE '2011-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1080, 'Vimbai', 'Chiwenga', DATE '2011-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1003, 'Mariam', 'Diallo', DATE '2011-12-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1081, 'Adaeze', 'Ibe', DATE '2012-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1082, 'Saida', 'Magesa', DATE '2012-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1009, 'Esther', 'Adebayo', DATE '2012-02-10', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1004, 'Samuel', 'Kofi', DATE '2012-03-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1083, 'Damilola', 'Ajayi', DATE '2012-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1084, 'Ikechukwu', 'Okonkwo', DATE '2012-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1085, 'Vimbai', 'Mutasa', DATE '2012-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1086, 'Bahati', 'Hamisi', DATE '2012-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1087, 'Adama', 'Jallow', DATE '2012-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1088, 'Uzoma', 'Nwafor', DATE '2012-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1002, 'Daniel', 'Mensah', DATE '2012-09-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1089, 'Kofi', 'Sarpong', DATE '2012-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1090, 'Lwazi', 'Gumede', DATE '2012-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1091, 'Bahati', 'Mwakalinga', DATE '2012-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1092, 'Kobina', 'Badu', DATE '2012-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1093, 'Nkosazana', 'Mkhize', DATE '2013-01-05', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1094, 'Tanaka', 'Chikore', DATE '2013-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1095, 'Yaw', 'Badu', DATE '2013-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1096, 'Hamisi', 'Juma', DATE '2013-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1097, 'Kwesi', 'Amankwah', DATE '2013-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1001, 'Amina', 'Kamara', DATE '2013-05-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1098, 'Morenike', 'Ajayi', DATE '2013-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1099, 'Jabari', 'Mwakyembe', DATE '2013-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1100, 'Efua', 'Owusu', DATE '2013-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1101, 'Tapiwa', 'Matiza', DATE '2013-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1102, 'Nahom', 'Yohannes', DATE '2013-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1103, 'Araba', 'Opoku', DATE '2013-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1104, 'Ato', 'Asante', DATE '2013-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1105, 'Abena', 'Nyarko', DATE '2013-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1106, 'Yaa', 'Appiah', DATE '2013-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1107, 'Ato', 'Darko', DATE '2014-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1108, 'Zanele', 'Mthembu', DATE '2014-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1109, 'Akosua', 'Agyeman', DATE '2014-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1110, 'Neema', 'Mussa', DATE '2014-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1111, 'Sipho', 'Dlamini', DATE '2014-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1112, 'Nandi', 'Ndlovu', DATE '2014-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1113, 'Ousmane', 'Fall', DATE '2014-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1114, 'Getachew', 'Haile', DATE '2014-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1115, 'Modibo', 'Bah', DATE '2014-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1116, 'Adwoa', 'Frimpong', DATE '2014-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1117, 'Kalkidan', 'Tekle', DATE '2014-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1118, 'Bakari', 'Kimaro', DATE '2014-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1119, 'Rumbidzai', 'Manyika', DATE '2014-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1120, 'Baraka', 'Mfaume', DATE '2014-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1121, 'Lamine', 'Sissoko', DATE '2014-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1122, 'Chibuzo', 'Nwafor', DATE '2015-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1123, 'Kwesi', 'Frimpong', DATE '2015-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1124, 'Temitope', 'Fashola', DATE '2015-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1125, 'Lamine', 'Jallow', DATE '2015-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1126, 'Fatoumata', 'Sowe', DATE '2015-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1127, 'Morenike', 'Falade', DATE '2015-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1128, 'Zodwa', 'Khumalo', DATE '2015-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1129, 'Folake', 'Akinola', DATE '2015-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1130, 'Kofi', 'Gyasi', DATE '2015-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1131, 'Yonatan', 'Haile', DATE '2015-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1132, 'Tanaka', 'Matiza', DATE '2015-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1133, 'Binta', 'Camara', DATE '2015-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1134, 'Malaika', 'Mwakipesile', DATE '2015-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1135, 'Alemayehu', 'Tesfaye', DATE '2015-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1136, 'Adjoa', 'Adjei', DATE '2015-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1137, 'Souleymane', 'Fofana', DATE '2016-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1138, 'Rehema', 'Mkapa', DATE '2016-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1139, 'Rehema', 'Kimaro', DATE '2016-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1140, 'Nnamdi', 'Ezeani', DATE '2016-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1141, 'Bahati', 'Mfinanga', DATE '2016-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1142, 'Poku', 'Appiah', DATE '2016-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1143, 'Kamaria', 'Mushi', DATE '2016-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1144, 'Ermias', 'Negash', DATE '2016-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1145, 'Vimbai', 'Chikore', DATE '2016-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1146, 'Chidinma', 'Kalu', DATE '2016-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1147, 'Vuyani', 'Ngcobo', DATE '2016-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1148, 'Ebuka', 'Madu', DATE '2016-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1149, 'Vuyani', 'Mahlangu', DATE '2016-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1150, 'Nyasha', 'Manyika', DATE '2016-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1151, 'Selamawit', 'Berhane', DATE '2016-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1152, 'Adjoa', 'Osei', DATE '2017-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1153, 'Bongani', 'Gumede', DATE '2017-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1154, 'Ikechukwu', 'Ibe', DATE '2017-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1155, 'Sira', 'Cisse', DATE '2017-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1156, 'Tadiwa', 'Mutasa', DATE '2017-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1157, 'Ekow', 'Sarpong', DATE '2017-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1158, 'Nnamdi', 'Anozie', DATE '2017-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1159, 'Bakari', 'Rashidi', DATE '2017-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1160, 'Themba', 'Cele', DATE '2017-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1010, 'Nia', 'Mbeki', DATE '2017-08-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1161, 'Juma', 'Bakari', DATE '2017-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1162, 'Nyasha', 'Matiza', DATE '2017-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1163, 'Siyabonga', 'Nkosi', DATE '2017-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1164, 'Amarachi', 'Eze', DATE '2017-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1165, 'Nkiru', 'Nwafor', DATE '2017-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1166, 'Obinna', 'Okafor', DATE '2018-01-05', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1167, 'Kemi', 'Akande', DATE '2018-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1168, 'Lamine', 'Njie', DATE '2018-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1169, 'Zodwa', 'Mahlangu', DATE '2018-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1170, 'Chinedu', 'Okafor', DATE '2018-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1171, 'Kofi', 'Asante', DATE '2018-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1172, 'Dayo', 'Lawal', DATE '2018-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1173, 'Tunde', 'Akande', DATE '2018-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1174, 'Tinashe', 'Chikore', DATE '2018-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1175, 'Boubacar', 'Gueye', DATE '2018-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1176, 'Rudo', 'Gono', DATE '2018-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1177, 'Vimbai', 'Marufu', DATE '2018-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1178, 'Uche', 'Chukwu', DATE '2018-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1179, 'Rudo', 'Chibanda', DATE '2018-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1180, 'Fatoumata', 'Sissoko', DATE '2018-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1181, 'Ayanda', 'Tshabalala', DATE '2019-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1182, 'Yared', 'Meles', DATE '2019-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1183, 'Salim', 'Suleiman', DATE '2019-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1184, 'Tanaka', 'Mutasa', DATE '2019-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1185, 'Subira', 'Mponda', DATE '2019-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1186, 'Sira', 'Diallo', DATE '2019-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1187, 'Fiifi', 'Addo', DATE '2019-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1188, 'Mandla', 'Mthethwa', DATE '2019-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1189, 'Hasani', 'Rashidi', DATE '2019-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1190, 'Kemi', 'Adeniran', DATE '2019-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1191, 'Tafadzwa', 'Zimunya', DATE '2019-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1192, 'Amahle', 'Molefe', DATE '2019-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1193, 'Rashidi', 'Mwinyi', DATE '2019-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1194, 'Ermias', 'Wolde', DATE '2019-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (1195, 'Aminata', 'Diallo', DATE '2019-12-17', 'ACTIVO');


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

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2018, 1167, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2019, 1170, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2020, 1173, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2021, 1176, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2022, 1179, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2023, 1168, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2024, 1171, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2025, 1174, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2026, 1177, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2027, 1180, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2028, 1166, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2029, 1169, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2030, 1172, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2031, 1175, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2032, 1178, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2033, 1154, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2034, 1157, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2035, 1160, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2036, 1163, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2037, 1165, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2039, 1152, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2040, 1155, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2041, 1158, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2042, 1161, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2043, 1153, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2044, 1156, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2045, 1159, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2046, 1162, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2047, 1164, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2048, 1137, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2049, 1140, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2050, 1143, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2051, 1146, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2052, 1149, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2053, 1138, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2054, 1141, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2055, 1144, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2056, 1147, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2057, 1150, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2058, 1139, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2059, 1142, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2060, 1145, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2061, 1148, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2062, 1151, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2063, 1123, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2064, 1126, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2065, 1129, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2066, 1132, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2067, 1135, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2068, 1124, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2069, 1127, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2070, 1130, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2071, 1133, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2072, 1136, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2073, 1122, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2074, 1125, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2075, 1128, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2076, 1131, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2077, 1134, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2079, 1112, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2080, 1115, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2081, 1118, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2082, 1121, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2083, 1107, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2084, 1110, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2085, 1113, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2086, 1116, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2087, 1119, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2088, 1108, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2089, 1111, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2090, 1114, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2091, 1117, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2092, 1120, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2001, 1001, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2093, 1093, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2094, 1096, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2095, 1099, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2096, 1102, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2097, 1094, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2098, 1097, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2099, 1100, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2100, 1103, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2101, 1105, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2102, 1095, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2103, 1098, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2104, 1101, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2105, 1104, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2106, 1106, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2003, 1002, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2108, 1082, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2109, 1085, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2110, 1088, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2007, 1004, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2111, 1083, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2112, 1086, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2113, 1089, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2114, 1091, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2115, 1081, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2116, 1084, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2117, 1087, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2118, 1090, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2119, 1092, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2009, 1005, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2120, 1071, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2121, 1074, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2122, 1077, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2123, 1079, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2124, 1080, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2005, 1003, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2125, 1008, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2126, 1068, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2127, 1072, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2128, 1075, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2129, 1070, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2130, 1073, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2131, 1076, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2132, 1078, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2133, 1055, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2134, 1058, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2135, 1061, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2136, 1064, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2137, 1067, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2139, 1059, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2140, 1062, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2141, 1065, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2142, 1069, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2011, 1006, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2143, 1057, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2144, 1060, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2145, 1063, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2146, 1066, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2147, 1042, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2148, 1045, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2149, 1048, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2150, 1051, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2151, 1053, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2152, 1043, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2153, 1046, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2154, 1049, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2155, 1052, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2156, 1054, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2158, 1041, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2159, 1044, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2160, 1047, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2161, 1050, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2162, 1028, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2163, 1031, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2164, 1034, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2165, 1037, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2166, 1040, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2167, 1026, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2168, 1029, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2169, 1032, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2170, 1035, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2171, 1038, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2172, 1027, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2173, 1030, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2174, 1033, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2175, 1036, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2176, 1039, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2177, 1012, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2178, 1015, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2179, 1018, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2180, 1021, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2181, 1024, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2182, 1013, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2183, 1016, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2184, 1019, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2185, 1022, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2186, 1025, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2013, 1007, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2187, 1014, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2188, 1017, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2189, 1020, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2190, 1023, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2191, 1181, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2192, 1184, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2193, 1187, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2194, 1190, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2195, 1193, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2196, 1182, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2197, 1185, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2198, 1188, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2199, 1191, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2200, 1194, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2201, 1183, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2202, 1186, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2203, 1189, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2204, 1192, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2205, 1195, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2207, 1170, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2208, 1173, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2209, 1176, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2210, 1179, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2206, 1167, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2211, 1168, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2212, 1171, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2213, 1174, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2214, 1177, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2215, 1180, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2217, 1169, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2218, 1172, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2219, 1175, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2220, 1178, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2221, 1154, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2222, 1157, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2223, 1160, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2224, 1163, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2225, 1165, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2016, 1010, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2227, 1155, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2228, 1158, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2229, 1161, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2226, 1152, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2230, 1153, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2231, 1156, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2232, 1159, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2233, 1162, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2234, 1164, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2250, 1123, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2235, 1137, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2236, 1140, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2237, 1143, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2238, 1146, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2239, 1149, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2240, 1138, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2241, 1141, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2242, 1144, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2243, 1147, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2244, 1150, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2245, 1139, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2246, 1142, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2247, 1145, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2248, 1148, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2249, 1151, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2260, 1122, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2251, 1126, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2252, 1129, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2253, 1132, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2254, 1135, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2256, 1127, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2257, 1130, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2258, 1133, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2259, 1136, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2261, 1125, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2262, 1128, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2263, 1131, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2264, 1134, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2265, 1109, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2266, 1112, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2267, 1115, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2268, 1118, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2269, 1121, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2284, 1094, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2270, 1107, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2271, 1110, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2272, 1113, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2273, 1116, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2274, 1119, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2275, 1108, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2276, 1111, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2277, 1114, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2278, 1117, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2279, 1120, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2002, 1001, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2281, 1096, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2282, 1099, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2283, 1102, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2008, 1004, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2285, 1097, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2286, 1100, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2287, 1103, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2288, 1105, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2289, 1095, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2290, 1098, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2291, 1101, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2292, 1104, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2293, 1106, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2004, 1002, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2015, 1009, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2295, 1085, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2296, 1088, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2297, 1083, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2298, 1086, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2299, 1089, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2300, 1091, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2301, 1081, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2294, 1082, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2302, 1084, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2303, 1087, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2304, 1090, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2305, 1092, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2306, 1071, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2307, 1074, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2308, 1077, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2309, 1079, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2310, 1080, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2006, 1003, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2014, 1008, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2311, 1068, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2312, 1072, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2313, 1075, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2010, 1005, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2314, 1070, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2315, 1073, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2316, 1076, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2317, 1078, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2318, 1055, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2319, 1058, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2320, 1061, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2321, 1064, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2322, 1067, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2323, 1056, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2324, 1059, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2325, 1062, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2326, 1065, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2327, 1069, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2012, 1006, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2343, 1044, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2328, 1057, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2329, 1060, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2330, 1063, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2331, 1066, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2332, 1042, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2333, 1045, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2334, 1048, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2335, 1051, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2336, 1053, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2337, 1043, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2338, 1046, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2339, 1049, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2340, 1052, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2341, 1054, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2017, 1011, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2342, 1041, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2344, 1047, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2345, 1050, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2351, 1026, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2346, 1028, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2347, 1031, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2348, 1034, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2349, 1037, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2350, 1040, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2352, 1029, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2353, 1032, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2354, 1035, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2355, 1038, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2357, 1030, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2358, 1033, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2359, 1036, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (2360, 1039, 3, 12, 2026);


/* ============================================================
   INSERTS - ASIGNATURA
   ============================================================ */

/* 1 Basico */
INSERT INTO ASIGNATURA VALUES (1, 1, 'MAT_1B', 'Matematica 1 Basico');
INSERT INTO ASIGNATURA VALUES (2, 1, 'LEN_1B', 'Lenguaje 1 Basico');
INSERT INTO ASIGNATURA VALUES (25, 1, 'HIS_1B', 'Historia 1 Basico');

/* 2 Basico */
INSERT INTO ASIGNATURA VALUES (3, 2, 'MAT_2B', 'Matematica 2 Basico');
INSERT INTO ASIGNATURA VALUES (4, 2, 'LEN_2B', 'Lenguaje 2 Basico');
INSERT INTO ASIGNATURA VALUES (26, 2, 'HIS_2B', 'Historia 2 Basico');

/* 3 Basico */
INSERT INTO ASIGNATURA VALUES (5, 3, 'MAT_3B', 'Matematica 3 Basico');
INSERT INTO ASIGNATURA VALUES (6, 3, 'LEN_3B', 'Lenguaje 3 Basico');
INSERT INTO ASIGNATURA VALUES (27, 3, 'HIS_3B', 'Historia 3 Basico');

/* 4 Basico */
INSERT INTO ASIGNATURA VALUES (7, 4, 'MAT_4B', 'Matematica 4 Basico');
INSERT INTO ASIGNATURA VALUES (8, 4, 'LEN_4B', 'Lenguaje 4 Basico');
INSERT INTO ASIGNATURA VALUES (28, 4, 'HIS_4B', 'Historia 4 Basico');

/* 5 Basico */
INSERT INTO ASIGNATURA VALUES (9, 5, 'MAT_5B', 'Matematica 5 Basico');
INSERT INTO ASIGNATURA VALUES (10, 5, 'LEN_5B', 'Lenguaje 5 Basico');
INSERT INTO ASIGNATURA VALUES (29, 5, 'HIS_5B', 'Historia 5 Basico');

/* 6 Basico */
INSERT INTO ASIGNATURA VALUES (11, 6, 'MAT_6B', 'Matematica 6 Basico');
INSERT INTO ASIGNATURA VALUES (12, 6, 'LEN_6B', 'Lenguaje 6 Basico');
INSERT INTO ASIGNATURA VALUES (30, 6, 'HIS_6B', 'Historia 6 Basico');

/* 7 Basico */
INSERT INTO ASIGNATURA VALUES (13, 7, 'MAT_7B', 'Matematica 7 Basico');
INSERT INTO ASIGNATURA VALUES (14, 7, 'LEN_7B', 'Lenguaje 7 Basico');
INSERT INTO ASIGNATURA VALUES (31, 7, 'HIS_7B', 'Historia 7 Basico');

/* 8 Basico */
INSERT INTO ASIGNATURA VALUES (15, 8, 'MAT_8B', 'Matematica 8 Basico');
INSERT INTO ASIGNATURA VALUES (16, 8, 'LEN_8B', 'Lenguaje 8 Basico');
INSERT INTO ASIGNATURA VALUES (32, 8, 'HIS_8B', 'Historia 8 Basico');

/* 1 Medio */
INSERT INTO ASIGNATURA VALUES (17, 9, 'MAT_1M', 'Matematica 1 Medio');
INSERT INTO ASIGNATURA VALUES (18, 9, 'LEN_1M', 'Lenguaje 1 Medio');
INSERT INTO ASIGNATURA VALUES (33, 9, 'HIS_1M', 'Historia 1 Medio');

/* 2 Medio */
INSERT INTO ASIGNATURA VALUES (19, 10, 'MAT_2M', 'Matematica 2 Medio');
INSERT INTO ASIGNATURA VALUES (20, 10, 'LEN_2M', 'Lenguaje 2 Medio');
INSERT INTO ASIGNATURA VALUES (34, 10, 'HIS_2M', 'Historia 2 Medio');

/* 3 Medio */
INSERT INTO ASIGNATURA VALUES (21, 11, 'MAT_3M', 'Matematica 3 Medio');
INSERT INTO ASIGNATURA VALUES (22, 11, 'LEN_3M', 'Lenguaje 3 Medio');
INSERT INTO ASIGNATURA VALUES (35, 11, 'HIS_3M', 'Historia 3 Medio');

/* 4 Medio */
INSERT INTO ASIGNATURA VALUES (23, 12, 'MAT_4M', 'Matematica 4 Medio');
INSERT INTO ASIGNATURA VALUES (24, 12, 'LEN_4M', 'Lenguaje 4 Medio');
INSERT INTO ASIGNATURA VALUES (36, 12, 'HIS_4M', 'Historia 4 Medio');


/* ============================================================
   INSERTS - RENDIMIENTO_ACADEMICO
   ============================================================ */

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4067, 2018, 1, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4068, 2018, 2, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4069, 2018, 25, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4070, 2018, 1, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4071, 2018, 2, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4072, 2018, 25, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4073, 2019, 1, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4074, 2019, 2, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4075, 2019, 25, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4076, 2019, 1, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4077, 2019, 2, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4078, 2019, 25, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4079, 2020, 1, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4080, 2020, 2, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4081, 2020, 25, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4082, 2020, 1, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4083, 2020, 2, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4084, 2020, 25, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4085, 2021, 1, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4086, 2021, 2, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4087, 2021, 25, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4088, 2021, 1, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4089, 2021, 2, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4090, 2021, 25, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4091, 2022, 1, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4092, 2022, 2, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4093, 2022, 25, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4094, 2022, 1, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4095, 2022, 2, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4096, 2022, 25, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4097, 2023, 1, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4098, 2023, 2, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4099, 2023, 25, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4100, 2023, 1, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4101, 2023, 2, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4102, 2023, 25, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4103, 2024, 1, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4104, 2024, 2, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4105, 2024, 25, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4106, 2024, 1, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4107, 2024, 2, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4108, 2024, 25, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4109, 2025, 1, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4110, 2025, 2, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4111, 2025, 25, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4112, 2025, 1, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4113, 2025, 2, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4114, 2025, 25, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4115, 2026, 1, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4116, 2026, 2, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4117, 2026, 25, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4118, 2026, 1, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4119, 2026, 2, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4120, 2026, 25, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4121, 2027, 1, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4122, 2027, 2, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4123, 2027, 25, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4124, 2027, 1, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4125, 2027, 2, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4126, 2027, 25, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4127, 2028, 1, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4128, 2028, 2, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4129, 2028, 25, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4130, 2028, 1, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4131, 2028, 2, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4132, 2028, 25, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4133, 2029, 1, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4134, 2029, 2, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4135, 2029, 25, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4136, 2029, 1, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4137, 2029, 2, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4138, 2029, 25, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4139, 2030, 1, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4140, 2030, 2, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4141, 2030, 25, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4142, 2030, 1, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4143, 2030, 2, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4144, 2030, 25, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4145, 2031, 1, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4146, 2031, 2, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4147, 2031, 25, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4148, 2031, 1, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4149, 2031, 2, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4150, 2031, 25, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4151, 2032, 1, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4152, 2032, 2, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4153, 2032, 25, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4154, 2032, 1, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4155, 2032, 2, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4156, 2032, 25, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4157, 2033, 3, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4158, 2033, 4, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4159, 2033, 26, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4160, 2033, 3, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4161, 2033, 4, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4162, 2033, 26, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4163, 2034, 3, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4164, 2034, 4, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4165, 2034, 26, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4166, 2034, 3, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4167, 2034, 4, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4168, 2034, 26, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4169, 2035, 3, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4170, 2035, 4, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4171, 2035, 26, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4172, 2035, 3, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4173, 2035, 4, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4174, 2035, 26, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4175, 2036, 3, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4176, 2036, 4, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4177, 2036, 26, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4178, 2036, 3, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4179, 2036, 4, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4180, 2036, 26, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4181, 2037, 3, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4182, 2037, 4, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4183, 2037, 26, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4184, 2037, 3, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4185, 2037, 4, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4186, 2037, 26, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4187, 2039, 3, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4188, 2039, 4, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4189, 2039, 26, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4190, 2039, 3, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4191, 2039, 4, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4192, 2039, 26, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4193, 2040, 3, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4194, 2040, 4, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4195, 2040, 26, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4196, 2040, 3, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4197, 2040, 4, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4198, 2040, 26, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4199, 2041, 3, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4200, 2041, 4, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4201, 2041, 26, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4202, 2041, 3, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4203, 2041, 4, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4204, 2041, 26, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4205, 2042, 3, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4206, 2042, 4, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4207, 2042, 26, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4208, 2042, 3, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4209, 2042, 4, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4210, 2042, 26, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4211, 2043, 3, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4212, 2043, 4, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4213, 2043, 26, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4214, 2043, 3, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4215, 2043, 4, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4216, 2043, 26, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4217, 2044, 3, 1, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4218, 2044, 4, 1, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4219, 2044, 26, 1, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4220, 2044, 3, 2, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4221, 2044, 4, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4222, 2044, 26, 2, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4223, 2045, 3, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4224, 2045, 4, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4225, 2045, 26, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4226, 2045, 3, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4227, 2045, 4, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4228, 2045, 26, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4229, 2046, 3, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4230, 2046, 4, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4231, 2046, 26, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4232, 2046, 3, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4233, 2046, 4, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4234, 2046, 26, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4235, 2047, 3, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4236, 2047, 4, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4237, 2047, 26, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4238, 2047, 3, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4239, 2047, 4, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4240, 2047, 26, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4241, 2048, 5, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4242, 2048, 6, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4243, 2048, 27, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4244, 2048, 5, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4245, 2048, 6, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4246, 2048, 27, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4247, 2049, 5, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4248, 2049, 6, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4249, 2049, 27, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4250, 2049, 5, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4251, 2049, 6, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4252, 2049, 27, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4253, 2050, 5, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4254, 2050, 6, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4255, 2050, 27, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4256, 2050, 5, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4257, 2050, 6, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4258, 2050, 27, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4259, 2051, 5, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4260, 2051, 6, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4261, 2051, 27, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4262, 2051, 5, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4263, 2051, 6, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4264, 2051, 27, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4265, 2052, 5, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4266, 2052, 6, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4267, 2052, 27, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4268, 2052, 5, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4269, 2052, 6, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4270, 2052, 27, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4271, 2053, 5, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4272, 2053, 6, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4273, 2053, 27, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4274, 2053, 5, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4275, 2053, 6, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4276, 2053, 27, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4277, 2054, 5, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4278, 2054, 6, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4279, 2054, 27, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4280, 2054, 5, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4281, 2054, 6, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4282, 2054, 27, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4283, 2055, 5, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4284, 2055, 6, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4285, 2055, 27, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4286, 2055, 5, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4287, 2055, 6, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4288, 2055, 27, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4289, 2056, 5, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4290, 2056, 6, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4291, 2056, 27, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4292, 2056, 5, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4293, 2056, 6, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4294, 2056, 27, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4295, 2057, 5, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4296, 2057, 6, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4297, 2057, 27, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4298, 2057, 5, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4299, 2057, 6, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4300, 2057, 27, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4301, 2058, 5, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4302, 2058, 6, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4303, 2058, 27, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4304, 2058, 5, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4305, 2058, 6, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4306, 2058, 27, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4307, 2059, 5, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4308, 2059, 6, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4309, 2059, 27, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4310, 2059, 5, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4311, 2059, 6, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4312, 2059, 27, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4313, 2060, 5, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4314, 2060, 6, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4315, 2060, 27, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4316, 2060, 5, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4317, 2060, 6, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4318, 2060, 27, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4319, 2061, 5, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4320, 2061, 6, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4321, 2061, 27, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4322, 2061, 5, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4323, 2061, 6, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4324, 2061, 27, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4325, 2062, 5, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4326, 2062, 6, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4327, 2062, 27, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4328, 2062, 5, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4329, 2062, 6, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4330, 2062, 27, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4331, 2063, 7, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4332, 2063, 8, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4333, 2063, 28, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4334, 2063, 7, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4335, 2063, 8, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4336, 2063, 28, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4337, 2064, 7, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4338, 2064, 8, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4339, 2064, 28, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4340, 2064, 7, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4341, 2064, 8, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4342, 2064, 28, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4343, 2065, 7, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4344, 2065, 8, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4345, 2065, 28, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4346, 2065, 7, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4347, 2065, 8, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4348, 2065, 28, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4349, 2066, 7, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4350, 2066, 8, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4351, 2066, 28, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4352, 2066, 7, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4353, 2066, 8, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4354, 2066, 28, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4355, 2067, 7, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4356, 2067, 8, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4357, 2067, 28, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4358, 2067, 7, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4359, 2067, 8, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4360, 2067, 28, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4361, 2068, 7, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4362, 2068, 8, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4363, 2068, 28, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4364, 2068, 7, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4365, 2068, 8, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4366, 2068, 28, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4367, 2069, 7, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4368, 2069, 8, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4369, 2069, 28, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4370, 2069, 7, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4371, 2069, 8, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4372, 2069, 28, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4373, 2070, 7, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4374, 2070, 8, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4375, 2070, 28, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4376, 2070, 7, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4377, 2070, 8, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4378, 2070, 28, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4379, 2071, 7, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4380, 2071, 8, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4381, 2071, 28, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4382, 2071, 7, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4383, 2071, 8, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4384, 2071, 28, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4385, 2072, 7, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4386, 2072, 8, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4387, 2072, 28, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4388, 2072, 7, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4389, 2072, 8, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4390, 2072, 28, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4391, 2073, 7, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4392, 2073, 8, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4393, 2073, 28, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4394, 2073, 7, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4395, 2073, 8, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4396, 2073, 28, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4397, 2074, 7, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4398, 2074, 8, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4399, 2074, 28, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4400, 2074, 7, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4401, 2074, 8, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4402, 2074, 28, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4403, 2075, 7, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4404, 2075, 8, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4405, 2075, 28, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4406, 2075, 7, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4407, 2075, 8, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4408, 2075, 28, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4409, 2076, 7, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4410, 2076, 8, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4411, 2076, 28, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4412, 2076, 7, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4413, 2076, 8, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4414, 2076, 28, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4415, 2077, 7, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4416, 2077, 8, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4417, 2077, 28, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4418, 2077, 7, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4419, 2077, 8, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4420, 2077, 28, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4421, 2079, 9, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4422, 2079, 10, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4423, 2079, 29, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4424, 2079, 9, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4425, 2079, 10, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4426, 2079, 29, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4427, 2080, 9, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4428, 2080, 10, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4429, 2080, 29, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4430, 2080, 9, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4431, 2080, 10, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4432, 2080, 29, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4433, 2081, 9, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4434, 2081, 10, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4435, 2081, 29, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4436, 2081, 9, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4437, 2081, 10, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4438, 2081, 29, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4439, 2082, 9, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4440, 2082, 10, 1, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4441, 2082, 29, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4442, 2082, 9, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4443, 2082, 10, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4444, 2082, 29, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4445, 2083, 9, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4446, 2083, 10, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4447, 2083, 29, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4448, 2083, 9, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4449, 2083, 10, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4450, 2083, 29, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4451, 2084, 9, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4452, 2084, 10, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4453, 2084, 29, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4454, 2084, 9, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4455, 2084, 10, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4456, 2084, 29, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4457, 2085, 9, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4458, 2085, 10, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4459, 2085, 29, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4460, 2085, 9, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4461, 2085, 10, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4462, 2085, 29, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4463, 2086, 9, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4464, 2086, 10, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4465, 2086, 29, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4466, 2086, 9, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4467, 2086, 10, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4468, 2086, 29, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4469, 2087, 9, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4470, 2087, 10, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4471, 2087, 29, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4472, 2087, 9, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4473, 2087, 10, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4474, 2087, 29, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4475, 2088, 9, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4476, 2088, 10, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4477, 2088, 29, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4478, 2088, 9, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4479, 2088, 10, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4480, 2088, 29, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4481, 2089, 9, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4482, 2089, 10, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4483, 2089, 29, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4484, 2089, 9, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4485, 2089, 10, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4486, 2089, 29, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4487, 2090, 9, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4488, 2090, 10, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4489, 2090, 29, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4490, 2090, 9, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4491, 2090, 10, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4492, 2090, 29, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4493, 2091, 9, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4494, 2091, 10, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4495, 2091, 29, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4496, 2091, 9, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4497, 2091, 10, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4498, 2091, 29, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4499, 2092, 9, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4500, 2092, 10, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4501, 2092, 29, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4502, 2092, 9, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4503, 2092, 10, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4504, 2092, 29, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4001, 2001, 11, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4002, 2001, 12, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4505, 2001, 30, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4003, 2001, 11, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4004, 2001, 12, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4506, 2001, 30, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4507, 2093, 11, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4508, 2093, 12, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4509, 2093, 30, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4510, 2093, 11, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4511, 2093, 12, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4512, 2093, 30, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4513, 2094, 11, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4514, 2094, 12, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4515, 2094, 30, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4516, 2094, 11, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4517, 2094, 12, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4518, 2094, 30, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4519, 2095, 11, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4520, 2095, 12, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4521, 2095, 30, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4522, 2095, 11, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4523, 2095, 12, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4524, 2095, 30, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4525, 2096, 11, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4526, 2096, 12, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4527, 2096, 30, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4528, 2096, 11, 2, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4529, 2096, 12, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4530, 2096, 30, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4531, 2097, 11, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4532, 2097, 12, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4533, 2097, 30, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4534, 2097, 11, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4535, 2097, 12, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4536, 2097, 30, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4537, 2098, 11, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4538, 2098, 12, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4539, 2098, 30, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4540, 2098, 11, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4541, 2098, 12, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4542, 2098, 30, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4543, 2099, 11, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4544, 2099, 12, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4545, 2099, 30, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4546, 2099, 11, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4547, 2099, 12, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4548, 2099, 30, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4549, 2100, 11, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4550, 2100, 12, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4551, 2100, 30, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4552, 2100, 11, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4553, 2100, 12, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4554, 2100, 30, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4555, 2101, 11, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4556, 2101, 12, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4557, 2101, 30, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4558, 2101, 11, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4559, 2101, 12, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4560, 2101, 30, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4561, 2102, 11, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4562, 2102, 12, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4563, 2102, 30, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4564, 2102, 11, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4565, 2102, 12, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4566, 2102, 30, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4567, 2103, 11, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4568, 2103, 12, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4569, 2103, 30, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4570, 2103, 11, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4571, 2103, 12, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4572, 2103, 30, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4573, 2104, 11, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4574, 2104, 12, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4575, 2104, 30, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4576, 2104, 11, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4577, 2104, 12, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4578, 2104, 30, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4579, 2105, 11, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4580, 2105, 12, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4581, 2105, 30, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4582, 2105, 11, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4583, 2105, 12, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4584, 2105, 30, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4585, 2106, 11, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4586, 2106, 12, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4587, 2106, 30, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4588, 2106, 11, 2, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4589, 2106, 12, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4590, 2106, 30, 2, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4009, 2003, 13, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4010, 2003, 14, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4591, 2003, 31, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4011, 2003, 13, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4012, 2003, 14, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4592, 2003, 31, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4593, 2108, 13, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4594, 2108, 14, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4595, 2108, 31, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4596, 2108, 13, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4597, 2108, 14, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4598, 2108, 31, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4599, 2109, 13, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4600, 2109, 14, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4601, 2109, 31, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4602, 2109, 13, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4603, 2109, 14, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4604, 2109, 31, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4605, 2110, 13, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4606, 2110, 14, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4607, 2110, 31, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4608, 2110, 13, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4609, 2110, 14, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4610, 2110, 31, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4025, 2007, 13, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4026, 2007, 14, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4611, 2007, 31, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4027, 2007, 13, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4028, 2007, 14, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4612, 2007, 31, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4613, 2111, 13, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4614, 2111, 14, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4615, 2111, 31, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4616, 2111, 13, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4617, 2111, 14, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4618, 2111, 31, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4619, 2112, 13, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4620, 2112, 14, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4621, 2112, 31, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4622, 2112, 13, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4623, 2112, 14, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4624, 2112, 31, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4625, 2113, 13, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4626, 2113, 14, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4627, 2113, 31, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4628, 2113, 13, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4629, 2113, 14, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4630, 2113, 31, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4631, 2114, 13, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4632, 2114, 14, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4633, 2114, 31, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4634, 2114, 13, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4635, 2114, 14, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4636, 2114, 31, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4637, 2115, 13, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4638, 2115, 14, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4639, 2115, 31, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4640, 2115, 13, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4641, 2115, 14, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4642, 2115, 31, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4643, 2116, 13, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4644, 2116, 14, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4645, 2116, 31, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4646, 2116, 13, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4647, 2116, 14, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4648, 2116, 31, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4649, 2117, 13, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4650, 2117, 14, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4651, 2117, 31, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4652, 2117, 13, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4653, 2117, 14, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4654, 2117, 31, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4655, 2118, 13, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4656, 2118, 14, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4657, 2118, 31, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4658, 2118, 13, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4659, 2118, 14, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4660, 2118, 31, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4661, 2119, 13, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4662, 2119, 14, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4663, 2119, 31, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4664, 2119, 13, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4665, 2119, 14, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4666, 2119, 31, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4033, 2009, 15, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4034, 2009, 16, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4667, 2009, 32, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4035, 2009, 15, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4036, 2009, 16, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4668, 2009, 32, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4669, 2120, 15, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4670, 2120, 16, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4671, 2120, 32, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4672, 2120, 15, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4673, 2120, 16, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4674, 2120, 32, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4675, 2121, 15, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4676, 2121, 16, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4677, 2121, 32, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4678, 2121, 15, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4679, 2121, 16, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4680, 2121, 32, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4681, 2122, 15, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4682, 2122, 16, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4683, 2122, 32, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4684, 2122, 15, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4685, 2122, 16, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4686, 2122, 32, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4687, 2123, 15, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4688, 2123, 16, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4689, 2123, 32, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4690, 2123, 15, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4691, 2123, 16, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4692, 2123, 32, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4693, 2124, 15, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4694, 2124, 16, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4695, 2124, 32, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4696, 2124, 15, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4697, 2124, 16, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4698, 2124, 32, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4017, 2005, 15, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4018, 2005, 16, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4699, 2005, 32, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4019, 2005, 15, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4020, 2005, 16, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4700, 2005, 32, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4701, 2125, 15, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4702, 2125, 16, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4703, 2125, 32, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4704, 2125, 15, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4705, 2125, 16, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4706, 2125, 32, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4707, 2126, 15, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4708, 2126, 16, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4709, 2126, 32, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4710, 2126, 15, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4711, 2126, 16, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4712, 2126, 32, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4713, 2127, 15, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4714, 2127, 16, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4715, 2127, 32, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4716, 2127, 15, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4717, 2127, 16, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4718, 2127, 32, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4719, 2128, 15, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4720, 2128, 16, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4721, 2128, 32, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4722, 2128, 15, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4723, 2128, 16, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4724, 2128, 32, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4725, 2129, 15, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4726, 2129, 16, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4727, 2129, 32, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4728, 2129, 15, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4729, 2129, 16, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4730, 2129, 32, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4731, 2130, 15, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4732, 2130, 16, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4733, 2130, 32, 1, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4734, 2130, 15, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4735, 2130, 16, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4736, 2130, 32, 2, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4737, 2131, 15, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4738, 2131, 16, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4739, 2131, 32, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4740, 2131, 15, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4741, 2131, 16, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4742, 2131, 32, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4743, 2132, 15, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4744, 2132, 16, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4745, 2132, 32, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4746, 2132, 15, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4747, 2132, 16, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4748, 2132, 32, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4749, 2133, 17, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4750, 2133, 18, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4751, 2133, 33, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4752, 2133, 17, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4753, 2133, 18, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4754, 2133, 33, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4755, 2134, 17, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4756, 2134, 18, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4757, 2134, 33, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4758, 2134, 17, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4759, 2134, 18, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4760, 2134, 33, 2, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4761, 2135, 17, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4762, 2135, 18, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4763, 2135, 33, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4764, 2135, 17, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4765, 2135, 18, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4766, 2135, 33, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4767, 2136, 17, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4768, 2136, 18, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4769, 2136, 33, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4770, 2136, 17, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4771, 2136, 18, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4772, 2136, 33, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4773, 2137, 17, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4774, 2137, 18, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4775, 2137, 33, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4776, 2137, 17, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4777, 2137, 18, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4778, 2137, 33, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4779, 2139, 17, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4780, 2139, 18, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4781, 2139, 33, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4782, 2139, 17, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4783, 2139, 18, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4784, 2139, 33, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4785, 2140, 17, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4786, 2140, 18, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4787, 2140, 33, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4788, 2140, 17, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4789, 2140, 18, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4790, 2140, 33, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4791, 2141, 17, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4792, 2141, 18, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4793, 2141, 33, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4794, 2141, 17, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4795, 2141, 18, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4796, 2141, 33, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4797, 2142, 17, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4798, 2142, 18, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4799, 2142, 33, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4800, 2142, 17, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4801, 2142, 18, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4802, 2142, 33, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4041, 2011, 17, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4042, 2011, 18, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4803, 2011, 33, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4043, 2011, 17, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4044, 2011, 18, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4804, 2011, 33, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4805, 2143, 17, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4806, 2143, 18, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4807, 2143, 33, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4808, 2143, 17, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4809, 2143, 18, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4810, 2143, 33, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4811, 2144, 17, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4812, 2144, 18, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4813, 2144, 33, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4814, 2144, 17, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4815, 2144, 18, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4816, 2144, 33, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4817, 2145, 17, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4818, 2145, 18, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4819, 2145, 33, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4820, 2145, 17, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4821, 2145, 18, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4822, 2145, 33, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4823, 2146, 17, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4824, 2146, 18, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4825, 2146, 33, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4826, 2146, 17, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4827, 2146, 18, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4828, 2146, 33, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4829, 2147, 19, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4830, 2147, 20, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4831, 2147, 34, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4832, 2147, 19, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4833, 2147, 20, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4834, 2147, 34, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4835, 2148, 19, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4836, 2148, 20, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4837, 2148, 34, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4838, 2148, 19, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4839, 2148, 20, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4840, 2148, 34, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4841, 2149, 19, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4842, 2149, 20, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4843, 2149, 34, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4844, 2149, 19, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4845, 2149, 20, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4846, 2149, 34, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4847, 2150, 19, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4848, 2150, 20, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4849, 2150, 34, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4850, 2150, 19, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4851, 2150, 20, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4852, 2150, 34, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4853, 2151, 19, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4854, 2151, 20, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4855, 2151, 34, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4856, 2151, 19, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4857, 2151, 20, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4858, 2151, 34, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4859, 2152, 19, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4860, 2152, 20, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4861, 2152, 34, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4862, 2152, 19, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4863, 2152, 20, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4864, 2152, 34, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4865, 2153, 19, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4866, 2153, 20, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4867, 2153, 34, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4868, 2153, 19, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4869, 2153, 20, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4870, 2153, 34, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4871, 2154, 19, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4872, 2154, 20, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4873, 2154, 34, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4874, 2154, 19, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4875, 2154, 20, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4876, 2154, 34, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4877, 2155, 19, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4878, 2155, 20, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4879, 2155, 34, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4880, 2155, 19, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4881, 2155, 20, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4882, 2155, 34, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4883, 2156, 19, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4884, 2156, 20, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4885, 2156, 34, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4886, 2156, 19, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4887, 2156, 20, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4888, 2156, 34, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4889, 2158, 19, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4890, 2158, 20, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4891, 2158, 34, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4892, 2158, 19, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4893, 2158, 20, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4894, 2158, 34, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4895, 2159, 19, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4896, 2159, 20, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4897, 2159, 34, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4898, 2159, 19, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4899, 2159, 20, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4900, 2159, 34, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4901, 2160, 19, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4902, 2160, 20, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4903, 2160, 34, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4904, 2160, 19, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4905, 2160, 20, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4906, 2160, 34, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4907, 2161, 19, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4908, 2161, 20, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4909, 2161, 34, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4910, 2161, 19, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4911, 2161, 20, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4912, 2161, 34, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4913, 2162, 21, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4914, 2162, 22, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4915, 2162, 35, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4916, 2162, 21, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4917, 2162, 22, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4918, 2162, 35, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4919, 2163, 21, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4920, 2163, 22, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4921, 2163, 35, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4922, 2163, 21, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4923, 2163, 22, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4924, 2163, 35, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4925, 2164, 21, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4926, 2164, 22, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4927, 2164, 35, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4928, 2164, 21, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4929, 2164, 22, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4930, 2164, 35, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4931, 2165, 21, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4932, 2165, 22, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4933, 2165, 35, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4934, 2165, 21, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4935, 2165, 22, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4936, 2165, 35, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4937, 2166, 21, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4938, 2166, 22, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4939, 2166, 35, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4940, 2166, 21, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4941, 2166, 22, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4942, 2166, 35, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4943, 2167, 21, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4944, 2167, 22, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4945, 2167, 35, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4946, 2167, 21, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4947, 2167, 22, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4948, 2167, 35, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4949, 2168, 21, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4950, 2168, 22, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4951, 2168, 35, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4952, 2168, 21, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4953, 2168, 22, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4954, 2168, 35, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4955, 2169, 21, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4956, 2169, 22, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4957, 2169, 35, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4958, 2169, 21, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4959, 2169, 22, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4960, 2169, 35, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4961, 2170, 21, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4962, 2170, 22, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4963, 2170, 35, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4964, 2170, 21, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4965, 2170, 22, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4966, 2170, 35, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4967, 2171, 21, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4968, 2171, 22, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4969, 2171, 35, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4970, 2171, 21, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4971, 2171, 22, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4972, 2171, 35, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4973, 2172, 21, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4974, 2172, 22, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4975, 2172, 35, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4976, 2172, 21, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4977, 2172, 22, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4978, 2172, 35, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4979, 2173, 21, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4980, 2173, 22, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4981, 2173, 35, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4982, 2173, 21, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4983, 2173, 22, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4984, 2173, 35, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4985, 2174, 21, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4986, 2174, 22, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4987, 2174, 35, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4988, 2174, 21, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4989, 2174, 22, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4990, 2174, 35, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4991, 2175, 21, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4992, 2175, 22, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4993, 2175, 35, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4994, 2175, 21, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4995, 2175, 22, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4996, 2175, 35, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4997, 2176, 21, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4998, 2176, 22, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4999, 2176, 35, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5000, 2176, 21, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5001, 2176, 22, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5002, 2176, 35, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5003, 2177, 23, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5004, 2177, 24, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5005, 2177, 36, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5006, 2177, 23, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5007, 2177, 24, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5008, 2177, 36, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5009, 2178, 23, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5010, 2178, 24, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5011, 2178, 36, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5012, 2178, 23, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5013, 2178, 24, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5014, 2178, 36, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5015, 2179, 23, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5016, 2179, 24, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5017, 2179, 36, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5018, 2179, 23, 2, 2.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5019, 2179, 24, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5020, 2179, 36, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5021, 2180, 23, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5022, 2180, 24, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5023, 2180, 36, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5024, 2180, 23, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5025, 2180, 24, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5026, 2180, 36, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5027, 2181, 23, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5028, 2181, 24, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5029, 2181, 36, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5030, 2181, 23, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5031, 2181, 24, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5032, 2181, 36, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5033, 2182, 23, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5034, 2182, 24, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5035, 2182, 36, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5036, 2182, 23, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5037, 2182, 24, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5038, 2182, 36, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5039, 2183, 23, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5040, 2183, 24, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5041, 2183, 36, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5042, 2183, 23, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5043, 2183, 24, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5044, 2183, 36, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5045, 2184, 23, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5046, 2184, 24, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5047, 2184, 36, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5048, 2184, 23, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5049, 2184, 24, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5050, 2184, 36, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5051, 2185, 23, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5052, 2185, 24, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5053, 2185, 36, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5054, 2185, 23, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5055, 2185, 24, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5056, 2185, 36, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5057, 2186, 23, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5058, 2186, 24, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5059, 2186, 36, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5060, 2186, 23, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5061, 2186, 24, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5062, 2186, 36, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4049, 2013, 23, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4050, 2013, 24, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5063, 2013, 36, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4051, 2013, 23, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4052, 2013, 24, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5064, 2013, 36, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5065, 2187, 23, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5066, 2187, 24, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5067, 2187, 36, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5068, 2187, 23, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5069, 2187, 24, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5070, 2187, 36, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5071, 2188, 23, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5072, 2188, 24, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5073, 2188, 36, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5074, 2188, 23, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5075, 2188, 24, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5076, 2188, 36, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5077, 2189, 23, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5078, 2189, 24, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5079, 2189, 36, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5080, 2189, 23, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5081, 2189, 24, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5082, 2189, 36, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5083, 2190, 23, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5084, 2190, 24, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5085, 2190, 36, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5086, 2190, 23, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5087, 2190, 24, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5088, 2190, 36, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5089, 2191, 1, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5090, 2191, 2, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5091, 2191, 25, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5092, 2191, 1, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5093, 2191, 2, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5094, 2191, 25, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5095, 2192, 1, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5096, 2192, 2, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5097, 2192, 25, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5098, 2192, 1, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5099, 2192, 2, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5100, 2192, 25, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5101, 2193, 1, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5102, 2193, 2, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5103, 2193, 25, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5104, 2193, 1, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5105, 2193, 2, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5106, 2193, 25, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5107, 2194, 1, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5108, 2194, 2, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5109, 2194, 25, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5110, 2194, 1, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5111, 2194, 2, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5112, 2194, 25, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5113, 2195, 1, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5114, 2195, 2, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5115, 2195, 25, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5116, 2195, 1, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5117, 2195, 2, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5118, 2195, 25, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5119, 2196, 1, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5120, 2196, 2, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5121, 2196, 25, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5122, 2196, 1, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5123, 2196, 2, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5124, 2196, 25, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5125, 2197, 1, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5126, 2197, 2, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5127, 2197, 25, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5128, 2197, 1, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5129, 2197, 2, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5130, 2197, 25, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5131, 2198, 1, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5132, 2198, 2, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5133, 2198, 25, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5134, 2198, 1, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5135, 2198, 2, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5136, 2198, 25, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5137, 2199, 1, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5138, 2199, 2, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5139, 2199, 25, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5140, 2199, 1, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5141, 2199, 2, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5142, 2199, 25, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5143, 2200, 1, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5144, 2200, 2, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5145, 2200, 25, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5146, 2200, 1, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5147, 2200, 2, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5148, 2200, 25, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5149, 2201, 1, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5150, 2201, 2, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5151, 2201, 25, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5152, 2201, 1, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5153, 2201, 2, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5154, 2201, 25, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5155, 2202, 1, 1, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5156, 2202, 2, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5157, 2202, 25, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5158, 2202, 1, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5159, 2202, 2, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5160, 2202, 25, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5161, 2203, 1, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5162, 2203, 2, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5163, 2203, 25, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5164, 2203, 1, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5165, 2203, 2, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5166, 2203, 25, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5167, 2204, 1, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5168, 2204, 2, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5169, 2204, 25, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5170, 2204, 1, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5171, 2204, 2, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5172, 2204, 25, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5173, 2205, 1, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5174, 2205, 2, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5175, 2205, 25, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5176, 2205, 1, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5177, 2205, 2, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5178, 2205, 25, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5179, 2207, 3, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5180, 2207, 4, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5181, 2207, 26, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5182, 2207, 3, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5183, 2207, 4, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5184, 2207, 26, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5185, 2208, 3, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5186, 2208, 4, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5187, 2208, 26, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5188, 2208, 3, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5189, 2208, 4, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5190, 2208, 26, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5191, 2209, 3, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5192, 2209, 4, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5193, 2209, 26, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5194, 2209, 3, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5195, 2209, 4, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5196, 2209, 26, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5197, 2210, 3, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5198, 2210, 4, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5199, 2210, 26, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5200, 2210, 3, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5201, 2210, 4, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5202, 2210, 26, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5203, 2206, 3, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5204, 2206, 4, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5205, 2206, 26, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5206, 2206, 3, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5207, 2206, 4, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5208, 2206, 26, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5209, 2211, 3, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5210, 2211, 4, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5211, 2211, 26, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5212, 2211, 3, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5213, 2211, 4, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5214, 2211, 26, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5215, 2212, 3, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5216, 2212, 4, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5217, 2212, 26, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5218, 2212, 3, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5219, 2212, 4, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5220, 2212, 26, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5221, 2213, 3, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5222, 2213, 4, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5223, 2213, 26, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5224, 2213, 3, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5225, 2213, 4, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5226, 2213, 26, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5227, 2214, 3, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5228, 2214, 4, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5229, 2214, 26, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5230, 2214, 3, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5231, 2214, 4, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5232, 2214, 26, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5233, 2215, 3, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5234, 2215, 4, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5235, 2215, 26, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5236, 2215, 3, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5237, 2215, 4, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5238, 2215, 26, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5239, 2217, 3, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5240, 2217, 4, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5241, 2217, 26, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5242, 2217, 3, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5243, 2217, 4, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5244, 2217, 26, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5245, 2218, 3, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5246, 2218, 4, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5247, 2218, 26, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5248, 2218, 3, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5249, 2218, 4, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5250, 2218, 26, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5251, 2219, 3, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5252, 2219, 4, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5253, 2219, 26, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5254, 2219, 3, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5255, 2219, 4, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5256, 2219, 26, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5257, 2220, 3, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5258, 2220, 4, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5259, 2220, 26, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5260, 2220, 3, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5261, 2220, 4, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5262, 2220, 26, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5263, 2221, 5, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5264, 2221, 6, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5265, 2221, 27, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5266, 2222, 5, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5267, 2222, 6, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5268, 2222, 27, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5269, 2222, 5, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5270, 2222, 6, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5271, 2222, 27, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5272, 2223, 5, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5273, 2223, 6, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5274, 2223, 27, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5275, 2223, 5, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5276, 2223, 6, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5277, 2223, 27, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5278, 2224, 5, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5279, 2224, 6, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5280, 2224, 27, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5281, 2224, 5, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5282, 2224, 6, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5283, 2224, 27, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5284, 2225, 5, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5285, 2225, 6, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5286, 2225, 27, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5287, 2225, 5, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5288, 2225, 6, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5289, 2225, 27, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4059, 2016, 5, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4060, 2016, 6, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5290, 2016, 27, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4061, 2016, 5, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4062, 2016, 6, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5291, 2016, 27, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5292, 2227, 5, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5293, 2227, 6, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5294, 2227, 27, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5295, 2227, 5, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5296, 2227, 6, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5297, 2227, 27, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5298, 2228, 5, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5299, 2228, 6, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5300, 2228, 27, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5301, 2228, 5, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5302, 2228, 6, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5303, 2228, 27, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5304, 2229, 5, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5305, 2229, 6, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5306, 2229, 27, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5307, 2229, 5, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5308, 2229, 6, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5309, 2229, 27, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5310, 2226, 5, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5311, 2226, 6, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5312, 2226, 27, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5313, 2226, 5, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5314, 2226, 6, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5315, 2226, 27, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5316, 2230, 5, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5317, 2230, 6, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5318, 2230, 27, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5319, 2230, 5, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5320, 2230, 6, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5321, 2230, 27, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5322, 2231, 5, 1, 1.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5323, 2231, 6, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5324, 2231, 27, 1, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5325, 2231, 5, 2, 1.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5326, 2231, 6, 2, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5327, 2231, 27, 2, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5328, 2232, 5, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5329, 2232, 6, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5330, 2232, 27, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5331, 2232, 5, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5332, 2232, 6, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5333, 2232, 27, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5334, 2233, 5, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5335, 2233, 6, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5336, 2233, 27, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5337, 2233, 5, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5338, 2233, 6, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5339, 2233, 27, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5340, 2234, 5, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5341, 2234, 6, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5342, 2234, 27, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5343, 2234, 5, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5344, 2234, 6, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5345, 2234, 27, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5346, 2250, 7, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5347, 2250, 8, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5348, 2250, 28, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5349, 2250, 7, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5350, 2250, 8, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5351, 2250, 28, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5352, 2235, 7, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5353, 2235, 8, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5354, 2235, 28, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5355, 2235, 7, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5356, 2235, 8, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5357, 2235, 28, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5358, 2236, 7, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5359, 2236, 8, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5360, 2236, 28, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5361, 2236, 7, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5362, 2236, 8, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5363, 2236, 28, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5364, 2237, 7, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5365, 2237, 8, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5366, 2237, 28, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5367, 2237, 7, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5368, 2237, 8, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5369, 2237, 28, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5370, 2238, 7, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5371, 2238, 8, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5372, 2238, 28, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5373, 2238, 7, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5374, 2238, 8, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5375, 2238, 28, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5376, 2239, 7, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5377, 2239, 8, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5378, 2239, 28, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5379, 2239, 7, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5380, 2239, 8, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5381, 2239, 28, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5382, 2240, 7, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5383, 2240, 8, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5384, 2240, 28, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5385, 2240, 7, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5386, 2240, 8, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5387, 2240, 28, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5388, 2241, 7, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5389, 2241, 8, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5390, 2241, 28, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5391, 2241, 7, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5392, 2241, 8, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5393, 2241, 28, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5394, 2242, 7, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5395, 2242, 8, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5396, 2242, 28, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5397, 2242, 7, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5398, 2242, 8, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5399, 2242, 28, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5400, 2243, 7, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5401, 2243, 8, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5402, 2243, 28, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5403, 2243, 7, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5404, 2243, 8, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5405, 2243, 28, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5406, 2244, 7, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5407, 2244, 8, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5408, 2244, 28, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5409, 2244, 7, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5410, 2244, 8, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5411, 2244, 28, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5412, 2245, 7, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5413, 2245, 8, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5414, 2245, 28, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5415, 2245, 7, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5416, 2245, 8, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5417, 2245, 28, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5418, 2246, 7, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5419, 2246, 8, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5420, 2246, 28, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5421, 2246, 7, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5422, 2246, 8, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5423, 2246, 28, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5424, 2247, 7, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5425, 2247, 8, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5426, 2247, 28, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5427, 2247, 7, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5428, 2247, 8, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5429, 2247, 28, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5430, 2248, 7, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5431, 2248, 8, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5432, 2248, 28, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5433, 2248, 7, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5434, 2248, 8, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5435, 2248, 28, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5436, 2249, 7, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5437, 2249, 8, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5438, 2249, 28, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5439, 2249, 7, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5440, 2249, 8, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5441, 2249, 28, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5442, 2260, 9, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5443, 2260, 10, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5444, 2260, 29, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5445, 2260, 9, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5446, 2260, 10, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5447, 2260, 29, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5448, 2251, 9, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5449, 2251, 10, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5450, 2251, 29, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5451, 2251, 9, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5452, 2251, 10, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5453, 2251, 29, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5454, 2252, 9, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5455, 2252, 10, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5456, 2252, 29, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5457, 2252, 9, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5458, 2252, 10, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5459, 2252, 29, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5460, 2253, 9, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5461, 2253, 10, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5462, 2253, 29, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5463, 2253, 9, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5464, 2253, 10, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5465, 2253, 29, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5466, 2254, 9, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5467, 2254, 10, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5468, 2254, 29, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5469, 2254, 9, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5470, 2254, 10, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5471, 2254, 29, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5472, 2256, 9, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5473, 2256, 10, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5474, 2256, 29, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5475, 2256, 9, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5476, 2256, 10, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5477, 2256, 29, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5478, 2257, 9, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5479, 2257, 10, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5480, 2257, 29, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5481, 2257, 9, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5482, 2257, 10, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5483, 2257, 29, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5484, 2258, 9, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5485, 2258, 10, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5486, 2258, 29, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5487, 2258, 9, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5488, 2258, 10, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5489, 2258, 29, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5490, 2259, 9, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5491, 2259, 10, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5492, 2259, 29, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5493, 2259, 9, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5494, 2259, 10, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5495, 2259, 29, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5496, 2261, 9, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5497, 2261, 10, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5498, 2261, 29, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5499, 2261, 9, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5500, 2261, 10, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5501, 2261, 29, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5502, 2262, 9, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5503, 2262, 10, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5504, 2262, 29, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5505, 2262, 9, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5506, 2262, 10, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5507, 2262, 29, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5508, 2263, 9, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5509, 2263, 10, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5510, 2263, 29, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5511, 2263, 9, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5512, 2263, 10, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5513, 2263, 29, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5514, 2264, 9, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5515, 2264, 10, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5516, 2264, 29, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5517, 2264, 9, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5518, 2264, 10, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5519, 2264, 29, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5520, 2265, 11, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5521, 2265, 12, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5522, 2265, 30, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5523, 2265, 11, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5524, 2265, 12, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5525, 2265, 30, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5526, 2266, 11, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5527, 2266, 12, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5528, 2266, 30, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5529, 2266, 11, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5530, 2266, 12, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5531, 2266, 30, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5532, 2267, 11, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5533, 2267, 12, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5534, 2267, 30, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5535, 2267, 11, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5536, 2267, 12, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5537, 2267, 30, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5538, 2268, 11, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5539, 2268, 12, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5540, 2268, 30, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5541, 2268, 11, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5542, 2268, 12, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5543, 2268, 30, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5544, 2269, 11, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5545, 2269, 12, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5546, 2269, 30, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5547, 2269, 11, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5548, 2269, 12, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5549, 2269, 30, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5550, 2284, 11, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5551, 2284, 12, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5552, 2284, 30, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5553, 2284, 11, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5554, 2284, 12, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5555, 2284, 30, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5556, 2270, 11, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5557, 2270, 12, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5558, 2270, 30, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5559, 2270, 11, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5560, 2270, 12, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5561, 2270, 30, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5562, 2271, 11, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5563, 2271, 12, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5564, 2271, 30, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5565, 2271, 11, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5566, 2271, 12, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5567, 2271, 30, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5568, 2272, 11, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5569, 2272, 12, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5570, 2272, 30, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5571, 2272, 11, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5572, 2272, 12, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5573, 2272, 30, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5574, 2273, 11, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5575, 2273, 12, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5576, 2273, 30, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5577, 2273, 11, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5578, 2273, 12, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5579, 2273, 30, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5580, 2274, 11, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5581, 2274, 12, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5582, 2274, 30, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5583, 2274, 11, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5584, 2274, 12, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5585, 2274, 30, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5586, 2275, 11, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5587, 2275, 12, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5588, 2275, 30, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5589, 2275, 11, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5590, 2275, 12, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5591, 2275, 30, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5592, 2276, 11, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5593, 2276, 12, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5594, 2276, 30, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5595, 2276, 11, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5596, 2276, 12, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5597, 2276, 30, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5598, 2277, 11, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5599, 2277, 12, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5600, 2277, 30, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5601, 2277, 11, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5602, 2277, 12, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5603, 2277, 30, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5604, 2278, 11, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5605, 2278, 12, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5606, 2278, 30, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5607, 2278, 11, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5608, 2278, 12, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5609, 2278, 30, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5610, 2279, 11, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5611, 2279, 12, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5612, 2279, 30, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5613, 2279, 11, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5614, 2279, 12, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5615, 2279, 30, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4005, 2002, 13, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4006, 2002, 14, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5616, 2002, 31, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4007, 2002, 13, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4008, 2002, 14, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5617, 2002, 31, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5618, 2281, 13, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5619, 2281, 14, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5620, 2281, 31, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5621, 2281, 13, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5622, 2281, 14, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5623, 2281, 31, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5624, 2282, 13, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5625, 2282, 14, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5626, 2282, 31, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5627, 2282, 13, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5628, 2282, 14, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5629, 2282, 31, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5630, 2283, 13, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5631, 2283, 14, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5632, 2283, 31, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5633, 2283, 13, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5634, 2283, 14, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5635, 2283, 31, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4029, 2008, 13, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4030, 2008, 14, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5636, 2008, 31, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4031, 2008, 13, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4032, 2008, 14, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5637, 2008, 31, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5638, 2285, 13, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5639, 2285, 14, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5640, 2285, 31, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5641, 2285, 13, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5642, 2285, 14, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5643, 2285, 31, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5644, 2286, 13, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5645, 2286, 14, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5646, 2286, 31, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5647, 2286, 13, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5648, 2286, 14, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5649, 2286, 31, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5650, 2287, 13, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5651, 2287, 14, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5652, 2287, 31, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5653, 2287, 13, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5654, 2287, 14, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5655, 2287, 31, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5656, 2288, 13, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5657, 2288, 14, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5658, 2288, 31, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5659, 2288, 13, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5660, 2288, 14, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5661, 2288, 31, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5662, 2289, 13, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5663, 2289, 14, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5664, 2289, 31, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5665, 2289, 13, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5666, 2289, 14, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5667, 2289, 31, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5668, 2290, 13, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5669, 2290, 14, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5670, 2290, 31, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5671, 2290, 13, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5672, 2290, 14, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5673, 2290, 31, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5674, 2291, 13, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5675, 2291, 14, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5676, 2291, 31, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5677, 2291, 13, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5678, 2291, 14, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5679, 2291, 31, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5680, 2292, 13, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5681, 2292, 14, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5682, 2292, 31, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5683, 2292, 13, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5684, 2292, 14, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5685, 2292, 31, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5686, 2293, 13, 1, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5687, 2293, 14, 1, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5688, 2293, 31, 1, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5689, 2293, 13, 2, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5690, 2293, 14, 2, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5691, 2293, 31, 2, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4013, 2004, 15, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4014, 2004, 16, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5692, 2004, 32, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4015, 2004, 15, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4016, 2004, 16, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5693, 2004, 32, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4055, 2015, 15, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4056, 2015, 16, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5694, 2015, 32, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4057, 2015, 15, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4058, 2015, 16, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5695, 2015, 32, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5696, 2295, 15, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5697, 2295, 16, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5698, 2295, 32, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5699, 2295, 15, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5700, 2295, 16, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5701, 2295, 32, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5702, 2296, 15, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5703, 2296, 16, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5704, 2296, 32, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5705, 2296, 15, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5706, 2296, 16, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5707, 2296, 32, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5708, 2297, 15, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5709, 2297, 16, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5710, 2297, 32, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5711, 2297, 15, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5712, 2297, 16, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5713, 2297, 32, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5714, 2298, 15, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5715, 2298, 16, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5716, 2298, 32, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5717, 2298, 15, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5718, 2298, 16, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5719, 2298, 32, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5720, 2299, 15, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5721, 2299, 16, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5722, 2299, 32, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5723, 2299, 15, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5724, 2299, 16, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5725, 2299, 32, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5726, 2300, 15, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5727, 2300, 16, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5728, 2300, 32, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5729, 2300, 15, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5730, 2300, 16, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5731, 2300, 32, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5732, 2301, 15, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5733, 2301, 16, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5734, 2301, 32, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5735, 2301, 15, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5736, 2301, 16, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5737, 2301, 32, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5738, 2294, 15, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5739, 2294, 16, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5740, 2294, 32, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5741, 2294, 15, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5742, 2294, 16, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5743, 2294, 32, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5744, 2302, 15, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5745, 2302, 16, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5746, 2302, 32, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5747, 2302, 15, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5748, 2302, 16, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5749, 2302, 32, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5750, 2303, 15, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5751, 2303, 16, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5752, 2303, 32, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5753, 2303, 15, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5754, 2303, 16, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5755, 2303, 32, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5756, 2304, 15, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5757, 2304, 16, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5758, 2304, 32, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5759, 2304, 15, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5760, 2304, 16, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5761, 2304, 32, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5762, 2305, 15, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5763, 2305, 16, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5764, 2305, 32, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5765, 2305, 15, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5766, 2305, 16, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5767, 2305, 32, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5768, 2306, 17, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5769, 2306, 18, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5770, 2306, 33, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5771, 2306, 17, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5772, 2306, 18, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5773, 2306, 33, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5774, 2307, 17, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5775, 2307, 18, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5776, 2307, 33, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5777, 2307, 17, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5778, 2307, 18, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5779, 2307, 33, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5780, 2308, 17, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5781, 2308, 18, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5782, 2308, 33, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5783, 2308, 17, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5784, 2308, 18, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5785, 2308, 33, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5786, 2309, 17, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5787, 2309, 18, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5788, 2309, 33, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5789, 2309, 17, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5790, 2309, 18, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5791, 2309, 33, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5792, 2310, 17, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5793, 2310, 18, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5794, 2310, 33, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5795, 2310, 17, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5796, 2310, 18, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5797, 2310, 33, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4021, 2006, 17, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4022, 2006, 18, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5798, 2006, 33, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4023, 2006, 17, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4024, 2006, 18, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5799, 2006, 33, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4053, 2014, 17, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4054, 2014, 18, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5800, 2014, 33, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5801, 2311, 17, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5802, 2311, 18, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5803, 2311, 33, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5804, 2311, 17, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5805, 2311, 18, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5806, 2311, 33, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5807, 2312, 17, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5808, 2312, 18, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5809, 2312, 33, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5810, 2312, 17, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5811, 2312, 18, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5812, 2312, 33, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5813, 2313, 17, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5814, 2313, 18, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5815, 2313, 33, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5816, 2313, 17, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5817, 2313, 18, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5818, 2313, 33, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4037, 2010, 17, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4038, 2010, 18, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5819, 2010, 33, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4039, 2010, 17, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4040, 2010, 18, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5820, 2010, 33, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5821, 2314, 17, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5822, 2314, 18, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5823, 2314, 33, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5824, 2315, 17, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5825, 2315, 18, 1, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5826, 2315, 33, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5827, 2315, 17, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5828, 2315, 18, 2, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5829, 2315, 33, 2, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5830, 2316, 17, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5831, 2316, 18, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5832, 2316, 33, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5833, 2316, 17, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5834, 2316, 18, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5835, 2316, 33, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5836, 2317, 17, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5837, 2317, 18, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5838, 2317, 33, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5839, 2317, 17, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5840, 2317, 18, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5841, 2317, 33, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5842, 2318, 19, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5843, 2318, 20, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5844, 2318, 34, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5845, 2318, 19, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5846, 2318, 20, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5847, 2318, 34, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5848, 2319, 19, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5849, 2319, 20, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5850, 2319, 34, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5851, 2319, 19, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5852, 2319, 20, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5853, 2319, 34, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5854, 2320, 19, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5855, 2320, 20, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5856, 2320, 34, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5857, 2320, 19, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5858, 2320, 20, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5859, 2320, 34, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5860, 2321, 19, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5861, 2321, 20, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5862, 2321, 34, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5863, 2321, 19, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5864, 2321, 20, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5865, 2321, 34, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5866, 2322, 19, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5867, 2322, 20, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5868, 2322, 34, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5869, 2322, 19, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5870, 2322, 20, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5871, 2322, 34, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5872, 2323, 19, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5873, 2323, 20, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5874, 2323, 34, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5875, 2323, 19, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5876, 2323, 20, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5877, 2323, 34, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5878, 2324, 19, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5879, 2324, 20, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5880, 2324, 34, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5881, 2324, 19, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5882, 2324, 20, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5883, 2324, 34, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5884, 2325, 19, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5885, 2325, 20, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5886, 2325, 34, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5887, 2325, 19, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5888, 2325, 20, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5889, 2325, 34, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5890, 2326, 19, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5891, 2326, 20, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5892, 2326, 34, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5893, 2326, 19, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5894, 2326, 20, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5895, 2326, 34, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5896, 2327, 19, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5897, 2327, 20, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5898, 2327, 34, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5899, 2327, 19, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5900, 2327, 20, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5901, 2327, 34, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4045, 2012, 19, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4046, 2012, 20, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5902, 2012, 34, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4047, 2012, 19, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4048, 2012, 20, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5903, 2012, 34, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5904, 2343, 19, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5905, 2343, 20, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5906, 2343, 34, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5907, 2343, 19, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5908, 2343, 20, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5909, 2343, 34, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5910, 2328, 19, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5911, 2328, 20, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5912, 2328, 34, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5913, 2328, 19, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5914, 2328, 20, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5915, 2328, 34, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5916, 2329, 19, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5917, 2329, 20, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5918, 2329, 34, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5919, 2329, 19, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5920, 2329, 20, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5921, 2329, 34, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5922, 2330, 19, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5923, 2330, 20, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5924, 2330, 34, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5925, 2330, 19, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5926, 2330, 20, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5927, 2330, 34, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5928, 2331, 19, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5929, 2331, 20, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5930, 2331, 34, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5931, 2331, 19, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5932, 2331, 20, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5933, 2331, 34, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5934, 2332, 21, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5935, 2332, 22, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5936, 2332, 35, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5937, 2332, 21, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5938, 2332, 22, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5939, 2332, 35, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5940, 2333, 21, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5941, 2333, 22, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5942, 2333, 35, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5943, 2333, 21, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5944, 2333, 22, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5945, 2333, 35, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5946, 2334, 21, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5947, 2334, 22, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5948, 2334, 35, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5949, 2334, 21, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5950, 2334, 22, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5951, 2334, 35, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5952, 2335, 21, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5953, 2335, 22, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5954, 2335, 35, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5955, 2335, 21, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5956, 2335, 22, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5957, 2335, 35, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5958, 2336, 21, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5959, 2336, 22, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5960, 2336, 35, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5961, 2336, 21, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5962, 2336, 22, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5963, 2336, 35, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5964, 2337, 21, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5965, 2337, 22, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5966, 2337, 35, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5967, 2337, 21, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5968, 2337, 22, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5969, 2337, 35, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5970, 2338, 21, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5971, 2338, 22, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5972, 2338, 35, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5973, 2338, 21, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5974, 2338, 22, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5975, 2338, 35, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5976, 2339, 21, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5977, 2339, 22, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5978, 2339, 35, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5979, 2339, 21, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5980, 2339, 22, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5981, 2339, 35, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5982, 2340, 21, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5983, 2340, 22, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5984, 2340, 35, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5985, 2340, 21, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5986, 2340, 22, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5987, 2340, 35, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5988, 2341, 21, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5989, 2341, 22, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5990, 2341, 35, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5991, 2341, 21, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5992, 2341, 22, 2, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5993, 2341, 35, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4063, 2017, 21, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4064, 2017, 22, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5994, 2017, 35, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4065, 2017, 21, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (4066, 2017, 22, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5995, 2017, 35, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5996, 2342, 21, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5997, 2342, 22, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5998, 2342, 35, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (5999, 2342, 21, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6000, 2342, 22, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6001, 2342, 35, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6002, 2344, 21, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6003, 2344, 22, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6004, 2344, 35, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6005, 2344, 21, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6006, 2344, 22, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6007, 2344, 35, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6008, 2345, 21, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6009, 2345, 22, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6010, 2345, 35, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6011, 2345, 21, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6012, 2345, 22, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6013, 2345, 35, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6014, 2351, 23, 1, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6015, 2351, 24, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6016, 2351, 36, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6017, 2351, 23, 2, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6018, 2351, 24, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6019, 2351, 36, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6020, 2346, 23, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6021, 2346, 24, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6022, 2346, 36, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6023, 2346, 23, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6024, 2346, 24, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6025, 2346, 36, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6026, 2347, 23, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6027, 2347, 24, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6028, 2347, 36, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6029, 2347, 23, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6030, 2347, 24, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6031, 2347, 36, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6032, 2348, 23, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6033, 2348, 24, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6034, 2348, 36, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6035, 2348, 23, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6036, 2348, 24, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6037, 2348, 36, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6038, 2349, 23, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6039, 2349, 24, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6040, 2349, 36, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6041, 2349, 23, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6042, 2349, 24, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6043, 2349, 36, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6044, 2350, 23, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6045, 2350, 24, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6046, 2350, 36, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6047, 2350, 23, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6048, 2350, 24, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6049, 2350, 36, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6050, 2352, 23, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6051, 2352, 24, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6052, 2352, 36, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6053, 2352, 23, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6054, 2352, 24, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6055, 2352, 36, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6056, 2353, 23, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6057, 2353, 24, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6058, 2353, 36, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6059, 2353, 23, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6060, 2353, 24, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6061, 2353, 36, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6062, 2354, 23, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6063, 2354, 24, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6064, 2354, 36, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6065, 2354, 23, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6066, 2354, 24, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6067, 2354, 36, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6068, 2355, 23, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6069, 2355, 24, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6070, 2355, 36, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6071, 2355, 23, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6072, 2355, 24, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6073, 2355, 36, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6074, 2357, 23, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6075, 2357, 24, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6076, 2357, 36, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6077, 2357, 23, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6078, 2357, 24, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6079, 2357, 36, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6080, 2358, 23, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6081, 2358, 24, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6082, 2358, 36, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6083, 2358, 23, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6084, 2358, 24, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6085, 2358, 36, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6086, 2359, 23, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6087, 2359, 24, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6088, 2359, 36, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6089, 2359, 23, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6090, 2359, 24, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6091, 2359, 36, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6092, 2360, 23, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6093, 2360, 24, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6094, 2360, 36, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6095, 2360, 23, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6096, 2360, 24, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (6097, 2360, 36, 2, 5.5);

/* ============================================================
   INSERTS - DIAGNOSTICO_ESTUDIANTE
   ============================================================ */

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5034, 2018, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5035, 2018, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5036, 2019, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5037, 2019, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5038, 2020, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5039, 2020, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5040, 2021, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5041, 2021, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5042, 2022, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5043, 2022, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5044, 2023, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5045, 2023, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5046, 2024, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5047, 2024, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5048, 2025, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5049, 2025, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5050, 2026, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5051, 2026, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5052, 2027, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5053, 2027, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5054, 2028, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5055, 2028, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5056, 2029, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5057, 2029, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5058, 2030, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5059, 2030, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5060, 2031, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5061, 2031, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5062, 2032, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5063, 2032, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5064, 2033, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5065, 2033, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5066, 2034, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5067, 2034, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5068, 2035, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5069, 2035, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5070, 2036, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5071, 2036, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5072, 2037, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5073, 2037, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5074, 2039, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5075, 2039, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5076, 2040, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5077, 2040, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5078, 2041, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5079, 2041, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5080, 2042, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5081, 2042, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5082, 2043, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5083, 2043, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5084, 2044, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5085, 2044, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5086, 2045, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5087, 2045, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5088, 2046, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5089, 2046, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5090, 2047, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5091, 2047, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5092, 2048, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5093, 2048, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5094, 2049, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5095, 2049, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5096, 2050, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5097, 2050, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5098, 2051, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5099, 2051, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5100, 2052, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5101, 2052, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5102, 2053, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5103, 2053, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5104, 2054, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5105, 2054, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5106, 2055, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5107, 2055, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5108, 2056, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5109, 2056, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5110, 2057, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5111, 2057, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5112, 2058, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5113, 2058, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5114, 2059, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5115, 2059, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5116, 2060, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5117, 2060, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5118, 2061, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5119, 2061, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5120, 2062, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5121, 2062, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5122, 2063, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5123, 2063, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5124, 2064, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5125, 2064, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5126, 2065, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5127, 2065, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5128, 2066, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5129, 2066, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5130, 2067, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5131, 2067, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5132, 2068, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5133, 2068, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5134, 2069, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5135, 2069, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5136, 2070, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5137, 2070, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5138, 2071, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5139, 2071, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5140, 2072, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5141, 2072, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5142, 2073, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5143, 2073, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5144, 2074, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5145, 2074, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5146, 2075, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5147, 2075, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5148, 2076, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5149, 2076, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5150, 2077, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5151, 2077, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5152, 2079, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5153, 2079, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5154, 2080, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5155, 2080, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5156, 2081, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5157, 2081, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5158, 2082, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5159, 2082, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5160, 2083, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5161, 2083, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5162, 2084, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5163, 2084, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5164, 2085, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5165, 2085, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5166, 2086, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5167, 2086, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5168, 2087, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5169, 2087, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5170, 2088, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5171, 2088, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5172, 2089, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5173, 2089, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5174, 2090, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5175, 2090, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5176, 2091, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5177, 2091, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5178, 2092, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5179, 2092, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5001, 2001, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5002, 2001, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5180, 2093, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5181, 2093, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5182, 2094, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5183, 2094, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5184, 2095, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5185, 2095, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5186, 2096, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5187, 2096, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5188, 2097, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5189, 2097, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5190, 2098, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5191, 2098, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5192, 2099, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5193, 2099, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5194, 2100, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5195, 2100, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5196, 2101, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5197, 2101, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5198, 2102, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5199, 2102, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5200, 2103, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5201, 2103, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5202, 2104, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5203, 2104, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5204, 2105, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5205, 2105, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5206, 2106, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5207, 2106, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5005, 2003, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5006, 2003, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5208, 2108, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5209, 2108, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5210, 2109, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5211, 2109, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5212, 2110, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5213, 2110, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5013, 2007, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5014, 2007, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5214, 2111, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5215, 2111, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5216, 2112, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5217, 2112, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5218, 2113, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5219, 2113, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5220, 2114, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5221, 2114, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5222, 2115, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5223, 2115, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5224, 2116, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5225, 2116, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5226, 2117, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5227, 2117, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5228, 2118, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5229, 2118, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5230, 2119, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5231, 2119, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5017, 2009, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5018, 2009, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5232, 2120, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5233, 2120, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5234, 2121, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5235, 2121, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5236, 2122, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5237, 2122, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5238, 2123, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5239, 2123, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5240, 2124, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5241, 2124, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5009, 2005, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5010, 2005, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5242, 2125, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5243, 2125, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5244, 2126, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5245, 2126, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5246, 2127, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5247, 2127, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5248, 2128, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5249, 2128, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5250, 2129, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5251, 2129, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5252, 2130, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5253, 2130, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5254, 2131, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5255, 2131, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5256, 2132, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5257, 2132, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5258, 2133, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5259, 2133, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5260, 2134, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5261, 2134, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5262, 2135, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5263, 2135, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5264, 2136, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5265, 2136, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5266, 2137, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5267, 2137, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5268, 2139, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5269, 2139, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5270, 2140, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5271, 2140, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5272, 2141, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5273, 2141, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5274, 2142, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5275, 2142, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5021, 2011, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5022, 2011, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5276, 2143, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5277, 2143, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5278, 2144, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5279, 2144, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5280, 2145, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5281, 2145, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5282, 2146, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5283, 2146, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5284, 2147, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5285, 2147, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5286, 2148, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5287, 2148, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5288, 2149, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5289, 2149, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5290, 2150, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5291, 2150, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5292, 2151, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5293, 2151, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5294, 2152, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5295, 2152, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5296, 2153, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5297, 2153, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5298, 2154, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5299, 2154, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5300, 2155, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5301, 2155, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5302, 2156, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5303, 2156, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5304, 2158, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5305, 2158, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5306, 2159, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5307, 2159, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5308, 2160, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5309, 2160, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5310, 2161, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5311, 2161, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5312, 2162, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5313, 2162, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5314, 2163, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5315, 2163, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5316, 2164, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5317, 2164, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5318, 2165, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5319, 2165, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5320, 2166, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5321, 2166, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5322, 2167, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5323, 2167, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5324, 2168, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5325, 2168, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5326, 2169, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5327, 2169, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5328, 2170, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5329, 2170, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5330, 2171, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5331, 2171, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5332, 2172, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5333, 2172, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5334, 2173, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5335, 2173, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5336, 2174, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5337, 2174, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5338, 2175, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5339, 2175, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5340, 2176, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5341, 2176, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5342, 2177, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5343, 2177, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5344, 2178, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5345, 2178, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5346, 2179, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5347, 2179, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5348, 2180, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5349, 2180, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5350, 2181, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5351, 2181, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5352, 2182, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5353, 2182, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5354, 2183, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5355, 2183, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5356, 2184, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5357, 2184, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5358, 2185, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5359, 2185, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5360, 2186, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5361, 2186, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5025, 2013, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5026, 2013, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5362, 2187, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5363, 2187, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5364, 2188, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5365, 2188, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5366, 2189, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5367, 2189, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5368, 2190, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5369, 2190, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5370, 2191, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5371, 2191, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5372, 2192, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5373, 2192, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5374, 2193, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5375, 2193, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5376, 2194, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5377, 2194, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5378, 2195, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5379, 2195, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5380, 2196, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5381, 2196, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5382, 2197, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5383, 2197, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5384, 2198, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5385, 2198, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5386, 2199, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5387, 2199, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5388, 2200, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5389, 2200, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5390, 2201, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5391, 2201, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5392, 2202, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5393, 2202, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5394, 2203, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5395, 2203, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5396, 2204, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5397, 2204, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5398, 2205, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5399, 2205, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5400, 2207, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5401, 2207, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5402, 2208, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5403, 2208, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5404, 2209, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5405, 2209, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5406, 2210, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5407, 2210, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5408, 2206, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5409, 2206, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5410, 2211, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5411, 2211, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5412, 2212, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5413, 2212, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5414, 2213, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5415, 2213, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5416, 2214, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5417, 2214, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5418, 2215, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5419, 2215, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5420, 2217, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5421, 2217, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5422, 2218, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5423, 2218, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5424, 2219, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5425, 2219, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5426, 2220, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5427, 2220, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5428, 2221, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5429, 2222, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5430, 2222, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5431, 2223, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5432, 2223, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5433, 2224, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5434, 2224, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5435, 2225, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5436, 2225, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5030, 2016, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5031, 2016, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5437, 2227, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5438, 2227, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5439, 2228, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5440, 2228, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5441, 2229, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5442, 2229, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5443, 2226, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5444, 2226, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5445, 2230, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5446, 2230, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5447, 2231, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5448, 2231, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5449, 2232, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5450, 2232, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5451, 2233, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5452, 2233, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5453, 2234, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5454, 2234, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5455, 2250, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5456, 2250, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5457, 2235, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5458, 2235, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5459, 2236, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5460, 2236, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5461, 2237, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5462, 2237, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5463, 2238, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5464, 2238, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5465, 2239, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5466, 2239, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5467, 2240, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5468, 2240, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5469, 2241, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5470, 2241, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5471, 2242, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5472, 2242, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5473, 2243, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5474, 2243, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5475, 2244, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5476, 2244, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5477, 2245, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5478, 2245, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5479, 2246, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5480, 2246, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5481, 2247, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5482, 2247, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5483, 2248, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5484, 2248, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5485, 2249, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5486, 2249, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5487, 2260, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5488, 2260, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5489, 2251, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5490, 2251, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5491, 2252, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5492, 2252, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5493, 2253, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5494, 2253, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5495, 2254, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5496, 2254, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5497, 2256, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5498, 2256, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5499, 2257, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5500, 2257, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5501, 2258, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5502, 2258, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5503, 2259, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5504, 2259, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5505, 2261, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5506, 2261, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5507, 2262, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5508, 2262, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5509, 2263, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5510, 2263, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5511, 2264, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5512, 2264, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5513, 2265, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5514, 2265, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5515, 2266, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5516, 2266, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5517, 2267, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5518, 2267, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5519, 2268, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5520, 2268, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5521, 2269, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5522, 2269, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5523, 2284, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5524, 2284, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5525, 2270, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5526, 2270, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5527, 2271, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5528, 2271, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5529, 2272, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5530, 2272, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5531, 2273, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5532, 2273, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5533, 2274, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5534, 2274, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5535, 2275, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5536, 2275, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5537, 2276, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5538, 2276, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5539, 2277, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5540, 2277, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5541, 2278, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5542, 2278, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5543, 2279, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5544, 2279, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5003, 2002, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5004, 2002, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5545, 2281, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5546, 2281, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5547, 2282, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5548, 2282, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5549, 2283, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5550, 2283, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5015, 2008, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5016, 2008, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5551, 2285, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5552, 2285, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5553, 2286, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5554, 2286, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5555, 2287, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5556, 2287, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5557, 2288, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5558, 2288, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5559, 2289, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5560, 2289, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5561, 2290, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5562, 2290, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5563, 2291, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5564, 2291, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5565, 2292, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5566, 2292, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5567, 2293, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5568, 2293, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5007, 2004, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5008, 2004, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5028, 2015, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5029, 2015, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5569, 2295, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5570, 2295, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5571, 2296, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5572, 2296, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5573, 2297, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5574, 2297, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5575, 2298, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5576, 2298, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5577, 2299, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5578, 2299, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5579, 2300, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5580, 2300, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5581, 2301, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5582, 2301, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5583, 2294, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5584, 2294, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5585, 2302, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5586, 2302, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5587, 2303, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5588, 2303, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5589, 2304, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5590, 2304, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5591, 2305, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5592, 2305, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5593, 2306, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5594, 2306, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5595, 2307, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5596, 2307, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5597, 2308, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5598, 2308, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5599, 2309, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5600, 2309, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5601, 2310, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5602, 2310, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5011, 2006, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5012, 2006, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5027, 2014, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5603, 2311, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5604, 2311, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5605, 2312, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5606, 2312, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5607, 2313, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5608, 2313, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5019, 2010, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5020, 2010, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5609, 2314, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5610, 2315, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5611, 2315, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5612, 2316, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5613, 2316, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5614, 2317, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5615, 2317, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5616, 2318, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5617, 2318, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5618, 2319, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5619, 2319, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5620, 2320, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5621, 2320, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5622, 2321, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5623, 2321, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5624, 2322, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5625, 2322, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5626, 2323, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5627, 2323, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5628, 2324, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5629, 2324, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5630, 2325, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5631, 2325, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5632, 2326, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5633, 2326, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5634, 2327, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5635, 2327, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5023, 2012, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5024, 2012, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5636, 2343, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5637, 2343, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5638, 2328, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5639, 2328, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5640, 2329, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5641, 2329, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5642, 2330, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5643, 2330, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5644, 2331, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5645, 2331, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5646, 2332, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5647, 2332, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5648, 2333, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5649, 2333, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5650, 2334, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5651, 2334, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5652, 2335, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5653, 2335, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5654, 2336, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5655, 2336, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5656, 2337, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5657, 2337, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5658, 2338, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5659, 2338, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5660, 2339, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5661, 2339, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5662, 2340, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5663, 2340, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5664, 2341, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5665, 2341, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5032, 2017, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5033, 2017, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5666, 2342, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5667, 2342, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5668, 2344, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5669, 2344, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5670, 2345, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5671, 2345, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5672, 2351, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5673, 2351, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5674, 2346, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5675, 2346, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5676, 2347, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5677, 2347, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5678, 2348, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5679, 2348, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5680, 2349, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5681, 2349, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5682, 2350, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5683, 2350, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5684, 2352, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5685, 2352, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5686, 2353, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5687, 2353, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5688, 2354, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5689, 2354, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5690, 2355, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5691, 2355, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5692, 2357, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5693, 2357, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5694, 2358, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5695, 2358, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5696, 2359, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5697, 2359, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5698, 2360, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (5699, 2360, 2, 'MEDIO', 'ALTO', 'ALTO');


/* ============================================================
   INSERTS - APOYO_EDUCATIVO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6001, 11, 'TUTORIA', 'Tutoria Matematica 6 Basico', 'Tutoria academica para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6002, 11, 'MATERIAL_EDUCATIVO', 'Material Matematica 6 Basico', 'Material complementario para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6003, 12, 'TUTORIA', 'Tutoria Lenguaje 6 Basico', 'Tutoria academica para Lenguaje de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6004, 12, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 6 Basico', 'Material complementario para Lenguaje de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6005, 13, 'TUTORIA', 'Tutoria Matematica 7 Basico', 'Tutoria academica para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6006, 13, 'MATERIAL_EDUCATIVO', 'Material Matematica 7 Basico', 'Material complementario para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6007, 14, 'TUTORIA', 'Tutoria Lenguaje 7 Basico', 'Tutoria academica para Lenguaje de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6008, 14, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 7 Basico', 'Material complementario para Lenguaje de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6009, 15, 'TUTORIA', 'Tutoria Matematica 8 Basico', 'Tutoria academica para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6010, 15, 'MATERIAL_EDUCATIVO', 'Material Matematica 8 Basico', 'Material complementario para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6011, 16, 'TUTORIA', 'Tutoria Lenguaje 8 Basico', 'Tutoria academica para Lenguaje de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6012, 16, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 8 Basico', 'Material complementario para Lenguaje de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6013, 17, 'TUTORIA', 'Tutoria Matematica 1 Medio', 'Tutoria academica para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6014, 17, 'MATERIAL_EDUCATIVO', 'Material Matematica 1 Medio', 'Material complementario para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6015, 18, 'TUTORIA', 'Tutoria Lenguaje 1 Medio', 'Tutoria academica para Lenguaje de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6016, 18, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 1 Medio', 'Material complementario para Lenguaje de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6017, 19, 'TUTORIA', 'Tutoria Matematica 2 Medio', 'Tutoria academica para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6018, 19, 'MATERIAL_EDUCATIVO', 'Material Matematica 2 Medio', 'Material complementario para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6019, 20, 'TUTORIA', 'Tutoria Lenguaje 2 Medio', 'Tutoria academica para Lenguaje de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6020, 20, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 2 Medio', 'Material complementario para Lenguaje de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6021, NULL, 'MENTORIA', 'Programa de Mentoria', 'Acompanamiento y orientacion para estudiantes con bajo apoyo en el hogar');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6022, NULL, 'APOYO_TECNOLOGICO', 'Apoyo Tecnologico Temporal', 'Prestamo temporal de dispositivo y/o acceso a conectividad segun la necesidad del estudiante');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6023, 1, 'TUTORIA', 'Tutoria Matematica 1 Basico', 'Tutoria academica para Matematica de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6024, 1, 'MATERIAL_EDUCATIVO', 'Material Matematica 1 Basico', 'Material complementario para Matematica de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6025, 2, 'TUTORIA', 'Tutoria Lenguaje 1 Basico', 'Tutoria academica para Lenguaje de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6026, 2, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 1 Basico', 'Material complementario para Lenguaje de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6027, 3, 'TUTORIA', 'Tutoria Matematica 2 Basico', 'Tutoria academica para Matematica de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6028, 3, 'MATERIAL_EDUCATIVO', 'Material Matematica 2 Basico', 'Material complementario para Matematica de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6029, 4, 'TUTORIA', 'Tutoria Lenguaje 2 Basico', 'Tutoria academica para Lenguaje de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6030, 4, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 2 Basico', 'Material complementario para Lenguaje de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6031, 5, 'TUTORIA', 'Tutoria Matematica 3 Basico', 'Tutoria academica para Matematica de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6032, 5, 'MATERIAL_EDUCATIVO', 'Material Matematica 3 Basico', 'Material complementario para Matematica de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6033, 6, 'TUTORIA', 'Tutoria Lenguaje 3 Basico', 'Tutoria academica para Lenguaje de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6034, 6, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 3 Basico', 'Material complementario para Lenguaje de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6035, 7, 'TUTORIA', 'Tutoria Matematica 4 Basico', 'Tutoria academica para Matematica de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6036, 7, 'MATERIAL_EDUCATIVO', 'Material Matematica 4 Basico', 'Material complementario para Matematica de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6037, 8, 'TUTORIA', 'Tutoria Lenguaje 4 Basico', 'Tutoria academica para Lenguaje de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6038, 8, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 4 Basico', 'Material complementario para Lenguaje de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6039, 9, 'TUTORIA', 'Tutoria Matematica 5 Basico', 'Tutoria academica para Matematica de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6040, 9, 'MATERIAL_EDUCATIVO', 'Material Matematica 5 Basico', 'Material complementario para Matematica de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6041, 10, 'TUTORIA', 'Tutoria Lenguaje 5 Basico', 'Tutoria academica para Lenguaje de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6042, 10, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 5 Basico', 'Material complementario para Lenguaje de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6043, 21, 'TUTORIA', 'Tutoria Matematica 3 Medio', 'Tutoria academica para Matematica de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6044, 21, 'MATERIAL_EDUCATIVO', 'Material Matematica 3 Medio', 'Material complementario para Matematica de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6045, 22, 'TUTORIA', 'Tutoria Lenguaje 3 Medio', 'Tutoria academica para Lenguaje de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6046, 22, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 3 Medio', 'Material complementario para Lenguaje de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6047, 23, 'TUTORIA', 'Tutoria Matematica 4 Medio', 'Tutoria academica para Matematica de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6048, 23, 'MATERIAL_EDUCATIVO', 'Material Matematica 4 Medio', 'Material complementario para Matematica de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6049, 24, 'TUTORIA', 'Tutoria Lenguaje 4 Medio', 'Tutoria academica para Lenguaje de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6050, 24, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 4 Medio', 'Material complementario para Lenguaje de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6051, 25, 'TUTORIA', 'Tutoria Historia 1 Basico', 'Tutoria academica para Historia de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6052, 25, 'MATERIAL_EDUCATIVO', 'Material Historia 1 Basico', 'Material complementario para Historia de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6053, 26, 'TUTORIA', 'Tutoria Historia 2 Basico', 'Tutoria academica para Historia de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6054, 26, 'MATERIAL_EDUCATIVO', 'Material Historia 2 Basico', 'Material complementario para Historia de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6055, 27, 'TUTORIA', 'Tutoria Historia 3 Basico', 'Tutoria academica para Historia de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6056, 27, 'MATERIAL_EDUCATIVO', 'Material Historia 3 Basico', 'Material complementario para Historia de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6057, 28, 'TUTORIA', 'Tutoria Historia 4 Basico', 'Tutoria academica para Historia de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6058, 28, 'MATERIAL_EDUCATIVO', 'Material Historia 4 Basico', 'Material complementario para Historia de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6059, 29, 'TUTORIA', 'Tutoria Historia 5 Basico', 'Tutoria academica para Historia de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6060, 29, 'MATERIAL_EDUCATIVO', 'Material Historia 5 Basico', 'Material complementario para Historia de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6061, 30, 'TUTORIA', 'Tutoria Historia 6 Basico', 'Tutoria academica para Historia de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6062, 30, 'MATERIAL_EDUCATIVO', 'Material Historia 6 Basico', 'Material complementario para Historia de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6063, 31, 'TUTORIA', 'Tutoria Historia 7 Basico', 'Tutoria academica para Historia de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6064, 31, 'MATERIAL_EDUCATIVO', 'Material Historia 7 Basico', 'Material complementario para Historia de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6065, 32, 'TUTORIA', 'Tutoria Historia 8 Basico', 'Tutoria academica para Historia de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6066, 32, 'MATERIAL_EDUCATIVO', 'Material Historia 8 Basico', 'Material complementario para Historia de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6067, 33, 'TUTORIA', 'Tutoria Historia 1 Medio', 'Tutoria academica para Historia de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6068, 33, 'MATERIAL_EDUCATIVO', 'Material Historia 1 Medio', 'Material complementario para Historia de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6069, 34, 'TUTORIA', 'Tutoria Historia 2 Medio', 'Tutoria academica para Historia de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6070, 34, 'MATERIAL_EDUCATIVO', 'Material Historia 2 Medio', 'Material complementario para Historia de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6071, 35, 'TUTORIA', 'Tutoria Historia 3 Medio', 'Tutoria academica para Historia de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6072, 35, 'MATERIAL_EDUCATIVO', 'Material Historia 3 Medio', 'Material complementario para Historia de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6073, 36, 'TUTORIA', 'Tutoria Historia 4 Medio', 'Tutoria academica para Historia de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (6074, 36, 'MATERIAL_EDUCATIVO', 'Material Historia 4 Medio', 'Material complementario para Historia de 4 Medio');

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
