SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlMaxCreditMarker]
(
	/*
		版面:信貸V2 半年內每月最高峰總簽大數
		exec spq.GetCreditControlMaxCreditMarker '1000010180'
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	

	;WITH cteAgentCredit AS (
		SELECT * FROM dbo.mAgentCredit mac
		WHERE mac.wType = 'DATE'
		AND mac.wAgentCodeIn = @pAgentCodeIn
	)
	,cteMthLst AS (
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-6,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-6,dbo.fnUTC8Now()))), 2) AS wPeriod, 
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month,-6,dbo.fnUTC8Now())) AND EOMONTH(DATEADD(month,-6,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc

	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-5,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-5,dbo.fnUTC8Now()))), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-5,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-5,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-4,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-4,dbo.fnUTC8Now()))), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-4,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-4,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-3,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-3,dbo.fnUTC8Now()))), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-3,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-3,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-2,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-2,dbo.fnUTC8Now()))), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-2,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-2,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(DATEADD(month,-1,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-1,dbo.fnUTC8Now()))), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-1,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-1,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			CONVERT(VARCHAR(4), YEAR(dbo.fnUTC8Now())) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(dbo.fnUTC8Now())), 2) AS wPeriod,
			mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, dbo.fnUTC8Now()), 0)) AND CONVERT(DATE, dbo.fnUTC8Now())
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	)

	SELECT 
		*
	FROM cteMthLst 

END





GO
