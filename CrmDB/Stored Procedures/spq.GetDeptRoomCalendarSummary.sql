SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptRoomCalendarSummary]
    @pFilterXML XML,
    @pLangCd VARCHAR(10) = 'zh-TW'
AS
BEGIN
    SET NOCOUNT ON;

    ------------------dbml---------------------
    --DECLARE @tResult AS TABLE (
    --    wDate           DATE NOT NULL,
    --    wAllotmentQty   INT NOT NULL,
    --    wRequestQty     INT NOT NULL,
    --    wCompletedQty   INT NOT NULL,
    --    wQueueQty       INT NOT NULL,
    --    wNewRequestQty  INT NOT NULL
    --);

    --SELECT * FROM @tResult
    ----------------End dbml-------------------
    DECLARE @sThisSPName    VARCHAR(255) = 'GetDeptRoomCalendarSummary',
            @sNow           DATETIME2(4) = dbo.fnUTC8Now();

    -- Check一下是否有舊記錄，如果有，直接取出結果，不再計算一次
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
    SELECT TOP(1)  RowID,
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
        SELECT  wDate           = T.tmp.value('@wDate',             'DATE'),
                wAllotmentQty   = T.tmp.value('@wAllotmentQty',     'INT'),
                wRequestQty     = T.tmp.value('@wRequestQty',       'INT'),
                wCompletedQty   = T.tmp.value('@wCompletedQty',     'INT'),
                wQueueQty       = T.tmp.value('@wQueueQty',         'INT'),
                wNewRequestQty  = T.tmp.value('@wNewRequestQty',    'INT')
        FROM @vResultXML.nodes('DataSet/Record') T(tmp)
        
        RETURN;
    END
    -----------------------------------------------------------------------------
    
    DECLARE @pDeptCd    VARCHAR(20),
            @pRegionCd  VARCHAR(20),
            @pHotelType VARCHAR(10),
            @pHotelRid  BIGINT,
            @pRoomRid   BIGINT,
            @pEventRid  BIGINT,
            @pStartDate DATE,
            @pEndDate   DATE,
            @pDay       INT;

    DECLARE @vDay TABLE ( wDate DATE PRIMARY KEY );

    SELECT  @pDeptCd    = T.tmp.value('@pDeptCd',    'VARCHAR(20)'),
            @pRegionCd  = T.tmp.value('@pRegionCd',  'VARCHAR(20)'),
            @pHotelType = T.tmp.value('@pHotelType', 'VARCHAR(10)'),
            @pHotelRid  = T.tmp.value('@pHotelRid',  'BIGINT'),
            @pRoomRid   = T.tmp.value('@pRoomRid',   'BIGINT'),
            @pEventRid  = T.tmp.value('@pEventRid',  'BIGINT'),
            @pStartDate = NULLIF(T.tmp.value('@pStartDate', 'VARCHAR(10)'), ''),
            @pEndDate   = NULLIF(T.tmp.value('@pEndDate',   'VARCHAR(10)'), '')
    FROM @pFilterXML.nodes('Filter') T(tmp);

    SET @pDeptCd    = NULLIF(@pDeptCd, '');
    SET @pRegionCd  = NULLIF(@pRegionCd, '');
    SET @pHotelType = NULLIF(@pHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
    SET @pHotelRid  = IIF(@pHotelRid <= 0 , NULL,  @pHotelRid);
    SET @pRoomRid   = IIF(@pRoomRid <= 0 , NULL,  @pRoomRid);
    SET @pEventRid  = IIF(@pEventRid <= 0, NULL, @pEventRid);
    SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

    -- 把日期範圍轉換成每一天
    IF @pStartDate IS NOT NULL AND @pEndDate IS NOT NULL
    BEGIN
        SET @pDay = DATEDIFF(DAY, @pStartDate, @pEndDate);
        INSERT INTO @vDay ( wDate )
        SELECT wDate = DATEADD(DAY, number, @pStartDate)
        FROM master.dbo.spt_values
        WHERE type = 'P' AND number <= @pDay ;
    END;

    -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
    SELECT  d.wDate,
            hr.wHotelRid
    INTO #vHasAllotmentHotel
    FROM @vDay AS d
    CROSS JOIN dbo.mHotelRoom AS hr WITH(NOLOCK)
    INNER JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' AND h.wStatus = 'A'
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad WITH(NOLOCK) ON ad.wRoomRid = hr.RowID AND ad.wDate = d.wDate AND ad.wStatus = 'A'
    LEFT JOIN dbo.mAllotmentGroup AS ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A'
    WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
    GROUP BY d.wDate, hr.wHotelRid
    HAVING ISNULL(SUM(ad.wAllotmentQty), 0) > 0
    OPTION(RECOMPILE);

    -- 所有酒店，所有房額總數
    SELECT  d.wDate,
            wAllotmentQty = ISNULL(SUM(ad.wAllotmentQty), 0)
    INTO #vAllotmentHotel
    FROM @vDay AS d
    CROSS JOIN dbo.mHotelRoom AS hr WITH(NOLOCK)
    INNER JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' AND h.wStatus = 'A'
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad WITH(NOLOCK) ON ad.wRoomRid = hr.RowID AND ad.wDate = d.wDate AND ad.wStatus = 'A'
    LEFT JOIN dbo.mAllotmentGroup AS ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A'
    WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = hr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = hr.RowID)
        AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ad.RowId IS NOT NULL)
              OR (@pHotelType = 'NA' AND ad.RowId IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 所有酒店，需要房額總數
    SELECT  d.wDate,
            wRequestQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vRequestHotel
    FROM @vDay AS d
    CROSS JOIN dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = dr.wHotelRid
    LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C' ) AND dr.wDeptStatus NOT IN ('RQ', 'CS_RQ')
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的需求總數
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = dr.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 所有酒店，完成房額總數
    SELECT  d.wDate,
            wCompletedQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vCompleteHotel
    FROM @vDay AS d
    CROSS JOIN dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    LEFT JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = dr.wHotelRid
    LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = dr.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 所有酒店，排隊房間總數
    SELECT  d.wDate,
            wQueueQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vQueueHotel
    FROM @vDay AS d
    CROSS JOIN dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    LEFT JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = dr.wHotelRid
    LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'P' AND dr.wDeptStatus IN ('RQ', 'CS_RQ')
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = dr.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 未處理酒店需求
    SELECT  d.wDate,
            wNewRequestQty = COUNT(1)
    INTO #vNewRequestHotel
    FROM @vDay AS d
    CROSS JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK)
    LEFT JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = r.wHotelRid
    LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = r.wHotelRid AND ah.wDate = d.wDate
    WHERE r.wStatus = 'A' AND r.wIsNewReqRoom = 'Y'
        AND (r.wStartDate = d.wDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = r.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = r.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION(RECOMPILE);

    SELECT  wDate          = d.wDate,
            wAllotmentQty  = ISNULL(ah.wAllotmentQty , 0),
            wRequestQty    = ISNULL(rh.wRequestQty, 0),
            wCompletedQty  = ISNULL(ch.wCompletedQty, 0),
            wQueueQty      = ISNULL(qh.wQueueQty, 0),
            wNewRequestQty = ISNULL(nrh.wNewRequestQty, 0)
    INTO #vResult
    FROM @vDay AS d
    LEFT JOIN #vAllotmentHotel AS ah ON ah.wDate = d.wDate
    LEFT JOIN #vRequestHotel AS rh ON rh.wDate = d.wDate
    LEFT JOIN #vCompleteHotel AS ch ON ch.wDate = d.wDate
    LEFT JOIN #vQueueHotel AS qh ON qh.wDate = d.wDate
    LEFT JOIN #vNewRequestHotel AS nrh ON nrh.wDate = d.wDate;

    -- 將結果保存，下一次修改前所有call此sp的，直接Return結果，唔使重新再計算一次
    ----------------------------------------------------------
    SET @vResultXML = (
        SELECT wDate,
               wAllotmentQty,
               wRequestQty,
               wCompletedQty,
               wQueueQty,
               wNewRequestQty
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

    -- return result
    SELECT * FROM #vResult;

    IF OBJECT_ID('tempdb..#vAllotmentHotel') IS NOT NULL
        DROP TABLE #vAllotmentHotel;

    IF OBJECT_ID('tempdb..#vRequestHotel') IS NOT NULL
        DROP TABLE #vRequestHotel;

    IF OBJECT_ID('tempdb..#vCompleteHotel') IS NOT NULL
        DROP TABLE #vCompleteHotel;

    IF OBJECT_ID('tempdb..#vQueueHotel') IS NOT NULL
        DROP TABLE #vQueueHotel;

    IF OBJECT_ID('tempdb..#vNewRequestHotel') IS NOT NULL
        DROP TABLE #vNewRequestHotel;

    IF OBJECT_ID('tempdb..#vHasAllotmentHotel') IS NOT NULL
        DROP TABLE #vHasAllotmentHotel;

    IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
        DROP TABLE #vResult;
END;
GO
