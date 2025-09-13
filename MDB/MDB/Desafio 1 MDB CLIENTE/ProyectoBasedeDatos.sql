-- Creamos la base de datos SistemaPagos 
CREATE DATABASE PagosEstudiantes
GO 

-- Usamos la base de datos PagosEstudiantes 
USE PagosEstudiantes
GO 

-- Creamos las tablas de la base de datos 
CREATE TABLE Administrador(
ID_Usuario INT PRIMARY KEY,
Usuario VARCHAR(100) not null,
Contraseña VARCHAR(100) not null,
Rol VARCHAR(50)
)

CREATE TABLE Responsable(
ID_Responsable INT PRIMARY KEY,
Nombre_del_Responsable VARCHAR(100) not null,
Numero_de_Telefono VARCHAR(25) not null,
Parentesco VARCHAR(25) not null,
)

CREATE TABLE Estudiante(
ID_Estudiante INT PRIMARY KEY,
Nombre_del_Estudiante VARCHAR(100) not null,
Grado VARCHAR(15) not null,
Turno VARCHAR(15) not null,
Familiares_en_otro_Grado VARCHAR(5) not null,
ID_Responsable INT,

FOREIGN KEY (ID_Responsable) REFERENCES Responsable(ID_Responsable)
)

CREATE TABLE Pagos(
ID_Cobro INT PRIMARY KEY,
Fecha DATE,
Nombre_Rubro VARCHAR(100) not null,
Cuota_a_Cancelar DECIMAL(12, 2),
Mes_Pagado VARCHAR(10),
Meses_restantes_de_Pago INT,
Total_a_Pagar AS (Cuota_a_Cancelar * Meses_restantes_de_pago),
ID_Estudiante INT,

FOREIGN KEY (ID_Estudiante) REFERENCES Estudiante(ID_Estudiante)
)

CREATE TABLE Factura(
ID_Factura INT PRIMARY KEY,
ID_Pago INT,
Fecha_Emision DATETIME DEFAULT GETDATE(),
ID_Estudiante INT,

FOREIGN KEY (ID_Pago) REFERENCES Pagos(ID_Cobro),
FOREIGN KEY (ID_Estudiante) REFERENCES Estudiante(ID_Estudiante)
)


-- Las tablas y sus variables a ingresar son las siguientes: 

-- Administrador (ID_Usuario, Usuario, Contraseña, Rol)
-- Responsable (ID_Responsable, Nombre_del_Responsable, Numero_de_Telefono, Parentesco)
-- Estudiante (ID_Estudiante, Nombre_del_Estudiante, Grado, Turno, Familiares_en_otro_Grado, ID_Responsable)
-- Pagos (ID_Cobro, Fecha, Nombre_Rubro, Cuota_a_Cancelar, Mes_Pagado, Meses_restantes_de_Pago, ID_Estudiante)
-- Factura (ID_Factura, ID_Pago, ID_Estudiante)

INSERT INTO Administrador (ID_Usuario, Usuario, Contraseña, Rol)
VALUES (1, 'Hector', '12345', 'admin');

INSERT INTO Responsable (ID_Responsable, Nombre_del_Responsable, Numero_de_Telefono, Parentesco)
VALUES (1, 'Jose Palacios', '+503 7898 5522', 'Padre');

INSERT INTO Estudiante (ID_Estudiante, Nombre_del_Estudiante, Grado, Turno, Familiares_en_otro_Grado, ID_Responsable)
VALUES (4162301, 'Daniel Palacios', '7mo Grado', 'Mañana', 'No', 1);

INSERT INTO Pagos (ID_Cobro, Fecha, Nombre_Rubro, Cuota_a_Cancelar, Mes_Pagado, Meses_restantes_de_Pago, ID_Estudiante)
VALUES (1, '11-04-25', 'Pago de Uniformes', 45.00, 'Abril', 2, 4162301);

INSERT INTO Factura (ID_Factura, ID_Pago, ID_Estudiante)
VALUES (1, 1, 4162301);

SELECT * FROM Administrador;
SELECT * FROM Responsable;
SELECT * FROM Estudiante;
SELECT * FROM Pagos;
SELECT * FROM Factura;
