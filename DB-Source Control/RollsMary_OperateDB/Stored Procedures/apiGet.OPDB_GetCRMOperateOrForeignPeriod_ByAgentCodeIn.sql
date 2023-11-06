SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn]
/*
	版面：Web\Api_For_CRM
	Remark: spq.GetCRMOperateOrForeignPeriod Join eOperateTran部分，需要在Data Join GetSettlePeriod_ByYearMth_WebApi
	EXEC [apiGet].[OPDB_GetCRMOperateOrForeignPeriod_ByAgentCodeIn] '1000010180'
*/
@pAgentCodeIn AS VARCHAR(14)
AS
BEGIN

	SET NOCOUNT ON;  
	SELECT 
			e.wCurDateTime, e.wRefNo, wCapital = e.wCapitalHKD, wRolling = e.wRollingHKD, wWinLoss = e.wWinLossHKD, 
            wExpense = CAST(0 AS NUMERIC(18,4)),e.wPeriodCodeIn
		FROM 
			eOperateTran e
		WHERE  
		(wIntroducer = @pAgentCodeIn);
END
GO
