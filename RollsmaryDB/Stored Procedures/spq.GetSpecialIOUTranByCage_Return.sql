SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTranByCage_Return]
(
	/*貸款管理-->MarkerDtl-->還款記錄 */
	@pCageCodeIn varchar(14),
	@pTranType varchar(50),
	@pRefNo varchar(15),
	@pLineGrp nvarchar(10),

	@pSort			varchar(20),
	@pPageNum		int,
	@pPageSize		int
)
AS
BEGIN
	DECLARE @dTranType varchar(50);

	SET @pRefNo = ISNULL(@pRefNo, '');
	SET @pLineGrp = ISNULL(@pLineGrp, '');
	SET @pTranType = ISNULL(@pTranType, '');
	SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

	SET @dTranType = REPLACE(@pTranType, 'O', 'R');
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCurrCode, wIsVoid, wAmountHKD, wAmount, wFxRate, wPenaltyRtnAmount, wReturnType, wCurDateTime, wRemark,
		wCompNo, wCageCodeIn, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wRefNo, wDate,wSysRemark, wGuid, wUpdBy
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCurrCode, wIsVoid, wAmountHKD, wAmount, wFxRate, wPenaltyRtnAmount, wReturnType, wCurDateTime, wRemark,
		wCompNo, wCageCodeIn, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wRefNo, wDate,wSysRemark, wGuid, wUpdBy 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	), tResult AS (
		SELECT iou.RowID,iou.wCurrCode,iou.wIsVoid, iou.wAmountHKD,iou.wAmount,iou.wFxRate, iou.wPenaltyRtnAmount, iou.wReturnType, iou.wCurDateTime, iou.wRemark, m.wCName AS wCompCName, u.wCName AS wUserName, iou.wCompNo
			,iou.wCageCodeIn, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wRefNo, iou.wDate,iou.wSysRemark,iou.wGuid, mc.wCName AS wCageCName
			FROM cteAllSpecialIOUTran AS iou
				LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID
				LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn
				LEFT OUTER JOIN dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo
				LEFT OUTER JOIN dbo.mCage AS mc WITH (NOLOCK) ON mc.wCageCodeIn = iou.wCageCodeIn
		WHERE (a.wLineGrp = @pLineGrp OR @pLineGrp = '')
			  AND (iou.wCageCodeIn = @pCageCodeIn OR @pCageCodeIn = '')
			  AND (iou.wTranType = @dTranType OR @pTranType = '')
			  AND (iou.wRefNo = @pRefNo OR @pRefNo = '')
			  AND (iou.wTranType LIKE '%R' OR @pRefNo = '')
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wDate DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END

GO
