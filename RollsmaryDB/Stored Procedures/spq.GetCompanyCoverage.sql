SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	CREATE PROCEDURE [spq].[GetCompanyCoverage]
		@pRowID BIGINT
	AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT cc_t.RowID, cc_t.wCompNo, cc_t.wName, cc_t.wRadius, cc_t.wLatitude, cc_t.wLongitude, cc_t.wStatus, cc_t.wUpdDt, cc_t.wUpdBy, 'N' AS RecordState  FROM dbo.mCompanyCoverage cc_t
		WHERE @pRowID = cc_t.RowID                                                 
    END;
GO
