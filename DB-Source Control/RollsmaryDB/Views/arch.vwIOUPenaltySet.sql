SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUPenaltySet]
AS
SELECT
    eips.RowID,
    eips.wCompNo,
    eips.wCageCodeIn,
    eips.wCurDateTime,
    eips.wAgentCodeIn_Group,
    eips.wAgentCodeIn_Share,
    eips.wCreditDay_Share,
    eips.wPenaltyRate_Share,
    eips.wAgentCodeIn,
    eips.wCreditDay,
    eips.wPenaltyRate,
    eips.wType,
    eips.wStatus,
    eips.wRemark,
    eips.wUpdBy,
    eips.wUpdDt,
    eips.wCurrCode,
    eips.wRollSource
FROM [RollsMary].[dbo].eIOUPenaltySet AS eips
WHERE 1 = 0;








GO
