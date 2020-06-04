SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetDeptReqRoomSummary]
    @pFilterXML XML
AS
    BEGIN
        SET NOCOUNT ON;

        --------------------dbml------------------------
        --DECLARE @vResult TABLE (
        --    wUnFollowedQty   INT NOT NULL,
        --    wUnCompletedQty  INT NOT NULL,
        --    wPendingQty      INT NOT NULL,
        --    wTUnFollowedQty  INT NOT NULL,
        --    wTUnCompletedQty INT NOT NULL,
        --    wTPendingQty     INT NOT NULL,
        --    wPUnFollowedQty  INT NOT NULL,
        --    wPUnCompletedQty INT NOT NULL,
        --    wPPendingQty     INT NOT NULL
        --);

        --SELECT * FROM @vResult;
        ------------------END dbml----------------------

        DECLARE @sThisSPName    VARCHAR(255) = 'GetDeptReqRoomSummary',
                @sNow           DATETIME2(4) = dbo.fnUTC8Now();

        -- Result
        DECLARE @vUnFollowedQty     INT,
                @vUnCompletedQty    INT,
                @vPendingQty        INT,
                @vTUnFollowedQty    INT,
                @vTUnCompletedQty   INT,
                @vTPendingQty       INT,
                @vPUnFollowedQty    INT,
                @vPUnCompletedQty   INT,
                @vPPendingQty       INT;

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
        ORDER BY wUpdDt DESC;
            
        SET @vResultXML = (SELECT TOP(1) CONVERT(XML, NULLIF(wResult, '')) FROM @vDeptReqRoomFilterLog_DataSet);
        
        IF @vResultXML IS NOT NULL
        BEGIN
            SELECT  @vUnFollowedQty     = T.tmp.value('@wUnFollowedQty',    'INT'),
                    @vUnCompletedQty    = T.tmp.value('@wUnCompletedQty',   'INT'),
                    @vPendingQty        = T.tmp.value('@wPendingQty',       'INT'),
                    @vTUnFollowedQty    = T.tmp.value('@wTUnFollowedQty',   'INT'),
                    @vTUnCompletedQty   = T.tmp.value('@wTUnCompletedQty',  'INT'),
                    @vTPendingQty       = T.tmp.value('@wTPendingQty',      'INT'),
                    @vPUnFollowedQty    = T.tmp.value('@wPUnFollowedQty',   'INT'),
                    @vPUnCompletedQty   = T.tmp.value('@wPUnCompletedQty',  'INT'),
                    @vPPendingQty       = T.tmp.value('@wPPendingQty',      'INT')
            FROM @vResultXML.nodes('DataSet/Record') T(tmp);

            SELECT  wUnFollowedQty   = ISNULL(@vUnFollowedQty, 0), 
                    wUnCompletedQty  = ISNULL(@vUnCompletedQty, 0), 
                    wPendingQty      = ISNULL(@vPendingQty, 0),
                    wTUnFollowedQty  = ISNULL(@vTUnFollowedQty, 0), 
                    wTUnCompletedQty = ISNULL(@vTUnCompletedQty, 0), 
                    wTPendingQty     = ISNULL(@vTPendingQty, 0),
                    wPUnFollowedQty  = ISNULL(@vPUnFollowedQty, 0), 
                    wPUnCompletedQty = ISNULL(@vPUnCompletedQty, 0), 
                    wPPendingQty     = ISNULL(@vPPendingQty, 0);

            RETURN;
        END
        -----------------------------------------------------------------------------

        DECLARE @pDeptCd            VARCHAR(30),
                @pAgentCodeIn       VARCHAR(14),
                @pEventType         VARCHAR(30),
                @pEventRid          BIGINT,
                @pRequestNo         VARCHAR(30),
                @pRequestStatus     VARCHAR(30),
                @pCheckInDate       DATE,
                @pCheckOutDate      DATE,
                @pRegionCd          VARCHAR(30),
                @pHotelRid          BIGINT,
                @pHotelRoomRid      BIGINT,
                @pFollowDeptCd      VARCHAR(30),
                @pFollowStaffRid    BIGINT,
                @pApplyStaffRid     BIGINT,
                @pDeptStatus        VARCHAR(20),
                @pHotelRefNo        VARCHAR(30),
                @pDeptReqRoomRid    BIGINT,
                @pIsNewOnly         CHAR(1),
                @pIsHightlyAgent    CHAR(1);

        SELECT  @pDeptCd            = T.tmp.value('@pDeptCd',             'VARCHAR(30)'),
                @pAgentCodeIn       = T.tmp.value('@pAgentCodeIn',        'VARCHAR(14)'),
                @pEventType         = T.tmp.value('@pEventType',          'VARCHAR(30)'),
                @pEventRid          = T.tmp.value('@pEventRid',           'BIGINT'),
                @pRequestNo         = T.tmp.value('@pRequestNo',          'VARCHAR(30)'),
                @pRequestStatus     = T.tmp.value('@pRequestStatus',      'VARCHAR(30)'),
                @pCheckInDate       = NULLIF(T.tmp.value('@pCheckInDate', 'VARCHAR(20)'), ''),
                @pCheckOutDate      = NULLIF(T.tmp.value('@pCheckOutDate','VARCHAR(20)'), ''),
                @pRegionCd          = T.tmp.value('@pRegionCd',           'VARCHAR(30)'),
                @pHotelRid          = T.tmp.value('@pHotelRid',           'BIGINT'),
                @pHotelRoomRid      = T.tmp.value('@pHotelRoomRid',       'BIGINT'),
                @pFollowDeptCd      = T.tmp.value('@pFollowDeptCd',       'VARCHAR(30)'),
                @pFollowStaffRid    = T.tmp.value('@pFollowStaffRid',     'BIGINT'),
                @pApplyStaffRid     = T.tmp.value('@pApplyStaffRid',      'BIGINT'),
                @pDeptStatus        = T.tmp.value('@pDeptStatus',         'VARCHAR(20)'),
                @pHotelRefNo        = T.tmp.value('@pHotelRefNo',         'VARCHAR(30)'),
                @pDeptReqRoomRid    = T.tmp.value('@pDeptReqRoomRid',     'BIGINT'),
                @pIsNewOnly         = T.tmp.value('@pIsNewOnly',          'CHAR(1)'),
                @pIsHightlyAgent    = T.tmp.value('@pIsHightlyAgent',     'CHAR(1)')
        FROM @pFilterXML.nodes('Filter') T(tmp);
        
        SET @pDeptCd            = NULLIF(@pDeptCd, '');
        SET @pAgentCodeIn       = NULLIF(@pAgentCodeIn, '');
        SET @pEventType         = ISNULL(@pEventType, '');
        SET @pEventRid          = NULLIF(@pEventRid, 0);
        SET @pRequestNo         = NULLIF(@pRequestNo,'');
        SET @pRequestStatus     = NULLIF(@pRequestStatus, '');
        SET @pRegionCd          = NULLIF(@pRegionCd, '');
        SET @pHotelRid          = NULLIF(@pHotelRid, 0);
        SET @pHotelRoomRid      = NULLIF(@pHotelRoomRid, 0);
        SET @pFollowDeptCd      = NULLIF(@pFollowDeptCd, '');
        SET @pFollowStaffRid    = NULLIF(@pFollowStaffRid, 0);
        SET @pApplyStaffRid     = NULLIF(@pApplyStaffRid, 0);
        SET @pDeptStatus        = NULLIF(@pDeptStatus, '');
        SET @pHotelRefNo        = NULLIF(@pHotelRefNo, '');
        SET @pDeptReqRoomRid    = NULLIF(@pDeptReqRoomRid, 0);
        SET @pIsNewOnly         = IIF(@pIsNewOnly NOT IN ('Y', 'N'), NULL, @pIsNewOnly);
        SET @pIsHightlyAgent    = IIF(@pIsHightlyAgent NOT IN ('Y', 'N'), NULL, @pIsHightlyAgent);

        CREATE TABLE #vDeptReqRoom ( RowID BIGINT PRIMARY KEY(RowID) );

        -- 2019-05-17：OP#28681，日期、酒店以細單作為搜索，不要大單
        -----------------------------------------------------------------------------
        INSERT INTO #vDeptReqRoom(RowID)
        SELECT req.RowID
        FROM dbo.eDeptReqRoom AS req WITH(NOLOCK)
        INNER JOIN RollsMary.dbo.mAgent AS ma WITH(NOLOCK) ON ma.wAgentCodeIn  = req.wAgentCodeIn
        LEFT JOIN dbo.eDeptRespRoom AS rep WITH(NOLOCK) ON rep.wDeptReqRoomRid = req.RowID AND rep.wStatus = 'A'
        LEFT JOIN dbo.eBooking AS eb WITH(NOLOCK) ON eb.RowID = rep.wBookingRid
        LEFT JOIN dbo.mHotel AS h WITH(NOLOCK) ON h.RowID = rep.wHotelRid
        LEFT JOIN dbo.mEvent me WITH(NOLOCK) ON me.RowID = req.wEventRid AND me.wStatus = 'A'
        LEFT JOIN RollsMary.dbo.mAgentIdentity AS mi WITH(NOLOCK) ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wValue = 'Y' AND (mi.wType = 'STAR' OR mi.wType = 'HIGHLY_VALUED')
        WHERE req.wStatus = 'A'
            AND (@pAgentCodeIn IS NULL OR ma.wAgentCode = @pAgentCodeIn Or ma.wAgentCode_Old = @pAgentCodeIn Or ma.wAgentCode_Src = @pAgentCodeIn Or ma.wAgentCode_Display = @pAgentCodeIn)
            AND ((@pDeptCd IS NULL AND (@pRequestNo IS NOT NULL OR @pDeptReqRoomRid IS NOT NULL)) OR @pDeptCd = req.wRequestDepartment) -- 部門為空時， 預訂編號不允許為空（精確單號查詢）
            AND (@pRequestNo IS NULL OR @pRequestNo = req.wRequestNo)
            AND (@pDeptReqRoomRid IS NULL OR @pDeptReqRoomRid = req.RowID)
            AND (@pHotelRefNo IS NULL OR @pHotelRefNo = eb.wRefNo)
            AND (@pRequestStatus IS NULL OR @pRequestStatus = req.wReqStatus OR @pRequestStatus = rep.wRepStatus)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = rep.wHotelRid)
            AND (@pHotelRoomRid IS NULL OR @pHotelRoomRid = rep.wRoomRid)
            AND (@pFollowDeptCd IS NULL OR @pFollowDeptCd = req.wDeptFollowedCode)
            AND (@pFollowStaffRid IS NULL OR @pFollowStaffRid = req.wStaffFollowedRid)
            AND (@pApplyStaffRid IS NULL OR @pApplyStaffRid = req.wApplyStaffRid)
            AND (@pDeptStatus IS NULL OR @pDeptStatus = rep.wDeptStatus)
            AND (@pIsNewOnly IS NULL OR @pIsNewOnly = req.wIsNewReqRoom)
            AND (@pIsHightlyAgent IS NULL OR (@pIsHightlyAgent = 'N' AND mi.RowID IS NULL) OR (@pIsHightlyAgent = 'Y' AND mi.RowID IS NOT NULL))
            AND ((@pEventType = 'PRIORITY' AND me.RowID IS NOT NULL AND @sNow <= me.wEndDate AND req.wCrtDt < me.wBookingEndDate) -- 優先
              OR (@pEventType = 'HOLIDAY' AND me.RowID IS NOT NULL AND @sNow <= me.wEndDate AND req.wCrtDt > me.wBookingEndDate) -- 節日
              OR ((@pEventType = 'ALL' OR (@pEventType = 'NORMAL' AND req.wEventRid = 0)) -- 全部/一般
                AND ((@pCheckInDate IS NULL AND @pCheckOutDate IS NULL)
                  OR (@pCheckInDate IS NOT NULL AND @pCheckOutDate IS NULL AND @pCheckInDate < rep.wEndDate)
                  OR (@pCheckInDate IS NULL AND @pCheckOutDate IS NOT NULL AND @pCheckOutDate >= rep.wStartDate)
                  OR (@pCheckInDate <= @pCheckOutDate AND NOT (@pCheckInDate >= rep.wEndDate OR @pCheckOutDate < rep.wStartDate))
                )
              )
            )
        GROUP BY req.RowID
        OPTION(RECOMPILE);
        -----------------------------------------------------------------------------
        
        -- 未跟進
        SELECT  @vUnFollowedQty     = SUM(1),
                @vTUnFollowedQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'T', 1, 0)),
                @vPUnFollowedQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'P', 1, 0))
        FROM (
            SELECT dr.RowID, dr.wRequestNo
            FROM #vDeptReqRoom vdr
            INNER JOIN dbo.eDeptReqRoom dr WITH(NOLOCK) ON dr.RowID = vdr.RowID
            WHERE dr.wReqStatus = 'P'
                AND dr.wStaffFollowedRid <= 0
            GROUP BY dr.RowID, dr.wRequestNo
        ) tmp;
        
        -- 跟進、未完成
        SELECT  @vUnCompletedQty     = SUM(1),
                @vTUnCompletedQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'T', 1, 0)),
                @vPUnCompletedQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'P', 1, 0))
        FROM (
            SELECT dr.RowID, dr.wRequestNo
            FROM #vDeptReqRoom vdr
            INNER JOIN dbo.eDeptReqRoom dr WITH(NOLOCK) ON dr.RowID = vdr.RowID
            WHERE dr.wReqStatus = 'P'
                AND dr.wStaffFollowedRid > 0
            GROUP BY dr.RowID, dr.wRequestNo
        ) tmp;

        -- 待覆
        SELECT  @vPendingQty     = SUM(1),
                @vTPendingQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'T', 1, 0)),
                @vPPendingQty    = SUM(IIF(LEFT(tmp.wRequestNo, 1) = 'P', 1, 0))
        FROM (
            SELECT dr.RowID, dr.wRequestNo
            FROM #vDeptReqRoom vdr
            INNER JOIN dbo.eDeptReqRoom dr WITH(NOLOCK) ON dr.RowID = vdr.RowID
            INNER JOIN dbo.eDeptRespRoom drr WITH(NOLOCK) ON drr.wDeptReqRoomRid = dr.RowID
            WHERE dr.wReqStatus = 'P'
                AND drr.wStatus = 'A'
                AND drr.wDeptStatus IN ('CS_RU', 'CS_RC', 'CS_ST')
            GROUP BY dr.RowID, dr.wRequestNo
        ) tmp;

        -- 將結果保存，下一次修改前所有call此sp的，直接Return結果，唔使重新再計算一次
        ----------------------------------------------------------
        SET @vResultXML = (
            SELECT  wUnFollowedQty   = ISNULL(@vUnFollowedQty, 0), 
                    wUnCompletedQty  = ISNULL(@vUnCompletedQty, 0), 
                    wPendingQty      = ISNULL(@vPendingQty, 0),
                    wTUnFollowedQty  = ISNULL(@vTUnFollowedQty, 0), 
                    wTUnCompletedQty = ISNULL(@vTUnCompletedQty, 0), 
                    wTPendingQty     = ISNULL(@vTPendingQty, 0),
                    wPUnFollowedQty  = ISNULL(@vPUnFollowedQty, 0), 
                    wPUnCompletedQty = ISNULL(@vPUnCompletedQty, 0), 
                    wPPendingQty     = ISNULL(@vPPendingQty, 0)
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        IF EXISTS (SELECT 1 FROM @vDeptReqRoomFilterLog_DataSet)
        BEGIN
            SET @vXML = (
                SELECT  RowID,
                        wSPName  = @sThisSPName,
                        wParams  = @vFilterXML,
                        wResult  = CONVERT(NVARCHAR(4000), @vResultXML),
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
                        wResult  = CONVERT(NVARCHAR(4000), @vResultXML),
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
        SELECT  wUnFollowedQty   = ISNULL(@vUnFollowedQty, 0), 
                wUnCompletedQty  = ISNULL(@vUnCompletedQty, 0), 
                wPendingQty      = ISNULL(@vPendingQty, 0),
                wTUnFollowedQty  = ISNULL(@vTUnFollowedQty, 0), 
                wTUnCompletedQty = ISNULL(@vTUnCompletedQty, 0), 
                wTPendingQty     = ISNULL(@vTPendingQty, 0),
                wPUnFollowedQty  = ISNULL(@vPUnFollowedQty, 0), 
                wPUnCompletedQty = ISNULL(@vPUnCompletedQty, 0), 
                wPPendingQty     = ISNULL(@vPPendingQty, 0);

        IF OBJECT_ID('tempdb..#vDeptReqRoom') IS NOT NULL
            DROP TABLE #vDeptReqRoom;
    END
GO
