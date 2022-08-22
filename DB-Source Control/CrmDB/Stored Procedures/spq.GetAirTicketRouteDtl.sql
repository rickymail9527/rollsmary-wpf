SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAirTicketRouteDtl] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  atrd_t.RowID ,
                atrd_t.wType ,
                atrd_t.wTypeRid ,
                atrd_t.wPNRNo ,
                atrd_t.wLine ,
                atrd_t.wFlightType ,
                atrd_t.wAirline ,
                atrd_t.wClassCd ,
                atrd_t.wIsReturn ,
                atrd_t.wDepartFlightNo ,
                atrd_t.wDepartureAirportRid ,
                atrd_t.wArrivalAirportRid ,
                atrd_t.wDepartureTerminal ,
                atrd_t.wArrivalTerminal ,
                atrd_t.wTakeOffDt ,
                atrd_t.wArrivalDt ,
                atrd_t.wStatus ,
                atrd_t.wCrtDt ,
                atrd_t.wCrtBy ,
                atrd_t.wUpdDt ,
                atrd_t.wUpdBy
        FROM    dbo.eAirTicketRouteDtl atrd_t
        WHERE   @pRowID = atrd_t.RowID;                                                 
    END;

GO
