SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranSMS]
AS
SELECT
    ebpts.RowID,
    ebpts.wDate,
    ebpts.wSMSType,
    ebpts.wRecType,
    ebpts.wAgentCodeIn,
    ebpts.wBPlayTranRID,
    ebpts.wBPlayTranDtlRID,
    ebpts.wSMSRID,
    ebpts.wMessage,
    ebpts.wSendDateTime,
    ebpts.wStatus,
    ebpts.wUpdBy,
    ebpts.wUpdDt,
    ebpts.wNeedNotSend
FROM [RollsMary].[dbo].eBPlayTranSMS AS ebpts
WHERE 1 = 0;








GO
