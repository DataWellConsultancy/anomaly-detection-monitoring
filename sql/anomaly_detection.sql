-- ============================================================
-- Datawell Consultancy
-- Project: Anomaly Detection & Transaction Monitoring
-- File: anomaly_detection.sql
-- Purpose: Daily monitoring table and anomaly detection logic
-- Note: Queries reference master_dataset table. In DuckDB
--       replace master with read_csv_auto('data/cleaned/master_dataset.csv')
-- ============================================================


-- ─────────────────────────────────────────
-- STEP 1: Build Daily Monitoring Table
-- ─────────────────────────────────────────

SELECT
    txn_date,
    COUNT(*)                                                               AS txn_count,
    ROUND(SUM(amount_abs), 2)                                              AS total_volume,
    ROUND(AVG(amount_abs), 2)                                              AS avg_txn_value,
    SUM(CASE WHEN has_error = 'True' THEN 1 ELSE 0 END)                   AS error_count,
    ROUND(AVG(CASE WHEN has_error = 'True' THEN 1.0 ELSE 0 END)*100, 4)   AS error_rate_pct,
    SUM(CASE WHEN is_reversal = 'True' THEN 1 ELSE 0 END)                 AS reversal_count,
    SUM(CASE WHEN is_online = 'True' THEN 1 ELSE 0 END)                   AS online_count
FROM master
GROUP BY txn_date
ORDER BY txn_date;


-- ─────────────────────────────────────────
-- STEP 2: Rolling Average Anomaly Detection
-- Applied to transaction count
-- ─────────────────────────────────────────
-- Note: DuckDB supports window functions for rolling calculations.
-- The anomaly flag logic below uses a 7-day window with 2 std dev bands.

WITH daily_metrics AS (
    SELECT
        txn_date,
        COUNT(*)                                                           AS txn_count,
        ROUND(SUM(amount_abs), 2)                                          AS total_volume,
        ROUND(AVG(CASE WHEN has_error = 'True' THEN 1.0 ELSE 0 END)*100, 4) AS error_rate_pct
    FROM master
    GROUP BY txn_date
),

rolling_stats AS (
    SELECT
        txn_date,
        txn_count,
        total_volume,
        error_rate_pct,

        -- Transaction count rolling stats
        AVG(txn_count) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS txn_count_rolling_mean,

        STDDEV(txn_count) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS txn_count_rolling_std,

        -- Total volume rolling stats
        AVG(total_volume) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS volume_rolling_mean,

        STDDEV(total_volume) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS volume_rolling_std,

        -- Error rate rolling stats
        AVG(error_rate_pct) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS error_rolling_mean,

        STDDEV(error_rate_pct) OVER (
            ORDER BY txn_date
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ) AS error_rolling_std

    FROM daily_metrics
)

SELECT
    txn_date,
    txn_count,
    total_volume,
    error_rate_pct,

    -- Control bands — transaction count
    ROUND(txn_count_rolling_mean, 2)                                       AS txn_count_rolling_mean,
    ROUND(txn_count_rolling_mean + 2 * txn_count_rolling_std, 2)          AS txn_count_upper_band,
    ROUND(txn_count_rolling_mean - 2 * txn_count_rolling_std, 2)          AS txn_count_lower_band,

    -- Anomaly flag — transaction count
    CASE
        WHEN txn_count > txn_count_rolling_mean + 2 * txn_count_rolling_std THEN 'SPIKE'
        WHEN txn_count < txn_count_rolling_mean - 2 * txn_count_rolling_std THEN 'DROP'
        ELSE 'Normal'
    END AS txn_count_alert,

    -- Control bands — total volume
    ROUND(volume_rolling_mean, 2)                                          AS volume_rolling_mean,
    ROUND(volume_rolling_mean + 2 * volume_rolling_std, 2)                AS volume_upper_band,
    ROUND(volume_rolling_mean - 2 * volume_rolling_std, 2)                AS volume_lower_band,

    -- Anomaly flag — total volume
    CASE
        WHEN total_volume > volume_rolling_mean + 2 * volume_rolling_std THEN 'SPIKE'
        WHEN total_volume < volume_rolling_mean - 2 * volume_rolling_std THEN 'DROP'
        ELSE 'Normal'
    END AS volume_alert,

    -- Control bands — error rate
    ROUND(error_rolling_mean, 4)                                           AS error_rolling_mean,
    ROUND(error_rolling_mean + 2 * error_rolling_std, 4)                  AS error_upper_band,
    ROUND(error_rolling_mean - 2 * error_rolling_std, 4)                  AS error_lower_band,

    -- Anomaly flag — error rate
    CASE
        WHEN error_rate_pct > error_rolling_mean + 2 * error_rolling_std THEN 'SPIKE'
        WHEN error_rate_pct < error_rolling_mean - 2 * error_rolling_std THEN 'DROP'
        ELSE 'Normal'
    END AS error_alert

FROM rolling_stats
ORDER BY txn_date;


-- ─────────────────────────────────────────
-- STEP 3: Anomaly Summary by Year
-- ─────────────────────────────────────────

WITH daily_metrics AS (
    SELECT
        txn_date,
        EXTRACT(YEAR FROM CAST(txn_date AS DATE))                          AS txn_year,
        COUNT(*)                                                           AS txn_count,
        ROUND(SUM(amount_abs), 2)                                          AS total_volume,
        ROUND(AVG(CASE WHEN has_error = 'True' THEN 1.0 ELSE 0 END)*100, 4) AS error_rate_pct
    FROM master
    GROUP BY txn_date
)

SELECT
    txn_year,
    COUNT(*)                                                               AS total_days,
    ROUND(AVG(txn_count), 0)                                              AS avg_daily_txns,
    ROUND(AVG(error_rate_pct), 4)                                         AS avg_error_rate,
    ROUND(MIN(txn_count), 0)                                              AS min_daily_txns,
    ROUND(MAX(txn_count), 0)                                              AS max_daily_txns
FROM daily_metrics
GROUP BY txn_year
ORDER BY txn_year;
