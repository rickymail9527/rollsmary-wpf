SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptRoomRequestSummaryLst]
    @pFilterXML XML,
    @pPageSize INT,
    @pPageNum INT,
    @pLangCd VARCHAR(10) = 'zh-TW'
AS
BEGIN  
	SET NOCOUNT ON;

    ------------------dbml---------------------
    --DECLARE @tResult AS TABLE (
    --    wHotelRid       BIGINT NOT NULL,
    --    wHotelCd        VARCHAR(20),
    --    wHotelName      NVARCHAR(100),
    --    wRegionCd       VARCHAR(20),
    --    wRoomRid        BIGINT,
    --    wRoomCd         VARCHAR(30),
    --    wRoomName       NVARCHAR(100),
    --    wAllotmentQty   INT NOT NULL,
    --    wRequestQty     INT NOT NULL,
    --    wCompletedQty   INT NOT NULL,
    --    wQueueQty       INT NOT NULL,
    --    wRecordCount    INT NOT NULL
    --);

    --SELECT * FROM @tResult
    ----------------End dbml-------------------
    DECLARE @sThisSPName    VARCHAR(255) = 'GetDeptRoomRequestSummaryLst',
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
        SELECT  wHotelRid       = T.tmp.value('@wHotelRid',     'BIGINT'),
                wHotelCd        = T.tmp.value('@wHotelCd',      'VARCHAR(20)'),
                wHotelName      = T.tmp.value('@wHotelName',    'NVARCHAR(100)'),
                wRegionCd       = T.tmp.value('@wRegionCd',     'VARCHAR(20)'),
                wRoomRid        = T.tmp.value('@wRoomRid',      'BIGINT'),
                wRoomCd         = T.tmp.value('@wRoomCd',       'VARCHAR(30)'),
                wRoomName       = T.tmp.value('@wRoomName',     'NVARCHAR(100)'),
                wAllotmentQty   = T.tmp.value('@wAllotmentQty', 'INT'),
                wRequestQty     = T.tmp.value('@wRequestQty',   'INT'),
                wCompletedQty   = T.tmp.value('@wCompletedQty', 'INT'),
                wQueueQty       = T.tmp.value('@wQueueQty',     'INT'),
                wRecordCount    = T.tmp.value('@wRecordCount',  'INT')
        FROM @vResultXML.nodes('DataSet/Record') T(tmp)
        
        RETURN;
    END
    -----------------------------------------------------------------------------

    DECLARE @pDeptCd    VARCHAR(20),
            @pRegionCd  VARCHAR(20),
            @pHotelType VARCHAR(10),
            @pHotelRid  BIGINT,
            @pEventRid  BIGINT,
            @pDate      DATE;

    SELECT  @pDeptCd    = T.tmp.value('@pDeptCd',    'VARCHAR(20)'),
            @pRegionCd  = T.tmp.value('@pRegionCd',  'VARCHAR(20)'),
            @pHotelType = T.tmp.value('@pHotelType', 'VARCHAR(10)'),
            @pHotelRid  = T.tmp.value('@pHotelRid',  'BIGINT'),
            @pEventRid  = T.tmp.value('@pEventRid',  'BIGINT'),
            @pDate      = T.tmp.value('@pDate',      'DATE')
    FROM @pFilterXML.nodes('Filter') T(tmp);

    SET @pDeptCd    = NULLIF(@pDeptCd, '');
    SET @pRegionCd  = NULLIF(@pRegionCd, '');
    SET @pHotelType = NULLIF(@pHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
    SET @pHotelRid  = IIF(@pHotelRid <= 0 , NULL,  @pHotelRid);
    SET @pEventRid  = IIF(@pEventRid <= 0, NULL, @pEventRid); -- 只用來計算特別事件房間的需求量、完成總數，不Filter過濾分頁
    SET @pDate      = ISNULL(@pDate, CAST(GETDATE() AS DATE));
    SET @pPageSize  = IIF(ISNULL(@pPageSize, 0) <= 0, 20, @pPageSize );
    SET @pPageNum   = IIF(ISNULL(@pPageNum, 0) <= 0, 1, @pPageNum);
    SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

    CREATE TABLE #vResult (
        wHotelRid       BIGINT,
        wHotelCd        VARCHAR(20),
        wHotelName      NVARCHAR(100),
        wRegionCd       VARCHAR(20),
        wRoomRid        BIGINT,
        wRoomCd         VARCHAR(30),
        wRoomName       NVARCHAR(100),
        wAllotmentQty   INT,
        wRequestQty     INT,
        wCompletedQty    INT,
        wQueueQty       INT,
        wRecordCount    INT
    );

    -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
    SELECT hr.wHotelRid
    INTO #vHasAllotmentHotel
    FROM dbo.mHotelRoom AS hr WITH(NOLOCK)
    INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' AND h.wStatus = 'A'
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad ON ad.wRoomRid = hr.RowID AND ad.wDate = @pDate AND ad.wStatus = 'A'
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A' -- 歷史記錄
    WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
    GROUP BY hr.wHotelRid
    HAVING ISNULL(SUM(ad.wAllotmentQty), 0) > 0
    OPTION (RECOMPILE);

    ;WITH cteHotel AS (
        SELECT  wHotelRid = h.RowID,
                wHotelCd = h.wCode,
                wHotelName = h.wName,
                wRegionCd = h.wRegion
        FROM dbo.mHotel AS h
        LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = h.RowID
        WHERE h.wStatus = 'A'
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = h.RowID)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
    ),
    cteCount AS (
        SELECT wRecordCount = COUNT(1) FROM cteHotel
    )

    SELECT  wHotelRid,
            wHotelCd,
            wHotelName,
            wRegionCd,
            wRecordCount
    INTO #vHotel
    FROM cteHotel, cteCount
    ORDER BY wHotelRid
    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);

    -- 如果沒有指定酒店，返回【全部酒店】的Record， 此句要放在#vHotel之後（要取記錄總數量）
    IF(@pHotelRid IS NULL)
    BEGIN
        DECLARE @sRecordCount   INT;
        DECLARE @sAllotmentQty  INT;
        DECLARE @sRequestQty    INT;
        DECLARE @sCompleteQty   INT;
        DECLARE @sQueueQty      INT;

        -- 酒店總數
        SELECT TOP(1) @sRecordCount = wRecordCount FROM #vHotel;

        -- 所有酒店，所有房額總數
        SELECT @sAllotmentQty = ISNULL(SUM(ad.wAllotmentQty), 0)
        FROM dbo.mHotelRoom AS hr 
        INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' AND h.wStatus = 'A'
        LEFT JOIN dbo.eAllotmentHotelDaily AS ad ON ad.wRoomRid = hr.RowID AND ad.wDate = @pDate AND ad.wStatus = 'A'
        LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd -- AND ag.wStatus = 'A'
        WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ad.RowId IS NOT NULL)
              OR (@pHotelType = 'NA' AND ad.RowId IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
        OPTION (RECOMPILE);

        -- 所有酒店，需要房額總數
        SELECT @sRequestQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
        FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
        INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid
        WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C' ) AND dr.wDeptStatus NOT IN ('RQ', 'CS_RQ')
            AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
            AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的需求總數
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
        OPTION (RECOMPILE);

        -- 所有酒店，完成房額總數
        SELECT @sCompleteQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
        FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
        INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid
        WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
            AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
            AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
        OPTION (RECOMPILE);

        -- 所有酒店，排隊房額總數
        SELECT @sQueueQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
        FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
        INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        LEFT JOIN #vHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid
        WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'P' AND dr.wDeptStatus IN ('RQ', 'CS_RQ')
            AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
            AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
        OPTION (RECOMPILE);

        INSERT INTO #vResult (
            wHotelRid,
            wHotelCd,
            wHotelName,
            wRegionCd,
            wRoomRid,
            wRoomCd,
            wRoomName,
            wAllotmentQty,
            wRequestQty,
            wCompletedQty,
            wQueueQty,
            wRecordCount
       )
       SELECT   wHotelRid     = -1,
                wHotelCd      = '',
                wHotelName    = N'全部酒店',
                wRegionCd     = '',
                wRoomRid      = -1,
                wRoomCd       = '',
                wRoomName     = N'',
                wAllotmentQty = ISNULL(@sAllotmentQty, 0),
                wRequestQty   = ISNULL(@sRequestQty,   0),
                wCompletedQty  = ISNULL(@sCompleteQty, 0),
                wQueueQty     = ISNULL(@sQueueQty,     0),
                wRecordCount  = ISNULL(@sRecordCount,  0);
    END;

    -- 房間總配額數量（區分房型，不區分房名稱）
    SELECT  wHotelRid = hr.wHotelRid,
            wRoomRid = hr.RowID,
            wRoomCd = hr.wCode,
            wRoomName = hr.wName,
            wAllotmentQty = SUM(IIF((ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL)), ISNULL(ad.wAllotmentQty, 0), 0)) -- 如果房間每日房間配置非空，房額類型也不能為空（如果值參@pDeptCd IS NULL， 就會導致每日配置不為空，房額類型為空，此時會取到其他部門的房額）
    INTO #vAllotmentHotel
    FROM dbo.mHotelRoom AS hr
    INNER JOIN #vHotel AS h ON h.wHotelRid = hr.wHotelRid AND hr.wStatus = 'A'
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad ON ad.wRoomRid = hr.RowID AND ad.wDate = @pDate AND ad.wStatus = 'A' -- 房間類型不管有沒有停用，都要Select出來，只是房額數量=0
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDeptCd --AND ag.wStatus = 'A'
    GROUP BY hr.wHotelRid, hr.RowID, hr.wCode, hr.wName
    OPTION (RECOMPILE);

    -- 需求數量
    SELECT  dr.wHotelRid,
            dr.wRoomRid,
            wRequestQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vRequestHotel
    FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    INNER JOIN #vHotel AS h ON h.wHotelRid = dr.wHotelRid
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C')
        AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的需求總數
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
    GROUP BY dr.wHotelRid, dr.wRoomRid
    OPTION (RECOMPILE);
    
    -- 完成數量
    SELECT  dr.wHotelRid,
            dr.wRoomRid,
            wCompletedQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vCompleteHotel
    FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    INNER JOIN #vHotel AS h ON h.wHotelRid = dr.wHotelRid
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
        AND (dr.wStartDate <= @pDate  AND @pDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
    GROUP BY dr.wHotelRid, dr.wRoomRid
    OPTION (RECOMPILE);

    -- 排隊數量
    SELECT  dr.wHotelRid,
            dr.wRoomRid,
            wQueueQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
    INTO #vQueueHotel
    FROM dbo.eDeptRespRoom AS dr WITH(NOLOCK)
    INNER JOIN dbo.eDeptReqRoom AS r WITH(NOLOCK) ON r.RowID = dr.wDeptReqRoomRid
    INNER JOIN #vHotel AS h ON h.wHotelRid = dr.wHotelRid
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wDeptStatus = 'CS_RQ'
        AND (dr.wStartDate <= @pDate  AND @pDate < dr.wEndDate)
        AND (@pEventRid IS NULL OR @pEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
    GROUP BY dr.wHotelRid, dr.wRoomRid
    OPTION (RECOMPILE);
   
   -- 設置有房額的的酒店
   INSERT INTO #vResult (
        wHotelRid,
        wHotelCd,
        wHotelName,
        wRegionCd,
        wRoomRid,
        wRoomCd,
        wRoomName,
        wAllotmentQty,
        wRequestQty,
        wCompletedQty,
        wQueueQty,
        wRecordCount
   )
    SELECT  h.wHotelRid,
            h.wHotelCd,
            h.wHotelName,
            h.wRegionCd,
            ISNULL(ta.wRoomRid, 0),
            ISNULL(ta.wRoomCd, ''),
            ISNULL(ta.wRoomName, ''),
            ISNULL(ta.wAllotmentQty, 0),
            ISNULL(rh.wRequestQty, 0),
            ISNULL(ch.wCompletedQty, 0),
            ISNULL(qh.wQueueQty, 0),
            ISNULL(h.wRecordCount, 0)
    FROM #vHotel AS h
    LEFT JOIN #vAllotmentHotel AS ta ON ta.wHotelRid = h.wHotelRid
    LEFT JOIN #vRequestHotel AS rh ON rh.wHotelRid = h.wHotelRid AND rh.wRoomRid = ta.wRoomRid AND rh.wRoomRid > 0
    LEFT JOIN #vCompleteHotel AS ch ON ch.wHotelRid = h.wHotelRid AND ch.wRoomRid = ta.wRoomRid AND ch.wRoomRid > 0
    LEFT JOIN #vQueueHotel AS qh ON qh.wHotelRid = h.wHotelRid AND qh.wRoomRid = ta.wRoomRid AND qh.wRoomRid > 0
    OPTION(RECOMPILE);

    -- 需求沒有選擇房間類型，此時數量只加在酒店總數上，不會顯示在房間類型,此時會出現酒店下所有房間類型下的總數和不等於酒店總數
    -- 沒有房間類型的酒店也可以下訂單
    INSERT INTO #vResult (
        wHotelRid,
        wHotelCd,
        wHotelName,
        wRegionCd,
        wRoomRid,
        wRoomCd,
        wRoomName,
        wAllotmentQty,
        wRequestQty,
        wCompletedQty,
        wQueueQty,
        wRecordCount
   )
    SELECT  h.wHotelRid,
            h.wHotelCd,
            h.wHotelName,
            h.wRegionCd,
            wRoomRid = 0,
            wRoomCd = '',
            wRoomName = '',
            wAllotmentQty = 0,
            ISNULL(rh.wRequestQty, 0),
            ISNULL(ch.wCompletedQty, 0),
            ISNULL(qh.wQueueQty, 0),
            ISNULL(h.wRecordCount, 0)
    FROM #vHotel AS h
    LEFT JOIN #vRequestHotel AS rh ON rh.wHotelRid = h.wHotelRid AND rh.wRoomRid <= 0
    LEFT JOIN #vCompleteHotel AS ch ON ch.wHotelRid = h.wHotelRid AND ch.wRoomRid <= 0
    LEFT JOIN #vQueueHotel AS qh ON qh.wHotelRid = h.wHotelRid AND qh.wRoomRid <= 0
    WHERE rh.wHotelRid IS NOT NULL OR ch.wHotelRid IS NOT NULl AND qh.wHotelRid IS NOT NULL
    OPTION(RECOMPILE);

    -- 將結果保存，下一次修改前所有call此sp的，直接Return結果，唔使重新再計算一次
    ----------------------------------------------------------
    SET @vResultXML = (
        SELECT wHotelRid,
               wHotelCd,
               wHotelName,
               wRegionCd,
               wRoomRid,
               wRoomCd,
               wRoomName,
               wAllotmentQty,
               wRequestQty,
               wCompletedQty,
               wQueueQty,
               wRecordCount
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

    IF OBJECT_ID('tempdb..#vHotel') IS NOT NULL
        DROP TABLE #vHotel;

    IF OBJECT_ID('tempdb..#vAllotmentHotel') IS NOT NULL
        DROP TABLE #vAllotmentHotel;

    IF OBJECT_ID('tempdb..#vRequestHotel') IS NOT NULL
        DROP TABLE #vRequestHotel;

    IF OBJECT_ID('tempdb..#vCompleteHotel') IS NOT NULL
        DROP TABLE #vCompleteHotel;

    IF OBJECT_ID('tempdb..#vQueueHotel') IS NOT NULL
        DROP TABLE #vQueueHotel;

    IF OBJECT_ID('tempdb..#vHasAllotmentHotel') IS NOT NULL
        DROP TABLE #vHasAllotmentHotel;

    IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
        DROP TABLE #vResult;
END;
GO
