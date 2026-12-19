CREATE OR REPLACE VIEW public.fraud_transaction_view AS
SELECT
    t.transaction_id,
    t.transaction_dt,
    t.transaction_amt,
    t.product_code,
    t.is_fraud,
    i.device_type,
    i.transaction_id IS NOT NULL AS has_identity
FROM public.fraud_transactions AS t
LEFT JOIN public.fraud_identity AS i
    ON t.transaction_id = i.transaction_id;
