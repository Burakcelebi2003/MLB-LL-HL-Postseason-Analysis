CREATE DATABASE MLB_Postseason_Leverage;
USE PostseasonLeverage;

ALTER TABLE dbo.RegularSeasonStats
DROP CONSTRAINT CK_RegularSeason_Season;

ALTER TABLE dbo.PostseasonStats
DROP CONSTRAINT CK_Postseason_Season;

ALTER TABLE dbo.RegularSeasonStats
ADD CONSTRAINT CK_RegularSeason_Season
CHECK (season BETWEEN 2015 AND 2026);

ALTER TABLE dbo.PostseasonStats
ADD CONSTRAINT CK_Postseason_Season
CHECK (season BETWEEN 2015 AND 2026);


SELECT
    p.player_id,
    p.player_name,
    r.season,

    r.overall_pa,
    r.overall_wrc_plus,

    r.ll_pa,
    r.ll_wrc_plus,

    r.hl_pa,
    r.hl_wrc_plus,

    (r.ll_wrc_plus - r.hl_wrc_plus)
        AS ll_hl_difference,

    ps.postseason_pa,
    ps.postseason_wrc_plus

FROM dbo.PostseasonStats ps

INNER JOIN dbo.Players p
    ON ps.player_id = p.player_id

INNER JOIN dbo.RegularSeasonStats r
    ON ps.player_id = r.player_id
    AND ps.season = r.season

WHERE ps.postseason_pa > 0

ORDER BY
    r.season,
    p.player_name;

	-- Oyuncu sayýsý
SELECT COUNT(*) AS oyuncu_sayisi
FROM dbo.Players;

-- Normal sezon kayýt sayýsý
SELECT COUNT(*) AS normal_sezon_kayit
FROM dbo.RegularSeasonStats;

-- Postseason kayýt sayýsý
SELECT COUNT(*) AS postseason_kayit
FROM dbo.PostseasonStats;

-- Sezonlara göre postseason oyuncu sayýsý
SELECT
    season,
    COUNT(*) AS oyuncu_sayisi
FROM dbo.PostseasonStats
GROUP BY season
ORDER BY season;

-- Eksik leverage verileri
SELECT
    SUM(CASE WHEN ll_wrc_plus IS NULL THEN 1 ELSE 0 END) AS eksik_ll,
    SUM(CASE WHEN hl_wrc_plus IS NULL THEN 1 ELSE 0 END) AS eksik_hl
FROM dbo.RegularSeasonStats;
