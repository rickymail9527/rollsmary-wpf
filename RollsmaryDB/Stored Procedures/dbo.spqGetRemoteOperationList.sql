SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRemoteOperationList]
(
    @pCompNo INT
)
AS
BEGIN
    SET NOCOUNT ON;
    WITH cteRemoteOperation
        AS (
        SELECT
               wType,
               wCompNo,
               COUNT(*) AS wCount,
			MAX(wUpdDt) as wUpdateDate
        FROM eRemoteOperation
        WHERE wStatus = 'A'
          AND (wCompNo = @pCompNo
            OR @pCompNo = 0)
        GROUP BY
                 wType,
                 wCompNo
        )
        SELECT
               c.wCName,			
               ro.*
        FROM
               cteRemoteOperation ro
               LEFT JOIN mCompany c
               ON ro.wCompNo = c.wCompNo
END



GO
