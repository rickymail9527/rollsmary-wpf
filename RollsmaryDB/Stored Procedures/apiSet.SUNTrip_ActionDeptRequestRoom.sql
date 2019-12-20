SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_ActionDeptRequestRoom]
    @pXML           XML,
    @pActionType    CHAR(1), -- I/D
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------------------
        DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY, wRequestNo VARCHAR(30));

        -- SELECT * FROM @vResult;
        ----------------------------------------------------------------

        DECLARE @pMainCompNo        INT = 10;

        DECLARE @sBeginTranCount    INT = 0,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sToday             DATE = CONVERT(DATE, dbo.fnUTC8Now());

        DECLARE @sApplyStaffRid     BIGINT = 0,
                @sApplyDepartment   VARCHAR(20),
                @vXML               XML;
                
        DECLARE @vDeptRequestRoom TABLE (
            wAgentCodeIn    VARCHAR(14),
            wHotelRID       BIGINT,
            wRoomRID        BIGINT,
            wBigBedQty      INT,
            wTwinBedQty     INT,
            wSuiteRoom1Qty  INT,
            wSuiteRoom2Qty  INT,
            wSuiteRoom3Qty  INT,
            wStartDate      DATE,
            wEndDate        DATE,
            wRemark         NVARCHAR(4000)
        );

        INSERT INTO @vDeptRequestRoom (
            wAgentCodeIn,
            wHotelRID,
            wRoomRID,
            wBigBedQty,
            wTwinBedQty,
            wSuiteRoom1Qty,
            wSuiteRoom2Qty,
            wSuiteRoom3Qty,
            wStartDate,
            wEndDate,
            wRemark
        )
        SELECT  wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',      'VARCHAR(14)') ,
                wHotelRID       = T.tmp.value('@wHotelRID',         'BIGINT'),
                wRoomRID        = T.tmp.value('@wRoomRID',          'BIGINT'),
                wBigBedQty      = T.tmp.value('@wBigBedQty',        'INT'),
                wTwinBedQty     = T.tmp.value('@wTwinBedQty',       'INT'),
                wSuiteRoom1Qty  = T.tmp.value('@wSuiteRoom1Qty',    'INT'),
                wSuiteRoom2Qty  = T.tmp.value('@wSuiteRoom2Qty',    'INT'),
                wSuiteRoom3Qty  = T.tmp.value('@wSuiteRoom3Qty',    'INT'),
                wStartDate      = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(10)'), ''),
                wEndDate        = NULLIF(T.tmp.value('@wEndDate',   'VARCHAR(10)'), ''),
                wRemark         = T.tmp.value('@wRemark',           'NVARCHAR(4000)')
        FROM @pXML.nodes('Record') T(tmp);

        -- Checking
        ---------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vDeptRequestRoom tmp INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tmp.wAgentCodeIn)
            SET @sErrMsg = N'AgentCodeIn is invalid';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vDeptRequestRoom tmp INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = tmp.wHotelRID AND h.wStatus = 'A')
            SET @sErrMsg = N'Hotel is invalid';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vDeptRequestRoom tmp LEFT JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = tmp.wRoomRID AND hr.wHotelRid = tmp.wHotelRID WHERE NULLIF(tmp.wRoomRID, 0) IS NULL OR (hr.RowID IS NOT NULL AND hr.wStatus = 'A'))
            SET @sErrMsg = N'Room is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE ISNULL(wBigBedQty, 0) + ISNULL(wTwinBedQty, 0) + ISNULL(wSuiteRoom1Qty, 0) + ISNULL(wSuiteRoom2Qty, 0) + ISNULL(wSuiteRoom3Qty, 0) <= 0)
            SET @sErrMsg = N'RoomQty is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE wStartDate IS NULL OR wEndDate IS NULL OR wStartDate >= wEndDate)
            SET @sErrMsg = N'StartDate or EndDate is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE wStartDate < @sToday)
            SET @sErrMsg = N'入住日期不能小於今天';

        -- 要求人、要求部門
        ---------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL
        BEGIN
            SELECT TOP(1) @sApplyStaffRid = RowID, 
                          @sApplyDepartment = wDept 
            FROM dbo.mUsr WITH(NOLOCK) 
            WHERE wStatus = 'ACTIVE'
                AND wUsrId = 'APP' 
                AND wDept IN ('DEVELOP', 'HOUSEKEEPER','ROOM')
            ORDER BY wUsrId;

            IF ISNULL(@sApplyStaffRid, 0) <= 0
                SET @sErrMsg = N'請在任一部門MD、CS、VIP創建一個UserId為APP的用戶';
        END
        
        ---------------------------------------------------------------------------------------
        IF @sErrMsg IS NOT NULL
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg  = @sErrMsg;
            RETURN;
        END
        ---------------------------------------------------------------------------------------

        SET @vXML = (
            SELECT  RowID               = 0,
                    wRequestNo          = '',
                    wRequestDepartment  = 'ROOM',
                    wAgentCodeIn        = wAgentCodeIn,
                    wHotelRid           = wHotelRID,
                    wRoomRid            = wRoomRID,
                    wBigBedQty          = wBigBedQty,
                    wTwinBedQty         = wTwinBedQty,
                    wSuiteRoom1Qty      = wSuiteRoom1Qty,
                    wSuiteRoom2Qty      = wSuiteRoom2Qty,
                    wSuiteRoom3Qty      = wSuiteRoom3Qty,
                    wDayOfStay          = DATEDIFF(DAY, wStartDate, wEndDate),
                    wStartDate          = wStartDate,
                    wEndDate            = wEndDate,
                    wRemark             = ISNULL(wRemark, ''),
                    wStaffFollowedRid   = 0,
                    wDeptFollowedCode   = 'ROOM',
                    wStatus             = 'A',
                    wRespFlag           = 'N',
                    wCrtDt              = @sNow,
                    wCrtBy              = ISNULL(@sApplyStaffRid, 0),
                    wUpdDt              = @sNow,
                    wUpdBy              = ISNULL(@sApplyStaffRid, 0),
                    wEventRid           = 0,
                    wIsNewReqRoom       = 'Y',
                    wIsCancel           = 'N',
                    wCancelDt           = NULL,
                    wTotalAmt           = 0,
                    wApplyStaffRid      = ISNULL(@sApplyStaffRid, 0),
                    wApplyDepartment    = ISNULL(@sApplyDepartment, 'DEVELOP'),
                    wGUID               = NEWID(),
                    wIsReqBooking       = 'N',
                    wIsSunTrip          = 'Y'
            FROM @vDeptRequestRoom
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @vXML IS NOT NULL AND @pActionType = 'I'
            BEGIN
                INSERT INTO @vResult ( RowID, wRequestNo )
                EXEC CRM.spa.SetDeptRequsetRoom @pXML           = @vXML,
                                                @pActionType    = @pActionType,
                                                @pMainCompNo    = @pMainCompNo,
                                                @pReturnResult  = @pReturnResult,
                                                @pTestMode      = @pTestMode,
                                                @pErrCode       = @sErrCode OUTPUT,
                                                @pErrMsg        = @sErrMsg OUTPUT;
            END

            ----------------------------------------------------------------------------------
            IF NULLIF(@sErrMsg, '') IS NOT NULL
            BEGIN
                SET @pErrCode = ISNULL(IIF(@sErrCode <= 0, NULL, @sErrCode), 70001);
                SET @pErrMsg = @sErrMsg;
            END

            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1 OR @pErrMsg <> ''
                    ROLLBACK TRAN;
                ELSE
                    COMMIT TRAN;
            END;

            -- return result
            ----------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT RowID, wRequestNo FROM @vResult;
        END TRY
        BEGIN CATCH
            DECLARE @xstate INT ,
                    @sProcedureName VARCHAR(100) ,
                    @sCatchErrorCode INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @sRtnCodeLog INT ,
                    @sErrMessageLog NVARCHAR(4000);
	        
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
        END CATCH
    END
GO
