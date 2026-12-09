-- ========================================================
-- 1. DATABASE CREATION
-- ========================================================
CREATE DATABASE IF NOT EXISTS MAP_Project;
USE MAP_Project;

-- ========================================================
-- 2. TABLE CREATION
-- ========================================================
CREATE TABLE PL_Table (
    PL VARCHAR(100),
    SKU VARCHAR(100),
    Sub_Category VARCHAR(100),
    PRIMARY KEY (PL, SKU)
);

CREATE TABLE SKU_Table (
    PN VARCHAR(100),
    SKU VARCHAR(100),
    PRIMARY KEY (SKU)
);

CREATE TABLE Category_Mapping_Table (
    Category VARCHAR(100),
    PL VARCHAR(100),
    SKU VARCHAR(100),
    Sub_Category VARCHAR(100),
    PRIMARY KEY (PL, SKU),
    FOREIGN KEY (PL, SKU) REFERENCES PL_Table(PL, SKU)
);

CREATE TABLE Price_List_Table (
    PL VARCHAR(100),
    SKU VARCHAR(100),
    MAP DECIMAL(15,2),
    LLP DECIMAL(15,4),
    PRIMARY KEY (PL, SKU),
    FOREIGN KEY (PL, SKU) REFERENCES PL_Table(PL, SKU)
);

CREATE TABLE Promotion_Table (
    PL VARCHAR(100),
    SKU VARCHAR(100),
    season VARCHAR(100),
    promotion VARCHAR(100),
    PRIMARY KEY (PL, SKU),
    FOREIGN KEY (PL, SKU) REFERENCES PL_Table(PL, SKU)
);

CREATE TABLE Seller_Mapping_Table (
    Sellers_name VARCHAR(255),
    Homologated_seller VARCHAR(255),
    PRIMARY KEY (Sellers_name)
);

CREATE TABLE Seller_Data (
    Seller_Data_ID INT AUTO_INCREMENT,
    Advertised_price DECIMAL(15,2),
    Date DATE,
    live_link TEXT,
    Market_place VARCHAR(100),
    Region VARCHAR(100),
    Screenshot TEXT,
    Seller_name VARCHAR(255),
    SKU VARCHAR(100),
    PRIMARY KEY (Seller_Data_ID),
    FOREIGN KEY (SKU) REFERENCES SKU_Table(SKU)
);

CREATE TABLE Violation_Table (
    Violation_ID INT AUTO_INCREMENT,
    Advertised_Price DECIMAL(15,2),
    Date DATE,
    LLP DECIMAL(15,4),
    MAP_Price DECIMAL(15,2),
    Market_place VARCHAR(100),
    Region VARCHAR(100),
    Season VARCHAR(100),
    Seller_name VARCHAR(255),
    SKU VARCHAR(100),
    Sub_Category VARCHAR(100),
    PRIMARY KEY (Violation_ID)
);

-- ========================================================
-- 3. DATA LOADING
-- ========================================================
-- Disabling foreign key checks temporarily speeds up bulk loading 
-- and prevents relational errors during the import process.
SET FOREIGN_KEY_CHECKS = 0;

LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/SKU_Table.csv'
INTO TABLE SKU_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(PN, SKU);

LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/PL_Table.csv'
INTO TABLE PL_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

TRUNCATE TABLE Category_Mapping_Table;
LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Category_Mapping_Table.csv'
INTO TABLE Category_Mapping_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(PL, SKU, Category, Sub_Category);

TRUNCATE TABLE Price_List_Table;
LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Price_List_Table.csv'
INTO TABLE Price_List_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'  -- Adjusted for this specific file format
IGNORE 1 ROWS
(PL, SKU, MAP, LLP);

TRUNCATE TABLE Promotion_Table;
LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Promotion_Table.csv'
INTO TABLE Promotion_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(PL, SKU, season, promotion);

LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Seller_Mapping_Table.csv'
INTO TABLE Seller_Mapping_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Sellers_name, Homologated_seller);

LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Seller_Data.csv'
INTO TABLE Seller_Data
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(SKU, Market_place, Seller_name, Region, Advertised_price, @Date, live_link, Screenshot)
SET Date = STR_TO_DATE(@Date, '%d-%m-%Y');

TRUNCATE TABLE Violation_Table;
LOAD DATA LOCAL INFILE 'C:/Users/Abdul/ProITBridge/Data Analyst Project/Datasets/Main/Violation_Table.csv'
INTO TABLE Violation_Table
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(Market_place, Seller_name, MAP_Price, LLP, Advertised_Price, Season, Region, SKU, Sub_Category, @Date)
SET Date = STR_TO_DATE(@Date, '%d-%m-%Y');

-- Re-enable foreign key checks after successful load
SET FOREIGN_KEY_CHECKS = 1;

-- ========================================================
-- 4. VERIFICATION
-- ========================================================
SELECT * FROM PL_Table LIMIT 10;
SELECT * FROM SKU_Table LIMIT 10;
SELECT * FROM Category_Mapping_Table LIMIT 10;
SELECT * FROM Price_List_Table LIMIT 10;
SELECT * FROM Promotion_Table LIMIT 10;
SELECT * FROM Seller_Mapping_Table LIMIT 10;
SELECT * FROM Seller_Data LIMIT 10;
SELECT * FROM Violation_Table LIMIT 10;

-- ========================================================
-- 5. SELLER MAPPING VERIFICATION
-- ========================================================

SELECT 
    v.SKU,
    sm.Homologated_seller,
    v.Advertised_Price,
    v.MAP_Price
FROM Violation_Table v
JOIN Seller_Mapping_Table sm ON v.Seller_name = sm.Sellers_name;

-- ========================================================
-- 6. TOP 10 INDIVIDUAL PRODUCT LLP VIOLATIONS
-- ========================================================

SELECT 
    v.Date AS Detection_Date,
    v.Seller_name AS Marketplace_Seller_Name,
    COALESCE(sm.Homologated_seller, v.Seller_name) AS Official_Company_Name,
    v.Market_place,
    v.SKU,
    v.Sub_Category AS Product_Name,
    v.LLP AS Official_LLP_Price,
    v.Advertised_Price AS Seller_Advertised_Price,
    (v.LLP - v.Advertised_Price) AS Violation_Amount
FROM Violation_Table v
LEFT JOIN Seller_Mapping_Table sm 
    ON v.Seller_name = sm.Sellers_name
WHERE v.Advertised_Price < v.LLP
ORDER BY Violation_Amount DESC
LIMIT 10;

-- ========================================================
-- THE END
-- ========================================================