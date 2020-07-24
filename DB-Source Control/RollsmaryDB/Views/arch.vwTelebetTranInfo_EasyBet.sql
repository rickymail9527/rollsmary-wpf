SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwTelebetTranInfo_EasyBet]
AS
SELECT
	  ttieb.RowID,
      ttieb.wCompNo,
      ttieb.wCageCodeIn,
      ttieb.wCurDateTime,
      ttieb.wType,
      ttieb.wDate,
      ttieb.wYearMth,
      ttieb.wSessionID,
      ttieb.wSeqNo,
      ttieb.wCapital,
      ttieb.wCapital_C,
      ttieb.wCapital_S,
      ttieb.wCapital_I,
      ttieb.wCapital_CI,
      ttieb.wCapital_MI,
      ttieb.wRolling,
      ttieb.wTableCheckOutAmt,
      ttieb.wWinLoss,
      ttieb.wHasBet,
      ttieb.wHasFundIn,
      ttieb.wTips,
      ttieb.wPropsChipRollTranRid,
	  ttieb.wWithdrawal_Capital,
	  ttieb.wWithdrawal_Win
FROM [RollsMary].[dbo].[eTelebetTranInfo_EasyBet] AS ttieb
WHERE 1 = 0;










GO
