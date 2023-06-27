SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedTable] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS wCount,
           m.wCompNo,
           MAX(u.wCName) AS wUpdByName,
		   MAX(m.wUpdDt) AS wUpdDt
    FROM eTableTran m WITH (NOLOCK)
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON m.wUpdBy = u.RowID
    WHERE m.wStatus = 'O'
    GROUP BY m.wCompNo;
END;

GO
