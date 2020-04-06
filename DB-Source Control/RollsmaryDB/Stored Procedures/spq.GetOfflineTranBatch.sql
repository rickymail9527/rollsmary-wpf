SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranBatch] ( @pRowID BIGINT )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

    -- Insert statements for procedure here
        SELECT  RowID ,
                wStatus ,
                wOfflineDateTime ,
                wStartSyncDateTime ,
			 wLastSyncDateTime ,
			 'N' AS RecordState
        FROM    dbo.eOfflineTranBatch
        WHERE   RowID = @pRowID;
    END;
GO
