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
VALUES (10001, 'Ayodele', 'Adeniran', DATE '2007-01-05', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10002, 'Farai', 'Chigova', DATE '2007-01-29', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10003, 'Themba', 'Mthethwa', DATE '2007-02-20', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10004, 'Rehema', 'Mwakipesile', DATE '2007-03-16', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10005, 'Temitope', 'Balogun', DATE '2007-04-09', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10006, 'Emeka', 'Umeh', DATE '2007-05-03', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10007, 'Zodwa', 'Mhlongo', DATE '2007-05-27', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10008, 'Fatima', 'Traore', DATE '2007-06-19', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10009, 'Nolwazi', 'Zulu', DATE '2007-07-14', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10010, 'Bukola', 'Akinola', DATE '2007-08-07', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10011, 'Modupe', 'Salami', DATE '2007-08-31', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10012, 'Kalkidan', 'Hagos', DATE '2007-09-24', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10013, 'Nnamdi', 'Madu', DATE '2007-10-18', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10014, 'Yonatan', 'Wolde', DATE '2007-11-11', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10015, 'Ato', 'Quartey', DATE '2007-12-05', 'EGRESADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10016, 'Abebe', 'Desta', DATE '2008-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10017, 'Adjoa', 'Nyarko', DATE '2008-01-29', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10018, 'Saba', 'Tesfaye', DATE '2008-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10019, 'Yaa', 'Opoku', DATE '2008-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10020, 'Munashe', 'Mangwende', DATE '2008-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10021, 'Binta', 'Diarra', DATE '2008-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10022, 'Hamisi', 'Kimaro', DATE '2008-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10023, 'Henok', 'Tekle', DATE '2008-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10024, 'Kelechi', 'Udeh', DATE '2008-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10025, 'Onyeka', 'Nwankwo', DATE '2008-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10026, 'Zuberi', 'Mrema', DATE '2008-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10027, 'Ngozi', 'Chukwu', DATE '2008-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10028, 'Hamisi', 'Bakari', DATE '2008-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10029, 'Salim', 'Mussa', DATE '2008-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10030, 'Esi', 'Danso', DATE '2008-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10031, 'Zuberi', 'Suleiman', DATE '2009-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10032, 'Uche', 'Ekwueme', DATE '2009-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10033, 'Asha', 'Mhando', DATE '2009-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10034, 'Thandiwe', 'Tshabalala', DATE '2009-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10035, 'Ibrahim', 'Sesay', DATE '2009-04-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10036, 'Ibrahima', 'Diallo', DATE '2009-04-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10037, 'Akosua', 'Acheampong', DATE '2009-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10038, 'Subira', 'Suleiman', DATE '2009-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10039, 'Asha', 'Rashidi', DATE '2009-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10040, 'Aminata', 'Fall', DATE '2009-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10041, 'Dawit', 'Haile', DATE '2009-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10042, 'Rahel', 'Ayele', DATE '2009-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10043, 'Nnamdi', 'Okonkwo', DATE '2009-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10044, 'Sekou', 'Traore', DATE '2009-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10045, 'Amani', 'Mrema', DATE '2009-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10046, 'Femi', 'Ajayi', DATE '2010-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10047, 'Funmilayo', 'Falade', DATE '2010-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10048, 'Chinonso', 'Onoh', DATE '2010-02-08', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10049, 'Subira', 'Hamisi', DATE '2010-03-04', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10050, 'Henok', 'Mekonnen', DATE '2010-03-28', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10051, 'Neema', 'Mwakyembe', DATE '2010-04-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10052, 'Eden', 'Abraha', DATE '2010-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10053, 'Abena', 'Antwi', DATE '2010-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10054, 'Takudzwa', 'Chikore', DATE '2010-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10055, 'Mandla', 'Cele', DATE '2010-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10056, 'Nahom', 'Alemu', DATE '2010-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10057, 'Chiamaka', 'Nwosu', DATE '2010-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10058, 'Poku', 'Frimpong', DATE '2010-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10059, 'Kwame', 'Boateng', DATE '2010-11-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10060, 'Malaika', 'Kweka', DATE '2010-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10061, 'Araba', 'Asante', DATE '2011-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10062, 'Joseph', 'Okoro', DATE '2011-01-25', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10063, 'Kehinde', 'Ojo', DATE '2011-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10064, 'Kelechi', 'Kalu', DATE '2011-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10065, 'Tapiwa', 'Mupfumi', DATE '2011-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10066, 'Nuru', 'Mrema', DATE '2011-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10067, 'Henok', 'Berhane', DATE '2011-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10068, 'Grace', 'Ndlovu', DATE '2011-07-08', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10069, 'Uche', 'Okonkwo', DATE '2011-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10070, 'Sena', 'Asante', DATE '2011-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10071, 'Yared', 'Bekele', DATE '2011-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10072, 'Modupe', 'Akande', DATE '2011-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10073, 'Saida', 'Hamisi', DATE '2011-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10074, 'Vimbai', 'Chiwenga', DATE '2011-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10075, 'Mariam', 'Diallo', DATE '2011-12-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10076, 'Adaeze', 'Ibe', DATE '2012-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10077, 'Saida', 'Magesa', DATE '2012-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10078, 'Esther', 'Adebayo', DATE '2012-02-10', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10079, 'Samuel', 'Kofi', DATE '2012-03-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10080, 'Damilola', 'Ajayi', DATE '2012-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10081, 'Ikechukwu', 'Okonkwo', DATE '2012-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10082, 'Vimbai', 'Mutasa', DATE '2012-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10083, 'Bahati', 'Hamisi', DATE '2012-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10084, 'Adama', 'Jallow', DATE '2012-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10085, 'Uzoma', 'Nwafor', DATE '2012-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10086, 'Daniel', 'Mensah', DATE '2012-09-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10087, 'Kofi', 'Sarpong', DATE '2012-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10088, 'Lwazi', 'Gumede', DATE '2012-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10089, 'Bahati', 'Mwakalinga', DATE '2012-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10090, 'Kobina', 'Badu', DATE '2012-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10091, 'Nkosazana', 'Mkhize', DATE '2013-01-05', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10092, 'Tanaka', 'Chikore', DATE '2013-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10093, 'Yaw', 'Badu', DATE '2013-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10094, 'Hamisi', 'Juma', DATE '2013-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10095, 'Kwesi', 'Amankwah', DATE '2013-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10096, 'Amina', 'Kamara', DATE '2013-05-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10097, 'Morenike', 'Ajayi', DATE '2013-05-15', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10098, 'Jabari', 'Mwakyembe', DATE '2013-06-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10099, 'Efua', 'Owusu', DATE '2013-07-14', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10100, 'Tapiwa', 'Matiza', DATE '2013-08-07', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10101, 'Nahom', 'Yohannes', DATE '2013-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10102, 'Araba', 'Opoku', DATE '2013-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10103, 'Ato', 'Asante', DATE '2013-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10104, 'Abena', 'Nyarko', DATE '2013-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10105, 'Yaa', 'Appiah', DATE '2013-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10106, 'Ato', 'Darko', DATE '2014-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10107, 'Zanele', 'Mthembu', DATE '2014-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10108, 'Akosua', 'Agyeman', DATE '2014-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10109, 'Neema', 'Mussa', DATE '2014-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10110, 'Sipho', 'Dlamini', DATE '2014-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10111, 'Nandi', 'Ndlovu', DATE '2014-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10112, 'Ousmane', 'Fall', DATE '2014-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10113, 'Getachew', 'Haile', DATE '2014-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10114, 'Modibo', 'Bah', DATE '2014-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10115, 'Adwoa', 'Frimpong', DATE '2014-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10116, 'Kalkidan', 'Tekle', DATE '2014-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10117, 'Bakari', 'Kimaro', DATE '2014-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10118, 'Rumbidzai', 'Manyika', DATE '2014-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10119, 'Baraka', 'Mfaume', DATE '2014-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10120, 'Lamine', 'Sissoko', DATE '2014-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10121, 'Chibuzo', 'Nwafor', DATE '2015-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10122, 'Kwesi', 'Frimpong', DATE '2015-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10123, 'Temitope', 'Fashola', DATE '2015-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10124, 'Lamine', 'Jallow', DATE '2015-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10125, 'Fatoumata', 'Sowe', DATE '2015-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10126, 'Morenike', 'Falade', DATE '2015-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10127, 'Zodwa', 'Khumalo', DATE '2015-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10128, 'Folake', 'Akinola', DATE '2015-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10129, 'Kofi', 'Gyasi', DATE '2015-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10130, 'Yonatan', 'Haile', DATE '2015-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10131, 'Tanaka', 'Matiza', DATE '2015-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10132, 'Binta', 'Camara', DATE '2015-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10133, 'Malaika', 'Mwakipesile', DATE '2015-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10134, 'Alemayehu', 'Tesfaye', DATE '2015-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10135, 'Adjoa', 'Adjei', DATE '2015-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10136, 'Souleymane', 'Fofana', DATE '2016-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10137, 'Rehema', 'Mkapa', DATE '2016-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10138, 'Rehema', 'Kimaro', DATE '2016-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10139, 'Nnamdi', 'Ezeani', DATE '2016-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10140, 'Bahati', 'Mfinanga', DATE '2016-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10141, 'Poku', 'Appiah', DATE '2016-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10142, 'Kamaria', 'Mushi', DATE '2016-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10143, 'Ermias', 'Negash', DATE '2016-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10144, 'Vimbai', 'Chikore', DATE '2016-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10145, 'Chidinma', 'Kalu', DATE '2016-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10146, 'Vuyani', 'Ngcobo', DATE '2016-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10147, 'Ebuka', 'Madu', DATE '2016-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10148, 'Vuyani', 'Mahlangu', DATE '2016-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10149, 'Nyasha', 'Manyika', DATE '2016-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10150, 'Selamawit', 'Berhane', DATE '2016-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10151, 'Adjoa', 'Osei', DATE '2017-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10152, 'Bongani', 'Gumede', DATE '2017-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10153, 'Ikechukwu', 'Ibe', DATE '2017-02-20', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10154, 'Sira', 'Cisse', DATE '2017-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10155, 'Tadiwa', 'Mutasa', DATE '2017-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10156, 'Ekow', 'Sarpong', DATE '2017-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10157, 'Nnamdi', 'Anozie', DATE '2017-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10158, 'Bakari', 'Rashidi', DATE '2017-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10159, 'Themba', 'Cele', DATE '2017-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10160, 'Nia', 'Mbeki', DATE '2017-08-21', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10161, 'Juma', 'Bakari', DATE '2017-08-31', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10162, 'Nyasha', 'Matiza', DATE '2017-09-24', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10163, 'Siyabonga', 'Nkosi', DATE '2017-10-18', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10164, 'Amarachi', 'Eze', DATE '2017-11-11', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10165, 'Nkiru', 'Nwafor', DATE '2017-12-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10166, 'Obinna', 'Okafor', DATE '2018-01-05', 'RETIRADO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10167, 'Kemi', 'Akande', DATE '2018-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10168, 'Lamine', 'Njie', DATE '2018-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10169, 'Zodwa', 'Mahlangu', DATE '2018-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10170, 'Chinedu', 'Okafor', DATE '2018-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10171, 'Kofi', 'Asante', DATE '2018-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10172, 'Dayo', 'Lawal', DATE '2018-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10173, 'Tunde', 'Akande', DATE '2018-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10174, 'Tinashe', 'Chikore', DATE '2018-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10175, 'Boubacar', 'Gueye', DATE '2018-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10176, 'Rudo', 'Gono', DATE '2018-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10177, 'Vimbai', 'Marufu', DATE '2018-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10178, 'Uche', 'Chukwu', DATE '2018-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10179, 'Rudo', 'Chibanda', DATE '2018-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10180, 'Fatoumata', 'Sissoko', DATE '2018-12-17', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10181, 'Ayanda', 'Tshabalala', DATE '2019-01-05', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10182, 'Yared', 'Meles', DATE '2019-01-29', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10183, 'Salim', 'Suleiman', DATE '2019-02-20', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10184, 'Tanaka', 'Mutasa', DATE '2019-03-16', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10185, 'Subira', 'Mponda', DATE '2019-04-09', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10186, 'Sira', 'Diallo', DATE '2019-05-03', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10187, 'Fiifi', 'Addo', DATE '2019-05-27', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10188, 'Mandla', 'Mthethwa', DATE '2019-07-02', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10189, 'Hasani', 'Rashidi', DATE '2019-07-26', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10190, 'Kemi', 'Adeniran', DATE '2019-08-19', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10191, 'Tafadzwa', 'Zimunya', DATE '2019-09-12', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10192, 'Amahle', 'Molefe', DATE '2019-10-06', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10193, 'Rashidi', 'Mwinyi', DATE '2019-10-30', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10194, 'Ermias', 'Wolde', DATE '2019-11-23', 'ACTIVO');

INSERT INTO ESTUDIANTE (id_estudiante, nombres, apellidos, fecha_nacimiento, estado)
VALUES (10195, 'Aminata', 'Diallo', DATE '2019-12-17', 'ACTIVO');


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
VALUES (20001, 10167, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20002, 10170, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20003, 10173, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20004, 10176, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20005, 10179, 1, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20006, 10168, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20007, 10171, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20008, 10174, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20009, 10177, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20010, 10180, 2, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20011, 10166, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20012, 10169, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20013, 10172, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20014, 10175, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20015, 10178, 3, 1, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20016, 10153, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20017, 10156, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20018, 10159, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20019, 10163, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20020, 10165, 1, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20021, 10151, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20022, 10154, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20023, 10157, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20024, 10161, 2, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20025, 10152, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20026, 10155, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20027, 10158, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20028, 10162, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20029, 10164, 3, 2, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20030, 10136, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20031, 10139, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20032, 10142, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20033, 10145, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20034, 10148, 1, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20035, 10137, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20036, 10140, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20037, 10143, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20038, 10146, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20039, 10149, 2, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20040, 10138, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20041, 10141, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20042, 10144, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20043, 10147, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20044, 10150, 3, 3, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20045, 10122, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20046, 10125, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20047, 10128, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20048, 10131, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20049, 10134, 1, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20050, 10123, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20051, 10126, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20052, 10129, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20053, 10132, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20054, 10135, 2, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20055, 10121, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20056, 10124, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20057, 10127, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20058, 10130, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20059, 10133, 3, 4, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20060, 10111, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20061, 10114, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20062, 10117, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20063, 10120, 1, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20064, 10106, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20065, 10109, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20066, 10112, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20067, 10115, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20068, 10118, 2, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20069, 10107, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20070, 10110, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20071, 10113, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20072, 10116, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20073, 10119, 3, 5, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20074, 10091, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20075, 10094, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20076, 10096, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20077, 10098, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20078, 10101, 1, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20079, 10092, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20080, 10095, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20081, 10099, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20082, 10102, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20083, 10104, 2, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20084, 10093, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20085, 10097, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20086, 10100, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20087, 10103, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20088, 10105, 3, 6, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20089, 10077, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20090, 10082, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20091, 10085, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20092, 10086, 1, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20093, 10079, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20094, 10080, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20095, 10083, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20096, 10087, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20097, 10089, 2, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20098, 10076, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20099, 10081, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20100, 10084, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20101, 10088, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20102, 10090, 3, 7, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20103, 10064, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20104, 10067, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20105, 10068, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20106, 10071, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20107, 10073, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20108, 10074, 1, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20109, 10061, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20110, 10062, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20111, 10065, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20112, 10069, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20113, 10075, 2, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20114, 10063, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20115, 10066, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20116, 10070, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20117, 10072, 3, 8, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20118, 10046, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20119, 10050, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20120, 10053, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20121, 10056, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20122, 10060, 1, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20123, 10047, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20124, 10051, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20125, 10054, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20126, 10057, 2, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20127, 10049, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20128, 10052, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20129, 10055, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20130, 10058, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20131, 10059, 3, 9, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20132, 10032, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20133, 10036, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20134, 10039, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20135, 10042, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20136, 10044, 1, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20137, 10033, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20138, 10037, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20139, 10040, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20140, 10043, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20141, 10045, 2, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20142, 10031, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20143, 10034, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20144, 10038, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20145, 10041, 3, 10, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20146, 10018, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20147, 10021, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20148, 10024, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20149, 10027, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20150, 10030, 1, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20151, 10016, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20152, 10019, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20153, 10022, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20154, 10025, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20155, 10028, 2, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20156, 10017, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20157, 10020, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20158, 10023, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20159, 10026, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20160, 10029, 3, 11, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20161, 10001, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20162, 10004, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20163, 10007, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20164, 10011, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20165, 10014, 1, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20166, 10002, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20167, 10005, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20168, 10009, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20169, 10012, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20170, 10015, 2, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20171, 10003, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20172, 10006, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20173, 10008, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20174, 10010, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20175, 10013, 3, 12, 2025);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20176, 10181, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20177, 10184, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20178, 10187, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20179, 10190, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20180, 10193, 1, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20181, 10182, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20182, 10185, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20183, 10188, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20184, 10191, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20185, 10194, 2, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20186, 10183, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20187, 10186, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20188, 10189, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20189, 10192, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20190, 10195, 3, 1, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20191, 10170, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20192, 10173, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20193, 10176, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20194, 10179, 1, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20195, 10167, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20196, 10168, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20197, 10171, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20198, 10174, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20199, 10177, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20200, 10180, 2, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20201, 10169, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20202, 10172, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20203, 10175, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20204, 10178, 3, 2, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20205, 10153, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20206, 10156, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20207, 10159, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20208, 10163, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20209, 10165, 1, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20210, 10154, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20211, 10157, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20212, 10160, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20213, 10161, 2, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20214, 10151, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20215, 10152, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20216, 10155, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20217, 10158, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20218, 10162, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20219, 10164, 3, 3, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20220, 10122, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20221, 10136, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20222, 10139, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20223, 10142, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20224, 10145, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20225, 10148, 1, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20226, 10137, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20227, 10140, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20228, 10143, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20229, 10146, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20230, 10149, 2, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20231, 10138, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20232, 10141, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20233, 10144, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20234, 10147, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20235, 10150, 3, 4, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20236, 10121, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20237, 10125, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20238, 10128, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20239, 10131, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20240, 10134, 1, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20241, 10126, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20242, 10129, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20243, 10132, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20244, 10135, 2, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20245, 10124, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20246, 10127, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20247, 10130, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20248, 10133, 3, 5, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20249, 10108, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20250, 10111, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20251, 10114, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20252, 10117, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20253, 10120, 1, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20254, 10092, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20255, 10106, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20256, 10109, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20257, 10112, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20258, 10115, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20259, 10118, 2, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20260, 10107, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20261, 10110, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20262, 10113, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20263, 10116, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20264, 10119, 3, 6, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20265, 10094, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20266, 10096, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20267, 10098, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20268, 10101, 1, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20269, 10079, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20270, 10095, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20271, 10099, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20272, 10102, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20273, 10104, 2, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20274, 10093, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20275, 10097, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20276, 10100, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20277, 10103, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20278, 10105, 3, 7, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20279, 10078, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20280, 10082, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20281, 10085, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20282, 10086, 1, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20283, 10080, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20284, 10083, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20285, 10087, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20286, 10089, 2, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20287, 10076, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20288, 10077, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20289, 10081, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20290, 10084, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20291, 10088, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20292, 10090, 3, 8, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20293, 10064, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20294, 10067, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20295, 10071, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20296, 10073, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20297, 10074, 1, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20298, 10061, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20299, 10062, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20300, 10065, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20301, 10069, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20302, 10075, 2, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20303, 10063, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20304, 10066, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20305, 10068, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20306, 10070, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20307, 10072, 3, 9, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20308, 10046, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20309, 10050, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20310, 10053, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20311, 10056, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20312, 10060, 1, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20313, 10047, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20314, 10048, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20315, 10051, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20316, 10054, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20317, 10057, 2, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20318, 10034, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20319, 10049, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20320, 10052, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20321, 10055, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20322, 10058, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20323, 10059, 3, 10, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20324, 10032, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20325, 10036, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20326, 10039, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20327, 10042, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20328, 10044, 1, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20329, 10033, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20330, 10037, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20331, 10040, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20332, 10043, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20333, 10045, 2, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20334, 10031, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20335, 10035, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20336, 10038, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20337, 10041, 3, 11, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20338, 10016, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20339, 10018, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20340, 10021, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20341, 10024, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20342, 10027, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20343, 10030, 1, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20344, 10019, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20345, 10022, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20346, 10025, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20347, 10028, 2, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20348, 10020, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20349, 10023, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20350, 10026, 3, 12, 2026);

INSERT INTO MATRICULA (id_matricula, id_estudiante, id_escuela, id_curso, anio)
VALUES (20351, 10029, 3, 12, 2026);


/* ============================================================
   INSERTS - ASIGNATURA
   ============================================================ */

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30001, 1, 'MAT_1B', 'Matematica 1 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30002, 1, 'LEN_1B', 'Lenguaje 1 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30003, 1, 'HIS_1B', 'Historia 1 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30004, 2, 'MAT_2B', 'Matematica 2 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30005, 2, 'LEN_2B', 'Lenguaje 2 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30006, 2, 'HIS_2B', 'Historia 2 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30007, 3, 'MAT_3B', 'Matematica 3 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30008, 3, 'LEN_3B', 'Lenguaje 3 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30009, 3, 'HIS_3B', 'Historia 3 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30010, 4, 'MAT_4B', 'Matematica 4 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30011, 4, 'LEN_4B', 'Lenguaje 4 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30012, 4, 'HIS_4B', 'Historia 4 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30013, 5, 'MAT_5B', 'Matematica 5 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30014, 5, 'LEN_5B', 'Lenguaje 5 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30015, 5, 'HIS_5B', 'Historia 5 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30016, 6, 'MAT_6B', 'Matematica 6 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30017, 6, 'LEN_6B', 'Lenguaje 6 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30018, 6, 'HIS_6B', 'Historia 6 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30019, 7, 'MAT_7B', 'Matematica 7 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30020, 7, 'LEN_7B', 'Lenguaje 7 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30021, 7, 'HIS_7B', 'Historia 7 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30022, 8, 'MAT_8B', 'Matematica 8 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30023, 8, 'LEN_8B', 'Lenguaje 8 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30024, 8, 'HIS_8B', 'Historia 8 Basico');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30025, 9, 'MAT_1M', 'Matematica 1 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30026, 9, 'LEN_1M', 'Lenguaje 1 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30027, 9, 'HIS_1M', 'Historia 1 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30028, 10, 'MAT_2M', 'Matematica 2 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30029, 10, 'LEN_2M', 'Lenguaje 2 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30030, 10, 'HIS_2M', 'Historia 2 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30031, 11, 'MAT_3M', 'Matematica 3 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30032, 11, 'LEN_3M', 'Lenguaje 3 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30033, 11, 'HIS_3M', 'Historia 3 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30034, 12, 'MAT_4M', 'Matematica 4 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30035, 12, 'LEN_4M', 'Lenguaje 4 Medio');

INSERT INTO ASIGNATURA (id_asignatura, id_curso, codigo, nombre)
VALUES (30036, 12, 'HIS_4M', 'Historia 4 Medio');


/* ============================================================
   INSERTS - RENDIMIENTO_ACADEMICO
   ============================================================ */

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40001, 20001, 30001, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40002, 20001, 30002, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40003, 20001, 30003, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40004, 20001, 30001, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40005, 20001, 30002, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40006, 20001, 30003, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40007, 20002, 30001, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40008, 20002, 30002, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40009, 20002, 30003, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40010, 20002, 30001, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40011, 20002, 30002, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40012, 20002, 30003, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40013, 20003, 30001, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40014, 20003, 30002, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40015, 20003, 30003, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40016, 20003, 30001, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40017, 20003, 30002, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40018, 20003, 30003, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40019, 20004, 30001, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40020, 20004, 30002, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40021, 20004, 30003, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40022, 20004, 30001, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40023, 20004, 30002, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40024, 20004, 30003, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40025, 20005, 30001, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40026, 20005, 30002, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40027, 20005, 30003, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40028, 20005, 30001, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40029, 20005, 30002, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40030, 20005, 30003, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40031, 20006, 30001, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40032, 20006, 30002, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40033, 20006, 30003, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40034, 20006, 30001, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40035, 20006, 30002, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40036, 20006, 30003, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40037, 20007, 30001, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40038, 20007, 30002, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40039, 20007, 30003, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40040, 20007, 30001, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40041, 20007, 30002, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40042, 20007, 30003, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40043, 20008, 30001, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40044, 20008, 30002, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40045, 20008, 30003, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40046, 20008, 30001, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40047, 20008, 30002, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40048, 20008, 30003, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40049, 20009, 30001, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40050, 20009, 30002, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40051, 20009, 30003, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40052, 20009, 30001, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40053, 20009, 30002, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40054, 20009, 30003, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40055, 20010, 30001, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40056, 20010, 30002, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40057, 20010, 30003, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40058, 20010, 30001, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40059, 20010, 30002, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40060, 20010, 30003, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40061, 20011, 30001, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40062, 20011, 30002, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40063, 20011, 30003, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40064, 20011, 30001, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40065, 20011, 30002, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40066, 20011, 30003, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40067, 20012, 30001, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40068, 20012, 30002, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40069, 20012, 30003, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40070, 20012, 30001, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40071, 20012, 30002, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40072, 20012, 30003, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40073, 20013, 30001, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40074, 20013, 30002, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40075, 20013, 30003, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40076, 20013, 30001, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40077, 20013, 30002, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40078, 20013, 30003, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40079, 20014, 30001, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40080, 20014, 30002, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40081, 20014, 30003, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40082, 20014, 30001, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40083, 20014, 30002, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40084, 20014, 30003, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40085, 20015, 30001, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40086, 20015, 30002, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40087, 20015, 30003, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40088, 20015, 30001, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40089, 20015, 30002, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40090, 20015, 30003, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40091, 20016, 30004, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40092, 20016, 30005, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40093, 20016, 30006, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40094, 20016, 30004, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40095, 20016, 30005, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40096, 20016, 30006, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40097, 20017, 30004, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40098, 20017, 30005, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40099, 20017, 30006, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40100, 20017, 30004, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40101, 20017, 30005, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40102, 20017, 30006, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40103, 20018, 30004, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40104, 20018, 30005, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40105, 20018, 30006, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40106, 20018, 30004, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40107, 20018, 30005, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40108, 20018, 30006, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40109, 20019, 30004, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40110, 20019, 30005, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40111, 20019, 30006, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40112, 20019, 30004, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40113, 20019, 30005, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40114, 20019, 30006, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40115, 20020, 30004, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40116, 20020, 30005, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40117, 20020, 30006, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40118, 20020, 30004, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40119, 20020, 30005, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40120, 20020, 30006, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40121, 20021, 30004, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40122, 20021, 30005, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40123, 20021, 30006, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40124, 20021, 30004, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40125, 20021, 30005, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40126, 20021, 30006, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40127, 20022, 30004, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40128, 20022, 30005, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40129, 20022, 30006, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40130, 20022, 30004, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40131, 20022, 30005, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40132, 20022, 30006, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40133, 20023, 30004, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40134, 20023, 30005, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40135, 20023, 30006, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40136, 20023, 30004, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40137, 20023, 30005, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40138, 20023, 30006, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40139, 20024, 30004, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40140, 20024, 30005, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40141, 20024, 30006, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40142, 20024, 30004, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40143, 20024, 30005, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40144, 20024, 30006, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40145, 20025, 30004, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40146, 20025, 30005, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40147, 20025, 30006, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40148, 20025, 30004, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40149, 20025, 30005, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40150, 20025, 30006, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40151, 20026, 30004, 1, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40152, 20026, 30005, 1, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40153, 20026, 30006, 1, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40154, 20026, 30004, 2, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40155, 20026, 30005, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40156, 20026, 30006, 2, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40157, 20027, 30004, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40158, 20027, 30005, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40159, 20027, 30006, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40160, 20027, 30004, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40161, 20027, 30005, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40162, 20027, 30006, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40163, 20028, 30004, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40164, 20028, 30005, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40165, 20028, 30006, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40166, 20028, 30004, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40167, 20028, 30005, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40168, 20028, 30006, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40169, 20029, 30004, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40170, 20029, 30005, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40171, 20029, 30006, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40172, 20029, 30004, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40173, 20029, 30005, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40174, 20029, 30006, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40175, 20030, 30007, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40176, 20030, 30008, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40177, 20030, 30009, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40178, 20030, 30007, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40179, 20030, 30008, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40180, 20030, 30009, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40181, 20031, 30007, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40182, 20031, 30008, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40183, 20031, 30009, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40184, 20031, 30007, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40185, 20031, 30008, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40186, 20031, 30009, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40187, 20032, 30007, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40188, 20032, 30008, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40189, 20032, 30009, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40190, 20032, 30007, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40191, 20032, 30008, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40192, 20032, 30009, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40193, 20033, 30007, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40194, 20033, 30008, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40195, 20033, 30009, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40196, 20033, 30007, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40197, 20033, 30008, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40198, 20033, 30009, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40199, 20034, 30007, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40200, 20034, 30008, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40201, 20034, 30009, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40202, 20034, 30007, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40203, 20034, 30008, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40204, 20034, 30009, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40205, 20035, 30007, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40206, 20035, 30008, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40207, 20035, 30009, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40208, 20035, 30007, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40209, 20035, 30008, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40210, 20035, 30009, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40211, 20036, 30007, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40212, 20036, 30008, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40213, 20036, 30009, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40214, 20036, 30007, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40215, 20036, 30008, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40216, 20036, 30009, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40217, 20037, 30007, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40218, 20037, 30008, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40219, 20037, 30009, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40220, 20037, 30007, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40221, 20037, 30008, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40222, 20037, 30009, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40223, 20038, 30007, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40224, 20038, 30008, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40225, 20038, 30009, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40226, 20038, 30007, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40227, 20038, 30008, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40228, 20038, 30009, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40229, 20039, 30007, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40230, 20039, 30008, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40231, 20039, 30009, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40232, 20039, 30007, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40233, 20039, 30008, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40234, 20039, 30009, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40235, 20040, 30007, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40236, 20040, 30008, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40237, 20040, 30009, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40238, 20040, 30007, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40239, 20040, 30008, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40240, 20040, 30009, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40241, 20041, 30007, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40242, 20041, 30008, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40243, 20041, 30009, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40244, 20041, 30007, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40245, 20041, 30008, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40246, 20041, 30009, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40247, 20042, 30007, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40248, 20042, 30008, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40249, 20042, 30009, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40250, 20042, 30007, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40251, 20042, 30008, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40252, 20042, 30009, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40253, 20043, 30007, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40254, 20043, 30008, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40255, 20043, 30009, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40256, 20043, 30007, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40257, 20043, 30008, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40258, 20043, 30009, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40259, 20044, 30007, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40260, 20044, 30008, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40261, 20044, 30009, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40262, 20044, 30007, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40263, 20044, 30008, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40264, 20044, 30009, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40265, 20045, 30010, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40266, 20045, 30011, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40267, 20045, 30012, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40268, 20045, 30010, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40269, 20045, 30011, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40270, 20045, 30012, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40271, 20046, 30010, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40272, 20046, 30011, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40273, 20046, 30012, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40274, 20046, 30010, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40275, 20046, 30011, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40276, 20046, 30012, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40277, 20047, 30010, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40278, 20047, 30011, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40279, 20047, 30012, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40280, 20047, 30010, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40281, 20047, 30011, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40282, 20047, 30012, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40283, 20048, 30010, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40284, 20048, 30011, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40285, 20048, 30012, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40286, 20048, 30010, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40287, 20048, 30011, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40288, 20048, 30012, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40289, 20049, 30010, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40290, 20049, 30011, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40291, 20049, 30012, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40292, 20049, 30010, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40293, 20049, 30011, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40294, 20049, 30012, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40295, 20050, 30010, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40296, 20050, 30011, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40297, 20050, 30012, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40298, 20050, 30010, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40299, 20050, 30011, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40300, 20050, 30012, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40301, 20051, 30010, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40302, 20051, 30011, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40303, 20051, 30012, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40304, 20051, 30010, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40305, 20051, 30011, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40306, 20051, 30012, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40307, 20052, 30010, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40308, 20052, 30011, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40309, 20052, 30012, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40310, 20052, 30010, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40311, 20052, 30011, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40312, 20052, 30012, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40313, 20053, 30010, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40314, 20053, 30011, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40315, 20053, 30012, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40316, 20053, 30010, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40317, 20053, 30011, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40318, 20053, 30012, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40319, 20054, 30010, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40320, 20054, 30011, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40321, 20054, 30012, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40322, 20054, 30010, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40323, 20054, 30011, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40324, 20054, 30012, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40325, 20055, 30010, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40326, 20055, 30011, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40327, 20055, 30012, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40328, 20055, 30010, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40329, 20055, 30011, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40330, 20055, 30012, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40331, 20056, 30010, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40332, 20056, 30011, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40333, 20056, 30012, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40334, 20056, 30010, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40335, 20056, 30011, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40336, 20056, 30012, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40337, 20057, 30010, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40338, 20057, 30011, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40339, 20057, 30012, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40340, 20057, 30010, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40341, 20057, 30011, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40342, 20057, 30012, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40343, 20058, 30010, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40344, 20058, 30011, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40345, 20058, 30012, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40346, 20058, 30010, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40347, 20058, 30011, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40348, 20058, 30012, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40349, 20059, 30010, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40350, 20059, 30011, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40351, 20059, 30012, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40352, 20059, 30010, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40353, 20059, 30011, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40354, 20059, 30012, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40355, 20060, 30013, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40356, 20060, 30014, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40357, 20060, 30015, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40358, 20060, 30013, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40359, 20060, 30014, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40360, 20060, 30015, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40361, 20061, 30013, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40362, 20061, 30014, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40363, 20061, 30015, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40364, 20061, 30013, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40365, 20061, 30014, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40366, 20061, 30015, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40367, 20062, 30013, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40368, 20062, 30014, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40369, 20062, 30015, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40370, 20062, 30013, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40371, 20062, 30014, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40372, 20062, 30015, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40373, 20063, 30013, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40374, 20063, 30014, 1, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40375, 20063, 30015, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40376, 20063, 30013, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40377, 20063, 30014, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40378, 20063, 30015, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40379, 20064, 30013, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40380, 20064, 30014, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40381, 20064, 30015, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40382, 20064, 30013, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40383, 20064, 30014, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40384, 20064, 30015, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40385, 20065, 30013, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40386, 20065, 30014, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40387, 20065, 30015, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40388, 20065, 30013, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40389, 20065, 30014, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40390, 20065, 30015, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40391, 20066, 30013, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40392, 20066, 30014, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40393, 20066, 30015, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40394, 20066, 30013, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40395, 20066, 30014, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40396, 20066, 30015, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40397, 20067, 30013, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40398, 20067, 30014, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40399, 20067, 30015, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40400, 20067, 30013, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40401, 20067, 30014, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40402, 20067, 30015, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40403, 20068, 30013, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40404, 20068, 30014, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40405, 20068, 30015, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40406, 20068, 30013, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40407, 20068, 30014, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40408, 20068, 30015, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40409, 20069, 30013, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40410, 20069, 30014, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40411, 20069, 30015, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40412, 20069, 30013, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40413, 20069, 30014, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40414, 20069, 30015, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40415, 20070, 30013, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40416, 20070, 30014, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40417, 20070, 30015, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40418, 20070, 30013, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40419, 20070, 30014, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40420, 20070, 30015, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40421, 20071, 30013, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40422, 20071, 30014, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40423, 20071, 30015, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40424, 20071, 30013, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40425, 20071, 30014, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40426, 20071, 30015, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40427, 20072, 30013, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40428, 20072, 30014, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40429, 20072, 30015, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40430, 20072, 30013, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40431, 20072, 30014, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40432, 20072, 30015, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40433, 20073, 30013, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40434, 20073, 30014, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40435, 20073, 30015, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40436, 20073, 30013, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40437, 20073, 30014, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40438, 20073, 30015, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40439, 20074, 30016, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40440, 20074, 30017, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40441, 20074, 30018, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40442, 20074, 30016, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40443, 20074, 30017, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40444, 20074, 30018, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40445, 20075, 30016, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40446, 20075, 30017, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40447, 20075, 30018, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40448, 20075, 30016, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40449, 20075, 30017, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40450, 20075, 30018, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40451, 20076, 30016, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40452, 20076, 30017, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40453, 20076, 30018, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40454, 20076, 30016, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40455, 20076, 30017, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40456, 20076, 30018, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40457, 20077, 30016, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40458, 20077, 30017, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40459, 20077, 30018, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40460, 20077, 30016, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40461, 20077, 30017, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40462, 20077, 30018, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40463, 20078, 30016, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40464, 20078, 30017, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40465, 20078, 30018, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40466, 20078, 30016, 2, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40467, 20078, 30017, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40468, 20078, 30018, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40469, 20079, 30016, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40470, 20079, 30017, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40471, 20079, 30018, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40472, 20079, 30016, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40473, 20079, 30017, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40474, 20079, 30018, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40475, 20080, 30016, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40476, 20080, 30017, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40477, 20080, 30018, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40478, 20080, 30016, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40479, 20080, 30017, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40480, 20080, 30018, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40481, 20081, 30016, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40482, 20081, 30017, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40483, 20081, 30018, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40484, 20081, 30016, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40485, 20081, 30017, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40486, 20081, 30018, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40487, 20082, 30016, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40488, 20082, 30017, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40489, 20082, 30018, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40490, 20082, 30016, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40491, 20082, 30017, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40492, 20082, 30018, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40493, 20083, 30016, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40494, 20083, 30017, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40495, 20083, 30018, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40496, 20083, 30016, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40497, 20083, 30017, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40498, 20083, 30018, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40499, 20084, 30016, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40500, 20084, 30017, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40501, 20084, 30018, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40502, 20084, 30016, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40503, 20084, 30017, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40504, 20084, 30018, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40505, 20085, 30016, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40506, 20085, 30017, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40507, 20085, 30018, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40508, 20085, 30016, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40509, 20085, 30017, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40510, 20085, 30018, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40511, 20086, 30016, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40512, 20086, 30017, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40513, 20086, 30018, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40514, 20086, 30016, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40515, 20086, 30017, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40516, 20086, 30018, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40517, 20087, 30016, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40518, 20087, 30017, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40519, 20087, 30018, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40520, 20087, 30016, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40521, 20087, 30017, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40522, 20087, 30018, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40523, 20088, 30016, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40524, 20088, 30017, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40525, 20088, 30018, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40526, 20088, 30016, 2, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40527, 20088, 30017, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40528, 20088, 30018, 2, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40529, 20089, 30019, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40530, 20089, 30020, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40531, 20089, 30021, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40532, 20089, 30019, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40533, 20089, 30020, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40534, 20089, 30021, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40535, 20090, 30019, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40536, 20090, 30020, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40537, 20090, 30021, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40538, 20090, 30019, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40539, 20090, 30020, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40540, 20090, 30021, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40541, 20091, 30019, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40542, 20091, 30020, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40543, 20091, 30021, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40544, 20091, 30019, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40545, 20091, 30020, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40546, 20091, 30021, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40547, 20092, 30019, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40548, 20092, 30020, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40549, 20092, 30021, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40550, 20092, 30019, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40551, 20092, 30020, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40552, 20092, 30021, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40553, 20093, 30019, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40554, 20093, 30020, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40555, 20093, 30021, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40556, 20093, 30019, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40557, 20093, 30020, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40558, 20093, 30021, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40559, 20094, 30019, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40560, 20094, 30020, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40561, 20094, 30021, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40562, 20094, 30019, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40563, 20094, 30020, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40564, 20094, 30021, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40565, 20095, 30019, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40566, 20095, 30020, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40567, 20095, 30021, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40568, 20095, 30019, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40569, 20095, 30020, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40570, 20095, 30021, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40571, 20096, 30019, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40572, 20096, 30020, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40573, 20096, 30021, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40574, 20096, 30019, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40575, 20096, 30020, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40576, 20096, 30021, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40577, 20097, 30019, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40578, 20097, 30020, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40579, 20097, 30021, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40580, 20097, 30019, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40581, 20097, 30020, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40582, 20097, 30021, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40583, 20098, 30019, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40584, 20098, 30020, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40585, 20098, 30021, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40586, 20098, 30019, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40587, 20098, 30020, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40588, 20098, 30021, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40589, 20099, 30019, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40590, 20099, 30020, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40591, 20099, 30021, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40592, 20099, 30019, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40593, 20099, 30020, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40594, 20099, 30021, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40595, 20100, 30019, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40596, 20100, 30020, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40597, 20100, 30021, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40598, 20100, 30019, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40599, 20100, 30020, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40600, 20100, 30021, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40601, 20101, 30019, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40602, 20101, 30020, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40603, 20101, 30021, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40604, 20101, 30019, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40605, 20101, 30020, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40606, 20101, 30021, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40607, 20102, 30019, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40608, 20102, 30020, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40609, 20102, 30021, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40610, 20102, 30019, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40611, 20102, 30020, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40612, 20102, 30021, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40613, 20103, 30022, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40614, 20103, 30023, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40615, 20103, 30024, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40616, 20103, 30022, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40617, 20103, 30023, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40618, 20103, 30024, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40619, 20104, 30022, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40620, 20104, 30023, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40621, 20104, 30024, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40622, 20104, 30022, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40623, 20104, 30023, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40624, 20104, 30024, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40625, 20105, 30022, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40626, 20105, 30023, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40627, 20105, 30024, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40628, 20105, 30022, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40629, 20105, 30023, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40630, 20105, 30024, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40631, 20106, 30022, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40632, 20106, 30023, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40633, 20106, 30024, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40634, 20106, 30022, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40635, 20106, 30023, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40636, 20106, 30024, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40637, 20107, 30022, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40638, 20107, 30023, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40639, 20107, 30024, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40640, 20107, 30022, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40641, 20107, 30023, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40642, 20107, 30024, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40643, 20108, 30022, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40644, 20108, 30023, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40645, 20108, 30024, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40646, 20108, 30022, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40647, 20108, 30023, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40648, 20108, 30024, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40649, 20109, 30022, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40650, 20109, 30023, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40651, 20109, 30024, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40652, 20109, 30022, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40653, 20109, 30023, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40654, 20109, 30024, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40655, 20110, 30022, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40656, 20110, 30023, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40657, 20110, 30024, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40658, 20110, 30022, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40659, 20110, 30023, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40660, 20110, 30024, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40661, 20111, 30022, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40662, 20111, 30023, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40663, 20111, 30024, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40664, 20111, 30022, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40665, 20111, 30023, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40666, 20111, 30024, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40667, 20112, 30022, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40668, 20112, 30023, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40669, 20112, 30024, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40670, 20112, 30022, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40671, 20112, 30023, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40672, 20112, 30024, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40673, 20113, 30022, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40674, 20113, 30023, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40675, 20113, 30024, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40676, 20113, 30022, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40677, 20113, 30023, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40678, 20113, 30024, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40679, 20114, 30022, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40680, 20114, 30023, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40681, 20114, 30024, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40682, 20114, 30022, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40683, 20114, 30023, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40684, 20114, 30024, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40685, 20115, 30022, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40686, 20115, 30023, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40687, 20115, 30024, 1, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40688, 20115, 30022, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40689, 20115, 30023, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40690, 20115, 30024, 2, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40691, 20116, 30022, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40692, 20116, 30023, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40693, 20116, 30024, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40694, 20116, 30022, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40695, 20116, 30023, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40696, 20116, 30024, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40697, 20117, 30022, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40698, 20117, 30023, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40699, 20117, 30024, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40700, 20117, 30022, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40701, 20117, 30023, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40702, 20117, 30024, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40703, 20118, 30025, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40704, 20118, 30026, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40705, 20118, 30027, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40706, 20118, 30025, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40707, 20118, 30026, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40708, 20118, 30027, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40709, 20119, 30025, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40710, 20119, 30026, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40711, 20119, 30027, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40712, 20119, 30025, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40713, 20119, 30026, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40714, 20119, 30027, 2, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40715, 20120, 30025, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40716, 20120, 30026, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40717, 20120, 30027, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40718, 20120, 30025, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40719, 20120, 30026, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40720, 20120, 30027, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40721, 20121, 30025, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40722, 20121, 30026, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40723, 20121, 30027, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40724, 20121, 30025, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40725, 20121, 30026, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40726, 20121, 30027, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40727, 20122, 30025, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40728, 20122, 30026, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40729, 20122, 30027, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40730, 20122, 30025, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40731, 20122, 30026, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40732, 20122, 30027, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40733, 20123, 30025, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40734, 20123, 30026, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40735, 20123, 30027, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40736, 20123, 30025, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40737, 20123, 30026, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40738, 20123, 30027, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40739, 20124, 30025, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40740, 20124, 30026, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40741, 20124, 30027, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40742, 20124, 30025, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40743, 20124, 30026, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40744, 20124, 30027, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40745, 20125, 30025, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40746, 20125, 30026, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40747, 20125, 30027, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40748, 20125, 30025, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40749, 20125, 30026, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40750, 20125, 30027, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40751, 20126, 30025, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40752, 20126, 30026, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40753, 20126, 30027, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40754, 20126, 30025, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40755, 20126, 30026, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40756, 20126, 30027, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40757, 20127, 30025, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40758, 20127, 30026, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40759, 20127, 30027, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40760, 20127, 30025, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40761, 20127, 30026, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40762, 20127, 30027, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40763, 20128, 30025, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40764, 20128, 30026, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40765, 20128, 30027, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40766, 20128, 30025, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40767, 20128, 30026, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40768, 20128, 30027, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40769, 20129, 30025, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40770, 20129, 30026, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40771, 20129, 30027, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40772, 20129, 30025, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40773, 20129, 30026, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40774, 20129, 30027, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40775, 20130, 30025, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40776, 20130, 30026, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40777, 20130, 30027, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40778, 20130, 30025, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40779, 20130, 30026, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40780, 20130, 30027, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40781, 20131, 30025, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40782, 20131, 30026, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40783, 20131, 30027, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40784, 20131, 30025, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40785, 20131, 30026, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40786, 20131, 30027, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40787, 20132, 30028, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40788, 20132, 30029, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40789, 20132, 30030, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40790, 20132, 30028, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40791, 20132, 30029, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40792, 20132, 30030, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40793, 20133, 30028, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40794, 20133, 30029, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40795, 20133, 30030, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40796, 20133, 30028, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40797, 20133, 30029, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40798, 20133, 30030, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40799, 20134, 30028, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40800, 20134, 30029, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40801, 20134, 30030, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40802, 20134, 30028, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40803, 20134, 30029, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40804, 20134, 30030, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40805, 20135, 30028, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40806, 20135, 30029, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40807, 20135, 30030, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40808, 20135, 30028, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40809, 20135, 30029, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40810, 20135, 30030, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40811, 20136, 30028, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40812, 20136, 30029, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40813, 20136, 30030, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40814, 20136, 30028, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40815, 20136, 30029, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40816, 20136, 30030, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40817, 20137, 30028, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40818, 20137, 30029, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40819, 20137, 30030, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40820, 20137, 30028, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40821, 20137, 30029, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40822, 20137, 30030, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40823, 20138, 30028, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40824, 20138, 30029, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40825, 20138, 30030, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40826, 20138, 30028, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40827, 20138, 30029, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40828, 20138, 30030, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40829, 20139, 30028, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40830, 20139, 30029, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40831, 20139, 30030, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40832, 20139, 30028, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40833, 20139, 30029, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40834, 20139, 30030, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40835, 20140, 30028, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40836, 20140, 30029, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40837, 20140, 30030, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40838, 20140, 30028, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40839, 20140, 30029, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40840, 20140, 30030, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40841, 20141, 30028, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40842, 20141, 30029, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40843, 20141, 30030, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40844, 20141, 30028, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40845, 20141, 30029, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40846, 20141, 30030, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40847, 20142, 30028, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40848, 20142, 30029, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40849, 20142, 30030, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40850, 20142, 30028, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40851, 20142, 30029, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40852, 20142, 30030, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40853, 20143, 30028, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40854, 20143, 30029, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40855, 20143, 30030, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40856, 20143, 30028, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40857, 20143, 30029, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40858, 20143, 30030, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40859, 20144, 30028, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40860, 20144, 30029, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40861, 20144, 30030, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40862, 20144, 30028, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40863, 20144, 30029, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40864, 20144, 30030, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40865, 20145, 30028, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40866, 20145, 30029, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40867, 20145, 30030, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40868, 20145, 30028, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40869, 20145, 30029, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40870, 20145, 30030, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40871, 20146, 30031, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40872, 20146, 30032, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40873, 20146, 30033, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40874, 20146, 30031, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40875, 20146, 30032, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40876, 20146, 30033, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40877, 20147, 30031, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40878, 20147, 30032, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40879, 20147, 30033, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40880, 20147, 30031, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40881, 20147, 30032, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40882, 20147, 30033, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40883, 20148, 30031, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40884, 20148, 30032, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40885, 20148, 30033, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40886, 20148, 30031, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40887, 20148, 30032, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40888, 20148, 30033, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40889, 20149, 30031, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40890, 20149, 30032, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40891, 20149, 30033, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40892, 20149, 30031, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40893, 20149, 30032, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40894, 20149, 30033, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40895, 20150, 30031, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40896, 20150, 30032, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40897, 20150, 30033, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40898, 20150, 30031, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40899, 20150, 30032, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40900, 20150, 30033, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40901, 20151, 30031, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40902, 20151, 30032, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40903, 20151, 30033, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40904, 20151, 30031, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40905, 20151, 30032, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40906, 20151, 30033, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40907, 20152, 30031, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40908, 20152, 30032, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40909, 20152, 30033, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40910, 20152, 30031, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40911, 20152, 30032, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40912, 20152, 30033, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40913, 20153, 30031, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40914, 20153, 30032, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40915, 20153, 30033, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40916, 20153, 30031, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40917, 20153, 30032, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40918, 20153, 30033, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40919, 20154, 30031, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40920, 20154, 30032, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40921, 20154, 30033, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40922, 20154, 30031, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40923, 20154, 30032, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40924, 20154, 30033, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40925, 20155, 30031, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40926, 20155, 30032, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40927, 20155, 30033, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40928, 20155, 30031, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40929, 20155, 30032, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40930, 20155, 30033, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40931, 20156, 30031, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40932, 20156, 30032, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40933, 20156, 30033, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40934, 20156, 30031, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40935, 20156, 30032, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40936, 20156, 30033, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40937, 20157, 30031, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40938, 20157, 30032, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40939, 20157, 30033, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40940, 20157, 30031, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40941, 20157, 30032, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40942, 20157, 30033, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40943, 20158, 30031, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40944, 20158, 30032, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40945, 20158, 30033, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40946, 20158, 30031, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40947, 20158, 30032, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40948, 20158, 30033, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40949, 20159, 30031, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40950, 20159, 30032, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40951, 20159, 30033, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40952, 20159, 30031, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40953, 20159, 30032, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40954, 20159, 30033, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40955, 20160, 30031, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40956, 20160, 30032, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40957, 20160, 30033, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40958, 20160, 30031, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40959, 20160, 30032, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40960, 20160, 30033, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40961, 20161, 30034, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40962, 20161, 30035, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40963, 20161, 30036, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40964, 20161, 30034, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40965, 20161, 30035, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40966, 20161, 30036, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40967, 20162, 30034, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40968, 20162, 30035, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40969, 20162, 30036, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40970, 20162, 30034, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40971, 20162, 30035, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40972, 20162, 30036, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40973, 20163, 30034, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40974, 20163, 30035, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40975, 20163, 30036, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40976, 20163, 30034, 2, 2.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40977, 20163, 30035, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40978, 20163, 30036, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40979, 20164, 30034, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40980, 20164, 30035, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40981, 20164, 30036, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40982, 20164, 30034, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40983, 20164, 30035, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40984, 20164, 30036, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40985, 20165, 30034, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40986, 20165, 30035, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40987, 20165, 30036, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40988, 20165, 30034, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40989, 20165, 30035, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40990, 20165, 30036, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40991, 20166, 30034, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40992, 20166, 30035, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40993, 20166, 30036, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40994, 20166, 30034, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40995, 20166, 30035, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40996, 20166, 30036, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40997, 20167, 30034, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40998, 20167, 30035, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (40999, 20167, 30036, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41000, 20167, 30034, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41001, 20167, 30035, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41002, 20167, 30036, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41003, 20168, 30034, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41004, 20168, 30035, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41005, 20168, 30036, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41006, 20168, 30034, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41007, 20168, 30035, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41008, 20168, 30036, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41009, 20169, 30034, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41010, 20169, 30035, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41011, 20169, 30036, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41012, 20169, 30034, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41013, 20169, 30035, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41014, 20169, 30036, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41015, 20170, 30034, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41016, 20170, 30035, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41017, 20170, 30036, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41018, 20170, 30034, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41019, 20170, 30035, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41020, 20170, 30036, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41021, 20171, 30034, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41022, 20171, 30035, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41023, 20171, 30036, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41024, 20171, 30034, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41025, 20171, 30035, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41026, 20171, 30036, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41027, 20172, 30034, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41028, 20172, 30035, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41029, 20172, 30036, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41030, 20172, 30034, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41031, 20172, 30035, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41032, 20172, 30036, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41033, 20173, 30034, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41034, 20173, 30035, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41035, 20173, 30036, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41036, 20173, 30034, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41037, 20173, 30035, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41038, 20173, 30036, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41039, 20174, 30034, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41040, 20174, 30035, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41041, 20174, 30036, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41042, 20174, 30034, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41043, 20174, 30035, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41044, 20174, 30036, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41045, 20175, 30034, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41046, 20175, 30035, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41047, 20175, 30036, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41048, 20175, 30034, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41049, 20175, 30035, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41050, 20175, 30036, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41051, 20176, 30001, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41052, 20176, 30002, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41053, 20176, 30003, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41054, 20176, 30001, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41055, 20176, 30002, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41056, 20176, 30003, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41057, 20177, 30001, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41058, 20177, 30002, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41059, 20177, 30003, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41060, 20177, 30001, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41061, 20177, 30002, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41062, 20177, 30003, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41063, 20178, 30001, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41064, 20178, 30002, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41065, 20178, 30003, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41066, 20178, 30001, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41067, 20178, 30002, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41068, 20178, 30003, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41069, 20179, 30001, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41070, 20179, 30002, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41071, 20179, 30003, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41072, 20179, 30001, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41073, 20179, 30002, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41074, 20179, 30003, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41075, 20180, 30001, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41076, 20180, 30002, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41077, 20180, 30003, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41078, 20180, 30001, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41079, 20180, 30002, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41080, 20180, 30003, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41081, 20181, 30001, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41082, 20181, 30002, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41083, 20181, 30003, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41084, 20181, 30001, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41085, 20181, 30002, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41086, 20181, 30003, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41087, 20182, 30001, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41088, 20182, 30002, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41089, 20182, 30003, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41090, 20182, 30001, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41091, 20182, 30002, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41092, 20182, 30003, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41093, 20183, 30001, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41094, 20183, 30002, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41095, 20183, 30003, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41096, 20183, 30001, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41097, 20183, 30002, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41098, 20183, 30003, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41099, 20184, 30001, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41100, 20184, 30002, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41101, 20184, 30003, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41102, 20184, 30001, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41103, 20184, 30002, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41104, 20184, 30003, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41105, 20185, 30001, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41106, 20185, 30002, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41107, 20185, 30003, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41108, 20185, 30001, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41109, 20185, 30002, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41110, 20185, 30003, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41111, 20186, 30001, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41112, 20186, 30002, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41113, 20186, 30003, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41114, 20186, 30001, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41115, 20186, 30002, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41116, 20186, 30003, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41117, 20187, 30001, 1, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41118, 20187, 30002, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41119, 20187, 30003, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41120, 20187, 30001, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41121, 20187, 30002, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41122, 20187, 30003, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41123, 20188, 30001, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41124, 20188, 30002, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41125, 20188, 30003, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41126, 20188, 30001, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41127, 20188, 30002, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41128, 20188, 30003, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41129, 20189, 30001, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41130, 20189, 30002, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41131, 20189, 30003, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41132, 20189, 30001, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41133, 20189, 30002, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41134, 20189, 30003, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41135, 20190, 30001, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41136, 20190, 30002, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41137, 20190, 30003, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41138, 20190, 30001, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41139, 20190, 30002, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41140, 20190, 30003, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41141, 20191, 30004, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41142, 20191, 30005, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41143, 20191, 30006, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41144, 20191, 30004, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41145, 20191, 30005, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41146, 20191, 30006, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41147, 20192, 30004, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41148, 20192, 30005, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41149, 20192, 30006, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41150, 20192, 30004, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41151, 20192, 30005, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41152, 20192, 30006, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41153, 20193, 30004, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41154, 20193, 30005, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41155, 20193, 30006, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41156, 20193, 30004, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41157, 20193, 30005, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41158, 20193, 30006, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41159, 20194, 30004, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41160, 20194, 30005, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41161, 20194, 30006, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41162, 20194, 30004, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41163, 20194, 30005, 2, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41164, 20194, 30006, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41165, 20195, 30004, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41166, 20195, 30005, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41167, 20195, 30006, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41168, 20195, 30004, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41169, 20195, 30005, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41170, 20195, 30006, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41171, 20196, 30004, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41172, 20196, 30005, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41173, 20196, 30006, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41174, 20196, 30004, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41175, 20196, 30005, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41176, 20196, 30006, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41177, 20197, 30004, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41178, 20197, 30005, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41179, 20197, 30006, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41180, 20197, 30004, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41181, 20197, 30005, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41182, 20197, 30006, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41183, 20198, 30004, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41184, 20198, 30005, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41185, 20198, 30006, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41186, 20198, 30004, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41187, 20198, 30005, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41188, 20198, 30006, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41189, 20199, 30004, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41190, 20199, 30005, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41191, 20199, 30006, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41192, 20199, 30004, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41193, 20199, 30005, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41194, 20199, 30006, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41195, 20200, 30004, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41196, 20200, 30005, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41197, 20200, 30006, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41198, 20200, 30004, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41199, 20200, 30005, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41200, 20200, 30006, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41201, 20201, 30004, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41202, 20201, 30005, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41203, 20201, 30006, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41204, 20201, 30004, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41205, 20201, 30005, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41206, 20201, 30006, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41207, 20202, 30004, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41208, 20202, 30005, 1, 3.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41209, 20202, 30006, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41210, 20202, 30004, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41211, 20202, 30005, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41212, 20202, 30006, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41213, 20203, 30004, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41214, 20203, 30005, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41215, 20203, 30006, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41216, 20203, 30004, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41217, 20203, 30005, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41218, 20203, 30006, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41219, 20204, 30004, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41220, 20204, 30005, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41221, 20204, 30006, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41222, 20204, 30004, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41223, 20204, 30005, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41224, 20204, 30006, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41225, 20205, 30007, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41226, 20205, 30008, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41227, 20205, 30009, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41228, 20206, 30007, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41229, 20206, 30008, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41230, 20206, 30009, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41231, 20206, 30007, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41232, 20206, 30008, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41233, 20206, 30009, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41234, 20207, 30007, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41235, 20207, 30008, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41236, 20207, 30009, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41237, 20207, 30007, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41238, 20207, 30008, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41239, 20207, 30009, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41240, 20208, 30007, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41241, 20208, 30008, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41242, 20208, 30009, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41243, 20208, 30007, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41244, 20208, 30008, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41245, 20208, 30009, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41246, 20209, 30007, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41247, 20209, 30008, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41248, 20209, 30009, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41249, 20209, 30007, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41250, 20209, 30008, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41251, 20209, 30009, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41252, 20210, 30007, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41253, 20210, 30008, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41254, 20210, 30009, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41255, 20210, 30007, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41256, 20210, 30008, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41257, 20210, 30009, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41258, 20211, 30007, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41259, 20211, 30008, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41260, 20211, 30009, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41261, 20211, 30007, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41262, 20211, 30008, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41263, 20211, 30009, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41264, 20212, 30007, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41265, 20212, 30008, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41266, 20212, 30009, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41267, 20212, 30007, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41268, 20212, 30008, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41269, 20212, 30009, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41270, 20213, 30007, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41271, 20213, 30008, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41272, 20213, 30009, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41273, 20213, 30007, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41274, 20213, 30008, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41275, 20213, 30009, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41276, 20214, 30007, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41277, 20214, 30008, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41278, 20214, 30009, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41279, 20214, 30007, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41280, 20214, 30008, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41281, 20214, 30009, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41282, 20215, 30007, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41283, 20215, 30008, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41284, 20215, 30009, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41285, 20215, 30007, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41286, 20215, 30008, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41287, 20215, 30009, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41288, 20216, 30007, 1, 1.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41289, 20216, 30008, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41290, 20216, 30009, 1, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41291, 20216, 30007, 2, 1.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41292, 20216, 30008, 2, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41293, 20216, 30009, 2, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41294, 20217, 30007, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41295, 20217, 30008, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41296, 20217, 30009, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41297, 20217, 30007, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41298, 20217, 30008, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41299, 20217, 30009, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41300, 20218, 30007, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41301, 20218, 30008, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41302, 20218, 30009, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41303, 20218, 30007, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41304, 20218, 30008, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41305, 20218, 30009, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41306, 20219, 30007, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41307, 20219, 30008, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41308, 20219, 30009, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41309, 20219, 30007, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41310, 20219, 30008, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41311, 20219, 30009, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41312, 20220, 30010, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41313, 20220, 30011, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41314, 20220, 30012, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41315, 20220, 30010, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41316, 20220, 30011, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41317, 20220, 30012, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41318, 20221, 30010, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41319, 20221, 30011, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41320, 20221, 30012, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41321, 20221, 30010, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41322, 20221, 30011, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41323, 20221, 30012, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41324, 20222, 30010, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41325, 20222, 30011, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41326, 20222, 30012, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41327, 20222, 30010, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41328, 20222, 30011, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41329, 20222, 30012, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41330, 20223, 30010, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41331, 20223, 30011, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41332, 20223, 30012, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41333, 20223, 30010, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41334, 20223, 30011, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41335, 20223, 30012, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41336, 20224, 30010, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41337, 20224, 30011, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41338, 20224, 30012, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41339, 20224, 30010, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41340, 20224, 30011, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41341, 20224, 30012, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41342, 20225, 30010, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41343, 20225, 30011, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41344, 20225, 30012, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41345, 20225, 30010, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41346, 20225, 30011, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41347, 20225, 30012, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41348, 20226, 30010, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41349, 20226, 30011, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41350, 20226, 30012, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41351, 20226, 30010, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41352, 20226, 30011, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41353, 20226, 30012, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41354, 20227, 30010, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41355, 20227, 30011, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41356, 20227, 30012, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41357, 20227, 30010, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41358, 20227, 30011, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41359, 20227, 30012, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41360, 20228, 30010, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41361, 20228, 30011, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41362, 20228, 30012, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41363, 20228, 30010, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41364, 20228, 30011, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41365, 20228, 30012, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41366, 20229, 30010, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41367, 20229, 30011, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41368, 20229, 30012, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41369, 20229, 30010, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41370, 20229, 30011, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41371, 20229, 30012, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41372, 20230, 30010, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41373, 20230, 30011, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41374, 20230, 30012, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41375, 20230, 30010, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41376, 20230, 30011, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41377, 20230, 30012, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41378, 20231, 30010, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41379, 20231, 30011, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41380, 20231, 30012, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41381, 20231, 30010, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41382, 20231, 30011, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41383, 20231, 30012, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41384, 20232, 30010, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41385, 20232, 30011, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41386, 20232, 30012, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41387, 20232, 30010, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41388, 20232, 30011, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41389, 20232, 30012, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41390, 20233, 30010, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41391, 20233, 30011, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41392, 20233, 30012, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41393, 20233, 30010, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41394, 20233, 30011, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41395, 20233, 30012, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41396, 20234, 30010, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41397, 20234, 30011, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41398, 20234, 30012, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41399, 20234, 30010, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41400, 20234, 30011, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41401, 20234, 30012, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41402, 20235, 30010, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41403, 20235, 30011, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41404, 20235, 30012, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41405, 20235, 30010, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41406, 20235, 30011, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41407, 20235, 30012, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41408, 20236, 30013, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41409, 20236, 30014, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41410, 20236, 30015, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41411, 20236, 30013, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41412, 20236, 30014, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41413, 20236, 30015, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41414, 20237, 30013, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41415, 20237, 30014, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41416, 20237, 30015, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41417, 20237, 30013, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41418, 20237, 30014, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41419, 20237, 30015, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41420, 20238, 30013, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41421, 20238, 30014, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41422, 20238, 30015, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41423, 20238, 30013, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41424, 20238, 30014, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41425, 20238, 30015, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41426, 20239, 30013, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41427, 20239, 30014, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41428, 20239, 30015, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41429, 20239, 30013, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41430, 20239, 30014, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41431, 20239, 30015, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41432, 20240, 30013, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41433, 20240, 30014, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41434, 20240, 30015, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41435, 20240, 30013, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41436, 20240, 30014, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41437, 20240, 30015, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41438, 20241, 30013, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41439, 20241, 30014, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41440, 20241, 30015, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41441, 20241, 30013, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41442, 20241, 30014, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41443, 20241, 30015, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41444, 20242, 30013, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41445, 20242, 30014, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41446, 20242, 30015, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41447, 20242, 30013, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41448, 20242, 30014, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41449, 20242, 30015, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41450, 20243, 30013, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41451, 20243, 30014, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41452, 20243, 30015, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41453, 20243, 30013, 2, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41454, 20243, 30014, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41455, 20243, 30015, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41456, 20244, 30013, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41457, 20244, 30014, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41458, 20244, 30015, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41459, 20244, 30013, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41460, 20244, 30014, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41461, 20244, 30015, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41462, 20245, 30013, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41463, 20245, 30014, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41464, 20245, 30015, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41465, 20245, 30013, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41466, 20245, 30014, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41467, 20245, 30015, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41468, 20246, 30013, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41469, 20246, 30014, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41470, 20246, 30015, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41471, 20246, 30013, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41472, 20246, 30014, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41473, 20246, 30015, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41474, 20247, 30013, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41475, 20247, 30014, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41476, 20247, 30015, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41477, 20247, 30013, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41478, 20247, 30014, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41479, 20247, 30015, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41480, 20248, 30013, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41481, 20248, 30014, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41482, 20248, 30015, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41483, 20248, 30013, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41484, 20248, 30014, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41485, 20248, 30015, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41486, 20249, 30016, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41487, 20249, 30017, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41488, 20249, 30018, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41489, 20249, 30016, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41490, 20249, 30017, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41491, 20249, 30018, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41492, 20250, 30016, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41493, 20250, 30017, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41494, 20250, 30018, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41495, 20250, 30016, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41496, 20250, 30017, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41497, 20250, 30018, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41498, 20251, 30016, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41499, 20251, 30017, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41500, 20251, 30018, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41501, 20251, 30016, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41502, 20251, 30017, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41503, 20251, 30018, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41504, 20252, 30016, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41505, 20252, 30017, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41506, 20252, 30018, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41507, 20252, 30016, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41508, 20252, 30017, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41509, 20252, 30018, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41510, 20253, 30016, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41511, 20253, 30017, 1, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41512, 20253, 30018, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41513, 20253, 30016, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41514, 20253, 30017, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41515, 20253, 30018, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41516, 20254, 30016, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41517, 20254, 30017, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41518, 20254, 30018, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41519, 20254, 30016, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41520, 20254, 30017, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41521, 20254, 30018, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41522, 20255, 30016, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41523, 20255, 30017, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41524, 20255, 30018, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41525, 20255, 30016, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41526, 20255, 30017, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41527, 20255, 30018, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41528, 20256, 30016, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41529, 20256, 30017, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41530, 20256, 30018, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41531, 20256, 30016, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41532, 20256, 30017, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41533, 20256, 30018, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41534, 20257, 30016, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41535, 20257, 30017, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41536, 20257, 30018, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41537, 20257, 30016, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41538, 20257, 30017, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41539, 20257, 30018, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41540, 20258, 30016, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41541, 20258, 30017, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41542, 20258, 30018, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41543, 20258, 30016, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41544, 20258, 30017, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41545, 20258, 30018, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41546, 20259, 30016, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41547, 20259, 30017, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41548, 20259, 30018, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41549, 20259, 30016, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41550, 20259, 30017, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41551, 20259, 30018, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41552, 20260, 30016, 1, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41553, 20260, 30017, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41554, 20260, 30018, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41555, 20260, 30016, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41556, 20260, 30017, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41557, 20260, 30018, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41558, 20261, 30016, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41559, 20261, 30017, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41560, 20261, 30018, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41561, 20261, 30016, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41562, 20261, 30017, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41563, 20261, 30018, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41564, 20262, 30016, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41565, 20262, 30017, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41566, 20262, 30018, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41567, 20262, 30016, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41568, 20262, 30017, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41569, 20262, 30018, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41570, 20263, 30016, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41571, 20263, 30017, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41572, 20263, 30018, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41573, 20263, 30016, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41574, 20263, 30017, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41575, 20263, 30018, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41576, 20264, 30016, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41577, 20264, 30017, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41578, 20264, 30018, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41579, 20264, 30016, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41580, 20264, 30017, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41581, 20264, 30018, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41582, 20265, 30019, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41583, 20265, 30020, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41584, 20265, 30021, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41585, 20265, 30019, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41586, 20265, 30020, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41587, 20265, 30021, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41588, 20266, 30019, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41589, 20266, 30020, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41590, 20266, 30021, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41591, 20266, 30019, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41592, 20266, 30020, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41593, 20266, 30021, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41594, 20267, 30019, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41595, 20267, 30020, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41596, 20267, 30021, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41597, 20267, 30019, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41598, 20267, 30020, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41599, 20267, 30021, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41600, 20268, 30019, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41601, 20268, 30020, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41602, 20268, 30021, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41603, 20268, 30019, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41604, 20268, 30020, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41605, 20268, 30021, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41606, 20269, 30019, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41607, 20269, 30020, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41608, 20269, 30021, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41609, 20269, 30019, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41610, 20269, 30020, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41611, 20269, 30021, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41612, 20270, 30019, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41613, 20270, 30020, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41614, 20270, 30021, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41615, 20270, 30019, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41616, 20270, 30020, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41617, 20270, 30021, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41618, 20271, 30019, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41619, 20271, 30020, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41620, 20271, 30021, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41621, 20271, 30019, 2, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41622, 20271, 30020, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41623, 20271, 30021, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41624, 20272, 30019, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41625, 20272, 30020, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41626, 20272, 30021, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41627, 20272, 30019, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41628, 20272, 30020, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41629, 20272, 30021, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41630, 20273, 30019, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41631, 20273, 30020, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41632, 20273, 30021, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41633, 20273, 30019, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41634, 20273, 30020, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41635, 20273, 30021, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41636, 20274, 30019, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41637, 20274, 30020, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41638, 20274, 30021, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41639, 20274, 30019, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41640, 20274, 30020, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41641, 20274, 30021, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41642, 20275, 30019, 1, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41643, 20275, 30020, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41644, 20275, 30021, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41645, 20275, 30019, 2, 6.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41646, 20275, 30020, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41647, 20275, 30021, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41648, 20276, 30019, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41649, 20276, 30020, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41650, 20276, 30021, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41651, 20276, 30019, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41652, 20276, 30020, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41653, 20276, 30021, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41654, 20277, 30019, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41655, 20277, 30020, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41656, 20277, 30021, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41657, 20277, 30019, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41658, 20277, 30020, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41659, 20277, 30021, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41660, 20278, 30019, 1, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41661, 20278, 30020, 1, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41662, 20278, 30021, 1, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41663, 20278, 30019, 2, 2.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41664, 20278, 30020, 2, 2.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41665, 20278, 30021, 2, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41666, 20279, 30022, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41667, 20279, 30023, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41668, 20279, 30024, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41669, 20279, 30022, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41670, 20279, 30023, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41671, 20279, 30024, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41672, 20280, 30022, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41673, 20280, 30023, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41674, 20280, 30024, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41675, 20280, 30022, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41676, 20280, 30023, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41677, 20280, 30024, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41678, 20281, 30022, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41679, 20281, 30023, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41680, 20281, 30024, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41681, 20281, 30022, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41682, 20281, 30023, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41683, 20281, 30024, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41684, 20282, 30022, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41685, 20282, 30023, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41686, 20282, 30024, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41687, 20282, 30022, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41688, 20282, 30023, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41689, 20282, 30024, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41690, 20283, 30022, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41691, 20283, 30023, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41692, 20283, 30024, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41693, 20283, 30022, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41694, 20283, 30023, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41695, 20283, 30024, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41696, 20284, 30022, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41697, 20284, 30023, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41698, 20284, 30024, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41699, 20284, 30022, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41700, 20284, 30023, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41701, 20284, 30024, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41702, 20285, 30022, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41703, 20285, 30023, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41704, 20285, 30024, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41705, 20285, 30022, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41706, 20285, 30023, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41707, 20285, 30024, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41708, 20286, 30022, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41709, 20286, 30023, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41710, 20286, 30024, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41711, 20286, 30022, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41712, 20286, 30023, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41713, 20286, 30024, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41714, 20287, 30022, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41715, 20287, 30023, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41716, 20287, 30024, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41717, 20287, 30022, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41718, 20287, 30023, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41719, 20287, 30024, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41720, 20288, 30022, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41721, 20288, 30023, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41722, 20288, 30024, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41723, 20288, 30022, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41724, 20288, 30023, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41725, 20288, 30024, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41726, 20289, 30022, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41727, 20289, 30023, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41728, 20289, 30024, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41729, 20289, 30022, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41730, 20289, 30023, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41731, 20289, 30024, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41732, 20290, 30022, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41733, 20290, 30023, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41734, 20290, 30024, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41735, 20290, 30022, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41736, 20290, 30023, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41737, 20290, 30024, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41738, 20291, 30022, 1, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41739, 20291, 30023, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41740, 20291, 30024, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41741, 20291, 30022, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41742, 20291, 30023, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41743, 20291, 30024, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41744, 20292, 30022, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41745, 20292, 30023, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41746, 20292, 30024, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41747, 20292, 30022, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41748, 20292, 30023, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41749, 20292, 30024, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41750, 20293, 30025, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41751, 20293, 30026, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41752, 20293, 30027, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41753, 20293, 30025, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41754, 20293, 30026, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41755, 20293, 30027, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41756, 20294, 30025, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41757, 20294, 30026, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41758, 20294, 30027, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41759, 20294, 30025, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41760, 20294, 30026, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41761, 20294, 30027, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41762, 20295, 30025, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41763, 20295, 30026, 1, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41764, 20295, 30027, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41765, 20295, 30025, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41766, 20295, 30026, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41767, 20295, 30027, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41768, 20296, 30025, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41769, 20296, 30026, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41770, 20296, 30027, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41771, 20296, 30025, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41772, 20296, 30026, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41773, 20296, 30027, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41774, 20297, 30025, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41775, 20297, 30026, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41776, 20297, 30027, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41777, 20297, 30025, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41778, 20297, 30026, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41779, 20297, 30027, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41780, 20298, 30025, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41781, 20298, 30026, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41782, 20298, 30027, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41783, 20298, 30025, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41784, 20298, 30026, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41785, 20298, 30027, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41786, 20299, 30025, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41787, 20299, 30026, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41788, 20299, 30027, 1, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41789, 20300, 30025, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41790, 20300, 30026, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41791, 20300, 30027, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41792, 20300, 30025, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41793, 20300, 30026, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41794, 20300, 30027, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41795, 20301, 30025, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41796, 20301, 30026, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41797, 20301, 30027, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41798, 20301, 30025, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41799, 20301, 30026, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41800, 20301, 30027, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41801, 20302, 30025, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41802, 20302, 30026, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41803, 20302, 30027, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41804, 20302, 30025, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41805, 20302, 30026, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41806, 20302, 30027, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41807, 20303, 30025, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41808, 20303, 30026, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41809, 20303, 30027, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41810, 20304, 30025, 1, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41811, 20304, 30026, 1, 2.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41812, 20304, 30027, 1, 2.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41813, 20304, 30025, 2, 2.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41814, 20304, 30026, 2, 2.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41815, 20304, 30027, 2, 2.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41816, 20305, 30025, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41817, 20305, 30026, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41818, 20305, 30027, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41819, 20305, 30025, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41820, 20305, 30026, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41821, 20305, 30027, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41822, 20306, 30025, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41823, 20306, 30026, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41824, 20306, 30027, 1, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41825, 20306, 30025, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41826, 20306, 30026, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41827, 20306, 30027, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41828, 20307, 30025, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41829, 20307, 30026, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41830, 20307, 30027, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41831, 20307, 30025, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41832, 20307, 30026, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41833, 20307, 30027, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41834, 20308, 30028, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41835, 20308, 30029, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41836, 20308, 30030, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41837, 20308, 30028, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41838, 20308, 30029, 2, 2.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41839, 20308, 30030, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41840, 20309, 30028, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41841, 20309, 30029, 1, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41842, 20309, 30030, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41843, 20309, 30028, 2, 6.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41844, 20309, 30029, 2, 6.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41845, 20309, 30030, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41846, 20310, 30028, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41847, 20310, 30029, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41848, 20310, 30030, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41849, 20310, 30028, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41850, 20310, 30029, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41851, 20310, 30030, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41852, 20311, 30028, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41853, 20311, 30029, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41854, 20311, 30030, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41855, 20311, 30028, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41856, 20311, 30029, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41857, 20311, 30030, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41858, 20312, 30028, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41859, 20312, 30029, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41860, 20312, 30030, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41861, 20312, 30028, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41862, 20312, 30029, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41863, 20312, 30030, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41864, 20313, 30028, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41865, 20313, 30029, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41866, 20313, 30030, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41867, 20313, 30028, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41868, 20313, 30029, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41869, 20313, 30030, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41870, 20314, 30028, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41871, 20314, 30029, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41872, 20314, 30030, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41873, 20314, 30028, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41874, 20314, 30029, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41875, 20314, 30030, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41876, 20315, 30028, 1, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41877, 20315, 30029, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41878, 20315, 30030, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41879, 20315, 30028, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41880, 20315, 30029, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41881, 20315, 30030, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41882, 20316, 30028, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41883, 20316, 30029, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41884, 20316, 30030, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41885, 20316, 30028, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41886, 20316, 30029, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41887, 20316, 30030, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41888, 20317, 30028, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41889, 20317, 30029, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41890, 20317, 30030, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41891, 20317, 30028, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41892, 20317, 30029, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41893, 20317, 30030, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41894, 20318, 30028, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41895, 20318, 30029, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41896, 20318, 30030, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41897, 20318, 30028, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41898, 20318, 30029, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41899, 20318, 30030, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41900, 20319, 30028, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41901, 20319, 30029, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41902, 20319, 30030, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41903, 20319, 30028, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41904, 20319, 30029, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41905, 20319, 30030, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41906, 20320, 30028, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41907, 20320, 30029, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41908, 20320, 30030, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41909, 20320, 30028, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41910, 20320, 30029, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41911, 20320, 30030, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41912, 20321, 30028, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41913, 20321, 30029, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41914, 20321, 30030, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41915, 20321, 30028, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41916, 20321, 30029, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41917, 20321, 30030, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41918, 20322, 30028, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41919, 20322, 30029, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41920, 20322, 30030, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41921, 20322, 30028, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41922, 20322, 30029, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41923, 20322, 30030, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41924, 20323, 30028, 1, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41925, 20323, 30029, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41926, 20323, 30030, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41927, 20323, 30028, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41928, 20323, 30029, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41929, 20323, 30030, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41930, 20324, 30031, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41931, 20324, 30032, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41932, 20324, 30033, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41933, 20324, 30031, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41934, 20324, 30032, 2, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41935, 20324, 30033, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41936, 20325, 30031, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41937, 20325, 30032, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41938, 20325, 30033, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41939, 20325, 30031, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41940, 20325, 30032, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41941, 20325, 30033, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41942, 20326, 30031, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41943, 20326, 30032, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41944, 20326, 30033, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41945, 20326, 30031, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41946, 20326, 30032, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41947, 20326, 30033, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41948, 20327, 30031, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41949, 20327, 30032, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41950, 20327, 30033, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41951, 20327, 30031, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41952, 20327, 30032, 2, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41953, 20327, 30033, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41954, 20328, 30031, 1, 3.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41955, 20328, 30032, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41956, 20328, 30033, 1, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41957, 20328, 30031, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41958, 20328, 30032, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41959, 20328, 30033, 2, 3.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41960, 20329, 30031, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41961, 20329, 30032, 1, 2.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41962, 20329, 30033, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41963, 20329, 30031, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41964, 20329, 30032, 2, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41965, 20329, 30033, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41966, 20330, 30031, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41967, 20330, 30032, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41968, 20330, 30033, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41969, 20330, 30031, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41970, 20330, 30032, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41971, 20330, 30033, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41972, 20331, 30031, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41973, 20331, 30032, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41974, 20331, 30033, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41975, 20331, 30031, 2, 6.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41976, 20331, 30032, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41977, 20331, 30033, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41978, 20332, 30031, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41979, 20332, 30032, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41980, 20332, 30033, 1, 4.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41981, 20332, 30031, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41982, 20332, 30032, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41983, 20332, 30033, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41984, 20333, 30031, 1, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41985, 20333, 30032, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41986, 20333, 30033, 1, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41987, 20333, 30031, 2, 6.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41988, 20333, 30032, 2, 6.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41989, 20333, 30033, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41990, 20334, 30031, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41991, 20334, 30032, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41992, 20334, 30033, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41993, 20334, 30031, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41994, 20334, 30032, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41995, 20334, 30033, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41996, 20335, 30031, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41997, 20335, 30032, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41998, 20335, 30033, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (41999, 20335, 30031, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42000, 20335, 30032, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42001, 20335, 30033, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42002, 20336, 30031, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42003, 20336, 30032, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42004, 20336, 30033, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42005, 20336, 30031, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42006, 20336, 30032, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42007, 20336, 30033, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42008, 20337, 30031, 1, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42009, 20337, 30032, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42010, 20337, 30033, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42011, 20337, 30031, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42012, 20337, 30032, 2, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42013, 20337, 30033, 2, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42014, 20338, 30034, 1, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42015, 20338, 30035, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42016, 20338, 30036, 1, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42017, 20338, 30034, 2, 7.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42018, 20338, 30035, 2, 6.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42019, 20338, 30036, 2, 6.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42020, 20339, 30034, 1, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42021, 20339, 30035, 1, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42022, 20339, 30036, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42023, 20339, 30034, 2, 4.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42024, 20339, 30035, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42025, 20339, 30036, 2, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42026, 20340, 30034, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42027, 20340, 30035, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42028, 20340, 30036, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42029, 20340, 30034, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42030, 20340, 30035, 2, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42031, 20340, 30036, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42032, 20341, 30034, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42033, 20341, 30035, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42034, 20341, 30036, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42035, 20341, 30034, 2, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42036, 20341, 30035, 2, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42037, 20341, 30036, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42038, 20342, 30034, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42039, 20342, 30035, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42040, 20342, 30036, 1, 5.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42041, 20342, 30034, 2, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42042, 20342, 30035, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42043, 20342, 30036, 2, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42044, 20343, 30034, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42045, 20343, 30035, 1, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42046, 20343, 30036, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42047, 20343, 30034, 2, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42048, 20343, 30035, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42049, 20343, 30036, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42050, 20344, 30034, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42051, 20344, 30035, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42052, 20344, 30036, 1, 3.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42053, 20344, 30034, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42054, 20344, 30035, 2, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42055, 20344, 30036, 2, 3.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42056, 20345, 30034, 1, 3.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42057, 20345, 30035, 1, 3.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42058, 20345, 30036, 1, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42059, 20345, 30034, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42060, 20345, 30035, 2, 3.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42061, 20345, 30036, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42062, 20346, 30034, 1, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42063, 20346, 30035, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42064, 20346, 30036, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42065, 20346, 30034, 2, 3.9);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42066, 20346, 30035, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42067, 20346, 30036, 2, 3.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42068, 20347, 30034, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42069, 20347, 30035, 1, 4.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42070, 20347, 30036, 1, 4.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42071, 20347, 30034, 2, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42072, 20347, 30035, 2, 4.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42073, 20347, 30036, 2, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42074, 20348, 30034, 1, 4.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42075, 20348, 30035, 1, 4.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42076, 20348, 30036, 1, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42077, 20348, 30034, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42078, 20348, 30035, 2, 4.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42079, 20348, 30036, 2, 4.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42080, 20349, 30034, 1, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42081, 20349, 30035, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42082, 20349, 30036, 1, 5.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42083, 20349, 30034, 2, 6.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42084, 20349, 30035, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42085, 20349, 30036, 2, 6.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42086, 20350, 30034, 1, 5.7);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42087, 20350, 30035, 1, 5.6);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42088, 20350, 30036, 1, 5.4);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42089, 20350, 30034, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42090, 20350, 30035, 2, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42091, 20350, 30036, 2, 5.2);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42092, 20351, 30034, 1, 4.8);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42093, 20351, 30035, 1, 5.3);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42094, 20351, 30036, 1, 5.1);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42095, 20351, 30034, 2, 5.0);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42096, 20351, 30035, 2, 5.5);

INSERT INTO RENDIMIENTO_ACADEMICO (id_rendimiento, id_matricula, id_asignatura, semestre, promedio)
VALUES (42097, 20351, 30036, 2, 5.5);

/* ============================================================
   INSERTS - DIAGNOSTICO_ESTUDIANTE
   ============================================================ */

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50001, 20001, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50002, 20001, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50003, 20002, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50004, 20002, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50005, 20003, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50006, 20003, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50007, 20004, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50008, 20004, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50009, 20005, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50010, 20005, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50011, 20006, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50012, 20006, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50013, 20007, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50014, 20007, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50015, 20008, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50016, 20008, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50017, 20009, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50018, 20009, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50019, 20010, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50020, 20010, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50021, 20011, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50022, 20011, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50023, 20012, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50024, 20012, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50025, 20013, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50026, 20013, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50027, 20014, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50028, 20014, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50029, 20015, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50030, 20015, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50031, 20016, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50032, 20016, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50033, 20017, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50034, 20017, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50035, 20018, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50036, 20018, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50037, 20019, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50038, 20019, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50039, 20020, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50040, 20020, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50041, 20021, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50042, 20021, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50043, 20022, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50044, 20022, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50045, 20023, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50046, 20023, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50047, 20024, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50048, 20024, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50049, 20025, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50050, 20025, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50051, 20026, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50052, 20026, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50053, 20027, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50054, 20027, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50055, 20028, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50056, 20028, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50057, 20029, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50058, 20029, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50059, 20030, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50060, 20030, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50061, 20031, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50062, 20031, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50063, 20032, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50064, 20032, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50065, 20033, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50066, 20033, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50067, 20034, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50068, 20034, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50069, 20035, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50070, 20035, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50071, 20036, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50072, 20036, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50073, 20037, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50074, 20037, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50075, 20038, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50076, 20038, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50077, 20039, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50078, 20039, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50079, 20040, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50080, 20040, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50081, 20041, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50082, 20041, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50083, 20042, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50084, 20042, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50085, 20043, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50086, 20043, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50087, 20044, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50088, 20044, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50089, 20045, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50090, 20045, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50091, 20046, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50092, 20046, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50093, 20047, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50094, 20047, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50095, 20048, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50096, 20048, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50097, 20049, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50098, 20049, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50099, 20050, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50100, 20050, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50101, 20051, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50102, 20051, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50103, 20052, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50104, 20052, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50105, 20053, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50106, 20053, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50107, 20054, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50108, 20054, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50109, 20055, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50110, 20055, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50111, 20056, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50112, 20056, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50113, 20057, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50114, 20057, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50115, 20058, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50116, 20058, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50117, 20059, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50118, 20059, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50119, 20060, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50120, 20060, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50121, 20061, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50122, 20061, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50123, 20062, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50124, 20062, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50125, 20063, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50126, 20063, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50127, 20064, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50128, 20064, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50129, 20065, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50130, 20065, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50131, 20066, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50132, 20066, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50133, 20067, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50134, 20067, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50135, 20068, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50136, 20068, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50137, 20069, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50138, 20069, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50139, 20070, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50140, 20070, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50141, 20071, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50142, 20071, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50143, 20072, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50144, 20072, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50145, 20073, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50146, 20073, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50147, 20074, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50148, 20074, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50149, 20075, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50150, 20075, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50151, 20076, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50152, 20076, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50153, 20077, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50154, 20077, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50155, 20078, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50156, 20078, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50157, 20079, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50158, 20079, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50159, 20080, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50160, 20080, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50161, 20081, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50162, 20081, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50163, 20082, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50164, 20082, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50165, 20083, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50166, 20083, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50167, 20084, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50168, 20084, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50169, 20085, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50170, 20085, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50171, 20086, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50172, 20086, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50173, 20087, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50174, 20087, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50175, 20088, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50176, 20088, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50177, 20089, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50178, 20089, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50179, 20090, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50180, 20090, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50181, 20091, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50182, 20091, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50183, 20092, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50184, 20092, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50185, 20093, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50186, 20093, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50187, 20094, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50188, 20094, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50189, 20095, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50190, 20095, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50191, 20096, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50192, 20096, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50193, 20097, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50194, 20097, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50195, 20098, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50196, 20098, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50197, 20099, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50198, 20099, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50199, 20100, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50200, 20100, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50201, 20101, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50202, 20101, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50203, 20102, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50204, 20102, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50205, 20103, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50206, 20103, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50207, 20104, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50208, 20104, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50209, 20105, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50210, 20105, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50211, 20106, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50212, 20106, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50213, 20107, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50214, 20107, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50215, 20108, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50216, 20108, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50217, 20109, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50218, 20109, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50219, 20110, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50220, 20110, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50221, 20111, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50222, 20111, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50223, 20112, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50224, 20112, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50225, 20113, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50226, 20113, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50227, 20114, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50228, 20114, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50229, 20115, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50230, 20115, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50231, 20116, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50232, 20116, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50233, 20117, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50234, 20117, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50235, 20118, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50236, 20118, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50237, 20119, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50238, 20119, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50239, 20120, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50240, 20120, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50241, 20121, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50242, 20121, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50243, 20122, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50244, 20122, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50245, 20123, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50246, 20123, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50247, 20124, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50248, 20124, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50249, 20125, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50250, 20125, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50251, 20126, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50252, 20126, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50253, 20127, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50254, 20127, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50255, 20128, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50256, 20128, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50257, 20129, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50258, 20129, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50259, 20130, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50260, 20130, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50261, 20131, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50262, 20131, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50263, 20132, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50264, 20132, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50265, 20133, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50266, 20133, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50267, 20134, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50268, 20134, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50269, 20135, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50270, 20135, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50271, 20136, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50272, 20136, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50273, 20137, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50274, 20137, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50275, 20138, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50276, 20138, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50277, 20139, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50278, 20139, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50279, 20140, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50280, 20140, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50281, 20141, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50282, 20141, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50283, 20142, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50284, 20142, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50285, 20143, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50286, 20143, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50287, 20144, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50288, 20144, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50289, 20145, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50290, 20145, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50291, 20146, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50292, 20146, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50293, 20147, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50294, 20147, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50295, 20148, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50296, 20148, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50297, 20149, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50298, 20149, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50299, 20150, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50300, 20150, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50301, 20151, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50302, 20151, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50303, 20152, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50304, 20152, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50305, 20153, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50306, 20153, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50307, 20154, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50308, 20154, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50309, 20155, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50310, 20155, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50311, 20156, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50312, 20156, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50313, 20157, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50314, 20157, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50315, 20158, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50316, 20158, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50317, 20159, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50318, 20159, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50319, 20160, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50320, 20160, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50321, 20161, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50322, 20161, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50323, 20162, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50324, 20162, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50325, 20163, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50326, 20163, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50327, 20164, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50328, 20164, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50329, 20165, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50330, 20165, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50331, 20166, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50332, 20166, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50333, 20167, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50334, 20167, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50335, 20168, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50336, 20168, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50337, 20169, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50338, 20169, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50339, 20170, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50340, 20170, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50341, 20171, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50342, 20171, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50343, 20172, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50344, 20172, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50345, 20173, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50346, 20173, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50347, 20174, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50348, 20174, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50349, 20175, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50350, 20175, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50351, 20176, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50352, 20176, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50353, 20177, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50354, 20177, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50355, 20178, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50356, 20178, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50357, 20179, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50358, 20179, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50359, 20180, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50360, 20180, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50361, 20181, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50362, 20181, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50363, 20182, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50364, 20182, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50365, 20183, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50366, 20183, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50367, 20184, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50368, 20184, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50369, 20185, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50370, 20185, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50371, 20186, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50372, 20186, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50373, 20187, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50374, 20187, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50375, 20188, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50376, 20188, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50377, 20189, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50378, 20189, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50379, 20190, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50380, 20190, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50381, 20191, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50382, 20191, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50383, 20192, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50384, 20192, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50385, 20193, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50386, 20193, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50387, 20194, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50388, 20194, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50389, 20195, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50390, 20195, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50391, 20196, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50392, 20196, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50393, 20197, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50394, 20197, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50395, 20198, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50396, 20198, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50397, 20199, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50398, 20199, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50399, 20200, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50400, 20200, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50401, 20201, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50402, 20201, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50403, 20202, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50404, 20202, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50405, 20203, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50406, 20203, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50407, 20204, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50408, 20204, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50409, 20205, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50410, 20206, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50411, 20206, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50412, 20207, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50413, 20207, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50414, 20208, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50415, 20208, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50416, 20209, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50417, 20209, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50418, 20210, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50419, 20210, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50420, 20211, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50421, 20211, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50422, 20212, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50423, 20212, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50424, 20213, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50425, 20213, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50426, 20214, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50427, 20214, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50428, 20215, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50429, 20215, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50430, 20216, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50431, 20216, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50432, 20217, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50433, 20217, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50434, 20218, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50435, 20218, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50436, 20219, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50437, 20219, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50438, 20220, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50439, 20220, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50440, 20221, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50441, 20221, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50442, 20222, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50443, 20222, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50444, 20223, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50445, 20223, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50446, 20224, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50447, 20224, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50448, 20225, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50449, 20225, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50450, 20226, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50451, 20226, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50452, 20227, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50453, 20227, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50454, 20228, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50455, 20228, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50456, 20229, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50457, 20229, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50458, 20230, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50459, 20230, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50460, 20231, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50461, 20231, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50462, 20232, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50463, 20232, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50464, 20233, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50465, 20233, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50466, 20234, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50467, 20234, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50468, 20235, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50469, 20235, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50470, 20236, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50471, 20236, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50472, 20237, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50473, 20237, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50474, 20238, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50475, 20238, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50476, 20239, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50477, 20239, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50478, 20240, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50479, 20240, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50480, 20241, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50481, 20241, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50482, 20242, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50483, 20242, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50484, 20243, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50485, 20243, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50486, 20244, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50487, 20244, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50488, 20245, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50489, 20245, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50490, 20246, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50491, 20246, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50492, 20247, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50493, 20247, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50494, 20248, 1, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50495, 20248, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50496, 20249, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50497, 20249, 2, 'ALTO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50498, 20250, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50499, 20250, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50500, 20251, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50501, 20251, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50502, 20252, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50503, 20252, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50504, 20253, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50505, 20253, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50506, 20254, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50507, 20254, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50508, 20255, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50509, 20255, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50510, 20256, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50511, 20256, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50512, 20257, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50513, 20257, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50514, 20258, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50515, 20258, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50516, 20259, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50517, 20259, 2, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50518, 20260, 1, 'ALTO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50519, 20260, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50520, 20261, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50521, 20261, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50522, 20262, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50523, 20262, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50524, 20263, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50525, 20263, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50526, 20264, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50527, 20264, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50528, 20265, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50529, 20265, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50530, 20266, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50531, 20266, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50532, 20267, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50533, 20267, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50534, 20268, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50535, 20268, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50536, 20269, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50537, 20269, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50538, 20270, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50539, 20270, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50540, 20271, 1, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50541, 20271, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50542, 20272, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50543, 20272, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50544, 20273, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50545, 20273, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50546, 20274, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50547, 20274, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50548, 20275, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50549, 20275, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50550, 20276, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50551, 20276, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50552, 20277, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50553, 20277, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50554, 20278, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50555, 20278, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50556, 20279, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50557, 20279, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50558, 20280, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50559, 20280, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50560, 20281, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50561, 20281, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50562, 20282, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50563, 20282, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50564, 20283, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50565, 20283, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50566, 20284, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50567, 20284, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50568, 20285, 1, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50569, 20285, 2, 'ALTO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50570, 20286, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50571, 20286, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50572, 20287, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50573, 20287, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50574, 20288, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50575, 20288, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50576, 20289, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50577, 20289, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50578, 20290, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50579, 20290, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50580, 20291, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50581, 20291, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50582, 20292, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50583, 20292, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50584, 20293, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50585, 20293, 2, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50586, 20294, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50587, 20294, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50588, 20295, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50589, 20295, 2, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50590, 20296, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50591, 20296, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50592, 20297, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50593, 20297, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50594, 20298, 1, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50595, 20298, 2, 'BAJO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50596, 20299, 1, 'BAJO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50597, 20300, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50598, 20300, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50599, 20301, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50600, 20301, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50601, 20302, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50602, 20302, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50603, 20303, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50604, 20304, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50605, 20304, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50606, 20305, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50607, 20305, 2, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50608, 20306, 1, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50609, 20306, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50610, 20307, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50611, 20307, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50612, 20308, 1, 'MEDIO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50613, 20308, 2, 'BAJO', 'BAJO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50614, 20309, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50615, 20309, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50616, 20310, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50617, 20310, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50618, 20311, 1, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50619, 20311, 2, 'ALTO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50620, 20312, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50621, 20312, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50622, 20313, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50623, 20313, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50624, 20314, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50625, 20314, 2, 'BAJO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50626, 20315, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50627, 20315, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50628, 20316, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50629, 20316, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50630, 20317, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50631, 20317, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50632, 20318, 1, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50633, 20318, 2, 'MEDIO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50634, 20319, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50635, 20319, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50636, 20320, 1, 'ALTO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50637, 20320, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50638, 20321, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50639, 20321, 2, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50640, 20322, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50641, 20322, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50642, 20323, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50643, 20323, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50644, 20324, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50645, 20324, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50646, 20325, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50647, 20325, 2, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50648, 20326, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50649, 20326, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50650, 20327, 1, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50651, 20327, 2, 'BAJO', 'ALTO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50652, 20328, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50653, 20328, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50654, 20329, 1, 'MEDIO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50655, 20329, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50656, 20330, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50657, 20330, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50658, 20331, 1, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50659, 20331, 2, 'BAJO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50660, 20332, 1, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50661, 20332, 2, 'ALTO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50662, 20333, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50663, 20333, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50664, 20334, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50665, 20334, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50666, 20335, 1, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50667, 20335, 2, 'MEDIO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50668, 20336, 1, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50669, 20336, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50670, 20337, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50671, 20337, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50672, 20338, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50673, 20338, 2, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50674, 20339, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50675, 20339, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50676, 20340, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50677, 20340, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50678, 20341, 1, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50679, 20341, 2, 'ALTO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50680, 20342, 1, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50681, 20342, 2, 'MEDIO', 'MEDIO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50682, 20343, 1, 'MEDIO', 'ALTO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50683, 20343, 2, 'BAJO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50684, 20344, 1, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50685, 20344, 2, 'BAJO', 'MEDIO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50686, 20345, 1, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50687, 20345, 2, 'MEDIO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50688, 20346, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50689, 20346, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50690, 20347, 1, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50691, 20347, 2, 'ALTO', 'BAJO', 'BAJO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50692, 20348, 1, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50693, 20348, 2, 'ALTO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50694, 20349, 1, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50695, 20349, 2, 'MEDIO', 'BAJO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50696, 20350, 1, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50697, 20350, 2, 'BAJO', 'MEDIO', 'MEDIO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50698, 20351, 1, 'MEDIO', 'ALTO', 'ALTO');

INSERT INTO DIAGNOSTICO_ESTUDIANTE (id_diagnostico, id_matricula, semestre, nivel_apoyo_hogar, nivel_socioeconomico, nivel_acceso_recursos)
VALUES (50699, 20351, 2, 'MEDIO', 'ALTO', 'ALTO');


/* ============================================================
   INSERTS - APOYO_EDUCATIVO
   ============================================================ */

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60001, 30001, 'TUTORIA', 'Tutoria Matematica 1 Basico', 'Tutoria academica para Matematica de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60002, 30001, 'MATERIAL_EDUCATIVO', 'Material Matematica 1 Basico', 'Material complementario para Matematica de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60003, 30002, 'TUTORIA', 'Tutoria Lenguaje 1 Basico', 'Tutoria academica para Lenguaje de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60004, 30002, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 1 Basico', 'Material complementario para Lenguaje de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60005, 30003, 'TUTORIA', 'Tutoria Historia 1 Basico', 'Tutoria academica para Historia de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60006, 30003, 'MATERIAL_EDUCATIVO', 'Material Historia 1 Basico', 'Material complementario para Historia de 1 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60007, 30004, 'TUTORIA', 'Tutoria Matematica 2 Basico', 'Tutoria academica para Matematica de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60008, 30004, 'MATERIAL_EDUCATIVO', 'Material Matematica 2 Basico', 'Material complementario para Matematica de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60009, 30005, 'TUTORIA', 'Tutoria Lenguaje 2 Basico', 'Tutoria academica para Lenguaje de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60010, 30005, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 2 Basico', 'Material complementario para Lenguaje de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60011, 30006, 'TUTORIA', 'Tutoria Historia 2 Basico', 'Tutoria academica para Historia de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60012, 30006, 'MATERIAL_EDUCATIVO', 'Material Historia 2 Basico', 'Material complementario para Historia de 2 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60013, 30007, 'TUTORIA', 'Tutoria Matematica 3 Basico', 'Tutoria academica para Matematica de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60014, 30007, 'MATERIAL_EDUCATIVO', 'Material Matematica 3 Basico', 'Material complementario para Matematica de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60015, 30008, 'TUTORIA', 'Tutoria Lenguaje 3 Basico', 'Tutoria academica para Lenguaje de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60016, 30008, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 3 Basico', 'Material complementario para Lenguaje de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60017, 30009, 'TUTORIA', 'Tutoria Historia 3 Basico', 'Tutoria academica para Historia de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60018, 30009, 'MATERIAL_EDUCATIVO', 'Material Historia 3 Basico', 'Material complementario para Historia de 3 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60019, 30010, 'TUTORIA', 'Tutoria Matematica 4 Basico', 'Tutoria academica para Matematica de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60020, 30010, 'MATERIAL_EDUCATIVO', 'Material Matematica 4 Basico', 'Material complementario para Matematica de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60021, 30011, 'TUTORIA', 'Tutoria Lenguaje 4 Basico', 'Tutoria academica para Lenguaje de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60022, 30011, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 4 Basico', 'Material complementario para Lenguaje de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60023, 30012, 'TUTORIA', 'Tutoria Historia 4 Basico', 'Tutoria academica para Historia de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60024, 30012, 'MATERIAL_EDUCATIVO', 'Material Historia 4 Basico', 'Material complementario para Historia de 4 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60025, 30013, 'TUTORIA', 'Tutoria Matematica 5 Basico', 'Tutoria academica para Matematica de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60026, 30013, 'MATERIAL_EDUCATIVO', 'Material Matematica 5 Basico', 'Material complementario para Matematica de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60027, 30014, 'TUTORIA', 'Tutoria Lenguaje 5 Basico', 'Tutoria academica para Lenguaje de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60028, 30014, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 5 Basico', 'Material complementario para Lenguaje de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60029, 30015, 'TUTORIA', 'Tutoria Historia 5 Basico', 'Tutoria academica para Historia de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60030, 30015, 'MATERIAL_EDUCATIVO', 'Material Historia 5 Basico', 'Material complementario para Historia de 5 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60031, 30016, 'TUTORIA', 'Tutoria Matematica 6 Basico', 'Tutoria academica para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60032, 30016, 'MATERIAL_EDUCATIVO', 'Material Matematica 6 Basico', 'Material complementario para Matematica de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60033, 30017, 'TUTORIA', 'Tutoria Lenguaje 6 Basico', 'Tutoria academica para Lenguaje de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60034, 30017, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 6 Basico', 'Material complementario para Lenguaje de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60035, 30018, 'TUTORIA', 'Tutoria Historia 6 Basico', 'Tutoria academica para Historia de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60036, 30018, 'MATERIAL_EDUCATIVO', 'Material Historia 6 Basico', 'Material complementario para Historia de 6 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60037, 30019, 'TUTORIA', 'Tutoria Matematica 7 Basico', 'Tutoria academica para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60038, 30019, 'MATERIAL_EDUCATIVO', 'Material Matematica 7 Basico', 'Material complementario para Matematica de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60039, 30020, 'TUTORIA', 'Tutoria Lenguaje 7 Basico', 'Tutoria academica para Lenguaje de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60040, 30020, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 7 Basico', 'Material complementario para Lenguaje de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60041, 30021, 'TUTORIA', 'Tutoria Historia 7 Basico', 'Tutoria academica para Historia de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60042, 30021, 'MATERIAL_EDUCATIVO', 'Material Historia 7 Basico', 'Material complementario para Historia de 7 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60043, 30022, 'TUTORIA', 'Tutoria Matematica 8 Basico', 'Tutoria academica para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60044, 30022, 'MATERIAL_EDUCATIVO', 'Material Matematica 8 Basico', 'Material complementario para Matematica de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60045, 30023, 'TUTORIA', 'Tutoria Lenguaje 8 Basico', 'Tutoria academica para Lenguaje de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60046, 30023, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 8 Basico', 'Material complementario para Lenguaje de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60047, 30024, 'TUTORIA', 'Tutoria Historia 8 Basico', 'Tutoria academica para Historia de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60048, 30024, 'MATERIAL_EDUCATIVO', 'Material Historia 8 Basico', 'Material complementario para Historia de 8 Basico');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60049, 30025, 'TUTORIA', 'Tutoria Matematica 1 Medio', 'Tutoria academica para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60050, 30025, 'MATERIAL_EDUCATIVO', 'Material Matematica 1 Medio', 'Material complementario para Matematica de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60051, 30026, 'TUTORIA', 'Tutoria Lenguaje 1 Medio', 'Tutoria academica para Lenguaje de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60052, 30026, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 1 Medio', 'Material complementario para Lenguaje de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60053, 30027, 'TUTORIA', 'Tutoria Historia 1 Medio', 'Tutoria academica para Historia de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60054, 30027, 'MATERIAL_EDUCATIVO', 'Material Historia 1 Medio', 'Material complementario para Historia de 1 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60055, 30028, 'TUTORIA', 'Tutoria Matematica 2 Medio', 'Tutoria academica para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60056, 30028, 'MATERIAL_EDUCATIVO', 'Material Matematica 2 Medio', 'Material complementario para Matematica de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60057, 30029, 'TUTORIA', 'Tutoria Lenguaje 2 Medio', 'Tutoria academica para Lenguaje de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60058, 30029, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 2 Medio', 'Material complementario para Lenguaje de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60059, 30030, 'TUTORIA', 'Tutoria Historia 2 Medio', 'Tutoria academica para Historia de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60060, 30030, 'MATERIAL_EDUCATIVO', 'Material Historia 2 Medio', 'Material complementario para Historia de 2 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60061, 30031, 'TUTORIA', 'Tutoria Matematica 3 Medio', 'Tutoria academica para Matematica de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60062, 30031, 'MATERIAL_EDUCATIVO', 'Material Matematica 3 Medio', 'Material complementario para Matematica de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60063, 30032, 'TUTORIA', 'Tutoria Lenguaje 3 Medio', 'Tutoria academica para Lenguaje de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60064, 30032, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 3 Medio', 'Material complementario para Lenguaje de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60065, 30033, 'TUTORIA', 'Tutoria Historia 3 Medio', 'Tutoria academica para Historia de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60066, 30033, 'MATERIAL_EDUCATIVO', 'Material Historia 3 Medio', 'Material complementario para Historia de 3 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60067, 30034, 'TUTORIA', 'Tutoria Matematica 4 Medio', 'Tutoria academica para Matematica de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60068, 30034, 'MATERIAL_EDUCATIVO', 'Material Matematica 4 Medio', 'Material complementario para Matematica de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60069, 30035, 'TUTORIA', 'Tutoria Lenguaje 4 Medio', 'Tutoria academica para Lenguaje de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60070, 30035, 'MATERIAL_EDUCATIVO', 'Material Lenguaje 4 Medio', 'Material complementario para Lenguaje de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60071, 30036, 'TUTORIA', 'Tutoria Historia 4 Medio', 'Tutoria academica para Historia de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60072, 30036, 'MATERIAL_EDUCATIVO', 'Material Historia 4 Medio', 'Material complementario para Historia de 4 Medio');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60073, NULL, 'MENTORIA', 'Programa de Mentoria', 'Acompanamiento y orientacion para estudiantes con bajo apoyo en el hogar');

INSERT INTO APOYO_EDUCATIVO (id_apoyo, id_asignatura, tipo_apoyo, nombre, descripcion)
VALUES (60074, NULL, 'APOYO_TECNOLOGICO', 'Apoyo Tecnologico Temporal', 'Prestamo temporal de dispositivo y/o acceso a conectividad segun la necesidad del estudiante');

/* ============================================================
   INSERTS - ASIGNACION_APOYO
   ============================================================ */

COMMIT;
