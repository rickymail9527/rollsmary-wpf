SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTripList_ByAgent]
(
/*取得行程   版面：系統->行程管理
   EXEC  [spq].[GetTripLst] '','','','O',1,30
*/	@pAgentCodeIn  VARCHAR(14),
	@pLocationGrp  VARCHAR(15),  --Location Grp
	@pDateTime	DATETIME2
)
AS
    BEGIN
        SET NOCOUNT ON;	 
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        
		SELECT et.RowID, et.wTripTitle, et.wStartDateTime,et.wEndDateTime,et.wType, et.wLocationGrp
		FROM dbo.eTrip et
		WHERE 
			et.wAgentCodeIn = @pAgentCodeIn
		AND 
			(@pLocationGrp = et.wLocationGrp OR @pLocationGrp = '')
		AND 
			@pDateTime >= et.wStartDateTime AND @pDateTime <= et.wEndDateTime
	END;

GO
