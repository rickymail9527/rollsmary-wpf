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

;WITH cteAllIOUTran AS (
    SELECT wAgentCodeIn, wRefNo, wDate, wAmount, wTranType, wStatus, wLastSettleDate, wTotSetAmt FROM dbo.eIOUTran AS eit WITH (NOLOCK)
    UNION ALL
    SELECT wAgentCodeIn, wRefNo, wDate, wAmount, wTranType, wStatus, wLastSettleDate, wTotSetAmt FROM arch.vwIOUTran AS vit WITH (NOLOCK)
),
cteIOUR AS (
	SELECT 
    	iou.wAgentCodeIn, iou.wRefNo, MAX(iou.wDate) AS wLastSettleDate, SUM(iou.wAmount) AS wAmountRtn
	FROM
    	cteAllIOUTran iou
    WHERE
    	RIGHT(iou.wTranType, 1) = 'R'
    GROUP BY
    	iou.wAgentCodeIn, iou.wRefNo
)

SELECT
	iou.wStatus, iou.wAmount, iou.wLastSettleDate, iou.wTotSetAmt, iou.*
FROM
	cteAllIOUTran iou
INNER JOIN
	cteIOUR iouR ON iou.wRefNo = iouR.wRefNo AND iou.wAgentCodeIn = iouR.wAgentCodeIn
WHERE
	RIGHT(iou.wTranType, 1) = 'O'
AND
	iou.wStatus != 'C'
AND
	(iou.wAmount = ISNULL(iouR.wAmountRtn, 0))

IF @pIsGoUpdate = 'Y' BEGIN
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
    
    ;WITH cteAllIOUTran AS (
	   SELECT wAgentCodeIn, wRefNo, wDate, wAmount, wTranType, wStatus, wLastSettleDate, wTotSetAmt FROM dbo.eIOUTran AS eit WITH (NOLOCK)
	   UNION ALL
	   SELECT wAgentCodeIn, wRefNo, wDate, wAmount, wTranType, wStatus, wLastSettleDate, wTotSetAmt FROM arch.vwIOUTran AS vit WITH (NOLOCK)
    ),
    cteIOUR AS (
		SELECT 
    		iou.wAgentCodeIn, iou.wRefNo, MAX(iou.wDate) AS wLastSettleDate, SUM(iou.wAmount) AS wAmountRtn
		FROM
    		cteAllIOUTran iou 
	    WHERE
    		RIGHT(iou.wTranType, 1) = 'R'
	    GROUP BY
    		iou.wAgentCodeIn, iou.wRefNo
	)

	UPDATE
		iou
	SET
		iou.wStatus = 'C',
	    iou.wLastSettleDate = iouR.wLastSettleDate,
        iou.wTotSetAmt = ISNULL(iouR.wAmountRtn, 0)
	FROM
		cteAllIOUTran iou
	LEFT JOIN
		cteIOUR iouR ON iou.wRefNo = iouR.wRefNo AND iou.wAgentCodeIn = iouR.wAgentCodeIn
	WHERE
		RIGHT(iou.wTranType, 1) = 'O'
	AND
		iou.wStatus != 'C'
	AND
		(iou.wAmount = ISNULL(iouR.wAmountRtn, 0))
END


END


GO
