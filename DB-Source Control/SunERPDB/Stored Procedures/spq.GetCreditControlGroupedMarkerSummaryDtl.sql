SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlGroupedMarkerSummaryDtl]
(
	/*
		版面: 還款記錄 - 現碼還M, 匯款還M,  WIN C 還M combined  pop up
		OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)
		EXEC [spq].[GetCreditControlGroupedMarkerSummaryDtl] '1000010180','2015-10-02','HKD'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pDate				DATE,
	@pCurrCode			VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE
	@sAgentCodeIn	    varchar(14) = @pAgentCodeIn,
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

	;WITH cteIOU AS (
		SELECT 
		wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,ISNULL(wAmount, 0) + ISNULL(wPenaltyRtnAmount, 0) AS wTtlReturn, iou.wReturnType
		FROM RollsMary.dbo.eIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wReturnType IN ('C','T','S')
			AND wDate = @sDate
			AND wCurrCode = @sCurrCode
			AND ISNULL(wIsVoid,'N') != 'Y'
			AND wAgentCodeIn = @sAgentCodeIn
		UNION ALL
		SELECT 
		wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,ISNULL(wAmount, 0) + ISNULL(wPenaltyRtnAmount, 0) AS wTtlReturn, iou.wReturnType
		FROM RollsMary.dbo.eSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wReturnType IN ('C','T','S')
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
