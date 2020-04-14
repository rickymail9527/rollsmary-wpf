SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineIouSummary]
(

	--exec spq.GetVLineIouSummary 'VE66', 100,1 
	--exec GetVLineIouSummary '' , 10, 1

	@pAgentCode			AS nvarchar(20) = '',
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1

)
AS
BEGIN
	SET NOCOUNT ON; 
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END;

	SET @pAgentCode = ISNULL(@pAgentCode,'');

	WITH cteVlineAgentOnly AS (
		SELECT 
			wAgentCodeIn, wAgentCode_Old as wAgentCode
		FROM 
			dbo.mAgent
		WHERE 
			(wAgentCode_Old = @pAgentCode OR @pAgentCode = '')
		AND 
			wStatus = 'A'
		AND 
			wLineGrp = 'V'
		AND
			wType = 'AGENT'
	), 
	cteAllIOUTran AS (
		SELECT wCompNo, wCurrCode, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus, wIsVoid, wTranType FROM dbo.eIOUTran AS eit
		UNION ALL
		SELECT wCompNo, wCurrCode, wAmount, wTotSetAmt, wAmountHKD, wTotSetAmtHKD, wAgentCodeIn, wStatus, wIsVoid, wTranType FROM arch.vwIOUTran AS vit
		WHERE
			wStatus = 'O' AND ISNULL(wIsVoid, '') <> 'Y' AND RIGHT(wTranType, 1) = 'O'
	),
	tResult AS (
		SELECT
			ROW_NUMBER() OVER(ORDER BY v.wAgentCodeIn,v.wCompNo) AS wRowNum, v.*
		FROM (
			SELECT 
				ag.wAgentCodeIn
				,ag.wAgentCode AS wAgentCode
				,iou.wCompNo
				,wAmountHKD = SUM(isnull(iou.wAmountHKD - iou.wTotSetAmtHKD, 0))
				,iou.wCurrCode
				,wAmount = SUM(ISNULL(iou.wAmount - iou.wTotSetAmt, 0))
			FROM 
				cteVlineAgentOnly ag
			LEFT JOIN 
				cteAllIOUTran AS iou ON ag.wAgentCodeIn = iou.wAgentCodeIn
			GROUP BY 
				ag.wAgentCodeIn, ag.wAgentCode, iou.wCompNo, iou.wCurrCode
		) as v
	),tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)

	SELECT * FROM tResult, tCount
	ORDER BY wRowNum
	OFFSET (@pPageNo -1) *@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
