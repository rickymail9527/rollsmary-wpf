SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranBatchLst] ( @pRowID BIGINT )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pRowID = ISNULL(@pRowID, 0);

    -- Insert statements for procedure here
        WITH    cteData
                  AS ( SELECT   RowID ,
                                wStatus ,
                                wOfflineDateTime ,
                                wStartSyncDateTime ,
                                wLastSyncDateTime
                       FROM     dbo.eOfflineTranBatch
                       WHERE    wStatus = 'O'
                                AND RowID > @pRowID
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.RowID;
    END;
GO
