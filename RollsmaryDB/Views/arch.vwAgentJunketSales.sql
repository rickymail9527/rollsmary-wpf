SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentJunketSales]
AS
SELECT
    eajs.RowID,
    eajs.wCompNo,
    eajs.wJunketID,
    eajs.wAgentCodeIn,
    eajs.wYearMth,
    eajs.wRolling,
    eajs.wWinLoss,
    eajs.wUpdBy,
    eajs.wUpdDt
FROM [RollsMary].[dbo].eAgentJunketSales AS eajs
WHERE 1 = 0;








GO
