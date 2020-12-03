SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentContract] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  ac_t.RowID ,
                ac_t.wDocumentRid ,
                ac_t.wAgentCodeIn ,
                ac_t.wContractType ,
                ac_t.wAccompaniedBy ,
                ac_t.wCompleteDt ,
                ac_t.wStatus ,
                ac_t.wCrtBy ,
                ac_t.wCrtDt ,
                ac_t.wUpdBy ,
                ac_t.wUpdDt ,
                'N' AS RecordState
        FROM    dbo.mAgentContract ac_t
        WHERE   @pRowID = ac_t.RowID;                                                 
    END;
GO
