/*
	查數易 M息明細
*/
CREATE PROCEDURE [spq].[GetCreditControlMarkerSummaryDtl]
(
	/*
		版面: 信貸監控v2 現碼還M POP up, M還M POP up

		EXEC spq.GetCreditControlMarkerDtl '1000010180',20,20
	*/
	
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10),
	@pDate				DATE,
	@pCurrCode			VARCHAR(3)
)
AS
BEGIN
	SET NOCOUNT ON	
	

;WITH cteIOU AS (
	SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,wAmount + wPenaltyRtnAmount AS wTtlReturn
	FROM dbo.eIOUTran iou
	WHERE 
		RIGHT(wTranType,1)='R' AND wReturnType = @pReturnType
	AND wDate = @pDate
	AND wCurrCode = @pCurrCode
	AND ISNULL(wIsVoid,'N')!= 'Y'
	AND wAgentCodeIn = @pAgentCodeIn
	UNION ALL
	SELECT wDate,wRefNo,iou.wCurrCode,wAmount AS wAmount,wPenaltyRtnAmount AS wPenalty ,wAmount + wPenaltyRtnAmount AS wTtlReturn
	FROM dbo.eSpecialIOUTran iou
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