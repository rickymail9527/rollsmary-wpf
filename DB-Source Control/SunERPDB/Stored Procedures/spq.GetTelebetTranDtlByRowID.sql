SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranDtlByRowID] (
	@pRowId BIGINT
	/*
	exec [spq].[GetTelebetTranDtlByRowID] 30000000010014
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ttd.RowID,
           ttd.AdmissionID,
           ttd.TelbTranVer,
           ttd.CompNo,
           ttd.CageCodeIn,
           ttd.PitDate,
           ttd.PitYear,
           ttd.PitMonth,
           ttd.CrtTimestamp,
           ttd.ActionType,
           ttd.Amount,
           ttd.AmountC,
           ttd.AmountS,
           ttd.AmountI,
           ttd.AmountCI,
           ttd.AmountMI,
           ttd.TotAmount,
           ttd.TotAmountC,
           ttd.TotAmountS,
           ttd.TotAmountI,
           ttd.TotAmountCI,
           ttd.TotAmountMI,
           ttd.WithdrawalCapital,
           ttd.WithdrawalWin,
           ttd.SysStatus,
           ttd.ResponseStatus,
           ttd.UUID,
           ttd.RefRID,
           ttd.UpdBy,
           ttd.UpdDT,
		   ttd.ReservedBy
	FROM dbo.TelebetTranDtl ttd
	WHERE ttd.RowID = @pRowId
END
GO
