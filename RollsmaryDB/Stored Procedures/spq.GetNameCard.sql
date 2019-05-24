SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spq].[GetNameCard]
		@pRowID BIGINT
	AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT 
        	nc_t.RowID, nc_t.wRefTable, nc_t.wRefRid, nc_t.wCountry, nc_t.wCompanyName, nc_t.wTitle, nc_t.wAddress, 
            nc_t.wPhone, nc_t.wEmail, nc_t.wStatus, nc_t.wUpdBy, nc_t.wUpdDt, 'N' AS RecordState  
        FROM 
        	dbo.mNameCard nc_t
		WHERE 
        	@pRowID = nc_t.RowID                                                 
    END;
GO
