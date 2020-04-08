SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedTeleBet_ROLLING] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(*) AS wCount,
           MAX(m.wUpdDt) AS wUpdDt,
           m.wCompNo,
           MAX(u.wCName) AS wUpdByName
    FROM mCustomerTelebetLog m WITH (NOLOCK)
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON m.wUpdby = u.RowID
    WHERE wRequestStatus <> 'F'
          AND m.wOperateType = 'CAGE'
          AND m.wType IN ( 'BUYCHIP', 'BUYCHIPONCE', 'RESERVATION' )
          AND m.wCurDateTime > DATEADD(DAY, -2, GETDATE())
    --AND m.wUpdDt > @pLatestUpdateTime
    GROUP BY m.wCompNo
    ORDER BY MAX(m.wUpdDt) DESC;
END;
GO
