SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetRptRollingSum]
(	
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetRptRollingSum] '2015-01-01','2015-10-31'
*/

    @pStartDate			AS DATETIME = NULL,
	@pEndDate			AS DATETIME = NULL
)
AS
BEGIN
	SET NOCOUNT ON

	--dbml
	/*
	DECLARE @sRollList TABLE (
		wAgentType VARCHAR(15),
		wCompNo INT,
		wDate DATE,
		wAgentCode_Display NVARCHAR(30),
		wTotalRollingHKD NUMERIC(22, 4) DEFAULT 0,
		wCashRollingHKD NUMERIC(22, 4) DEFAULT 0,
		wCreditRollingHKD NUMERIC(22, 4) DEFAULT 0,
		wWinLossHKD NUMERIC(22, 4) DEFAULT 0,
		wPlayType VARCHAR(10),
		wShowType VARCHAR(3)
		);
	SELECT * FROM @sRollList;
	RETURN
	*/

	CREATE TABLE #sAgentTypeRatioLst
	(
		wAgentCodeIn varchar(14),
		wAgentCount int,
		wGamblersCount int,
		wAgentCapital numeric(22,4),
		wGamblersCapital numeric(22,4),
		wAgentType varchar(15)
	)

	DECLARE @sFromDate DATE, @sToDate DATE
    -------------------------------------------------------------------------------
	IF (@pStartDate IS NOT NULL)
	BEGIN
		SET @sFromDate = convert(date, @pStartDate)
	END
	IF (@pEndDate IS NOT NULL)
	BEGIN
		SET @sToDate = convert(date, @pEndDate)
	END	
	-------Agent Type----------------------------------------------------------
	INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
		EXEC [spq].[GetAgentTypeRatioV2] '','','',0

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@sFromDate,'1900-01-01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = ISNULL(@sFromDate,'1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@sFromDate,'1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	-- All RollTranDtl By Date Range
	;WITH cteAllRollTranDtl AS
	(
		Select
			RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from arch.vwRollTranDtl rtd WITH (nolock)
		WHERE @sUseArchRollTran = 'Y' AND (@sFromDate is null or rtd.wDate >= @sFromDate) AND (@sToDate is null or rtd.wDate <= @sToDate)
		UNION ALL
		Select
			RowID, wTranNo, wAgentCodeIn, wRolling, wFxRateChip, wCompNo, wCageCodeIn, wYear, wMonth, wDate, wFxRate, wIsMthInterestRoll, wIsLocalCapital
		from dbo.eRollTranDtl rtd WITH (nolock)
		WHERE (@sFromDate is null or rtd.wDate >= @sFromDate) AND (@sToDate is null or rtd.wDate <= @sToDate)
	)
	SELECT rtd.* INTO #sAllRollTranDtlByDR
	FROM cteAllRollTranDtl rtd WITH (nolock)

	;WITH cteAllRollTran AS
	(
		Select 
			rt.RowID, rt.wTranNo, rt.wDate, rt.wAgentCodeIn, rt.wShowType, rt.wCurrCode, rt.wCageCodeIn, rt.wPlayType, rt.wChipCode, rt.wCustType, rt.wTelbSessionID, rt.wCompNo, rt.wCardCode, rt.wWinLoss
		from arch.vwRollTran rt WITH (nolock)
		inner join #sAllRollTranDtlByDR rtd ON @sUseArchRollTran = 'Y' AND rt.wTranNo = rtd.wTranNo
		UNION ALL
		Select 
			rt.RowID, rt.wTranNo, rt.wDate, rt.wAgentCodeIn, rt.wShowType, rt.wCurrCode, rt.wCageCodeIn, rt.wPlayType, rt.wChipCode, rt.wCustType, rt.wTelbSessionID, rt.wCompNo, rt.wCardCode, rt.wWinLoss
		from dbo.eRollTran rt WITH (nolock)
		inner join #sAllRollTranDtlByDR rtd ON rt.wTranNo = rtd.wTranNo
	)
	SELECT DISTINCT rt.* INTO #sAllRollTranByDR
	FROM cteAllRollTran rt

	;WITH cteAllRollTranDtlRatio AS (
		SELECT 
			wRollTypeCode, wReferRID, wRollRatio 
		FROM dbo.eRollTranDtlRatio AS ertdr
		INNER JOIN #sAllRollTranByDR sartbd
			ON sartbd.RowID = ertdr.wReferRID
		UNION ALL
		SELECT 
			wRollTypeCode, wReferRID, wRollRatio 
		FROM arch.vwRollTranDtlRatio AS vrtdr
		INNER JOIN #sAllRollTranByDR sartbd
			ON @sUseArchRollTran = 'Y' AND sartbd.RowID = vrtdr.wReferRID
	), cteAllCustWinLossTran AS (
		SELECT 
			ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wWinLoss, ecwlt.wFxRate 
		FROM dbo.eCustWinLossTran AS ecwlt
		INNER JOIN #sAllRollTranByDR sartbd
			ON sartbd.wTranNo = ecwlt.wRollTranNo
		UNION ALL
		SELECT 
			ecwlt.RowID, ecwlt.wRollTranNo, ecwlt.wWinLoss, ecwlt.wFxRate 
		FROM arch.vwCustWinLossTran AS ecwlt
		INNER JOIN #sAllRollTranByDR sartbd
			ON @sUseArchCustWinLossTran = 'Y' AND sartbd.wTranNo = ecwlt.wRollTranNo
	)
	Select 
		tat.wAgentType, rt.wCompNo, rt.wDate, m.wAgentCode_Display,
		Sum(rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) as wTotalRollingHKD,
		Sum((CASE WHEN rr.wRollTypeCode In ('C') THEN (rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) ELSE 0 END)) as wCashRollingHKD,
		Sum((CASE WHEN rr.wRollTypeCode In ('S','I','CI','MI') THEN (rr.wRollRatio * rd.wFxRate * rd.wFxRateChip) ELSE 0 END)) as wCreditRollingHKD,
		ISNULL(Sum(cwlt.wWinLoss * cwlt.wFxRate),0) as wWinLossHKD,
		wPlayType = ISNULL(rt.wPlayType,''),
		wShowType = CASE WHEN ISNULL(wShowType,'') = '' THEN 'A' ELSE wShowType END
	From #sAllRollTranDtlByDR rd
	inner Join #sAllRollTranByDR rt on rt.wTranNo = rd.wTranNo
	inner Join cteAllRollTranDtlRatio rr on rd.RowID = rr.wReferRid
	LEFT JOIN cteAllCustWinLossTran cwlt on cwlt.wRollTranNo = rt.wTranNo
	LEFT JOIN mAgent m ON m.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN #sAgentTypeRatioLst tat ON rd.wAgentCodeIn = tat.wAgentCodeIn		
	Where 
		(@sFromDate is null or rd.wDate >= @sFromDate) 
		AND	(@sToDate is null or rd.wDate <= @sToDate)
	Group by tat.wAgentType, m.wAgentCode_Display, rt.wDate, rt.wPlayType, rt.wCompNo, CASE WHEN ISNULL(rt.wShowType,'') = '' THEN 'A' ELSE wShowType END
	Order by wDate, m.wAgentCode_Display, wAgentType, CASE WHEN ISNULL(rt.wShowType,'') = '' THEN 'A' ELSE wShowType END, wPlayType

	IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
	DROP TABLE #sAgentTypeRatioLst

	IF OBJECT_ID('tempdb..#sAllRollTranDtlByDR') IS NOT NULL
		DROP TABLE #sAllRollTranDtlByDR

	IF OBJECT_ID('tempdb..#sAllRollTranByDR') IS NOT NULL
		DROP TABLE #sAllRollTranByDR

END



GO
