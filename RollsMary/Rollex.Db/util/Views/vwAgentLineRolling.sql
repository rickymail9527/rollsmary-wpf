CREATE VIEW util.vwAgentLineRolling 
AS

SELECT
	a.wAgentCodeIn, abrm.wYearMth, 
    wRollingHKD = SUM(abrm.wRollingHKD),
    wRollingInstantSettledHKD = SUM(abrm.wRollingInstantSettledHKD),
    wRollingBplayHKD = SUM(abrm.wRollingBplayHKD),
    wRollingHKDLine = SUM(abrm.wRollingHKD - abrm.wRollingInstantSettledHKD - abrm.wRollingBplayHKD)
FROM
	mAgent a
INNER JOIN
	mAgentLevel al ON a.wAgentCodeIn = al.wLvlAgentCodeIn
INNER JOIN
	mAgentBalRollingMth abrm ON abrm.wAGentCodeIn = al.wAgentCodeIn
WHERE
	al.wExpireYearMth = ''
AND
	abrm.wYearMth = CONCAT(YEAR(GETDATE()), FORMAT(MONTH(GETDATE()), '00'))
GROUP BY
	a.wAgentCodeIn, abrm.wYearMth