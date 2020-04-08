SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetRollTranDtlByTranV2] (
	@pTranNo VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		ertd.wRollDateTime, 
		ertdr.wRollTypeCode, 
		ISNULL(eit.wRollSource, '') AS wRollSource,
		ert.wRefNoBPlay, 
		ISNULL(eit.wAmount, 0) AS wIOUAmt,
		ISNULL(eit.wAmount, 0) - ISNULL(eit.wTotSetAmt, 0) AS wIOUOutStandingAmt,
		ertdr.wRollRatio AS wRollingKey, 
		ertd.wDailyBal, 
		ertd.wMthBal,
		ert.wAgentStaffName,
        ertd.wRemark
	FROM RollsMary.dbo.eRollTranDtl ertd
	INNER JOIN RollsMary.dbo.eRollTran ert
		ON ert.wTranNo = ertd.wTranNo
	LEFT JOIN RollsMary.dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
	INNER JOIN RollsMary.dbo.eRollTranDtlRatio ertdr
		ON ertdr.wReferRID = ertd.RowID
	LEFT JOIN RollsMary.dbo.eIOUTran eit
		ON eit.wRefNo = ertdi.wIOURefNo
	--INNER JOIN dbo.eCustWinLossTran ecwlt
	--	ON ecwlt.wRollTranNo = ertd.wTranNo
	WHERE ertd.wTranNo = @pTranNo
	AND ertd.wSetType = 'KEY'
	AND ertdr.wRollRatio > 0
	ORDER BY ertd.wRollDateTime DESC, ertdr.wRollTypeCode

END

GO
