WITH reference_payments AS (
    SELECT
        1 + (transaction_dt - 86400) / 604800 AS elapsed_week,
        product_code,
        transaction_amt,
        is_fraud
    FROM public.fraud_transaction_view
    WHERE transaction_dt >= 86400
      AND transaction_dt < 10972800
)
SELECT
    CASE
        WHEN GROUPING(product_code) = 0 THEN 'Product group'
        WHEN GROUPING(elapsed_week) = 0 THEN 'Elapsed week'
        ELSE 'Reference total'
    END AS summary_level,
    product_code,
    elapsed_week,
    COUNT(*) AS payments,
    COUNT(*) FILTER (WHERE is_fraud = 1) AS fraud_payments,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE is_fraud = 1) / COUNT(*),
        2
    ) AS fraud_rate_pct,
    COALESCE(SUM(transaction_amt) FILTER (WHERE is_fraud = 1), 0) AS fraud_value,
    percentile_disc(0.50) WITHIN GROUP (ORDER BY transaction_amt) AS amount_p50,
    percentile_disc(0.95) WITHIN GROUP (ORDER BY transaction_amt) AS amount_p95,
    percentile_disc(0.99) WITHIN GROUP (ORDER BY transaction_amt) AS amount_p99
FROM reference_payments
GROUP BY GROUPING SETS ((), (product_code), (elapsed_week))
ORDER BY GROUPING(product_code) + GROUPING(elapsed_week) DESC,
         summary_level, product_code, elapsed_week;