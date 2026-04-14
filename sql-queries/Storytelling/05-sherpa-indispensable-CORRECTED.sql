-- ═══════════════════════════════════════════════════════════════════════════════
-- STORYTELLING PHASE: BLOCK 2 - THE SHERPA INDISPENSABLE
-- ═══════════════════════════════════════════════════════════════════════════════

USE Final_Project;
GO

-- QUERY 5: SHERPA/GUIDE PARTICIPATION
SELECT
    CASE
        WHEN m.sherpa = 'TRUE' THEN 'Sherpa'
        WHEN m.tibetan = 'TRUE' THEN 'Tibetan'
        WHEN m.hired = 'TRUE' THEN 'Hired Guide'
        ELSE 'Paying Climber'
    END AS ParticipantType,
    COUNT(*) AS TotalParticipants,
    SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END) AS SuccessCount,
    SUM(CASE WHEN m.death = 'TRUE' THEN 1 ELSE 0 END) AS DeathCount,
    CAST(SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / COUNT(*) * 100 AS SummitRatePercent,
    CAST(SUM(CASE WHEN m.death = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / COUNT(*) * 100 AS MortalityRatePercent,
    CAST(COUNT(*) AS FLOAT)
        / SUM(COUNT(*)) OVER () * 100 AS ShareOfAllClimbersPercent,
    CAST(SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / SUM(SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END)) OVER () * 100 AS ShareOfSummitsPercent
FROM member_participation m
GROUP BY
    CASE
        WHEN m.sherpa = 'TRUE' THEN 'Sherpa'
        WHEN m.tibetan = 'TRUE' THEN 'Tibetan'
        WHEN m.hired = 'TRUE' THEN 'Hired Guide'
        ELSE 'Paying Climber'
    END
ORDER BY COUNT(*) DESC;

-- QUERY 6: MORTALITY DISPARITY
SELECT TOP 20
    p.pkname AS PeakName,
    SUM(CASE WHEN (m.sherpa = 'TRUE' OR m.tibetan = 'TRUE' OR m.hired = 'TRUE') THEN 1 ELSE 0 END) AS GuidesSherpasCount,
    SUM(CASE WHEN (m.sherpa = 'TRUE' OR m.tibetan = 'TRUE' OR m.hired = 'TRUE') AND m.death = 'TRUE' THEN 1 ELSE 0 END) AS GuideDeaths,
    CAST(SUM(CASE WHEN (m.sherpa = 'TRUE' OR m.tibetan = 'TRUE' OR m.hired = 'TRUE') AND m.death = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / NULLIF(SUM(CASE WHEN (m.sherpa = 'TRUE' OR m.tibetan = 'TRUE' OR m.hired = 'TRUE') THEN 1 ELSE 0 END), 0) * 100 AS GuideMortalityPercent,
    SUM(CASE WHEN (m.sherpa != 'TRUE' OR m.sherpa IS NULL) AND (m.tibetan != 'TRUE' OR m.tibetan IS NULL) AND (m.hired != 'TRUE' OR m.hired IS NULL) THEN 1 ELSE 0 END) AS PayingClimbersCount,
    SUM(CASE WHEN (m.sherpa != 'TRUE' OR m.sherpa IS NULL) AND (m.tibetan != 'TRUE' OR m.tibetan IS NULL) AND (m.hired != 'TRUE' OR m.hired IS NULL) AND m.death = 'TRUE' THEN 1 ELSE 0 END) AS PayingClimberDeaths,
    CAST(SUM(CASE WHEN (m.sherpa != 'TRUE' OR m.sherpa IS NULL) AND (m.tibetan != 'TRUE' OR m.tibetan IS NULL) AND (m.hired != 'TRUE' OR m.hired IS NULL) AND m.death = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / NULLIF(SUM(CASE WHEN (m.sherpa != 'TRUE' OR m.sherpa IS NULL) AND (m.tibetan != 'TRUE' OR m.tibetan IS NULL) AND (m.hired != 'TRUE' OR m.hired IS NULL) THEN 1 ELSE 0 END), 0) * 100 AS ClimberMortalityPercent
FROM member_participation m
    INNER JOIN exped e ON m.ExpeditionKey = e.ExpeditionKey
    INNER JOIN peaks p ON e.peakid = p.peakid
GROUP BY p.pkname
HAVING SUM(CASE WHEN (m.sherpa = 'TRUE' OR m.tibetan = 'TRUE' OR m.hired = 'TRUE') THEN 1 ELSE 0 END) >= 20
    AND SUM(CASE WHEN (m.sherpa != 'TRUE' OR m.sherpa IS NULL) AND (m.tibetan != 'TRUE' OR m.tibetan IS NULL) AND (m.hired != 'TRUE' OR m.hired IS NULL) THEN 1 ELSE 0 END) >= 20
ORDER BY GuideMortalityPercent DESC;

-- QUERY 7: GUIDE INTENSITY & SUCCESS
SELECT
    p.pkname AS PeakName,
    CASE
        WHEN CAST(es.tothired AS INT) = 0 THEN 'No Hired Staff'
        WHEN CAST(es.tothired AS INT) BETWEEN 1 AND 10 THEN '1-10 Hired'
        WHEN CAST(es.tothired AS INT) BETWEEN 11 AND 50 THEN '11-50 Hired'
        WHEN CAST(es.tothired AS INT) > 50 THEN '50+ Hired'
    END AS HiredStaffLevel,
    COUNT(DISTINCT e.expid) AS ExpeditionCount,
    SUM(CASE WHEN eo.SuccessStatus = 'TRUE' THEN 1 ELSE 0 END) AS SuccessfulExpeditions,
    CAST(SUM(CASE WHEN eo.SuccessStatus = 'TRUE' THEN 1 ELSE 0 END) AS FLOAT)
        / COUNT(DISTINCT e.expid) * 100 AS SuccessRatePercent,
    AVG(CAST(es.smtmembers AS FLOAT)) AS AvgSummitMembers,
    AVG(CAST(es.mdeaths AS FLOAT)) AS AvgDeathsPerExpedition,
    AVG(CAST(es.tothired AS FLOAT)) AS AvgHiredStaff
FROM exped e
    INNER JOIN peaks p ON e.peakid = p.peakid
    LEFT JOIN expedition_statistics es ON e.ExpeditionKey = es.ExpeditionKey
    LEFT JOIN expedition_outcomes eo ON e.ExpeditionKey = eo.ExpeditionKey AND eo.OutcomeNumber = 1
GROUP BY
    p.pkname,
    CASE
        WHEN CAST(es.tothired AS INT) = 0 THEN 'No Hired Staff'
        WHEN CAST(es.tothired AS INT) BETWEEN 1 AND 10 THEN '1-10 Hired'
        WHEN CAST(es.tothired AS INT) BETWEEN 11 AND 50 THEN '11-50 Hired'
        WHEN CAST(es.tothired AS INT) > 50 THEN '50+ Hired'
    END
HAVING COUNT(DISTINCT e.expid) >= 5
ORDER BY p.pkname;

-- QUERY 8: SHERPA CITIZENSHIP
WITH SherpaOrigins AS (
    SELECT
        p.citizen AS CountryOfOrigin,
        CASE
            WHEN m.sherpa = 'TRUE' THEN 'Sherpa'
            WHEN m.tibetan = 'TRUE' THEN 'Tibetan'
            WHEN m.hired = 'TRUE' THEN 'Hired Guide'
            ELSE 'Paying Climber'
        END AS ParticipantType,
        COUNT(*) AS TotalCount,
        SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END) AS SummitCount,
        SUM(CASE WHEN m.death = 'TRUE' THEN 1 ELSE 0 END) AS DeathCount
    FROM member_participation m
        INNER JOIN member_person p ON m.PersonKey = p.PersonKey
    WHERE p.citizen IS NOT NULL
    GROUP BY
        p.citizen,
        CASE
            WHEN m.sherpa = 'TRUE' THEN 'Sherpa'
            WHEN m.tibetan = 'TRUE' THEN 'Tibetan'
            WHEN m.hired = 'TRUE' THEN 'Hired Guide'
            ELSE 'Paying Climber'
        END
)
SELECT TOP 30
    CountryOfOrigin,
    ParticipantType,
    TotalCount,
    SummitCount,
    DeathCount,
    CAST(SummitCount AS FLOAT) / TotalCount * 100 AS SummitRatePercent,
    CAST(DeathCount AS FLOAT) / TotalCount * 100 AS MortalityRatePercent
FROM SherpaOrigins
ORDER BY TotalCount DESC, ParticipantType;