SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SC_GetTelRequest] ( @pKey VARCHAR(200) )
AS
    SET NOCOUNT ON;
	
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT  tr.RowID,
			tr.wAgentCodeIn,
            tr.wKey,
            tr.wType,
            tr.wTelExt_In,
			tr.wTelExt_Out,
            tr.wTelNo,
            tr.wHasIVR,
            tr.wDuration,
			tr.wStatus,
            tr.wCrtDt,
            tr.wUpdDt
    FROM    [dbo].[eTelRequest] tr
    WHERE   wKey = @pKey;

    RETURN 0;

GO
