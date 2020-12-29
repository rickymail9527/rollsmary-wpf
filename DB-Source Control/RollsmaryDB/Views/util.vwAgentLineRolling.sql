SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [util].[vwAgentLineRolling] 
AS

SELECT
	a.wAgentCodeIn, abrm.wYearMth, 
    wRollingHKD = SUM(abrm.wRollingAPlayHKD + abrm.wRollingBPlayHKD),
    wRollingInstantSettledHKD = SUM(abrm.wRollingInstantSettledAPlayHKD + abrm.wRollingInstantSettledBPlayHKD),
    wRollingBplayHKD = SUM(abrm.wRollingBplayHKD),
    wRollingHKDLine = SUM(abrm.wRollingAPlayHKD - abrm.wRollingInstantSettledAPlayHKD - abrm.wRollingInstantSettledBPlayHKD)
FROM
	mAgent a
INNER JOIN
	mAgentLevel al ON a.wAgentCodeIn = al.wLvlAgentCodeIn
INNER JOIN
	mAgentBalRollingMonth abrm ON abrm.wAGentCodeIn = al.wAgentCodeIn
WHERE
	al.wExpireYearMth = ''
AND
	abrm.wYearMth = CONCAT(YEAR(GETDATE()), FORMAT(MONTH(GETDATE()), '00'))
GROUP BY
	a.wAgentCodeIn, abrm.wYearMth




GO
