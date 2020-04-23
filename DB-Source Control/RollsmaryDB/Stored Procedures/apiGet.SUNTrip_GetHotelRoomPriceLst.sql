SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNTrip_GetHotelRoomPriceLst]
    @pXML   XML
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ------------------------------------------------
        --DECLARE @vResult TABLE (wValue XML);

        --SELECT * FROM @vResult;
        ------------------------------------------------

        DECLARE @sNow DATE = CONVERT(DATE, dbo.fnUTC8Now());

        DECLARE @pRegion    VARCHAR(30),
                @pHotelRid  BIGINT,
                @pRoomRid   BIGINT;

        SELECT  @pRegion    = T.tmp.value('@pRegion',   'VARCHAR(30)'),
                @pHotelRid  = T.tmp.value('@pHotelRid', 'BIGINT'),
                @pRoomRid   = T.tmp.value('@pRoomRid',  'BIGINT')
        FROM @pXML.nodes('Filter') T(tmp);

        SET @pRegion    = NULLIF(@pRegion, '');
        SET @pHotelRid  = IIF(@pHotelRid <= 0, NULL, @pHotelRid);
        SET @pRoomRid   = IIF(@pRoomRid <= 0, NULL, @pRoomRid);

        -- 地區
        ---------------------------------------------------------------
        SELECT  wCode,
                wTitle
        INTO #vRegion
        FROM CRM.dbo.mLookUp WITH(NOLOCK) 
        WHERE wStatus = 'A'
            AND wLangCd = 'zh-TW'
            AND wType = 'REGION';

        -- 區域
        ---------------------------------------------------------------
        SELECT  wCode,
                wTitle
        INTO #vDistrict
        FROM CRM.dbo.mLookUp WITH(NOLOCK) 
        WHERE wStatus = 'A'
            AND wLangCd = 'zh-TW'
            AND wType = 'DISTRICT';

        -- 床類
        ---------------------------------------------------------------
        SELECT  cn.wCode,
                wCName = cn.wTitle,
                wEName = en.wTitle
        INTO #vBedType
        FROM CRM.dbo.mLookUp cn WITH(NOLOCK) 
        INNER JOIN CRM.dbo.mLookUp en WITH(NOLOCK) ON en.wType = cn.wType AND en.wCode = cn.wCode
        WHERE cn.wStatus = 'A'
            AND en.wStatus = 'A'
            AND cn.wLangCd = 'zh-TW' 
            AND en.wLangCd = 'en-GB' 
            AND cn.wType = 'BOOKING_BED_TYPE';

        ---------------------------------------------------------------
        SELECT  h.RowID
        INTO #vHotelResult
        FROM CRM.dbo.mHotel h WITH(NOLOCK)
        LEFT JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.wHotelRid = h.RowID AND hr.wIsSunTrip = 'Y' AND hr.wStatus = 'A'
        WHERE h.wStatus = 'A'
            AND h.wIsBase = '1'
            AND h.wIsSunTrip = 'Y'
            AND (@pRegion IS NULL OR @pRegion = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = h.RowID)
            AND (@pRoomRid IS NULL OR @pRoomRid = hr.RowID)
        GROUP BY h.RowID;

        SELECT wValue = (
            SELECT  h.RowID,
                    h.wCode,
                    h.wName,
                    wCName = h.wName,
                    wEName = h.wEname,
                    wJName = h.wJname,
                    wTName = h.wThname,
                    wKName = h.wKname,
                    wRegion = CONCAT(ISNULL(reg.wCode, ''), IIF(ISNULL(reg.wCode, '') = '' OR ISNULL(reg.wTitle, '') = '', '', '-'), ISNULL(reg.wTitle, '')),
                    wLocation = CONCAT(ISNULL(d.wCode, ''), IIF(ISNULL(d.wCode, '') = '' OR NULLIF(d.wTitle, '') = '', '', '-'), ISNULL(d.wTitle, '')),
                    h.wCurrCode,
                    h.wAddress,
                    h.wSeqNo,
                    h.wHasWIFI,
                    h.wNeedEntrancePaper,
                    h.wEntrancePaperTips,
                    h.wRemark,
                    h.wSmsRemark,
                    wCSCounter = IIF(h.wGetKeyMethod = '1' OR h.wGetKeyMethod = '3', 'Y', 'N'),
                    wFOCounter = IIF(h.wGetKeyMethod = '2' OR h.wGetKeyMethod = '3', 'Y', 'N'),
                    h.wRoomServiceDesc,
                    h.wHotelDesktopDesc,
                    h.wNeedPassengerName,
                    h.wNeedPassengerID,
                    h.wNeedPassengerBirthday,
                    h.wNeedUploadID,
                    wUploadIDImmediately = CASE h.wUploadIDType WHEN '1' THEN 'Y' WHEN '2' THEN 'N' ELSE NULL END,
                    h.wRoomQtyOfPerID,
                    wDebitCounter = IIF(sc.RowID IS NULL, '', CONCAT(sc.wCode, ' - ', sc.wName)),
                    (SELECT hr.RowID,
                            hr.wCode,
                            wCName = hr.wName,
                            wEName = hr.wEname,
                            wJName = hr.wJname,
                            wTName = hr.wThname,
                            wKName = hr.wKname,
                            hr.wMaxPeopleQty,
                            (SELECT bt.wCode, bt.wCName, bt.wEName FROM #vBedType bt WHERE bt.wCode = hr.wBedType FOR XML RAW('BedType'), TYPE),
                            wIncludeBreakfast = IIF( hr.wBreakfastType = 'INCLUDE', 'Y', 'N'),
                            wExtBedType = IIF(hr.wCanExtBedType = 'Y', 'Y', 'N'),
                            hr.wRoomArea,
                            hr.wAllOpenDeposit,
                            hr.wAllLockDeposit,
                            hr.wIsMinibarFree,
                            hr.wIsMinibarLock,
                            hr.wIsSmoking,
                            hr.wIsNoSmoking,
                            (SELECT hr.wCRoomIntroduction, hr.wERoomIntroduction FOR XML RAW('Introduction'), TYPE),
                            (SELECT hr.wCRoomDescription, hr.wERoomDescription FOR XML RAW('Description'), TYPE),
                            (SELECT hr.wCRoomCondition, hr.wERoomCondition FOR XML RAW('Condition'), TYPE),
                            (SELECT hrp.RowID,
                                    wRoomRid = hrp.wHotelRoomRid,
                                    wType = IIF(hrp.wIsSpecialDate = 'Y', 'event', 'normal'),
                                    wStartDate = FORMAT(hrp.wStartDate, 'yyyy-MM-dd'),
                                    wEndDate = FORMAT(ISNULL(hrp.wEndDate, '9999-12-31'), 'yyyy-MM-dd'),
                                    hrp.wCurrCode,
                                    hrp.wMonRoomPrice,
                                    hrp.wTueRoomPrice,
                                    hrp.wWedRoomPrice,
                                    hrp.wThuRoomPrice,
                                    hrp.wFriRoomPrice,
                                    hrp.wSatRoomPrice,
                                    hrp.wSunRoomPrice-- ,
                                    --hrp.wMonRoomCost,
                                    --hrp.wTueRoomCost,
                                    --hrp.wWedRoomCost,
                                    --hrp.wThuRoomCost,
                                    --hrp.wFriRoomCost,
                                    --hrp.wSatRoomCost,
                                    --hrp.wSunRoomCost,
                                    --hrp.wMonBreakfastPrice,
                                    --hrp.wTueBreakfastPrice,
                                    --hrp.wWedBreakfastPrice,
                                    --hrp.wThuBreakfastPrice,
                                    --hrp.wFriBreakfastPrice,
                                    --hrp.wSatBreakfastPrice,
                                    --hrp.wSunBreakfastPrice,
                                    --hrp.wMonExtraBedPrice,
                                    --hrp.wTueExtraBedPrice,
                                    --hrp.wWedExtraBedPrice,
                                    --hrp.wThuExtraBedPrice,
                                    --hrp.wFriExtraBedPrice,
                                    --hrp.wSatExtraBedPrice,
                                    --hrp.wSunExtraBedPrice
                            FROM CRM.dbo.eHotelRoomPricing hrp WITH(NOLOCK) 
                            WHERE hrp.wStatus = 'A'
                                AND hrp.wHotelRoomRid = hr.RowID 
                                AND (hrp.wStartDate >= @sNow OR hrp.wEndDate IS NULL OR @sNow <= hrp.wEndDate)
                            FOR XML RAW('Price'), ROOT('PriceLst'), TYPE)
                    FROM CRM.dbo.mHotelRoom hr WITH(NOLOCK)  
                    WHERE hr.wStatus = 'A' 
                        AND hr.wIsSunTrip = 'Y' 
                        AND hr.wHotelRid = r.RowID 
                    FOR XML RAW('Room'), ROOT('RoomLst'), TYPE)
            FROM #vHotelResult r
            INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = r.RowID
            LEFT JOIN CRM.dbo.mServiceCounter sc WITH(NOLOCK) ON sc.RowID = h.wDebitServiceCounter
            LEFT JOIN #vRegion reg ON reg.wCode = h.wRegion
            LEFT JOIN #vDistrict d ON d.wCode = h.wDistrictCd
            FOR XML RAW('Hotel'), ROOT('HotelLst')
        );

        IF OBJECT_ID('tempdb..#vRegion') IS NOT NULL
            DROP TABLE #vRegion;

        IF OBJECT_ID('tempdb..#vDistrict') IS NOT NULL
            DROP TABLE #vDistrict;

        IF OBJECT_ID('tempdb..#vBedType') IS NOT NULL
            DROP TABLE #vBedType;

        IF OBJECT_ID('tempdb..#vHotelResult') IS NOT NULL
            DROP TABLE #vHotelResult;
    END
GO
