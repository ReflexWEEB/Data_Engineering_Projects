# 🔍 Exploratory Data Analysis with SQL: Global Data Job Market

![DuckDB job postings warehouse and the three global SQL analyses for demand, salary and the combined ranking](../Resources/1_1_Project1_EDA.png)

I used DuckDB to analyze which skills employers request, how advertised salaries vary by skill, and where demand in India differs from the global market. The project covers **Business Analyst, Data Analyst, Data Engineer and Data Scientist** postings across all work arrangements.

The diagram shows the three worldwide analyses. A fourth query extends the project by comparing India with the global benchmark.

---

## 🧾 Executive Summary for Hiring Managers

- ✅**Project scope** · Four SQL queries rank the top 10 skills per role by demand, pay and a combination of both, then compare skill demand across markets.
- ✅**Data modeling** · I joined job postings to a skills catalog through a bridge table and counted distinct job IDs to avoid counting a posting twice for the same skill.
- ✅**Analytics** · I used window functions to rank skills within each role and calculated posting shares to compare markets of different sizes.
- ✅**Key finding** · PySpark appeared in **18.76%** of Data Engineer postings in India and **9.02%** worldwide. This **9.74 percentage point** gap was the largest among the 40 comparisons.

### Quick review

| SQL query | Question answered |
|---|---|
| [01_top_demanded_skills.sql](./sql/01_top_demanded_skills.sql) | Which skills appear most often in each role? |
| [02_top_paying_skills.sql](./sql/02_top_paying_skills.sql) | Which skills appear in postings with the highest median annual pay? |
| [03_optimal_skills.sql](./sql/03_optimal_skills.sql) | How does the ranking change when demand and salary both count? |
| [04_india_vs_global.sql](./sql/04_india_vs_global.sql) | Which skills appear more frequently in India than worldwide? |

---

## 🧩 Problem & Context

Job market analysts need to answer questions like:

- 🎯 **Most in-demand:** *Which skills are most in-demand for data related roles?*  
- 💰 **Highest paid:** *Which skills command the highest salaries?*  
- ⚖️ **Best trade-off:** *What is the optimal skill set balancing demand and compensation?*
- 🌎 **India VS Global:** *Which skills appear more frequently in India's data job market than worldwide?*

This project analyzes a **data warehouse** built using a star schema design. The warehouse structure consists of:

### Data warehouse

![Data warehouse schema showing the job postings fact table, company and skills dimensions, and job-to-skill bridge](../Resources/1_2_Data_Warehouse.png)

| Table | Type | Role in the warehouse |
|---|---|---|
| `job_postings_fact` | Fact | Stores the job ID, role, country, annual salary and other posting details. |
| `skills_job_dim` | Bridge | Links each job to one or more skills using `job_id` and `skill_id`. |
| `skills_dim` | Dimension | Maps skill IDs to names and categories. |
| `company_dim` | Dimension | Stores employer details. The four queries do not require this table. |

One posting can list several skills. For the regional comparison, I calculated total postings directly from the fact table before joining those totals to skill counts. This keeps jobs without recorded skills in the denominator and prevents jobs with long skill lists from inflating it.

---

## 🧰 Tech Stack

| Tool | Purpose |
|---|---|
| DuckDB and SQL | Join warehouse tables, calculate metrics and rank skills |
| Python, Matplotlib and Seaborn | Visualize the four query results |
| VS Code and DuckDB CLI | Edit and run SQL scripts |
| Git and GitHub | Organize the scripts, charts and documentation |

---

## 📂 Repository Structure

```text
.
├── 1_EDA/
│   ├── 01_top_demanded_skills.sql
│   ├── 02_top_paying_skills.sql
│   ├── 03_optimal_skills.sql
│   ├── 04_india_vs_global.sql
│   └── README.md
└── Resources/
    ├── 1_1_Project1_EDA.png
    ├── 1_2_Data_Warehouse.png
    ├── india_vs_global.png
    ├── optimal_skills.png
    ├── top_demanded_skills.png
    └── top_paying_skills.png
```

---

## 🏗️ Analysis Overview

### 1. [Most in-demand skills](./sql/01_top_demanded_skills.sql)

The first query counts distinct postings for each skill and ranks them within each role. It includes postings with and without salary data.

![Top ten skills by worldwide posting count for each of the four roles](../Resources/top_demanded_skills.png)

**SQL ranked first in three roles.** Data Engineer postings mentioned SQL 233,132 times and Python 224,102 times. Excel ranked second for both analyst roles, while Python led Data Science with 208,130 postings.

### 2. [Highest-paying skills](./sql/02_top_paying_skills.sql)

The second query ranks skills by median annual salary in USD. Each skill needs at least 50 distinct salary-disclosing postings for that role. The query excludes ten common workplace tools, including Word, Slack and PowerPoint.

![Highest median annual salaries by role, with the number of postings behind each median](../Resources/top_paying_skills.png)

**Sample size changes how I interpret the ranking.** Data Engineer postings mentioning Mongo had a median salary of $201,000 across 243 postings. Kafka had a lower median of $147,500 but appeared in 1,991 postings, more than eight times as many.

### 3. [Skills balancing demand and salary](./sql/03_optimal_skills.sql)

The third query ranks each skill using the following formula.

```sql
LN(demand) * salary
```

Here, `demand` counts distinct postings with annual pay, and `salary` is their median annual salary. The natural logarithm gives each additional posting less weight as demand grows. The minimum sample is 40 postings for Business Analysts, 75 for Data Analysts and 100 each for Data Engineers and Data Scientists.

![Combined pay and demand rankings showing SQL first for both analyst roles and Python first for engineering and science](../Resources/optimal_skills.png)

**Python ranked first for Data Engineers** with a $133,000 median across 7,004 postings. Spark came second, followed by AWS and Kafka. SQL led both analyst roles.

### 4. [India vs. global skill demand](./sql/04_india_vs_global.sql)

The fourth query ranks skills independently in each market, then selects India’s top ten for each role. It measures the share of all postings for that role mentioning each skill. The global benchmark includes India.

![India and global posting shares for each role, with differences in percentage points](../Resources/india_vs_global.png)

**PySpark ranked 10th in India and 19th worldwide** for Data Engineers. Spark ranked fifth in both markets, yet appeared in 35.45% of Indian postings and 27.27% worldwide. That 8.18 percentage point difference would be easy to miss by comparing ranks alone.

### Key Insights

- 🧠**Core skills** · SQL and Python ranked among the five most requested skills in every role.
- ☁️**Cloud platforms** · AWS and Azure ranked third and fourth for Data Engineers in both markets.
- 🌎**Regional priorities** · For a Data Engineer targeting India, the results support learning Spark and PySpark alongside SQL and Python.

---

## 💻 SQL Skills Demonstrated

### Query Design & Optimization

- **Multi-table joins** · Connect postings and skills through the many-to-many bridge using `JOIN ... USING`.
- **Common table expressions** · Calculate skill counts and role totals separately to preserve the correct denominator.
- **Window functions** · Use `ROW_NUMBER()` with `PARTITION BY` to rank skills by role and `QUALIFY` to select India’s top ten after both markets have been ranked.

### Data Analysis Techniques

- **Aggregation** · Use `COUNT(DISTINCT job_id)`, `MEDIAN()` and `FILTER` to calculate demand, salary and regional shares.
- **Sample selection** · Apply `IS NOT NULL` and `HAVING` to set minimum sample sizes for salary comparisons.
- **Reporting** · Use `PIVOT` for side-by-side results and `COALESCE` to display a dash for missing ranks.

### Interpreting the results

Only **7,004 of 224,102** Data Engineer postings mentioning Python included annual pay, about **3.1%**. Geography and seniority can affect these medians, so they cannot isolate the salary impact of a single skill. The data also includes ambiguous labels such as Phoenix, which may refer to a location.
