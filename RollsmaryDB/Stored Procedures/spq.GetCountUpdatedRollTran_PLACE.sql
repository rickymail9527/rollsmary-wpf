SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCountUpdatedRollTran_PLACE] (@pLatestUpdateTime DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(@pLatestUpdateTime);
    WITH cteAllRollTran
    AS (SELECT RowID,
               wTranNo,
               wAgentCodeIn,
               wIsOperateTran,
               wUpdBy,
               wUpdDt
        FROM arch.vwRollTran WITH (NOLOCK)
        WHERE @sUseArch = 'Y'
        UNION ALL
        SELECT RowID,
               wTranNo,
               wAgentCodeIn,
               wIsOperateTran,
               wUpdBy,
               wUpdDt
        FROM dbo.eRollTran WITH (NOLOCK)),
         cteAllRollTranDtl
    AS (SELECT wTranNo,
               wCompNo,
               wSetType
        FROM arch.vwRollTranDtl WITH (NOLOCK)
        WHERE @sUseArch = 'Y'
        UNION ALL
        SELECT wTranNo,
               wCompNo,
               wSetType
        FROM dbo.eRollTranDtl WITH (NOLOCK)),
         cteRollTran
    AS (SELECT RowID,
               wTranNo,
               wAgentCodeIn,
               wIsOperateTran,
               wUpdBy
        FROM cteAllRollTran rt WITH (NOLOCK, INDEX(PI_eRollTran07))
        WHERE rt.wUpdDt > @pLatestUpdateTime)
    SELECT COUNT(*) AS wCount,
           MAX(m.RowID) AS wLastRID,
           a.wLineGrp,
           rtd.wCompNo,
           MAX(u.wCName) AS wUpdByName
    FROM cteRollTran m WITH (NOLOCK)
        LEFT JOIN cteAllRollTranDtl rtd WITH (NOLOCK)
            ON m.wTranNo = rtd.wTranNo
               AND rtd.wSetType = 'KEY'
        LEFT JOIN mAgent a WITH (NOLOCK)
            ON m.wAgentCodeIn = a.wAgentCodeIn
               AND m.wIsOperateTran = 'Y'
        LEFT JOIN mUsr u WITH (NOLOCK)
            ON m.wUpdBy = u.RowID
    GROUP BY a.wLineGrp,
             rtd.wCompNo;
END;
GO
