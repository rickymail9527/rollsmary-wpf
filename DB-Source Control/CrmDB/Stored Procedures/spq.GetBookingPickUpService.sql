SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingPickUpService] @pRowID BIGINT
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SELECT  bpus_t.RowID ,
                bpus_t.wBookingRid ,
                bpus_t.wTravelAgencyRid ,
                bpus_t.wOrderNo ,
                bpus_t.wRelatedOrderNo ,
                bpus_t.wDisplayName ,
                bpus_t.wServiceType ,
                bpus_t.wApplyDt ,
                bpus_t.wDriverName ,
                bpus_t.wDriverPhone ,
                bpus_t.wCarNo ,
                bpus_t.wCurrCode ,
                bpus_t.wPaymentMethod ,
                bpus_t.wExpenseAmt ,
                bpus_t.wTotalAmt ,
                bpus_t.wTotalCost ,
                bpus_t.wUnitPrice ,
                bpus_t.wAdditionalExp ,
                bpus_t.wQuantity ,
                bpus_t.wRemark ,
                bpus_t.wUseBlackCard ,
                bpus_t.wStatus ,
                bpus_t.wReceiptNo ,
                bpus_t.wSeqNo ,
                bpus_t.wCrtDt ,
                bpus_t.wCrtBy ,
                bpus_t.wUpdDt ,
                bpus_t.wUpdBy ,
                bpus_t.wFlightNo ,
                bpus_t.wDepartAirport ,
                bpus_t.wDestination ,
                bpus_t.wDepartDt ,
                bpus_t.wArrivalDt ,
                bpus_t.wBookingStatus ,
                bpus_t.wUnqualifiedRid
        FROM    dbo.eBookingPickUpService bpus_t
        WHERE   @pRowID = bpus_t.RowID;                                                 
    END;

GO
