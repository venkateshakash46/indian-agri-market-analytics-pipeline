-- Q1. National Commodity Price Summary
SELECT 
    c.commodity_name,
    COUNT(*) AS total_records,
    ROUND(AVG(m.modal_price), 2) AS avg_modal_price,
    MIN(m.min_price) AS lowest_price,
    MAX(m.max_price) AS highest_price
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
GROUP BY c.commodity_name
ORDER BY avg_modal_price DESC;

-- Q2. Highest & Lowest Priced States per Commodity
WITH state_avg AS (
    SELECT 
        c.commodity_name,
        g.state_name,
        ROUND(AVG(m.modal_price), 2) AS avg_price,
        RANK() OVER (PARTITION BY c.commodity_name ORDER BY AVG(m.modal_price) DESC) AS high_rank,
        RANK() OVER (PARTITION BY c.commodity_name ORDER BY AVG(m.modal_price) ASC) AS low_rank
    FROM mandi_prices m
    JOIN commodities c ON m.commodity_id = c.commodity_id
    JOIN geographies g ON m.census_state_id = g.census_state_id
    GROUP BY c.commodity_name, g.state_name
)
SELECT 
    commodity_name, 
    state_name, 
    avg_price,
    CASE WHEN high_rank = 1 THEN 'Highest State' ELSE 'Lowest State' END AS price_tier
FROM state_avg
WHERE high_rank = 1 OR low_rank = 1
ORDER BY commodity_name, avg_price DESC;

-- Q3. State vs. National Daily Price Benchmark (OVER PARTITION BY)
SELECT 
    m.date,
    c.commodity_name,
    g.state_name,
    m.modal_price AS state_modal_price,
    ROUND(AVG(m.modal_price) OVER (PARTITION BY m.commodity_id, m.date), 2) AS national_daily_avg,
    ROUND(m.modal_price - AVG(m.modal_price) OVER (PARTITION BY m.commodity_id, m.date), 2) AS diff_from_national
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
JOIN geographies g ON m.census_state_id = g.census_state_id
ORDER BY m.date DESC, c.commodity_name
LIMIT 100;

-- Q4. Widest Intra-Day Price Spread (Max - Min)
SELECT 
    c.commodity_name,
    g.state_name,
    ROUND(AVG(m.max_price - m.min_price), 2) AS avg_price_spread,
    MAX(m.max_price - m.min_price) AS max_price_spread
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
JOIN geographies g ON m.census_state_id = g.census_state_id
WHERE m.min_price IS NOT NULL AND m.max_price IS NOT NULL
GROUP BY c.commodity_name, g.state_name
ORDER BY avg_price_spread DESC
LIMIT 15;

-- Q5. Month-over-Month (MoM) Price Growth (%)
WITH monthly_prices AS (
    SELECT 
        c.commodity_name,
        DATE_TRUNC('month', m.date)::DATE AS month_start,
        ROUND(AVG(m.modal_price), 2) AS avg_monthly_price
    FROM mandi_prices m
    JOIN commodities c ON m.commodity_id = c.commodity_id
    GROUP BY c.commodity_name, DATE_TRUNC('month', m.date)
)
SELECT 
    commodity_name,
    month_start,
    avg_monthly_price,
    LAG(avg_monthly_price) OVER (PARTITION BY commodity_name ORDER BY month_start) AS prev_month_price,
    ROUND(
        ((avg_monthly_price - LAG(avg_monthly_price) OVER (PARTITION BY commodity_name ORDER BY month_start)) 
        / NULLIF(LAG(avg_monthly_price) OVER (PARTITION BY commodity_name ORDER BY month_start), 0)) * 100, 
    2) AS mom_growth_pct
FROM monthly_prices
ORDER BY commodity_name, month_start;

-- Q6. Year-over-Year (YoY) Price Comparison
WITH monthly_prices AS (
    SELECT 
        c.commodity_name,
        EXTRACT(YEAR FROM m.date)::INT AS yr,
        EXTRACT(MONTH FROM m.date)::INT AS mth,
        ROUND(AVG(m.modal_price), 2) AS avg_price
    FROM mandi_prices m
    JOIN commodities c ON m.commodity_id = c.commodity_id
    GROUP BY c.commodity_name, EXTRACT(YEAR FROM m.date), EXTRACT(MONTH FROM m.date)
)
SELECT 
    commodity_name,
    yr,
    mth,
    avg_price,
    LAG(avg_price) OVER (PARTITION BY commodity_name, mth ORDER BY yr) AS prev_year_price,
    ROUND(
        ((avg_price - LAG(avg_price) OVER (PARTITION BY commodity_name, mth ORDER BY yr)) 
        / NULLIF(LAG(avg_price) OVER (PARTITION BY commodity_name, mth ORDER BY yr), 0)) * 100, 
    2) AS yoy_change_pct
FROM monthly_prices
ORDER BY commodity_name, yr, mth;

-- Q7. 7-Day & 30-Day Moving Averages
SELECT 
    m.date,
    c.commodity_name,
    g.state_name,
    m.modal_price,
    ROUND(AVG(m.modal_price) OVER (
        PARTITION BY m.commodity_id, m.census_state_id 
        ORDER BY m.date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_7d,
    ROUND(AVG(m.modal_price) OVER (
        PARTITION BY m.commodity_id, m.census_state_id 
        ORDER BY m.date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ), 2) AS moving_avg_30d
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
JOIN geographies g ON m.census_state_id = g.census_state_id
ORDER BY c.commodity_name, g.state_name, m.date
LIMIT 100;

-- Q8. Peak & Trough Price Dates per Commodity & State
WITH ranked_dates AS (
    SELECT 
        c.commodity_name,
        g.state_name,
        m.date,
        m.modal_price,
        RANK() OVER (PARTITION BY c.commodity_name, g.state_name ORDER BY m.modal_price DESC) AS peak_rk,
        RANK() OVER (PARTITION BY c.commodity_name, g.state_name ORDER BY m.modal_price ASC) AS low_rk
    FROM mandi_prices m
    JOIN commodities c ON m.commodity_id = c.commodity_id
    JOIN geographies g ON m.census_state_id = g.census_state_id
)
SELECT 
    commodity_name, 
    state_name, 
    date, 
    modal_price,
    CASE WHEN peak_rk = 1 THEN 'All-Time High' ELSE 'All-Time Low' END AS milestone
FROM ranked_dates
WHERE peak_rk = 1 OR low_rk = 1
ORDER BY commodity_name, state_name, modal_price DESC;


-- Q9. Most Volatile Commodities (Coefficient of Variation %)
SELECT 
    c.commodity_name,
    ROUND(AVG(m.modal_price), 2) AS mean_price,
    ROUND(STDDEV(m.modal_price), 2) AS price_stddev,
    ROUND((STDDEV(m.modal_price) / NULLIF(AVG(m.modal_price), 0)) * 100, 2) AS volatility_cv_pct
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
GROUP BY c.commodity_name
HAVING COUNT(*) > 30
ORDER BY volatility_cv_pct DESC;

-- Q10. Seasonal Harvest Price Patterns (By Calendar Month)
SELECT 
    c.commodity_name,
    EXTRACT(MONTH FROM m.date)::INT AS month_num,
    TRIM(TO_CHAR(m.date, 'Month')) AS month_name,
    ROUND(AVG(m.modal_price), 2) AS seasonal_avg_price
FROM mandi_prices m
JOIN commodities c ON m.commodity_id = c.commodity_id
GROUP BY c.commodity_name, EXTRACT(MONTH FROM m.date), TRIM(TO_CHAR(m.date, 'Month'))
ORDER BY c.commodity_name, month_num;

-- Q11. Sudden Price Spike Anomaly Detection (Rolling Z-Score > 2)
WITH rolling_stats AS (
    SELECT 
        m.date,
        c.commodity_name,
        g.state_name,
        m.modal_price,
        AVG(m.modal_price) OVER (PARTITION BY m.commodity_id, m.census_state_id ORDER BY m.date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS avg_30d,
        STDDEV(m.modal_price) OVER (PARTITION BY m.commodity_id, m.census_state_id ORDER BY m.date ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) AS std_30d
    FROM mandi_prices m
    JOIN commodities c ON m.commodity_id = c.commodity_id
    JOIN geographies g ON m.census_state_id = g.census_state_id
)
SELECT 
    date,
    commodity_name,
    state_name,
    modal_price,
    ROUND(avg_30d, 2) AS rolling_30d_avg,
    ROUND((modal_price - avg_30d) / NULLIF(std_30d, 0), 2) AS z_score
FROM rolling_stats
WHERE std_30d > 0 AND ((modal_price - avg_30d) / std_30d) > 2.0
ORDER BY z_score DESC
LIMIT 25;

-- Q12. State Data Coverage & Missing Bounds Audit
SELECT 
    g.state_name,
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(m.min_price) AS missing_min_count,
    COUNT(*) - COUNT(m.max_price) AS missing_max_count,
    ROUND((COUNT(m.min_price)::NUMERIC / COUNT(*)) * 100, 2) AS completeness_pct
FROM mandi_prices m
JOIN geographies g ON m.census_state_id = g.census_state_id
GROUP BY g.state_name
ORDER BY total_rows DESC;

