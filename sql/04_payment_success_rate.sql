-- PAYMENT SUCCESS RATE BY PAYMENT METHOD

SELECT
    payment_method,

    COUNT(payment_id) AS total_transactions,

    COUNT(*) FILTER (
        WHERE successful_payment = TRUE
    ) AS successful_transactions,

    COUNT(*) FILTER (
        WHERE payment_status = 'failed'
    ) AS failed_transactions,

    COUNT(*) FILTER (
        WHERE payment_status = 'refunded'
    ) AS refunded_transactions,

    ROUND(
        SUM(amount) FILTER (
            WHERE successful_payment = TRUE
        ),
        2
    ) AS successful_payment_amount,

    ROUND(
        COUNT(*) FILTER (
            WHERE successful_payment = TRUE
        ) * 100.0 / NULLIF(COUNT(*), 0),
        2
    ) AS success_rate_percentage

FROM analytics.fct_payments

GROUP BY payment_method

ORDER BY success_rate_percentage DESC;