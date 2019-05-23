SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlBookmark]
AS
SELECT
    eccb.RowID,
    eccb.wCompNo,
    eccb.wCageCodeIn,
    eccb.wCurDateTime,
    eccb.wDate,
    eccb.wShift,
    eccb.wPeriodCodeIn,
    eccb.wType,
    eccb.wAgentCodeIn,
    eccb.wRefNo,
    eccb.wBookmarkStaff,
    eccb.wBookmarkTeam,
    eccb.wRemark,
    eccb.wActive,
    eccb.wUpdBy,
    eccb.wUpdDt
FROM [RollsMary].[dbo].eCreditControlBookmark AS eccb
WHERE 1 = 0;








GO
