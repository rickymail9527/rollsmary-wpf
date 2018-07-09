SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwUsrDepositWithdrawRequest]
AS
SELECT
	  udwr.RowID,
      udwr.wCompNo,
      udwr.wCageCodeIn,
      udwr.wCounter,
      udwr.wTranType,
      udwr.wUsrRid,
      udwr.wRefNo,
      udwr.wOrgDate,
      udwr.wAmount,
      udwr.wCurrCode,
      udwr.wFxRate,
      udwr.wRemark,
      udwr.wStatus,
      udwr.wIsVoid,
      udwr.wCurDateTime,
      udwr.wUpdBy,
      udwr.wUpdDt
FROM [RollsMary].[dbo].[eUsrDepositWithdrawRequest] AS udwr
WHERE 1 = 0;









GO
