-- =====================================================
-- BASE DE DATOS: PAPELERIA LULU (corregida segun el modelo relacional)
-- Tablas: EMPLEADO, CLIENTE, CATEGORIA, PROVEEDOR, COMPRA, PRODUCTO,
--         DETALLE_COMPRA, PRODUCTO_PROVEEDOR
-- =====================================================

CREATE TABLE EMPLEADO (
    id_empleado NUMBER,
    nombre VARCHAR2(80),
    ap_patE VARCHAR2(80),
    ap_matE VARCHAR2(80),
    telefono VARCHAR2(20),
    puesto VARCHAR2(60),
    horario VARCHAR2(80)
);

CREATE TABLE CLIENTE (
    id_cliente NUMBER,
    nombre VARCHAR2(80),
    ap_patC VARCHAR2(80),
    ap_matC VARCHAR2(80),
    telefono VARCHAR2(20),
    correo VARCHAR2(120)
);

CREATE TABLE CATEGORIA (
    id_categoria NUMBER,
    nombre VARCHAR2(80)
);

CREATE TABLE PROVEEDOR (
    id_proveedor NUMBER,
    nombre VARCHAR2(120),
    telefono VARCHAR2(20),
    direccion VARCHAR2(200),
    correo VARCHAR2(120)
);

CREATE TABLE COMPRA (
    id_compra NUMBER,
    fecha DATE,
    total NUMBER(12,2),
    metodo_pago VARCHAR2(30)
);

CREATE TABLE PRODUCTO (
    id_producto NUMBER,
    nombre VARCHAR2(120),
    precio NUMBER(12,2),
    cantidad_disponible NUMBER(10,2)
);

-- Tabla intermedia de la relacion N:M COMPRA - PRODUCTO.
-- Se agrega CANTIDAD para registrar cuantas unidades de cada producto incluye la compra.
CREATE TABLE DETALLE_COMPRA (id_compra NUMBER, id_producto NUMBER, cantidad NUMBER(10));

-- Tabla intermedia de la relacion N:M PRODUCTO - PROVEEDOR
CREATE TABLE PRODUCTO_PROVEEDOR (id_producto NUMBER, id_proveedor NUMBER);

-- CREACION DE LLAVES PRIMARIAS
ALTER TABLE EMPLEADO ADD CONSTRAINT empleado_pk PRIMARY KEY (id_empleado);

ALTER TABLE CLIENTE ADD CONSTRAINT cliente_pk PRIMARY KEY (id_cliente);

ALTER TABLE CATEGORIA ADD CONSTRAINT categoria_pk PRIMARY KEY (id_categoria);

ALTER TABLE PROVEEDOR ADD CONSTRAINT proveedor_pk PRIMARY KEY (id_proveedor);

ALTER TABLE COMPRA ADD CONSTRAINT compra_pk PRIMARY KEY (id_compra);

ALTER TABLE PRODUCTO ADD CONSTRAINT producto_pk PRIMARY KEY (id_producto);

-- Llaves primarias compuestas de las tablas intermedias
ALTER TABLE DETALLE_COMPRA ADD CONSTRAINT incluye_pk PRIMARY KEY (id_compra, id_producto);

ALTER TABLE PRODUCTO_PROVEEDOR ADD CONSTRAINT suministra_pk PRIMARY KEY (id_producto, id_proveedor);

-- CREACION DE LLAVES FORANEAS
ALTER TABLE COMPRA ADD (id_empleado NUMBER,  id_cliente  NUMBER);

ALTER TABLE COMPRA ADD CONSTRAINT compra_empleado_fk FOREIGN KEY (id_empleado)
    REFERENCES EMPLEADO (id_empleado);

ALTER TABLE COMPRA ADD CONSTRAINT compra_cliente_fk FOREIGN KEY (id_cliente)
    REFERENCES CLIENTE (id_cliente);

ALTER TABLE PRODUCTO ADD ( id_categoria NUMBER);

ALTER TABLE PRODUCTO ADD CONSTRAINT producto_categoria_fk FOREIGN KEY (id_categoria)
    REFERENCES CATEGORIA (id_categoria);

ALTER TABLE DETALLE_COMPRA ADD CONSTRAINT incluye_compra_fk FOREIGN KEY (id_compra)
    REFERENCES COMPRA (id_compra);

ALTER TABLE DETALLE_COMPRA ADD CONSTRAINT incluye_producto_fk FOREIGN KEY (id_producto)
    REFERENCES PRODUCTO (id_producto);

ALTER TABLE PRODUCTO_PROVEEDOR ADD CONSTRAINT suministra_producto_fk FOREIGN KEY (id_producto)
    REFERENCES PRODUCTO (id_producto);

ALTER TABLE PRODUCTO_PROVEEDOR ADD CONSTRAINT suministra_proveedor_fk FOREIGN KEY (id_proveedor)
    REFERENCES PROVEEDOR (id_proveedor);

--  Restricciones NOT NULL
ALTER TABLE EMPLEADO MODIFY nombre VARCHAR2(80) CONSTRAINT empleado_nombre_nn NOT NULL;
ALTER TABLE EMPLEADO MODIFY ap_patE VARCHAR2(80) CONSTRAINT empleado_ap_pate_nn NOT NULL;
ALTER TABLE EMPLEADO MODIFY puesto VARCHAR2(60) CONSTRAINT empleado_puesto_nn NOT NULL;

ALTER TABLE CLIENTE MODIFY nombre VARCHAR2(80) CONSTRAINT cliente_nombre_nn NOT NULL;
ALTER TABLE CLIENTE MODIFY ap_patC VARCHAR2(80) CONSTRAINT cliente_ap_patc_nn NOT NULL;

ALTER TABLE CATEGORIA MODIFY nombre VARCHAR2(80) CONSTRAINT categoria_nombre_nn NOT NULL;

ALTER TABLE PROVEEDOR MODIFY nombre VARCHAR2(120) CONSTRAINT proveedor_nombre_nn NOT NULL;

ALTER TABLE COMPRA MODIFY fecha DATE CONSTRAINT compra_fecha_nn NOT NULL;
ALTER TABLE COMPRA MODIFY total NUMBER(12,2) CONSTRAINT compra_total_nn NOT NULL;
ALTER TABLE COMPRA MODIFY metodo_pago VARCHAR2(30) CONSTRAINT compra_metodo_pago_nn NOT NULL;
ALTER TABLE COMPRA MODIFY id_empleado NUMBER CONSTRAINT compra_id_empleado_nn NOT NULL;
ALTER TABLE COMPRA MODIFY id_cliente NUMBER CONSTRAINT compra_id_cliente_nn NOT NULL;

ALTER TABLE PRODUCTO MODIFY nombre VARCHAR2(120) CONSTRAINT producto_nombre_nn NOT NULL;
ALTER TABLE PRODUCTO MODIFY precio NUMBER(12,2) CONSTRAINT producto_precio_nn NOT NULL;
ALTER TABLE PRODUCTO MODIFY cantidad_disponible NUMBER(10,2) CONSTRAINT producto_cant_disp_nn NOT NULL;
ALTER TABLE PRODUCTO MODIFY id_categoria NUMBER CONSTRAINT producto_id_categoria_nn NOT NULL;

ALTER TABLE DETALLE_COMPRA MODIFY cantidad NUMBER(10) CONSTRAINT incluye_cantidad_nn NOT NULL;

--  Restricciones UNIQUE
ALTER TABLE CATEGORIA ADD CONSTRAINT categoria_nombre_uq UNIQUE (nombre);
ALTER TABLE CLIENTE ADD CONSTRAINT cliente_correo_uq UNIQUE (correo);
ALTER TABLE PROVEEDOR ADD CONSTRAINT proveedor_correo_uq UNIQUE (correo);

--  Restricciones CHECK
ALTER TABLE COMPRA ADD CONSTRAINT compra_total CHECK (total >= 0);
ALTER TABLE COMPRA ADD CONSTRAINT compra_metodo_pago CHECK (metodo_pago IN ('EFECTIVO', 'TRANSFERENCIA_BANCARIA'));
ALTER TABLE PRODUCTO ADD CONSTRAINT producto_precio CHECK (precio >= 0);
ALTER TABLE PRODUCTO ADD CONSTRAINT producto_cantidad_disponible CHECK (cantidad_disponible >= 0);
ALTER TABLE DETALLE_COMPRA ADD CONSTRAINT incluye_cantidad CHECK (cantidad > 0);

DESCRIBE EMPLEADO;
DESCRIBE CLIENTE;
DESCRIBE CATEGORIA;
DESCRIBE COMPRA;
DESCRIBE PRODUCTO;
DESCRIBE proveedor;
DESCRIBE DETALLE_COMPRA;
DESCRIBE PRODUCTO_PROVEEDOR;


-- INSERTAR DATOS A LAS TABLAS
-- 1. EMPLEADO (id_empleado, nombre, ap_patE, ap_matE, telefono, puesto, horario)
INSERT INTO EMPLEADO VALUES (1, 'Carlos', 'Mendoza', 'Ruiz', '5512345678', 'Cajero', '08:00 - 16:00');
INSERT INTO EMPLEADO VALUES (2, 'Mariana', 'Silva', 'Ortiz', '5587654321', 'Encargada de piso', '12:00 - 20:00');
INSERT INTO EMPLEADO VALUES (3, 'Jorge', 'Vargas', 'Luna', '5523456789', 'Almacenista', '07:00 - 15:00');
INSERT INTO EMPLEADO VALUES (4, 'Elena', 'Reyes', 'Cruz', '5598765432', 'Cajera', '14:00 - 22:00');
INSERT INTO EMPLEADO VALUES (5, 'Fernando', 'Gomez', 'Nava', '5534567890', 'Supervisor', '09:00 - 17:00');

-- 2. CLIENTE (id_cliente, nombre, ap_patC, ap_matC, telefono, correo)
INSERT INTO CLIENTE VALUES (1, 'Sofia', 'Hernandez', 'Lopez', '7221112233', 'sofia.hernandez@correo.com');
INSERT INTO CLIENTE VALUES (2, 'Diego', 'Ramirez', 'Castillo', '7224445566', 'diego.ramirez@correo.com');
INSERT INTO CLIENTE VALUES (3, 'Valeria', 'Morales', 'Diaz', '7227778899', 'valeria.morales@correo.com');
INSERT INTO CLIENTE VALUES (4, 'Luis', 'Torres', 'Flores', '7222223344', 'luis.torres@correo.com');
INSERT INTO CLIENTE VALUES (5, 'Camila', 'Pena', 'Soto', '7225556677', 'camila.pena@correo.com');

-- 3. CATEGORIA (id_categoria, nombre)
INSERT INTO CATEGORIA VALUES (1, 'Libros y libretas');
INSERT INTO CATEGORIA VALUES (2, 'Escritura');
INSERT INTO CATEGORIA VALUES (3, 'Papel y cartulinas');
INSERT INTO CATEGORIA VALUES (4, 'Arte y manualidades');
INSERT INTO CATEGORIA VALUES (5, 'Oficina y escolares');
INSERT INTO CATEGORIA VALUES (6, 'Impresiones y copias');

-- 4. PROVEEDOR (id_proveedor, nombre, telefono, direccion, correo)
INSERT INTO PROVEEDOR VALUES (1, 'Distribuidora Papelera', '7229876543', 'Av. Hidalgo 120, Jocotitlan', 'ventas@papeleraelcampo.com');
INSERT INTO PROVEEDOR VALUES (2, 'Mayoreo Escolar del Valle', '7125558899', 'Carretera Toluca-Atlacomulco Km 45', 'contacto@mayoreoescolar.com');
INSERT INTO PROVEEDOR VALUES (3, 'Papelera del Centro', '7223334455', 'Calle Juarez 45, Toluca', 'pedidos@papeleradelcentro.com');
INSERT INTO PROVEEDOR VALUES (4, 'Cuadernos y Libretas ', '7126667788', 'Km 12 Carretera Ixtlahuaca', 'info@cuadernossierra.com');
INSERT INTO PROVEEDOR VALUES (5, 'Arte y Manualidades Norte', '7228889900', 'Blvd. Aeropuerto 310, Toluca', 'ventas@artenorte.com');

-- 5. COMPRA (id_compra, fecha, total, metodo_pago, id_empleado, id_cliente)
INSERT INTO COMPRA VALUES (1, DATE '2026-12-07', 240.00, 'EFECTIVO', 1, 1);
INSERT INTO COMPRA VALUES (2, DATE '2026-12-07', 470.00, 'TRANSFERENCIA_BANCARIA', 2, 2);
INSERT INTO COMPRA VALUES (3, DATE '2026-12-07', 165.00, 'EFECTIVO', 3, 3);
INSERT INTO COMPRA VALUES (4, DATE '2026-12-07', 820.00, 'TRANSFERENCIA_BANCARIA', 4, 4);
INSERT INTO COMPRA VALUES (5, DATE '2026-12-07', 390.00, 'EFECTIVO', 5, 5);

-- 6. PRODUCTO (id_producto, nombre, precio, cantidad_disponible, id_categoria)
INSERT INTO PRODUCTO VALUES (1, 'Cuaderno profesional 100 hojas', 45.00, 30, 1);
INSERT INTO PRODUCTO VALUES (2, 'Caja de boligrafos azules 36 pzas', 120.00, 15, 2);
INSERT INTO PRODUCTO VALUES (3, 'Paquete de hojas blancas carta 500 pzas', 150.00, 20, 3);
INSERT INTO PRODUCTO VALUES (4, 'Set de pinturas acrilicas 12 colores', 260.00, 12, 4);
INSERT INTO PRODUCTO VALUES (5, 'Calculadora cientifica', 380.00, 10, 5);
INSERT INTO PRODUCTO VALUES (6, 'Tijeras escolares punta roma', 28.00, 40, 1);
INSERT INTO PRODUCTO VALUES (7, 'Pegamento en barra 21 g', 18.50, 50, 2);
INSERT INTO PRODUCTO VALUES (8, 'Juego de geometria 4 piezas', 65.00, 25, 3);
INSERT INTO PRODUCTO VALUES (9, 'Marcatextos pastel paquete 6 pzas', 95.00, 18, 4);
INSERT INTO PRODUCTO VALUES (10, 'Carpeta de argollas tamano carta', 75.00, 22, 5);



SELECT * FROM EMPLEADO;
SELECT * FROM CLIENTE;
SELECT * FROM CATEGORIA;
SELECT * FROM COMPRA;
SELECT * FROM PRODUCTO;
SELECT * FROM proveedor;
SELECT * FROM DETALLE_COMPRA;
SELECT * FROM PRODUCTO_PROVEEDOR;

-- ACTUALIZACION DE REGISTROS
UPDATE EMPLEADO SET telefono = '7220001122', horario = '16:00 - 23:00' WHERE id_empleado = 1;
UPDATE EMPLEADO SET puesto = 'Jefa de piso', horario = '10:00 - 18:00' WHERE id_empleado = 2;

UPDATE CLIENTE SET telefono = '7229990011', correo = 'sofia.h.actualizada@correo.com' WHERE id_cliente = 1;
UPDATE CLIENTE SET telefono = '7228881122' WHERE id_cliente = 3;

UPDATE CATEGORIA SET nombre = 'Cuadernos, libretas y blocs' WHERE id_categoria = 1;

UPDATE PROVEEDOR SET telefono = '7227770099', direccion = 'Calle Morelos 88, Jocotitlan' WHERE id_proveedor = 1;

UPDATE COMPRA SET total = 250.00, metodo_pago = 'TRANSFERENCIA_BANCARIA' WHERE id_compra = 1;
UPDATE COMPRA SET metodo_pago = 'EFECTIVO' WHERE id_compra = 2;

UPDATE PRODUCTO SET precio = 50.00, cantidad_disponible = 35 WHERE id_producto = 1;
UPDATE PRODUCTO SET cantidad_disponible = 25 WHERE id_producto = 2;


SELECT * FROM EMPLEADO;
SELECT * FROM CLIENTE;
SELECT * FROM CATEGORIA;
SELECT * FROM COMPRA;
SELECT * FROM PRODUCTO;
SELECT * FROM proveedor;

-- ELIMINACION DE REGISTROS (DELETE)
-- Primero se eliminan los registros hijos (DETALLE_COMPRA y PRODUCTO_PROVEEDOR) para respetar las llaves foraneas
DELETE FROM DETALLE_COMPRA WHERE id_producto IN (2, 4);
DELETE FROM PRODUCTO_PROVEEDOR WHERE id_producto IN (2, 4);

DELETE FROM PRODUCTO WHERE id_producto = 2;
DELETE FROM PRODUCTO WHERE id_producto = 4;



-- CONSULTAS SIMPLES
SELECT id_empleado, nombre, ap_patE, ap_matE, puesto
FROM EMPLEADO WHERE puesto = 'Cajero' OR id_empleado = 2;

SELECT id_producto, nombre, precio, cantidad_disponible, id_categoria
FROM PRODUCTO WHERE precio > 200;

SELECT id_compra, fecha, total, metodo_pago, id_empleado, id_cliente
FROM COMPRA WHERE total > 300;

SELECT *FROM PROVEEDOR WHERE nombre = 'Papelera del Centro';

-- ORDENAMIENTO ORDER BY
-- Orden descendente (DESC)
SELECT id_compra, fecha, total, metodo_pago, id_empleado, id_cliente
FROM COMPRA ORDER BY fecha DESC;

SELECT id_producto, nombre, precio, cantidad_disponible, id_categoria
FROM PRODUCTO ORDER BY precio DESC;

SELECT id_empleado, nombre, ap_patE, ap_matE, puesto
FROM EMPLEADO ORDER BY id_empleado DESC;

-- Orden ascendente (ASC)
SELECT id_producto, nombre, precio, cantidad_disponible
FROM PRODUCTO ORDER BY precio ASC;

SELECT id_compra, fecha, total, metodo_pago
FROM COMPRA ORDER BY total ASC;

SELECT id_cliente, nombre, ap_patC, ap_matC, correo
FROM CLIENTE ORDER BY nombre ASC;

-- 1. Contar el total de productos registrados
SELECT COUNT(*) AS total_productos FROM PRODUCTO;

-- 2. Calcular la suma total del stock disponible y el precio promedio de los productos
SELECT SUM(cantidad_disponible) AS stock_total, AVG(precio) AS precio_promedio
FROM PRODUCTO;

-- 3. Obtener el total máximo y mínimo de las compras
SELECT MAX(total) AS compra_maxima, MIN(total) AS compra_minima FROM COMPRA;

-- 4. Función de conversión para formatear la fecha de la compra
SELECT id_compra, id_empleado, id_cliente, TO_CHAR(fecha, 'DD/MM/YYYY') AS fecha_formateada, total, metodo_pago
FROM COMPRA;

-- Paso 5: Agrupamiento de datos con GROUP BY y condiciones con HAVING
-- 1. Agrupar las compras por método de pago para conocer cuántas hay de cada tipo
SELECT metodo_pago, COUNT(*) AS cantidad_por_metodo
FROM COMPRA GROUP BY metodo_pago;

-- 2. Agrupar los productos por categoría y mostrar aquellas cuyo precio promedio sea mayor o igual a 150
SELECT id_categoria, AVG(precio) AS promedio_precio
FROM PRODUCTO GROUP BY id_categoria
HAVING AVG(precio) >= 150;

-- Crear usuarios

ALTER SESSION SET "_ORACLE_SCRIPT" = TRUE;

CREATE USER violeta IDENTIFIED BY violeta23;
CREATE USER Leonel IDENTIFIED BY Ale456;
CREATE USER Luis IDENTIFIED BY luis789;
CREATE USER Kimberly IDENTIFIED BY kim2026;
CREATE USER Ingrid IDENTIFIED BY ingrid99;

-- Configure las propiedades necesarias del usuario, como contraseña y espacio de trabajo

ALTER USER violeta DEFAULT TABLESPACE users QUOTA 50M ON users;
ALTER USER Leonel DEFAULT TABLESPACE users QUOTA 50M ON users;
ALTER USER Luis DEFAULT TABLESPACE users QUOTA 50M ON users;
ALTER USER Kimberly DEFAULT TABLESPACE users QUOTA 50M ON users;
ALTER USER Ingrid DEFAULT TABLESPACE users QUOTA 50M ON users;

-- Verifique que los usuarios creados puedan autenticarse correctamente en la base de datos.

GRANT CREATE SESSION TO violeta;
GRANT CREATE SESSION TO Leonel;
GRANT CREATE SESSION TO Luis;
GRANT CREATE SESSION TO Kimberly;
GRANT CREATE SESSION TO Ingrid;


-- Asigne privilegios mediante la sentencia GRANT

-- 1. Privilegios de Administración Global (Violeta)
GRANT SELECT, INSERT, UPDATE, DELETE ON EMPLEADO TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON CLIENTE TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON CATEGORIA TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON PROVEEDOR TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON COMPRA TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON PRODUCTO TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON DETALLE_COMPRA TO violeta;
GRANT SELECT, INSERT, UPDATE, DELETE ON PRODUCTO_PROVEEDOR TO violeta;

-- 2. Privilegios Operativos de Ventas y Clientes (Leonel)
GRANT SELECT, INSERT, UPDATE ON COMPRA TO Leonel;
GRANT SELECT, INSERT, UPDATE ON DETALLE_COMPRA TO Leonel;
GRANT SELECT, INSERT, UPDATE ON CLIENTE TO Leonel;
GRANT SELECT ON PRODUCTO TO Leonel;
GRANT SELECT ON EMPLEADO TO Leonel;

-- 3. Privilegios Operativos de Inventario y Catálogo (Luis)
GRANT SELECT, INSERT, UPDATE, DELETE ON PRODUCTO TO Luis;
GRANT SELECT, INSERT, UPDATE, DELETE ON CATEGORIA TO Luis;
GRANT SELECT ON PROVEEDOR TO Luis;
GRANT SELECT ON PRODUCTO_PROVEEDOR TO Luis;
GRANT SELECT ON DETALLE_COMPRA TO Luis;

-- 4. Privilegios Operativos de Proveedores (Kimberly)
GRANT SELECT, INSERT, UPDATE, DELETE ON PROVEEDOR TO Kimberly;
GRANT SELECT, INSERT, UPDATE ON PRODUCTO_PROVEEDOR TO Kimberly;
GRANT SELECT ON PRODUCTO TO Kimberly;
GRANT SELECT ON CATEGORIA TO Kimberly;

-- 5. Privilegios de Consulta y Auditoría (Ingrid)
GRANT SELECT ON COMPRA TO Ingrid;
GRANT SELECT ON DETALLE_COMPRA TO Ingrid;
GRANT SELECT ON PRODUCTO TO Ingrid;
GRANT SELECT ON CLIENTE TO Ingrid;

SELECT grantee, table_name, privilege
FROM all_tab_privs
WHERE UPPER(grantee) IN ('VIOLETA', 'LEONEL', 'LUIS', 'KIMBERLY', 'INGRID')
ORDER BY grantee, table_name;

-- Otorgue permisos sobre objetos específicos de la base de datos, como tablas o vistas

-- VIOLETA: Gestión total y supervisión general
GRANT SELECT, INSERT, UPDATE, DELETE ON EMPLEADO TO violeta;

CREATE OR REPLACE VIEW vw_resumen_compras AS
SELECT c.id_compra,
       c.fecha,
       c.total,
       c.metodo_pago,
       cl.nombre || ' ' || cl.ap_patC AS nombre_cliente,
       e.nombre || ' ' || e.ap_patE AS nombre_empleado
FROM COMPRA c
JOIN CLIENTE cl ON c.id_cliente = cl.id_cliente
JOIN EMPLEADO e ON c.id_empleado = e.id_empleado;

GRANT SELECT ON vw_resumen_compras TO violeta;

-- LEONEL: Registro de ventas y consulta de catálogo
GRANT SELECT, INSERT, UPDATE ON COMPRA TO Leonel;
GRANT SELECT, INSERT, UPDATE ON DETALLE_COMPRA TO Leonel;
GRANT SELECT ON PRODUCTO TO Leonel;

CREATE OR REPLACE VIEW vw_ventas_clientes AS
SELECT c.id_compra,
       c.fecha,
       c.total,
       c.metodo_pago,
       cl.id_cliente,
       cl.nombre,
       cl.ap_patC
FROM COMPRA c
JOIN CLIENTE cl ON c.id_cliente = cl.id_cliente;

GRANT SELECT ON vw_ventas_clientes TO Leonel;

-- LUIS: Control directo de inventario y stock
GRANT SELECT, INSERT, UPDATE, DELETE ON PRODUCTO TO Luis;
GRANT SELECT, INSERT, UPDATE, DELETE ON CATEGORIA TO Luis;
GRANT SELECT ON PROVEEDOR TO Luis;

CREATE OR REPLACE VIEW vw_inventario_productos AS
SELECT p.id_producto,
       p.nombre AS nombre_producto,
       p.precio,
       p.cantidad_disponible,
       cat.nombre AS nombre_categoria
FROM PRODUCTO p
JOIN CATEGORIA cat ON p.id_categoria = cat.id_categoria;

GRANT SELECT, UPDATE ON vw_inventario_productos TO Luis;

-- KIMBERLY: Gestión de proveedores y suministro
GRANT SELECT, INSERT, UPDATE, DELETE ON PROVEEDOR TO Kimberly;
GRANT SELECT, INSERT, UPDATE ON PRODUCTO_PROVEEDOR TO Kimberly;
GRANT SELECT ON PRODUCTO TO Kimberly;

CREATE OR REPLACE VIEW vw_proveedores_productos AS
SELECT pr.id_proveedor,
       pr.nombre AS nombre_proveedor,
       pr.telefono,
       p.id_producto,
       p.nombre AS nombre_producto
FROM PRODUCTO_PROVEEDOR s
JOIN PROVEEDOR pr ON s.id_proveedor = pr.id_proveedor
JOIN PRODUCTO p ON s.id_producto = p.id_producto;

GRANT SELECT ON vw_proveedores_productos TO Kimberly;

-- INGRID: Consulta ejecutiva y auditoría
GRANT SELECT ON COMPRA TO Ingrid;
GRANT SELECT ON PRODUCTO TO Ingrid;
GRANT SELECT ON CLIENTE TO Ingrid;

CREATE OR REPLACE VIEW vw_auditoria_ventas AS
SELECT metodo_pago,
       COUNT(*) AS total_compras,
       SUM(total) AS monto_total
FROM COMPRA
GROUP BY metodo_pago;

GRANT SELECT ON vw_auditoria_ventas TO Ingrid;

-- Ejemplos de revocación de privilegios y prueba de restricción
REVOKE UPDATE ON CLIENTE FROM Leonel;
REVOKE DELETE ON CATEGORIA FROM Luis;

-- Prueba de restriccion: ejecutar conectado como un usuario SIN permiso de UPDATE (por ejemplo Ingrid).
-- Debe marcar error ORA-01031: privilegios insuficientes.
UPDATE SYSTEM.PRODUCTO SET precio = 999 WHERE id_producto = 1;

-- Crear roles por área
CREATE ROLE rol_ventas;
CREATE ROLE rol_inventario;
CREATE ROLE rol_proveedores;
CREATE ROLE rol_auditoria;

-- Asignar privilegios al rol de ventas
GRANT SELECT, INSERT, UPDATE ON COMPRA TO rol_ventas;
GRANT SELECT, INSERT, UPDATE ON DETALLE_COMPRA TO rol_ventas;
GRANT SELECT ON CLIENTE TO rol_ventas;
GRANT SELECT ON PRODUCTO TO rol_ventas;

-- Asignar privilegios al rol de inventario
GRANT SELECT, INSERT, UPDATE, DELETE ON PRODUCTO TO rol_inventario;
GRANT SELECT, INSERT, UPDATE, DELETE ON CATEGORIA TO rol_inventario;
GRANT SELECT ON PROVEEDOR TO rol_inventario;

-- Asignar privilegios al rol de proveedores
GRANT SELECT, INSERT, UPDATE, DELETE ON PROVEEDOR TO rol_proveedores;
GRANT SELECT, INSERT, UPDATE ON PRODUCTO_PROVEEDOR TO rol_proveedores;
GRANT SELECT ON PRODUCTO TO rol_proveedores;

-- Asignar privilegios al rol de auditoría
GRANT SELECT ON COMPRA TO rol_auditoria;
GRANT SELECT ON DETALLE_COMPRA TO rol_auditoria;
GRANT SELECT ON PRODUCTO TO rol_auditoria;
GRANT SELECT ON CLIENTE TO rol_auditoria;

-- Asociar los roles a cada usuario
GRANT rol_ventas TO Leonel;
GRANT rol_inventario TO Luis;
GRANT rol_proveedores TO Kimberly;
GRANT rol_auditoria TO Ingrid;

-- 1. Documentación de Usuarios y Privilegios de Sistema
SELECT grantee, privilege
FROM dba_sys_privs
WHERE grantee IN ('VIOLETA', 'LEONEL', 'LUIS', 'KIMBERLY', 'INGRID');

-- 2. Documentación de Roles Creados y Asignación a Usuarios
SELECT grantee, granted_role
FROM dba_role_privs
WHERE grantee IN ('VIOLETA', 'LEONEL', 'LUIS', 'KIMBERLY', 'INGRID')
   OR granted_role IN ('ROL_VENTAS', 'ROL_INVENTARIO', 'ROL_PROVEEDORES', 'ROL_AUDITORIA');

-- 3. Documentación de Privilegios Otorgados a Roles y Usuarios sobre Objetos
SELECT grantee, table_name, privilege
FROM dba_tab_privs
WHERE grantee IN ('VIOLETA', 'LEONEL', 'LUIS', 'KIMBERLY', 'INGRID', 'ROL_VENTAS', 'ROL_INVENTARIO', 'ROL_PROVEEDORES', 'ROL_AUDITORIA')
ORDER BY grantee, table_name;

SET SERVEROUTPUT ON;

-- 1. Bloque anónimo PL/SQL
DECLARE
    v_total_productos NUMBER;
    v_nombre_sistema  VARCHAR2(50) := 'Papeleria LULU';
BEGIN
    SELECT COUNT(*) INTO v_total_productos FROM PRODUCTO;
    DBMS_OUTPUT.PUT_LINE('Sistema: ' || v_nombre_sistema);
    DBMS_OUTPUT.PUT_LINE('Total de productos registrados: ' || v_total_productos);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- 2. Procedimiento almacenado: registra un producto en DETALLE_COMPRA y descuenta stock en PRODUCTO
--    Si el producto ya estaba en la compra, suma la cantidad (la PK compuesta no permite duplicados)
CREATE OR REPLACE PROCEDURE sp_registrar_detalle_compra (
    p_id_compra   IN DETALLE_COMPRA.id_compra%TYPE,
    p_id_producto IN PRODUCTO.id_producto%TYPE,
    p_cantidad    IN NUMBER
)
IS
    v_nombre_producto PRODUCTO.nombre%TYPE;
    v_stock           PRODUCTO.cantidad_disponible%TYPE;
BEGIN
    SELECT nombre, cantidad_disponible
      INTO v_nombre_producto, v_stock
      FROM PRODUCTO
     WHERE id_producto = p_id_producto;

    UPDATE DETALLE_COMPRA
       SET cantidad = cantidad + p_cantidad
     WHERE id_compra = p_id_compra
       AND id_producto = p_id_producto;

    IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO DETALLE_COMPRA (id_compra, id_producto, cantidad)
        VALUES (p_id_compra, p_id_producto, p_cantidad);
    END IF;

    UPDATE PRODUCTO
       SET cantidad_disponible = cantidad_disponible - p_cantidad
     WHERE id_producto = p_id_producto;

    COMMIT;

    DBMS_OUTPUT.PUT_LINE('Detalle registrado para ' || v_nombre_producto ||
                         '. Stock restante: ' || (v_stock - p_cantidad));
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20001, 'Error en el procedimiento: ' || SQLERRM);
END sp_registrar_detalle_compra;
/

SELECT id_compra, total FROM COMPRA;
SELECT id_producto, nombre, cantidad_disponible FROM PRODUCTO;

SET SERVEROUTPUT ON;
EXEC sp_registrar_detalle_compra(1, 1, 2);

SELECT * FROM DETALLE_COMPRA;
SELECT id_producto, cantidad_disponible FROM PRODUCTO WHERE id_producto = 1;

-- =====================================================
-- 3. FUNCIÓN
--    Calcula el monto total acumulado de compras de un cliente
-- =====================================================
CREATE OR REPLACE FUNCTION fn_total_compras_cliente (
    p_id_cliente IN NUMBER
)
RETURN NUMBER
IS
    v_total NUMBER;
BEGIN
    SELECT NVL(SUM(c.total), 0)
      INTO v_total
      FROM COMPRA c
     WHERE c.id_cliente = p_id_cliente;

    RETURN v_total;
EXCEPTION
    WHEN OTHERS THEN
        RETURN NULL;
END fn_total_compras_cliente;
/

SELECT id_cliente,  id_compra,  fecha,  total,  metodo_pago
  FROM COMPRA ORDER BY id_cliente, id_compra;

SELECT fn_total_compras_cliente(1) AS total_cliente_1 FROM dual;
SELECT fn_total_compras_cliente(2) AS total_cliente_2 FROM dual;
SELECT fn_total_compras_cliente(3) AS total_cliente_3 FROM dual;
SELECT fn_total_compras_cliente(4) AS total_cliente_4 FROM dual;

SELECT id_cliente,
       nombre,
       fn_total_compras_cliente(id_cliente) AS total_compras
  FROM CLIENTE
 ORDER BY total_compras DESC;

-- =====================================================
-- 4. TABLA DE AUDITORÍA Y TRIGGER DE STOCK
-- =====================================================
-- DROP que no falla si la tabla todavia no existe
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE auditoria_stock PURGE';
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE != -942 THEN
            RAISE;
        END IF;
END;
/

CREATE TABLE auditoria_stock (
    id_auditoria   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_producto    NUMBER,
    stock_anterior NUMBER(10,2),
    stock_nuevo    NUMBER(10,2),
    usuario        VARCHAR2(30),
    fecha_cambio   DATE
);

CREATE OR REPLACE TRIGGER trg_auditoria_stock
AFTER UPDATE OF cantidad_disponible ON PRODUCTO
FOR EACH ROW
BEGIN
    IF :OLD.cantidad_disponible <> :NEW.cantidad_disponible THEN
        INSERT INTO auditoria_stock (id_producto, stock_anterior, stock_nuevo, usuario, fecha_cambio)
        VALUES (:OLD.id_producto, :OLD.cantidad_disponible, :NEW.cantidad_disponible, USER, SYSDATE);
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20002, 'Error en el trigger');
END trg_auditoria_stock;
/

-- Prueba 1: UPDATE directo
UPDATE PRODUCTO SET cantidad_disponible = 100 WHERE id_producto = 1;
COMMIT;
SELECT * FROM auditoria_stock;

-- Prueba 2: disparo desde el procedimiento (trigger + procedure juntos)
EXEC sp_registrar_detalle_compra(1, 1, 5);
SELECT * FROM auditoria_stock ORDER BY id_auditoria;

-- Prueba 3: UPDATE de otra columna (NO debe generar auditoría)
UPDATE PRODUCTO SET precio = 150 WHERE id_producto = 1;
COMMIT;
SELECT COUNT(*) AS registros_auditoria FROM auditoria_stock;