CREATE PROCEDURE [spq].[GetBookingHotel]
    @pHotelRequestRid BIGINT = 0 ,
    @pHotelBookingRid BIGINT = 0 ,
    @pLangCd VARCHAR(20) = 'en-gb'
AS
    BEGIN
	
        SET NOCOUNT ON;
		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  

        SELECT  EBH.[RowID] ,
                EBH.[wBookingRid] ,
                EBH.[wRequestRid] ,
                EBH.[wUseTravelAgency] ,
                EBH.[wTravelAgencyRid] ,
                EBH.[wRoomInProgress] ,
                EBH.[wRoomCompleted] ,
                EBH.[wRoomNotArrange] ,
                EBH.[wRoomUnQualified] ,
                EBH.[wRoomCancelled] ,
                EBH.[wRegion] ,
                EBH.[wIsAgentHotel] ,
                EBH.[wStartDate] ,
                EBH.[wEndDate] ,
                EBH.[wDayOfStay] ,
                EBH.[wBedType] ,
                EBH.[wPaymentMethod] ,
                EBH.[wReceiptNo] ,
                EBH.[wRemark] ,
                EBH.[wSeqNo] ,
                EBH.[wCrtDt] ,
                EBH.[wCrtBy] ,
                EBH.[wUpdDt] ,
                EBH.[wUpdBy] ,
                EBH.[wQuantity] ,
                EBH.[wBookingStatus] ,
                EBH.[wCounterRid] ,
                CAST(EBH.[wStatus] AS VARCHAR(1)) AS wStatus ,
                CASE WHEN @pLangCd = 'en-gb' THEN USR.wName
                     ELSE USR.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN CRUSR.wName
                     ELSE CRUSR.wCName
                END AS wCreatedByCName ,
                eb.wRefNo ,
                daAgent.wAgentCode_Display
        FROM    ( SELECT    *
                  FROM      dbo.eBookingHotel bh ( NOLOCK )
                  WHERE     ( @pHotelRequestRid IS NULL
                              OR @pHotelRequestRid < 1
                              OR wRequestRid = @pHotelRequestRid
                            )
                            AND ( @pHotelBookingRid IS NULL
                                  OR @pHotelBookingRid < 1
                                  OR RowID = @pHotelBookingRid
                                )                            
                ) EBH
                INNER JOIN ( SELECT *
                             FROM   dbo.eBooking (NOLOCK)
                           ) eb ON EBH.wBookingRid = eb.RowID
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                LEFT JOIN [RollsMary].[dbo].[mUsr] USR ON USR.RowID = EBH.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] CRUSR ON CRUSR.RowID = EBH.wCrtBy;
    END;