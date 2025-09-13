-- Creación de la base de datos
CREATE DATABASE AcademiaCursos;
USE AcademiaCursos;

-- Tabla PROFESOR
CREATE TABLE PROFESOR (
    ID_Profesor INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Apellido VARCHAR(50) NOT NULL,
    Especialidad VARCHAR(100),
    HorasTrabajadas INT DEFAULT 0,
    HorasAsignadas INT DEFAULT 0
);

-- Tabla CURSO
CREATE TABLE CURSO (
    ID_Curso INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Descripcion TEXT,
    DuracionTotal INT NOT NULL
);

-- Tabla AULA
CREATE TABLE AULA (
    ID_Aula INT AUTO_INCREMENT PRIMARY KEY,
    Capacidad INT NOT NULL,
    Ubicacion VARCHAR(100) NOT NULL,
    TipoAula VARCHAR(50)
);

-- Tabla ESTUDIANTE
CREATE TABLE ESTUDIANTE (
    ID_Estudiante INT AUTO_INCREMENT PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Apellido VARCHAR(50) NOT NULL,
    Contacto VARCHAR(100) NOT NULL
);

-- Tabla GRUPO
CREATE TABLE GRUPO (
    ID_Grupo INT AUTO_INCREMENT PRIMARY KEY,
    ID_Curso INT NOT NULL,
    Capacidad INT NOT NULL,
    FechaInicio DATE NOT NULL,
    FOREIGN KEY (ID_Curso) REFERENCES CURSO(ID_Curso) ON DELETE CASCADE
);

-- Tabla HORARIO
CREATE TABLE HORARIO (
    ID_Horario INT AUTO_INCREMENT PRIMARY KEY,
    ID_Grupo INT NOT NULL,
    ID_Profesor INT NOT NULL,
    ID_Aula INT NOT NULL,
    DiaSemana VARCHAR(20) NOT NULL,
    HoraInicio TIME NOT NULL,
    HoraFin TIME NOT NULL,
    FOREIGN KEY (ID_Grupo) REFERENCES GRUPO(ID_Grupo) ON DELETE CASCADE,
    FOREIGN KEY (ID_Profesor) REFERENCES PROFESOR(ID_Profesor) ON DELETE RESTRICT,
    FOREIGN KEY (ID_Aula) REFERENCES AULA(ID_Aula) ON DELETE RESTRICT,
    CONSTRAINT CHK_DiaSemana CHECK (DiaSemana IN ('Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo')),
    CONSTRAINT CHK_Horario CHECK (HoraInicio < HoraFin)
);

-- Tabla INSCRIPCION
CREATE TABLE INSCRIPCION (
    ID_Inscripcion INT AUTO_INCREMENT PRIMARY KEY,
    ID_Estudiante INT NOT NULL,
    ID_Grupo INT NOT NULL,
    FechaInscripcion DATE NOT NULL,
    FOREIGN KEY (ID_Estudiante) REFERENCES ESTUDIANTE(ID_Estudiante) ON DELETE CASCADE,
    FOREIGN KEY (ID_Grupo) REFERENCES GRUPO(ID_Grupo) ON DELETE CASCADE,
    CONSTRAINT unique_estudiante_grupo UNIQUE (ID_Estudiante, ID_Grupo)
);

-- Tabla ASISTENCIA
CREATE TABLE ASISTENCIA (
    ID_Asistencia INT AUTO_INCREMENT PRIMARY KEY,
    ID_Estudiante INT NOT NULL,
    ID_Horario INT NOT NULL,
    Fecha DATE NOT NULL,
    Estado VARCHAR(20) NOT NULL,
    FOREIGN KEY (ID_Estudiante) REFERENCES ESTUDIANTE(ID_Estudiante) ON DELETE CASCADE,
    FOREIGN KEY (ID_Horario) REFERENCES HORARIO(ID_Horario) ON DELETE CASCADE,
    CONSTRAINT CHK_Estado CHECK (Estado IN ('Presente', 'Ausente', 'Retrasado', 'Justificado')),
    CONSTRAINT unique_asistencia UNIQUE (ID_Estudiante, ID_Horario, Fecha)
);

-- Tabla CANCELACION
CREATE TABLE CANCELACION (
    ID_Cancelacion INT AUTO_INCREMENT PRIMARY KEY,
    ID_Horario INT NOT NULL,
    Fecha DATE NOT NULL,
    Motivo TEXT NOT NULL,
    FOREIGN KEY (ID_Horario) REFERENCES HORARIO(ID_Horario) ON DELETE CASCADE
);

-- Índices para mejorar el rendimiento
CREATE INDEX idx_profesor_especialidad ON PROFESOR(Especialidad);
CREATE INDEX idx_curso_nombre ON CURSO(Nombre);
CREATE INDEX idx_grupo_fecha ON GRUPO(FechaInicio);
CREATE INDEX idx_horario_dia ON HORARIO(DiaSemana);
CREATE INDEX idx_inscripcion_fecha ON INSCRIPCION(FechaInscripcion);
CREATE INDEX idx_asistencia_fecha ON ASISTENCIA(Fecha);
CREATE INDEX idx_cancelacion_fecha ON CANCELACION(Fecha);

-- Vistas útiles para informes comunes

-- Vista para listar horarios de profesores con detalles
CREATE VIEW vista_horarios_profesores AS
SELECT 
    h.ID_Horario,
    CONCAT(p.Nombre, ' ', p.Apellido) AS Profesor,
    c.Nombre AS Curso,
    h.DiaSemana,
    h.HoraInicio,
    h.HoraFin,
    a.Ubicacion AS Aula
FROM HORARIO h
JOIN PROFESOR p ON h.ID_Profesor = p.ID_Profesor
JOIN GRUPO g ON h.ID_Grupo = g.ID_Grupo
JOIN CURSO c ON g.ID_Curso = c.ID_Curso
JOIN AULA a ON h.ID_Aula = a.ID_Aula;

-- Vista para ver inscripciones a cursos
CREATE VIEW vista_inscripciones AS
SELECT 
    i.ID_Inscripcion,
    CONCAT(e.Nombre, ' ', e.Apellido) AS Estudiante,
    c.Nombre AS Curso,
    g.FechaInicio,
    i.FechaInscripcion
FROM INSCRIPCION i
JOIN ESTUDIANTE e ON i.ID_Estudiante = e.ID_Estudiante
JOIN GRUPO g ON i.ID_Grupo = g.ID_Grupo
JOIN CURSO c ON g.ID_Curso = c.ID_Curso;

-- Vista para reportes de asistencia
CREATE VIEW vista_asistencia AS
SELECT 
    a.ID_Asistencia,
    CONCAT(e.Nombre, ' ', e.Apellido) AS Estudiante,
    c.Nombre AS Curso,
    h.DiaSemana,
    a.Fecha,
    a.Estado
FROM ASISTENCIA a
JOIN ESTUDIANTE e ON a.ID_Estudiante = e.ID_Estudiante
JOIN HORARIO h ON a.ID_Horario = h.ID_Horario
JOIN GRUPO g ON h.ID_Grupo = g.ID_Grupo
JOIN CURSO c ON g.ID_Curso = c.ID_Curso;

-- Triggers para mantener la integridad de datos

-- Actualizar HorasAsignadas cuando se añade un horario a un profesor
DELIMITER //
CREATE TRIGGER actualizar_horas_profesor_insert
AFTER INSERT ON HORARIO
FOR EACH ROW
BEGIN
    DECLARE duracion DECIMAL(5,2);
    SET duracion = TIMESTAMPDIFF(MINUTE, NEW.HoraInicio, NEW.HoraFin) / 60.0;
    
    UPDATE PROFESOR
    SET HorasAsignadas = HorasAsignadas + duracion
    WHERE ID_Profesor = NEW.ID_Profesor;
END//
DELIMITER ;

-- Actualizar HorasAsignadas cuando se elimina un horario de un profesor
DELIMITER //
CREATE TRIGGER actualizar_horas_profesor_delete
AFTER DELETE ON HORARIO
FOR EACH ROW
BEGIN
    DECLARE duracion DECIMAL(5,2);
    SET duracion = TIMESTAMPDIFF(MINUTE, OLD.HoraInicio, OLD.HoraFin) / 60.0;
    
    UPDATE PROFESOR
    SET HorasAsignadas = HorasAsignadas - duracion
    WHERE ID_Profesor = OLD.ID_Profesor;
END//
DELIMITER ;

-- Verificar la capacidad del aula vs capacidad del grupo
DELIMITER //
CREATE TRIGGER verificar_capacidad
BEFORE INSERT ON HORARIO
FOR EACH ROW
BEGIN
    DECLARE cap_aula INT;
    DECLARE cap_grupo INT;
    
    SELECT Capacidad INTO cap_aula FROM AULA WHERE ID_Aula = NEW.ID_Aula;
    SELECT Capacidad INTO cap_grupo FROM GRUPO WHERE ID_Grupo = NEW.ID_Grupo;
    
    IF cap_grupo > cap_aula THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La capacidad del grupo excede la capacidad del aula';
    END IF;
END//
DELIMITER ;