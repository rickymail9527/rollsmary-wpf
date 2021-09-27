SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetTranCheckOut]
AS
SELECT
	  ttco.RowID,
      ttco.wCompNo,
      ttco.wCageCodeIn,
      ttco.wCurDateTime,
      ttco.wSessionID,
      ttco.wSeqNo,
      ttco.wCapital,
      ttco.wCapital_C,
      ttco.wCapital_S,
      ttco.wCapital_I,
      ttco.wCapital_CI,
      ttco.wCapital_MI,
      ttco.wRolling,
      ttco.wTableCheckOutAmt,
      ttco.wWinLoss,
      ttco.wTips,
      ttco.wPropsChipRollTranRid,
      ttco.wFundInAmt,
      ttco.wWithdrawal_Capital,
      ttco.wWithdrawal_Win,
      ttco.wIsExit
FROM [RollsMary].[dbo].[eTelebetTranCheckOut] AS ttco
WHERE 1 = 0;









GO
