SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzUpdateIOUStatusAndLastSettleDate]
(
	@pIsGoUpdate		VARCHAR(1) = 'N'
)
AS
BEGIN
SET NOCOUNT ON;

;WITH cteIOUR AS (
	SELECT 
    	wAgentCodeIn, wRefNo, MAX(wDate) AS wLastSettleDate, SUM(wAmount) AS wAmountRtn
	FROM
    	eIOUTran iou WITH (NOLOCK)
    WHERE
    	RIGHT(iou.wTranType, 1) = 'R'
    GROUP BY
    	wAgentCodeIn, wRefNo
)

SELECT
	iou.wStatus, iou.wAmount, iou.wLastSettleDate, iou.wTotSetAmt, iou.*
FROM
	eIOUTran iou
INNER JOIN
	cteIOUR iouR ON iou.wRefNo = iouR.wRefNo AND iou.wAGentCOdeIn = iouR.wAgentCodeIn
WHERE
	RIGHT(iou.wTranType, 1) = 'O'
AND
	iou.wStatus != 'C'
AND
	(iou.wAmount = ISNULL(iour.wAmountRtn, 0))

IF @pIsGoUpdate = 'Y' BEGIN
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
    
    ;WITH cteIOUR AS (
		SELECT 
    		wAgentCodeIn, wRefNo, MAX(wDate) AS wLastSettleDate, SUM(wAmount) AS wAmountRtn
		FROM
    		eIOUTran iou WITH (NOLOCK)
	    WHERE
    		RIGHT(iou.wTranType, 1) = 'R'
	    GROUP BY
    		wAgentCodeIn, wRefNo
	)

	UPDATE
		iou
	SET
		wStatus = 'C',
	    wLastSettleDate = iouR.wLastSettleDate,
        wTotSetAmt = ISNULL(iour.wAmountRtn, 0)
	FROM
		eIOUTran iou
	LEFT JOIN
		cteIOUR iouR ON iou.wRefNo = iouR.wRefNo AND iou.wAgentCodeIn = iouR.wAgentCodeIn
	WHERE
		RIGHT(iou.wTranType, 1) = 'O'
	AND
		iou.wStatus != 'C'
	AND
		(iou.wAmount = ISNULL(iour.wAmountRtn, 0))
END


END

GO
