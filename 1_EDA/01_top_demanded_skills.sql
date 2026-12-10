/*
Question: What are the top 10 most demanded skills across four data-related roles worldwide?

- Analyze Business Analyst, Data Analyst, Data Engineer and Data Scientist roles.
- Include all countries and work arrangements.
- Rank skills based on distinct job postings.

Why?
- Identify the most sought-after skills in the global data job market.
- Highlight common and role-specific skills to guide career development.
*/

WITH ranked_skills AS (
    SELECT
        job_title_short,
        UPPER(skills) || ' (' ||
        FORMAT('{:,}', COUNT(DISTINCT job_id)) || ')' AS skill,

        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY COUNT(DISTINCT job_id) DESC, skills
        ) AS skill_rank

    FROM job_postings_fact
    JOIN skills_job_dim USING (job_id)
    JOIN skills_dim USING (skill_id)

    WHERE job_title_short IN (
        'Business Analyst',
        'Data Analyst',
        'Data Engineer',
        'Data Scientist'
    )

    GROUP BY job_title_short, skills
)

PIVOT ranked_skills
ON job_title_short
USING FIRST(skill)
GROUP BY skill_rank
ORDER BY skill_rank
LIMIT 10;



/*
Most Demanded Skills Across Global Data Roles

Business Analyst:
SQL (34,641) and Excel (32,470) lead demand, followed by Power BI
and Tableau, highlighting the importance of business intelligence.

Data Analyst:
SQL dominates with 180,369 postings, followed by Excel (131,822)
and Python (116,082), emphasizing analytical and programming skills.

Data Engineer:
SQL (233,132) and Python (224,102) lead demand, followed by AWS,
Azure and Spark, reflecting the importance of cloud and big data technologies.

Data Scientist:
Python leads with 208,130 postings, followed by SQL (144,332)
and R (102,961), highlighting the importance of statistical programming.

Key Takeaways:
- SQL ranks first in three out of four roles.
- SQL and Python rank among the top five skills across all roles.
- Excel and visualization tools remain essential for analyst roles.
- Cloud computing and big data technologies drive Data Engineering demand.
- Python and R are prominent in Data Science.
- Azure appears in the top 10 across all four roles.
*/