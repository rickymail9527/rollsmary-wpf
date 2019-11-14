SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateTranSMS]
AS
SELECT
	  ots.RowID,
      ots.wDate,
      ots.wSMSType,
      ots.wRecType,
      ots.wAgentCodeIn,
      ots.wOperateTranRID,
      ots.wOperateTranDtlRID,
      ots.wMessage,
      ots.wSendDateTime,
      ots.wStatus,
      ots.wUpdBy,
      ots.wUpdDt,
      ots.wNeedNotSend,
      ots.wSMSRID
FROM [RollsMary].[dbo].[eOperateTranSMS] AS ots
WHERE 1 = 0;









GO
