SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelRoom_Booking]
    @pStatus CHAR(1) ,
    @pLangCd VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pStatus = NULLIF(@pStatus, ' ');
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
	
        SELECT  hr.RowID ,
                wHotelName = h.wName,
                hr.wHotelRid ,
                hr.wCode ,
                hr.wName ,
                hr.wEname ,
                hr.wJname ,
                hr.wThname ,
                hr.wKname ,
                hr.wRemarks ,
                hr.wSeqNo,
                hr.wStatus
        FROM dbo.mHotelRoom hr
        INNER JOIN mHotel h ON h.RowID = hr.wHotelRid
        WHERE @pStatus IS NULL
            OR @pStatus = hr.wStatus;
    END;
GO
