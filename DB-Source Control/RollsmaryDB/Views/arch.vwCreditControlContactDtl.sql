SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlContactDtl]
AS
SELECT
    ecccd.wContactRID,
    ecccd.wSeqNo,
    ecccd.wLabel,
    ecccd.wRefNo,
    ecccd.wCount,
    ecccd.wContCount,
    ecccd.wUpdBy,
    ecccd.wUpdDt
FROM [RollsMary].[dbo].eCreditControlContactDtl AS ecccd
WHERE 1 = 0;








GO
