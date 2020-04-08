SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetRollingDaily]
(
	@pDate AS				DATETIME,
	@pExcludeAgentUpLv AS 	NVARCHAR(500),
    @pLineGrp nvarchar(10) = ''
		--exec spqGetRollingDaily '2013-02-11', '', ''
		--exec spqGetRollingDaily '2012-02-12', '', ''
)
AS
BEGIN
SET NOCOUNT ON

SELECT @pDate = DATEADD(dd, 0, DATEDIFF(dd, 0, @pDate))
--SELECT * FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate


SELECT
	TOP 10000
	'Y' AS wIsSelected,
    a.wAgentCodeIn, a.wAgentCode, a.wCName, a.wTelSMS_Roll, a.wCreateDate, a.wAgentCode_Display,
    SUM(rtd.wRolling) AS wMthlyTotal,
	SUM(CASE WHEN rtd.wDate = @pDate THEN rtd.wRolling ELSE 0 END) AS wDailyTotal,
    SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 10 THEN rtd.wRolling ELSE 0 END) AS wComp10Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 40 THEN rtd.wRolling ELSE 0 END) AS wComp40Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 50 THEN rtd.wRolling ELSE 0 END) AS wComp50Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 60 THEN rtd.wRolling ELSE 0 END) AS wComp60Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 70 THEN rtd.wRolling ELSE 0 END) AS wComp70Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 18 THEN rtd.wRolling ELSE 0 END) AS wComp18Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 90 THEN rtd.wRolling ELSE 0 END) AS wComp90Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 15 THEN rtd.wRolling ELSE 0 END) AS wComp15Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 16 THEN rtd.wRolling ELSE 0 END) AS wComp16Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 19 THEN rtd.wRolling ELSE 0 END) AS wComp19Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 21 THEN rtd.wRolling ELSE 0 END) AS wComp21Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 23 THEN rtd.wRolling ELSE 0 END) AS wComp23Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 22 THEN rtd.wRolling ELSE 0 END) AS wComp22Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 25 THEN rtd.wRolling ELSE 0 END) AS wComp25Rolling,
    SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 26 THEN rtd.wRolling ELSE 0 END) AS wComp26Rolling,
    SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 27 THEN rtd.wRolling ELSE 0 END) AS wComp27Rolling,
    SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 28 THEN rtd.wRolling ELSE 0 END) AS wComp28Rolling,
	SUM(CASE WHEN rtd.wDate = @pDate AND rtd.wCompNo = 80 THEN rtd.wRolling ELSE 0 END) AS wComp80Rolling
FROM
	eRollTran rt WITH (NOLOCK)
INNER JOIN
	eRollTranDtl rtd WITH (NOLOCK) ON rt.wTranNo = rtd.wTranNo
INNER JOIN
	 mSettlePeriod sp ON sp.wCompNo=rtd.wCompNo AND rtd.wPeriodCodeIn = sp.wPeriodCodeIn AND @pDate BETWEEN sp.wStartDate AND sp.wEndDate
INNER JOIN
	mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn
--月合計
--LEFT JOIN
--	(
--	SELECT
--		rtA.wAgentCodeIn,
--		SUM(rtdA.wRolling) AS wMonthlyTotal
--	FROM
--		eRollTranDtl rtdA
--	INNER JOIN
--		eRollTran rtA ON rtdA.wTranNo=rtA.wTranNo
--	INNER JOIN
--		mSettlePeriod sp ON rtdA.wDate BETWEEN sp.wStartDate AND sp.wEndDate
--	WHERE
--		@pDate BETWEEN sp.wStartDate AND sp.wEndDate
--	GROUP BY
--		rtA.wAgentCodeIn
--	) AS rtdMth ON rtdMth.wAgentCodeIn = rt.wAgentCodeIn
WHERE
	rtd.wDate <= @pDate
AND
	(a.wLineGrp = @pLineGrp OR (@pLineGrp = ''))
AND 
	ISNULL(rt.wShowType,'') in ('','BX','E')
	
--AND
--	NOT EXISTS (SELECT 1 FROM mAgentLevel WHERE ISNULL(wExpireYearMth,'') = '' AND wLvlAgentCodeIn=a.wAgentCodeIn)
GROUP BY
	a.wAgentCodeIn, a.wAgentCode, a.wCName, a.wTelSMS_Roll, a.wCreateDate, a.wAgentCode_Display--, rtdMth.wMonthlyTotal
HAVING
	SUM(CASE WHEN rtd.wDate = @pDate THEN rtd.wRolling ELSE 0 END) > 0
ORDER BY
	a.wAgentCode

END






GO
