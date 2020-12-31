SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineIouSummary]
(

	--exec spqGetVLineIouSummary 'VE66' 
	--exec spqGetVLineIouSummary '' , 10, 1

	@pAgentCode			AS nvarchar(20) = '',
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1
	
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFirstRow	AS int,
			@dLastRow	AS int;
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END

	SELECT @dFirstRow = (@pPageNo -1)*@pPageSize +1,
			@dLastRow = @pPageNo * @pPageSize;

	SET @pAgentCode = ISNULL(@pAgentCode,'');
	/*Code for ready  write*/

	--SELECT @pAgentCode AS wAgentCode, '' as wCompNo, 0 As wIouAmount,1 AS wRecordCount;


	WITH tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY v.wAgentCodeIn,v.wCompNo) AS wRowNum, v.*
		FROM(
		SELECT ag.wAgentCodeIn
		,ag.wAgentCode AS wAgentCode
		,iou.wCompNo
		,SUM(isnull(iou.wAmountHKD - iou.wTotSetAmtHKD, 0)) AS wAmountHKD
	FROM (
		SELECT wAgentCodeIn
		, wAgentCode
		FROM mAgent
		WHERE (wAgentCode = @pAgentCode OR wAgentCode_Old = @pAgentCode OR @pAgentCode = '')
			AND wStatus = 'A'
			AND wLineGrp = 'V'
		) AS ag
	LEFT JOIN eIOUTran AS iou
		ON ag.wAgentCodeIn = iou.wAgentCodeIn
	WHERE iou.wStatus = 'O'
		AND ISNULL(iou.wIsVoid, '') != 'Y'
		AND RIGHT(iou.wTranType, 1) = 'O'
	--Count not close / not void / not return
	GROUP BY ag.wAgentCodeIn
		,ag.wAgentCode
		,iou.wCompNo) as v),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult)
		SELECT * FROM tResult, tCount
		WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum;
END
GO
