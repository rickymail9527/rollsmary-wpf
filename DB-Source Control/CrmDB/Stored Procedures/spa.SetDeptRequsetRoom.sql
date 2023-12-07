SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeptRequsetRoom]
    @pXML           XML ,
    @pActionType    CHAR(1) , -- I/U/D
    @pMainCompNo    INT ,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT = 0,
    @pErrCode       INT = 0 OUTPUT ,
    @pErrMsg        NVARCHAR(200) = '' OUTPUT 
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        -- SELECT * FROM dbo.eDeptReqRoom
        -------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'eDeptReqRoom' ,-- For RowID
                @sBeginTranCount    INT = 0 ,
                @sRecCount          INT = 0 ,
                @sRuningIndex       INT = 1 ,
                @sRowID             BIGINT = 0 ,
                @sRequestNo         VARCHAR(30),
                @sDeptRespXML       XML,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);
             
        DECLARE @sHotelRoomRid      BIGINT,
                @sStartDate         DATE,
                @sEndDate           DATE,
                @sTotalAmount       NUMERIC(18, 4) = 0;
        
        SELECT  wRowNum             = ROW_NUMBER() OVER ( ORDER BY @sNow ) ,
                RowID               = T.tmp.value('@RowID',                 'BIGINT'),
                wRequestNo          = T.tmp.value('@wRequestNo',            'VARCHAR(30)'),
                wRequestDepartment  = T.tmp.value('@wRequestDepartment',    'VARCHAR(30)'), -- 需要提供房間的部門
                wAgentCodeIn        = T.tmp.value('@wAgentCodeIn',          'VARCHAR(14)'),
                wHotelRid           = T.tmp.value('@wHotelRid',             'BIGINT'),
                wRoomRid            = T.tmp.value('@wRoomRid',              'BIGINT'),
                wBigBedQty          = T.tmp.value('@wBigBedQty',            'INT'),
                wTwinBedQty         = T.tmp.value('@wTwinBedQty',           'INT'),
                wSuiteRoom1Qty      = T.tmp.value('@wSuiteRoom1Qty',        'INT'),
                wSuiteRoom2Qty      = T.tmp.value('@wSuiteRoom2Qty',        'INT'),
                wSuiteRoom3Qty      = T.tmp.value('@wSuiteRoom3Qty',        'INT'),
                wDayOfStay          = T.tmp.value('@wDayOfStay',            'INT'),
                wStartDate          = T.tmp.value('@wStartDate',            'DATE'),
                wEndDate            = T.tmp.value('@wEndDate',              'DATE'),
                wRemark             = T.tmp.value('@wRemark',               'NVARCHAR(4000)'),
                wStatus             = T.tmp.value('@wStatus',               'VARCHAR(20)'),
                wRespFlag           = T.tmp.value('@wRespFlag',             'CHAR(1)'),
                wCrtDt              = T.tmp.value('@wCrtDt',                'DATETIME2(7)'),
                wUpdBy              = T.tmp.value('@wUpdBy',                'BIGINT'),
                wEventRid           = T.tmp.value('@wEventRid',             'BIGINT'),
                wIsNewReqRoom       = T.tmp.value('@wIsNewReqRoom',         'CHAR(1)'),
                wIsCancel           = T.tmp.value('@wIsCancel',             'CHAR(1)'),
                wCancelDt           = T.tmp.value('@wCancelDt',             'DATETIME2(7)'),
                wTotalAmt           = T.tmp.value('@wTotalAmt',             'NUMERIC(18, 4)'),
                wApplyStaffRid      = T.tmp.value('@wApplyStaffRid',        'BIGINT'), -- 要求同事（助理）
                wApplyDepartment    = T.tmp.value('@wApplyDepartment',      'VARCHAR(20)'), -- 要求部門（提出房間需求的部門，一般是登錄者所有的部門）
                wGUID               = T.tmp.value('@wGUID',                 'VARCHAR(36)'),
                wServiceRemark      = T.tmp.value('@wServiceRemark',        'NVARCHAR(1024)'), -- 服務備註，OP#36975
                wIsTestMode         = T.tmp.value('@wIsTestMode',           'CHAR(1)'), -- 模擬標識，OP#31519
                wIsReqBooking       = T.tmp.value('@wIsReqBooking',         'CHAR(1)'),
                wIsSunTrip          = T.tmp.value('@wIsSunTrip',            'CHAR(1)'),
                wDeptFollowedCode   = T.tmp.value('@wDeptFollowedCode',     'VARCHAR(20)'), -- 2019-02-23： OP#25033， 跟進部門 = 'ROOM'
                wNewStaffFollowedRid= T.tmp.value('@wStaffFollowedRid',     'BIGINT'),
                wOldStaffFollowedRid= CONVERT(BIGINT, 0) -- OP#35514，有跟進人，API send message至要求人sunpeople IM上
        INTO #vDeptReqRoom_DataSet
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        UPDATE tmp
        SET wOldStaffFollowedRid = req.wStaffFollowedRid
        FROM #vDeptReqRoom_DataSet tmp
        INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.RowID
        WHERE @pActionType = 'U';

        ------------------------------------------- Checking -------------------------------------------
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType NOT IN ('I', 'U', 'D')
            SET @sErrMsg = N'非法操作！';

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('U', 'D') AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE NULLIF(NULLIF(wGUID, ''), '00000000-0000-0000-0000-000000000000') IS NULL)
            SET @sErrMsg = N'wGUID is null';
        
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('U', 'D') AND EXISTS ( SELECT 1 FROM #vDeptReqRoom_DataSet tmp INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.RowID WHERE req.wGUID <> tmp.wGUID)
            SET @sErrMsg = N'需求訂單已被修改';

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE NULLIF(wRequestDepartment, '') IS NULL)
            SET @sErrMsg = N'預訂部門不能為空'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE NULLIF(wStartDate, '0001-01-01') IS NULL)
            SET @sErrMsg = N'入住日期不能為空'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE NULLIF(wEndDate, '0001-01-01') IS NULL)
            SET @sErrMsg = N'退房日期不能為空'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE wEndDate <= wStartDate)
            SET @sErrMsg = N'入住日期不能大於退房日期'
            
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType = 'D' AND EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet tmp INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.RowID WHERE req.wStaffFollowedRid > 0)
            SET @sErrMsg = N'需求訂單已跟進，不能刪除';
        ----------------------------------------- END Checking -----------------------------------------

        -- OP#31519，特別事件的條件 更改為 事件預訂日期內VIP下的訂單and預訂日子在特別日子日期內的訂單 直接落入有效的特別事件內. (需求申請內的訂單計算創建時間)
        ----------------------------------------------------------------------------------
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U')
        BEGIN
            DECLARE @sEventRID       BIGINT,
                    @sBookingStartDt DATE,
                    @sBookingEndDt   DATE;

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM #vDeptReqRoom_DataSet);
            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                SET @sEventRID  = NULL;
                SET @sStartDate = NULL;
                SET @sEndDate   = NULL;

                SELECT  @sStartDate = wStartDate,
                        @sEndDate   = wEndDate
                FROM #vDeptReqRoom_DataSet tmp
                WHERE tmp.wRequestNo NOT LIKE 'T%' -- 非SUNTrip
                    AND tmp.wRowNum = @sRuningIndex;
                    
                -- Map入住日期最小的事件
                IF @sStartDate IS NOT NULL AND @sEndDate IS NOT NULL
                BEGIN
                    SELECT TOP(1) @sEventRID = RowID,
                                  @sBookingStartDt = wBookingStartDate,
                                  @sBookingEndDt = wBookingEndDate
                    FROM dbo.mEvent WITH(NOLOCK)
                    WHERE wStatus ='A' AND wType = 'MD'
                        AND ( (wStartDate <= @sStartDate AND @sStartDate <= wEndDate)
                           OR (wStartDate < @sEndDate AND @sEndDate <= wEndDate)
                           OR (@sStartDate <= wStartDate AND wStartDate < @sEndDate)
                           OR (@sStartDate <= wEndDate AND wEndDate <= @sEndDate)
                        )
                    ORDER BY wStartDate; -- 只Map開始日期最小的事件
                END

                -- 不是VIP下的單，全部Map為：一般(RowID = 0)
                UPDATE tmp
                SET wEventRid = ISNULL(@sEventRID, 0),
                    wIsTestMode = ISNULL(tmp.wIsTestMode, IIF(mu.wDept = 'HOUSEKEEPER' AND @sEventRID > 0 AND (@sBookingEndDt IS NULL OR @sBookingEndDt >= CONVERT(DATE, @sNow)), 'Y', 'N'))
                FROM #vDeptReqRoom_DataSet tmp
                LEFT JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = tmp.wApplyStaffRid
                WHERE wRowNum = @sRuningIndex;

                SET @sRuningIndex = @sRuningIndex + 1;
            END
        END
        ----------------------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
                
            IF NULLIF(@sErrMsg, '') IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            IF @pActionType = 'I'
            BEGIN
                IF NOT EXISTS(SELECT 1 FROM sys.objects WHERE OBJECT_ID = OBJECT_ID('seqeDeptReqRoom') AND type = 'SO')
                    CREATE SEQUENCE seqeDeptReqRoom START WITH 10000 INCREMENT BY 1 MAXVALUE 99999999999999    

                ----------------------------------------- 獲取RowID，需求編號 -----------------------------------------
                SET @sRuningIndex = 1;
                SET  @sRecCount = (SELECT COUNT(1) FROM #vDeptReqRoom_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    -- RowID
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                    -- 需求編號
                    SET @sRequestNo = FORMAT(NEXT VALUE FOR dbo.seqeDeptReqRoom, '00000000')
                            
                    UPDATE  #vDeptReqRoom_DataSet
                    SET RowID      = @sRowID, 
                        wRequestNo = CASE WHEN ISNULL(wIsReqBooking, 'N') = 'Y' THEN 'P' + @sRequestNo
                                          WHEN ISNULL(wIsSunTrip, 'N') = 'Y' THEN 'T' + @sRequestNo
                                          ELSE @sRequestNo END
                    WHERE wRowNum  = @sRuningIndex;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;
                --------------------------------------- END 獲取RowID，需求編號 -----------------------------------------
                
                INSERT INTO dbo.eDeptReqRoom(
                    RowID ,
                    wRequestNo,
                    wRequestDepartment,
                    wAgentCodeIn,
                    wHotelRid,
                    wRoomRid,
                    wBigBedQty,    
                    wTwinBedQty,  
                    wSuiteRoom1Qty,    
                    wSuiteRoom2Qty,    
                    wSuiteRoom3Qty,    
                    wDayOfStay,
                    wStartDate,
                    wEndDate,
                    wRemark,
                    wStaffFollowedRid,
                    wDeptFollowedCode,
                    wStatus,
                    wRespFlag,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy,
                    wEventRid,
                    wIsNewReqRoom,
                    wIsCancel,
                    wCancelDt,
                    wTotalAmt,
                    wApplyStaffRid,
                    wApplyDepartment,
                    wGUID,
                    wIsTestMode,
                    wServiceRemark
                )
                SELECT
                    RowID ,
                    wRequestNo,
                    wRequestDepartment,
                    wAgentCodeIn,
                    wHotelRid,
                    wRoomRid,
                    wBigBedQty,    
                    wTwinBedQty,  
                    wSuiteRoom1Qty,    
                    wSuiteRoom2Qty,    
                    wSuiteRoom3Qty,    
                    wDayOfStay,
                    wStartDate,
                    wEndDate,
                    wRemark,
                    wNewStaffFollowedRid,
                    wDeptFollowedCode,
                    'A',
                    'Y',
                    wCrtDt = IIF(ISNULL(wIsReqBooking, 'N') = 'Y', ISNULL(wCrtDt, @sNow), @sNow),
                    wUpdBy,
                    @sNow,
                    wUpdBy,
                    wEventRid,
                    'Y',
                    wIsCancel,
                    wCancelDt = IIF(wIsCancel='Y', @sNow, NULL),
                    0,
                    wApplyStaffRid,
                    wApplyDepartment,
                    NEWID(),
                    ISNULL(wIsTestMode, 'N'),
                    ISNULL(wServiceRemark, '')
                FROM  #vDeptReqRoom_DataSet;
                ----------------------------------------------------------------------------------

                --------------------------------------- 更新預訂金額 -----------------------------------------
                SET @sRuningIndex = 1;
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    SELECT @sRowID        = RowID,
                           @sHotelRoomRid = IIF(wRoomRid <= 0, NULL, wRoomRid),
                           @sStartDate    = wStartDate,
                           @sEndDate      = wEndDate
                    FROM #vDeptReqRoom_DataSet
                    WHERE wRowNum = @sRuningIndex;

                    WITH tHotelRoomDaily AS (
                        SELECT RowID = MAX(RowId)
                        FROM dbo.eAllotmentHotelDaily WITH(NOLOCK)
                        WHERE wStatus = 'A'
                            AND @sHotelRoomRid = wRoomRid
                            AND @sStartDate <= wDate AND wDate < @sEndDate
                        GROUP BY wDate, wRoomRid
                    ),
                    tResult AS (
                        SELECT ahd.wRoomRid, 
                               ahd.wDate,
                               ahd.wRoomPrice,
                               ahd.wBreakfastPrice,
                               ahd.wRoomCost,
                               ahd.wCurrCode
                        FROM tHotelRoomDaily AS hrd
                        INNER JOIN dbo.eAllotmentHotelDaily AS ahd WITH(NOLOCK) ON ahd.RowId = hrd.RowID
                    )

                   SELECT @sTotalAmount = SUM(wRoomPrice + wBreakfastPrice) FROM tResult;

                   UPDATE dr 
                   SET dr.wTotalAmt = ISNULL(@sTotalAmount, 0) * (dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
                   FROM dbo.eDeptReqRoom dr
                   WHERE dr.RowID = @sRowID;
                   ------------------------------------- END 更新預訂金額 ---------------------------------------

                   -- 一開始市場部新增記錄填寫要求數量，save了以後，系統要自動生成可提供數量的記錄，這條記錄內的所有資料都自動default為市場部要求記錄內的資料
                    SET @sDeptRespXML =  (
                        SELECT RowID           = 0 ,
                               wDeptReqRoomRid = RowID,
                               wHotelRid       = wHotelRid,
                               wRoomRid        = wRoomRid,
                               wBigBedQty      = wBigBedQty,    
                               wTwinBedQty     = wTwinBedQty,  
                               wSuiteRoom1Qty  = wSuiteRoom1Qty,
                               wSuiteRoom2Qty  = wSuiteRoom2Qty,
                               wSuiteRoom3Qty  = wSuiteRoom3Qty,
                               wDayOfStay      = wDayOfStay,
                               wStartDate      = wStartDate,
                               wEndDate        = wEndDate,
                               wStatus         = 'A',
                               wRepStatus      = IIF(ISNULL(wIsReqBooking, 'N') = 'Y' OR ISNULL(wIsSunTrip, 'N') = 'Y', 'P', 'NEW'), -- OP#32223，新增的訂單的需求狀態為"新增中" 
                                                                                                                                     -- 2019-10-17: OP#33506, 經suntrip下的訂單, 需求狀態預設為: 處理中(P)，部門狀態預設為: 需求申請(RA)
                               -- wRepStatus      = 'NEW', -- OP#32912，經訂務需求管理下的訂單，到部門酒店訂房管理時需求狀態預設更改為"處理中".
                               wDeptStatus     = IIF((wApplyDepartment = 'CS_ROOM' AND wRequestDepartment = 'ROOM') OR wRequestDepartment = wApplyDepartment, 'CB', 'RA'), -- 2018-12-06：R#54001，create record 時要求部門是同一樣的, 就跑"客人自訂"流程, 不同部門時就跑 "需求申請"流程
                               wIsApproved     = IIF((wApplyDepartment = 'CS_ROOM' AND wRequestDepartment = 'ROOM') OR wRequestDepartment = wApplyDepartment, 'Y', 'N'),   -- 2018-02-23：OP#25033： 房務部分：場館服務部（SC_ROOM），中央訂房部（CS_ROOM），當申請部門是CS_ROOM、申請部門=需求部門（包含SC_ROOM），跑"客人自訂"流程, 不同部門時就跑 "需求申請"流程
                               wTotalAmount    = ISNULL(@sTotalAmount, 0) * (wBigBedQty + wTwinBedQty + wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty),
                               wBookingRid     = 0,
                               wRemark         = wRemark,
                               wCancelReason   = '',
                               wIsExtRoom      = 'N',
                               wUpdDt          = @sNow,
                               wUpdBy          = wUpdBy
                        FROM #vDeptReqRoom_DataSet
                        WHERE wRowNum = @sRuningIndex
                        FOR XML RAW('Record'), ROOT('DataSet')
                    );

                    EXEC [spa].[SetDeptResponseRoom] @sDeptRespXML, 'I', @pMainCompNo, 'N', 0, @sErrCode OUTPUT, @sErrMsg OUTPUT;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;
            END;
            
            IF @pActionType = 'U'
            BEGIN
                UPDATE  dr
                SET -- wRequestNo          = tmp.wRequestNo, -- 需求編號不可變
                    wRequestDepartment  = tmp.wRequestDepartment,
                    wAgentCodeIn        = tmp.wAgentCodeIn,
                    wHotelRid           = tmp.wHotelRid,
                    wRoomRid            = tmp.wRoomRid,
                    wBigBedQty          = tmp.wBigBedQty,    
                    wTwinBedQty         = tmp.wTwinBedQty,  
                    wSuiteRoom1Qty      = tmp.wSuiteRoom1Qty,    
                    wSuiteRoom2Qty      = tmp.wSuiteRoom2Qty,
                    wSuiteRoom3Qty      = tmp.wSuiteRoom3Qty,
                    wDayOfStay          = tmp.wDayOfStay,
                    wStartDate          = tmp.wStartDate,
                    wEndDate            = tmp.wEndDate,
                    wRemark             = tmp.wRemark,
                    wStaffFollowedRid   = tmp.wNewStaffFollowedRid,
                    -- wDeptFollowedCode=tmp.wDeptFollowedCode, -- 2018-12-06： R#54001， Lock住跟進部門，所以Update時不應該更新 
                                                                -- 2019-02-23： OP#25033， 跟進部門 = 'ROOM'
                    wApplyStaffRid      = tmp.wApplyStaffRid,
                    -- wApplyDepartment    = tmp.wApplyDepartment, -- 默認不可變
                    wIsNewReqRoom       = IIF(ISNULL(tmp.wNewStaffFollowedRid, 0) > 0, 'N', 'Y'), 
                    wStatus             = tmp.wStatus,
                    wUpdDt              = @sNow,
                    wUpdBy              = tmp.wUpdBy,
                    wEventRid           = IIF(dr.wReqStatus = 'NEW', ISNULL(tmp.wEventRid, 0), dr.wEventRid),  -- 需求狀態 = 新增中，特別事件才可以轉
                    wIsCancel           = tmp.wIsCancel,
                    wCancelDt           = IIF(tmp.wIsCancel='Y', @sNow, NULL),
                    wGUID               = NEWID(),
                    wIsTestMode         = ISNULL(tmp.wIsTestMode, 'N'),
                    wServiceRemark      = ISNULL(tmp.wServiceRemark, '')
                FROM dbo.eDeptReqRoom dr
                INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = dr.RowID;

                -- 2019-02-25：OP#25033，房價要在簡選時顯示最UPDATE的房價(CS確定後不可再UPDATE)
                -- 在Get的sp去dbo取，此處不用UPDATE，UPDATE也沒用，也會出現不是最UPDATE的房價
                ------------------------------------------------------------------------------
                /*
                -- 如果記錄沒有被修改過，Update sub record data
                ------------------------------------------------------------------------------
                SET @sRuningIndex = 1;
                SET @sRecCount = (SELECT COUNT(1) FROM #vDeptReqRoom_DataSet);
                
                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    -- 記錄是否已經被修改過
                    IF EXISTS ( SELECT 1 
                                FROM #vDeptReqRoom_DataSet tmp 
                                INNER JOIN dbo.eDeptReqRoom dr ON dr.RowID = tmp.RowID 
                                WHERE tmp.wRowNum = @sRuningIndex AND dr.wIsNewReqRoom = 'Y'
                    )
                    BEGIN
                        --------------------------更新預訂金額---------------------------------
                        SELECT @sRowID        = RowID,
                               @sHotelRoomRid = IIF(wRoomRid <= 0, NULL, wRoomRid),
                               @sStartDate    = wStartDate,
                               @sEndDate      = wEndDate
                        FROM #vDeptReqRoom_DataSet
                        WHERE wRowNum = @sRuningIndex;

                        WITH tHotelRoomDaily AS (
                            SELECT RowID = MAX(RowId)
                            FROM dbo.eAllotmentHotelDaily
                            WHERE wStatus = 'A'
                                AND @sHotelRoomRid = wRoomRid
                                AND @sStartDate <= wDate AND wDate < @sEndDate
                                
                            GROUP BY wDate, wRoomRid
                        ),
                        tResult AS (
                            SELECT ahd.wRoomRid, 
                                   ahd.wDate,
                                   ahd.wRoomPrice,
                                   ahd.wBreakfastPrice,
                                   ahd.wRoomCost,
                                   ahd.wCurrCode
                            FROM tHotelRoomDaily AS hrd
                            INNER JOIN dbo.eAllotmentHotelDaily AS ahd ON ahd.RowId = hrd.RowID
                        )

                        SELECT @sTotalAmount = SUM(wRoomPrice + wBreakfastPrice) FROM tResult;

                        UPDATE dr 
                        SET dr.wTotalAmt = ISNULL(@sTotalAmount, 0) * (dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
                        FROM dbo.eDeptReqRoom dr
                        WHERE dr.RowID = @sRowID;
                       ------------------------END 更新預訂金額-------------------------------

                        -- 更新sub record
                        SET @sDeptRespXML =  (
                            SELECT RowID            = dr.RowID ,
                                   wDeptReqRoomRid  = dr.wDeptReqRoomRid,
                                   wHotelRid        = dr.wHotelRid,
                                   wRoomRid         = dr.wRoomRid,
                                   wBigBedQty       = dr.wBigBedQty,    
                                   wTwinBedQty      = dr.wTwinBedQty,  
                                   wSuiteRoom1Qty   = dr.wSuiteRoom1Qty,
                                   wSuiteRoom2Qty   = dr.wSuiteRoom2Qty,
                                   wSuiteRoom3Qty   = dr.wSuiteRoom3Qty,
                                   wDayOfStay       = dr.wDayOfStay,
                                   wStartDate       = dr.wStartDate,
                                   wEndDate         = dr.wEndDate,
                                   wStatus          = dr.wStatus,
                                   wRepStatus       = dr.wRepStatus,
                                   wDeptStatus      = dr.wDeptStatus,
                                   wIsApproved      = dr.wIsApproved,
                                   wTotalAmount     = ISNULL(@sTotalAmount, 0) * (dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty),
                                   wBookingRid      = dr.wBookingRid,
                                   wRemark          = dr.wRemark,
                                   wCancelReason    = dr.wCancelReason,
                                   wUpdDt           = @sNow,
                                   wUpdBy           = dr.wUpdBy
                            FROM #vDeptReqRoom_DataSet tmp
                            INNER JOIN dbo.eDeptRespRoom dr ON dr.wDeptReqRoomRid = tmp.RowID
                            WHERE wRowNum = @sRuningIndex
                            FOR XML RAW('Record'), ROOT('DataSet')
                        );

                        INSERT INTO @vResult EXEC [spa].[SetDeptResponseRoom] @sDeptRespXML, 'U', @pMainCompNo, @sErrCode OUTPUT, @sErrMsg OUTPUT;

                        ------------------------------------------------------------------------------------------------------
                        -- 把記錄標識為“新記錄”: wIsNewReqRoom = 'Y'
                        -- SetDeptResponseRoom 自動把記錄標識為“已處理”: wIsNewReqRoom = 'N'
                        --UPDATE dr
                        --SET  dr.wIsNewReqRoom = 'Y'
                        --FROM dbo.eDeptReqRoom dr
                        --INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = dr.RowID
                        --WHERE wRowNum = @sRuningIndex
                    END;

                    SET @sRuningIndex = @sRuningIndex + 1;
                END;
                */
                ------------------------------------------------------------------------------
            END;
            
            IF @pActionType = 'D'
            BEGIN
                UPDATE dr
                SET wStatus = 'T' ,
                    wUpdDt = @sNow,
                    wUpdBy = tmp.wUpdBy
                FROM dbo.eDeptReqRoom dr
                INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = dr.RowID
                WHERE dr.wStatus = 'A';
                
                -- 刪掉所有回覆
                UPDATE drr
                SET wStatus = 'T' ,
                    wUpdDt = @sNow,
                    wUpdBy = tmp.wUpdBy
                FROM dbo.eDeptRespRoom drr
                INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = drr.wDeptReqRoomRid
                WHERE drr.wStatus = 'A';

                -- 斷開訂務需求關聯（RollsMary界面刪除）
                UPDATE rb
                SET wReqStatus = 'DL',
                    wUpdDt = @sNow,
                    wUpdBy = tmp.wUpdBy
                FROM dbo.eReqBooking rb
                INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = rb.wRefRid AND ISNULL(tmp.wIsReqBooking, '') <> 'Y'
                WHERE rb.wStatus = 'A' 
                    AND rb.wBookingType = 'HOTEL' 
                    AND rb.wRefTable = 'eDeptReqRoom';

                -- 2019-04-12：OP#25956, Write Action Log
                DECLARE @vDeptRespRoomXML XML;

                SET @vDeptRespRoomXML = (
                    SELECT drr.RowID
                    FROM dbo.eDeptRespRoom drr WITH(NOLOCK)
                    INNER JOIN #vDeptReqRoom_DataSet tmp ON tmp.RowID = drr.wDeptReqRoomRid
                    WHERE drr.wUpdDt = @sNow
                        AND drr.wUpdBy = tmp.wUpdBy
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC spa.SetDeptRespRoomChange @pDeptRespRoomXML = @vDeptRespRoomXML,
                                               @pMainCompNo      = @pMainCompNo,
                                               @pReturnResult    = 'N',
                                               @pErrCode         = @sErrCode OUTPUT,
                                               @pErrMsg          = @sErrMsg OUTPUT;
            END;

            -- 解鎖模擬狀態
            ----------------------------------------------------------------------------------
            IF @pActionType = 'U' AND NULLIF(@sErrMsg, '') IS NULL
            BEGIN
                SET @pXML = (
                    SELECT  RowID,
                            wUpdBy
                    FROM #vDeptReqRoom_DataSet
                    WHERE ISNULL(wIsTestMode, 'N') = 'N'
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                
                IF @pXML IS NOT NULL
                    EXEC spa.SetDeptRequsetRoomTestMode @pXML        = @pXML,
                                                        @pRequestDept=NULL,
                                                        @pUpdBy      = NULL,
                                                        @pMainCompNo = @pMainCompNo,
                                                        @pTestMode   = @pTestMode,
                                                        @pErrCode    = @sErrCode OUTPUT,
                                                        @pErrMsg     = @sErrMsg OUTPUT;
            END

            -- 同步狀態到訂務需求：dbo.eReqBooking.wReqStatus
            ----------------------------------------------------------------------------------
            SET @pXML = (
                SELECT  wDeptReqRoomRid = RowID, 
                        wUpdBy, 
                        wFollowDeptCd = wDeptFollowedCode, 
                        wFollowUserRid = wNewStaffFollowedRid 
                FROM #vDeptReqRoom_DataSet
                WHERE @pActionType = 'U'
                    OR ( @pActionType = 'D' AND ISNULL(wIsReqBooking, '') <> 'Y') -- (RollsMary界面刪除）
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF @pActionType IN ('U', 'D') AND @pXML IS NOT NULL
                EXEC util.RecalReqBookingHotelStatus @pXML = @pXML, @pMainCompNo = @pMainCompNo, @pErrCode = @sErrCode OUTPUT, @pErrMsg = @sErrMsg OUTPUT;

            -- 2019-07-12: OP#30631， 部門酒店訂房系統改用 REDIS
            ----------------------------------------------------------------------
            IF @pActionType = 'D' OR EXISTS (SELECT 1 FROM #vDeptReqRoom_DataSet WHERE wNewStaffFollowedRid > 0 AND wNewStaffFollowedRid <> wOldStaffFollowedRid )
            BEGIN
                EXEC spa.SetDeptReqRoomFilterLog @pXML          = NULL,
                                                 @pResetResult  = 'Y',
                                                 @pReturnResult = 'N',
                                                 @pTestMode     = 0,
                                                 @pErrCode      = @pErrCode OUTPUT,
                                                 @pErrMsg       = @pErrMsg OUTPUT;

                SET @sRowID = (SELECT TOP(1) RowID FROM #vDeptReqRoom_DataSet WHERE wNewStaffFollowedRid > 0 AND wNewStaffFollowedRid <> wOldStaffFollowedRid);
                SET @sRowID = (SELECT TOP(1) RowID FROM dbo.eDeptRespRoom WHERE wDeptReqRoomRid = @sRowID);

                UPDATE dbo.eDeptRespRoom SET wUpdDt = @sNow WHERE RowID = @sRowID;
            END

            -- OP#35514，API send message至要求人sunpeople IM上
            ----------------------------------------------------------------------
            SET @pXML = (
                SELECT  tmp.wRequestNo,
                        wDeptReqRoomRID = tmp.RowID,
                        wDeptRespRoomRID = 0,
                        ma.wAgentCode_Display,
                        wAgentCode_Name = ma.wCName,
                        wApplyStaff = mua.wADAccount,
                        wFollowStaff = muf.wCName,
                        wDeptStatus = '',
                        wType = 'FollowUser'
                FROM #vDeptReqRoom_DataSet tmp
                INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tmp.wAgentCodeIn
                INNER JOIN RollsMary.dbo.mUsr mua WITH(NOLOCK) ON mua.RowID = tmp.wApplyStaffRid
                INNER JOIN RollsMary.dbo.mUsr muf WITH(NOLOCK) ON muf.RowID = tmp.wNewStaffFollowedRid
                WHERE @pActionType IN ('I', 'U')
                    AND mua.wADAccount <> ''
                    AND tmp.wNewStaffFollowedRid > 0
                    AND tmp.wNewStaffFollowedRid <> tmp.wOldStaffFollowedRid
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF @pXML IS NOT NULL
                EXEC spa.SunPeople_WriteApiLogForDeptRoom @pXML;

            ----------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NOT NULL
                THROW 50001, @sErrMsg, 1;

            IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN
                ELSE
                    COMMIT TRAN;
            END

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID, wRequestNo FROM #vDeptReqRoom_DataSet;
            ----------------------------------------------------------------------------------
        END TRY
        BEGIN CATCH
            DECLARE @xstate             INT,
                    @sProcedureName     VARCHAR(100),
                    @sCatchErrorCode    INT,
                    @sCatchErrorMessage NVARCHAR(4000),
                    @sRtnCodeLog        INT,
                    @sErrMessageLog     NVARCHAR(4000);
            
            SET @xstate             = XACT_STATE();
            SET @sProcedureName     = OBJECT_NAME(@@PROCID);
            SET @sCatchErrorCode    = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            
            SET @pErrCode = IIF(ISNULL(@pErrCode, 0) = 0, @sCatchErrorCode, @pErrCode);
            SET @pErrMsg = CONCAT(IIF(ISNULL(@pErrMsg, '') = '', '', @pErrMsg + CHAR(10)), '(', @sCatchErrorCode, ') ', @sCatchErrorMessage);
            
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK TRAN;
            END
            ELSE
                THROW;
            
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    
        IF OBJECT_ID('tempdb..#vDeptReqRoom_DataSet') IS NOT NULL
            DROP TABLE #vDeptReqRoom_DataSet;
    END;
GO
