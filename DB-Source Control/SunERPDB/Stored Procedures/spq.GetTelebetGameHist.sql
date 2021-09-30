SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetGameHist] @pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT tgh_t.RowID,
		tgh_t.CompNo,
		tgh_t.CageCodeIn,
		tgh_t.AdmissionID,
		tgh_t.TranTypeCd,
		tgh_t.TranDateTime,
		tgh_t.BetAmt,
		tgh_t.BetResult,
		tgh_t.WinlossAmt,
		tgh_t.CashChipAmt,
		tgh_t.NNChipAmt,
		tgh_t.RecStatus,
		tgh_t.ImportRID,
		tgh_t.FundInRID,
		tgh_t.HasSeat,
		tgh_t.UpdBy,
		tgh_t.UpdDT,
		'N' AS RecordState
	FROM dbo.TelebetGameHist tgh_t
	WHERE @pRowID = tgh_t.RowID
END;
GO
