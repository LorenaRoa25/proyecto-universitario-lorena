-- ============================================================
-- ARCHIVO: init.sql
-- DESCRIPCION: Script de inicializacion de la base de datos
--              del Sistema Universitario. Crea todas las
--              tablas necesarias e inserta datos de prueba.
-- BASE DE DATOS: universidad
-- AUTOR: Lorena Roa
-- FECHA: 2025
-- ============================================================

-- Asegurarse de usar la base de datos correcta
USE universidad;

-- Configurar el juego de caracteres para esta sesion
SET NAMES 'utf8mb4';
SET CHARACTER SET utf8mb4;

-- ============================================================
-- SECCION 1: ELIMINACION DE TABLAS (para reinstalacion limpia)
-- ============================================================
-- Se eliminan en orden inverso para respetar las FK

DROP TABLE IF EXISTS inscripciones;
DROP TABLE IF EXISTS notas;
DROP TABLE IF EXISTS cursos;
DROP TABLE IF EXISTS estudiantes;
DROP TABLE IF EXISTS profesores;
DROP TABLE IF EXISTS departamentos;
DROP TABLE IF EXISTS configuracion_sistema;

-- ============================================================
-- SECCION 2: CREACION DE TABLAS
-- ============================================================

-- Tabla: departamentos
-- Almacena las facultades o departamentos academicos
CREATE TABLE departamentos (
    id          INT          NOT NULL AUTO_INCREMENT,
    nombre      VARCHAR(100) NOT NULL,
    codigo      VARCHAR(10)  NOT NULL UNIQUE,
    descripcion TEXT,
    activo      TINYINT(1)   NOT NULL DEFAULT 1,
    created_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Departamentos academicos';

-- Tabla: profesores
-- Almacena la informacion de los docentes
CREATE TABLE profesores (
    id              INT          NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(80)  NOT NULL,
    apellido        VARCHAR(80)  NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    documento       VARCHAR(20)  NOT NULL UNIQUE,
    id_departamento INT,
    activo          TINYINT(1)   NOT NULL DEFAULT 1,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Docentes de la universidad';

-- Tabla: estudiantes
-- Almacena la informacion de los alumnos matriculados
CREATE TABLE estudiantes (
    id              INT          NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(80)  NOT NULL,
    apellido        VARCHAR(80)  NOT NULL,
    email           VARCHAR(120) NOT NULL UNIQUE,
    documento       VARCHAR(20)  NOT NULL UNIQUE,
    fecha_nacimiento DATE,
    semestre        TINYINT      NOT NULL DEFAULT 1,
    activo          TINYINT(1)   NOT NULL DEFAULT 1,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Estudiantes matriculados';

-- Tabla: cursos
-- Almacena las materias ofrecidas por semestre
CREATE TABLE cursos (
    id              INT          NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(100) NOT NULL,
    codigo          VARCHAR(15)  NOT NULL UNIQUE,
    creditos        TINYINT      NOT NULL DEFAULT 3,
    semestre        TINYINT      NOT NULL DEFAULT 1,
    id_profesor     INT,
    id_departamento INT,
    cupo_maximo     INT          NOT NULL DEFAULT 30,
    activo          TINYINT(1)   NOT NULL DEFAULT 1,
    created_at      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    FOREIGN KEY (id_profesor)     REFERENCES profesores(id)    ON DELETE SET NULL,
    FOREIGN KEY (id_departamento) REFERENCES departamentos(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Cursos y materias';

-- Tabla: inscripciones
-- Relaciona estudiantes con cursos (tabla pivote)
CREATE TABLE inscripciones (
    id              INT      NOT NULL AUTO_INCREMENT,
    id_estudiante   INT      NOT NULL,
    id_curso        INT      NOT NULL,
    fecha_inscripcion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado          ENUM('activa', 'retirada', 'finalizada') NOT NULL DEFAULT 'activa',
    PRIMARY KEY (id),
    UNIQUE KEY uq_estudiante_curso (id_estudiante, id_curso),
    FOREIGN KEY (id_estudiante) REFERENCES estudiantes(id) ON DELETE CASCADE,
    FOREIGN KEY (id_curso)      REFERENCES cursos(id)      ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Inscripciones de estudiantes a cursos';

-- Tabla: notas
-- Almacena las calificaciones de cada estudiante por curso
CREATE TABLE notas (
    id            INT           NOT NULL AUTO_INCREMENT,
    id_inscripcion INT          NOT NULL UNIQUE,
    nota_parcial1 DECIMAL(4,2),
    nota_parcial2 DECIMAL(4,2),
    nota_final    DECIMAL(4,2),
    nota_definitiva DECIMAL(4,2) GENERATED ALWAYS AS (
        (nota_parcial1 * 0.30) + (nota_parcial2 * 0.30) + (nota_final * 0.40)
    ) STORED,
    aprobado      TINYINT(1)   GENERATED ALWAYS AS (
        IF(nota_definitiva >= 3.0, 1, 0)
    ) STORED,
    observaciones TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (id_inscripcion) REFERENCES inscripciones(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Notas y calificaciones';

-- Tabla: configuracion_sistema
-- Almacena parametros de configuracion de la aplicacion
CREATE TABLE configuracion_sistema (
    id         INT          NOT NULL AUTO_INCREMENT,
    clave      VARCHAR(50)  NOT NULL UNIQUE,
    valor      VARCHAR(255) NOT NULL,
    descripcion VARCHAR(200),
    updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='Configuracion de la aplicacion';

-- ============================================================
-- SECCION 3: DATOS INICIALES (SEED DATA)
-- ============================================================

-- Departamentos
INSERT INTO departamentos (nombre, codigo, descripcion) VALUES
('Facultad de Ingenieria',           'ING',  'Programas de ingenieria y tecnologia'),
('Facultad de Ciencias',             'CIE',  'Ciencias basicas y exactas'),
('Facultad de Humanidades',          'HUM',  'Artes, letras y ciencias sociales'),
('Facultad de Administracion',       'ADM',  'Negocios y administracion'),
('Facultad de Ciencias de la Salud', 'SAL',  'Medicina, enfermeria y salud');

-- Profesores
INSERT INTO profesores (nombre, apellido, email, documento, id_departamento) VALUES
('Carlos',  'Ramirez',  'c.ramirez@universidad.edu',  '10001001', 1),
('Maria',   'Gonzalez', 'm.gonzalez@universidad.edu', '10002002', 1),
('Jorge',   'Perez',    'j.perez@universidad.edu',    '10003003', 2),
('Ana',     'Lopez',    'a.lopez@universidad.edu',    '10004004', 3),
('Ricardo', 'Torres',   'r.torres@universidad.edu',   '10005005', 4);

-- Estudiantes
INSERT INTO estudiantes (nombre, apellido, email, documento, fecha_nacimiento, semestre) VALUES
('Juan',    'Garcia',   'juan.garcia@est.uni.edu',   '20001001', '2003-05-15', 3),
('Laura',   'Martinez', 'laura.m@est.uni.edu',       '20002002', '2002-09-22', 5),
('Pedro',   'Sanchez',  'pedro.s@est.uni.edu',       '20003003', '2004-01-10', 1),
('Sofia',   'Herrera',  'sofia.h@est.uni.edu',       '20004004', '2003-11-30', 3),
('Diego',   'Vargas',   'diego.v@est.uni.edu',       '20005005', '2002-07-18', 5),
('Camila',  'Rojas',    'camila.r@est.uni.edu',      '20006006', '2004-03-25', 1),
('Andres',  'Moreno',   'andres.m@est.uni.edu',      '20007007', '2003-08-12', 3),
('Valentina','Cruz',    'valentina.c@est.uni.edu',   '20008008', '2002-12-05', 5);

-- Cursos
INSERT INTO cursos (nombre, codigo, creditos, semestre, id_profesor, id_departamento) VALUES
('Fundamentos de Programacion',  'ING101', 4, 1, 1, 1),
('Calculo Diferencial',          'CIE101', 4, 1, 3, 2),
('Comunicacion Escrita',         'HUM101', 2, 1, 4, 3),
('Estructuras de Datos',         'ING201', 4, 3, 1, 1),
('Bases de Datos',               'ING202', 4, 3, 2, 1),
('Algebra Lineal',               'CIE201', 3, 3, 3, 2),
('Ingenieria de Software',       'ING301', 4, 5, 2, 1),
('Administracion de Empresas',   'ADM101', 3, 1, 5, 4);

-- Inscripciones
INSERT INTO inscripciones (id_estudiante, id_curso) VALUES
(1, 4), (1, 5), (1, 6),  -- Juan: semestre 3
(2, 7),                   -- Laura: semestre 5
(3, 1), (3, 2), (3, 3),  -- Pedro: semestre 1
(4, 4), (4, 5),           -- Sofia: semestre 3
(5, 7),                   -- Diego: semestre 5
(6, 1), (6, 2),           -- Camila: semestre 1
(7, 4), (7, 6),           -- Andres: semestre 3
(8, 7);                   -- Valentina: semestre 5

-- Notas
INSERT INTO notas (id_inscripcion, nota_parcial1, nota_parcial2, nota_final) VALUES
(1,  3.8, 4.0, 3.9),
(2,  3.5, 3.2, 3.8),
(3,  4.2, 3.9, 4.5),
(4,  4.5, 4.8, 4.7),
(5,  2.8, 3.1, 3.0),
(6,  3.9, 4.2, 4.0),
(7,  4.0, 3.8, 4.1),
(8,  2.5, 2.8, 2.9),
(9,  3.7, 4.0, 3.8),
(10, 4.8, 4.9, 5.0);

-- Configuracion del sistema
INSERT INTO configuracion_sistema (clave, valor, descripcion) VALUES
('app_version',       '1.0.0',         'Version actual del sistema'),
('max_inscripciones', '8',             'Maximo de materias por estudiante'),
('nota_minima',       '3.0',           'Nota minima para aprobar'),
('periodo_actual',    '2025-1',        'Periodo academico activo'),
('instalado_en',      NOW(),           'Fecha y hora de instalacion'),
('ambiente',          'desarrollo',    'Ambiente de ejecucion');

-- ============================================================
-- SECCION 4: VISTAS UTILES
-- ============================================================

-- Vista: resumen de estudiantes con sus promedios
CREATE OR REPLACE VIEW v_rendimiento_estudiantes AS
SELECT
    e.id,
    CONCAT(e.nombre, ' ', e.apellido) AS estudiante,
    e.semestre,
    COUNT(i.id)                        AS materias_cursadas,
    ROUND(AVG(n.nota_definitiva), 2)   AS promedio_general,
    SUM(CASE WHEN n.aprobado = 1 THEN 1 ELSE 0 END) AS materias_aprobadas
FROM estudiantes e
LEFT JOIN inscripciones i ON i.id_estudiante = e.id
LEFT JOIN notas n         ON n.id_inscripcion = i.id
GROUP BY e.id, e.nombre, e.apellido, e.semestre;

-- Vista: detalle de cursos con informacion del profesor
CREATE OR REPLACE VIEW v_cursos_detalle AS
SELECT
    c.codigo,
    c.nombre                                   AS curso,
    c.creditos,
    c.semestre,
    CONCAT(p.nombre, ' ', p.apellido)          AS profesor,
    d.nombre                                   AS departamento,
    COUNT(i.id)                                AS inscritos,
    c.cupo_maximo
FROM cursos c
LEFT JOIN profesores   p ON p.id = c.id_profesor
LEFT JOIN departamentos d ON d.id = c.id_departamento
LEFT JOIN inscripciones i ON i.id_curso = c.id AND i.estado = 'activa'
GROUP BY c.id, c.codigo, c.nombre, c.creditos, c.semestre,
         p.nombre, p.apellido, d.nombre, c.cupo_maximo;

-- ============================================================
-- VERIFICACION FINAL
-- ============================================================
SELECT 'Base de datos inicializada correctamente' AS estado;
SELECT TABLE_NAME AS tabla, TABLE_ROWS AS filas
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'universidad'
ORDER BY TABLE_NAME;
