


CREATE PROCEDURE [apiGet].[OP_GetRollTranDtlByOperateTranDtlRID](
/*
	版面:	營運管理Dtl
	Remark: 用於初始化數據, @NewData function

	
*/
	@pOperateTranDtlRID BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteOperateGameSite AS(
		SELECT wTranNo
		FROM dbo.eRollTranDtlOperate
		WHERE wOperateTranDtlRID = @pOperateTranDtlRID
	),cteRollTranDtl AS(
		SELECT
			rtd.RowID, a.wAgentCode_Display, rtd.wDailyBal, rtd.wMthBal, rtd.wRollDateTime, rtd.wRemark,
			rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt,
			rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt,
			rtdrCIO.wRollRatio AS wCIOURatioAmt
		FROM  
		    dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
			dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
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