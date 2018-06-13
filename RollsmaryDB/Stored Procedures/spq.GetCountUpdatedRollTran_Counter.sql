SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedRollTran_Counter] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
    WITH cteAllRollTran
    AS (SELECT wCompNo,
               wUpdDt
        FROM arch.vwRollTran WITH (NOLOCK)
        WHERE @sUseArch = 'Y'
        UNION ALL
        SELECT wCompNo,
               wUpdDt
        FROM dbo.eRollTran WITH (NOLOCK))
    SELECT COUNT(*),
           ert.wCompNo,
           '' AS wUpdByName
    --MAX(u.wCName) AS wUpdByName
    FROM cteAllRollTran ert WITH (NOLOCK, INDEX(PI_eRollTran07))
    --LEFT JOIN mUsr u ON ert.wUpdBy = u.RowID
    WHERE ert.wUpdDt > @pLatestUpdateTime
    --AND ert.wStatus = 'O'
    GROUP BY ert.wCompNo;
END;
GO
