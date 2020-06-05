SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranSMS]
AS
SELECT
    efts.RowID,
    efts.wDate,
    efts.wSMSType,
    efts.wRecType,
    efts.wAgentCodeIn,
    efts.wForeignTranRID,
    efts.wForeignTranDtlRID,
    efts.wSMSRID,
    efts.wMessage,
    efts.wSendDateTime,
    efts.wStatus,
    efts.wUpdBy,
    efts.wUpdDt,
    efts.wNeedNotSend
FROM [RollsMary].[dbo].eForeignTranSMS AS efts
WHERE 1 = 0;








GO
