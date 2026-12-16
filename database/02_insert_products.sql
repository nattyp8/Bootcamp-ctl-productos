-- Productos de ejemplo para pruebas de la API

INSERT INTO public.products
    (name, description, price, stock)
VALUES
    ('Notebook Lenovo', 'Intel Core i5, 16 GB RAM', 850.00, 12),
    ('Mouse Logitech', 'Mouse inalámbrico', 25.00, 30),
    ('Teclado mecánico', 'Teclado con iluminación RGB', 65.00, 15),
    ('Monitor Samsung', 'Monitor Full HD de 24 pulgadas', 180.00, 10),
    ('Auriculares JBL', 'Auriculares Bluetooth', 75.00, 20),
    ('Disco SSD Kingston', 'Almacenamiento de 1 TB', 95.00, 18),
    ('Memoria RAM', 'DDR5 de 16 GB', 55.00, 25),
    ('Webcam Logitech', 'Cámara Full HD', 60.00, 8),
    ('Router TP-Link', 'Router Wi-Fi', 45.00, 14),
    ('Impresora Epson', 'Impresora multifunción', 220.00, 7)
ON CONFLICT (lower(name)) DO NOTHING;
