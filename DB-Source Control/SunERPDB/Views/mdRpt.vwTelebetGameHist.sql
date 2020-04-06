SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [mdRpt].[vwTelebetGameHist]
AS


	SELECT RowID,
		CompNo,
		CageCodeIn,
		AdmissionID,
		TranTypeCd,
		TranDateTime,
		PitDate,
		PitYear,
		PitMonth,
		BetAmt,
		BetResult,
		WinlossAmt,
		CashChipAmt,
		NNChipAmt,
		RecStatus,
		ImportRID,
		FundInRID,
		HasSeat,
		UpdBy,
		UpdDT,
		SwitchZoneCount
     FROM dbo.TelebetGameHist AS tgh
GO
