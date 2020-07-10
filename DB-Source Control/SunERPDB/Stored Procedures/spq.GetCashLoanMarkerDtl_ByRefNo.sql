SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanMarkerDtl_ByRefNo]
	@pRefNo	    varchar(15) = ''

	/*
		現金借貸 -> 還款記錄 - 詳情

		EXEC SUNERP.spq.GetCashLoanMarkerDtl_ByRefNo 'H138373'
	*/

AS
BEGIN
	SET NOCOUNT ON	


	DECLARE
	@sRefNo	    VARCHAR(15) = @pRefNo
	
;WITH cteAllIOUTran AS (
		  SELECT RowID,wDate,wCurDateTime,wRefNo,wTranType,wReturnType,wCurrCode,wAmount,wPenaltyRtnAmount,wAgentCodeIn,wIsVoid 
		  FROM RollsMary.dbo.eIOUTran AS eit 
		  WHERE eit.wRefNo = @pRefNo 
		  AND
          eit.wIOUType = 'CH'
	),
	cteIOUR AS (
		SELECT 
			wDate,wCurDateTime,wRefNo,wCurrCode,wAmount,wPenaltyRtnAmount,wTranType,wReturnType
		FROM 
			cteAllIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wRefNo = @pRefNo 
			AND ISNULL(wIsVoid,'N')!= 'Y'
	),
	cteIOURO AS (
		SELECT 
			wCurDateTime,wRefNo,wCurrCode,wAmount, wReturnType
		FROM 
			cteAllIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wRefNo = @pRefNo 
			AND ISNULL(wIsVoid,'N')!= 'Y'
	),
	cteIOUOutStanding AS (
		SELECT
        iour.wDate,
		iour.wCurDateTime,
		iour.wRefNo,
		iour.wTranType,
		iour.wReturnType,
		iour.wCurrCode,
		iour.wAmount,
		iour.wPenaltyRtnAmount,
		SUM(iouro.wAmount) AS wOutStanding 
		FROM cteIOUR iour
		INNER JOIN cteIOURO iouro
			ON iour.wRefNo = iouro.wRefNo AND iour.wCurDateTime >= iouro.wCurDateTime AND iour.wCurrCode = iouro.wCurrCode AND iour.wReturnType = iouro.wReturnType
		GROUP BY 
		iour.wDate,iour.wCurDateTime,iour.wRefNo,iour.wTranType,iour.wReturnType,iour.wCurrCode,iour.wAmount,iour.wPenaltyRtnAmount
	),
	
	cteIOU AS (
		SELECT 
		N'面' AS wType,
		iour.wDate,
		iour.wRefNo,
		iour.wTranType,
		iour.wReturnType,
		iour.wCurrCode,
		iour.wAmount AS wReturnAmount,
		iour.wCurDateTime,
		iour.wPenaltyRtnAmount AS wPenalty,
		iou.wAmount - iour.wOutStanding AS wOutStanding,
		iou.wAmount
		FROM cteIOUOutStanding iour 
		INNER JOIN cteAllIOUTran iou 
			ON iou.wRefNo = iour.wRefNo AND RIGHT(iou.wTranType,1)='O'

	
	)
	SELECT 
		cteIOU.wType AS MType,
		cteIOU.wDate AS RecordDate,
		ISNULL(cteIOU.wRefNo,'') AS RefNo,
		cteIOU.wTranType AS TranType,
		ISNULL(cteIOU.wReturnType,'') AS ReturnType,
		cteIOU.wCurrCode AS CurrCode,
		ISNULL(cteIOU.wReturnAmount, 0) AS ReturnAmount,
		cteIOU.wCurDateTime AS CurDateTime,
		ISNULL(cteIOU.wPenalty, 0) AS Penalty,
		ISNULL(cteIOU.wOutStanding,0) AS OutStanding, -- INT
		ISNULL(cteIOU.wAmount,0) AS Amount
	FROM cteIOU 
    ORDER BY wCurDateTime DESC 

END


GO
