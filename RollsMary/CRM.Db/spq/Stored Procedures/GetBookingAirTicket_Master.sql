
CREATE PROCEDURE [spq].[GetBookingAirTicket_Master]
    @pBookingRid BIGINT = 0 ,
    @pTravePkgRid BIGINT = 0 ,
    @pLangCd VARCHAR(10) = 'en-GB'
AS
    BEGIN
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  

        SELECT  AIR.[RowID] ,
                [wBookingRid] ,
                [wSeqNo] ,
                [wOrderNo] ,
                [wFlightType] ,
                [wTravelAgencyRid] ,
                [wExpiryDt] ,
                [wQuantity] ,
                [wExpAmt] ,
                [wTotalAmt] ,
                [wTotalCost] ,
                [wIsRefund] ,
                [wChangeTicket] ,
                [wPaymentMethod] ,
                [wReceiptNo] ,
                [wCurrCode] ,
                [wAdditionalExp] ,
                [wRemark] ,
                [wBookingStatus] ,
                [wUnqualifiedRid] ,
                AIR.[wStatus] ,
                AIR.[wCrtDt] ,
                AIR.[wCrtBy] ,
                AIR.[wUpdDt] ,
                AIR.[wUpdBy] ,
                EBK.wRefNo ,
                EBK.wTravePkgRid ,
                CASE WHEN @pLangCd = 'en-gb' THEN USR.wName
                     ELSE USR.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN CRUSR.wName
                     ELSE CRUSR.wCName
                END AS wCreatedByCName
        FROM    ( SELECT    *
                  FROM      [dbo].[eBookingAirTicket] bat
                  WHERE     ( @pBookingRid IS NULL
                              OR @pBookingRid < 1
                              OR wBookingRid = @pBookingRid
                            )                            
                ) AIR
                INNER JOIN ( SELECT *
                             FROM   dbo.eBooking
                             WHERE  ( @pBookingRid IS NULL
                                      OR @pBookingRid < 1
                                      OR RowID = @pBookingRid
                                    )
                                    AND ( @pTravePkgRid IS NULL
                                          OR @pTravePkgRid < 1
                                          OR wTravePkgRid = @pTravePkgRid
                                        )
                           ) EBK ON EBK.RowID = AIR.wBookingRid
                LEFT JOIN RollsMary.dbo.mUsr USR ON USR.RowID = AIR.wUpdBy
                LEFT JOIN RollsMary.dbo.mUsr CRUSR ON CRUSR.RowID = AIR.wCrtBy;		
    END;