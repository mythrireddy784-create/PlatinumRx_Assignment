-- Q1
SELECT b.user_id, b.room_no
FROM bookings b
JOIN (
  SELECT user_id, MAX(booking_date) AS last_booking
  FROM bookings
  GROUP BY user_id
) lb
ON b.user_id = lb.user_id 
AND b.booking_date = lb.last_booking;

-- Q2
SELECT 
  bc.booking_id,
  SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i 
  ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 11 
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.booking_id;

-- Q3
WITH item_orders AS (
  SELECT 
    MONTH(bc.bill_date) AS month,
    bc.item_id,
    SUM(bc.item_quantity) AS total_quantity
  FROM booking_commercials bc
  WHERE YEAR(bc.bill_date) = 2021
  GROUP BY MONTH(bc.bill_date), bc.item_id
),
ranked_items AS (
  SELECT *,
    RANK() OVER (PARTITION BY month ORDER BY total_quantity DESC) AS rnk_desc,
    RANK() OVER (PARTITION BY month ORDER BY total_quantity ASC) AS rnk_asc
  FROM item_orders
)
SELECT 
  month,
  item_id,
  total_quantity,
  CASE 
    WHEN rnk_desc = 1 THEN 'Most Ordered'
    WHEN rnk_asc = 1 THEN 'Least Ordered'
  END AS category
FROM ranked_items
WHERE rnk_desc = 1 OR rnk_asc = 1;

-- Q4
SELECT 
  bc.bill_id,
  SUM(i.item_rate * bc.item_quantity) AS bill_amount
FROM booking_commercials bc
JOIN items i 
  ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10 
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;

-- Q5
WITH bill_data AS (
  SELECT 
    b.user_id,
    MONTH(bc.bill_date) AS month,
    bc.bill_id,
    SUM(i.item_rate * bc.item_quantity) AS bill_amount
  FROM booking_commercials bc
  JOIN items i 
    ON bc.item_id = i.item_id
  JOIN bookings b 
    ON bc.booking_id = b.booking_id
  WHERE YEAR(bc.bill_date) = 2021
  GROUP BY b.user_id, MONTH(bc.bill_date), bc.bill_id
),
ranked_bills AS (
  SELECT *,
    DENSE_RANK() OVER (PARTITION BY month ORDER BY bill_amount DESC) AS rnk
  FROM bill_data
)
SELECT 
  user_id,
  month,
  bill_id,
  bill_amount
FROM ranked_bills
WHERE rnk = 2;
