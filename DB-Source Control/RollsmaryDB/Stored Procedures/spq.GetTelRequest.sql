SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelRequest] ( @pKey VARCHAR(200) )
AS
    SET NOCOUNT ON;

	--;WITH cteAllTelRequest AS (
	--	SELECT RowID, wAgentCodeIn, wKey, wType, wTelExt_In, wTelExt_Out, wTelNo, wHasIVR, wDuration , wStatus, wCrtDt, wUpdBy, wUpdDt
	--	FROM dbo.eTelRequest AS etr WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wAgentCodeIn, wKey, wType, wTelExt_In, wTelExt_Out, wTelNo, wHasIVR, wDuration , wStatus, wCrtDt, wUpdBy, wUpdDt 
	--	FROM arch.vwTelRequest AS vtr WITH (nolock)
	--)
    SELECT  tr.RowID,
			tr.wAgentCodeIn,
			tr.wReferrerProfileRid,
            tr.wKey,
            tr.wType,
            tr.wTelExt_In,
			tr.wTelExt_Out,
            tr.wTelNo,
            tr.wHasIVR,
            tr.wDuration,
			tr.wStatus,
            tr.wCrtDt,
			tr.wUpdBy,
            tr.wUpdDt
    FROM    eTelRequest tr
    WHERE   wKey = @pKey;

    RETURN 0;

GO
