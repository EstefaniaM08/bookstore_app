/* ============================================
   Bookstore - Creación e inserción de datos
   (MySQL/Aurora compatible)
   ============================================ */

-- 1) Base de datos
CREATE DATABASE IF NOT EXISTS bookstore;
USE bookstore;

-- 2) Tabla "books"
--  - price en COP sin decimales (DECIMAL(12,0))
--  - s3_key para almacenar la key exacta del objeto en S3
--  - s3_bucket opcional por si cambias de bucket a futuro
CREATE TABLE IF NOT EXISTS books (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  title      VARCHAR(150) NULL,
  author     VARCHAR(150) NULL,
  price      DECIMAL(12,0) NOT NULL,
  s3_key     VARCHAR(255) NOT NULL,
  s3_bucket  VARCHAR(63)  NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_books_s3_key (s3_key)
);

-- 3) Inserción de datos (idempotente)
--    Si ya existen filas con la misma s3_key, actualiza título/autor/precio/bucket.

-- Cadáver exquisito — Agustina Bazterrica — $62.000 COP
INSERT INTO books (title, author, price, s3_key, s3_bucket)
VALUES ('Cadáver exquisito', 'Agustina Bazterrica', 62000, 'cadaver-exquisito.webp', 'bookstore-covers-estefania')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  author = VALUES(author),
  price = VALUES(price),
  s3_bucket = VALUES(s3_bucket);

-- La vegetariana — Han Kang — $55.000 COP
INSERT INTO books (title, author, price, s3_key, s3_bucket)
VALUES ('La vegetariana', 'Han Kang', 55000, 'la-vegetariana.jpg', 'bookstore-covers-estefania')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  author = VALUES(author),
  price = VALUES(price),
  s3_bucket = VALUES(s3_bucket);

-- Soy la daga y soy la herida — (dejamos autora sin modificar a voluntad)
--  Nota: si luego quieres fijar la autora, puedes actualizar con un UPDATE simple.
INSERT INTO books (title, author, price, s3_key, s3_bucket)
VALUES ('Soy la daga y soy la herida', NULL, 62000, 'soy-la-daga-soy-la-herida.jpg', 'bookstore-covers-estefania')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  -- author se mantiene si ya existe uno; si deseas pisarlo también, descomenta la línea siguiente:
  -- author = VALUES(author),
  price = VALUES(price),
  s3_bucket = VALUES(s3_bucket);

-- 4) Verificación rápida
SELECT id, title, author, price, s3_key, s3_bucket
FROM books
ORDER BY id;



--
UPDATE books
SET title = 'Cadáver exquisito',
    author = 'Agustina Bazterrica'
WHERE s3_key = 'cadaver-exquisito.webp';