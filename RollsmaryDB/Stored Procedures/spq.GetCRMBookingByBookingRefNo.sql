SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROC [spq].[GetCRMBookingByBookingRefNo]
(  
    @pBookingRefNO VARCHAR(30)  
)
AS
    BEGIN
        SET NOCOUNT ON;
        SET @pBookingRefNO = ISNULL(NULLIF(@pBookingRefNO, ''), '0');

        DECLARE @tResult TABLE (          
            wBookingRid BIGINT PRIMARY KEY,
            wBookingType VARCHAR(30)            
        );

        INSERT INTO @tResult(
            wBookingRid,
            wBookingType
        )
        SELECT 
            TOP 1
            RowID AS wBookingRid, 
            wBookingType            
        FROM [CRM].[dbo].[eBooking] 
        WHERE wRefNo = @pBookingRefNO; 
        
         DECLARE @sBookingType VARCHAR(30);
         SELECT @sBookingType = t.wBookingType FROM @tResult t

         IF @sBookingType='ROOM'
         BEGIN
           UPDATE t
           SET t.wBookingRid = room.RowID
           FROM @tResult t
           INNER JOIN CRM.dbo.eBookingRoom room ON room.wBookingRid = t.wBookingRid
         END; 
         
         SELECT * FROM @tResult;  
    END;
GO
