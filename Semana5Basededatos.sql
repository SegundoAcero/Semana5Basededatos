
/*
========================================================
Proyecto: Ejercicios SQL - Base de datos Jardinería
Descripción: Resolución de 25 consultas SQL utilizando
la base de datos Jardinería.
Autor: Alexander Acero
========================================================
*/

USE jardineria;

-- 1. Listar información básica de las oficinas
-- Recupera el código, ciudad, país y teléfono de todas las oficinas registradas.
SELECT
    codigo_oficina,
    ciudad,
    pais,
    telefono
FROM oficina
ORDER BY codigo_oficina;


-- 2. Obtener los empleados por oficina
-- Muestra el nombre, apellidos y puesto de los empleados que trabajan en cada oficina,
-- ordenados por código de oficina.
SELECT
    codigo_oficina,
    nombre,
    apellido1,
    apellido2,
    puesto
FROM empleado
ORDER BY codigo_oficina, apellido1, nombre;


-- 3. Calcular el promedio del límite de crédito de los clientes por región
-- Determina el promedio del límite de crédito de los clientes agrupados por región.
SELECT
    region,
    ROUND(AVG(limite_credito), 2) AS promedio_limite_credito
FROM cliente
GROUP BY region
ORDER BY promedio_limite_credito DESC;


-- 4. Listar clientes con sus representantes de ventas
-- Recupera el nombre del cliente junto con el nombre completo de su representante de ventas.
SELECT
    c.nombre_cliente,
    CONCAT_WS(' ', e.nombre, e.apellido1, e.apellido2) AS representante_ventas
FROM cliente AS c
INNER JOIN empleado AS e
    ON c.codigo_empleado_rep_ventas = e.codigo_empleado
ORDER BY c.nombre_cliente;


-- 5. Obtener productos disponibles y en stock
-- Lista los productos que tienen al menos una unidad disponible.
SELECT
    codigo_producto,
    nombre,
    cantidad_en_stock
FROM producto
WHERE cantidad_en_stock >= 1
ORDER BY codigo_producto;


-- 6. Productos con precios por debajo del promedio
-- Muestra los productos cuyo precio de venta es menor que el promedio general.
SELECT
    codigo_producto,
    nombre,
    gama,
    precio_venta
FROM producto
WHERE precio_venta < (
    SELECT AVG(precio_venta)
    FROM producto
)
ORDER BY precio_venta ASC;


-- 7. Pedidos no entregados por cliente
-- Lista los pedidos cuyo estado es diferente de "Entregado" junto con el cliente.
SELECT
    p.codigo_pedido,
    p.estado,
    c.nombre_cliente
FROM pedido AS p
INNER JOIN cliente AS c
    ON p.codigo_cliente = c.codigo_cliente
WHERE p.estado <> 'Entregado'
ORDER BY p.codigo_pedido;


-- 8. Total de productos por categoría (gama)
-- Obtiene la cantidad de productos agrupados por su gama.
SELECT
    gama,
    COUNT(*) AS total_productos
FROM producto
GROUP BY gama
ORDER BY total_productos DESC;


-- 9. Ingresos totales generados por cliente
-- Calcula el total de pagos realizados por cada cliente.
SELECT
    c.codigo_cliente,
    c.nombre_cliente,
    COALESCE(SUM(pa.total), 0) AS total_ingresos
FROM cliente AS c
LEFT JOIN pago AS pa
    ON c.codigo_cliente = pa.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
ORDER BY total_ingresos DESC;


-- 10. Pedidos realizados en un rango de fechas
-- Recupera los pedidos realizados entre dos fechas específicas.
-- Ajusta las fechas según el rango que necesites consultar.
SELECT
    codigo_pedido,
    fecha_pedido,
    estado
FROM pedido
WHERE fecha_pedido BETWEEN '2009-01-01' AND '2009-02-28'
ORDER BY fecha_pedido, codigo_pedido;


-- 11. Detalles de un pedido específico
-- Muestra los productos, cantidades, precios y total por línea de un pedido.
-- Cambia el valor 1 por el código del pedido que desees consultar.
SELECT
    dp.codigo_pedido,
    dp.numero_linea,
    pr.codigo_producto,
    pr.nombre AS nombre_producto,
    dp.cantidad,
    dp.precio_unidad,
    (dp.cantidad * dp.precio_unidad) AS precio_total_linea
FROM detalle_pedido AS dp
INNER JOIN producto AS pr
    ON dp.codigo_producto = pr.codigo_producto
WHERE dp.codigo_pedido = 1
ORDER BY dp.numero_linea;


-- 12. Productos más vendidos
-- Lista los productos ordenados de mayor a menor según las unidades vendidas.
SELECT
    pr.codigo_producto,
    pr.nombre,
    SUM(dp.cantidad) AS total_unidades_vendidas
FROM detalle_pedido AS dp
INNER JOIN producto AS pr
    ON dp.codigo_producto = pr.codigo_producto
GROUP BY pr.codigo_producto, pr.nombre
ORDER BY total_unidades_vendidas DESC;


-- 13. Pedidos con un valor total superior al promedio
-- Muestra los pedidos cuyo valor supera el promedio del total de todos los pedidos.
SELECT
    p.codigo_pedido,
    SUM(dp.cantidad * dp.precio_unidad) AS valor_total_pedido
FROM pedido AS p
INNER JOIN detalle_pedido AS dp
    ON p.codigo_pedido = dp.codigo_pedido
GROUP BY p.codigo_pedido
HAVING SUM(dp.cantidad * dp.precio_unidad) > (
    SELECT AVG(total_por_pedido)
    FROM (
        SELECT SUM(cantidad * precio_unidad) AS total_por_pedido
        FROM detalle_pedido
        GROUP BY codigo_pedido
    ) AS sub_pedidos
)
ORDER BY valor_total_pedido DESC;


-- 14. Clientes sin representante de ventas asignado
-- Lista los clientes que no tienen un representante asociado.
SELECT
    codigo_cliente,
    nombre_cliente,
    ciudad,
    pais
FROM cliente
WHERE codigo_empleado_rep_ventas IS NULL
ORDER BY codigo_cliente;


-- 15. Número total de empleados por oficina
-- Calcula la cantidad de empleados asignados a cada oficina.
SELECT
    o.codigo_oficina,
    o.ciudad,
    COUNT(e.codigo_empleado) AS total_empleados
FROM oficina AS o
LEFT JOIN empleado AS e
    ON o.codigo_oficina = e.codigo_oficina
GROUP BY o.codigo_oficina, o.ciudad
ORDER BY total_empleados DESC, o.codigo_oficina;


-- 16. Pagos realizados en una forma de pago específica
-- Recupera los pagos utilizando la forma de pago seleccionada.
-- Cambia 'PayPal' por otra forma de pago disponible en la tabla pago.
SELECT
    codigo_cliente,
    id_transaccion,
    forma_pago,
    fecha_pago,
    total
FROM pago
WHERE forma_pago = 'PayPal'
ORDER BY fecha_pago DESC;


-- 17. Ingresos mensuales
-- Calcula los ingresos totales por mes utilizando las fechas de pago.
SELECT
    YEAR(fecha_pago) AS anio,
    MONTH(fecha_pago) AS mes,
    DATE_FORMAT(fecha_pago, '%Y-%m') AS periodo,
    SUM(total) AS ingresos_mensuales
FROM pago
GROUP BY
    YEAR(fecha_pago),
    MONTH(fecha_pago),
    DATE_FORMAT(fecha_pago, '%Y-%m')
ORDER BY anio, mes;


-- 18. Clientes con múltiples pedidos
-- Muestra los clientes que tienen más de un pedido registrado.
SELECT
    c.codigo_cliente,
    c.nombre_cliente,
    COUNT(p.codigo_pedido) AS cantidad_pedidos
FROM cliente AS c
INNER JOIN pedido AS p
    ON c.codigo_cliente = p.codigo_cliente
GROUP BY c.codigo_cliente, c.nombre_cliente
HAVING COUNT(p.codigo_pedido) > 1
ORDER BY cantidad_pedidos DESC, c.nombre_cliente;


-- 19. Pedidos con productos agotados
-- Lista los pedidos que incluyen productos cuya cantidad en stock es cero.
SELECT DISTINCT
    p.codigo_pedido,
    p.fecha_pedido,
    p.estado,
    pr.codigo_producto,
    pr.nombre AS producto_agotado,
    pr.cantidad_en_stock
FROM pedido AS p
INNER JOIN detalle_pedido AS dp
    ON p.codigo_pedido = dp.codigo_pedido
INNER JOIN producto AS pr
    ON dp.codigo_producto = pr.codigo_producto
WHERE pr.cantidad_en_stock = 0
ORDER BY p.codigo_pedido;


-- 20. Promedio, máximo y mínimo del límite de crédito por país
-- Obtiene las estadísticas del límite de crédito de los clientes agrupados por país.
SELECT
    pais,
    ROUND(AVG(limite_credito), 2) AS promedio_credito,
    MAX(limite_credito) AS maximo_credito,
    MIN(limite_credito) AS minimo_credito
FROM cliente
GROUP BY pais
ORDER BY pais;


-- 21. Historial de transacciones de un cliente
-- Recupera el historial de pagos de un cliente específico.
-- Cambia el valor 1 por el código del cliente que desees consultar.
SELECT
    codigo_cliente,
    id_transaccion,
    fecha_pago,
    total,
    forma_pago
FROM pago
WHERE codigo_cliente = 1
ORDER BY fecha_pago DESC;


-- 22. Empleados sin jefe directo asignado
-- Muestra los empleados que no tienen asignado un código de jefe.
SELECT
    codigo_empleado,
    nombre,
    apellido1,
    apellido2,
    puesto
FROM empleado
WHERE codigo_jefe IS NULL
ORDER BY codigo_empleado;


-- 23. Productos cuyo precio supera el promedio de su categoría (gama)
-- Lista los productos cuyo precio es mayor que el promedio de su gama.
SELECT
    pr.codigo_producto,
    pr.nombre,
    pr.gama,
    pr.precio_venta
FROM producto AS pr
WHERE pr.precio_venta > (
    SELECT AVG(pr2.precio_venta)
    FROM producto AS pr2
    WHERE pr2.gama = pr.gama
)
ORDER BY pr.gama, pr.precio_venta DESC;


-- 24. Promedio de días de entrega por estado
-- Calcula el promedio de días entre el pedido y la entrega,
-- considerando únicamente los pedidos que ya tienen fecha de entrega registrada.
SELECT
    estado,
    ROUND(AVG(DATEDIFF(fecha_entrega, fecha_pedido)), 2) AS promedio_dias_entrega
FROM pedido
WHERE fecha_entrega IS NOT NULL
GROUP BY estado
ORDER BY estado;


-- 25. Clientes por país con más de un pedido
-- Lista los países y la cantidad de clientes que tienen más de un pedido registrado.
SELECT
    sub.pais,
    COUNT(*) AS clientes_con_multiples_pedidos
FROM (
    SELECT
        c.codigo_cliente,
        c.pais
    FROM cliente AS c
    INNER JOIN pedido AS p
        ON c.codigo_cliente = p.codigo_cliente
    GROUP BY c.codigo_cliente, c.pais
    HAVING COUNT(p.codigo_pedido) > 1
) AS sub
GROUP BY sub.pais
ORDER BY clientes_con_multiples_pedidos DESC, sub.pais;
