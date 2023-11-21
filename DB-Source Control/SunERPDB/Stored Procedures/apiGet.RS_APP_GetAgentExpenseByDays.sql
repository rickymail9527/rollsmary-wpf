SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentExpenseByDays]
	
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3),
	@pYearMth VARCHAR(6)
	
	/*
		EXEC [apiGet].[RS_APP_GetAgentExpenseByDays] '33000000010081', 'HKD','202305'
		EXEC [apiGet].[RS_APP_GetAgentExpenseByDays] '33000000010577', 'HKD','202305'
		
	*/
AS
BEGIN
	
	
	SET NOCOUNT ON;
    ---------------------------------------------------------------------
	WITH cteTran AS (
			SELECT 
			CONCAT(msp.wYear, msp.wMonth) AS 'Yearmth', 
			eet.wDate AS Date, 
			eet.wTranNo AS TranNo, 
			eet.wCustName AS CustName, 
			ISNULL(eet.wExpTypeCode, '') AS ExpTypeCode, 
			eet.wCurCode AS CurCode, 
			CAST(eet.wAmount AS NUMERIC(22,0)) AS　Amount, 
			eet.wRemark AS Remark
			FROM RollsMary.dbo.eExpTran eet
			INNER JOIN RollsMary.dbo.mSettlePeriod msp 
				ON eet.wPeriodCodeIn = msp.wPeriodCodeIn 
			WHERE 		
				wAgentCodeIn = @pAgentCodeIn AND wCurCode= @pCurrCode
	),
	cteBF AS (
				SELECT CONCAT(msp.wYear, msp.wMonth) AS 'Yearmth', 				
							ebft.wDate AS Date,							
							ebft.wTranNo AS TranNo,
							'' AS CustName,							 
							wItemGrp AS ExpTypeCode,
							ebft.wCurrCode AS CurCode,
							CAST(ebft.wInAmt AS NUMERIC(22,0)) AS Amount, 
							ebft.wRemark AS Remark
				FROM RollsMary.dbo.eBFTran ebft
				INNER JOIN RollsMary.dbo.mSettlePeriod msp 
					ON ebfT.wPeriodCodeIn =msp.wPeriodCodeIn
				WHERE ebfT.wItemGrp = 'BFEXP' AND 					
						ebft.wAgentCodeIn = @pAgentCodeIn AND 
						ebft.wCurrCode = @pCurrCode
	
	)

	-----------------------------------------------------------------------------------------
	SELECT alltran.* 
	INTO #tmpalltran 
	FROM (SELECT * FROM cteTran
			UNION ALL
			SELECT * FROM cteBF
	) AS alltran	
	--------------------------------------------------------------------------
	SELECT *
	FROM #tmpalltran AS tat
	WHERE tat.Yearmth = @pYearMth
	
	-------------------------------------------------------------------------------------------
	DROP TABLE IF EXISTS #tmpalltran

END
	
GO
