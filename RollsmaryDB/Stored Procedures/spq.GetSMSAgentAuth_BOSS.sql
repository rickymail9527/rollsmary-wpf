SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentAuth_BOSS] (
    @pReferRid	    BIGINT,
    @pAuthIdentity VARCHAR(10) = '',
    @pType	    VARCHAR(10) -- PLACE / FOREIGN
)
AS
BEGIN
    DECLARE
	   @sAgentCodeIn VARCHAR(14),
	   @sRtn		  INT	   = 0,
	   @sIsPatron	  CHAR(1);

    ;WITH cteAllRollTran AS
    (
	   SELECT RowID, wAgentCodeIn, wTranNo FROM arch.vwRollTran WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wTranNo FROM dbo.eRollTran WITH (NOLOCK)
    ),
		cteAllCustWinLossTran AS
    (
	   SELECT RowID, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK)
    ),
		cteAllForeignTranDtl AS
    (
	   SELECT RowID, wAgentCodeIn FROM dbo.eForeignTranDtl AS eft WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wAgentCodeIn FROM arch.vwForeignTranDtl AS vft WITH (NOLOCK)
    ),
		cteAllTran AS
    (
	   SELECT TOP 1
		  a.wAgentCodeIn,
		  mae.wIsPatron
	   FROM cteAllCustWinLossTran AS cwt
	   INNER JOIN cteAllRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo
	   INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	   WHERE cwt.RowID = @pReferRid
		    AND @pType = 'PLACE'
	   UNION
	   SELECT TOP 1
		  a.wAgentCodeIn,
		  mae.wIsPatron
	   FROM cteAllForeignTranDtl AS cwt
	   INNER JOIN dbo.mAgent AS a ON cwt.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	   WHERE cwt.RowID = @pReferRid
		    AND @pType = 'FOREIGN'
	   UNION
	   SELECT TOP 1
		  a.wAgentCodeIn,
		  mae.wIsPatron
	   FROM dbo.eTrip AS et
	   INNER JOIN dbo.mAgent AS a ON et.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	   WHERE et.RowID = @pReferRid
		    AND @pType = 'TRIP'
	   UNION
	   SELECT TOP 1
		  a.wAgentCodeIn,
		  mae.wIsPatron
	   FROM dbo.eMDContactNotes AS emcn
	   INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = emcn.wRollTranNo
	   INNER JOIN dbo.mAgent AS a ON ert.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	   WHERE emcn.RowID = @pReferRid
		    AND @pType = 'MDCONTACT'
	   UNION
	   SELECT TOP 1
		  a.wAgentCodeIn,
		  mae.wIsPatron
	   FROM dbo.eRollTran AS ert
	   INNER JOIN dbo.mAgent AS a ON ert.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = a.wAgentCodeIn
	   WHERE ert.RowID = @pReferRid
		    AND @pType = 'ROLLTRAN'
    )
    SELECT @sAgentCodeIn = wAgentCodeIn, @sIsPatron = wIsPatron FROM cteAllTran;

    SELECT
	   ma.wAgentCodeIn,
	   ma.wCName,
	   ma.wEName,
	   wAuthIdentity,
	   ma.wNickName
    FROM dbo.mAgent ma
    WHERE (   ma.wUpLvlAgentCodeIn = @sAgentCodeIn
		    AND ma.wType = 'AUTH'
		    AND ma.wAuthIdentity = @pAuthIdentity
		    AND @sIsPatron = 'Y'
		)
		AND ma.wStatus = 'A';
END;

GO
