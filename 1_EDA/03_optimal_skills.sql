/*
Question: Which skills offer the best balance between demand and salary
across four data-related roles worldwide?

- Rank skills using median annual salary and logarithmic demand.
- Include all countries and work arrangements with disclosed salaries.
- Apply minimum demand thresholds to improve reliability.

Why?
- Identify skills that combine strong market demand with competitive salaries.
- Use natural logarithms to reduce the influence of extremely high demand.
- Support informed career and skill development decisions.
*/

WITH optimal_skills AS (
    SELECT
        job_title_short,
        skills,
        MEDIAN(salary_year_avg) AS salary,
        COUNT(DISTINCT job_id) AS demand,

        ROW_NUMBER() OVER (
            PARTITION BY job_title_short
            ORDER BY LN(demand) * salary DESC, demand DESC, skills
        ) AS skill_rank

    FROM job_postings_fact
    JOIN skills_job_dim USING (job_id)
    JOIN skills_dim USING (skill_id)

    WHERE job_title_short IN (
        'Business Analyst', 'Data Analyst',
        'Data Engineer', 'Data Scientist'
    )
    AND salary_year_avg IS NOT NULL

    GROUP BY job_title_short, skills
    HAVING COUNT(DISTINCT job_id) >= CASE
        WHEN job_title_short = 'Business Analyst' THEN 40
        WHEN job_title_short = 'Data Analyst' THEN 75
        ELSE 100
    END
)

SELECT
    skill_rank,
    COALESCE(COLUMNS(* EXCLUDE (skill_rank)), '-')
FROM (
    PIVOT optimal_skills
    ON job_title_short
    USING FIRST(UPPER(skills) || PRINTF(' ($%,.0f | %d)', salary, demand))
    GROUP BY skill_rank
)
ORDER BY skill_rank
LIMIT 10;

/*
Optimal Skills Across Data Roles (Demand & Salary Balance)

Business Analyst:
- SQL ranks first with a median salary of $97,500 (1,034 postings),
  followed by Python ($103,000 | 603) and Azure ($135,000 | 130).

Data Analyst:
- SQL leads with 6,918 postings and a median salary of $95,000,
  followed by Python ($98,650 | 4,475) and Tableau ($95,000 | 3,854).

Data Engineer:
- Python ranks first with a median salary of $133,000 (7,004 postings).
- Spark ($140,000), AWS ($135,000), and Kafka ($147,500) offer a strong balance of pay and demand.

Data Scientist:
- Python leads with 9,081 postings and a median salary of $130,000,
  followed by SQL ($130,000 | 6,831) and R ($126,558 | 5,197).

Key Takeaways:
- Python ranks among the top two skills across all four roles.
- SQL leads both analyst roles and ranks within the top five across every role.
- AWS appears in the top 10 across all four career paths.
- Spark and Kafka deliver standout value in Data Engineering.
- SQL and Python provide the most consistent balance of high demand and strong pay.

*Methodology Note: Salary figures reflect USD-disclosed postings (predominantly U.S.-based).
 Raw keyword extraction includes potential location false positives such as "Phoenix"
 in the Business Analyst column.
*/
