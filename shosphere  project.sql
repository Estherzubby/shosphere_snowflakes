use role compute_wh;
create warehouse admim_wh;
use warehouse admim_wh
create database shosphere;
use database  shosphere

create schema shosphere.Bronze;

create schema shosphere.silver;

create schema shosphere.Gold;

create or replace file format file_csv
type='CSV'
skip_header=1
field_delimiter=','
field_optionally_enclosed_By='"'
null_if=('NULL','null', '')

---create stage 
Create or replace stage shop_stage
file_format=file_csv

---Bronze layer
create or replace table bronze.orders(
    ORDER_ID VARCHAR(50),
    CUSTOMER_ID VARCHAR(50),
    ORDER_DATE VARCHAR(50),
    ORDER_STATUS VARCHAR(50),
    PAYMENT_METHOD VARCHAR(50),
    SALES_CHANNEL VARCHAR(50),
    SHIPPING_FEE VARCHAR(50)
);

create or replace table bronze.order_items(
    ORDER_ITEM_ID VARCHAR(50),
    ORDER_ID VARCHAR(50),
    PRODUCT_ID VARCHAR(50),
    QUANTITY VARCHAR(50),
    UNIT_PRICE VARCHAR(50)
);

create or replace Table bronze.product(
PRODUCT_ID VARCHAR(50),
    PRODUCT_NAME VARCHAR(100),
    CATEGORY VARCHAR(50),
    UNIT_COST VARCHAR(50),
    UNIT_PRICE VARCHAR(50),
    PRODUCT_STATUS VARCHAR(50)
)

create or replace table bronze.customer(
    CUSTOMER_ID VARCHAR(50),
    CUSTOMER_NAME VARCHAR(100),
    EMAIL VARCHAR(150),
    STATE VARCHAR(50),
    CUSTOMER_SEGMENT VARCHAR(50),
    SIGNUP_DATE VARCHAR(50)



COPY INTO BRONZE.CUSTOMER
FROM @SHOP_STAGE/customers.csv
FILE_FORMAT = (FORMAT_NAME = File_CSV)
ON_ERROR = 'CONTINUE';

copy into bronze.orders
from @shop_stage/orders.csv
file_format=(format_name=file_csv)
on_error= 'CONTINUE';

select * from bronze.orders
select * from bronze.customer

copy into bronze.product
from @shop_stage/products.csv
file_format=(format_name=file_csv)
on_error='continue';

copy into bronze.order_items
from @shop_stage/order_items.csv
file_format=(format_name=file_csv)
on_error='continue';

----silver layer
create OR replace table silver.CUSTOMER(
    CUSTOMER_ID VARCHAR(50),
    CUSTOMER_NAME VARCHAR(100),
    EMAIL VARCHAR(150),
    STATE VARCHAR(50),
    CUSTOMER_SEGMENT VARCHAR(50),
    SIGNUP_DATE DATE
)


create or replace table silver.orders(
    ORDER_ID VARCHAR(50),
    CUSTOMER_ID VARCHAR(50),
    ORDER_DATE date,
    ORDER_STATUS VARCHAR(50),
    PAYMENT_METHOD VARCHAR(50),
    SALES_CHANNEL VARCHAR(50),
    SHIPPING_FEE float
);

create or replace table silver.order_items(
    ORDER_ITEM_ID VARCHAR(50),
    ORDER_ID VARCHAR(50),
    PRODUCT_ID VARCHAR(50),
    QUANTITY integer,
    UNIT_PRICE float
);

create or replace Table silver.product(
    PRODUCT_ID VARCHAR(50),
    PRODUCT_NAME VARCHAR(100),
    CATEGORY VARCHAR(50),
    UNIT_COSt NUMBER(10,2),
    UNIT_PRICE NUMBER(10,2),
    PRODUCT_STATUS VARCHAR(50)
)



select email from  silver.CUSTOMER
where email  not like '%@%.%'


insert into silver.CUSTOMER(
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    STATE,
    CUSTOMER_SEGMENT,
    SIGNUP_DATE
)
select 
    CUSTOMER_ID,
    Initcap(trim(CUSTOMER_NAME)),
    lower(trim(EMAIL)),
    Initcap(trim(STATE)),
    Initcap(trim(CUSTOMER_SEGMENT)),
    try_to_date(SIGNUP_DATE)
from bronze.customer
WHERE CUSTOMER_ID IS NOT NULL
  AND CUSTOMER_NAME IS NOT NULL
  AND EMAIL IS NOT NULL
  AND STATE IS NOT NULL
  AND CUSTOMER_SEGMENT IS NOT NULL
  AND TRY_TO_DATE(SIGNUP_DATE) IS NOT NULL;

INSERT INTO SILVER.ORDERS (
    ORDER_ID,
    CUSTOMER_ID,
    ORDER_DATE,
    ORDER_STATUS,
    PAYMENT_METHOD,
    SALES_CHANNEL,
    SHIPPING_FEE
)
SELECT
    TRIM(ORDER_ID),
    TRIM(CUSTOMER_ID),
    TRY_TO_DATE(TRIM(ORDER_DATE)),
    INITCAP(TRIM(ORDER_STATUS)),
    INITCAP(TRIM(PAYMENT_METHOD)),
    INITCAP(TRIM(SALES_CHANNEL)),
    TRY_TO_DECIMAL(SHIPPING_FEE, 10, 2)
FROM BRONZE.ORDERS
WHERE ORDER_ID IS NOT NULL
  AND CUSTOMER_ID IS NOT NULL
  AND TRY_TO_DATE(TRIM(ORDER_DATE)) IS NOT NULL
  AND SHIPPING_FEE IS NOT NULL
  AND TRY_TO_DECIMAL(SHIPPING_FEE, 10, 2) IS NOT NULL;

INSERT INTO SILVER.ORDER_ITEMS (
    ORDER_ITEM_ID,
    ORDER_ID,
    PRODUCT_ID,
    QUANTITY,
    UNIT_PRICE
)
SELECT
    TRIM(ORDER_ITEM_ID) ,
    TRIM(ORDER_ID),
    TRIM(PRODUCT_ID),
    TRY_TO_NUMBER(QUANTITY),
    TRY_TO_DECIMAL(UNIT_PRICE, 10, 2)
FROM BRONZE.ORDER_ITEMS
WHERE ORDER_ITEM_ID IS NOT NULL
  AND ORDER_ID IS NOT NULL
  AND PRODUCT_ID IS NOT NULL
  AND TRY_TO_NUMBER(QUANTITY) IS NOT NULL
  AND TRY_TO_NUMBER(QUANTITY) > 0
  AND TRY_TO_DECIMAL(UNIT_PRICE, 10, 2) IS NOT NULL
  AND TRY_TO_DECIMAL(UNIT_PRICE, 10, 2) > 0;

  INSERT INTO SILVER.PRODUCT (
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,
    UNIT_COST,
    UNIT_PRICE,
    PRODUCT_STATUS
)
SELECT
    TRIM(PRODUCT_ID),
    INITCAP(TRIM(PRODUCT_NAME)),
    CASE
        WHEN LOWER(TRIM(CATEGORY)) = 'electronics'
        THEN 'Electronics'
        ELSE INITCAP(TRIM(CATEGORY))
    END,
    TRY_TO_DECIMAL(UNIT_COST, 10, 2),
    TRY_TO_DECIMAL(UNIT_PRICE, 10, 2),
    INITCAP(TRIM(PRODUCT_STATUS))
FROM BRONZE.PRODUCT
WHERE PRODUCT_ID IS NOT NULL
    AND PRODUCT_NAME IS NOT NULL
    AND CATEGORY IS NOT NULL
    AND TRY_TO_DECIMAL(UNIT_COST, 10, 2) IS NOT NULL
    AND TRY_TO_DECIMAL(UNIT_PRICE, 10, 2) IS NOT NULL
    AND TRY_TO_DECIMAL(UNIT_COST, 10, 2) > 0
    AND TRY_TO_DECIMAL(UNIT_PRICE, 10, 2) > 0
    AND PRODUCT_STATUS IS NOT NULL;

select product_id,count(*)
from  silver.product
group by product_id
having count(*) > 1;

SELECT ORDER_ID, COUNT(*)
FROM silver.ORDERS
GROUP BY ORDER_ID
HAVING COUNT(*) > 1;

 select ORDER_ITEM_ID,count(*)
 from silver.order_items
 group by ORDER_ITEM_ID
 having count(*) >1

SELECT CUSTOMER_ID, COUNT(*)
FROM silver.customer
GROUP BY CUSTOMER_ID
HAVING COUNT(*) > 1;


create or replace table silver.customer as
select * from silver.customer
qualify row_number() over(
partition by  CUSTOMER_ID
order by CUSTOMER_ID)=1;

create or replace table  silver.order_items as
select * from  silver.order_items
qualify row_number() over(
partition by ORDER_ITEM_ID
order by ORDER_ITEM_ID
)=1;


create or replace table silver.orders as 
select * from silver.orders 
qualify row_number() over(
partition by order_id
order by order_id
)=1;


----Gold layer
SELECT *
FROM SILVER.ORDERS O
JOIN SILVER.ORDER_ITEMS I
    ON O.ORDER_ID = I.ORDER_ID;

create or replace table gold.Sales_summarry (
    SALES_MONTH DATE,
    TOTAL_ORDERS INTEGER,
    TOTAL_QUANTITY INTEGER,
    TOTAL_PRODUCT_SALES NUMBER(18,2),
    TOTAL_SHIPPING_FEES NUMBER(18,2),
    TOTAL_REVENUE NUMBER(18,2)
);

CREATE OR REPLACE TABLE GOLD.GOLD_SALES_SUMMARY AS

SELECT
    o.ORDER_ID,
    o.ORDER_DATE,
    o.CUSTOMER_ID,
    c.CUSTOMER_NAME,
    c.EMAIL,
    c.STATE,
    c.CUSTOMER_SEGMENT,

    oi.PRODUCT_ID,
    p.PRODUCT_NAME,
    p.CATEGORY,

    oi.QUANTITY,
    p.UNIT_PRICE,
    p.UNIT_COST,

    (oi.QUANTITY * p.UNIT_PRICE) AS GROSS_SALES,

    (oi.QUANTITY * p.UNIT_COST) AS TOTAL_COST,

    (oi.QUANTITY * p.UNIT_PRICE) - (oi.QUANTITY * p.UNIT_COST) AS PROFIT,

    o.ORDER_STATUS

FROM SILVER.ORDERS o

LEFT JOIN SILVER.CUSTOMERS c
    ON o.CUSTOMER_ID = c.CUSTOMER_ID

LEFT JOIN SILVER.ORDER_ITEMS oi
    ON o.ORDER_ID = oi.ORDER_ID

LEFT JOIN SILVER.PRODUCTS p
    ON oi.PRODUCT_ID = p.PRODUCT_ID;

CREATE OR REPLACE TABLE GOLD.GOLD_PRODUCT_PERFORMANCE AS

SELECT
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY,

    SUM(QUANTITY) AS TOTAL_QUANTITY_SOLD,

    SUM(GROSS_SALES) AS TOTAL_REVENUE,

    SUM(TOTAL_COST) AS TOTAL_COST,

    SUM(PROFIT) AS TOTAL_PROFIT,

    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS

FROM GOLD.GOLD_SALES_SUMMARY

WHERE ORDER_STATUS <> 'Cancelled'

GROUP BY
    PRODUCT_ID,
    PRODUCT_NAME,
    CATEGORY;

    CREATE OR REPLACE TABLE GOLD.GOLD_CUSTOMER_ANALYSIS AS

SELECT
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    STATE,
    CUSTOMER_SEGMENT,

    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS,

    SUM(GROSS_SALES) AS TOTAL_SPENDING,

    SUM(PROFIT) AS TOTAL_PROFIT_GENERATED,

    AVG(GROSS_SALES) AS AVERAGE_ORDER_LINE_VALUE

FROM GOLD.GOLD_SALES_SUMMARY

WHERE ORDER_STATUS <> 'Cancelled'

GROUP BY
    CUSTOMER_ID,
    CUSTOMER_NAME,
    EMAIL,
    STATE,
    CUSTOMER_SEGMENT;

    CREATE OR REPLACE TABLE GOLD.GOLD_MONTHLY_REVENUE AS

SELECT
    YEAR(ORDER_DATE) AS SALES_YEAR,

    MONTH(ORDER_DATE) AS SALES_MONTH,

    SUM(GROSS_SALES) AS TOTAL_REVENUE,

    SUM(TOTAL_COST) AS TOTAL_COST,

    SUM(PROFIT) AS TOTAL_PROFIT,

    COUNT(DISTINCT ORDER_ID) AS TOTAL_ORDERS

FROM GOLD.GOLD_SALES_SUMMARY

WHERE ORDER_STATUS <> 'Cancelled'

GROUP BY
    YEAR(ORDER_DATE),
    MONTH(ORDER_DATE);