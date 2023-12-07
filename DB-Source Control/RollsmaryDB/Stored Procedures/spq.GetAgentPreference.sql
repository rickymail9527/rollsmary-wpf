SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentPreference] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		
        SELECT  ap_t.RowID ,
                ap_t.wRefTable ,
                ap_t.wRefRid ,
                ap_t.wPreferenceCd ,
                ap_t.wValue ,
                ap_t.wStatus ,
                ap_t.wCrtDt ,
                ap_t.wCrtBy ,
                ap_t.wUpdDt ,
                ap_t.wUpdBy ,
                'N' AS RecordState
        FROM    dbo.mAgentPreference ap_t
        WHERE   @pRowID = ap_t.RowID;                                                 
    END;
GO
