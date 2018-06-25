SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUWarn]
AS
SELECT
    eiw.RowID,
    eiw.wDate,
    eiw.wReportType,
    eiw.wRecType,
    eiw.wAgentCodeIn,
    eiw.wShowOverDue,
    eiw.wShowSubLevel,
    eiw.wOverDueDays,
    eiw.wMessage,
    eiw.wSendDateTime,
    eiw.wStatus,
    eiw.wUpdBy,
    eiw.wUpdDt,
    eiw.wNeedNotSend,
    eiw.wMType
FROM [RollsMary].[dbo].eIOUWarn AS eiw
WHERE 1 = 0;








GO
