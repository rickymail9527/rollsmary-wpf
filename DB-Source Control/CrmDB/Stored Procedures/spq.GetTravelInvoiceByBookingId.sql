SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTravelInvoiceByBookingId]  --  19000000010095        
    @pwBookingRid BIGINT ,
    @pwLangCd VARCHAR(10) = 'en-GB'
AS
    BEGIN 
        DECLARE @Count AS INT; 
        SET @Count = 1;   
  
        SELECT  BH.RowID ,
                BH.wBookingRid ,
                wBookingRid AS wInvoiceNo ,
                BH.wTravelAgencyRid ,
                BH.wStartDate ,
                BH.wEndDate ,
                BH.wDayOfStay ,
                BH.wBedType ,
                BH.wCrtDt ,
                BH.wCrtBy ,
                BH.wUpdDt ,
                BH.wUpdBy ,
                ( SELECT    RowID
                  FROM      mPerson
                  WHERE     RowID = 19000000010267
                ) AS wPresonRid   -- Client 
                ,
                wRemark AS wRemarks ,
                BH.wDayOfStay AS wNumberOfRoom ,
                'A' AS wStatus ,
                BH.wBookingRid AS wHotelRid ,
                ( SELECT    @Count + COUNT(*)
                  FROM      eTravelAgencyInvoice (NOLOCK)
                ) AS OrderNo ,
                'HotelName' AS wHotelName ,
                'clientName' AS wClientName ,
                wRemark AS wAgentCode   -- AgentCode for Account
        FROM    [dbo].[eBookingHotel] BH
        WHERE   BH.wBookingRid = @pwBookingRid;    
    END;



GO
