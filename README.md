# 🌾 Agmarknet Agricultural Commodity Price & Volatility Analytics

An end-to-end data analytics project analyzing Indian agricultural mandi (market) prices across states and commodities using **PostgreSQL (Star Schema + Window Functions)** and **Power BI**.

## 🎯 Business Problem
Agricultural supply chains in India face sharp seasonal swings and regional price gaps. This project cleans raw Agmarknet mandi records, models them into a relational warehouse, and visualizes price trajectories, seasonal harvest effects, and market volatility (`CV %`) to identify supply bottlenecks.

## 🏗️ Data Architecture & Tech Stack
* **Database & ETL:** PostgreSQL (Star Schema modeling with `mandi_prices` fact table linked to `geographies` and `commodities` dimension tables)
* **SQL Techniques:** CTEs, Window Functions (`LAG`, `RANK`, Rolling Averages), `NULLIF` division-by-zero guards, Coefficient of Variation (`STDDEV / AVG`)
* **BI & Visualization:** Power BI Desktop (DAX measures, interactive India Filled Map, synced cross-page slicers)

## 📊 Dashboard Overview

### 1. Executive & Regional Overview
![Executive Overview](images/page1_executive_overview.png)
* Tracks overall **Average Modal Price**, **Volatility (CV %)**, **Intra-Day Price Spread**, and **Total Records** across Indian states.

### 2. Trends & Seasonality
![Trends and Seasonality](images/page2_trends_seasonality.png)
* Compares multi-month price trajectories and isolates calendar-month harvest drops vs. lean-season price spikes.

### 3. Volatility & Risk Analysis
![Volatility and Risk](images/page3_volatility_risk.png)
* Uses a Price vs. Volatility (`CV %`) scatter matrix and state-level spread rankings to highlight high-risk crop-state markets.

## 🔍 Key Analytical Findings
* **Highest Price Volatility:** `Wheat` recorded the highest price instability at `53.50%` CV, driven by seasonal supply shocks.
* **Widest Intra-Day Spread:** `Gujarat` showed an average daily spread of `₹1381.92/quintal`, signaling local quality variance or market bottlenecks.
* **Seasonal Pattern:** Modal prices consistently dipped during `2020` and peaked in `2025`.
