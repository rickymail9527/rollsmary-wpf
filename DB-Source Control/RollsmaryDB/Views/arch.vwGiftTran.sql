SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwGiftTran]
AS
SELECT
    egt.RowID,
    egt.wCurDateTime,
    egt.wAgentCodeIn,
    egt.wEventDtlRid,
    egt.wGiftType,
    egt.wGotValue,
    egt.wUsedValue,
    egt.wGiftRid,
    egt.wStatus,
    egt.wUpdDt,
    egt.wLastUpdDt
FROM [RollsMary].[dbo].eGiftTran AS egt
WHERE 1 = 0;








GO
