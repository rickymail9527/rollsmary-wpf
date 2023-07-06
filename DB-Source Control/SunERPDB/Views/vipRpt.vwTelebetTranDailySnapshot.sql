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
	WHERE PitDate >= CONVERT(DATE, DATEADD(MONTH, DATEDIFF(MONTH, 0, DATEADD(MONTH, -6, GETDATE())),0))
GO
