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
		版面: 信貸監控v2 現碼還M POP up, M還M POP up

		EXEC [spq].[GetCreditControlMarkerSummaryDtl] '1000010180','C','2015-10-02','HKD'
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10),
	@pDate				DATE,
	@pCurrCode			VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @pDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	;WITH cteAllIOUTran AS (
			  SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wAgentCodeIn, wIsVoid FROM dbo.eIOUTran AS eit
			  UNION ALL
			  SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wAgentCodeIn, wIsVoid FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
		), 
		cteAllSpecialIOUTran AS (
			SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wSettleCurrCode, wAgentCodeIn, wIsVoid FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wDate, wRefNo, wCurrCode, wAmount, wPenaltyRtnAmount, wTranType, wReturnType, wSettleCurrCode, wAgentCodeIn, wIsVoid FROM arch.vwSpecialIOUTran AS vsit
		),
		cteIOU AS (
		SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,wAmount + wPenaltyRtnAmount AS wTtlReturn, iou.wReturnType
		FROM cteAllIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' AND wReturnType = @pReturnType
		AND wDate = @pDate
		AND wCurrCode = @pCurrCode
		AND ISNULL(wIsVoid,'N') != 'Y'
		AND wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,wAmount + wPenaltyRtnAmount AS wTtlReturn, iou.wReturnType
		FROM cteAllSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wReturnType = @pReturnType
			AND wTranType NOT IN ('CWR','TSR')
			AND wDate = @pDate
			AND wSettleCurrCode = @pCurrCode
			AND ISNULL(wIsVoid,'N')!= 'Y'
			AND wAgentCodeIn = @pAgentCodeIn
	 )
	 SELECT * FROM cteIOU
END



GO
