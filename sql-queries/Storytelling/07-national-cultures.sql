-- ═══════════════════════════════════════════════════════════════════════════════
-- STORYTELLING PHASE: BLOCK 4 - NATIONAL CLIMBING CULTURES
-- ═══════════════════════════════════════════════════════════════════════════════

USE Final_Project;
GO

-- QUERY 12: NATIONAL PARTICIPATION & SUCCESS
SELECT TOP 20
    p.citizen,
    COUNT(*) AS TotalMembers,
    SUM(CASE WHEN m.msuccess = 'TRUE' THEN 1 ELSE 0 END) AS Summits
FROM member_participation m
    INNER JOIN member_person p ON m.PersonKey = p.PersonKey
WHERE p.citizen IS NOT NULL
GROUP BY p.citizen
ORDER BY COUNT(*) DESC;
GO

-- QUERY 13: SHERPA ORIGINS
SELECT TOP 20
    p.citizen,
    SUM(CASE WHEN m.sherpa = 'TRUE' THEN 1 ELSE 0 END) AS SherpaMembership
FROM member_participation m
    INNER JOIN member_person p ON m.PersonKey = p.PersonKey
WHERE p.citizen IS NOT NULL
GROUP BY p.citizen
ORDER BY SUM(CASE WHEN m.sherpa = 'TRUE' THEN 1 ELSE 0 END) DESC;
GO

-- QUERY 14: PEAK DIVERSITY BY NATION
SELECT TOP 20
    p.citizen,
    COUNT(DISTINCT e.peakid) AS UniquePeaksCovered
FROM member_participation m
    INNER JOIN member_person p ON m.PersonKey = p.PersonKey
    INNER JOIN exped e ON m.ExpeditionKey = e.ExpeditionKey
WHERE p.citizen IS NOT NULL
GROUP BY p.citizen
ORDER BY COUNT(DISTINCT e.peakid) DESC;
GO

-- QUERY 15: EXPEDITION FREQUENCY BY NATION
SELECT TOP 20
    p.citizen,
    COUNT(DISTINCT m.expid) AS TotalExpeditions
FROM member_participation m
    INNER JOIN member_person p ON m.PersonKey = p.PersonKey
WHERE p.citizen IS NOT NULL
GROUP BY p.citizen
ORDER BY COUNT(DISTINCT m.expid) DESC;
GO