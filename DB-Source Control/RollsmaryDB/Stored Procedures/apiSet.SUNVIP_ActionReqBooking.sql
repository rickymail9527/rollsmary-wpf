SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNVIP_ActionReqBooking]
    @pXML           XML,
    @pActionType    CHAR(1), -- I/D
    @pReturnResult  CHAR(1),
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------------------
         --DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);

         --SELECT * FROM @vResult;
        ----------------------------------------------------------------

        DECLARE @pMainCompNo        INT = 10;

        DECLARE @sBeginTranCount    INT = 0,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @vXML               XML;

        -- 新增訂務需求
        ----------------------------------------------------------------
        IF @pActionType = 'I'
        BEGIN
            DECLARE @vReqBooking_New TABLE (
                wBookingType    VARCHAR(30),
                wAgentCodeIn    VARCHAR(14),
                wHotelRid       BIGINT,
	            wHotelRoomRid   BIGINT,
	            wCheckInDate    DATE,
	            wCheckOutDate   DATE,
	            wBigBedRoomQty  INT,
	            wTwinBedRoomQty INT,
	            wSuiteRoom1Qty  INT,
	            wSuiteRoom2Qty  INT,
	            wSuiteRoom3Qty  INT,
	            wRemark         NVARCHAR(4000),
                wReqUserRid     BIGINT,
                wUpdBy          BIGINT
            );

            INSERT INTO @vReqBooking_New (
                wBookingType,
                wAgentCodeIn,
                wHotelRid,
                wHotelRoomRid,
                wCheckInDate,
                wCheckOutDate,
                wBigBedRoomQty,
                wTwinBedRoomQty,
                wSuiteRoom1Qty,
                wSuiteRoom2Qty,
                wSuiteRoom3Qty,
                wRemark,
                wReqUserRid,
                wUpdBy
            )
            SELECT  wBookingType    = T.tmp.value('@wBookingType',      'VARCHAR(30)'),
                    wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',      'VARCHAR(14)'),
                    wHotelRid       = T.tmp.value('@wHotelRid',         'BIGINT'),
	                wHotelRoomRid   = T.tmp.value('@wHotelRoomRid',     'BIGINT'),
	                wCheckInDate    = NULLIF(T.tmp.value('@wCheckInDate',   'VARCHAR(20)'), ''),
	                wCheckOutDate   = NULLIF(T.tmp.value('@wCheckOutDate',  'VARCHAR(20)'), ''),
	                wBigBedRoomQty  = T.tmp.value('@wBigBedRoomQty',    'INT'),
	                wTwinBedRoomQty = T.tmp.value('@wTwinBedRoomQty',   'INT'),
	                wSuiteRoom1Qty  = T.tmp.value('@wSuiteRoom1Qty',    'INT'),
	                wSuiteRoom2Qty  = T.tmp.value('@wSuiteRoom2Qty',    'INT'),
	                wSuiteRoom3Qty  = T.tmp.value('@wSuiteRoom3Qty',    'INT'),
	                wRemark         = T.tmp.value('@wRemark',           'NVARCHAR(4000)'),
                    wReqUserRid     = T.tmp.value('@wReqUserRid',       'BIGINT'),
                    wUpdBy          = T.tmp.value('@wUpdBy',            'BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp);

            SET @vXML = (
                SELECT  RowID           = 0,
                        wGUID           = NEWID(),
                        wBookingType    = UPPER(tmp.wBookingType),
                        tmp.wAgentCodeIn,
                        wReqDeptCd      = ISNULL(req_u.wDept, ''),
                        tmp.wReqUserRid,
                        wReqStatus      = 'P', -- 待處理
                        wUpdBy          = req_u.RowID,
                        RecordState     = 'I',
                        (SELECT rbh.* FOR XML RAW('Detail'), TYPE) -- dbo.eReqBookingHotel
                FROM @vReqBooking_New tmp
                LEFT JOIN dbo.mUsr req_u WITH(NOLOCK) ON req_u.RowID = tmp.wReqUserRid
                OUTER APPLY (
                    SELECT  RowID   = 0,
                            wGUID   = NEWID(),
                            tmp.wHotelRid,
                            wHotelRoomRid = 0,
                            tmp.wCheckInDate,
                            tmp.wCheckOutDate,
                            tmp.wBigBedRoomQty,
                            tmp.wTwinBedRoomQty,
                            tmp.wSuiteRoom1Qty,
                            tmp.wSuiteRoom2Qty,
                            tmp.wSuiteRoom3Qty,
                            tmp.wRemark
                ) rbh
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END

        -- 刪除訂務需求
        ----------------------------------------------------------------
        IF @pActionType = 'D'
        BEGIN
            DECLARE @vReqBooking_Delete TABLE ( RowID BIGINT PRIMARY KEY, wUpdBy BIGINT);

            INSERT INTO @vReqBooking_Delete (RowID, wUpdBy)
            SELECT wReqBookingRid, wUpdBy FROM (
                SELECT  wReqBookingRid  = T.tmp.value('@wReqBookingRid',    'BIGINT'),
                        wUpdBy          = T.tmp.value('@wUpdBy',            'BIGINT')
                FROM @pXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE tmp.wReqBookingRid > 0 GROUP BY wReqBookingRid, wUpdBy;

            SET @vXML = (
                SELECT  rb.RowID,
                        rb.wGUID,
                        rb.wBookingType,
                        wReqStatus = 'DL',
                        tmp.wUpdBy,
                        RecordState = 'D',
                        (SELECT rbh.RowID,
                                rbh.wGUID 
                         FROM CRM.dbo.eReqBookingHotel rbh WITH(NOLOCK) 
                         WHERE rbh.wReqBookingRid = rb.RowID
                         FOR XML RAW('Detail'), TYPE
                         )
                FROM @vReqBooking_Delete tmp
                INNER JOIN CRM.dbo.eReqBooking rb WITH(NOLOCK) ON rb.RowID = tmp.RowID
                WHERE rb.wStatus = 'A'
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END
        
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            IF @vXML IS NOT NULL
            BEGIN
                EXEC CRM.spa.ActionReqBooking @pXML             = @vXML,
                                              @pMainCompNo      = @pMainCompNo,
                                              @pReturnResult    = @pReturnResult,
                                              @pTestMode        = @pTestMode,
                                              @pErrCode         = @sErrCode OUTPUT,
                                              @pErrMsg          = @sErrMsg OUTPUT;
            END
            ----------------------------------------------------------------------------------
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
                    ROLLBACK TRAN;
                ELSE
                    COMMIT TRAN;
            END;

            -- return result
            ----------------------------------------------------------------------------------
            --IF @pReturnResult = 'Y'
            --    SELECT RowID FROM @vResult;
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
