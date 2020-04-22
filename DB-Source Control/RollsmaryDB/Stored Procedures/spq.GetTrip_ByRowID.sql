SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	CREATE PROCEDURE [spq].[GetTrip_ByRowID]
	(
	/*
		版面：行程管理Dtl
		
		EXEC 	[spq].[GetTrip_ByRowID]	10000000010010
	*/
		@pRowID BIGINT
	)
	AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
		;WITH cteAllTrip AS (
			SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, wCreateDateTime, wCreateBy, wUpdBy, wUpdDt FROM dbo.eTrip AS etd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTripTitle, wLocationGrp, wStartDateTime, wEndDateTime, wRemark, wType, wTripType, wStatus, wCreateDateTime, wCreateBy, wUpdBy, wUpdDt FROM arch.vwTrip AS vtd WITH (nolock)
		)
        SELECT t.RowID, t.wAgentCodeIn, t.wTripTitle, t.wLocationGrp, t.wStartDateTime, t.wEndDateTime, t.wRemark, t.wType, t.wTripType, t.wStatus, t.wCreateDateTime, t.wCreateBy, t.wUpdBy, t.wUpdDt, 
			u.wCName AS wUpdByCName,'N' AS RecordState  
			FROM cteAllTrip t  LEFT OUTER JOIN
				 dbo.mUsr  u WITH(NOLOCK) ON t.wUpdBy = u.RowID
			WHERE @pRowID = t.RowID;                                               
    END
GO
