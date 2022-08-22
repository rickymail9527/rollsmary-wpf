SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [vipRpt].[vwTelebetTranDailySnapshot]
AS	
	SELECT AdmissionID,
           CompNo,
           CageCodeIn,
           HasSeat,
           CrtTimestamp,
           PitDate,
           PitYear,
           PitMonth,
           FundInTotal,
           FundIn,
           WithdrawalCapital,
           WithdrawalWin,
           RollingTotal,
           Rolling,
           WinLossTotal,
           WinLoss,
           TableCheckOutAmt,
           BetTotal,
           Bet		
	FROM dbo.TelebetTranDailySnapshot
GO
