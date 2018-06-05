SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBofoPayTranLog]
AS
SELECT
    ebptl.RowID,
    ebptl.wCurDateTime,
    ebptl.wAgentCodeIn,
    ebptl.wBofoPayTranNo,
    ebptl.wCurrCode,
    ebptl.wAmount
FROM [RollsMary].[dbo].eBofoPayTranLog AS ebptl
WHERE 1 = 0;








GO
