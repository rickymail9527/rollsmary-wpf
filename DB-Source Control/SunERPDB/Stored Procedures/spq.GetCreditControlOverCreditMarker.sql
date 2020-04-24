SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlOverCreditMarker]
(
	/*
		版面:信貸 - 數據分析 - 半年內簽過額
		exec spq.GetCreditControlOverCreditMarker '1000010016', 1, 20
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pPageNum			INT,
	@pPageSize			INT
)
AS
BEGIN
	SET NOCOUNT ON	
	DECLARE @sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;
	
	/*
    DECLARE @sRtnLst TABLE
    (
    	CreditDate				DATE,
        AgentCodeIn				varchar(14),
		Credit_Sum				numeric(18, 4),
		RealOutstanding_Sum		numeric(18, 4)     
	);
	SELECT * FROM @sRtnLst return
	--*/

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
	
	, rtn AS (SELECT 
		mac.wDate AS CreditDate, 
		mac.wAgentCodeIn AS AgentCodeIn, 
	(wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow) AS Credit_Sum,
	((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS RealOutstanding_Sum
	FROM cteMthLst ml
	LEFT JOIN RollsMary.dbo.mAgentCredit mac
		ON mac.wDate BETWEEN ml.wStartDate AND ml.wEndDate
	WHERE mac.wType = 'DATE'
	AND mac.wAgentCodeIn = @pAgentCodeIn
	AND (wCapitalAmt + wMthInterestAmt + wCreditAmt + wCreditCapitalAmt + wMasterCasinoCreditAmt + wCreditAmtForeign + wCreditAmtYellow) < 
	((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER)
	
	),
	cteCnt AS 
	 ( SELECT   COUNT(*) AS RecordCount FROM  rtn
                     )

	SELECT rtn.CreditDate,
           rtn.AgentCodeIn,
           rtn.Credit_Sum,
           rtn.RealOutstanding_Sum,
           cteCnt.RecordCount 
		   FROM rtn, cteCnt
	ORDER BY rtn.CreditDate DESC
     OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		FETCH NEXT @sPageSize ROWS ONLY;
END







GO
