
CREATE VIEW [util].[vwRollingPerMonth]
AS

SELECT
	abr.wYearMth, wRollingHKD = FORMAT(SUM(abr.wRollingHKD) / 10000, '#,##0'), wRollingKeyHKD = FORMAT(SUM(abr.wRollingKeyHKD) / 10000, '#,##0')
FROM
	mAgentBalRollingMth abr
INNER JOIN
	mCompany c ON abr.wCompNo = abr.wCompNo AND c.wLocationGrp = 'mac01'
INNER JOIN 
	dbo.mCage mc ON mc.wCageCodeIn = abr.wCageCodeIn
GROUP BY
	abr.wYearMth