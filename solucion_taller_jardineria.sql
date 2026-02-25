USE Tienda;

-- PARTE 1 (consultas basicas)

-- 1) aca saco codigo de oficina y ciudad
SELECT codigo_oficina, ciudad
FROM oficina;

-- 2) oficinas que estan en espana (o escrito como spain)
SELECT ciudad, telefono
FROM oficina
WHERE pais IN ('Spain', 'Espana', 'España');

-- 3) empleados que tienen jefe con codigo 7
SELECT nombre, apellido1, apellido2, email
FROM empleado
WHERE codigo_jefe = 7;

-- 4) el jefe principal (el que no tiene jefe)
SELECT puesto, nombre, apellido1, apellido2, email
FROM empleado
WHERE codigo_jefe IS NULL;

-- 5) empleados que no son representantes de ventas
SELECT nombre, apellido1, apellido2, puesto
FROM empleado
WHERE puesto <> 'Representante Ventas';

-- 6) clientes del pais espana
SELECT nombre_cliente
FROM cliente
WHERE pais IN ('Spain', 'Espana', 'España');

-- 7) estados de pedido sin repetir
SELECT DISTINCT estado
FROM pedido;

-- 8) clientes que pagaron en 2008 (sin repetir)
SELECT DISTINCT codigo_cliente
FROM pago
WHERE YEAR(fecha_pago) = 2008;

-- 9) pedidos rechazados en 2009
SELECT *
FROM pedido
WHERE estado = 'Rechazado'
  AND YEAR(fecha_pedido) = 2009;

-- 10) pedidos entregados en enero (cualquier ano)
SELECT *
FROM pedido
WHERE estado = 'Entregado'
  AND MONTH(fecha_entrega) = 1;

-- 11) pagos por paypal en 2008 ordenados de mayor a menor
SELECT *
FROM pago
WHERE LOWER(forma_pago) = 'paypal'
  AND YEAR(fecha_pago) = 2008
ORDER BY total DESC;

-- 12) formas de pago sin repetir
SELECT DISTINCT forma_pago
FROM pago;

-- 13) productos ornamentales con stock mayor a 100
SELECT codigo_producto, nombre, cantidad_en_stock, precio_venta
FROM producto
WHERE gama = 'Ornamentales'
  AND cantidad_en_stock > 100
ORDER BY precio_venta DESC;

-- 14) clientes de madrid con representante 11 o 30
SELECT *
FROM cliente
WHERE ciudad = 'Madrid'
  AND codigo_empleado_rep_ventas IN (11, 30);

-- PARTE 2 (joins)

-- 1) cliente con su representante
SELECT c.nombre_cliente,
       e.nombre AS nombre_representante,
       e.apellido1 AS apellido_representante,
       e.apellido2 AS apellido2_representante
FROM cliente c
JOIN empleado e ON c.codigo_empleado_rep_ventas = e.codigo_empleado;

-- 2) clientes que si tienen pagos + su representante
SELECT DISTINCT c.nombre_cliente,
       e.nombre AS nombre_representante,
       e.apellido1 AS apellido_representante,
       e.apellido2 AS apellido2_representante
FROM cliente c
JOIN pago p ON c.codigo_cliente = p.codigo_cliente
JOIN empleado e ON c.codigo_empleado_rep_ventas = e.codigo_empleado;

-- 3) clientes sin pagos + su representante
SELECT c.nombre_cliente,
       e.nombre AS nombre_representante,
       e.apellido1 AS apellido_representante,
       e.apellido2 AS apellido2_representante
FROM cliente c
LEFT JOIN pago p ON c.codigo_cliente = p.codigo_cliente
LEFT JOIN empleado e ON c.codigo_empleado_rep_ventas = e.codigo_empleado
WHERE p.codigo_cliente IS NULL;

-- 4) clientes con pagos + representante + ciudad de oficina
SELECT DISTINCT c.nombre_cliente,
       CONCAT(e.nombre, ' ', e.apellido1, IFNULL(CONCAT(' ', e.apellido2), '')) AS representante,
       o.ciudad AS ciudad_oficina
FROM cliente c
JOIN pago p ON c.codigo_cliente = p.codigo_cliente
JOIN empleado e ON c.codigo_empleado_rep_ventas = e.codigo_empleado
JOIN oficina o ON e.codigo_oficina = o.codigo_oficina;

-- 5) direccion de oficinas que tienen clientes en fuenlabrada
SELECT DISTINCT o.codigo_oficina,
       o.linea_direccion1,
       o.linea_direccion2,
       o.ciudad,
       o.pais
FROM oficina o
JOIN empleado e ON o.codigo_oficina = e.codigo_oficina
JOIN cliente c ON e.codigo_empleado = c.codigo_empleado_rep_ventas
WHERE c.ciudad = 'Fuenlabrada';

-- 6) empleado con su jefe
SELECT e.codigo_empleado,
       CONCAT(e.nombre, ' ', e.apellido1) AS empleado,
       CONCAT(j.nombre, ' ', j.apellido1) AS jefe
FROM empleado e
LEFT JOIN empleado j ON e.codigo_jefe = j.codigo_empleado;

-- 7) empleado + jefe + jefe del jefe
SELECT e.codigo_empleado,
       CONCAT(e.nombre, ' ', e.apellido1) AS empleado,
       CONCAT(j.nombre, ' ', j.apellido1) AS jefe,
       CONCAT(jj.nombre, ' ', jj.apellido1) AS jefe_del_jefe
FROM empleado e
LEFT JOIN empleado j ON e.codigo_jefe = j.codigo_empleado
LEFT JOIN empleado jj ON j.codigo_jefe = jj.codigo_empleado;

-- 8) clientes con retraso en entrega
SELECT DISTINCT c.codigo_cliente, c.nombre_cliente
FROM cliente c
JOIN pedido pe ON c.codigo_cliente = pe.codigo_cliente
WHERE pe.fecha_entrega > pe.fecha_esperada;

-- 9) gamas que compro cada cliente
SELECT DISTINCT c.codigo_cliente, c.nombre_cliente, pr.gama
FROM cliente c
JOIN pedido pe ON c.codigo_cliente = pe.codigo_cliente
JOIN detalle_pedido dp ON pe.codigo_pedido = dp.codigo_pedido
JOIN producto pr ON dp.codigo_producto = pr.codigo_producto
ORDER BY c.codigo_cliente, pr.gama;

-- PARTE 3 (subconsultas / outer joins)

-- 1) clientes sin pagos
SELECT c.codigo_cliente, c.nombre_cliente
FROM cliente c
LEFT JOIN pago p ON c.codigo_cliente = p.codigo_cliente
WHERE p.codigo_cliente IS NULL;

-- 2) clientes sin pedidos
SELECT c.codigo_cliente, c.nombre_cliente
FROM cliente c
LEFT JOIN pedido pe ON c.codigo_cliente = pe.codigo_cliente
WHERE pe.codigo_cliente IS NULL;

-- 3) clientes sin pagos ni pedidos
SELECT c.codigo_cliente, c.nombre_cliente
FROM cliente c
LEFT JOIN pago p ON c.codigo_cliente = p.codigo_cliente
LEFT JOIN pedido pe ON c.codigo_cliente = pe.codigo_cliente
WHERE p.codigo_cliente IS NULL
  AND pe.codigo_cliente IS NULL;

-- 4) empleados sin oficina asociada
SELECT e.codigo_empleado, e.nombre, e.apellido1, e.codigo_oficina
FROM empleado e
LEFT JOIN oficina o ON e.codigo_oficina = o.codigo_oficina
WHERE o.codigo_oficina IS NULL;

-- 5) empleados sin clientes
SELECT e.codigo_empleado, e.nombre, e.apellido1
FROM empleado e
LEFT JOIN cliente c ON e.codigo_empleado = c.codigo_empleado_rep_ventas
WHERE c.codigo_cliente IS NULL;

-- 6) empleados sin clientes + datos de oficina
SELECT e.codigo_empleado,
       e.nombre,
       e.apellido1,
       o.codigo_oficina,
       o.ciudad,
       o.telefono
FROM empleado e
LEFT JOIN cliente c ON e.codigo_empleado = c.codigo_empleado_rep_ventas
LEFT JOIN oficina o ON e.codigo_oficina = o.codigo_oficina
WHERE c.codigo_cliente IS NULL;

-- 7) productos que nunca salieron en pedidos
SELECT p.codigo_producto, p.nombre
FROM producto p
LEFT JOIN detalle_pedido dp ON p.codigo_producto = dp.codigo_producto
WHERE dp.codigo_producto IS NULL;

-- 8) esos productos olvidados pero mostrando descripcion e imagen
SELECT p.nombre,
       p.descripcion,
       gp.imagen
FROM producto p
LEFT JOIN detalle_pedido dp ON p.codigo_producto = dp.codigo_producto
LEFT JOIN gama_producto gp ON p.gama = gp.gama
WHERE dp.codigo_producto IS NULL;

-- 9) oficinas sin reps de ventas que vendieran frutales
SELECT o.codigo_oficina, o.ciudad, o.pais
FROM oficina o
WHERE NOT EXISTS (
    SELECT 1
    FROM empleado e
    JOIN cliente c ON e.codigo_empleado = c.codigo_empleado_rep_ventas
    JOIN pedido pe ON c.codigo_cliente = pe.codigo_cliente
    JOIN detalle_pedido dp ON pe.codigo_pedido = dp.codigo_pedido
    JOIN producto pr ON dp.codigo_producto = pr.codigo_producto
    WHERE e.codigo_oficina = o.codigo_oficina
      AND e.puesto = 'Representante Ventas'
      AND pr.gama = 'Frutales'
);

-- 10) clientes con pedidos pero sin pagos
SELECT c.codigo_cliente, c.nombre_cliente
FROM cliente c
WHERE EXISTS (
    SELECT 1
    FROM pedido pe
    WHERE pe.codigo_cliente = c.codigo_cliente
)
  AND NOT EXISTS (
    SELECT 1
    FROM pago p
    WHERE p.codigo_cliente = c.codigo_cliente
);

-- 11) empleados sin clientes y el nombre de su jefe
SELECT e.codigo_empleado,
       CONCAT(e.nombre, ' ', e.apellido1) AS empleado,
       CONCAT(j.nombre, ' ', j.apellido1) AS jefe
FROM empleado e
LEFT JOIN cliente c ON e.codigo_empleado = c.codigo_empleado_rep_ventas
LEFT JOIN empleado j ON e.codigo_jefe = j.codigo_empleado
WHERE c.codigo_cliente IS NULL;

-- PARTE 4 (agregaciones)

-- 1) cuantos empleados hay
SELECT COUNT(*) AS total_empleados
FROM empleado;

-- 2) cuantos clientes hay por pais
SELECT pais, COUNT(*) AS total_clientes
FROM cliente
GROUP BY pais
ORDER BY total_clientes DESC;

-- 3) promedio de pagos en 2009
SELECT ROUND(AVG(total), 2) AS pago_medio_2009
FROM pago
WHERE YEAR(fecha_pago) = 2009;
