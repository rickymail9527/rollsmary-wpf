SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditMarker]
AS
SELECT
    ecm.RowID,
    ecm.wAgentCodeIn,
    ecm.wDate,
    ecm.wCreditAmt,
    ecm.wMarkerAmt,
    ecm.wMarkerExpireAmt,
    ecm.wCheckedAmt
FROM [RollsMary].[dbo].eCreditMarker AS ecm
WHERE 1 = 0;








GO
