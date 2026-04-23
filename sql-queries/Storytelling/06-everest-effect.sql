/*
Storytelling part 3: Everest effect
-We can clearly see the commercializing of everest climbing.
-Changed to mass-market venture eventually.
*/

USE Final_Project;
GO

/*
Query 9: Team Size Growth

We can see a clear before and after effect on people who were mountaneers.
The data spans over a century, we can see the growth here, not just a trend.
-Expedition count is very interesting here, goes from a handful to almost 100 every year.
-The vibe shifted from rare achievement to a commercialized thing to do on vacations.
-As crowds grew, individual teams didn't grow though. People wanted to stay close and huddle.

*/

SELECT
    CASE 
        WHEN CAST(e.year AS INT) < 1960 THEN 'Before 1960'
        WHEN CAST(e.year AS INT) BETWEEN 1960 AND 1969 THEN '1960s'
        WHEN CAST(e.year AS INT) BETWEEN 1970 AND 1979 THEN '1970s'
        WHEN CAST(e.year AS INT) BETWEEN 1980 AND 1989 THEN '1980s'
        WHEN CAST(e.year AS INT) BETWEEN 1990 AND 1999 THEN '1990s'
        WHEN CAST(e.year AS INT) BETWEEN 2000 AND 2009 THEN '2000s'
        WHEN CAST(e.year AS INT) >= 2010 THEN '2010s+'
    END AS Era,
    CASE 
        WHEN CAST(e.year AS INT) < 1960 THEN 1
        WHEN CAST(e.year AS INT) BETWEEN 1960 AND 1969 THEN 2
        WHEN CAST(e.year AS INT) BETWEEN 1970 AND 1979 THEN 3
        WHEN CAST(e.year AS INT) BETWEEN 1980 AND 1989 THEN 4
        WHEN CAST(e.year AS INT) BETWEEN 1990 AND 1999 THEN 5
        WHEN CAST(e.year AS INT) BETWEEN 2000 AND 2009 THEN 6
        WHEN CAST(e.year AS INT) >= 2010 THEN 7
    END AS SortOrder,
    COUNT(DISTINCT e.expid) AS Expeditions,
    CAST(AVG(CAST(e.totmembers AS INT)) AS DECIMAL(10,2)) AS AvgTeamSize
FROM exped e
GROUP BY 
    CASE 
        WHEN CAST(e.year AS INT) < 1960 THEN 'Before 1960'
        WHEN CAST(e.year AS INT) BETWEEN 1960 AND 1969 THEN '1960s'
        WHEN CAST(e.year AS INT) BETWEEN 1970 AND 1979 THEN '1970s'
        WHEN CAST(e.year AS INT) BETWEEN 1980 AND 1989 THEN '1980s'
        WHEN CAST(e.year AS INT) BETWEEN 1990 AND 1999 THEN '1990s'
        WHEN CAST(e.year AS INT) BETWEEN 2000 AND 2009 THEN '2000s'
        WHEN CAST(e.year AS INT) >= 2010 THEN '2010s+'
    END,
    CASE 
        WHEN CAST(e.year AS INT) < 1960 THEN 1
        WHEN CAST(e.year AS INT) BETWEEN 1960 AND 1969 THEN 2
        WHEN CAST(e.year AS INT) BETWEEN 1970 AND 1979 THEN 3
        WHEN CAST(e.year AS INT) BETWEEN 1980 AND 1989 THEN 4
        WHEN CAST(e.year AS INT) BETWEEN 1990 AND 1999 THEN 5
        WHEN CAST(e.year AS INT) BETWEEN 2000 AND 2009 THEN 6
        WHEN CAST(e.year AS INT) >= 2010 THEN 7
    END
ORDER BY SortOrder;

/*
Query 10: Most Popular Peaks:

-A small handful of peaks absorb most of the Himalayan climbing activities.
-You can see that this basically became an industry for profit eventually.
-Theres a trend: peaks get famous, fame attracts people who want money, then infrastructure is built around the profiting of climbing.
-People treat these as "trophy climbs" to put on their wall or facebook.
The JOIN here is merging exepition records with geographic data.

*/

SELECT TOP 15
    p.pkname,
    COUNT(DISTINCT e.expid) AS TotalExpeditions
FROM exped e
    INNER JOIN peaks p ON e.peakid = p.peakid
GROUP BY p.pkname
ORDER BY COUNT(DISTINCT e.expid) DESC;

GO

/*
Query 11: Growth over the years
We can see the 4 eras, the pre-1960 silence, the post-summit years, and then the gradual uptick to massive growth.
--
Questions:
- How have Everest expeditions grown year by year since first attempts?
- Can we identify key inflection points in commercialization?
- When did mass tourism on Everest begin?

INSIGHT:
- 1921-1952: 1-2 expeditions per year (elite climbing era)
- 1953-1975: 1-5 expeditions per year (post-1953 summit)
- 1980-1995: Growing expeditions (5-40 per year)
- 2000+: Explosive growth (50-100+ expeditions per year)
*/

SELECT 
    CAST(e.year AS DATE) AS Year,
    COUNT(DISTINCT e.expid) AS Expeditions
FROM exped e
    INNER JOIN peaks p ON e.peakid = p.peakid
WHERE p.pkname = 'Everest'
GROUP BY CAST(e.year AS DATE)
ORDER BY CAST(e.year AS DATE);

GO

/*
These 3 queries show a dramatic transformation narrative: from exclusive  pursuit to mass-market industry, with quantifiable before/after data
*/
