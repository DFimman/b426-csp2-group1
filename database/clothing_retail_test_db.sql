-- CIMS-POS TEAM TEST FIXTURE — FULL RESET AND RESEED
-- BASE: User-provided clothing_retail_db(1).sql, followed by inventory-only demo seed.
-- WARNING: THIS FILE DELETES the entire clothing_retail_db database and everything in it.
-- All newer users, sales, products, and stock movements will be LOST.
-- Back up your database before importing. TEST ENVIRONMENTS ONLY.
-- Requires MySQL/MariaDB permissions to DROP DATABASE and CREATE DATABASE.
-- Running this file again will reset to the same baseline.
-- Demo row insertion is explicitly sorted so IDs are repeatable on the same engine.
-- No new mock sales or sale_items are generated: original 2 sales remain.

DROP DATABASE IF EXISTS `clothing_retail_db`;
CREATE DATABASE `clothing_retail_db`
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `clothing_retail_db`;

-- ===== ORIGINAL DUMP START: CONTENT BELOW IS UNMODIFIED =====
-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 28, 2026 at 01:34 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.1.25

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `clothing_retail_db`
--

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `category_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_archived` tinyint(1) NOT NULL DEFAULT 0
) ;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`category_id`, `name`, `description`, `is_archived`) VALUES
(1, 'T-Shirts', 'plain old tshirts', 0),
(2, 'Test01-Update', 'testing for other crud operations', 0);

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `category_id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `is_archived` tinyint(1) NOT NULL DEFAULT 0
) ;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`product_id`, `category_id`, `name`, `description`, `is_archived`) VALUES
(1, 1, 'I am a test - design', 'Update - testing', 0);

-- --------------------------------------------------------

--
-- Table structure for table `product_variants`
--

CREATE TABLE `product_variants` (
  `variant_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `sku` varchar(50) NOT NULL,
  `size` varchar(20) NOT NULL,
  `color` varchar(50) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `stock_quantity` int(11) NOT NULL DEFAULT 0,
  `reorder_level` int(11) NOT NULL DEFAULT 5,
  `is_archived` tinyint(1) NOT NULL DEFAULT 0
) ;

--
-- Dumping data for table `product_variants`
--

INSERT INTO `product_variants` (`variant_id`, `product_id`, `sku`, `size`, `color`, `unit_price`, `stock_quantity`, `reorder_level`, `is_archived`) VALUES
(1, 1, 'TS-T-LB300', 'Large', 'Black', 300.00, 2, 5, 0);

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `sale_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `sale_datetime` datetime NOT NULL DEFAULT current_timestamp(),
  `total_amount` decimal(12,2) NOT NULL,
  `cash_received` decimal(12,2) NOT NULL,
  `change_amount` decimal(12,2) NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'COMPLETED'
) ;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`sale_id`, `user_id`, `sale_datetime`, `total_amount`, `cash_received`, `change_amount`, `status`) VALUES
(1, 1, '2026-11-28 18:27:57', 3000.00, 3000.00, 0.00, 'COMPLETED'),
(2, 2, '2026-11-28 18:47:33', 300.00, 500.00, 200.00, 'COMPLETED');

-- --------------------------------------------------------

--
-- Table structure for table `sale_items`
--

CREATE TABLE `sale_items` (
  `sale_item_id` int(11) NOT NULL,
  `sale_id` int(11) NOT NULL,
  `variant_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `unit_price` decimal(12,2) NOT NULL,
  `subtotal` decimal(12,2) NOT NULL
) ;

--
-- Dumping data for table `sale_items`
--

INSERT INTO `sale_items` (`sale_item_id`, `sale_id`, `variant_id`, `quantity`, `unit_price`, `subtotal`) VALUES
(1, 1, 1, 10, 300.00, 3000.00),
(2, 2, 1, 1, 300.00, 300.00);

-- --------------------------------------------------------

--
-- Table structure for table `stock_movements`
--

CREATE TABLE `stock_movements` (
  `movement_id` int(11) NOT NULL,
  `variant_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `sale_id` int(11) DEFAULT NULL,
  `movement_type` enum('RESTOCK','ADJUSTMENT','SALE') NOT NULL,
  `quantity_change` int(11) NOT NULL,
  `reason` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `stock_movements`
--

INSERT INTO `stock_movements` (`movement_id`, `variant_id`, `user_id`, `sale_id`, `movement_type`, `quantity_change`, `reason`, `created_at`) VALUES
(1, 1, 1, NULL, 'RESTOCK', 30, 'First Stocks', '2026-11-28 18:05:55'),
(2, 1, 1, NULL, 'ADJUSTMENT', 3, 'miss count', '2026-11-28 18:07:11'),
(3, 1, 1, NULL, 'RESTOCK', 30, 'new stocks', '2026-11-28 18:07:36'),
(4, 1, 1, NULL, 'ADJUSTMENT', -50, 'damaged stocks', '2026-11-28 18:14:38'),
(5, 1, 1, 1, 'SALE', -10, 'Checkout sale #1', '2026-11-28 18:27:57'),
(6, 1, 2, 2, 'SALE', -1, 'Checkout sale #2', '2026-11-28 18:47:33');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` enum('ADMIN','USER') NOT NULL,
  `is_archived` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `password_hash`, `full_name`, `role`, `is_archived`, `created_at`) VALUES
(1, 'admin', '$2a$10$lpk.UBK739oLTF1TcxBYNOGqgqROnce8gPHyUqMJQIKq2Y8FfH4wu', 'Immanuel Dichosa', 'ADMIN', 0, '2026-11-27 01:40:42'),
(2, 'cashier', '$2a$10$4cWIVZjf1hLi4yjk83EmWONHt9sDRoqiYL3HsZetYmw2chZNPAZqC', 'staff 01', 'USER', 0, '2026-11-28 17:38:35'),
(3, 'admin2', '$2a$10$a8V5P2hZekwadfNYXqlVgOecR6i1YtzHNbxB6N5kJ571QFs1.NpA2', 'New admin test01', 'ADMIN', 0, '2026-11-28 17:39:45');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`category_id`),
  ADD UNIQUE KEY `name` (`name`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `fk_products_category` (`category_id`);

--
-- Indexes for table `product_variants`
--
ALTER TABLE `product_variants`
  ADD PRIMARY KEY (`variant_id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD UNIQUE KEY `uq_product_size_color` (`product_id`,`size`,`color`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`sale_id`),
  ADD KEY `fk_sales_user` (`user_id`),
  ADD KEY `idx_sales_datetime` (`sale_datetime`);

--
-- Indexes for table `sale_items`
--
ALTER TABLE `sale_items`
  ADD PRIMARY KEY (`sale_item_id`),
  ADD UNIQUE KEY `uq_sale_variant` (`sale_id`,`variant_id`),
  ADD KEY `fk_sale_items_variant` (`variant_id`);

--
-- Indexes for table `stock_movements`
--
ALTER TABLE `stock_movements`
  ADD PRIMARY KEY (`movement_id`),
  ADD KEY `fk_movements_variant` (`variant_id`),
  ADD KEY `fk_movements_user` (`user_id`),
  ADD KEY `fk_movements_sale` (`sale_id`),
  ADD KEY `idx_movements_datetime` (`created_at`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_variants`
--
ALTER TABLE `product_variants`
  MODIFY `variant_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `sale_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `sale_items`
--
ALTER TABLE `sale_items`
  MODIFY `sale_item_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `stock_movements`
--
ALTER TABLE `stock_movements`
  MODIFY `movement_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `fk_products_category` FOREIGN KEY (`category_id`) REFERENCES `categories` (`category_id`) ON UPDATE CASCADE;

--
-- Constraints for table `product_variants`
--
ALTER TABLE `product_variants`
  ADD CONSTRAINT `fk_variants_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON UPDATE CASCADE;

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `fk_sales_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE;

--
-- Constraints for table `sale_items`
--
ALTER TABLE `sale_items`
  ADD CONSTRAINT `fk_sale_items_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`sale_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_sale_items_variant` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`) ON UPDATE CASCADE;

--
-- Constraints for table `stock_movements`
--
ALTER TABLE `stock_movements`
  ADD CONSTRAINT `fk_movements_sale` FOREIGN KEY (`sale_id`) REFERENCES `sales` (`sale_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_movements_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_movements_variant` FOREIGN KEY (`variant_id`) REFERENCES `product_variants` (`variant_id`) ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;

-- ===== ORIGINAL DUMP END =====

-- ===== INVENTORY-ONLY DEMO SEED START =====
-- CIMS-POS: Additive INVENTORY-ONLY demo dataset for clothing_retail_db
-- Derived from user's clothing_retail_db(1).sql (Nov 28 2026).
-- Preserves ALL original database records (including existing 2 sales and sale items).
-- Adds categories, products, variants and RESTOCK movements only.
-- DOES NOT insert into sales or sale_items or create SALE-type movements.
-- Requires existing active ADMIN username 'admin' for stock movement attribution.
-- Re-import safe for this seed: demo names/SKUs and movement reasons prevent duplicates.
-- Back up the database first. NOT for production.

USE `clothing_retail_db`;
SET NAMES utf8mb4;

-- Stage clothing catalog items in temporary tables.

CREATE TEMPORARY TABLE tmp_cims_demo_categories (
  category_name VARCHAR(100) NOT NULL PRIMARY KEY,
  description VARCHAR(255),
  is_archived TINYINT(1) NOT NULL
) ENGINE=InnoDB;

INSERT INTO tmp_cims_demo_categories VALUES
('Polo Shirts', 'Collared casual and smart-casual shirts.', 0),
('Hoodies & Sweatshirts', 'Layering essentials for everyday wear.', 0),
('Pants & Jeans', 'Denim jeans, chinos and casual pants.', 0),
('Shorts', 'Casual and weekend shorts.', 0),
('Dresses & Skirts', 'Casual dresses and skirts.', 0),
('Jackets & Outerwear', 'Light jackets and outerwear.', 0),
('Accessories', 'Caps, bags and other everyday accessories.', 0),
('Activewear', 'Comfortable clothes for exercise and training.', 0),
('Seasonal Clearance (Demo)', 'Archived category to test restoration workflows.', 1);

CREATE TEMPORARY TABLE tmp_cims_demo_products (
  category_name VARCHAR(100) NOT NULL,
  product_name VARCHAR(150) NOT NULL PRIMARY KEY,
  description VARCHAR(255),
  is_archived TINYINT(1) NOT NULL
) ENGINE=InnoDB;

INSERT INTO tmp_cims_demo_products VALUES
('T-Shirts', 'Classic Crewneck T-Shirt', '[CIMS DEMO] Soft cotton short-sleeved crewneck.', 0),
('T-Shirts', 'Oversized Graphic T-Shirt', '[CIMS DEMO] Relaxed fit printed cotton tee.', 0),
('Polo Shirts', 'Essential Pique Polo', '[CIMS DEMO] Classic breathable cotton pique polo.', 0),
('Polo Shirts', 'Stripe Detail Polo', '[CIMS DEMO] Collared polo with contrast stripe accents.', 0),
('Hoodies & Sweatshirts', 'Everyday Fleece Hoodie', '[CIMS DEMO] Midweight brushed fleece pullover.', 0),
('Hoodies & Sweatshirts', 'Full-Zip Hoodie', '[CIMS DEMO] Casual zipped hoodie with pockets.', 0),
('Pants & Jeans', 'Straight Cut Denim Jeans', '[CIMS DEMO] Straight-leg denim with classic pockets.', 0),
('Pants & Jeans', 'Classic Chino Pants', '[CIMS DEMO] Slim straight chino trousers.', 0),
('Shorts', 'Cotton Lounge Shorts', '[CIMS DEMO] Lightweight cotton shorts with pockets.', 0),
('Shorts', 'Denim Weekend Shorts', '[CIMS DEMO] Relaxed-cut denim shorts.', 0),
('Dresses & Skirts', 'Floral Midi Dress', '[CIMS DEMO] Flowing midi dress with floral print.', 0),
('Dresses & Skirts', 'Pleated A-Line Skirt', '[CIMS DEMO] Versatile A-line skirt with neat pleats.', 0),
('Jackets & Outerwear', 'Lightweight Bomber Jacket', '[CIMS DEMO] Lightweight casual bomber with zipper.', 0),
('Jackets & Outerwear', 'Denim Trucker Jacket', '[CIMS DEMO] Classic button-front denim jacket.', 0),
('Accessories', 'Canvas Shopper Tote', '[CIMS DEMO] Everyday reusable canvas shopper bag.', 0),
('Accessories', 'Classic Baseball Cap', '[CIMS DEMO] Adjustable curved-brim baseball cap.', 0),
('Activewear', 'Training Dry-Fit Shirt', '[CIMS DEMO] Moisture-wicking training top.', 0),
('Activewear', 'Jogger Training Pants', '[CIMS DEMO] Elastic-waist training joggers.', 0),
('T-Shirts', 'Discontinued Vintage Tee', '[CIMS DEMO] Archived demo product for restoration tests.', 1);

CREATE TEMPORARY TABLE tmp_cims_demo_variants (
  sku VARCHAR(50) NOT NULL PRIMARY KEY,
  product_name VARCHAR(150) NOT NULL,
  size VARCHAR(20) NOT NULL,
  color VARCHAR(50) NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  initial_stock INT NOT NULL,
  reorder_level INT NOT NULL,
  is_archived TINYINT(1) NOT NULL
) ENGINE=InnoDB;

INSERT INTO tmp_cims_demo_variants VALUES
('DEMO-TEE-CREW-WHT-M', 'Classic Crewneck T-Shirt', 'M', 'White', 299, 42, 6, 0),
('DEMO-TEE-CREW-BLK-L', 'Classic Crewneck T-Shirt', 'L', 'Black', 299, 38, 6, 0),
('DEMO-TEE-CREW-NVY-S', 'Classic Crewneck T-Shirt', 'S', 'Navy', 299, 28, 6, 0),
('DEMO-TEE-GRAPH-BLK-M', 'Oversized Graphic T-Shirt', 'M', 'Black', 449, 32, 6, 0),
('DEMO-TEE-GRAPH-WHT-L', 'Oversized Graphic T-Shirt', 'L', 'White', 449, 24, 6, 0),
('DEMO-POLO-PIQ-NVY-M', 'Essential Pique Polo', 'M', 'Navy', 599, 34, 6, 0),
('DEMO-POLO-PIQ-WHT-L', 'Essential Pique Polo', 'L', 'White', 599, 22, 6, 0),
('DEMO-POLO-PIQ-BLK-S', 'Essential Pique Polo', 'S', 'Black', 599, 14, 6, 0),
('DEMO-POLO-STR-GRN-M', 'Stripe Detail Polo', 'M', 'Green', 649, 19, 5, 0),
('DEMO-POLO-STR-BLU-L', 'Stripe Detail Polo', 'L', 'Blue', 649, 0, 5, 0),
('DEMO-HOOD-FLC-GRY-M', 'Everyday Fleece Hoodie', 'M', 'Gray', 899, 26, 5, 0),
('DEMO-HOOD-FLC-BLK-L', 'Everyday Fleece Hoodie', 'L', 'Black', 899, 21, 5, 0),
('DEMO-HOOD-FLC-NVY-S', 'Everyday Fleece Hoodie', 'S', 'Navy', 899, 4, 5, 0),
('DEMO-HOOD-ZIP-BLK-M', 'Full-Zip Hoodie', 'M', 'Black', 999, 16, 5, 0),
('DEMO-HOOD-ZIP-GRY-L', 'Full-Zip Hoodie', 'L', 'Gray', 999, 15, 5, 0),
('DEMO-JEAN-STR-BLU-30', 'Straight Cut Denim Jeans', '30', 'Blue', 1099, 30, 5, 0),
('DEMO-JEAN-STR-BLK-32', 'Straight Cut Denim Jeans', '32', 'Black', 1099, 23, 5, 0),
('DEMO-JEAN-STR-BLU-34', 'Straight Cut Denim Jeans', '34', 'Blue', 1099, 8, 5, 0),
('DEMO-PANT-CHI-KHA-30', 'Classic Chino Pants', '30', 'Khaki', 899, 27, 5, 0),
('DEMO-PANT-CHI-NVY-32', 'Classic Chino Pants', '32', 'Navy', 899, 18, 5, 0),
('DEMO-SHORT-COT-BGE-M', 'Cotton Lounge Shorts', 'M', 'Beige', 399, 36, 6, 0),
('DEMO-SHORT-COT-GRY-L', 'Cotton Lounge Shorts', 'L', 'Gray', 399, 29, 6, 0),
('DEMO-SHORT-DEN-BLU-M', 'Denim Weekend Shorts', 'M', 'Blue', 649, 25, 5, 0),
('DEMO-SHORT-DEN-BLK-L', 'Denim Weekend Shorts', 'L', 'Black', 649, 0, 5, 0),
('DEMO-DRESS-FLR-PNK-S', 'Floral Midi Dress', 'S', 'Pink', 1199, 3, 5, 0),
('DEMO-DRESS-FLR-BLU-M', 'Floral Midi Dress', 'M', 'Blue', 1199, 17, 5, 0),
('DEMO-SKIRT-PLT-BLK-S', 'Pleated A-Line Skirt', 'S', 'Black', 699, 18, 5, 0),
('DEMO-SKIRT-PLT-BGE-M', 'Pleated A-Line Skirt', 'M', 'Beige', 699, 11, 5, 0),
('DEMO-JACK-BOM-OLV-M', 'Lightweight Bomber Jacket', 'M', 'Olive', 1499, 3, 5, 0),
('DEMO-JACK-BOM-BLK-L', 'Lightweight Bomber Jacket', 'L', 'Black', 1499, 12, 5, 0),
('DEMO-JACK-TRK-BLU-M', 'Denim Trucker Jacket', 'M', 'Blue', 1399, 16, 5, 0),
('DEMO-JACK-TRK-BLK-L', 'Denim Trucker Jacket', 'L', 'Black', 1399, 10, 5, 0),
('DEMO-ACC-TOTE-BGE-OS', 'Canvas Shopper Tote', 'One Size', 'Beige', 249, 39, 6, 0),
('DEMO-ACC-TOTE-BLK-OS', 'Canvas Shopper Tote', 'One Size', 'Black', 249, 35, 6, 0),
('DEMO-ACC-CAP-BLK-OS', 'Classic Baseball Cap', 'One Size', 'Black', 349, 28, 5, 0),
('DEMO-ACC-CAP-NVY-OS', 'Classic Baseball Cap', 'One Size', 'Navy', 349, 2, 5, 0),
('DEMO-ACT-DRY-BLU-M', 'Training Dry-Fit Shirt', 'M', 'Blue', 499, 24, 6, 0),
('DEMO-ACT-DRY-BLK-L', 'Training Dry-Fit Shirt', 'L', 'Black', 499, 20, 6, 0),
('DEMO-ACT-JOG-GRY-M', 'Jogger Training Pants', 'M', 'Gray', 799, 14, 5, 0),
('DEMO-ACT-JOG-BLK-L', 'Jogger Training Pants', 'L', 'Black', 799, 13, 5, 0),
('DEMO-TEE-CREW-BLK-XL', 'Classic Crewneck T-Shirt', 'XL', 'Black', 299, 0, 5, 1),
('DEMO-TEE-VINT-RED-M', 'Discontinued Vintage Tee', 'M', 'Red', 399, 0, 5, 1);

-- The following transaction inserts only catalog records and starting stock.
START TRANSACTION;

-- A. Insert missing demo categories only. Existing categories keep their original values.
INSERT INTO categories (name, description, is_archived)
SELECT d.category_name, d.description, d.is_archived
FROM tmp_cims_demo_categories AS d
WHERE NOT EXISTS (
    SELECT 1 FROM categories AS c WHERE c.name = d.category_name
)
ORDER BY d.category_name;

-- B. Insert missing demo products using their category names (no hardcoded database IDs).
INSERT INTO products (category_id, name, description, is_archived)
SELECT c.category_id, d.product_name, d.description, d.is_archived
FROM tmp_cims_demo_products AS d
JOIN categories AS c ON c.name = d.category_name
WHERE NOT EXISTS (
    SELECT 1 FROM products AS p
    WHERE p.category_id = c.category_id AND p.name = d.product_name
)
ORDER BY d.product_name;

-- C. Start demo variants at zero stock, preserving the app's stock-movement audit rule.
INSERT INTO product_variants
    (product_id, sku, size, color, unit_price, stock_quantity, reorder_level, is_archived)
SELECT p.product_id, d.sku, d.size, d.color, d.unit_price, 0,
       d.reorder_level, d.is_archived
FROM tmp_cims_demo_variants AS d
JOIN products AS p ON p.name = d.product_name
WHERE NOT EXISTS (
    SELECT 1 FROM product_variants AS v WHERE v.sku = d.sku
)
ORDER BY d.sku;

-- D. Remember which seed restocks are NEW before inserting their movement entries.
--    This prevents double-counting when this file is imported more than once.
CREATE TEMPORARY TABLE tmp_cims_new_restocks (
    variant_id INT NOT NULL PRIMARY KEY,
    sku VARCHAR(50) NOT NULL,
    initial_stock INT NOT NULL
) ENGINE=InnoDB;

INSERT INTO tmp_cims_new_restocks (variant_id, sku, initial_stock)
SELECT v.variant_id, d.sku, d.initial_stock
FROM tmp_cims_demo_variants AS d
JOIN product_variants AS v ON v.sku = d.sku
WHERE d.initial_stock > 0
  AND NOT EXISTS (
      SELECT 1 FROM stock_movements AS m
      WHERE m.variant_id = v.variant_id
        AND m.movement_type = 'RESTOCK'
        AND m.reason = CONCAT('[CIMS DEMO v1] initial stock: ', d.sku)
  )
ORDER BY d.sku;

INSERT INTO stock_movements
    (variant_id, user_id, sale_id, movement_type, quantity_change, reason, created_at)
SELECT r.variant_id, u.user_id, NULL, 'RESTOCK', r.initial_stock,
       CONCAT('[CIMS DEMO v1] initial stock: ', r.sku),
       '2026-09-01 09:00:00'
FROM tmp_cims_new_restocks AS r
JOIN users AS u ON u.username = 'admin' AND u.role = 'ADMIN'
ORDER BY r.sku;

UPDATE product_variants AS v
JOIN tmp_cims_new_restocks AS r ON r.variant_id = v.variant_id
SET v.stock_quantity = v.stock_quantity + r.initial_stock;

COMMIT;

-- Check the result. These statements do not change application data.
SELECT 'categories' AS table_name, COUNT(*) AS total_rows FROM categories
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'product_variants', COUNT(*) FROM product_variants
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'sales', COUNT(*) FROM sales
UNION ALL SELECT 'sale_items', COUNT(*) FROM sale_items
UNION ALL SELECT 'stock_movements', COUNT(*) FROM stock_movements;

-- Check demo inventory (includes intentionally low-stock and zero-stock variants).
SELECT sku, size, color, stock_quantity, reorder_level,
       CASE WHEN stock_quantity = 0 THEN 'OUT OF STOCK'
            WHEN stock_quantity <= reorder_level THEN 'LOW STOCK'
            ELSE 'IN STOCK' END AS stock_status
FROM product_variants
WHERE sku LIKE 'DEMO-%'
ORDER BY sku;

DROP TEMPORARY TABLE IF EXISTS tmp_cims_new_restocks;
DROP TEMPORARY TABLE IF EXISTS tmp_cims_demo_variants;
DROP TEMPORARY TABLE IF EXISTS tmp_cims_demo_products;
DROP TEMPORARY TABLE IF EXISTS tmp_cims_demo_categories;

-- ===== INVENTORY-ONLY DEMO SEED END =====
