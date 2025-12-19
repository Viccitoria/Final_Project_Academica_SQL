# 1

WITH
clients AS (
SELECT ID_client, COUNT(amount)
FROM (
	SELECT ID_client, date_new, COUNT(DISTINCT(ID_client)) AS amount
	FROM transactions
	GROUP BY ID_client, date_new
	ORDER BY ID_client) a
GROUP BY ID_client
HAVING COUNT(amount) = 13),

avg_payment_month AS (
SELECT ID_client, ROUND(AVG(avg_payment_per_month), 2) AS avg_payment_per_months
FROM (
	SELECT ID_client, date_new, AVG(Sum_payment) AS avg_payment_per_month
	FROM transactions
	GROUP BY ID_client, date_new) b
GROUP BY ID_client)

SELECT c.ID_client, ROUND(AVG(t.Sum_payment), 2) AS avg_payment_per_year, av.avg_payment_per_months, COUNT(t.Sum_payment) AS transactions_amount_per_year
FROM clients c
JOIN avg_payment_month av ON c.ID_client = av.ID_client
JOIN transactions t ON c.ID_client = t.ID_client
GROUP BY c.ID_client;



# 2

WITH gender AS (
  SELECT a.date_new, a.alls, m.male, f.female, n.na_null,
         CONCAT(ROUND(m.male / a.alls * 100.0, 1), '%') AS M,
         CONCAT(ROUND(f.female / a.alls * 100.0, 1), '%') AS F,
         CONCAT(ROUND(n.na_null / a.alls * 100.0, 1), '%') AS NA
  FROM (
    SELECT date_new, COUNT(DISTINCT ID_client) AS alls
    FROM transactions
    GROUP BY date_new
  ) a
  JOIN (
    SELECT t.date_new, COUNT(DISTINCT t.ID_client) AS male
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_client
    WHERE c.Gender = 'M'
    GROUP BY t.date_new
  ) m ON a.date_new = m.date_new
  JOIN (
    SELECT t.date_new, COUNT(DISTINCT t.ID_client) AS female
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_client
    WHERE c.Gender = 'F'
    GROUP BY t.date_new
  ) f ON a.date_new = f.date_new
  JOIN (
    SELECT t.date_new, COUNT(DISTINCT t.ID_client) AS na_null
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_client
    WHERE c.Gender IS NULL
    GROUP BY t.date_new
  ) n ON a.date_new = n.date_new
)

SELECT
  t.date_new,
  ROUND(AVG(t.Sum_payment), 2) AS avg_payments,
  COUNT(*) AS transaction_amount,
  COUNT(DISTINCT t.ID_client) AS clients,
  CONCAT(ROUND(COUNT(*) / (SELECT COUNT(*) FROM transactions) * 100.0, 1), '%') AS transaction_amount_rate,
  CONCAT(ROUND(SUM(t.Sum_payment) / (SELECT SUM(Sum_payment) FROM transactions) * 100.0, 1), '%') AS payment_rate,
  g.M,
  g.F,
  g.NA
FROM transactions t
JOIN gender g ON t.date_new = g.date_new
GROUP BY t.date_new
ORDER BY t.date_new;



# 3

SELECT
	age_group,
    CONCAT(year, ', Q', quarter) AS quarter,
    sum_payment_per_quarter,
    SUM(sum_payment_per_quarter) OVER (PARTITION BY age_group) AS sum_payment_per_year_by_age_group,
    CONCAT(ROUND(sum_payment_per_quarter / SUM(sum_payment_per_quarter) OVER (PARTITION BY age_group) * 100.0, 1), '%') AS payment_rate,
    transactions_amount_per_quarter,
    SUM(transactions_amount_per_quarter) OVER (PARTITION BY age_group) AS transactions_amount_per_year_by_age_group,
    CONCAT(ROUND(transactions_amount_per_quarter / SUM(transactions_amount_per_quarter) OVER (PARTITION BY age_group) * 100.0, 1), '%') AS transaction_amount_rate
FROM (
SELECT
	IFNULL(CONCAT(FLOOR(c.Age / 10) * 10, ' - ', IF (LENGTH(FLOOR(c.Age / 10) * 10) = 2, CONCAT(LEFT(FLOOR(c.Age / 10) * 10, 1), 9), 9)), 'No Data') AS age_group,
    YEAR(t.date_new) AS year,
    QUARTER(t.date_new) AS quarter,
	SUM(Sum_payment) AS sum_payment_per_quarter,
    COUNT(Sum_payment) AS transactions_amount_per_quarter
FROM customers c
JOIN transactions t ON c.Id_client = t.ID_client
GROUP BY age_group, YEAR(date_new), QUARTER(date_new)
ORDER BY age_group, YEAR(date_new), QUARTER(date_new)
) a
ORDER BY age_group;