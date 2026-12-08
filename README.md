# 🌾 Indian Agri-Market (AGMARKNET) Price Analytics Pipeline

An end-to-end **Data Engineering & SQL Analytics** project that automates the extraction, domain-driven preprocessing, relational storage, and analytical querying of Indian agricultural market (mandi) commodity prices.

---

## 📌 Project Overview

Agricultural commodity prices across Indian mandis fluctuate daily based on harvest seasonality, regional supply-demand gaps, and market arrivals. This pipeline ingests **50,232+ historical records** via REST APIs, applies domain-specific data quality rules in Python, and prepares a clean relational dataset for advanced SQL analysis.

### Key Highlights
- **Automated REST API Ingestion:** Modular Python client (`AgmarknetIngestion`) fetching commodities, geographies, active markets, historical prices (`min`, `max`, `modal`), and arrival quantities.
- **Domain-Aware Data Cleaning:** Identifies hidden missing values (`0` entered for unreported `min_price`/`max_price`) and converts them to `NULL` without losing valid daily `modal_price` timelines.
- **Automated Quality Audits:** Pre- and post-cleaning checks for null rates, negative price anomalies, schema data types, and primary key duplicates.
- **SQL Analytical Readiness:** Structured for multi-year YoY price growth, seasonal volatility, regional spread comparisons, and anomaly detection using CTEs and Window Functions.

---

## 🏗️ Pipeline Architecture

```text
[AGMARKNET REST API]
         │
         ▼
[1. Ingestion Layer]      ──► Fetches commodities, geographies, markets & daily prices
         │
         ▼
[2. Preprocessing Layer]  ──► Audits types/negatives, converts 0s → NaN, formats dates
         │
         ▼
[3. Relational Database]  ──► Loads 50,232 validated rows into SQL tables
         │
         ▼
[4. SQL Analytics]        ──► Window functions, CTEs, volatility & regional benchmarks
```

---

## 📂 Repository Structure

```text
indian-agri-market-analytics-pipeline/
│
├── Configurations/
│   └── dataconfi.py            # API base URLs, headers & environment config (excluded from Git)
├── Pipelines/
│   ├── ingestion.py            # REST API client for commodities, geographies, markets & prices
    ├── DataFetching.py         # Fetch the data and save it as csv file
│   └── preprocessing.py        # Data quality checks, zero-to-null handler & date formatting
    └── db.py                   # it will load the csv file data into postsql database
├── sql/
│   ├── schema.sql              # Relational DDL (CREATE TABLE & indexes)
│   └── analysis_queries.sql    # 12 analytical SQL queries (YoY trends, volatility, spreads)
├── docs/
│   └── domain_architecture.png # End-to-end domain & pipeline architecture diagram
├── requirements.txt            # Python dependencies (requests, pandas, numpy)
└── README.md
```

---

## 🧹 Data Quality & Preprocessing Findings

During preprocessing of the raw **50,232 × 6** dataset, a critical domain rule was enforced:

> **Why `0` in `min_price` / `max_price` is converted to `NULL` instead of dropped:**  
> In mandi reporting, clerks often record only the `modal_price` (most frequent trade price) and leave `min_price` or `max_price` blank, which exports as `0`. Leaving `0` as a number skews `AVG()`, `MIN()`, and price-spread queries, while dropping the entire row destroys valid `modal_price` history. Converting `0` → `NaN` (`NULL` in SQL) preserves all **50,232 rows** while ensuring SQL aggregate functions ignore missing bounds.

| Metric / Check | Before Cleaning | After Cleaning |
| :--- | :---: | :---: |
| **Total Rows × Columns** | `50,232 × 6` | `50,232 × 6` |
| **`min_price` Nulls** | `1` (`0.002%`) | `7` (`0.014%`) |
| **`max_price` Nulls** | `0` (`0.000%`) | `6` (`0.012%`) |
| **`modal_price` Nulls** | `0` (`0.000%`) | `0` (`0.000%`) |
| **Negative Values** | `0` | `0` |
| **Invalid ID Types** | `0` | `0` |

---

## ⚙️ Setup & Usage

### 1. Clone the Repository
```bash
git clone https://github.com<venkateshakash46>/indian-agri-market-analytics-pipeline.git
cd indian-agri-market-analytics-pipeline
```

### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

### 3. Configure API Credentials
Create `Configurations/dataconfi.py` (never commit API keys to GitHub):
```python
BASE_URL = "https://data.gov.in..."
HEADERS = {"Authorization": "Bearer YOUR_API_KEY"}
```

### 4. Run Ingestion & Preprocessing
```bash
python Pipelines/ingestion.py
python Pipelines/DataFetching.py
python Pipelines/preprocessing.py
```

---

## 📊 Key Analytical Questions Solved in SQL

1. **Regional Price Spreads:** Which states and mandis show the widest gap between `min_price` and `max_price`?
2. **Year-over-Year (YoY) Trends:** How have modal prices shifted across consecutive harvest cycles (`LAG()`)?
3. **Seasonal Volatility:** Which months exhibit peak price instability (`STDDEV()` & coefficient of variation)?
4. **Market Benchmarking:** Which markets consistently trade above their state average (`AVG() OVER (PARTITION BY census_state_id)`)?
5. **Anomaly Detection:** Flagging sudden daily price spikes using 30-day rolling Z-scores.

---

## 🛠️ Tech Stack
- **Language:** Python 3.x (`requests`, `pandas`, `numpy`)
- **Database & Querying:** PostgreSQL / MySQL (CTEs, Window Functions, Aggregations)
- **Visualization / Documentation:** Matplotlib

---

## 📬 Connect
Built as part of an end-to-end Data Analytics & Engineering portfolio project. Feel free to fork, open issues, or connect on LinkedIn!
