SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCRMExpensePeriod]
(
	/*		
		exec spqGetCRMExpensePeriod '1000010016','201401','201407'
		exec spqGetCRMExpensePeriod '1000015893','201301','201407'
		exec spqGetCRMExpensePeriod '1000029859','201301','201407'
		exec spqGetCRMExpensePeriod '1600010270','201301','201407'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6)

)
AS
BEGIN
	SET NOCOUNT ON
	--戶口積分消費比例

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pFYearMth, '01'))

	;WITH cteAllExpTran AS (
		  SELECT wAgentCodeIn, wExpType, wAmount, wPeriodCodeIn, wExpGroup FROM dbo.eExpTran AS eet
		  UNION ALL
		  SELECT wAgentCodeIn, wExpType, wAmount, wPeriodCodeIn, wExpGroup FROM arch.vwExpTran AS vet WHERE @sUseArch = 'Y'
	),
	cteExpense AS (
		SELECT 
			wAgentCodeIn,
			wCardAmountInt = SUM(CASE WHEN wExpType ='I' THEN e.wAmount ELSE 0 END) ,
			wCardAmountExt = SUM(CASE WHEN wExpType ='E' THEN e.wAmount ELSE 0 END)
		 
		FROM 
			cteAllExpTran e
		INNER JOIN 
			mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE 
			wExpGroup ='UO'
		AND
			(s.wYear + wMonth >=  @pFYearMth  and s.wYear + wMonth <= @pTYearMth)
		AND
			(wAgentCodeIn = @pAgentCodeIn)
		GROUP BY wAgentCodeIn
	)
		
		SELECT 
			wCardAmountInt = SUM(wCardAmountInt),
			wCardAmountExt = SUM(wCardAmountExt) 
		FROM cteExpense 
		GROUP BY wAgentCodeIn		
END


GO
