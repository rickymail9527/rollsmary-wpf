SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetRollingRequest]
AS
SELECT
	  trr.RowID,
      trr.wCompNo,
      trr.wCageCodeIn,
      trr.wCurDateTime,
      trr.wTranNo,
      trr.wCustomerRid,
      trr.wRollTranRid,
      trr.wChipCode,
      trr.wCurrCode,
      trr.wAmount,
      trr.wStatus,
      trr.wTableDesc,
      trr.wRequestUpdBy,
      trr.wUpdBy,
      trr.wUpdDt
FROM [RollsMary].[dbo].[eTelebetRollingRequest] AS trr
WHERE 1 = 0;









GO
