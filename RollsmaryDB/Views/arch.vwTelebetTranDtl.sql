SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO












CREATE VIEW [arch].[vwTelebetTranDtl]
AS
SELECT
	  ttd.RowID,
      ttd.wCompNo,
      ttd.wCageCodeIn,
      ttd.wTelebetTranRid,
      ttd.wCurDateTime,
      ttd.wType,
      ttd.wAmount,
      ttd.wAmount_C,
      ttd.wAmount_S,
      ttd.wAmount_I,
      ttd.wAmount_CI,
      ttd.wAmount_MI,
      ttd.wSysStatus,
      ttd.wResponseStatus,
      ttd.wHoldRefNo,
      ttd.wBPlayRefNo,
      ttd.wIOUGuid,
      ttd.wGuid,
      ttd.wUpdBy,
      ttd.wUpdDt,
      ttd.wAgentTotCustCurTableBal_HKD,
	  ttd.wAgentTotCustCurTableBal_CNY,
	  ttd.wAgentTotCustCurTableBal_PHP,
      ttd.wWithdrawal_Capital,
      ttd.wWithdrawal_Win,
      ttd.wRefRid,
	  ttd.wCustCurTableBal
FROM [RollsMary].[dbo].[eTelebetTranDtl] AS ttd
WHERE 1 = 0;












GO
