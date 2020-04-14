SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOutstandingBFExpListByAgent_Expense] (
	/*
		版面: 欠前消費記錄
		exec [spq].[GetOutstandingBFExpListByAgent_Expense] '1000010180', '201511'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6)
	)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	WITH cteAllBFTran AS
	     (
		  SELECT wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process, wActionType, wItemGrp,
		  wStatus, wAgentCodeIn, wExpirePeriod FROM dbo.eBFTran AS ebt with (nolock) 
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process, wActionType, wItemGrp,
		  wStatus, wAgentCodeIn, wExpirePeriod FROM arch.vwBFTran AS vbt with (nolock) 
	     )	
	SELECT ebt.wCompNo,
		mc.wCName,
		ebt.wCageCodeIn,
		cg.wCName AS wCageCName,
		CASE WHEN (mc.wDrinkGrp = 0) THEN N'共用' ELSE N'不共用' END AS wDrinkGrpStr,
		ebt.wCurrCode,
		SUM(ebt.wInAmt - ebt.wTotSetAmt) AS wOutstandingBFExpAmt
	FROM cteAllBFTran ebt
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebt.wCompNo
	INNER JOIN mCage cg
		ON cg.wCageCodeIn = ebt.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
	WHERE ebt.wActionType = ''
		AND ebt.wItemGrp = 'BFEXP'
		AND ebt.wStatus = 'O'
		AND ebt.wAgentCodeIn = @pAgentCodeIn
		AND msp.wYear + msp.wMonth <= @pYearMth
	GROUP BY ebt.wCompNo,
		mc.wCName,
		ebt.wCageCodeIn,
		cg.wCName,
		CASE WHEN (mc.wDrinkGrp = 0) THEN N'共用' ELSE N'不共用' END,
		ebt.wCurrCode
	ORDER BY ebt.wCurrCode,
		ebt.wCompNo,
		 ebt.wCageCodeIn

END TRY
BEGIN CATCH
	ROLLBACK;
		/* 
	SELECT
		ERROR_NUMBER() AS ErrorNumber,
		ERROR_SEVERITY() AS ErrorSeverity,
		ERROR_STATE() AS ErrorState,
		ERROR_PROCEDURE() AS ErrorProcedure,
		ERROR_LINE() AS ErrorLine,
		ERROR_MESSAGE() AS ErrorMessage
	--*/
END CATCH
GO
