SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlOverCreditMarker]
(
	/*
		版面:信貸V2, 半年內簽過額
		exec spq.GetCreditControlOverCreditMarker '1000010180'
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	

	;WITH cteMthLst AS (
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-6,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-6,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month,-6,dbo.fnUTC8Now())) AS wStartDate,
		EOMONTH(DATEADD(month,-6,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-5,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-5,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-5,dbo.fnUTC8Now())), 0)) AS wStartDate,
		EOMONTH(DATEADD(month,-5,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-4,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-4,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-4,dbo.fnUTC8Now())), 0)) AS wStartDate,
		EOMONTH(DATEADD(month,-4,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-3,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-3,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-3,dbo.fnUTC8Now())), 0)) AS wStartDate,
		EOMONTH(DATEADD(month,-3,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-2,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-2,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-2,dbo.fnUTC8Now())), 0)) AS wStartDate,
		EOMONTH(DATEADD(month,-2,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(DATEADD(month,-1,dbo.fnUTC8Now()))) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(DATEADD(month,-1,dbo.fnUTC8Now()))), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-1,dbo.fnUTC8Now())), 0)) AS wStartDate,
		EOMONTH(DATEADD(month,-1,dbo.fnUTC8Now())) AS wEndDate
	UNION
	SELECT 
		CONVERT(VARCHAR(4), YEAR(dbo.fnUTC8Now())) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(dbo.fnUTC8Now())), 2) AS wPeriod,
		CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, dbo.fnUTC8Now()), 0)) AS wStartDate,
		CONVERT(DATE, dbo.fnUTC8Now()) AS wEndDate
	)

	SELECT 
		ml.wPeriod, mac.wDate, mac.wAgentCodeIn, mac.wAgentCode_Display, mac.wAgentCName, 
		(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow) AS wCredit_Sum,
		((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
	FROM cteMthLst ml
	LEFT JOIN dbo.mAgentCredit mac
		ON mac.wDate BETWEEN ml.wStartDate AND ml.wEndDate
	WHERE mac.wType = 'DATE'
	AND mac.wAgentCodeIn = @pAgentCodeIn
	AND (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow) < 
	((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER)

END





GO
