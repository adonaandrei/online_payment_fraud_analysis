CREATE TABLE public.fraud_transactions (
    transaction_id bigint PRIMARY KEY,
    transaction_dt bigint,
    transaction_amt numeric,
    product_code text,
    is_fraud smallint CHECK (is_fraud IN (0, 1))
);

CREATE TABLE public.fraud_identity (
    transaction_id bigint PRIMARY KEY,
    device_type text
);
