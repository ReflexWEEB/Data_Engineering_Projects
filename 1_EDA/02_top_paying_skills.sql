/*
Question: What are the top 10 highest-paying skills across four data roles worldwide?

- Rank skills by median annual salary and demand count.
- Include all countries and work arrangements with disclosed annual salaries.
- Exclude common productivity tools and skills with fewer than 50 postings.

Why?
- Identify technical skills associated with higher salaries.
- Reduce the influence of salary outliers and low-demand skills.
*/

WITH ranked_skills AS (
    SELECT
        job_title_short,
        UPPER(skills) || PRINTF(' ($%,.0f | %d)',
            MEDIAN(salary_year_avg), COUNT(DISTINCT job_id)) AS skill_info,

        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY MEDIAN(salary_year_avg) DESC,
                     COUNT(DISTINCT job_id) DESC, skills
        ) AS skill_rank

    FROM job_postings_fact
    JOIN skills_job_dim USING (job_id)
    JOIN skills_dim USING (skill_id)

    WHERE job_title_short IN (
        'Business Analyst', 'Data Analyst',
        'Data Engineer', 'Data Scientist'
    )
    AND salary_year_avg IS NOT NULL
    AND skills NOT IN (
        'zoom', 'slack', 'word', 'sheets', 'atlassian',
        'jira', 'powerpoint', 'outlook', 'teams', 'confluence'
    )

    GROUP BY job_title_short, skills
    HAVING COUNT(DISTINCT job_id) >= 50
)

SELECT
    skill_rank,
    COALESCE(COLUMNS(* EXCLUDE (skill_rank)), '-')
FROM (
    PIVOT ranked_skills
    ON job_title_short
    USING FIRST(skill_info)
    GROUP BY skill_rank
)
ORDER BY skill_rank
LIMIT 10;



/*
Highest-Paying Skills Across Data Roles (Salary-Disclosed Postings)

Business Analyst:
- Databricks, Phoenix*, and T-SQL share the highest median salary ($148,000),
  followed by AWS ($137,300) and Azure ($135,000).

Data Analyst:
- GDPR* leads at $110,588, followed by Snowflake ($106,100) and Looker ($105,000).

Data Engineer:
- Mongo leads overall at $201,000, followed by Rust ($169,688).
- Kafka demonstrates strong demand with 1,991 postings at a $147,500 median salary.

Data Scientist:
- Hugging Face leads at $173,500, followed by Airflow ($148,000).
- PyTorch combines high volume (1,226 postings) with strong pay ($142,000).

Key Takeaways:
- Data Engineering and Data Science command the highest top-end compensation.
- High-demand tools like Kafka and PyTorch offer the strongest balance of pay and job volume.
- Higher median salaries often reflect specialized or niche roles rather than broad market demand.

*Methodology Note: Salary figures reflect USD-disclosed listings (predominantly U.S.-based).
 Raw keyword extraction includes non-tool terms such as regulatory knowledge (GDPR)
 and potential location false positives (Phoenix).
*/
