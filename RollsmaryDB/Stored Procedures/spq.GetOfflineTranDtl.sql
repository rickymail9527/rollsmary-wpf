SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranDtl] ( @pRowID BIGINT )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SELECT  RowID ,
                wTranRID ,
                wType ,
			 wParams ,
			 wParamsUpdate ,
                wSeq ,
                wStatus ,
                wRemark ,
			 'N' AS RecordState
        FROM    dbo.eOfflineTranDtl
        WHERE   RowID = @pRowID;
    END;
GO
