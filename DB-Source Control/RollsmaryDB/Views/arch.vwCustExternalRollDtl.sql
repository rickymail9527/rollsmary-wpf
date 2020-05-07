SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustExternalRollDtl]
AS
SELECT
    ecerd.RowID,
    ecerd.wCustExternalRollRid,
    ecerd.wCurDateTime,
    ecerd.wType,
    ecerd.wAmount,
    ecerd.wSysStatus,
    ecerd.wResponseStatus,
    ecerd.wHoldRefNo,
    ecerd.wUpdBy,
    ecerd.wUpdDt
FROM [RollsMary].[dbo].eCustExternalRollDtl AS ecerd
WHERE 1 = 0;








GO
