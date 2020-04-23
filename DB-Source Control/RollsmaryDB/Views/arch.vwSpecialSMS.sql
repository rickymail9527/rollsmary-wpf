SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSpecialSMS]
AS
SELECT
	  ss.RowID,
      ss.wDate,
      ss.wSMSType,
      ss.wSMSGrp,
      ss.wUserType,
      ss.wAgentCodeIn,
      ss.wMessage,
      ss.wSendDateTime,
      ss.wStatus,
      ss.wUpdBy,
      ss.wUpdDt,
      ss.wCurrDateTime
FROM [RollsMary].[dbo].[eSpecialSMS] AS ss
WHERE 1 = 0;









GO
