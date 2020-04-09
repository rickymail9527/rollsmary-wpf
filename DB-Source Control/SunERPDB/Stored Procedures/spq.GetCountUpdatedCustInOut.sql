SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetCountUpdatedCustInOut] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS wCount,
           m.wCompNo,
           MAX(u.wCName) AS wUpdByName
    FROM RollsMary.[dbo].[eCustWinLossTran] m WITH (NOLOCK)
        LEFT JOIN RollsMary.dbo.mUsr u WITH (NOLOCK)
            ON m.wUpdBy = u.RowID
    WHERE m.wStatus = 'O'
          AND ISNULL(m.wTableCodeIn, '') <> ''
    GROUP BY m.wCompNo;
END;
GO
