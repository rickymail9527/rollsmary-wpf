CREATE PROCEDURE [spq].[GetCreditControlMarkerDtl]
	@pAgentCodeIn	    varchar(14) = NULL,
	@pReturnType		VARCHAR(10)
	--@pPageNum INT ,
 --   @pPageSize INT

	/*
		版面: 信貸監控v2 現碼還M POP up, M還M POP up

		EXEC spq.GetCreditControlMarkerDtl '1000010180',20,20
	*/

AS
BEGIN
	SET NOCOUNT ON	
	
	 --SET @pPageSize = ISNULL(@pPageSize, 0);
  --   SET @pPageNum = ISNULL(@pPageNum, 1);
;WITH cteIOU AS (

	SELECT 
		N'面' AS wType,iour.wDate,iour.wRefNo,iour.wTranType,iour.wReturnType,iour.wCurrCode,iour.wAmount AS wReturnAmount,iour.wCurDateTime,
		iour.wPenaltyRtnAmount AS wPenalty,iou.wAmount - iour.wOutStanding AS wOutStanding ,iou.wAmount
	FROM
		(SELECT  
			iour.wDate,iour.wCurDateTime,iour.wRefNo,wTranType,wReturnType,iour.wCurrCode,iour.wAmount,iour.wPenaltyRtnAmount,SUM(iouro.wAmount) AS wOutStanding 
		FROM 	
			(SELECT 
				wDate,wCurDateTime,wRefNo,wCurrCode,wAmount,wPenaltyRtnAmount,wTranType,wReturnType
			FROM 
				dbo.eIOUTran iou
			WHERE 
				RIGHT(wTranType,1)='R' 
				AND wAgentCodeIn = @pAgentCodeIn
				AND iou.wReturnType = @pReturnType
				AND ISNULL(wIsVoid,'N')!= 'Y') iouR 				
			INNER JOIN 
			(SELECT 
				wCurDateTime,wRefNo,wCurrCode,wAmount
			FROM 
				dbo.eIOUTran iou
			WHERE 
				RIGHT(wTranType,1)='R' 
				AND wAgentCodeIn = @pAgentCodeIn
				AND iou.wReturnType = @pReturnType
				AND ISNULL(wIsVoid,'N')!= 'Y') iouRO ON iour.wRefNo = iouRO.wRefNo AND iour.wCurDateTime >= iouro.wCurDateTime AND iour.wCurrCode = iouro.wCurrCode
		GROUP BY iour.wDate,iour.wCurDateTime,iour.wRefNo,iour.wTranType,iour.wReturnType,iour.wCurrCode,iour.wAmount,iour.wPenaltyRtnAmount
	)iour INNER JOIN 
	dbo.eIOUTran iou ON iou.wRefNo = iour.wRefNo AND RIGHT(iou.wTranType,1)='O'
	UNION ALL

	SELECT 
		CASE WHEN wType = 'F' THEN N'海' ELSE N'營' END AS wType,iour.wDate,iour.wRefNo,iour.wTranType,iour.wReturnType,iour.wCurrCode,iour.wAmount AS wReturnAmount,iour.wCurDateTime,
		iour.wPenaltyRtnAmount AS wPenalty,iou.wAmount - iour.wOutStanding AS wOutStanding ,iou.wAmount
	FROM
		(SELECT  
			iour.wDate,iour.wCurDateTime,iour.wRefNo,wTranType,wReturnType,iour.wCurrCode,iour.wAmount,
			iour.wPenaltyRtnAmount,SUM(iouro.wAmount) AS wOutStanding 
		FROM 	
		(SELECT 
			wType,wDate,wCurDateTime,wRefNo,wTranType,wReturnType,wCurrCode,wAmount,wPenaltyRtnAmount
		FROM 
			dbo.eSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wAgentCodeIn = @pAgentCodeIn
			AND wTranType NOT IN ('CWR','TSR')
			AND iou.wReturnType = @pReturnType
			AND ISNULL(wIsVoid,'N')!= 'Y') iouR INNER JOIN 
		(SELECT 
			wCurDateTime,wRefNo,wCurrCode,wAmount,wType
		FROM 
			dbo.eSpecialIOUTran iou
		WHERE 
			RIGHT(wTranType,1)='R' 
			AND wAgentCodeIn = @pAgentCodeIn
			AND iou.wReturnType = @pReturnType
			AND ISNULL(wIsVoid,'N')!= 'Y') iouRO ON iour.wRefNo = iouRO.wRefNo AND iour.wCurDateTime >= iouro.wCurDateTime AND iour.wCurrCode = iouro.wCurrCode
	GROUP BY iour.wDate,iour.wCurDateTime,iour.wRefNo,wTranType,wReturnType,iour.wCurrCode,iour.wAmount,iour.wPenaltyRtnAmount
	)iour INNER JOIN 
		dbo.eSpecialIOUTran iou ON iou.wRefNo = iour.wRefNo AND RIGHT(iou.wTranType,1)='O'
 )
 SELECT * FROM cteIOU 
 ORDER BY wCurDateTime DESC 
 --OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
 --FETCH NEXT @pPageSize ROWS ONLY
 --       OPTION  ( RECOMPILE )
END