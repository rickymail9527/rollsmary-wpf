SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	CREATE PROCEDURE [spq].[GetTripDtl]
		@pRowID BIGINT
	AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		WITH cteAllTripDtl 
		AS (
			SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM dbo.eTripDtl AS etd WITH (nolock)
			UNION ALL
			SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM arch.vwTripDtl AS vtd WITH (nolock)
		)
        SELECT td_t.RowID, td_t.wTripRid, td_t.wTableName, td_t.wTableRid, td_t.wStatus, td_t.wUpdby, td_t.wUpdDt, 'N' AS RecordState  FROM cteAllTripDtl td_t
		WHERE @pRowID = td_t.RowID                                                 
    END;
GO
