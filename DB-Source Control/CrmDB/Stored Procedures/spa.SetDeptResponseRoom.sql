SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeptResponseRoom]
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
        -- SELECT * FROM dbo.eDeptRespRoom
        -------------------------------------------------
        DECLARE @sThisTableName     VARCHAR(50) = 'eDeptRespRoom',
                @sBeginTranCount    INT = 0,
                @sRecCount          INT = 0,
                @sRuningIndex       INT = 1,
                @sRowID             BIGINT = 0,
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200);
          
        -- 入住記錄
        DECLARE @vDeptReqRoomCheckIn_DataSet TABLE (
            RowID               BIGINT,
            wDeptRespRoomRID    BIGINT,
            wHotelRID           BIGINT,
            wRoomRID            BIGINT,
            wBookDate           DATE,
            wCurrCode           VARCHAR(10),
            wCost               NUMERIC(18, 4),
            wPrice              NUMERIC(18, 4),
            wBreakfastPrice     NUMERIC(18, 4),
            wExtraBedPrice      NUMERIC(8, 4),
            wUpdBy              BIGINT,
            RecordState         CHAR(1) -- I/D
        );
        
        SELECT  wRowNum             = ROW_NUMBER() OVER ( ORDER BY @sNow ) ,
                RowID               = T.tmp.value('@RowID',             'BIGINT'),
                wDeptReqRoomRid     = T.tmp.value('@wDeptReqRoomRid',   'BIGINT'),
                wHotelRid           = T.tmp.value('@wHotelRid',         'BIGINT'),
                wRoomRid            = T.tmp.value('@wRoomRid',          'BIGINT'),
                wBigBedQty          = T.tmp.value('@wBigBedQty',        'INT'),
                wTwinBedQty         = T.tmp.value('@wTwinBedQty',       'INT'),
                wSuiteRoom1Qty      = T.tmp.value('@wSuiteRoom1Qty',    'INT'),
                wSuiteRoom2Qty      = T.tmp.value('@wSuiteRoom2Qty',    'INT'),
                wSuiteRoom3Qty      = T.tmp.value('@wSuiteRoom3Qty',    'INT'),
                wDayOfStay          = T.tmp.value('@wDayOfStay',        'INT'),
                wStartDate          = T.tmp.value('@wStartDate',        'DATE'),
                wEndDate            = T.tmp.value('@wEndDate',          'DATE'),
                wRemark             = T.tmp.value('@wRemark',           'NVARCHAR(4000)'),
                wUpdBy              = T.tmp.value('@wUpdBy',            'BIGINT'),
                wIsApproved         = T.tmp.value('@wIsApproved',       'CHAR(1)'),
                wTotalAmount        = T.tmp.value('@wTotalAmount',      'NUMERIC(18, 4)'),
                wBookingRid         = T.tmp.value('@wBookingRid',       'BIGINT'),
                wCancelReason       = T.tmp.value('@wCancelReason',     'NVARCHAR(500)'),
                wGUID               = T.tmp.value('@wGUID',             'VARCHAR(36)'),
                wIsExtRoom          = T.tmp.value('@wIsExtRoom',        'CHAR(1)'),
                wStatus             = T.tmp.value('@wStatus',           'VARCHAR(20)'),
                wNewDeptStatus      = T.tmp.value('@wDeptStatus',       'VARCHAR(20)'),
                wOldDeptStatus      = CONVERT(VARCHAR(20), ''),
                wNewRepStatus       = T.tmp.value('@wRepStatus',        'VARCHAR(20)'),
                wOldRepStatus       = CONVERT(VARCHAR(20), ''),
                wNewLatestDeptStatus= CONVERT(VARCHAR(20), ''),
                wNewLatestRepStatus = CONVERT(VARCHAR(20), ''),
                wOldLatestDeptStatus= CONVERT(VARCHAR(20), ''),
                wOldLatestRepStatus = CONVERT(VARCHAR(20), '')
        INTO #vDeptRespRoom_DataSet
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        -- 部門狀態
        -----------------------------------------------------------------------
        DECLARE @vDeptStatus TABLE(
            wStatus     VARCHAR(20) PRIMARY KEY,
            wStatusName NVARCHAR(50)
        );

        INSERT INTO @vDeptStatus( 
            wStatus,  
            wStatusName 
        )
        SELECT  wStatus     = wCode, 
                wStatusName = wTitle
        FROM dbo.mLookUp WITH(NOLOCK)
        WHERE wType = 'DEPTROOM_PROCESS_STATUS' AND wLangCd = 'zh-TW';

        -------------------------------------- Checking --------------------------------------
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType NOT IN ('I', 'U', 'D')
            SET @sErrMsg = N'非法操作';    

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('U', 'D') AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE NULLIF(NULLIF(wGUID, ''), '00000000-0000-0000-0000-000000000000') IS NULL)
            SET @sErrMsg = N'wGUID is null';

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('U', 'D') AND EXISTS (SELECT 1 FROM  #vDeptRespRoom_DataSet tmp INNER JOIN dbo.eDeptRespRoom resp WITH(NOLOCK) ON resp.RowID = tmp.RowID WHERE resp.wGUID <> tmp.wGUID)
            SET @sErrMsg = N'需求訂單已被修改。';

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ( 'I', 'U' ) AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE NULLIF(wNewRepStatus, '') IS NULL)
            SET @sErrMsg = N'回覆狀態不能為空。';

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE NULLIF(wStartDate, '0001-01-01') IS NULL)
            SET @sErrMsg = N'入住日期不能為空'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE NULLIF(wEndDate, '0001-01-01') IS NULL)
            SET @sErrMsg = N'退房日期不能為空'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ('I', 'U') AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE wEndDate <= wStartDate)
            SET @sErrMsg = N'入住日期不能大於退房日期'

        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType IN ( 'U', 'D' ) AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet tmp LEFT JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.wDeptReqRoomRid WHERE req.RowID IS NULL)
            SET @sErrMsg = N'未找到相關的部門酒店訂房請求記錄。';
        ------------------------------------ END Checking ------------------------------------

        -- 先保留一份舊的部門狀態，後面SMS要用到
        --------------------------------------------------------------------------------------
        IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType = 'U'
        BEGIN
            UPDATE tmp
            SET wOldDeptStatus      = rep.wDeptStatus,
                wOldRepStatus       = rep.wRepStatus,
                wNewLatestDeptStatus= IIF(req.wIsTestMode = 'N', tmp.wNewDeptStatus, rep.wLatestDeptStatus),
                wNewLatestRepStatus = IIF(req.wIsTestMode = 'N', tmp.wNewRepStatus, rep.wLatestRepStatus),
                wOldLatestDeptStatus= rep.wLatestDeptStatus,
                wOldLatestRepStatus = rep.wLatestRepStatus
            FROM #vDeptRespRoom_DataSet tmp
            INNER JOIN dbo.eDeptRespRoom rep ON rep.RowID = tmp.RowID
            INNER JOIN dbo.eDeptReqRoom req ON req.RowID = rep.wDeptReqRoomRid;
        END

        -- 需求狀態 = “完成”，更新一次房價（暫時先註釋掉，後面可能會用到）
        --------------------------------------------------------------------------------------
        IF @pActionType = 'U' AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE wOldRepStatus <> wNewRepStatus AND wNewRepStatus NOT IN ('NEW', 'P'))
        BEGIN
            DECLARE @pRowID         BIGINT,
                    @pHotelRID      BIGINT,
                    @pRoomRID       BIGINT,
                    @pStartDate     DATE,
                    @pEndDate       DATE,
                    @pUpdBy         BIGINT,
                    @sPerRoomAmount NUMERIC(18, 4);

            DECLARE @vHotelRoomDaily TABLE (
                wRoomRid        BIGINT, 
                wDate           DATE, 
                wCurrCode       VARCHAR(6), 
                wRoomCost       NUMERIC(18, 4), 
                wRoomPrice      NUMERIC(18, 4), 
                wBreakfastPrice NUMERIC(18, 4), 
                wExtraBedPrice  NUMERIC(18, 4)
            );

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM #vDeptRespRoom_DataSet);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                DELETE FROM @vHotelRoomDaily;

                IF EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE wRowNum = @sRuningIndex AND wOldRepStatus <> wNewRepStatus AND wNewRepStatus IN ('C', 'CL', 'RJ'))
                BEGIN
                    SELECT  @pRowID     = RowID,
                            @pHotelRID  = wHotelRid,
                            @pRoomRid   = wRoomRid,
                            @pStartDate = wStartDate,
                            @pEndDate   = wEndDate,
                            @pUpdBy     = wUpdBy
                    FROM #vDeptRespRoom_DataSet
                    WHERE wRowNum = @sRuningIndex;

                    INSERT INTO @vHotelRoomDaily EXEC spq.GetDeptReqRoomHotelDailyLst @pRoomRid, @pStartDate, @pEndDate;

                    SET @sPerRoomAmount = (SELECT SUM(wRoomPrice + wBreakfastPrice) FROM @vHotelRoomDaily); -- 一個房間總價格

                    UPDATE #vDeptRespRoom_DataSet SET wTotalAmount = ISNULL(@sPerRoomAmount, 0) * (ISNULL(wBigBedQty, 0) + ISNULL(wTwinBedQty, 0) +  ISNULL(wSuiteRoom1Qty, 0) + ISNULL(wSuiteRoom2Qty, 0) + ISNULL(wSuiteRoom3Qty, 0)) WHERE wRowNum = @sRuningIndex;

                    INSERT INTO @vDeptReqRoomCheckIn_DataSet (
                        RowID,
                        wDeptRespRoomRID,
                        wHotelRID,
                        wRoomRID,
                        wBookDate,
                        wCurrCode,
                        wCost,
                        wPrice,
                        wBreakfastPrice,
                        wExtraBedPrice,
                        wUpdBy,
                        RecordState
                    )
                    SELECT  RowID = 0,
                            wDeptRespRoomRID    = @pRowID,
                            wHotelRID           = @pHotelRID,
                            wRoomRid            = @pRoomRID,
                            wBookDate           = '0001-01-01',
                            wCurrCode           = '',
                            wCost               = 0,
                            wPrice              = 0,
                            wBreakfastPrice     = 0,
                            wExtraBedPrice      = 0,
                            wUpdBy              = @pUpdBy,
                            RecordState         = 'D' -- delete old check in record
                    UNION
                    SELECT  RowID = 0,
                            wDeptRespRoomRID    = @pRowID,
                            wHotelRID           = @pHotelRID,
                            wRoomRid            = @pRoomRID,
                            wBookDate           = wDate,
                            wCurrCode           = wCurrCode,
                            wCost               = wRoomCost,
                            wPrice              = wRoomPrice,
                            wBreakfastPrice     = wBreakfastPrice,
                            wExtraBedPrice      = wExtraBedPrice,
                            wUpdBy              = @pUpdBy,
                            RecordState         = 'I' -- insert new check in record
                    FROM @vHotelRoomDaily;
                END
                    
                SET @sRuningIndex = @sRuningIndex + 1;
            END
        END

        --------------------------------------------------------------------------------------
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            IF NULLIF(@sErrMsg, '') IS NOT NULL
                THROW 50001, @sErrMsg, 1;    
            
            IF @pActionType = 'I'
            BEGIN
                SET @sRuningIndex = 1;
                SET  @sRecCount = (SELECT COUNT(1) FROM #vDeptRespRoom_DataSet);

                WHILE @sRuningIndex <= @sRecCount
                BEGIN
                    EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    
                    UPDATE #vDeptRespRoom_DataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
                    
                    SET @sRuningIndex = @sRuningIndex + 1;
                END;                    
                                
                INSERT INTO dbo.eDeptRespRoom (
                    RowID,
                    wDeptReqRoomRid,
                    wHotelRid,
                    wRoomRid,
                    wBigBedQty,
                    wTwinBedQty,
                    wSuiteRoom1Qty,
                    wSuiteRoom2Qty,
                    wSuiteRoom3Qty,
                    wDayOfStay,
                    wStartDate ,
                    wEndDate,
                    wStatus,
                    wRepStatus,
                    wRemark,
                    wCrtDt,
                    wCrtBy,
                    wUpdDt,
                    wUpdBy,
                    wIsApproved,
                    wTotalAmount,
                    wDeptStatus,
                    wBookingRid,
                    wCancelReason,
                    wGUID,
                    wIsExtRoom,
                    wLatestDeptStatus,
                    wLatestRepStatus
                )
                SELECT  
                    RowID,
                    wDeptReqRoomRid,
                    wHotelRid,
                    wRoomRid,
                    wBigBedQty,
                    wTwinBedQty,
                    wSuiteRoom1Qty,
                    wSuiteRoom2Qty,
                    wSuiteRoom3Qty,
                    wDayOfStay,
                    wStartDate ,
                    wEndDate,
                    'A',
                    wNewRepStatus,
                    wRemark,
                    @sNow,
                    wUpdBy,
                    @sNow,
                    wUpdBy,
                    wIsApproved,
                    wTotalAmount,
                    wNewDeptStatus,
                    wBookingRid = 0,
                    wCancelReason = '',
                    NEWID(),
                    wIsExtRoom = IIF(wIsExtRoom = 'Y', 'Y', 'N'),
                    wLatestDeptStatus = wNewDeptStatus,
                    wLatestRepStatus = wNewRepStatus
                FROM  #vDeptRespRoom_DataSet;
            END;
            
            IF @pActionType = 'U'
            BEGIN
                -- 需求狀態對照表
                DECLARE @vStatusMap AS TABLE(
                    wStatus VARCHAR(20),
                    wMapValue INT,
                    wStatusName NVARCHAR(50)
                    PRIMARY KEY(wStatus, wMapValue)
                );
                INSERT INTO @vStatusMap( 
                    wStatus, 
                    wMapValue, 
                    wStatusName 
                )
                SELECT  wStatus     = wCode, 
                        wMapValue   = wSeqNo, 
                        wStatusName = wTitle
                FROM dbo.mLookUp WITH(NOLOCK)
                WHERE wType = 'DEPTROOM_RESPONSE_STATUS' AND wLangCd = 'zh-TW';

                UPDATE  dr
                SET wHotelRid           = tmp.wHotelRid,
                    wRoomRid            = tmp.wRoomRid,
                    wBigBedQty          = tmp.wBigBedQty,    
                    wTwinBedQty         = tmp.wTwinBedQty,  
                    wSuiteRoom1Qty      = tmp.wSuiteRoom1Qty,    
                    wSuiteRoom2Qty      = tmp.wSuiteRoom2Qty,
                    wSuiteRoom3Qty      = tmp.wSuiteRoom3Qty,
                    wDayOfStay          = tmp.wDayOfStay,
                    wStartDate          = tmp.wStartDate,
                    wEndDate            = tmp.wEndDate,
                    wStatus             = tmp.wStatus,
                    wRepStatus          = IIF(new_s.wMapValue > ISNULL(old_s.wMapValue, 0), tmp.wNewRepStatus, dr.wRepStatus),
                    wRemark             = tmp.wRemark,
                    wUpdDt              = @sNow,
                    wUpdBy              = tmp.wUpdBy,
                    wIsApproved         = tmp.wIsApproved,
                    wTotalAmount        = tmp.wTotalAmount,
                    wDeptStatus         = tmp.wNewDeptStatus,
                    wBookingRid         = ISNULL(tmp.wBookingRid, 0), -- IIF(dr.wBookingRid <= 0, ISNULL(tmp.wBookingRid, 0), dr.wBookingRid), -- 如果已經關聯了酒店訂單，不能重新關聯到另外一張單
                    wCancelReason       = ISNULL(tmp.wCancelReason, dr.wCancelReason),
                    wGUID               = NEWID(),
                    wIsExtRoom          = IIF(tmp.wIsExtRoom = 'Y', 'Y', 'N'),
                    wLatestDeptStatus   = tmp.wNewLatestDeptStatus,
                    wLatestRepStatus    = tmp.wNewLatestRepStatus
                FROM dbo.eDeptRespRoom dr
                INNER JOIN #vDeptRespRoom_DataSet tmp ON tmp.RowID = dr.RowID
                INNER JOIN @vStatusMap new_s ON new_s.wStatus = tmp.wNewRepStatus
                LEFT JOIN @vStatusMap old_s ON old_s.wStatus = dr.wRepStatus;
            END;
            
            IF @pActionType = 'D'
            BEGIN
                UPDATE dr
                SET wGUID   = NEWID(),
                    wStatus = 'T' ,
                    wUpdBy  = tmp.wUpdBy,
                    wUpdDt  = @sNow
                FROM dbo.eDeptRespRoom dr
                INNER JOIN #vDeptRespRoom_DataSet tmp ON tmp.RowID = dr.RowID;
            END;

            -- 訂房做過任何回覆，自動把記錄標識為“已處理”: eDeptReqRoom.wIsNewReqRoom = 'N'
            -------------------------------------------------------------------------------------------------------
            -- Update dbo.eDeptReqRoom.wReqStatus
            SET @pXML = (SELECT wDeptReqRoomRid, wUpdBy FROM #vDeptRespRoom_DataSet FOR XML RAW('Record'), ROOT('DataSet'));
            -- 沒有RowID時，不需要Update dbo.eDeptReqRoom.wReqStatus
            IF @pXML IS NOT NULL
            BEGIN
                EXEC util.RecalDeptRoomStatus @pXML = @pXML;
            END
            
            UPDATE req
            SET wIsNewReqRoom = 'N'
            FROM dbo.eDeptReqRoom req
            INNER JOIN #vDeptRespRoom_DataSet tmp ON tmp.wDeptReqRoomRid = req.RowID
            WHERE req.wIsNewReqRoom = 'Y'
                AND req.wReqStatus IN ('CL', 'RJ');

            -- 同步狀態到訂務需求eReqBooking.wReqStatus
            -------------------------------------------------------------------------------------------------------
            IF @pActionType IN ('U', 'D') AND @pXML IS NOT NULL
                EXEC util.RecalReqBookingHotelStatus @pXML = @pXML, @pMainCompNo = @pMainCompNo, @pErrCode = @sErrCode OUTPUT, @pErrMsg = @sErrMsg OUTPUT;
            
            -- 2019-05-16：OP#28681，如果部門狀態由 CB -> RA，wApplyDepartment --> MD、VIP、SC_ROOM， 由 RA --> CB，wApplyDepartment --> SC_ROOM
            -------------------------------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NULL AND EXISTS (SELECT 1 FROM #vDeptRespRoom_DataSet WHERE (wOldDeptStatus = 'CB' AND wNewDeptStatus = 'RA') OR (wOldDeptStatus = 'RA' AND wNewDeptStatus = 'CB'))
            BEGIN
                DECLARE @vApplyUser TABLE (wDeptReqRoomRid BIGINT, wDept VARCHAR(30));
                INSERT INTO @vApplyUser(wDeptReqRoomRid, wDept)
                SELECT DISTINCT 
                       tmp.wDeptReqRoomRid, 
                       wDept = CASE tmp.wNewDeptStatus  WHEN 'RA' THEN IIF(mu.wDept = 'ROOM', 'SC_ROOM', mu.wDept) -- 場館服務部
                                                        WHEN 'CB' THEN IIF(req.wRequestDepartment = 'ROOM', 'CS_ROOM', req.wRequestDepartment) -- 中央訂房部
                                                        ELSE 'DEVELOP' END
                FROM dbo.eDeptReqRoom req WITH(NOLOCK)
                INNER JOIN #vDeptRespRoom_DataSet tmp ON tmp.wDeptReqRoomRid = req.RowID
                INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wApplyStaffRid
                WHERE (tmp.wOldDeptStatus = 'CB' AND tmp.wNewDeptStatus = 'RA') 
                    OR (tmp.wOldDeptStatus = 'RA' AND tmp.wNewDeptStatus = 'CB');

                UPDATE dr
                SET wApplyDepartment = au.wDept
                FROM dbo.eDeptReqRoom dr
                INNER JOIN @vApplyUser au ON au.wDeptReqRoomRid = dr.RowID;
            END
            -------------------------------------------------------------------------------------------------------

            -- 2019-04-28改：
            -- Old：
            -- Send SMS 
            -- 客人取消（3）--> 通知MD、VIP部門訂單跟進人 --> SetDeptResponseRoom
            -- 客人取消（2）--> RollsMary界面 --> SetSMSDeptResponseRoom、SunPeople --> SUNCRM_SetDeptRoomResponse
            -- 訂單完成 --> ActionBookingHotel --> SetSMSDeptResponseRoom
            -- New: 
            -- 客人取消（3）、客人取消（2）、訂單完成 --> SetDeptResponseRoom
            -------------------------------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType = 'U'
            BEGIN
                DECLARE @sDeptRespRoomRid BIGINT;
                DECLARE curDeptRespRoom CURSOR 
                FOR 
                    SELECT RowID 
                    FROM #vDeptRespRoom_DataSet tmp
                    WHERE wOldDeptStatus <> wNewDeptStatus AND wNewDeptStatus IN ('C', 'CL2', 'CL3');

                OPEN curDeptRespRoom;
                FETCH NEXT FROM curDeptRespRoom INTO @sDeptRespRoomRid;

                WHILE @@fetch_status = 0
                BEGIN
                    EXEC [CRM].[spa].[SetSMSDeptResponseRoom] @pDeptRespRoomRid = @sDeptRespRoomRid, @pMainCompNo = @pMainCompNo, @pErrCode = @sErrCode OUTPUT, @pErrMsg = @sErrMsg OUTPUT;

                    FETCH NEXT FROM curDeptRespRoom INTO @sDeptRespRoomRid;
                END;

                CLOSE curDeptRespRoom;  
                DEALLOCATE curDeptRespRoom;
            END;
            -------------------------------------------------------------------------------------------------------

            -- OP#31525, 訂單細單內金額顯示明細
            -------------------------------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NULL AND @pActionType = 'U'
            BEGIN
                DECLARE @vCheckInXML XML;
                SET @vCheckInXML = (SELECT * FROM @vDeptReqRoomCheckIn_DataSet FOR XML RAW('Record'), ROOT('DataSet'));

                EXEC spa.SetDeptReqRoomCheckIn @pXML            = @vCheckInXML,
                                               @pActionType     = 'I',
                                               @pMainCompNo     = @pMainCompNo,
                                               @pReturnResult   = 'N',
                                               @pTestMode       = @pTestMode,
                                               @pErrCode        = @pErrCode OUTPUT,
                                               @pErrMsg         = @pErrMsg OUTPUT;
            END

            -- 2019-04-12：OP#25956, Write Action Log
            -------------------------------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NULL
            BEGIN
                DECLARE @vDeptRespRoomXML XML;
                SET @vDeptRespRoomXML = (SELECT RowID FROM #vDeptRespRoom_DataSet FOR XML RAW('Record'), ROOT('DataSet'));
            
                EXEC spa.SetDeptRespRoomChange  @pDeptRespRoomXML = @vDeptRespRoomXML,
                                                @pMainCompNo      = @pMainCompNo,
                                                @pReturnResult    = 'N',
                                                @pErrCode         = @sErrCode OUTPUT,
                                                @pErrMsg          = @sErrMsg OUTPUT;
            END
            
            -- OP#35514，API send message至要求人sunpeople IM上
            ----------------------------------------------------------------------
            ;WITH cteResult AS (
                SELECT  req.wRequestNo,
                        wDeptReqRoomRID = tmp.wDeptReqRoomRid,
                        wDeptRespRoomRID = tmp.RowID,
                        ma.wAgentCode_Display,
                        wAgentCode_Name = ma.wCName,
                        wApplyStaff = mu.wADAccount,
                        wFollowStaff = '',
                        wDeptStatus = ds.wStatus,
                        wDeptStatusName = ds.wStatusName,
                        wType = 'DeptStatus'
                FROM #vDeptRespRoom_DataSet tmp
                INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.wDeptReqRoomRid
                INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = req.wAgentCodeIn
                INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wApplyStaffRid
                INNER JOIN @vDeptStatus ds ON ds.wStatus = tmp.wNewLatestDeptStatus
                WHERE tmp.wNewLatestDeptStatus <> tmp.wOldLatestDeptStatus
                UNION ALL
                SELECT  req.wRequestNo,
                        tmp.wDeptReqRoomRID,
                        wDeptRespRoomRID = tmp.RowID,
                        ma.wAgentCode_Display,
                        wAgentCode_Name = ma.wCName,
                        wApplyStaff = mu.wADAccount,
                        wFollowStaff = '',
                        wDeptStatus = '',
                        wDeptStatusName = '',
                        wType = CONCAT('RespStatus', '_', tmp.wNewLatestRepStatus)
                FROM #vDeptRespRoom_DataSet tmp
                INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.wDeptReqRoomRid
                INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = req.wAgentCodeIn
                INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wApplyStaffRid
                WHERE tmp.wNewLatestRepStatus IN ('C', 'CL')
                    AND tmp.wNewLatestRepStatus <> tmp.wOldLatestRepStatus
            )

            SELECT @pXML = (
                SELECT wRequestNo,
                       wDeptReqRoomRID,
                       wDeptRespRoomRID,
                       wAgentCode_Display,
                       wAgentCode_Name,
                       wApplyStaff,
                       wDeptStatus,
                       wDeptStatusName,
                       wType 
                FROM cteResult
                WHERE wApplyStaff <> ''
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF @pXML IS NOT NULL
                EXEC spa.SunPeople_WriteApiLogForDeptRoom @pXML;

            -------------------------------------------------------------------------------------------------------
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
                SELECT RowID FROM #vDeptRespRoom_DataSet;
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

        IF OBJECT_ID('tempdb..#vDeptRespRoom_DataSet') IS NOT NULL
            DROP TABLE #vDeptRespRoom_DataSet;
    END;
GO
