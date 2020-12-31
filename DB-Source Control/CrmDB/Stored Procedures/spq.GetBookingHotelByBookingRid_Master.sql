SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingHotelByBookingRid_Master]
    @pBookingRid BIGINT ,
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
        FROM    dbo.eBookingHotel EBH
                INNER JOIN dbo.eBooking (NOLOCK) eb ON EBH.wBookingRid = eb.RowID
                                                       AND EBH.wStatus = 'A'
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                LEFT JOIN [RollsMary].[dbo].[mUsr] USR ON USR.RowID = EBH.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] CRUSR ON CRUSR.RowID = EBH.wCrtBy
        WHERE   eb.RowID = @pBookingRid;
    END;
GO
