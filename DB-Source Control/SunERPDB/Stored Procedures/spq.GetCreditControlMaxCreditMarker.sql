SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlMaxCreditMarker]
(
	/*
		版面:信貸 數據分析 - 半年內每月最高峰總簽額
		exec spq.GetCreditControlMaxCreditMarker '9500026113', 1,20
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pPageNum			INT,
	@pPageSize			INT
)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE
	@sAgentCodeIn varchar(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	/*
	DECLARE @sRtnLst TABLE
	(
    	CreditDate					DATE,
		AgentCodeIn					VARCHAR(14),
		RealOutstanding_Sum			NUMBERIC(18,4)
        
	);
	SELECT * FROM @sRtnLst return
	--*/

	;WITH cteAgentCredit AS (
		SELECT * FROM RollsMary.dbo.mAgentCredit mac
		WHERE mac.wType = 'DATE'
		AND mac.wAgentCodeIn = @sAgentCodeIn
	)
	,cteMthLst AS (
		SELECT 
			TOP 1			
			mac.wDate, mac.wAgentCodeIn,((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month,-6,dbo.fnUTC8Now())) AND EOMONTH(DATEADD(month,-6,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc

	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-5,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-5,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-4,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-4,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-3,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-3,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-2,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-2,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, DATEADD(month,-1,dbo.fnUTC8Now())), 0)) AND EOMONTH(DATEADD(month,-1,dbo.fnUTC8Now()))
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	UNION
		SELECT 
			TOP 1
			mac.wDate, mac.wAgentCodeIn, ((wRealOutstanding_CAP + wRealOutstanding_MTH + wRealOutstanding_MASTER + wRealOutstanding_CREDIT) + (wRealOutstanding_IOU + wRealOutstanding_CIO) + wOutstanding_CH + wRealOutstanding_F + wRealOutstanding_Y + wRealOutstanding_POKER) AS wRealOutstanding_Sum
		FROM cteAgentCredit mac
		WHERE mac.wDate BETWEEN CONVERT(DATE, DATEADD(month, DATEDIFF(month, 0, dbo.fnUTC8Now()), 0)) AND CONVERT(DATE, dbo.fnUTC8Now())
		ORDER BY wRealOutstanding_Sum, mac.wDate desc
	), rtn AS (SELECT wDate AS CreditDate, wAgentCodeIn AS AgentCodeIn, wRealOutstanding_Sum AS RealOutstanding_Sum 
	FROM cteMthLst
	), cteCnt AS 
	 ( SELECT   COUNT(*) AS RecordCount FROM  rtn
                     )
	SELECT 	CreditDate, 
			AgentCodeIn, 
			RealOutstanding_Sum,
			cteCnt.RecordCount 
		   FROM rtn, cteCnt
	ORDER BY CreditDate desc
     OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS

		FETCH NEXT @sPageSize ROWS ONLY;
	

END
GO
