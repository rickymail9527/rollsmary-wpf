SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentHoldAmount_ByCurrCode] (
	@pAgentCodeIn AS VARCHAR(14)
	,@pCurrCode AS VARCHAR(3) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pCurrCode = CASE WHEN @pCurrCode = '' THEN 'HKD' ELSE @pCurrCode END 

	;WITH cteDayRate AS (
		SELECT wCurr AS wCurrCode
			,wToCurr AS wToCurrCode
			,wFxRate
		FROM dbo.fnGetCurrListByDate('', @pCurrCode, dbo.fnUTC8Now())
	),cteAgentHoldSum_Source AS (
		SELECT ab.wAgentCodeIn
		,ab.wCurrCode
		,SUM(ISNULL(ab.wHoldChipAmt,0)) AS wHoldAmount
		,SUM(ISNULL(ab.wStoreCashChip,0)) AS wStoreCashChip
		,SUM(ISNULL(ab.wHoldChipAmt,0) - ISNULL(ab.wStoreCashChip,0)) AS wExtHoldAmount
		FROM dbo.mAgentBal ab
		WHERE wAgentCodeIn = @pAgentCodeIn
		GROUP BY ab.wAgentCodeIn,ab.wCurrCode
	), cteAgentHoldSum_Source_Rate AS (
		SELECT ab.wAgentCodeIn
		, ab.wCurrCode
		, ab.wHoldAmount AS wHoldAmount
		, CASE WHEN ab.wExtHoldAmount < 0 THEN 0 ELSE ab.wExtHoldAmount END * dr.wFxRate AS wExtHoldAmount
		FROM cteAgentHoldSum_Source ab 
		INNER JOIN cteDayRate dr
		ON ab.wCurrCode = dr.wCurrCode
	)

	SELECT * FROM cteAgentHoldSum_Source_Rate
END
GO
