CREATE DATABASE BancoDB;
GO

USE BancoDB;
GO

CREATE TABLE clientes (
    id_cliente INT PRIMARY KEY,
    nombre VARCHAR(50),
    ciudad VARCHAR(50)
);

CREATE TABLE cuentas (
    id_cuenta INT PRIMARY KEY,
    id_cliente INT,
    saldo DECIMAL(10,2),
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE transacciones (
    id_transaccion INT PRIMARY KEY,
    id_cuenta INT,
    monto DECIMAL(10,2),
    tipo VARCHAR(20),
    fecha DATETIME,
    FOREIGN KEY (id_cuenta) REFERENCES cuentas(id_cuenta)
);


INSERT INTO clientes VALUES
(1,'Juan','Lima'),
(2,'Maria','Lima'),
(3,'Carlos','Arequipa');

INSERT INTO cuentas VALUES
(101,1,500),
(102,2,1000),
(103,3,300);

INSERT INTO transacciones VALUES
(1,101,50,'compra','2026-04-01 10:00'),
(2,101,400,'retiro','2026-04-01 11:00'),
(3,102,200,'compra','2026-04-01 12:00'),
(4,102,900,'retiro','2026-04-01 12:05'),/*transaccion sospechosa*/
(5,103,50,'compra','2026-04-01 13:00'),
(6,103,250,'retiro','2026-04-01 13:10');/*transaccion sospechosa*/

/*consulta para obtener transacciones altas sospeechosas*/
SELECT *
FROM transacciones
WHERE monto > 500;

/*consulta para detectar movimientos grandes muy seguidas*/
SELECT t1.id_cuenta, t1.fecha, t2.fecha
FROM transacciones t1
JOIN transacciones t2 
ON t1.id_cuenta = t2.id_cuenta
AND t1.id_transaccion <> t2.id_transaccion
AND ABS(DATEDIFF(MINUTE, t1.fecha, t2.fecha)) < 10;

/*Clientes que mueven mucho dinero por lo tanto son de  alto riesgo*/
SELECT c.nombre, SUM(t.monto) AS total_movido
FROM clientes c
JOIN cuentas cu ON c.id_cliente = cu.id_cliente
JOIN transacciones t ON cu.id_cuenta = t.id_cuenta
GROUP BY c.nombre
HAVING SUM(t.monto) > 800;

/*con esta consulta podremos observar cuentas con muchos retiros*/
SELECT id_cuenta, COUNT(*) AS retiros
FROM transacciones
WHERE tipo = 'retiro'
GROUP BY id_cuenta
HAVING COUNT(*) > 1;

/*con esta consulta obtienes transacciones anteriores de cada cuenta */
SELECT 
    id_cuenta,
    fecha,
    monto,
    LAG(monto) OVER (PARTITION BY id_cuenta ORDER BY fecha) AS monto_anterior
FROM transacciones;

/*con esta consulta detectamos cambios bruscos q por lon tanto serian posibles fraudes*/
SELECT *
FROM (
    SELECT 
        id_cuenta,
        fecha,
        monto,
        LAG(monto) OVER (PARTITION BY id_cuenta ORDER BY fecha) AS monto_anterior
    FROM transacciones
) t
WHERE monto > monto_anterior * 2;

/*con esta consulta detectamos moviemientos muy rapidos en este caso seria transacciones en menos de 5minutos es = alerta*/
SELECT *
FROM (
    SELECT 
        id_cuenta,
        fecha,
        LAG(fecha) OVER (PARTITION BY id_cuenta ORDER BY fecha) AS fecha_anterior
    FROM transacciones
) t
WHERE DATEDIFF(MINUTE, fecha_anterior, fecha) < 5;

/*con este select conseguimos un ranking de clientes mas riesgosos*/
SELECT 
    c.nombre,
    SUM(t.monto) AS total_movido,
    RANK() OVER (ORDER BY SUM(t.monto) DESC) AS ranking_riesgo
FROM clientes c
JOIN cuentas cu ON c.id_cliente = cu.id_cliente
JOIN transacciones t ON cu.id_cuenta = t.id_cuenta
GROUP BY c.nombre;

/*con esta consulta podremos observar q si supera el promedion por mucho es un comportamiento extraño*/
SELECT *
FROM (
    SELECT 
        id_cuenta,
        monto,
        AVG(monto) OVER (PARTITION BY id_cuenta) AS promedio
    FROM transacciones
) t
WHERE monto > promedio * 1.5;
