# 🌙 Zippto Night Owl
### Late-Night Delivery: Are Night Orders Making or Losing Money?

An end-to-end Data Analytics project analysing late-night food delivery operations, customer behaviour, unit economics, refunds, and the impact of a Free Delivery experiment.

## 📌 Project Overview

This project investigates whether late-night deliveries (12 AM–4 AM) are profitable for Zippto.

The analysis focuses on identifying demand patterns, understanding delivery performance, measuring contribution margins, evaluating customer retention, and assessing whether Free Delivery incentives improve business performance.

**Business Objective:** Determine whether Zippto should continue, optimize, or limit its late-night delivery operations.

## 🎯 Business Questions

The project addresses 12 key business questions:

1. How many delivered orders were recorded after data cleaning?
2. What is the city-wise Net GMV since launch?
3. What percentage of orders are placed at night?
4. How does Night AOV compare with Day AOV?
5. How does Night on-time delivery performance compare with Day?
6. What is the contribution margin per order for Night vs Day?
7. Which city has the most negative Night contribution per order?
8. What percentage of Night customers are repeat customers?
9. How does the refund rate compare between Night and Day?
10. How many duplicate order rows were removed?
11. How many raw records contained UTC-stamped timestamps?
12. Does Free Delivery increase Night orders per assigned customer?

## 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data cleaning and analysis |
| Pandas | Data manipulation |
| NumPy | Numerical analysis |
| Matplotlib & Seaborn | Exploratory Data Analysis |
| Jupyter Notebook | Analysis environment |
| MySQL | SQL-based business analysis |
| Power BI | Interactive dashboard |
| DAX | Business metrics and KPIs |
| Excel / CSV | Data preparation and exports |

## 📂 Project Workflow

### 1. Data Collection
Worked with the following datasets:

- Orders
- Customers
- Stores
- Riders
- Experiment Assignment
- Rider Hourly Cost
- Store Operating Cost

### 2. Data Cleaning & Preprocessing

Performed data quality checks and preprocessing:

- Identified and removed duplicate order records.
- Removed test orders.
- Standardized city names.
- Converted UTC timestamps into IST.
- Created a consistent `created_at_ist` timestamp.
- Classified orders into Night and Day.
- Validated customer, store, and rider references.
- Checked missing values and invalid financial records.
- Matched refund transactions with original delivered orders.
- Preserved refunds as separate negative transactions.

**Night Definition:** Orders placed between 00:00 and 03:59 IST.

**Launch Date:** 28 September 2026.

### 3. Exploratory Data Analysis (EDA)

Performed EDA using Python, Pandas, Matplotlib, and Seaborn.

Key analysis areas:

- Order distribution by city and time.
- Hour-wise order trends.
- Night vs Day GMV and AOV.
- Delivery time and on-time performance.
- Customer repeat behaviour.
- Refund patterns.
- Rider and store operating costs.
- Contribution margin and profitability.

### 4. SQL Analysis

Used MySQL to develop business-focused queries covering:

- Data quality validation.
- Duplicate and refund audits.
- City-wise GMV.
- Night vs Day performance.
- AOV and delivery performance.
- Customer repeat rate.
- Contribution margin calculations.
- Experiment group comparisons.
- Weekly experiment trends.
- Randomization balance checks.

### 5. Power BI Dashboard

Developed a single-page executive dashboard to monitor:

- Total Orders
- Total GMV
- Average Order Value
- On-Time Delivery %
- Contribution per Order
- Night vs Day order performance
- City-wise Night profitability
- Refund rate comparison
- Free Delivery experiment performance

The dashboard includes interactive filters for city, hour band, experiment group, date range, and store.

## 📊 Key Business Findings

| Metric | Day | Night |
|---|---:|---:|
| AOV | ₹575.30 | ₹475.08 |
| On-Time Delivery | 66.58% | 80.31% |
| Refund Rate | 1.81% | 2.72% |
| Contribution / Order | +₹94.88 | -₹25.62 |

### Additional Insights

- **Night Order Share:** 17.12% of original post-launch orders.
- **Night Repeat Rate:** 85.72%.
- **Night Contribution:** -₹25.62 per order after fixed store costs.
- **Worst Performing City:** Hyderabad, at -₹56.49 contribution per Night order.
- **Best Performing City:** Bengaluru, at -₹5.61 contribution per Night order.

### Free Delivery Experiment

| Metric | Control | Free Delivery |
|---|---:|---:|
| Assigned Users | 20,902 | 21,098 |
| Night Orders | 14,145 | 16,451 |
| Orders per User | 0.6767 | 0.7797 |

**Key Findings:**

- Night order frequency increased by 15.22%.
- Conversion improvement was not statistically significant.
- AOV difference was not statistically significant.
- Contribution per assigned customer decreased by ₹12.73.
- Weekly frequency lift declined from 35.76% in Week 1 to 0.98% in Week 8.

## 💡 Business Recommendations

1. Avoid a blanket Free Delivery rollout because higher order frequency did not translate into higher contribution.
2. Optimize Night operations city by city.
3. Prioritize Hyderabad and Gurugram for cost reduction.
4. Explore targeted incentives for high-repeat Night customers.
5. Monitor refund rates and rider costs.
6. Evaluate store operating costs and demand before expanding Night operations.

## ⚠️ Limitations

- The final night-store cost calculation assumes 57 calendar nights since launch.
- The final reporting date may contain an incomplete night period.
- Experiment results show an imbalance in pre-launch buyer percentage.
- Weekly treatment effects decline over time, suggesting a novelty effect.
- Statistical significance does not automatically establish long-term business profitability.

## 📁 Suggested Repository Structure

```text
Zippto-Night-Owl/
│
├── Dataset/
│   ├── orders.csv
│   ├── customers.csv
│   ├── stores.csv
│   ├── riders.csv
│   └── experiment_assignment.csv
│
├── Notebooks/
│   └── Zippto_Night_Owl_Analysis.ipynb
│
├── SQL/
│   └── Zippto_Night_Owl_Complete_Analysis.sql
│
├── PowerBI/
│   ├── Zippto_Night_Owl_Dashboard.pbix
│   └── Zippto_Night_Owl_Dashboard.pdf
│
├── Reports/
│   ├── Zippto_Final_Project_Report.pdf
│   └── Zippto_CFO_Decision_Memo.pdf
│
└── README.md
```

## 🏁 Conclusion

The analysis reveals that late-night delivery has strong customer retention and better on-time performance, but currently generates negative contribution margins.

The Free Delivery experiment increased Night order frequency but did not demonstrate a corresponding improvement in profitability.

**Final Recommendation:** Optimize Night operations and use targeted customer incentives instead of expanding Free Delivery universally.

---

**Project Category:** Data Analytics | Business Intelligence | Experiment Analysis

**Tools:** Python | SQL | MySQL | Power BI | Pandas | NumPy | Matplotlib | Seaborn

**Author:** Saurabh Kushwaha
