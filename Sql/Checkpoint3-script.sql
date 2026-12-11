.headers on 
.mode column 

-- Query 1: Manufacturer Sales Overview 
-- Submenu: Market 
-- Button: Manufacturer Sales 
-- Input: None 
-- Left Panel: Manufacturer Name 
-- Right Panel: Total transactions, Total sales value 
select MAN.name, 
    count(MAR.transaction_key) as total_transactions, 
    sum(MAR.value * MAR.amnt_bought) as total_sales_value
from Manufacturer MAN, Market MAR 
where MAN.manufacturer_key = MAR.manufacturer_key 
group by MAN.name 
order by total_sales_value desc; 

-- Query 2: Buyer Lookup 
-- Submenu: Market 
-- Button: Buyer Lookup 
-- Input: Minimum Wealth (1-10) 
-- Left Panel: Buyer Name 
-- Right Panel: Wealth 
select name, wealth from buyer where wealth >= ?; 

-- Query 3: Item Market Transactions 
-- Submenu: Market 
-- Button: Item Transactions 
-- Input: Item Name 
-- Left Panel: Transaction key 
-- Right Panel: Item Name, Manufacturer, Buyer, 
--              Value, Amount Bought, Total Value 
select MAR.transaction_key, 
    I.name as item_name, 
    MAN.name as manufacturer, 
    B.name as buyer, 
    MAR.value, 
    MAR.amnt_bought, 
    MAR.value * MAR.amnt_bought as total_value 
from Market MAR, Item I, Manufacturer MAN, Buyer B 
where MAR.item_id = I.item_id 
    and MAR.manufacturer_key = MAN.manufacturer_key 
    and MAR.buyer_key = B.buyer_key 
    and I.name = ? 
order by MAR.transaction_key; 

-- Query 4: Extractor Overview 
-- Submenu: Logistics 
-- Button: View Extractors 
-- Input: None 
-- Left Panel: Extractor Key 
-- Right Panel: Biome Name, Item Name, Deposit Key, 
--              Purity, Power Consumption, Efficiency 
select E.extractor_key, 
    B.name as biome_name, 
    I.name as item_name, 
    D.deposit_key, 
    D.purity, 
    E.power_consumption, 
    E.efficiency 
from Extractor E, Extractions X, Deposit D, Biome B, Item I 
where E.extractor_key = X.extractor_key 
    and X.deposit_key = D.deposit_key 
    and D.biome_key = B.biome_key 
    and D.item_id = I.item_id 
order by E.extractor_key; 

-- Query 5: Update Extractor Efficiency 
-- Submenu: Logistics 
-- Button: Update Efficiency 
-- Input: New Efficiency, Extractor Key (in that order) 
-- Output: Confirmation and refresh Extractor Overview 
update Extractor 
set efficiency = ? 
where extractor_key = ?; 

-- Query 6: Delete Market Transaction 
-- Submenu: Market 
-- Button: Cancel Transaction 
-- Input: Transaction Key 
-- Output: Confirmation and refresh Item Transactions 
-- Ask for confirmation before deletion 
delete from Market where transaction_key = ?; 


---------------------------------------------------------------------------

---------------------------------------------------------------------------



-- Retrieve all biomes
SELECT *
FROM Biome
ORDER BY biome_key;

-- Retrieve all deposit information
SELECT *
FROM Deposit
ORDER BY deposit_key;

-- Select all items with their associated biome and deposit information
-- Could easily be a view also
SELECT 
Biome.biome_key, 
Biome.name AS biome_name, 
Deposit.deposit_key, 
Deposit.purity, 
Item.item_id, 
Item.name AS item_name, 
Item.state,
Item.tier,
Item.description
FROM Biome
INNER JOIN Deposit ON Biome.biome_key = Deposit.biome_key
INNER JOIN Item ON Deposit.item_id = Item.item_id;

-- Insert a biome
WITH biome_count AS (
SELECT COUNT(biome_key) AS val
FROM Biome
)
INSERT INTO Biome
VALUES (
-- use actual count since 0-indexed
(SELECT biome_count.val FROM biome_count),
?, -- biome type
?, -- size
? -- custom name
);



-- Get all items
SELECT *
FROM Item
ORDER BY name;

-- Add an item
INSERT INTO Item (item_id, name, state, description, tier, market_value)
VALUES (
    ?, -- item id
    ?, -- name
    ?, -- state (of matter)
    ?, --  desc
    ?, -- tier (1-5)
    ? -- market value
    );




-- get all recipes with their associated item and yield
SELECT Item.item_id AS item_id, Recipe.recipe_key AS recipe_key, Item.name AS item_name, Recipe.name AS recipe_name, Product.base_yield as yield
FROM Recipe
INNER JOIN Product ON Recipe.product_key = Product.product_key
INNER JOIN Item ON Item.item_id = Product.item_id
ORDER BY item_id;



-- Get all manufacturers
SELECT * FROM Manufacturer;

-- Add a manufacturer
SELECT transaction_key, Item.item_id AS item_id, Item.name AS item_name, Buyer.name AS buyer_name, Manufacturer.name AS manuf_name, Market.value AS price, Market.amnt_bought AS quantity
FROM Market
INNER JOIN Item ON Item.item_id = Market.item_id
INNER JOIN Manufacturer ON Manufacturer.manufacturer_key = Market.manufacturer_key
INNER JOIN Buyer ON Buyer.buyer_key = Market.buyer_key
WHERE manuf_name = ?
ORDER BY manuf_name, buyer_name;
