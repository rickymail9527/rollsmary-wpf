SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	戶口B分消費明細
*/
CREATE PROCEDURE [spq].[GetMthEndBPointExp_Report] (
	/*
		exec [spq].[GetMthEndBPointExp_Report] '2016', '1000010180', 'Y'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheBPlayTranSettle VARCHAR(1);			

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'eSettleTran_TryRun';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eBPlayTranSettle';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBPlayTranSettle OUTPUT;

	/*
	Declare @sRtn table(
		wDnLvlAgentCode NVARCHAR(20),
		wBPlayRefNo VARCHAR(20),
		wRemark NVARCHAR(100),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4)
	)
	select * from @sRtn 
	return
	--*/
	CREATE TABLE #sRtn (
		wDnLvlAgentCode NVARCHAR(20),
		wBPlayRefNo VARCHAR(20),
		wRemark NVARCHAR(100),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18, 4)
	)

	;WITH cteAllBPlayTranSettle AS (
	   SELECT wRefNo, wSettleCurrCode, wSettleDrink, wCompNo, wRollTranYearMth, wBPlayAgentCodeIn, wType, wCurDateTime FROM dbo.eBPlayTranSettle AS ebpts
	   UNION ALL
	   SELECT wRefNo, wSettleCurrCode, wSettleDrink, wCompNo, wRollTranYearMth, wBPlayAgentCodeIn, wType, wCurDateTime FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArcheBPlayTranSettle = 'Y'
	),
	cteAllBPlayTran AS (
	   SELECT wRefNo, wAgentCodeIn FROM dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT wRefNo, wAgentCodeIn FROM arch.vwBPlayTran AS vbpt WHERE @sUseArcheBPlayTran = 'Y'
	)
	INSERT INTO #sRtn
	        ( wDnLvlAgentCode ,
	          wBPlayRefNo ,
	          wRemark ,
	          wCurrCode ,
	          wAmount
	        )
	SELECT ma.wAgentCode,
		ebpts.wRefNo,
		N'',
		ebpts.wSettleCurrCode,
		ebpts.wSettleDrink
	FROM cteAllBPlayTranSettle ebpts
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebpts.wCompNo
	INNER JOIN cteAllBPlayTran ebpt
		ON ebpt.wRefNo = ebpts.wRefNo
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ebpt.wAgentCodeIn
	WHERE ebpts.wType = 'POINTPAY'
		AND ebpts.wRollTranYearMth = @pYearMth
		AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
	ORDER BY ebpts.wSettleCurrCode, ebpts.wCurDateTime

	IF (@pTryRunMode = 'Y')
	BEGIN 
		;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wCurrCode, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wProcessType, wTranType 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wCurrCode, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wProcessType, wTranType  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
			), cteAllBPlayTranSettle AS (
			 SELECT RowID, wSettleCurrCode, wSettleDrink, wType, wRollTranYearMth, wBPlayAgentCodeIn FROM dbo.eBPlayTranSettle AS ebpts
			 UNION ALL
			 SELECT RowID, wSettleCurrCode, wSettleDrink, wType, wRollTranYearMth, wBPlayAgentCodeIn FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArcheBPlayTran = 'Y'
		   ), cteAllSettleTran_TryRun AS (
			 SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
			 UNION ALL
			 SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		   ), cteBPointChip AS (
			-- 當月B分消費
			SELECT ebpts.wSettleCurrCode AS wCurrCode,
				SUM(ebpts.wSettleDrink) AS wAmount
			FROM cteAllBPlayTranSettle ebpts
			WHERE ebpts.wType = 'POINTPAY'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			GROUP BY ebpts.wSettleCurrCode

			UNION ALL

			-- 當月月結對扣B分消費
			SELECT estds.wCurrCode,
				(SUM(estds.wExpense) * - 1) AS wAmount
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BPOINT_EXP')
				AND estds.wTranType = 'H_PointDeExp'
			GROUP BY estds.wCurrCode
		)
		INSERT INTO #sRtn (
			wDnLvlAgentCode,
			wBPlayRefNo,
			wRemark,
			wCurrCode,
			wAmount
			)
		SELECT '',
			'',
			N'本月B分實扣白卡',
			cpc.wCurrCode,
			SUM(cpc.wAmount) * -1
		FROM cteBPointChip cpc
		GROUP BY cpc.wCurrCode

	END
	ELSE
	BEGIN
		;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wCurrCode, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wProcessType, wTranType 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wCurrCode, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wProcessType, wTranType  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheBPlayTran = 'Y'
		), cteAllBPlayTranSettle AS (
			 SELECT RowID, wSettleCurrCode, wSettleDrink, wType, wRollTranYearMth, wBPlayAgentCodeIn FROM dbo.eBPlayTranSettle AS ebpts
			 UNION ALL
			 SELECT RowID, wSettleCurrCode, wSettleDrink, wType, wRollTranYearMth, wBPlayAgentCodeIn FROM arch.vwBPlayTranSettle AS vbpts WHERE @sUseArcheBPlayTran = 'Y'
		), cteAllSettleTran AS (
			SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArcheBPlayTran = 'Y'
		), cteBPointChip AS (
			-- 當月B分消費
			SELECT ebpts.wSettleCurrCode AS wCurrCode,
				SUM(ebpts.wSettleDrink) AS wAmount
			FROM cteAllBPlayTranSettle ebpts
			WHERE ebpts.wType = 'POINTPAY'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			GROUP BY ebpts.wSettleCurrCode

			UNION ALL

			-- 當月月結對扣B分消費
			SELECT estds.wCurrCode,
				(SUM(estds.wExpense) * - 1) AS wAmount
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BPOINT_EXP')
				AND estds.wTranType = 'H_PointDeExp'
			GROUP BY estds.wCurrCode
		)
		INSERT INTO #sRtn (
			wDnLvlAgentCode,
			wBPlayRefNo,
			wRemark,
			wCurrCode,
			wAmount
			)
		SELECT '',
			'',
			N'本月B分實扣白卡',
			cpc.wCurrCode,
			SUM(cpc.wAmount) * -1
		FROM cteBPointChip cpc
		GROUP BY cpc.wCurrCode
	END

	-------------------------------------------------------------------
	SELECT sr.wDnLvlAgentCode ,
           sr.wBPlayRefNo ,
           sr.wRemark ,
           sr.wCurrCode ,
           sr.wAmount 
	FROM #sRtn sr
	ORDER BY sr.wCurrCode, sr.wDnLvlAgentCode DESC 
	-------------------------------------------------------------------

	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	DROP TABLE #sRtn
END


GO
