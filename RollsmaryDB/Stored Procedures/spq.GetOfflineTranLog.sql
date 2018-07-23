SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranLog] ( @pRowID BIGINT )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SELECT  RowID ,
                wTranRID ,
                wStatus ,
                wStartDateTime ,
                wEndDateTime ,
                wRemark ,
			 'N' AS RecordState
        FROM    dbo.eOfflineTranLog
        WHERE   RowID = @pRowID;
    END;
GO
