SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwEventGift]
AS
SELECT
    eeg.RowID,
    eeg.wCurDateTime,
    eeg.wEventDtlRid,
    eeg.wGiftRid,
    eeg.wValue,
    eeg.wQuantity,
    eeg.wUsedQuantity,
    eeg.wStatus,
    eeg.wIsVoid,
    eeg.wUpdBy,
    eeg.wUpdDt
FROM [RollsMary].[dbo].eEventGift AS eeg
WHERE 1 = 0;








GO
