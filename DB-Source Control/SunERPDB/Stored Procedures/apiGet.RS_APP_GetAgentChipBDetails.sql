SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentChipBDetails]	
	
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3), -- 只會有'HKD', 'USD', 'VND'
	@pYearMth VARCHAR(6)

	/*		
		EXEC　[apiGet].[RS_APP_GetAgentChipBDetails] '33000000010029', 'HKD', '202305'
		EXEC　[apiGet].[RS_APP_GetAgentChipBDetails] '33000000010566', 'USD', '202305'
	*/
	
AS
BEGIN
	
	SET NOCOUNT ON;	
	------------------------------------------------------------------------------------------------
	-- Get RollsMary.dbo.eChipTran data
	WITH cteechiptran AS(
		SELECT
			ect.wPeriodCodeIn,
			ect.wDate,  
			CAST(ect.wCashChip AS NUMERIC(22,0)) AS wCashChip ,
			CAST(ect.wGrpTotAmt_Cash AS NUMERIC(22,0)) AS wGrpTotAmt_Cash,
			ect.wTranType,
			ect.wSysRemark,
			ect.wCurDateTime						
		FROM RollsMary.dbo.eChipTran ect	
		WHERE 
				ect.wAgentCodeIn = @pAgentCodeIn AND
				ect.wChipCode = @pCurrCode AND
				ect.wType = N'B'	AND
				ect.wIsInternal = N'N'			
	), 
	ctesettleperiod AS (
		SELECT msp.wPeriodCodeIn
		FROM RollsMary.dbo.mSettlePeriod msp
		WHERE CONCAT(msp.wYear, msp.wMonth) = @pYearMth
	)


	-------------------------------------------------------------------------------------------
	SELECT cteect.wDate, 
		cteect.wCashChip, 
		cteect.wGrpTotAmt_Cash, 
		cteect.wTranType , 
		cteect.wSysRemark
	FROM cteechiptran cteect
	INNER JOIN ctesettleperiod
		ON ctesettleperiod.wPeriodCodeIn = cteect.wPeriodCodeIn
	ORDER BY cteect.wCurDateTime DESC
	
	
END

GO
