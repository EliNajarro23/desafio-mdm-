-- Creamos la base de datos, de nombre CONTROL 
CREATE DATABASE CONTROL 
go 
-- Inicializamos la base de datos CONTROL 
use CONTROL 
-- Usamos la base de datos CONTROL y creamos las tablas siguientes... Profesor, Aula, Curso, Grupo, Estudiante, Horario, Asistencia, Cancelacion, Inscripcion

create table PROFESOR(
ID_Profesor INT PRIMARY KEY,
Nombre VARCHAR(50) not null, 
Apellido VARCHAR(50) not null, 
Especialidad VARCHAR(50) not null,
HorasTrabajadas INT, 
HorasAsignadas INT, 
Contacto VARCHAR(30) not null, 
) 

create table AULA(
ID_Aula INT PRIMARY KEY,
Capacidad INT, 
Ubicacion VARCHAR(150), 
TipoDeAula VARCHAR(150), 
) 

create table CURSO(
ID_Curso INT PRIMARY KEY,
Nombre VARCHAR(75) not null, 
Descripcion TEXT,
DuracionTotal INT not null, 
) 

create table GRUPO(
ID_Grupo INT PRIMARY KEY,
ID_Curso INT,
Capacidad INT,
FechaInicio DATE,
FechasFin DATE,

FOREIGN KEY (ID_Curso) REFERENCES CURSO(ID_Curso)
) 

create table ESTUDIANTE(
ID_Estudiante INT PRIMARY KEY not null,
Nombre VARCHAR(75) not null, 
Apellido VARCHAR(75) not null, 
FechaDeNacimient DATE,
Contacto VARCHAR(75) not null,
)

create table HORARIO(
ID_Horario INT PRIMARY KEY,
ID_Grupo INT, 
ID_Profesor INT, 
ID_Aula INT,
DiaDeSemana VARCHAR(15),
HoraInicio DATE,
HoraFin DATE,

FOREIGN KEY (ID_Grupo) REFERENCES GRUPO(ID_Grupo),
FOREIGN KEY (ID_Profesor) REFERENCES PROFESOR(ID_Profesor),
FOREIGN KEY (ID_Aula) REFERENCES AULA(ID_Aula),
)

create table ASISTENCIA(
ID_Asistencia INT PRIMARY KEY, 
ID_Estudiante INT,
Fecha DATE,
Estado VARCHAR(10),

FOREIGN KEY (ID_Estudiante) REFERENCES ESTUDIANTE(ID_Estudiante),
)

create table CANCELACION(
ID_Cancelacion INT PRIMARY KEY, 
ID_Horario INT,
Fecha DATE,
Motivo TEXT not null,
Reposicion BIT, 

FOREIGN KEY (ID_Horario) REFERENCES HORARIO(ID_Horario),
)

create table INSCRIPCION(
ID_Inscripcion INT PRIMARY KEY,
ID_Estudiante INT, 
ID_Grupo INT,
FechaInscripcion DATE,

FOREIGN KEY (ID_Estudiante) REFERENCES ESTUDIANTE(ID_Estudiante),
FOREIGN KEY (ID_Grupo) REFERENCES GRUPO(ID_Grupo),
)

SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE' 
AND TABLE_CATALOG = 'CONTROL';



