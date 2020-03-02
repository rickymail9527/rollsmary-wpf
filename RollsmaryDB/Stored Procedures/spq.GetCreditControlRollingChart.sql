SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlRollingChart]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201510','PHP'
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pLocation			VARCHAR(15),
	@pYearMth			VARCHAR(6),
	@pCurrCode			VARCHAR(3)
	
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pYearMth ,4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01' ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	--SELECT 
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
	--		ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio ELSE 0 END),0) AS wMIOURoll
	--	 FROM 
	--		dbo.eRollTranDtl erd 
	--	INNER JOIN 
	--		dbo.eRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
	--	INNER JOIN 
	--		dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
	--	WHERE 
	--		erd.wCurrCode = @pCurrCode
	--	AND 
	--		erd.wAgentCodeIn = @pAgentCodeIn
	--	AND
	--		mc.wLocation = @pLocation
	--	AND 
	--		erd.wYear + erd.wMonth = @pYearMth
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wFxRateChip, wFxRate, wCurrCode, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wFxRateChip, wFxRate, wCurrCode, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* INTO #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	Where rtd.wAgentCodeIn = @pAgentCodeIn AND rtd.wYear = @sYear AND rtd.wMonth = @sMonth

	IF (@pCurrCode = '') BEGIN
	     WITH cteAllRollTranDtlRatio AS (
			SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
			UNION ALL
			SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
		)
		SELECT 
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio * wFxRateChip * wFxRate ELSE 0 END),0) AS wMIOURoll
		 FROM 
			#sAllRollTranDtl erd WITH (NOLOCK)
		INNER JOIN 
			cteAllRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
		WHERE 
			erd.wAgentCodeIn = @pAgentCodeIn
		AND
			mc.wLocation = @pLocation
		AND 
			erd.wYear = @sYear
			AND erd.wMonth = @sMonth

	END
	ELSE BEGIN
		WITH cteAllRollTranDtlRatio AS (
			SELECT wRollTypeCode, wRollRatio, wReferRID FROM dbo.eRollTranDtlRatio AS ertdr
			UNION ALL
			SELECT wRollTypeCode, wRollRatio, wReferRID FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
		)
		SELECT 
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'C' THEN erdr.wRollRatio ELSE 0 END),0) AS wCashRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'CI' THEN erdr.wRollRatio ELSE 0 END),0) AS wCIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'I' THEN erdr.wRollRatio ELSE 0 END),0) AS wIOURoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'S' THEN erdr.wRollRatio ELSE 0 END),0) AS wCapitalRoll,
			ISNULL(SUM(CASE WHEN wRollTypeCode = 'MI' THEN erdr.wRollRatio ELSE 0 END),0) AS wMIOURoll
		 FROM 
			#sAllRollTranDtl erd WITH (NOLOCK) 
		INNER JOIN 
			cteAllRollTranDtlRatio erdr ON erd.RowID= erdr.wReferRID
		INNER JOIN 
			dbo.mCompany mc ON mc.wCompNo = erd.wCompNo
		WHERE 
			erd.wCurrCode = @pCurrCode
		AND 
			erd.wAgentCodeIn = @pAgentCodeIn
		AND
			mc.wLocation = @pLocation
		AND 
			erd.wYear = @sYear
			AND erd.wMonth = @sMonth

	END
	
	
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
END




GO
