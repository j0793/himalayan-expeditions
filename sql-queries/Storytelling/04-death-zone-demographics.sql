-- ═══════════════════════════════════════════════════════════════════════════════
-- STORYTELLING PHASE: BLOCK 1 - DEATH ZONE DEMOGRAPHICS
-- ═══════════════════════════════════════════════════════════════════════════════

USE Final_Project;
GO

-- QUERY 1: WHICH PEAKS KILL THE MOST?
SELECT TOP 15
    p.pkname AS PeakName,
    p.heightm AS HeightM,
    COUNT(DISTINCT e.expid) AS TotalExpeditions,
    SUM(CAST(es.mdeaths AS INT)) AS TotalDeaths,
    CAST(SUM(CAST(es.mdeaths AS INT)) AS FLOAT) / COUNT(DISTINCT e.expid) AS DeathsPerExpedition,
    CAST(COUNT(DISTINCT CASE WHEN eo.SuccessStatus = 'TRUE' THEN e.expid END) AS FLOAT)
        / COUNT(DISTINCT e.expid) * 100 AS SuccessRatePct
FROM exped e
    INNER JOIN peaks p ON e.peakid = p.peakid
    LEFT JOIN expedition_statistics es ON e.ExpeditionKey = es.ExpeditionKey
    LEFT JOIN expedition_outcomes eo ON e.ExpeditionKey = eo.ExpeditionKey AND eo.OutcomeNumber = 1
GROUP BY p.pkname, p.heightm
HAVING SUM(CAST(es.mdeaths AS INT)) >= 5
ORDER BY SUM(CAST(es.mdeaths AS INT)) DESC;

-- QUERY 2: WHAT KILLS CLIMBERS?
SELECT
    dc.pkname AS PeakName,
    dc.deathtype AS CauseOfDeath,
    dc.CountPerCause AS DeathCount,
    CAST(dc.CountPerCause AS FLOAT) / pt.TotalPerPartition * 100 AS PercentagePct
FROM (
    SELECT
        p.pkname,
        m.deathtype,
        COUNT(*) AS CountPerCause
    FROM member_participation m
        INNER JOIN exped e ON m.ExpeditionKey = e.ExpeditionKey
        INNER JOIN peaks p ON e.peakid = p.peakid
    WHERE m.death = 'TRUE'
        AND p.heightm > 8000
    GROUP BY p.pkname, m.deathtype
) dc
CROSS APPLY (
    SELECT COUNT(*) AS TotalPerPartition
    FROM member_participation m
        INNER JOIN exped e ON m.ExpeditionKey = e.ExpeditionKey
        INNER JOIN peaks p ON e.peakid = p.peakid
    WHERE m.death = 'TRUE'
        AND p.heightm > 8000
        AND p.pkname = dc.pkname
) pt
ORDER BY dc.pkname, dc.CountPerCause DESC;

-- QUERY 3: AGE AND MORTALITY
WITH AgeGroups AS (
    SELECT
        CASE
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) < 25 THEN '< 25 years'
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 25 AND 34 THEN '25-34 years'
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 35 AND 44 THEN '35-44 years'
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 45 AND 54 THEN '45-54 years'
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) >= 55 THEN '55+ years'
            ELSE 'Unknown'
        END AS AgeBracket,
        CASE
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) < 25 THEN 1
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 25 AND 34 THEN 2
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 35 AND 44 THEN 3
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) BETWEEN 45 AND 54 THEN 4
            WHEN (YEAR(GETDATE()) - CAST(p.yob AS INT)) >= 55 THEN 5
            ELSE 6
        END AS SortOrder,
        m.death,
        m.msuccess
    FROM member_participation m
        INNER JOIN member_person p ON m.PersonKey = p.PersonKey
    WHERE p.yob IS NOT NULL
)
SELECT
    AgeBracket,
    COUNT(*) AS TotalClimbers,
    SUM(CASE WHEN death = 'TRUE' THEN 1 ELSE 0 END) AS Deaths,
    CAST(SUM(CASE WHEN death = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / COUNT(*) * 100 AS MortalityRatePct,
    SUM(CASE WHEN msuccess = 'TRUE' THEN 1 ELSE 0 END) AS Summits,
    CAST(SUM(CASE WHEN msuccess = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / COUNT(*) * 100 AS SummitSuccessRatePct
FROM AgeGroups
GROUP BY AgeBracket, SortOrder
ORDER BY SortOrder;

-- QUERY 4: PEAK LETHALITY INDEX
SELECT TOP 20
    p.pkname AS PeakName,
    p.heightm AS HeightM,
    DeathStats.TotalExpeditions AS Expeditions,
    DeathStats.TotalDeaths AS TotalDeaths,
    DeathStats.DeathRate AS DeathRatePerExpedition,
    CASE
        WHEN DeathStats.DeathRate >= 0.5 THEN 'EXTREMELY DANGEROUS'
        WHEN DeathStats.DeathRate >= 0.25 THEN 'VERY DANGEROUS'
        WHEN DeathStats.DeathRate >= 0.10 THEN 'DANGEROUS'
        ELSE 'MODERATE'
    END AS DangerClassification
FROM peaks p
    INNER JOIN (
        SELECT
            e.peakid,
            COUNT(DISTINCT e.expid) AS TotalExpeditions,
            SUM(CAST(es.mdeaths AS INT)) AS TotalDeaths,
            CAST(SUM(CAST(es.mdeaths AS INT)) AS FLOAT) / COUNT(DISTINCT e.expid) AS DeathRate
        FROM exped e
            LEFT JOIN expedition_statistics es ON e.ExpeditionKey = es.ExpeditionKey
        GROUP BY e.peakid
        HAVING COUNT(DISTINCT e.expid) >= 10
    ) DeathStats ON p.peakid = DeathStats.peakid
ORDER BY DeathStats.DeathRate DESC;






