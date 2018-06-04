SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTransferCentre]
AS
SELECT
	  tc.wGuid,
      tc.wCompNo,
      tc.wCageCodeIn,
      tc.wCounter,
      tc.wShiftDate,
      tc.wShift,
      tc.wUsrLineGrp,
      tc.wUpdBy,
      tc.wAuthBy,
      tc.wUpdDt,
      tc.wRemark,
      tc.wRollBackGuid,
      tc.wRollBackUpdBy,
      tc.wRollBackAuthBy,
      tc.wRollBackUpdDt,
      tc.wRollBackRemark,
      tc.wSMSRemark,
      tc.wCanVoid,
      tc.wType
FROM [RollsMary].[dbo].[eTransferCentre] AS tc
WHERE 1 = 0;









GO
