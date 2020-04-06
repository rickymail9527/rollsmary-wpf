SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOfflineTranDtlMapping] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  otdm_t.RowID ,
                otdm_t.wHeadTranDtlRID ,
				otdm_t.wTailTranDtlRID ,
                otdm_t.wTableName ,
                otdm_t.wOfflineRID ,
                otdm_t.wMappingStr ,
                otdm_t.wOnlineRID ,
				otdm_t.wIsDeleted ,
                'N' AS RecordState
        FROM    dbo.eOfflineTranDtlMapping otdm_t
        WHERE   @pRowID = otdm_t.RowID;                                                 
    END;
GO
