SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetDeptRoomWeekCalendarSummary]
    @pFilterXML XML,
    @pLandCd    VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        ----------------------dbml--------------------
        --DECLARE @vResult TABLE (
        --    wType           VARCHAR(30) NOT NULL,
        --    wDate           DATE NOT NULL,
        --    RowID           BIGINT NOT NULL,
        --    wCode           VARCHAR(30) NOT NULL,
        --    wName           NVARCHAR(100) NOT NULL,
        --    wAllotmentQty   INT NOT NULL,
        --    wBookedQty      INT NOT NULL,
        --    wBalanceQty     INT NOT NULL,
        --    wPendingQty     INT NOT NULL,
        --    wUnCompletedQty INT NOT NULL,
        --    wSeqNo          INT NOT NULL
        --)
        
        --SELECT * FROM @vResult;
        --------------------END dbml------------------
        DECLARE @sThisSPName    VARCHAR(255) = 'GetDeptRoomWeekCalendarSummary',
                @sNow           DATETIME2(4) = dbo.fnUTC8Now();

        -- Check一下舊記錄，如果有結果，唔使再計一次
        -----------------------------------------------------------------------------
        DECLARE @vFilterXML NVARCHAR(4000),
                @vMD5       CHAR(32),
                @vResultXML XML,
                @vXML       XML;

        SET @vFilterXML = CONVERT(NVARCHAR(4000), @pFilterXML);
        SET @vMD5       = RIGHT(sys.fn_sqlvarbasetostr(HASHBYTES('MD5', @vFilterXML)), 32);

        DECLARE @vDeptReqRoomFilterLog_DataSet TABLE (
            RowID       BIGINT,
            wSPName     VARCHAR(255),
            wParams     NVARCHAR(4000),
            wResult     NVARCHAR(MAX)
        );

        INSERT INTO @vDeptReqRoomFilterLog_DataSet (
            RowID,
            wSPName,
            wParams,
            wResult
        )
        SELECT  TOP(1)  RowID,
                        wSPName,
                        wParams,
                        wResult = IIF(wExpirationDate >= @sNow, wResult, NULL) -- 如果是同一條件，且過期了的Log，只update下Result，儘量少往table insert數據
        FROM dbo.eDeptReqRoomFilterLog WITH(NOLOCK) 
        WHERE wSPName = @sThisSPName
            AND wMD5 = @vMD5
            -- AND wExpirationDate >= @sNow
        ORDER BY wUpdDt DESC;
            
        SET @vResultXML = (SELECT TOP(1) CONVERT(XML, NULLIF(wResult, '')) FROM @vDeptReqRoomFilterLog_DataSet);
        
        IF @vResultXML IS NOT NULL
        BEGIN
            SELECT  wType           = T.tmp.value('@wType',             'VARCHAR(30)'),
                    wDate           = T.tmp.value('@wDate',             'DATE'),
                    RowID           = T.tmp.value('@RowID',             'BIGINT'),
                    wCode           = T.tmp.value('@wCode',             'VARCHAR(30)'),
                    wName           = T.tmp.value('@wName',             'NVARCHAR(100)'),
                    wAllotmentQty   = T.tmp.value('@wAllotmentQty',     'INT'),
                    wBookedQty      = T.tmp.value('@wBookedQty',        'INT'),
                    wBalanceQty     = T.tmp.value('@wBalanceQty',       'INT'),
                    wPendingQty     = T.tmp.value('@wPendingQty',       'INT'),
                    wUnCompletedQty = T.tmp.value('@wUnCompletedQty',   'INT'),
                    wSeqNo          = T.tmp.value('@wSeqNo',            'INT')
            FROM @vResultXML.nodes('DataSet/Record') T(tmp)
        
            RETURN;
        END
        -----------------------------------------------------------------------------

        DECLARE @pDeptCd            VARCHAR(20),
                @pHotelRid          BIGINT,
                @pEventRid          BIGINT, -- 用來計算特別事件房間的需求量、完成總數
                @pRegion            VARCHAR(50),
                @pHotelStartDate    DATE,
                @pRoomStartDate     DATE,
                @pIncludeLongRoom   CHAR(1); -- 包含長房

        SELECT  @pDeptCd            = T.tmp.value('@pDeptCd',           'VARCHAR(20)'),
                @pHotelRid          = T.tmp.value('@pHotelRid',         'BIGINT'),
                @pEventRid          = T.tmp.value('@pEventRid',         'BIGINT'),
                @pRegion            = T.tmp.value('@pRegion',           'VARCHAR(50)'),
                @pHotelStartDate    = NULLIF(T.tmp.value('@pHotelStartDate',   'VARCHAR(10)'), ''),
                @pRoomStartDate     = NULLIF(T.tmp.value('@pRoomStartDate',    'VARCHAR(10)'), ''),
                @pIncludeLongRoom   = T.tmp.value('@pIncludeLongRoom',  'CHAR(1)')
        FROM @pFilterXML.nodes('Filter') T(tmp);

        SET @pDeptCd            = NULLIF(@pDeptCd, '');
        SET @pHotelRid          = IIF(@pHotelRid <= 0, NULL, @pHotelRid);
        SET @pEventRid          = IIF(@pEventRid <= 0, NULL, @pEventRid);
        SET @pRegion            = NULLIF(@pRegion, '');
        SET @pHotelStartDate    = ISNULL(@pHotelStartDate, CONVERT(DATE, dbo.fnUTC8Now()));
        SET @pRoomStartDate     = ISNULL(@pRoomStartDate, CONVERT(DATE, dbo.fnUTC8Now()));
        SET @pIncludeLongRoom   = IIF(@pIncludeLongRoom = 'Y', 'Y', 'N');
        SET @pLandCd            = ISNULL(NULLIF(@pLandCd, ''), 'zh-TW');

        CREATE TABLE #vResult (
            wType           VARCHAR(30) NOT NULL,
            wDate           DATE NOT NULL,
            RowID           BIGINT NOT NULL,
            wCode           VARCHAR(30) NOT NULL,
            wName           NVARCHAR(100) NOT NULL,
            wAllotmentQty   INT NOT NULL,
            wBookedQty      INT NOT NULL,
            wBalanceQty     INT NOT NULL,
            wPendingQty     INT NOT NULL,
            wUnCompletedQty INT NOT NULL,
            wSeqNo          INT NOT NULL
        );

        -- 計算一個禮拜的日期
        DECLARE @vDay TABLE (wDate DATE PRIMARY KEY);

        -- 房數列表
        ------------------------------------------------------------------------------
        IF @pDeptCd IS NOT NULL AND @pHotelRid IS NOT NULL
        BEGIN
            -- 計算一個禮拜的日期
            DELETE FROM @vDay;
            INSERT INTO @vDay ( wDate )
            SELECT wDate = DATEADD(DAY, number, @pRoomStartDate)
            FROM master.dbo.spt_values
            WHERE type = 'P' AND number < 7 ;

            -- 酒店房間類型
            SELECT wHotelRid        = h.RowID,
                   wHotelRoomRid    = hr.RowID,
                   wRoomCd          = hr.wCode,
                   wRoomName        = hr.wName,
                   wRoomSeqNo       = hr.wSeqNo
            INTO #vHotelRoom
            FROM dbo.mHotel h WITH(NOLOCK)
            INNER JOIN dbo.mHotelRoom hr WITH(NOLOCK) ON hr.wHotelRid = h.RowID
            WHERE h.wStatus = 'A'
                AND hr.wStatus = 'A'
                AND h.RowID = @pHotelRid;
               
            -- 房間配額數量 + 額外房
            -- 已訂數量（需求狀態 = 已完成）
            -- 2019-03-11：已訂數 = 每日房間配置的已訂房數，不是需求“完成”的房數
            SELECT d.wDate,
                   hr.wHotelRid, 
                   hr.wHotelRoomRid,
                   -- wAllotmentQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wAllotmentQty + ad.wExtraQty, 0)), -- 如果房間每日房間配置非空，房額類型也不能為空（如果值參@sDeptCd IS NULL， 就會導致每日配置不為空，房額類型為空，此時會取到其他部門的房額）
                   -- wBookedQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wBookedQty, 0))
                   wAllotmentQty = SUM(ad.wAllotmentQty + ad.wExtraQty),
                   wBookedQty = SUM(ad.wBookedQty)
            INTO #vAllotmentRoom
            FROM @vDay d
            CROSS JOIN #vHotelRoom hr
            INNER JOIN dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wRoomRid = hr.wHotelRoomRid AND ad.wDate = d.wDate AND ad.wStatus = 'A'
            INNER JOIN dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A' -- 歷史記錄，原來是有效的，用完后中止，此處不需要Check狀態
            GROUP BY d.wDate, hr.wHotelRid, hr.wHotelRoomRid;	      

            -- 待覆數量（需求狀態=處理中，部門狀態=CS確認，CS更正）
            SELECT d.wDate, 
                   hr.wHotelRid, 
                   hr.wHotelRoomRid,
                   wPendingQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
            INTO #vRequestRoom
            FROM @vDay d
            CROSS JOIN dbo.eDeptReqRoom r WITH(NOLOCK)
            INNER JOIN dbo.eDeptRespRoom dr WITH(NOLOCK) ON dr.wDeptReqRoomRid = r.RowID
            INNER JOIN #vHotelRoom hr ON hr.wHotelRid = dr.wHotelRid AND hr.wHotelRoomRid = dr.wRoomRid
            WHERE r.wStatus = 'A' AND dr.wStatus = 'A' AND dr.wRepStatus = 'P' 
                AND dr.wDeptStatus IN ('CS_RC', 'CS_RU', 'CS_RA', 'CS_AH', 'RC', 'CB','RA')
                AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
                AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
                AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            GROUP BY d.wDate, hr.wHotelRid, hr.wHotelRoomRid
            OPTION (RECOMPILE);

            -- 房間數量
            INSERT INTO #vResult
            SELECT wType            = 'HotelRoom',
                   wDate            = d.wDate,
                   RowID            = hr.wHotelRoomRid,
                   wCode            = hr.wRoomCd,
                   wName            = hr.wRoomName,
                   wAllotmentQty    = ISNULL(ar.wAllotmentQty, 0),
                   wBookedQty       = ISNULL(ar.wBookedQty, 0),
                   wBalanceQty      = ISNULL(ar.wAllotmentQty, 0) - ISNULL(ar.wBookedQty, 0),
                   wPendingQty      = ISNULL(rr.wPendingQty, 0),
                   wUnCompletedQty  = 0,
                   wSeqNo           = hr.wRoomSeqNo
            FROM @vDay d
            CROSS JOIN #vHotelRoom hr
            LEFT JOIN #vAllotmentRoom ar ON ar.wDate = d.wDate AND ar.wHotelRid = hr.wHotelRid AND ar.wHotelRoomRid =  hr.wHotelRoomRid
            LEFT JOIN #vRequestRoom rr ON rr.wDate = d.wDate AND rr.wHotelRid = hr.wHotelRid AND rr.wHotelRoomRid =  hr.wHotelRoomRid;

            -- 所有房間數量匯總（界面第一列房間類型要用到）
            INSERT INTO #vResult
            SELECT wType            = 'HotelRoom',
                   wDate            = '0001-01-01',
                   RowID            = hr.wHotelRoomRid,
                   wCode            = hr.wRoomCd,
                   wName            = hr.wRoomName,
                   wAllotmentQty    = SUM(r.wAllotmentQty),
                   wBookedQty       = SUM(r.wBookedQty),
                   wBalanceQty      = SUM(r.wAllotmentQty - r.wBookedQty),
                   wPendingQty      = SUM(r.wPendingQty),
                   wUnCompletedQty  = 0,
                   wSeqNo           = hr.wRoomSeqNo
            FROM #vHotelRoom hr
            LEFT JOIN #vResult r ON r.RowID = hr.wHotelRoomRid AND r.wType = 'HotelRoom'
            GROUP BY hr.wHotelRoomRid, hr.wRoomCd, hr.wRoomName, hr.wRoomSeqNo ;

            -- 刪除沒有房間配額的房間類型
            DELETE FROM #vResult WHERE wDate = '0001-01-01' AND wAllotmentQty = 0 AND wType = 'HotelRoom';
            -- 刪除6天都沒有房間配額房間類型
            DELETE vr 
            FROM #vResult vr
            LEFT JOIN #vResult r ON r.RowID = vr.RowID AND r.wDate = '0001-01-01' AND vr.wType = 'HotelRoom' AND r.wType = 'HotelRoom'
            WHERE r.RowID IS NULL AND vr.wType = 'HotelRoom';
        END
        ------------------------------------------------------------------------------

        -- 酒店列表
        ------------------------------------------------------------------------------
        IF @pDeptCd IS NOT NULL
        BEGIN
            -- 計算一個禮拜的日期
            DELETE FROM @vDay;
            INSERT INTO @vDay ( wDate )
            SELECT wDate = DATEADD(DAY, number, @pHotelStartDate)
            FROM master.dbo.spt_values
            WHERE type = 'P' AND number < 7 ;

            -- 酒店房間類型
            SELECT wHotelRid     = h.RowID,
                   wHotelRoomRid = hr.RowID,
                   wHotelCd      = h.wCode,
                   wHotelName    = h.wName,
                   wHotelSeqNo   = h.wSeqNo
            INTO #vHotel
            FROM dbo.mHotel h WITH(NOLOCK)
            INNER JOIN dbo.mHotelRoom hr WITH(NOLOCK) ON hr.wHotelRid = h.RowID
            WHERE h.wStatus = 'A'
                AND hr.wStatus = 'A'
                AND ( @pRegion IS NULL OR h.wRegion = @pRegion )
                AND ( @pIncludeLongRoom = 'Y' OR hr.wIsLongRoom <> 'Y' ); -- OP#32140，長房設定
               
            -- 房間配額數量 + 額外房
            -- 已訂數量（需求狀態 = 已完成）
            -- 2019-03-11：已訂數 = 每日房間配置的已訂房數，不是需求“完成”的房數
            SELECT d.wDate,
                   h.wHotelRid,
                   --wAllotmentQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wAllotmentQty + ad.wExtraQty, 0)), -- 如果房間每日房間配置非空，房額類型也不能為空（如果值參@sDeptCd IS NULL， 就會導致每日配置不為空，房額類型為空，此時會取到其他部門的房額）
                   --wBookedQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wBookedQty, 0))
                   wAllotmentQty = SUM(ad.wAllotmentQty + ad.wExtraQty),
                   wBookedQty = SUM(ad.wBookedQty)
            INTO #vAllotmentHotel
            FROM @vDay d
            CROSS JOIN #vHotel h
            INNER JOIN dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wRoomRid = h.wHotelRoomRid AND ad.wDate = d.wDate AND ad.wStatus = 'A'
            INNER JOIN dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A' -- 歷史記錄，原來是有效的，用完后中止，此處不需要Check狀態
            GROUP BY d.wDate, h.wHotelRid;
            
            -- 待覆數量（需求狀態=處理中，部門狀態=CS確認，CS更正）
            -- 需求數量（需求狀態 = 處理中）
            ;WITH tHotel AS (
                SELECT  wHotelRid
                FROM #vHotel 
                GROUP BY wHotelRid
            )

            SELECT d.wDate, 
                   h.wHotelRid,
                   wPendingQty = SUM(IIF(dr.wDeptStatus IN ('CS_RC', 'CS_RU', 'CS_RA', 'CS_AH', 'RC', 'CB','RA'), dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty, 0)),
                   wUnCompletedQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
            INTO #vRequestHotel
            FROM @vDay d
            CROSS JOIN dbo.eDeptReqRoom r WITH(NOLOCK)
            INNER JOIN dbo.eDeptRespRoom dr WITH(NOLOCK) ON dr.wDeptReqRoomRid = r.RowID
            INNER JOIN tHotel h ON h.wHotelRid = dr.wHotelRid
            WHERE r.wStatus = 'A' AND dr.wStatus = 'A' AND dr.wRepStatus = 'P'
                AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
                AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
                AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            GROUP BY d.wDate, h.wHotelRid
            OPTION (RECOMPILE);

            ;WITH tHotel AS (
                SELECT  wHotelRid, 
                        wHotelCd, 
                        wHotelName,
                        wHotelSeqNo
                FROM #vHotel 
                GROUP BY wHotelRid, wHotelCd, wHotelName, wHotelSeqNo
            )
            -- 房間數量
            INSERT INTO #vResult
            SELECT wType            = 'Hotel',
                   wDate            = d.wDate,
                   RowID            = h.wHotelRid,
                   wCode            = h.wHotelCd,
                   wName            = h.wHotelName,
                   wAllotmentQty    = ISNULL(SUM(ah.wAllotmentQty), 0),
                   wBookedQty       = ISNULL(SUM(ah.wBookedQty), 0),
                   wBalanceQty      = ISNULL(SUM(ah.wAllotmentQty), 0) - ISNULL(SUM(ah.wBookedQty), 0),
                   wPendingQty      = ISNULL(SUM(rh.wPendingQty), 0),
                   wUnCompletedQty  = ISNULL(SUM(rh.wUnCompletedQty), 0),
                   wSeqNo           = h.wHotelSeqNo
            FROM @vDay d
            CROSS JOIN tHotel h
            LEFT JOIN #vAllotmentHotel ah ON ah.wDate = d.wDate AND ah.wHotelRid = h.wHotelRid
            LEFT JOIN #vRequestHotel rh ON rh.wDate = d.wDate AND rh.wHotelRid = h.wHotelRid
            GROUP BY d.wDate, h.wHotelRid, h.wHotelCd, h.wHotelName, h.wHotelSeqNo;

            ;WITH cteHotel AS (
                SELECT  wHotelRid, 
                        wHotelCd, 
                        wHotelName,
                        wHotelSeqNo
                FROM #vHotel 
                GROUP BY wHotelRid, wHotelCd, wHotelName, wHotelSeqNo
            )

            -- 所有酒店數量匯總（界面第一列房間類型要用到）
            INSERT INTO #vResult
            SELECT wType            = 'Hotel',
                   wDate            = '0001-01-01',
                   RowID            = h.wHotelRid,
                   wCode            = h.wHotelCd,
                   wName            = h.wHotelName,
                   wAllotmentQty    = SUM(r.wAllotmentQty),
                   wBookedQty       = SUM(r.wBookedQty),
                   wBalanceQty      = SUM(r.wAllotmentQty - r.wBookedQty),
                   wPendingQty      = SUM(r.wPendingQty),
                   wUnCompletedQty  = SUM(r.wUnCompletedQty),
                   wSeqNo           = h.wHotelSeqNo
            FROM cteHotel h
            LEFT JOIN #vResult r ON r.RowID = h.wHotelRid AND r.wType = 'Hotel'
            GROUP BY h.wHotelRid, h.wHotelCd, h.wHotelName, h.wHotelSeqNo;

            -- 刪除沒有房間配額的房間類型
            DELETE FROM #vResult WHERE wDate = '0001-01-01' AND wAllotmentQty = 0 AND wType = 'Hotel';
            -- 刪除6天都沒有房間配額房間類型
            DELETE vr 
            FROM #vResult vr
            LEFT JOIN #vResult r ON r.RowID = vr.RowID AND r.wDate = '0001-01-01'  AND vr.wType = 'Hotel' AND r.wType = 'Hotel'
            WHERE r.RowID IS NULL AND vr.wType = 'Hotel';
        END
        ------------------------------------------------------------------------------

        -- 將結果保存，下一次修改前所有call此sp的，直接Return結果，唔使重新再計算一次
        ----------------------------------------------------------
        SET @vResultXML = (
            SELECT wType,
                   wDate,
                   RowID,
                   wCode,
                   wName,
                   wAllotmentQty,
                   wBookedQty,
                   wBalanceQty,
                   wPendingQty,
                   wUnCompletedQty,
                   wSeqNo
            FROM #vResult
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF EXISTS (SELECT 1 FROM @vDeptReqRoomFilterLog_DataSet)
        BEGIN
            SET @vXML = (
                SELECT  RowID,
                        wSPName  = @sThisSPName,
                        wParams  = @vFilterXML,
                        wResult  = CONVERT(NVARCHAR(MAX), @vResultXML),
                        RecordState = 'U'
                FROM @vDeptReqRoomFilterLog_DataSet
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END
        ELSE
        BEGIN
            SET @vXML = (
                SELECT  RowID    = 0,
                        wSPName  = @sThisSPName,
                        wParams  = @vFilterXML,
                        wResult  = CONVERT(NVARCHAR(MAX), @vResultXML),
                        RecordState = 'I'
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END
       
        IF @vXML IS NOT NULL
        BEGIN
            DECLARE @sErrCode INT,
                    @sErrMsg NVARCHAR(200);

            EXEC spa.SetDeptReqRoomFilterLog @pXML           = @vXML,
                                             @pResetResult   = 'N',
                                             @pReturnResult  = 'N',
                                             @pTestMode      = 0,
                                             @pErrCode       = @sErrCode OUTPUT,
                                             @pErrMsg        = @sErrMsg OUTPUT;
        END
        ----------------------------------------------------------

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vHotelRoom') IS NOT NULL 
            DROP TABLE #vHotelRoom;

        IF OBJECT_ID('tempdb..#vAllotmentRoom') IS NOT NULL
            DROP TABLE #vAllotmentRoom;

        IF OBJECT_ID('tempdb..#vRequestRoom') IS NOT NULL
            DROP TABLE #vRequestRoom;

        IF OBJECT_ID('tempdb..#vHotel') IS NOT NULL
            DROP TABLE #vHotel;

        IF OBJECT_ID('tempdb..#vAllotmentHotel') IS NOT NULL
            DROP TABLE #vAllotmentHotel;

        IF OBJECT_ID('tempdb..#vRequestHotel') IS NOT NULL
            DROP TABLE #vRequestHotel;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
