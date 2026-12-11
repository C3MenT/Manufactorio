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