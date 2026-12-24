-- Initialize database without dropping existing data.
CREATE SCHEMA IF NOT EXISTS `akashezy_ecomm`;
USE `akashezy_ecomm`;

-- Product categories table
CREATE TABLE IF NOT EXISTS `product_category` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `category_name` VARCHAR(255) NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB;

-- Products table
CREATE TABLE IF NOT EXISTS `product` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `title` VARCHAR(255) DEFAULT NULL,
  `name` VARCHAR(255) DEFAULT NULL,
  `description` VARCHAR(255) DEFAULT NULL,
  `unit_price` DECIMAL(13,2) DEFAULT NULL,
  `image_url` VARCHAR(255) DEFAULT NULL,
  `active` BIT DEFAULT 1,
  `units_in_stock` INT DEFAULT NULL,
  `date_created` DATETIME(6) DEFAULT NULL,
  `last_updated` DATETIME(6) DEFAULT NULL,
  `category_id` BIGINT NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_category` (`category_id`),
  CONSTRAINT `fk_category`
    FOREIGN KEY (`category_id`)
    REFERENCES `product_category` (`id`)
) ENGINE=InnoDB;

-- Insert missing categories
INSERT INTO `product_category` (`category_name`)
SELECT s.category_name
FROM (
  SELECT 'Laptops' AS category_name
  UNION ALL SELECT 'Mobiles'
  UNION ALL SELECT 'Shirts'
  UNION ALL SELECT 'Beauty'
) AS s
LEFT JOIN `product_category` AS c
  ON c.category_name = s.category_name
WHERE c.id IS NULL;

-- Insert missing products
INSERT INTO `product` (
  `title`, `name`, `description`, `image_url`,
  `active`, `units_in_stock`, `unit_price`,
  `category_id`, `date_created`
)
SELECT
  s.title, s.name, s.description, s.image_url,
  1, 100, s.unit_price, c.id, NOW()
FROM (
  SELECT
    'DELL-LAPTOP-1000' AS title,
    'DELL - Laptop' AS name,
    'Processor: Intel Core i5-1235U 12th Generation (up to 4.40 GHz, 12MB 10 Cores)' AS description,
    'assets/images/products/laptops/dell-laptop-1000.png' AS image_url,
    19.99 AS unit_price,
    'Laptops' AS category_name

  UNION ALL SELECT
    'HP-LAPTOP-1001',
    'HP - Laptop',
    'Processor: Intel Core i5-1235U 12th Generation (up to 4.40 GHz, 12MB 10 Cores)',
    'assets/images/products/laptops/hp-laptop-1001.png',
    59.99, 'Laptops'

  UNION ALL SELECT
    'ACER-LAPTOP-1002',
    'ACER - Laptop',
    'Acer Aspire Lite 12th Gen Intel Core i5-1235U Thin and Light Laptop',
    'assets/images/products/laptops/acer-laptop-1002.png',
    49.99, 'Laptops'

  UNION ALL SELECT
    'LENOVO-LAPTOP-1003',
    'Lenovo ThinkPad E14',
    'Lenovo ThinkPad E14 AMD Ryzen 5',
    'assets/images/products/laptops/lenovo-laptop-1003.png',
    45.00, 'Laptops'

  UNION ALL SELECT
    'Apple-IPhone-1000',
    'Apple-Iphone',
    'Apple iPhone 13 (128GB) - Green',
    'assets/images/products/mobiles/apple-mobile-1000.png',
    59.00, 'Mobiles'

  UNION ALL SELECT
    'RED-MI-1001',
    'Redmi 13C',
    'Redmi 13C (Stardust Black, 6GB RAM, 128GB Storage)',
    'assets/images/products/mobiles/redmi-mobile-1001.png',
    29.00, 'Mobiles'

  UNION ALL SELECT
    'SAMSUNG-Galaxy-1002',
    'Samsung Mobile',
    'SAMSUNG Galaxy F14 5G 6GB RAM 128GB STORAGE',
    'assets/images/products/mobiles/samsung-mobile-1002.png',
    39.00, 'Mobiles'

  UNION ALL SELECT
    'POCO C65',
    'POCO C65',
    'POCO C65 (Pastel Green 4GB RAM 128GB Storage)',
    'assets/images/products/mobiles/poco-mobile-1003.png',
    49.00, 'Mobiles'

  UNION ALL SELECT
    'Mens Cotton Shirt',
    'Mens Cotton Shirt',
    'Amazon Brand - Symbol Mens Cotton Shirt',
    'assets/images/products/clothes/shirt-1000.png',
    5.00, 'Shirts'
) AS s
JOIN (
  SELECT category_name, MIN(id) AS id
  FROM `product_category`
  GROUP BY category_name
) AS c ON c.category_name = s.category_name
LEFT JOIN `product` AS p ON p.title = s.title
WHERE p.id IS NULL;
