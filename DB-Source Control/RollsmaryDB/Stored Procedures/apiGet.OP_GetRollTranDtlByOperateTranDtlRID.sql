SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[OP_GetRollTranDtlByOperateTranDtlRID](
/*
	版面:	營運管理Dtl
	Remark: 用於初始化數據, @NewData function

	
*/
	--@pOperateTranDtlRID BIGINT = 0   
	@pOperateTranRefNo VARCHAR(20) --R#40048 2017-11-20 顯示整張單的加彩明細
)
AS
BEGIN
	SET NOCOUNT ON;
	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wDailyBal, wMthBal, wRollDateTime, wRemark, wSetType from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wDailyBal, wMthBal, wRollDateTime, wRemark, wSetType from dbo.eRollTranDtl WITH (nolock)
	),
	cteOperateGameSite AS(
		SELECT wTranNo
		FROM dbo.eRollTranDtlOperate 
		WHERE wOperateTranRefNo = @pOperateTranRefNo
	),cteRollTranDtl AS(
		SELECT
			rtd.RowID, a.wAgentCode_Display, rtd.wDailyBal, rtd.wMthBal, rtd.wRollDateTime, rtd.wRemark,
			rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt,
			rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt,
			rtdrCIO.wRollRatio AS wCIOURatioAmt
		FROM  
		    cteAllRollTranDtl AS rtd WITH (nolock) LEFT OUTER JOIN
			cteAllRollTran AS rt WITH (nolock) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
			dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
			dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
			dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
			dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' INNER JOIN
			cteOperateGameSite AS p ON p.wTranNo = rtd.wTranNo
		WHERE rtd.wSetType = 'KEY'
	)

	SELECT RowID, wAgentCode_Display, wDailyBal, wMthBal, wRollDateTime, wRemark, wCashAmt, wCapitalAmt, wIOUAmt,
	       wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt
    FROM cteRollTranDtl
END

GO
