# Anomaly Detection & Transaction Monitoring
### Datawell Consultancy

---

## Business Problem

A fintech company processing millions of transactions annually had no automated
mechanism to detect when daily transaction behaviour deviated from normal. Platform
issues — gateway failures, error rate spikes, processing outages — were being
discovered hours or days after they occurred. By the time the operations team
identified a problem, significant revenue had already been lost and the window
for rapid response had closed.

The detection process relied entirely on individuals manually reviewing daily
summary reports. This was slow, inconsistent, and dependent on someone noticing
something unusual in a table of numbers rather than being alerted to it directly.

**Our engagement:** Build a robust, explainable anomaly detection system on daily
transaction metrics that flags unusual behaviour automatically and produces a
prioritised, actionable alert report.

---

## Methodology — Rolling Average with Control Bands

We use a **7-day rolling average** with **upper and lower control bands set at
2 standard deviations** from the rolling mean. Any day falling outside these
bands is flagged as anomalous and classified as either a SPIKE or a DROP.

**Why this method:**

- Fully explainable to non-technical business stakeholders
- Self-calibrating — bands adapt to gradual volume growth without manual updates
- No labelled training data required
- Industry standard for operational process monitoring
- Produces results a business team can immediately act on

**Applied to three daily metrics:**

| Metric | What It Detects |
|--------|----------------|
| Transaction Count | Volume anomalies — platform outages, traffic spikes |
| Total Volume (USD) | Revenue anomalies — unusual spend patterns |
| Error Rate % | Quality anomalies — gateway failures, fraud surges |

---

## Dataset

| Source | Records | Description |
|--------|---------|-------------|
| `master_dataset.csv` | 1M+ transactions | Cleaned and unified transaction data — 2010 to 2019 |

---

## Key Results

| Metric | Anomalous Days | Spikes | Drops |
|--------|---------------|--------|-------|
| Transaction Count | 27 (0.8%) | 6 | 21 |
| Total Volume | 31 (0.9%) | 21 | 10 |
| Error Rate % | 28 (0.8%) | 24 | 4 |
| **Total Alerts** | **86 across 83 unique dates** | **51** | **35** |

---

## Critical Findings

| Finding | Detail |
|---------|--------|
| Leap Day Outages | February 29, 2012 and 2016 show near-total platform failures at -99.6% and -99.1% deviation — likely a date handling bug |
| Worst Error Spike | 2019-08-05 error rate deviated 128.6% above the rolling mean |
| Error Rate Dominant | 24 of 28 error rate anomalies are spikes — the most frequent and severe alert type |
| Severity Split | Most alerts cluster at 5-30% deviation — a distinct cluster at 80-130% represents genuinely critical events |

---

## Project Structure

```
anomaly-detection-monitoring/
├── data/
│   ├── raw/                        <- Source master dataset
│   └── cleaned/                    <- Monitoring outputs
│       ├── daily_monitoring_table.csv
│       ├── anomaly_alert_report.csv
│       └── anomaly_yearly_summary.csv
├── notebooks/
│   └── 01_anomaly_detection.ipynb  <- Full detection pipeline
├── sql/
│   └── anomaly_detection.sql       <- Detection logic in pure SQL
├── dashboard/
│   ├── anomaly_txn_count.png
│   ├── anomaly_total_volume.png
│   ├── anomaly_error_rate.png
│   ├── anomaly_by_year.png
│   └── anomaly_severity.png
└── docs/
    └── case_study.md
```

---

## How to Run

**Prerequisites:**
```bash
pip install pandas numpy matplotlib duckdb
```

**Run:**
```
notebooks/01_anomaly_detection.ipynb
```

Exports three output files to `data/cleaned/` and five charts to `dashboard/`.

---

## Output Files

| File | Description |
|------|-------------|
| `daily_monitoring_table.csv` | Every day with rolling mean, control bands, and anomaly flags |
| `anomaly_alert_report.csv` | Every flagged day with metric, alert type, actual vs expected value, deviation % |
| `anomaly_yearly_summary.csv` | Anomaly counts by year across all three metrics |

---

## Technology Stack

| Tool | Purpose |
|------|---------|
| Python / Pandas | Daily aggregation and rolling window calculations |
| DuckDB | SQL aggregation directly on the master dataset |
| Matplotlib | Time series visualisation with control bands |
| Jupyter Notebook | Complete pipeline and documented findings |
| GitHub | Version control and portfolio |

---

## About Datawell Consultancy

We help fintech, servicing, and healthcare businesses organise their data,
build reliable dashboards, and make better decisions.

datawellconsultants@gmail.com
datawellconsultancy.com

---

*Data used in this project is sourced from public datasets for portfolio demonstration
purposes. All client references are illustrative.*
