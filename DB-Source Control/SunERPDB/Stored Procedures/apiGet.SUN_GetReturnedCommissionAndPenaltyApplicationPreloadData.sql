SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetReturnedCommissionAndPenaltyApplicationPreloadData]
(   
	  @pAgentCodeIn VARCHAR(14),
	  @pRecType VARCHAR(20)
)
AS
BEGIN
SET NOCOUNT ON

	DECLARE @sResult TABLE(
		Cnt INT,
		InputDate DATE,
		TotalAmt NUMERIC(32, 4),
		lvAgent CHAR(1), 
		RecType VARCHAR(20),
		LatestAmt DECIMAL(18, 4)
	)
	INSERT INTO @sResult
	EXEC [spq].[GetRptMDV4CreditControlExtSummary]     
	                                        @pAgentCodeIn = @pAgentCodeIn                        -- varchar(14)
	                                       
	
	SELECT
		SUM(TotalAmt) AS TotalAmt,
		ISNULL(c.wCName, 'HKD') AS CurrCodeName,
		SUM(Cnt) AS TotalCounts
	FROM 
		@sResult r
	LEFT JOIN
		RollsMary.dbo.mCurrency c
	ON c.wCurrCode = 'HKD'
	WHERE
		RecType = @pRecType
	GROUP BY
		c.wCName

END
GO
