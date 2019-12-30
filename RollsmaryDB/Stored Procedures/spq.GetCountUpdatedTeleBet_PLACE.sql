SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedTeleBet_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(*) AS wCount,
           m.wCompNo,
           MAX(u.wCName) AS wUpdByName
    FROM mCustomerTelebetLog m WITH (NOLOCK)
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON m.wUpdby = u.RowID
    WHERE wRequestStatus = 'I'
          AND wOperateType = 'PLACE'
          AND m.wUpdDt > @pLatestUpdateTime
    GROUP BY m.wCompNo;
END;
GO
