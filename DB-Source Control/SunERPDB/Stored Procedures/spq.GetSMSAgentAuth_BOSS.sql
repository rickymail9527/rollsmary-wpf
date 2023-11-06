SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetSMSAgentAuth_BOSS]
(
    @pReferRid     BIGINT,
    @pAuthIdentity VARCHAR(10) = '',
    @pType         VARCHAR(10) -- PLACE / FOREIGN
)
AS
BEGIN
    DECLARE @sAgentCodeIn VARCHAR(14),
            @sRtn INT = 0,
            @sIsPatron CHAR(1);

    ;WITH cteAllRollTran AS
    (
        SELECT RowID,
               wAgentCodeIn,
               wTranNo
        FROM RollsMary.arch.vwRollTran WITH (NOLOCK)
        UNION ALL
        SELECT RowID,
               wAgentCodeIn,
               wTranNo
        FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
    ),
          cteAllCustWinLossTran AS
    (
        SELECT ecwlt.RowID,
               ecwlt.RollTranNo
        FROM dbo.PitTran AS ecwlt WITH (NOLOCK)
    ),
          cteAllForeignTranDtl AS
    (
        SELECT eft.RowID,
               eft.wAgentCodeIn
        FROM RollsMary.dbo.eForeignTranDtl AS eft WITH (NOLOCK)
        UNION ALL
        SELECT vft.RowID,
               vft.wAgentCodeIn
        FROM RollsMary.arch.vwForeignTranDtl AS vft WITH (NOLOCK)
    ),
          cteAllTran AS
    (
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM cteAllCustWinLossTran        AS cwt
        INNER JOIN cteAllRollTran         AS rt
            ON cwt.RollTranNo = rt.wTranNo
        INNER JOIN RollsMary.dbo.mAgent   AS a
            ON rt.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE cwt.RowID = @pReferRid
              AND @pType = 'PLACE'
        UNION ALL
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM cteAllForeignTranDtl         AS cwt
        INNER JOIN RollsMary.dbo.mAgent   AS a
            ON cwt.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE cwt.RowID = @pReferRid
              AND @pType = 'FOREIGN'
        UNION ALL
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM RollsMary.dbo.eTrip          AS et
        INNER JOIN RollsMary.dbo.mAgent   AS a
            ON et.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE et.RowID = @pReferRid
              AND @pType = 'TRIP'
        UNION ALL
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM RollsMary.dbo.eMDContactNotes AS emcn
        INNER JOIN RollsMary.dbo.eRollTran AS ert
            ON ert.wTranNo = emcn.wRollTranNo
        INNER JOIN RollsMary.dbo.mAgent    AS a
            ON ert.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt  AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE emcn.RowID = @pReferRid
              AND @pType = 'MDCONTACT'
        UNION ALL
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM RollsMary.dbo.eRollTran      AS ert
        INNER JOIN RollsMary.dbo.mAgent   AS a
            ON ert.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE ert.RowID = @pReferRid
              AND @pType = 'ROLLTRAN'
		UNION ALL
        SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM RollsMary.dbo.mAgent   AS a
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE a.RowID = @pReferRid
              AND @pType = 'AGENT'
		UNION ALL
		SELECT TOP 1
               a.wAgentCodeIn,
               mae.wIsPatron
        FROM dbo.TelebetTranDtl AS ttd
		INNER JOIN dbo.TelebetTran AS tt ON tt.AdmissionID = ttd.AdmissionID
        INNER JOIN RollsMary.dbo.mAgent   AS a
            ON tt.AgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentExt AS mae
            ON mae.wAgentCodeIn = a.wAgentCodeIn
        WHERE ttd.RowID = @pReferRid
              AND @pType = 'MTB'
    )
    SELECT @sAgentCodeIn = cteAllTran.wAgentCodeIn,
           @sIsPatron    = cteAllTran.wIsPatron
    FROM cteAllTran;

    SELECT ma.wAgentCodeIn  AS AgentCodeIn,
           ma.wCName        AS CName,
           ma.wEName        AS EName,
           ma.wAuthIdentity AS AuthIdentity,
           ma.wNickName     AS NickName,
		   ma.wBirthDate	AS BirthDate,
		   ma.wIDNo			AS IDNo
    FROM RollsMary.dbo.mAgent AS ma
    WHERE (
              ma.wUpLvlAgentCodeIn = @sAgentCodeIn
              AND ma.wType = 'AUTH'
              AND ma.wAuthIdentity = @pAuthIdentity
              AND (@sIsPatron = 'Y' OR @pAuthIdentity <> 'MDOSS')
          )
          AND ma.wStatus = 'A';
END;

GO
