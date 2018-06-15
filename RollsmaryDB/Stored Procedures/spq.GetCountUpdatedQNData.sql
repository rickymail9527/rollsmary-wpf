SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedQNData] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SELECT COUNT(*) AS wCount,
           eq.wCompNo,
           MAX(eq.wUpdDt) AS wUpdDt
    FROM dbo.eQNData eq WITH (NOLOCK)
    WHERE eq.wUpdDt > @pLatestUpdateTime
    GROUP BY eq.wCompNo;
END;
GO
