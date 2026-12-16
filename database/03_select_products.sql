-- Listar todos los productos
SELECT *
FROM public.products
ORDER BY id;

-- Consultar un producto por identificador
SELECT *
FROM public.products
WHERE id = 1;

-- Buscar productos por nombre
SELECT *
FROM public.products
WHERE name ILIKE '%notebook%';

-- Consultar productos con stock bajo
SELECT id, name, stock
FROM public.products
WHERE stock < 10
ORDER BY stock;

-- Resumen del inventario
SELECT
    COUNT(*) AS total_productos,
    SUM(stock) AS unidades_disponibles,
    ROUND(AVG(price), 2) AS precio_promedio,
    SUM(price * stock) AS valor_total_inventario
FROM public.products;

-- Verificar conexión
SELECT
    current_database() AS database_name,
    current_user AS username;