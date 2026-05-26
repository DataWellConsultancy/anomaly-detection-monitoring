# Case Study — Anomaly Detection & Transaction Monitoring

**Prepared by:** Datawell Consultancy
**Sector:** Fintech & Financial Services
**Scope:** Automated Anomaly Detection & Operational Monitoring

---

## 1. The Situation

A fintech company processing millions of transactions annually had no automated
way to know when something was going wrong. Platform issues — gateway failures,
unusual error rate spikes, sudden volume drops — were being discovered hours or
days after the fact. By the time the operations team identified a problem,
significant revenue had already been lost and customer impact had already occurred.

The detection process relied entirely on individuals manually reviewing daily
summary reports. This was slow, inconsistent, and dependent on someone noticing
something unusual in a table of numbers rather than being alerted to it directly.

**The business needed answers to these questions automatically and every day:**

- Did transaction volume behave normally today?
- Did our error rate spike above acceptable levels?
- Was total revenue significantly above or below what we should expect?
- Which days over the past ten years were genuinely anomalous and how severe were they?

---

## 2. Our Approach

We built a rolling average anomaly detection system applied to three daily
transaction metrics. The methodology was chosen for three reasons — it is fully
explainable to non-technical stakeholders, it requires no labelled training data,
and it is self-calibrating so it remains valid as the business grows.

**Methodology: 7-Day Rolling Average with 2 Standard Deviation Control Bands**

For each daily metric we calculate a 7-day rolling mean centred on each date.
We then calculate the rolling standard deviation and set upper and lower control
bands at 2 standard deviations above and below the mean. Any day where the actual
value falls outside these bands is flagged as anomalous and classified as a
SPIKE or a DROP. The alert report ranks every flagged day by deviation percentage
so the operations team can triage by severity.

| Metric | Upper Band Trigger | Lower Band Trigger |
|--------|-------------------|-------------------|
| Transaction Count | More than 2 std dev above rolling mean | More than 2 std dev below rolling mean |
| Total Volume (USD) | More than 2 std dev above rolling mean | More than 2 std dev below rolling mean |
| Error Rate % | More than 2 std dev above rolling mean | More than 2 std dev below rolling mean |

---

## 3. At a Glance

| Metric | Result |
|--------|--------|
| Date Range Monitored | 2010 to 2019 — 10 years of daily data |
| Total Anomalous Days | 86 alerts across 83 unique dates |
| Spike Alerts | 51 |
| Drop Alerts | 35 |
| Most Severe Event | -99.6% deviation — leap day 2012 complete outage |
| Worst Error Spike | +128.6% deviation above rolling mean — 2019-08-05 |
| Most Affected Year | 2012 and 2019 — highest anomaly counts across metrics |

---

## 4. Findings & Recommendations

---

### Finding 01 — Two Dates Show Near-Total Platform Outages Caused by a Leap Day Bug

The transaction count chart reveals two catastrophic DROP events — February 29,
2012 and February 29, 2016 — where daily transaction count fell to approximately
1 and 3 transactions respectively against an expected rolling baseline of 299 and
329 transactions. These represent deviations of -99.6% and -99.1% from the
rolling mean — the two most severe events in the entire ten-year monitoring period.
These are not statistical anomalies. These are complete platform outages on
specific dates. Both dates are leap day February 29 occurrences.

**Recommendation:** The coincidence of both outages occurring on leap day February
29 — the only such dates in the ten-year dataset — strongly indicates a date
handling bug in the platform's transaction processing system that fails to correctly
parse or route transactions on this date. This is a critical production defect that
will recur on February 29, 2020 and every four years thereafter if unresolved.
Engineering should investigate and patch the leap day date handling logic as an
urgent priority. A fix applied now costs hours. A fix applied after the next leap
day outage costs another full day of near-zero transaction processing.

---

### Finding 02 — Error Rate Spikes Are the Most Frequent and Severe Anomaly Type

Across all three monitored metrics, the error rate metric generates the most severe
and most frequent spike alerts. Twenty-four of twenty-eight error rate anomalies are
spikes. The top fifteen most severe deviations in the entire alert report are
dominated by error rate spikes. The three worst are 128.6% above the rolling mean
on 2019-08-05, 125.9% on 2013-08-28, and 121.9% on 2012-05-14. Error rate
anomalies cluster noticeably in 2012, 2013, and 2019 — each of these years
records three to five anomalous error rate days compared to one to two in other years.

**Recommendation:** Error rate is the most sensitive and reliable early warning
indicator on this platform. A monitoring threshold of 3% daily error rate should
trigger an immediate operational alert — this sits above the normal band of
approximately 1.4% to 2.2% but below the spike territory of 3% to 4% where
most flagged days cluster. The concentration of severe spikes in 2012 and 2019
suggests these years contained infrastructure changes, third-party gateway
incidents, or platform migrations. Historical incident logs from those periods
should be reviewed to correlate detected spikes with known events — this will
validate the detection system and potentially uncover previously undocumented
incidents.

---

### Finding 03 — Spike and Drop Patterns Differ by Metric and Tell Different Operational Stories

The alert breakdown reveals a clear asymmetry between metrics. Transaction count
anomalies are predominantly drops — 21 drops versus 6 spikes — suggesting the
platform occasionally experiences availability issues that suppress volume rather
than genuine demand spikes. Error rate anomalies are overwhelmingly spikes —
24 spikes versus 4 drops — suggesting error problems almost always manifest as
sudden surges rather than unusually clean periods. Total volume anomalies are
split toward spikes at 21 versus 10 drops — suggesting occasional high-value
transaction days rather than systematic revenue compression.

**Recommendation:** Response protocols should be metric-specific. A transaction
count DROP should trigger an immediate infrastructure and platform availability
check. An error rate SPIKE should trigger a gateway and payment processor
investigation. A volume SPIKE should be cross-checked against marketing, promotional
activity, or large merchant transactions before escalating to an incident. Treating
all three alert types with the same generic response wastes engineering capacity
and delays appropriate action.

---

### Finding 04 — A Small Cluster of High-Severity Alerts Requires a Separate Response Protocol

The deviation distribution shows the majority of alerts — approximately 60 of 86 —
cluster between 5% and 30% deviation from the rolling mean. These represent
statistical edge cases at the boundaries of normal variation. However a distinct
and separate cluster of approximately 15 to 20 alerts exists at 80% to 130%
deviation. These are not borderline cases. These are genuinely extreme events —
the leap day outages at -99% deviation and the worst error rate spikes between
100% and 129% deviation — that warrant an entirely different level of response
urgency and escalation.

**Recommendation:** Implement a two-tier alert protocol based on deviation
percentage. Tier 1 alerts — deviations below 30% — are logged automatically
and reviewed in the daily operations morning summary. No immediate action is
required but they are noted for pattern tracking. Tier 2 alerts — deviations
above 80% — trigger immediate escalation to the engineering and operations lead
regardless of time of day or day of week. This separation ensures the team
maintains full urgency for genuinely critical events without being desensitised
by a high volume of low-severity notifications.

---

## 5. Deliverables

| Deliverable | Format |
|-------------|--------|
| Anomaly Detection Notebook | `notebooks/01_anomaly_detection.ipynb` |
| SQL Detection Logic | `sql/anomaly_detection.sql` |
| Daily Monitoring Table | `data/cleaned/daily_monitoring_table.csv` |
| Alert Report with Severity Ranking | `data/cleaned/anomaly_alert_report.csv` |
| Yearly Anomaly Summary | `data/cleaned/anomaly_yearly_summary.csv` |
| Time Series Charts (x3) | `dashboard/anomaly_txn_count.png`, `anomaly_total_volume.png`, `anomaly_error_rate.png` |
| Yearly Distribution Chart | `dashboard/anomaly_by_year.png` |
| Severity Analysis Chart | `dashboard/anomaly_severity.png` |

---

## 6. Technology Stack

| Tool | Purpose |
|------|---------|
| Python / Pandas | Daily aggregation and rolling window calculations |
| DuckDB | SQL aggregation directly on the master dataset |
| Matplotlib | Time series visualisation with control band shading |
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
