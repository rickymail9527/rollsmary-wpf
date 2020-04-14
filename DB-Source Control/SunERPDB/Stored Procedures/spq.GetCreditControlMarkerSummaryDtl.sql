SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetCreditControlMarkerSummaryDtl]
(
	/*
		版面: 借貸還款詳情 - 現碼還M, 匯款還M,  WIN C 還M pop up

		EXEC [spq].[GetCreditControlMarkerSummaryDtl] '1000010180','C','2015-10-02','HKD'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10), --現碼還M (C)/匯款還M (T)/WIN C還M (W)
	@pDate				DATE,
	@pCurrCode			VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
	@sReturnType		VARCHAR(10) = @pReturnType,
	@sDate				DATE = @pDate,
	@sCurrCode			VARCHAR(3) = @pCurrCode

	/*
    DECLARE @sRtnLst TABLE
    (
    	IOUDate						DATE,
		RefNo						VARCHAR(15),
        CurrCode					VARCHAR(3),
		Amount						NUMERIC (18,4),
		Penalty						NUMERIC (18,4),
		TtlReturn					NUMERIC (18,4),
		ReturnType					varchar(10)
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @sDate ;
	EXEC RollsMary.spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	;WITH cteAllIOUTran AS (
			  SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wAgentCodeIn, wIsVoid FROM RollsMary.dbo.eIOUTran AS eit
		), 
		cteAllSpecialIOUTran AS (
			SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wSettleCurrCode, wAgentCodeIn, wIsVoid FROM RollsMary.dbo.eSpecialIOUTran AS esit
		),
		cteIOU AS (
		SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,ISNULL(wAmount, 0) + ISNULL(wPenaltyRtnAmount, 0) AS wTtlReturn, iou.wReturnType
		FROM cteAllIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' AND wReturnType = @sReturnType
		AND wDate = @sDate
		AND wCurrCode = @sCurrCode
		AND ISNULL(wIsVoid,'N') != 'Y'
		AND wAgentCodeIn = @sAgentCodeIn
		UNION ALL
		SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,ISNULL(wAmount, 0) + ISNULL(wPenaltyRtnAmount, 0) AS wTtlReturn, iou.wReturnType
		FROM cteAllSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wReturnType = @sReturnType
			AND wTranType NOT IN ('CWR','TSR')
			AND wDate = @sDate
			AND wSettleCurrCode = @sCurrCode
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND wAgentCodeIn = @sAgentCodeIn
	 )
	 SELECT wDate AS IOUDate ,
            ISNULL(wRefNo, '') AS RefNo,
            ISNULL(wCurrCode, '') AS CurrCode ,
            ISNULL(wAmount, 0) AS Amount,
            ISNULL(wPenalty, 0) AS Penalty ,
            wTtlReturn AS TtlReturn,
            ISNULL(wReturnType, '') AS ReturnType
			FROM cteIOU
END






GO
