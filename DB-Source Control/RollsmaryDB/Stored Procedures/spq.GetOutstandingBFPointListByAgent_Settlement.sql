SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOutstandingBFPointListByAgent_Settlement] (
	/*
		版面: 積分累數記錄
		exec [spq].[GetOutstandingBFPointListByAgent_Settlement] '1000010180', '201603'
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
	   wStatus, wAgentCodeIn, wExpirePeriod FROM dbo.eBFTran AS ebt WITH (NOLOCK)
	   UNION ALL
	   SELECT wCompNo, wCageCodeIn, wPointType, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process, wActionType, wItemGrp,
	   wStatus, wAgentCodeIn, wExpirePeriod FROM arch.vwBFTran AS vbt WITH (NOLOCK)
     )
	SELECT ebt.wCompNo,
		mc.wCName,
		ebt.wCageCodeIn,
		cg.wCName As wCageCName,
		ebt.wPointType,
		CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用' END AS wDrinkGrpStr,
		ebt.wCurrCode,
		SUM(ebt.wInAmt - ebt.wTotSetAmt) AS wOutstandingBFPointAmt
	FROM cteAllBFTran ebt
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebt.wCompNo
	INNER JOIN dbo.mCage cg
		ON cg.wCageCodeIn = ebt.wCageCodeIn
	INNER JOIN dbo.mSettlePeriod msp
		ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
	WHERE ebt.wActionType = ''
		AND ebt.wItemGrp = 'DRINK'
		AND ebt.wStatus = 'O'
		AND ebt.wAgentCodeIn = @pAgentCodeIn
		AND msp.wYear + msp.wMonth <= @pYearMth
		AND ebt.wExpirePeriod >= @pYearMth
	GROUP BY ebt.wCompNo,
		mc.wCName,
		ebt.wCageCodeIn,
		cg.wCName,
		ebt.wPointType,
	   CASE WHEN ebt.wPointType = 'WYNN_POINT' THEN N'永利(通用)' WHEN ebt.wPointType = 'WYNN_NONSHARE_POINT' THEN N'永利(不通用)' ELSE N'通用'  END,
		ebt.wCurrCode
	ORDER BY ebt.wCurrCode,
		ebt.wCompNo,
		ebt.wCageCodeIn,
		ebt.wPointType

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
