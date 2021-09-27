SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCheckInService_Master]
    (
      @pBookingRid BIGINT ,
      @pLangCd VARCHAR(10) = 'en-gb' ,
      @pPackageId BIGINT          
    )
AS
    BEGIN  
        SET NOCOUNT ON;   
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));       
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pPackageId = ISNULL(@pPackageId, 0);
		                                         
                     
        SELECT DISTINCT
				ecis.wBookDt ,
                ecis.wExpAmt ,
                ecis.wReceiptNo ,
                ecis.wCurrCode ,
                ecis.wExtraFee ,
                ecis.wRemark ,
                ecis.wTicketCollectionRid ,
                ecis.wBookingDateRid ,
                ecis.wServiceCounterRid ,
                ecis.RowID ,
                ecis.wBookingRid ,
                eb.wDebitAgentCodeIn AS wDebitAccount ,
                eb.wDebitDt ,
                CASE WHEN eb.wCancelBy IS NULL THEN -1 ELSE  eb.wCancelBy END AS wCancelBy,
                eb.wCancelDt ,
                eb.wCancelReasonCd ,
                eb.wDebitCounterRid AS wDebitServiceCounter ,
                SC.wName AS wDebitServiceCounterName ,
                daAgent.wAgentCode_Display ,
                '' AS wDebitClientName ,
                ecis.wOrderNo ,
                etc.wTicCollPoint ,
                mt.wName AS wTicketCollection ,
                CASE WHEN etc.wIsCollected = 'True' THEN 'Yes'
                     ELSE 'No'
                END AS wIsCollected ,
                wTotalAmt ,
                eb.wReqDepartment ,
                eb.wReqCounterRid AS wServiceCounter ,
                eb.wRefNo AS wReferenceNumber ,
                ecis.wSupplier ,
                ecis.wRelatedOrderNo ,
                ecis.wArrivalTimeToG15nG16 ,
                ecis.wNoOfBaggage ,
                ecis.wPassengerName ,
                ecis.wPassengerPhoneTel ,
                ecis.wVIPRoom ,
                ecis.wVIPRoomPrice ,
                ecis.wUnitPrice ,
                ecis.wQuantity ,
                ecis.wCost ,
                ecis.wSeatRequest ,
                ecis.wAdditionalFee ,
                ecis.wCheckInRemarks ,
                ecis.wFlightNo ,
                ecis.wDepartAirport ,
                ecis.wDestination ,
                ecis.wDepartDt ,
                ecis.wArrivalDt ,
                ecis.wCrtDt ,
                ecis.wCrtBy ,
                ecis.wUpdDt ,
                ecis.wUpdBy ,
                ecis.wUnqualifiedRid ,
                ecis.wBookingStatus ,
                ecis.wBookingStatus wStatusCode ,
                ecis.wPaymentMethod ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                ecis.wStatus
        FROM    [CRM].[dbo].eBookingCheckInService ecis
                INNER JOIN dbo.eBooking (NOLOCK) eb ON eb.RowID = ecis.wBookingRid
                                                       AND ecis.wStatus = 'A'
                INNER JOIN dbo.mServiceCounter (NOLOCK) SC ON SC.RowID = eb.wDebitCounterRid                
                INNER JOIN [RollsMary].[dbo].[mAgent] (NOLOCK) daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                LEFT JOIN dbo.eTicketCollection etc ON etc.wBookingRid = ecis.wBookingRid
                LEFT JOIN mTicketCollectionPoint mt ON mt.wCode = etc.wTicCollPoint
                LEFT JOIN [RollsMary].[dbo].[mUsr] (NOLOCK) usr ON usr.RowID = ecis.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] (NOLOCK) crusr ON crusr.RowID = ecis.wCrtBy
        WHERE   ( @pBookingRid IS NULL
                  OR @pBookingRid = 0
                  OR @pBookingRid = ecis.wBookingRid
                )
                AND ( @pPackageId <= 0
                      OR @pPackageId = eb.wTravePkgRid
                    );
    END;
GO
