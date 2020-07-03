SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNVIP_GetReqBookingOptionLst]
    @pLangCd VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------------------
        --DECLARE @vResult TABLE (wValue XML);

        --SELECT * FROM @vResult;
        -------------------------------------------------------------
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        
        DECLARE @vXML       XML,
                @vResultXML XML;

        SET @vResultXML = N'<OptionLst />';

        -- Request Booking Type
        --------------------------------------------------------------
        SET @vXML = (
            SELECT wCode, wTitle
            FROM CRM.dbo.mLookUp WITH(NOLOCK)
            WHERE wStatus = 'A'
                AND wType = 'REQBOOKING_TYPE' 
                AND @pLangCd = wLangCd
            ORDER BY wSeqNo
            FOR XML RAW('BookingType'), ROOT('BookingTypeLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- Request Booking Status
        -------------------------------------------------------------
        SET @vXML = (
            SELECT wCode, wTitle
            FROM CRM.dbo.mLookUp WITH(NOLOCK)
            WHERE wStatus = 'A'
                AND wType = 'REQBOOKING_STATUS' 
                AND @pLangCd = wLangCd
            ORDER BY wSeqNo
            FOR XML RAW('BookingStatus'), ROOT('BookingStatusLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- Hotel
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  RowID,
                    wCode,
                    wRegion,
                    wCName = wName, 
                    wEName = wEname
            FROM CRM.dbo.mHotel WITH(NOLOCK)
            WHERE wStatus = 'A'
                AND wIsBase = '1'
            FOR XML RAW('Hotel'), ROOT('HotelLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        -- 只顯示MD,VIP,CS員工
        -------------------------------------------------------------
        SET @vXML = (
            SELECT  RowID,
                    wUsrId,
                    wCName,
                    wEName = wName,
                    wDept,
                    wDept_CRM = CASE wDept WHEN 'ROOM' THEN 'CS'
                                           WHEN 'DEVELOP' THEN 'MD'
                                           WHEN 'HOUSEKEEPER' THEN 'VIP'
                                           ELSE '' END
            FROM dbo.mUsr WITH(NOLOCK)
            WHERE wStatus = 'ACTIVE'
                AND wDept IN ('DEVELOP', 'HOUSEKEEPER', 'ROOM')
            FOR XML RAW('User'), ROOT('UserLst')
        );

        IF @vXML IS NOT NULL
            SET @vResultXML.modify('insert sql:variable("@vXML") into (OptionLst)[1]')
        -------------------------------------------------------------

        SELECT wValue = @vResultXML;
    END
GO
