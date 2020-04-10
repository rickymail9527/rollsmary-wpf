SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentJunket]
AS
SELECT
    eaj.RowID,
    eaj.wCompNo,
    eaj.wAgentCodeIn,
    eaj.wJunketID,
    eaj.wJoinDate,
    eaj.wCredit,
    eaj.wCapital,
    eaj.wMthInterest,
    eaj.wTerminateDate,
    eaj.wStatus,
    eaj.wUpdBy,
    eaj.wUpdDt
FROM [RollsMary].[dbo].eAgentJunket AS eaj
WHERE 1 = 0;








GO
