SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTran] ( @pRowID BIGINT )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SELECT  RowID ,
                wCompNo ,
                wCageCodeIn ,
                wCurDateTime ,
                wBatchID ,
                wType ,
                wStatus ,
                wGuid ,
			 wIsCompletedTran,
			 'N' AS RecordState
        FROM    dbo.eOfflineTran
        WHERE   RowID = @pRowID;
    END;
GO
