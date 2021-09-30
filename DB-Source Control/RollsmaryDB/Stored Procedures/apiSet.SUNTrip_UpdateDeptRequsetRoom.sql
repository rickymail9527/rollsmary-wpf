SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_UpdateDeptRequsetRoom]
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
        -- DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY, wRequestNo VARCHAR(30));

        -- SELECT * FROM @vResult;
        ----------------------------------------------------------------

        DECLARE @pMainCompNo        INT = 10;

        DECLARE @sBeginTranCount    INT = 0,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @sUpdBy             BIGINT,
                @vReqXML            XML,
                @vRespXML           XML;
                
        DECLARE @vDeptRequestRoom TABLE (
            RowID       BIGINT,
            wRequestNo  VARCHAR(30),
            wRemark     NVARCHAR(4000)
        );

        INSERT INTO @vDeptRequestRoom (
            wRequestNo,
            wRemark
        )
        SELECT  wRequestNo  = T.tmp.value('@wRequestNo',    'VARCHAR(30)') ,
                wRemark     = T.tmp.value('@wRemark',       'NVARCHAR(4000)')
        FROM @pXML.nodes('Record') T(tmp);

        -- Checking
        ---------------------------------------------------------------------------------------
        UPDATE tmp
        SET RowID = req.RowID
        FROM @vDeptRequestRoom tmp
        INNER JOIN CRM.dbo.eDeptReqRoom req WITH(NOLOCK) ON req.wRequestNo = tmp.wRequestNo AND req.wStatus = 'A';
        
        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE wRequestNo IS NULL OR wRequestNo = '')
            SET @sErrMsg = N'requestno is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE RowID IS NULL)
            SET @sErrMsg = N'no such hotel request';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vDeptRequestRoom WHERE wRemark IS NULL OR wRemark = '')
            SET @sErrMsg = N'remark is invalid'

        -- 要求人、要求部門
        ---------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL
        BEGIN
            SELECT TOP(1) @sUpdBy = RowID
            FROM dbo.mUsr WITH(NOLOCK) 
            WHERE wStatus = 'ACTIVE'
                AND wUsrId = 'APP' 
                AND wDept IN ('DEVELOP', 'HOUSEKEEPER','ROOM')
            ORDER BY wUsrId;

            IF ISNULL(@sUpdBy, 0) <= 0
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

        SET @vReqXML = (
            SELECT  req.RowID,
                    req.wRequestNo,
                    req.wRequestDepartment,
                    req.wAgentCodeIn,
                    req.wHotelRid,
                    req.wRoomRid,
                    req.wBigBedQty,
                    req.wTwinBedQty,
                    req.wSuiteRoom1Qty,
                    req.wSuiteRoom2Qty,
                    req.wSuiteRoom3Qty,
                    req.wDayOfStay,
                    req.wStartDate,
                    req.wEndDate,
                    wRemark = CONCAT(req.wRemark, IIF(req.wRemark IS NULL OR req.wRemark = '', '', CHAR(10)), tmp.wRemark),
                    req.wStaffFollowedRid,
                    req.wDeptFollowedCode,
                    req.wStatus,
                    req.wRespFlag,
                    req.wCrtDt,
                    req.wCrtBy,
                    wUpdDt  = @sNow,
                    wUpdBy  = @sUpdBy,
                    req.wEventRid,
                    req.wIsNewReqRoom,
                    req.wIsCancel,
                    req.wCancelDt,
                    req.wTotalAmt,
                    req.wApplyStaffRid,
                    req.wApplyDepartment,
                    req.wGUID,
                    req.wIsTestMode,
                    wIsReqBooking       = 'N',
                    wIsSunTrip          = 'Y'
            FROM @vDeptRequestRoom tmp
            INNER JOIN CRM.dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.RowID
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        SET @vRespXML = (
            SELECT  resp.RowID,
                    resp.wDeptReqRoomRid,
                    resp.wHotelRid,
                    resp.wRoomRid,
                    resp.wBigBedQty,
                    resp.wTwinBedQty,
                    resp.wSuiteRoom1Qty,
                    resp.wSuiteRoom2Qty,
                    resp.wSuiteRoom3Qty,
                    resp.wDayOfStay,
                    resp.wStartDate,
                    resp.wEndDate,
                    resp.wStatus,
                    resp.wRepStatus,
                    wRemark = CONCAT(resp.wRemark, IIF(resp.wRemark IS NULL OR resp.wRemark = '', '', CHAR(10)), tmp.wRemark),
                    resp.wCrtDt,
                    resp.wCrtBy,
                    wUpdDt = @sNow,
                    wUpdBy = @sUpdBy,
                    resp.wIsApproved,
                    resp.wTotalAmount,
                    resp.wDeptStatus,
                    resp.wBookingRid,
                    resp.wCancelReason,
                    resp.wGUID,
                    resp.wIsExtRoom
            FROM @vDeptRequestRoom tmp
            INNER JOIN CRM.dbo.eDeptRespRoom resp WITH(NOLOCK) ON resp.wDeptReqRoomRid = tmp.RowID AND resp.wStatus = 'A'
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

            -- CRM.dbo.eDeptReqRoom
            IF NULLIF(@sErrMsg, '') IS NULL AND @vReqXML IS NOT NULL AND @pActionType = 'U'
            BEGIN
                EXEC CRM.spa.SetDeptRequsetRoom @pXML           = @vReqXML,
                                                @pActionType    = @pActionType,
                                                @pMainCompNo    = @pMainCompNo,
                                                @pReturnResult  = @pReturnResult,
                                                @pTestMode      = @pTestMode,
                                                @pErrCode       = @sErrCode OUTPUT,
                                                @pErrMsg        = @sErrMsg OUTPUT;
            END

            -- CRM.dbo.eDeptRespRoom
            IF NULLIF(@sErrMsg, '') IS NULL AND @vRespXML IS NOT NULL AND @pActionType = 'U'
            BEGIN
                EXEC CRM.spa.SetDeptResponseRoom @pXML          = @vRespXML,
                                                 @pActionType   = @pActionType,
                                                 @pMainCompNo   = @pMainCompNo,
                                                 @pReturnResult = 'N',
                                                 @pTestMode     = @pTestMode,
                                                 @pErrCode      = @pErrCode OUTPUT,
                                                 @pErrMsg       = @pErrMsg OUTPUT;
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
