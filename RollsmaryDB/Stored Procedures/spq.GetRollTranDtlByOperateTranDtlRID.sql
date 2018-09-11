SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollTranDtlByOperateTranDtlRID](
	@pOperateTranDtlRID BIGINT = 0
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH  cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wDailyBal, wMthBal, wRollDateTime, wRemark, wSetType from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wDailyBal, wMthBal, wRollDateTime, wRemark, wSetType from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlOperate AS (
		SELECT wTranNo, wOperateTranDtlRID FROM dbo.eRollTranDtlOperate AS ertdo
		UNION ALL
		SELECT wTranNo, wOperateTranDtlRID FROM arch.vwRollTranDtlOperate AS vrtdo
     ), cteOperateGameSite AS(
		SELECT wTranNo
		FROM cteAllRollTranDtlOperate
		WHERE wOperateTranDtlRID = @pOperateTranDtlRID
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput FROM arch.vwRollTranDtlRatio AS vrtdr
	), cteRollTranDtl AS(
		SELECT
			rtd.RowID, a.wAgentCode_Display, rtd.wDailyBal, rtd.wMthBal, rtd.wRollDateTime, rtd.wRemark,
			rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt,
			rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt,
			rtdrCIO.wRollRatio AS wCIOURatioAmt
		FROM  
		    cteAllRollTranDtl AS rtd LEFT OUTER JOIN
			cteAllRollTran AS rt WITh (nolock) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
			cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
			cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
			cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
			cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
			dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' INNER JOIN
			cteOperateGameSite AS p ON p.wTranNo = rtd.wTranNo
		WHERE rtd.wSetType = 'KEY'
	)

	SELECT RowID, wAgentCode_Display, wDailyBal, wMthBal, wRollDateTime, wRemark, wCashAmt, wCapitalAmt, wIOUAmt,
	       wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt
    FROM cteRollTranDtl
END
GO
