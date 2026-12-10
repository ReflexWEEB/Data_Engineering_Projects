/*
Question: How does skill demand in India compare with the global data job market?

- Compare skill demand across four data-related roles.
- Calculate the percentage of job postings requesting each skill.
- Rank skills independently for India and the global market.
- Identify the top 10 most demanded skills in India.

Why?
- Identify regional differences in skill requirements.
- Highlight skills with stronger demand in India.
- Use percentages to account for differences in market size.
*/

WITH skill_demand AS (
    SELECT
        job_title_short,
        skills,

        COUNT(DISTINCT job_id) FILTER (
            WHERE job_country = 'India'
        ) AS india_count,

        COUNT(DISTINCT job_id) AS global_count

    FROM job_postings_fact
    JOIN skills_job_dim USING (job_id)
    JOIN skills_dim USING (skill_id)

    WHERE job_title_short IN (
        'Business Analyst', 'Data Analyst',
        'Data Engineer', 'Data Scientist'
    )

    GROUP BY job_title_short, skills
),

total_jobs AS (
    SELECT
        job_title_short,
        COUNT(DISTINCT job_id) FILTER (
            WHERE job_country = 'India'
        ) AS india_total,
        COUNT(DISTINCT job_id) AS global_total

    FROM job_postings_fact
    GROUP BY job_title_short
)

SELECT
    job_title_short AS "Job Role",
    UPPER(skills) AS "Skill",

    PRINTF('%.2f%% (#%d)',
        100.0 * india_count / india_total,
        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY india_count DESC, skills
        )
    ) AS "India",

    PRINTF('%.2f%% (#%d)',
        100.0 * global_count / global_total,
        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY global_count DESC, skills
        )
    ) AS "Global",

    PRINTF('%+.2f',
        100.0 * (india_count / india_total -
                 global_count / global_total)
    ) AS "Gap (pp)"

FROM skill_demand
JOIN total_jobs USING (job_title_short)

QUALIFY ROW_NUMBER() OVER (
    PARTITION BY job_title_short
    ORDER BY india_count DESC, skills
) <= 10

ORDER BY job_title_short, india_count DESC, skills;

/*
India vs. Global Skill Demand Analysis

Business Analyst:
- SQL leads in India (38.46%) and globally (34.24%).
- Python records the largest demand gap in this role at +4.39 percentage points.

Data Analyst:
- SQL dominates both markets (51.55% in India vs. 44.14% globally).
- Python shows significantly higher relative demand in India (36.46% vs. 28.41%, +8.05 pp).

Data Engineer:
- SQL and Python lead both markets.
- PySpark (+9.74 pp) and Spark (+8.18 pp) demonstrate much stronger demand in India.

Data Scientist:
- Python leads in India (70.41%) and globally (62.88%).
- TensorFlow (+7.00 pp) and AWS (+5.92 pp) also show notably higher relative demand in India.

Key Takeaways:
- SQL and Python remain foundational skills across all four roles in both markets.
- PySpark records the largest demand gap across the entire comparison (+9.74 pp).
- Cloud and big-data technologies appear more frequently in Indian job descriptions.
- 38 of the 40 top role-skill combinations show higher relative demand in India than globally.

*Methodology Note: Demand is measured as the percentage of role postings mentioning each skill.
 Gap (pp) equals India % minus Global %. The global benchmark includes India.
*/
