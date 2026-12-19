SELECT
    COUNT(*) AS payment_rows,
    SUM(transaction_amt) AS payment_total
FROM public.fraud_transactions;

SELECT COUNT(*) AS identity_rows
FROM public.fraud_identity;

SELECT
    COUNT(*) AS joined_rows,
    COUNT(DISTINCT transaction_id) AS unique_payments,
    SUM(transaction_amt) AS joined_total,
    COUNT(*) FILTER (WHERE has_identity) AS matched,
    COUNT(*) FILTER (WHERE NOT has_identity) AS unmatched
FROM public.fraud_transaction_view;
