SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetHotelRoomPricing]
    @pXML           XML ,
    @pActionType    CHAR(1) , -- I/U/D
    @pMainCompNo    INT ,
    @pReturnResult  CHAR(1) = 'N',
    @pErrCode       INT OUTPUT ,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ------------------------------------------------------
        -- SELECT * FROM eHotelRoomPricing;
        ------------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'eHotelRoomPricing' , -- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sHotelRoomRID      BIGINT,
                @sStartDate         DATE;

        DECLARE @vOldXML XML,
                @vNewXML XML;

        SELECT  RowNum              = ROW_NUMBER() OVER (ORDER BY @sNow),
                RowID               = T.tmp.value('@RowID',                 'BIGINT'),
                wHotelRoomRid       = T.tmp.value('@wHotelRoomRid',         'BIGINT'),
                wIsSpecialDate      = T.tmp.value('@wIsSpecialDate',        'CHAR(1)'),
                wStartDate          = T.tmp.value('@wStartDate',            'DATE'),
                wEndDate            = T.tmp.value('@wEndDate',              'DATE'),
                wCurrCode           = T.tmp.value('@wCurrCode',             'VARCHAR(6)'),
                wMonRoomCost        = T.tmp.value('@wMonRoomCost',          'NUMERIC(18,4)'),
                wTueRoomCost        = T.tmp.value('@wTueRoomCost',          'NUMERIC(18,4)'),
                wWedRoomCost        = T.tmp.value('@wWedRoomCost',          'NUMERIC(18,4)'),
                wThuRoomCost        = T.tmp.value('@wThuRoomCost',          'NUMERIC(18,4)'),
                wFriRoomCost        = T.tmp.value('@wFriRoomCost',          'NUMERIC(18,4)'),
                wSatRoomCost        = T.tmp.value('@wSatRoomCost',          'NUMERIC(18,4)'),
                wSunRoomCost        = T.tmp.value('@wSunRoomCost',          'NUMERIC(18,4)'),
                wMonRoomPrice       = T.tmp.value('@wMonRoomPrice',         'NUMERIC(18,4)'),
                wTueRoomPrice       = T.tmp.value('@wTueRoomPrice',         'NUMERIC(18,4)'),
                wWedRoomPrice       = T.tmp.value('@wWedRoomPrice',         'NUMERIC(18,4)'),
                wThuRoomPrice       = T.tmp.value('@wThuRoomPrice',         'NUMERIC(18,4)'),
                wFriRoomPrice       = T.tmp.value('@wFriRoomPrice',         'NUMERIC(18,4)'),
                wSatRoomPrice       = T.tmp.value('@wSatRoomPrice',         'NUMERIC(18,4)'),
                wSunRoomPrice       = T.tmp.value('@wSunRoomPrice',         'NUMERIC(18,4)'),
                wMonBreakfastPrice  = T.tmp.value('@wMonBreakfastPrice',    'NUMERIC(18,4)'),
                wTueBreakfastPrice  = T.tmp.value('@wTueBreakfastPrice',    'NUMERIC(18,4)'),
                wWedBreakfastPrice  = T.tmp.value('@wWedBreakfastPrice',    'NUMERIC(18,4)'),
                wThuBreakfastPrice  = T.tmp.value('@wThuBreakfastPrice',    'NUMERIC(18,4)'),
                wFriBreakfastPrice  = T.tmp.value('@wFriBreakfastPrice',    'NUMERIC(18,4)'),
                wSatBreakfastPrice  = T.tmp.value('@wSatBreakfastPrice',    'NUMERIC(18,4)'),
                wSunBreakfastPrice  = T.tmp.value('@wSunBreakfastPrice',    'NUMERIC(18,4)'),
                wMonExtraBedPrice   = T.tmp.value('@wMonExtraBedPrice',     'NUMERIC(18,4)'),
                wTueExtraBedPrice   = T.tmp.value('@wTueExtraBedPrice',     'NUMERIC(18,4)'),
                wWedExtraBedPrice   = T.tmp.value('@wWedExtraBedPrice',     'NUMERIC(18,4)'),
                wThuExtraBedPrice   = T.tmp.value('@wThuExtraBedPrice',     'NUMERIC(18,4)'),
                wFriExtraBedPrice   = T.tmp.value('@wFriExtraBedPrice',     'NUMERIC(18,4)'),
                wSatExtraBedPrice   = T.tmp.value('@wSatExtraBedPrice',     'NUMERIC(18,4)'),
                wSunExtraBedPrice   = T.tmp.value('@wSunExtraBedPrice',     'NUMERIC(18,4)'),
                wSeqNo              = T.tmp.value('@wSeqNo',                'INT'),
                wUpdBy              = T.tmp.value('@wUpdBy',                'BIGINT'),
                wStatus             = T.tmp.value('@wStatus',               'CHAR(1)')
        INTO #vHotelRoomPricing_DataSet
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        SET @pErrMsg = ''
        IF  @pActionType IN ('I', 'U') 
        BEGIN
            SELECT @pErrMsg = CASE WHEN wHotelRoomRid < 0 THEN 'Room Name is Missing'
                                   WHEN wStartDate IS NULL OR CONVERT(DATE, wStartDate) = '0001-01-01' THEN 'start date is missing'
                                   WHEN wIsSpecialDate = 'Y' AND (wEndDate IS NULL OR CONVERT(DATE, wEndDate) = '0001-01-01') THEN 'end date is missing'
                                   WHEN NULLIF(wCurrCode, '') IS NULL THEN 'currency is missing'
                                   WHEN NULLIF(wStatus,'') IS NULL THEN 'status is missing'
                                   ELSE '' END
            FROM #vHotelRoomPricing_DataSet
        END
            
        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;

            RETURN;
        END

        IF @pActionType IN ('U', 'D')
        BEGIN
            SET @vOldXML = (
                SELECT hrp.*
                FROM dbo.eHotelRoomPricing hrp WITH(NOLOCK)
                INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.RowID = hrp.RowID
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END

        SET @pErrCode = 0;
        SET @pErrMsg = ''
        SET @sBeginTranCount = @@trancount;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            -- Insert
            --------------------------------------------------------------------------------------
            IF @pActionType = 'I'
            BEGIN
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM #vHotelRoomPricing_DataSet);
                
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                    UPDATE  #vHotelRoomPricing_DataSet SET RowID = @sRowID WHERE RowNum = @sRuningIndex;
                    
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;

                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM #vHotelRoomPricing_DataSet);

                -- T掉相似的房間類型普通設置
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    IF EXISTS (SELECT 1 FROM #vHotelRoomPricing_DataSet WHERE wIsSpecialDate = 'N')
                    BEGIN
                        SELECT  @sHotelRoomRID  = wHotelRoomRid, 
                                @sStartDate     = wStartDate 
                        FROM #vHotelRoomPricing_DataSet 
                        WHERE RowNum = @sRuningIndex;

                        UPDATE dbo.eHotelRoomPricing
                        SET wStatus = 'T'
                        WHERE wStatus = 'A' 
                            AND wIsSpecialDate = 'N'
                            AND wStartDate >= @sStartDate
                            AND wHotelRoomRid = @sHotelRoomRID;
                    END

                    SET @sRuningIndex = @sRuningIndex + 1;
                END

                INSERT INTO dbo.eHotelRoomPricing (
                    RowID,
                    wHotelRoomRid,
                    wIsSpecialDate,
                    wStartDate,
                    wEndDate,
                    wCurrCode,
                    wMonRoomCost,
                    wTueRoomCost,
                    wWedRoomCost,
                    wThuRoomCost,
                    wFriRoomCost,
                    wSatRoomCost,
                    wSunRoomCost,
                    wMonRoomPrice,
                    wTueRoomPrice,
                    wWedRoomPrice,
                    wThuRoomPrice,
                    wFriRoomPrice,
                    wSatRoomPrice,
                    wSunRoomPrice,
                    wMonBreakfastPrice,
                    wTueBreakfastPrice,
                    wWedBreakfastPrice,
                    wThuBreakfastPrice,
                    wFriBreakfastPrice,
                    wSatBreakfastPrice,
                    wSunBreakfastPrice,
                    wMonExtraBedPrice,
                    wTueExtraBedPrice,
                    wWedExtraBedPrice,
                    wThuExtraBedPrice,
                    wFriExtraBedPrice,
                    wSatExtraBedPrice,
                    wSunExtraBedPrice,
                    wSeqNo,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy,
                    wStatus
                )
                SELECT  RowID,
                        wHotelRoomRid,
                        wIsSpecialDate,
                        wStartDate,
                        wEndDate,
                        wCurrCode,
                        wMonRoomCost,
                        wTueRoomCost,
                        wWedRoomCost,
                        wThuRoomCost,
                        wFriRoomCost,
                        wSatRoomCost,
                        wSunRoomCost,
                        wMonRoomPrice,
                        wTueRoomPrice,
                        wWedRoomPrice,
                        wThuRoomPrice,
                        wFriRoomPrice,
                        wSatRoomPrice,
                        wSunRoomPrice,
                        wMonBreakfastPrice,
                        wTueBreakfastPrice,
                        wWedBreakfastPrice,
                        wThuBreakfastPrice,
                        wFriBreakfastPrice,
                        wSatBreakfastPrice,
                        wSunBreakfastPrice,
                        wMonExtraBedPrice,
                        wTueExtraBedPrice,
                        wWedExtraBedPrice,
                        wThuExtraBedPrice,
                        wFriExtraBedPrice,
                        wSatExtraBedPrice,
                        wSunExtraBedPrice,
                        wSeqNo,
                        @sNow,
                        wUpdBy,
                        @sNow,
                        wUpdBy,
                        wStatus
                FROM #vHotelRoomPricing_DataSet;
            END;

            -- Update
            --------------------------------------------------------------------------------------
            IF @pActionType = 'U'
            BEGIN
                UPDATE hrp
                SET wHotelRoomRid       = tmp.wHotelRoomRid,
                    wIsSpecialDate      = tmp.wIsSpecialDate,
                    wStartDate          = tmp.wStartDate,
                    wEndDate            = tmp.wEndDate,
                    wCurrCode           = tmp.wCurrCode,
                    wMonRoomCost        = tmp.wMonRoomCost,
                    wTueRoomCost        = tmp.wTueRoomCost,
                    wWedRoomCost        = tmp.wWedRoomCost,
                    wThuRoomCost        = tmp.wThuRoomCost,
                    wFriRoomCost        = tmp.wFriRoomCost,
                    wSatRoomCost        = tmp.wSatRoomCost,
                    wSunRoomCost        = tmp.wSunRoomCost,
                    wMonRoomPrice       = tmp.wMonRoomPrice,
                    wTueRoomPrice       = tmp.wTueRoomPrice,
                    wWedRoomPrice       = tmp.wWedRoomPrice,
                    wThuRoomPrice       = tmp.wThuRoomPrice,
                    wFriRoomPrice       = tmp.wFriRoomPrice,
                    wSatRoomPrice       = tmp.wSatRoomPrice,
                    wSunRoomPrice       = tmp.wSunRoomPrice,
                    wMonBreakfastPrice  = tmp.wMonBreakfastPrice,
                    wTueBreakfastPrice  = tmp.wTueBreakfastPrice,
                    wWedBreakfastPrice  = tmp.wWedBreakfastPrice,
                    wThuBreakfastPrice  = tmp.wThuBreakfastPrice,
                    wFriBreakfastPrice  = tmp.wFriBreakfastPrice,
                    wSatBreakfastPrice  = tmp.wSatBreakfastPrice,
                    wSunBreakfastPrice  = tmp.wSunBreakfastPrice,
                    wMonExtraBedPrice   = tmp.wMonExtraBedPrice,
                    wTueExtraBedPrice   = tmp.wTueExtraBedPrice,
                    wWedExtraBedPrice   = tmp.wWedExtraBedPrice,
                    wThuExtraBedPrice   = tmp.wThuExtraBedPrice,
                    wFriExtraBedPrice   = tmp.wFriExtraBedPrice,
                    wSatExtraBedPrice   = tmp.wSatExtraBedPrice,
                    wSunExtraBedPrice   = tmp.wSunExtraBedPrice,
                    wSeqNo              = tmp.wSeqNo,
                    wUpdDt              = @sNow,
                    wUpdBy              = tmp.wUpdBy,
                    wStatus             = tmp.wStatus
                FROM dbo.eHotelRoomPricing hrp
                INNER JOIN #vHotelRoomPricing_DataSet tmp ON hrp.RowID = tmp.RowID;
            END;

            -- Delete
            --------------------------------------------------------------------------------------
            IF @pActionType = 'D'
            BEGIN
                UPDATE hrp
                SET wStatus='T',
                    wUpdDt = @sNow,
                    wUpdBy = tmp.wUpdBy
                FROM dbo.eHotelRoomPricing hrp
                INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.RowID = hrp.RowID;

                -- 把相關房間類型的房價設置為0
                UPDATE ahd
                SET wRoomPrice      = 0,
                    wBreakfastPrice = 0,
                    wRoomCost       = 0
                FROM dbo.eAllotmentHotelDaily ahd
                INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.wHotelRoomRid = ahd.wRoomRid
                WHERE ahd.wStatus='A'
                    AND ahd.wDate >= tmp.wStartDate
                    AND (tmp.wEndDate IS NULL OR ahd.wDate <= tmp.wEndDate) ;
            END;

            -- 普通日子房間配置
            --------------------------------------------------------------------------------------
            UPDATE ahd
            SET wRoomCost       = ISNULL(price.RoomCost, 0),
                wRoomPrice      = ISNULL(price.RoomPrice, 0),
                wBreakfastPrice = ISNULL(price.BreakfastPrice, 0),
                wExtraBedPrice  = ISNULL(price.ExtraBedPrice, 0),
                wUpdBy          = price.wUpdBy,
                wUpdDt          = @sNow
            FROM dbo.eAllotmentHotelDaily ahd
            INNER JOIN (SELECT * FROM
                        (SELECT LetestRecord = ROW_NUMBER() OVER (PARTITION BY ahd.wRoomRid, ahd.wDate ORDER BY hrp.wUpdDt DESC),
                                ahd.wDate,
                                ahd.wRoomRid,
                                tmp.wUpdBy,
                                RoomPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunRoomPrice
                                                                         WHEN 2 THEN hrp.wMonRoomPrice
                                                                         WHEN 3 THEN hrp.wTueRoomPrice
                                                                         WHEN 4 THEN hrp.wWedRoomPrice
                                                                         WHEN 5 THEN hrp.wThuRoomPrice
                                                                         WHEN 6 THEN hrp.wFriRoomPrice
                                                                         WHEN 7 THEN hrp.wSatRoomPrice
                                                                         ELSE 0 END,
                                BreakfastPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunBreakfastPrice
                                                                              WHEN 2 THEN hrp.wMonBreakfastPrice
                                                                              WHEN 3 THEN hrp.wTueBreakfastPrice
                                                                              WHEN 4 THEN hrp.wWedBreakfastPrice
                                                                              WHEN 5 THEN hrp.wThuBreakfastPrice
                                                                              WHEN 6 THEN hrp.wFriBreakfastPrice
                                                                              WHEN 7 THEN hrp.wSatBreakfastPrice
                                                                              ELSE 0 END,
                                RoomCost = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunRoomCost
                                                                        WHEN 2 THEN hrp.wMonRoomCost
                                                                        WHEN 3 THEN hrp.wTueRoomCost
                                                                        WHEN 4 THEN hrp.wWedRoomCost
                                                                        WHEN 5 THEN hrp.wThuRoomCost
                                                                        WHEN 6 THEN hrp.wFriRoomCost
                                                                        WHEN 7 THEN hrp.wSatRoomCost
                                                                        ELSE 0 END,
                                ExtraBedPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunExtraBedPrice 
                                                                             WHEN 2 THEN hrp.wMonExtraBedPrice
                                                                             WHEN 3 THEN hrp.wTueExtraBedPrice
                                                                             WHEN 4 THEN hrp.wWedExtraBedPrice
                                                                             WHEN 5 THEN hrp.wThuExtraBedPrice
                                                                             WHEN 6 THEN hrp.wFriExtraBedPrice
                                                                             WHEN 7 THEN hrp.wSatExtraBedPrice
                                                                             ELSE 0 END
                        FROM dbo.eAllotmentHotelDaily ahd
                        INNER JOIN dbo.eHotelRoomPricing hrp ON hrp.wHotelRoomRid = ahd.wRoomRid AND hrp.wStatus='A' AND hrp.wIsSpecialDate='N'
                        INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.wHotelRoomRid= hrp.wHotelRoomRid
                        WHERE ahd.wStatus='A' 
                            AND ahd.wDate >= hrp.wStartDate
                            AND ahd.wDate <= CAST(ISNULL(hrp.wEndDate, '9999-12-31') AS DATE)   
                        ) price WHERE price.LetestRecord = 1
            ) price ON price.wRoomRid = ahd.wRoomRid AND price.wDate = ahd.wDate;

            -- 特別日子房間配置（特別日子的房價優先，覆蓋普通日子房價）
            --------------------------------------------------------------------------------------
            Update ahd
            Set wRoomPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunRoomPrice
                                                          WHEN 2 THEN hrp.wMonRoomPrice
                                                          WHEN 3 THEN hrp.wTueRoomPrice
                                                          WHEN 4 THEN hrp.wWedRoomPrice
                                                          WHEN 5 THEN hrp.wThuRoomPrice
                                                          WHEN 6 THEN hrp.wFriRoomPrice
                                                          WHEN 7 THEN hrp.wSatRoomPrice
                                                          ELSE 0 END,
                wBreakfastPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunBreakfastPrice
                                                               WHEN 2 THEN hrp.wMonBreakfastPrice
                                                               WHEN 3 THEN hrp.wTueBreakfastPrice
                                                               WHEN 4 THEN hrp.wWedBreakfastPrice
                                                               WHEN 5 THEN hrp.wThuBreakfastPrice
                                                               WHEN 6 THEN hrp.wFriBreakfastPrice
                                                               WHEN 7 THEN hrp.wSatBreakfastPrice
                                                               ELSE 0 END,
                wRoomCost = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunRoomCost
                                                         WHEN 2 THEN hrp.wMonRoomCost
                                                         WHEN 3 THEN hrp.wTueRoomCost
                                                         WHEN 4 THEN hrp.wWedRoomCost
                                                         WHEN 5 THEN hrp.wThuRoomCost
                                                         WHEN 6 THEN hrp.wFriRoomCost
                                                         WHEN 7 THEN hrp.wSatRoomCost
                                                         ELSE 0 END,
                wExtraBedPrice = CASE DATEPART(dw, ahd.wDate) WHEN 1 THEN hrp.wSunExtraBedPrice 
                                                              WHEN 2 THEN hrp.wMonExtraBedPrice
                                                              WHEN 3 THEN hrp.wTueExtraBedPrice
                                                              WHEN 4 THEN hrp.wWedExtraBedPrice
                                                              WHEN 5 THEN hrp.wThuExtraBedPrice
                                                              WHEN 6 THEN hrp.wFriExtraBedPrice
                                                              WHEN 7 THEN hrp.wSatExtraBedPrice
                                                              ELSE 0 END,
                wUpdDt = @sNow,
                wUpdBy = tmp.wUpdBy
            FROM dbo.eAllotmentHotelDaily ahd
            INNER JOIN dbo.eHotelRoomPricing hrp ON hrp.wHotelRoomRid = ahd.wRoomRid AND hrp.wStatus='A' AND hrp.wIsSpecialDate='Y'
            INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.wHotelRoomRid = hrp.wHotelRoomRid
            WHERE ahd.wStatus='A'
                AND ( ahd.wDate BETWEEN hrp.wStartDate AND hrp.wEndDate );
    
            -- 更新入住記錄 (處理中)
            --------------------------------------------------------------------------------------
            UPDATE hci
            SET wPrice          = ahd.wRoomPrice,
                wBreakfastPrice = IIF(br.wIncludeBreakfast = 'Y', ahd.wBreakfastPrice, 0),
                wExtraBedPrice  = IIF(br.wIsExtraBed = 'Y', ahd.wExtraBedPrice, 0),
                wCost           = ahd.wRoomCost,
                wUpdDt          = @sNow,
                wUpdBy          = tmp.wUpdBy
            FROM dbo.eHotelCheckIn hci
            INNER JOIN dbo.eAllotmentHotelDaily ahd ON ahd.wRoomRid = hci.wRoomRid AND ahd.wDate = hci.wBookingDate AND ahd.wStatus='A' AND hci.wStatus='A' 
            INNER JOIN dbo.eBookingRoom br ON br.RowID = hci.wRoomBookingRid AND br.wBookingStatus='P' AND br.wAllotmentGroupRid > 0 AND br.wHotelRid > 0
            INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.wHotelRoomRid = hci.wRoomRid;

            -- 更新房間總值
            --------------------------------------------------------------------------------------
            DECLARE @sUpdBy BIGINT = 0;
            SET @sUpdBy = (SELECT TOP 1 wUpdBy FROM #vHotelRoomPricing_DataSet);

            ;WITH cteRoomPrice AS (
                SELECT  hci.wRoomBookingRid,
                        RoomPrice = SUM(hci.wPrice + hci.wBreakfastPrice + hci.wExtraBedPrice),
                        Cost      = SUM(hci.wCost + hci.wBreakfastPrice + hci.wExtraBedPrice)
                FROM dbo.eHotelCheckIn hci
                INNER JOIN dbo.eBookingRoom br ON br.RowID = hci.wRoomBookingRid AND br.wBookingStatus = 'P'
                INNER JOIN #vHotelRoomPricing_DataSet tmp ON tmp.wHotelRoomRid = hci.wRoomRid
                WHERE hci.wStatus='A'
                GROUP BY hci.wRoomBookingRid
            )

            UPDATE br
            SET br.wTotalAmount       = price.RoomPrice,
                br.wActualTotalAmount = IIF(br.wPaymentMethod IN ('RC', 'GC', 'DA', 'ST-CASH', 'ST-AP', 'ST-BT', 'ST-CC', 'ST-WC', 'PR'), price.RoomPrice, 0 ),
                br.wTotalCost         = price.Cost,
                wUpdDt                = @sNow,
                wUpdBy                = @sUpdBy
            FROM dbo.eBookingRoom br
            INNER JOIN cteRoomPrice price ON price.wRoomBookingRid=br.RowID 
            WHERE br.wBookingStatus='P' 
                AND br.wHotelRid > 0
                AND br.wAllotmentGroupRid > 0 ;

            -- 如果數據有修改，Sync到SUNTrip
            ------------------------------------------------------------------------------------------------------
            SET @vNewXML = (SELECT *, RecordState = @pActionType FROM #vHotelRoomPricing_DataSet FOR XML RAW('Record'), ROOT('DataSet'));
            
            EXEC spa.SUNTrip_SetHotelRoomPriceChange @pOldXML = @vOldXML, @pNewXML = @vNewXML;
            ------------------------------------------------------------------------------------------------------

            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;

            -- Result
            ------------------------------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT  RowID FROM #vHotelRoomPricing_DataSet;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum          INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
      
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
            
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        
            IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
            BEGIN
                ROLLBACK;
            END;
        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;  

        IF OBJECT_ID('tempdb..#vHotelRoomPricing_DataSet') IS NOT NULL 
            DROP TABLE #vHotelRoomPricing_DataSet;
    END;
GO
