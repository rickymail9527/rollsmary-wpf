CREATE PROCEDURE [spq].[GetTelRequest] ( @pKey VARCHAR(200) )
AS
    SET NOCOUNT ON;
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