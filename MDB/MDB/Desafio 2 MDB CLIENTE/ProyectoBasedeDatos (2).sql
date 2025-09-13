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
Nombre_Rubro VARCHAR(100) NOT NULL,
Cuota_a_Cancelar DECIMAL(12, 2),
Mes_Pagado VARCHAR(10),
Meses_restantes_de_Pago INT,
Total_a_Pagar AS (Cuota_a_Cancelar * Meses_restantes_de_Pago),
ID_Estudiante INT,
    
FOREIGN KEY (ID_Estudiante) REFERENCES Estudiante(ID_Estudiante)
)

-- Generamos un Trigger para generar un numero aleatorio en ID_Cobro
 
CREATE TRIGGER Trigger_GenerarID_Pagos
ON Pagos
INSTEAD OF INSERT
AS
BEGIN
    DECLARE @ID_Cobro INT;
    
	-- Se genera un ID_Cobro completamente aleatorio de 7 digitos
    SELECT @ID_Cobro = ABS(CHECKSUM(NEWID())) % 10000000;

	-- EN este paso, se tiene que verificar que el ID_Cobro no sea exactamente igual
    WHILE EXISTS (SELECT * FROM Pagos WHERE ID_Cobro = @ID_Cobro)
    BEGIN
    SELECT @ID_Cobro = ABS(CHECKSUM(NEWID())) % 10000000;
    END

	-- Se inserta en la tabla el ID_Cobro 
    INSERT INTO Pagos (ID_Cobro, Fecha, Nombre_Rubro, Cuota_a_Cancelar, Mes_Pagado, Meses_restantes_de_Pago, ID_Estudiante)
    SELECT 
    @ID_Cobro, 
    Fecha, 
    Nombre_Rubro, 
    Cuota_a_Cancelar, 
    Mes_Pagado, 
    Meses_restantes_de_Pago, 
     ID_Estudiante 
    FROM INSERTED;
END;


-- Este trigger esta estrictamente ligado al ID_Cobro. Siempre generara un codigo aleatorio de 7 digitos



CREATE TABLE Factura(
ID_Factura INT PRIMARY KEY,  
ID_Pago INT,                 
Fecha_Emision DATETIME DEFAULT GETDATE(),
    
FOREIGN KEY (ID_Pago) REFERENCES Pagos(ID_Cobro)
)

-- Las tablas y sus variables a ingresar son las siguientes: 

-- Administrador (ID_Usuario, Usuario, Contraseña, Rol)
-- Responsable (ID_Responsable, Nombre_del_Responsable, Numero_de_Telefono, Parentesco)
-- Estudiante (ID_Estudiante, Nombre_del_Estudiante, Grado, Turno, Familiares_en_otro_Grado, ID_Responsable)

-- Pagos (ID_Cobro, Fecha, Nombre_Rubro, Cuota_a_Cancelar, Mes_Pagado, Meses_restantes_de_Pago, ID_Estudiante)
-- Factura (ID_Factura, ID_Pago, ID_Estudiante)


INSERT INTO Administrador (ID_Usuario, Usuario, Contraseña, Rol)
VALUES (2, 'Josue', '54321', 'admin');

INSERT INTO Administrador (ID_Usuario, Usuario, Contraseña, Rol)
VALUES (1, 'Hector', '12345', 'admin');

INSERT INTO Responsable (ID_Responsable, Nombre_del_Responsable, Numero_de_Telefono, Parentesco)
VALUES 
('821356534', 'Ana García López', '1234-5678', 'Madre'),
('889013128', 'Carlos Pérez Jiménez', '5678-1234', 'Padre'),
('478695521', 'Lucía Hernández Morales', '2345-6789', 'Tía'),
('818466921', 'Miguel Torres Rodríguez', '8765-4321', 'Padre'),
('533289785', 'María López Castillo', '3456-7890', 'Madre'),
('627391452', 'Pedro Sánchez Rivera', '6789-1234', 'Tío'),
('473819243', 'Diana Morales Campos', '4567-8901', 'Madre'),
('214596836', 'Javier Gómez Martínez', '7890-1234', 'Padre'),
('192475637', 'Laura Castillo Hernández', '8901-2345', 'Tía'),
('912345674', 'Fernando Reyes Paredes', '0123-4567', 'Madre');


INSERT INTO Estudiante (ID_Estudiante, Nombre_del_Estudiante, Grado, Turno, Familiares_en_otro_Grado, ID_Responsable)
VALUES 
(8692715, 'Pedro Sánchez Rivera', 'Tercer grado', 'Diurno', 'No', '821356534'),
(7524200, 'Miguel Torres Rodríguez', 'Tercer grado', 'Vespertino', 'Sí', '889013128'),
(7005197, 'Pedro Sánchez Rivera', 'Quinto grado', 'Vespertino', 'No', '478695521'),
(3565370, 'Carlos Pérez Jiménez', 'Sexto grado', 'Diurno', 'No', '818466921'),
(6081830, 'Javier Gómez Martínez', 'Cuarto grado', 'Vespertino', 'Sí', '533289785'),
(2393639, 'Ana García López', 'Segundo grado', 'Diurno', 'Sí', '627391452'),
(7002560, 'Lucía Hernández Morales', 'Cuarto grado', 'Vespertino', 'No', '473819243'),
(6180161, 'María López Castillo', 'Primero grado', 'Diurno', 'Sí', '214596836'),
(6623630, 'Laura Castillo Hernández', 'Segundo grado', 'Vespertino', 'No', '192475637'),
(3795486, 'Fernando Reyes Paredes', 'Sexto grado', 'Diurno', 'Sí', '912345674');



USE PagosEstudiantes
DELETE FROM Pagos



-- Crearemos el procedimiento almacenado REGISTRO, utilizando el TRY/CATCH combinando el IF/ELSE

CREATE PROCEDURE Registro 
	@ID_Responsable VARCHAR(15),
    @Nombre_Responsable VARCHAR(100),
    @Numero_de_Telefono VARCHAR(25),
    @Parentesco VARCHAR(25),
    @ID_Estudiante VARCHAR(15),
    @Nombre_Del_Estudiante VARCHAR(100),
    @Grado VARCHAR(15),
    @Turno VARCHAR(15),
    @Familiares_en_otro_Grado VARCHAR(5)

AS
BEGIN
	BEGIN TRY
	-- En este paso vamos a determinar si el responsable existe en los registros
	IF EXISTS (SELECT * FROM Responsable WHERE ID_Responsable = @ID_Responsable)
	BEGIN
		PRINT 'El responsable ya ha sido registrado. No se puede volver a registrar';
	END
	ELSE
	BEGIN
	-- En este paso, se procedera al registro del responsable. Este paso se puede realizar ya que en el IF anterior, si el reesponsable no ha sido registrado, se puede proceder a ingresar el dato
	INSERT INTO Responsable (ID_Responsable, Nombre_del_Responsable, Numero_de_Telefono, Parentesco)
	VALUES (@ID_Responsable, @Nombre_Responsable, @Numero_de_Telefono, @Parentesco);
	PRINT 'El responsable ha sido registrado exitosamente';		-- Aqui se indica por medio de un mensaje que el responsable ha sido registrado.
	END

	-- Aqui podemos proceder a realizar otra consulta, en donde se verificara si el estudiante ya existe en los registros o no
	IF EXISTS (SELECT * FROM Estudiante WHERE ID_Estudiante = @ID_Estudiante)
	BEGIN
		PRINT 'El estudiante ya ha sido registrado. No se puede volver a registrar';	-- Aqui se indica por medio de un mensaje que el estudiante ya ha sido registrado anteriormente.
	END
	ELSE
	BEGIN
	-- Ya que en el IF anterior se hizo la consulta, si esta no detecta el mismo estudiante, procedemos a hacer el ingreso del nuevo estudiante
	INSERT INTO Estudiante (ID_Estudiante, Nombre_del_Estudiante, Grado, Turno, Familiares_en_otro_Grado, ID_Responsable)
	VALUES (@ID_Estudiante, @Nombre_Del_Estudiante, @Grado, @Turno, @Familiares_en_otro_Grado, @ID_Responsable);
		PRINT 'El estudiante ha sido registrado exitosamente';
	END

	END TRY
	BEGIN CATCH
		PRINT 'Error al realizar el registro' + ERROR_MESSAGE();
	END CATCH
	END
	-- Aqui ya podemos dar fin a la creacion del proceso almacenado

	-- En esta parte podemos empezar a ingresar los datos e ir verificando si el estudiante y su encargado ha sido 
EXEC Registro
	@ID_Responsable = '093488712',
    @Nombre_Responsable =  'David García Mendoza',
    @Numero_de_Telefono = '9078-5621',
    @Parentesco = 'Padrastro',

    @ID_Estudiante =  '7831120',
    @Nombre_Del_Estudiante = 'Juan Sánchez Perez',
    @Grado = 'Tercer grado',
    @Turno = 'Diurno',
    @Familiares_en_otro_Grado = 'No';













