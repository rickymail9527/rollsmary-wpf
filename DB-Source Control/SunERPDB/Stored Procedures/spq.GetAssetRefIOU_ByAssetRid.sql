SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAssetRefIOU_ByAssetRid]
(
	--exec [spq].[GetAssetRefIOU_ByAssetRid] '1000010180', ''
	/*
	集團資產 -> 關聯借貸單LIST
	*/
	
	@pAgentCodeIn		VARCHAR(14),
	@pInJson			NVARCHAR(MAX)
)
AS
BEGIN 
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RefNo				VARCHAR(15),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		BorrowDatetime		DATETIME2(7), 借貸日期
		AmountHKD			NUMERIC(18,4), 金額
		OutstandingHKD		NUMERIC(18,4), 尚欠
		FreezeAmtHKD		NUMERIC(18,4),
		DaysPassed			INT,
		LastSettleDt		DateTime2(7), 最後回款日期
		CanEdit				CHAR(1),
		TotalAmount		    NUMERIC(22,4),
		TotalOutstanding	NUMERIC(22,4),
		PenaltyRate			NUMERIC(18,4)
	)

	Select * from @sResult 
	RETURN;
	*/

	DECLARE 
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sTotalAmount			NUMERIC(22,4) = 0,
		@sTotalOutstanding		NUMERIC(22,4) = 0,
		@sCurrDate				DATE = dbo.fnUTC8Now()

	CREATE TABLE #sResult (
		AssetRefIOURID		BIGINT,
		RefNo				VARCHAR(15),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		BorrowDatetime		DATETIME2(7), 
		AmountHKD			NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
		FreezeAmtHKD		NUMERIC(18,4),
		DaysPassed			INT,
		LastSettleDt		DateTime2(7), 
		CanEdit				CHAR(1),
		PenaltyRate			NUMERIC(18,4)
	)

	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	CREATE TABLE #sAssetRefIOUList (
		RowID				BIGINT,
		IOURefNo	VARCHAR(15)
	)

	IF (ISNULL(@pInJson,'') <> '')
	BEGIN
		INSERT INTO #sAssetRefIOUList
		(
		    RowID,
			IOURefNo
		)
		SELECT 
			RowID,
			IOURefNo
		FROM OPENJSON (@pInJson) 
		WITH 
		(
			RowID				BIGINT				'$.RowID',
			IOURefNo			VARCHAR(15)			'$.IOURefNo'
		) 
	END
	
	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now())

	;WITH cteTmpIOUList AS (
		SELECT 
			saril.RowID AS AssetRefIOURID,
			eit.wRefNo,
			eit.wAgentCodeIn,
			eit.wCurDateTime,
			eit.wCurrCode,
			eit.wFxRate,
			eit.wAmount,
			(eit.wAmount - eit.wTotSetAmt) AS wOutstanding,
			DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sCurrDate) +1 AS wDaysPassed,
			eit.wLastSettleDate,
			eit.wRateType,
			'Y' AS CanEdit,
			eit.wPenaltyRate AS PenaltyRate 
		FROM RollsMary.dbo.eIOUTran eit
		INNER JOIN #sAssetRefIOUList saril
			ON eit.wRefNo = saril.IOURefNo
		WHERE
			eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'

		UNION ALL
        
		SELECT 
			0 AS AssetRefIOURID,
			eit.wRefNo,
			eit.wAgentCodeIn,
			eit.wCurDateTime,
			eit.wCurrCode,
			eit.wFxRate,
			eit.wAmount,
			(eit.wAmount - eit.wTotSetAmt) AS wOutstanding,
			DATEDIFF(DAY, ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime), @sCurrDate) +1 AS wDaysPassed,
			eit.wLastSettleDate,
			eit.wRateType,
			'N' AS CanEdit,
			eit.wPenaltyRate AS PenaltyRate 
		FROM RollsMary.dbo.eIOUTran eit		
		WHERE
			eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
			AND eit.wAgentCodeIn = @sAgentCodeIn
	),
	cteFreezeAmtList AS (
		SELECT 
			ectfd.wIOURefNo AS wRefNo,
			(ectfd.wFreezeAmt - ectfd.wSettleAmt) AS wFreezeAmt
		FROM RollsMary.dbo.eCapitalTranFreezeDtl ectfd
		INNER JOIN cteTmpIOUList ctil
			ON ectfd.wIOURefNo = ctil.wRefNo
		WHERE 
			ectfd.wIOUType = 'CH'
			AND (ectfd.wFreezeAmt - ectfd.wSettleAmt) > 0
	)
	INSERT INTO #sResult
	(
	    AssetRefIOURID,
		RefNo,
	    AgentCodeIn,
	    AgentCodeDisplay,
	    BorrowDatetime,
	    AmountHKD,
	    OutstandingHKD,
	    FreezeAmtHKD,
	    DaysPassed,
	    LastSettleDt,
	    CanEdit,
		PenaltyRate
	)
	SELECT 
		ctil.AssetRefIOURID,
		ctil.wRefNo AS RefNo,
		ctil.wAgentCodeIn AS AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ctil.wCurDateTime AS BorrowDatetime,
		ISNULL(ctil.wAmount, 0) * ISNULL(CASE WHEN ctil.wRateType = 'D' THEN scr.FxRate ELSE ctil.wFxRate END, 1) AS AmountHKD,
		ISNULL(ctil.wOutstanding, 0) * ISNULL(CASE WHEN ctil.wRateType = 'D' THEN scr.FxRate ELSE ctil.wFxRate END, 1) AS OutstandingHKD,
		ISNULL(cfl.wFreezeAmt, 0) * ISNULL(CASE WHEN ctil.wRateType = 'D' THEN scr.FxRate ELSE ctil.wFxRate END, 1) AS FreezeAmtHKD,
		ctil.wDaysPassed AS DaysPassed,
		ctil.wLastSettleDate AS LastSettleDt,
		ctil.CanEdit,
		ctil.PenaltyRate
	FROM cteTmpIOUList ctil
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = ctil.wAgentCodeIn
	LEFT JOIN cteFreezeAmtList cfl
		ON cfl.wRefNo = ctil.wRefNo
	LEFT JOIN #sCurrRate_IOU scr 
		ON ctil.wCurrCode = scr.CurrCode


	SELECT 
		@sTotalAmount = SUM(sr.AmountHKD) ,
		@sTotalOutstanding = SUM(sr.OutstandingHKD) 
	FROM #sResult sr

	SELECT 
		sr.AssetRefIOURID,
		sr.RefNo,
        sr.AgentCodeIn,
        sr.AgentCodeDisplay,
        sr.BorrowDatetime,
        sr.AmountHKD,
        sr.OutstandingHKD,
        sr.FreezeAmtHKD,
        sr.DaysPassed,
        sr.LastSettleDt,
        sr.CanEdit,
		@sTotalAmount AS TotalAmount,
		@sTotalOutstanding AS TotalOutstanding,
		sr.PenaltyRate
	FROM #sResult sr



	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

	IF OBJECT_ID('tempdb..#sAssetRefIOUList') IS NOT NULL
		DROP TABLE #sAssetRefIOUList

		
END
GO
