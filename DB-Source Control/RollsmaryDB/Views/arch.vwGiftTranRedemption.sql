SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwGiftTranRedemption]
AS
SELECT
    egtr.RowID,
    egtr.wCurDateTime,
    egtr.wAgentCodeIn,
    egtr.wEventDtlRid,
    egtr.wGiftRid,
    egtr.wValue,
    egtr.wUpdBy,
    egtr.wUpdDt,
    egtr.wIsVoid
FROM [RollsMary].[dbo].eGiftTranRedemption AS egtr
WHERE 1 = 0;








GO
