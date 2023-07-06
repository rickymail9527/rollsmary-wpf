SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [util].[vwRollingPerMonth]
AS

SELECT
	abr.wYearMth, wRollingHKD = FORMAT(SUM(abr.wRollingAPlayHKD + abr.wRollingBPlayHKD) / 10000, '#,##0'), wRollingKeyHKD = FORMAT(SUM(abr.wRollingKeyAPlayHKD + abr.wRollingKeyBPlayHKD) / 10000, '#,##0')
FROM
	mAgentBalRollingMonth abr
INNER JOIN
	mCompany c ON abr.wCompNo = abr.wCompNo -- AND c.wLocationGrp = 'mac01'
INNER JOIN 
	dbo.mCage mc ON mc.wCageCodeIn = abr.wCageCodeIn
GROUP BY
	abr.wYearMth





GO
