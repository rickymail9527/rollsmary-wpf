SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlCase]
AS
SELECT
    eccc.RowID,
    eccc.wAgentCodeIn,
    eccc.wCageCodeIn,
    eccc.wCurDateTime,
    eccc.wCloseDateTime,
    eccc.wRefNo,
    eccc.wStatus
FROM [RollsMary].[dbo].eCreditControlCase AS eccc
WHERE 1 = 0;








GO
