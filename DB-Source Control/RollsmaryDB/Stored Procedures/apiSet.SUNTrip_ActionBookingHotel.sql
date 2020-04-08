SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_ActionBookingHotel]
    @pXML           XML,
    @pReturnResult  CHAR(1) = 'N',
    @pTestMode      INT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------
        DECLARE @vResult TABLE ( 
            wHotelBookingRID    BIGINT NOT NULL, 
            wHotelRefNo         VARCHAR(30), 
            wRoomBookingRID     BIGINT NOT NULL, 
            wRoomRefNo          VARCHAR(30), 
            wGetKeyPwd          VARCHAR(10)
        );

        -- SELECT * FROM @vResult;
        ----------------------------------------------

        DECLARE @pMainCompNo        INT = 10;

        DECLARE @sBeginTranCount    INT = 0 ,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @vXML               XML;

        DECLARE @sRecCount1         INT = 0 ,   -- 酒店
                @sRuningIndex1      INT = 1 ,
                @sHotelBookingRID   BIGINT, 
                @sBookingHotelRID   BIGINT,
                @sHotelRefNo        VARCHAR(30);
                
        DECLARE @sRecCount2         INT = 0 ,
                @sRuningIndex2      INT = 1 ,   -- 房間
                @sRoomBookingRID    BIGINT, 
                @sRoomRefNo         VARCHAR(30), 
                @sGetKeyPwd         VARCHAR(10);

        DECLARE @vBookingHotel_DataSet TABLE (
            wHotelRID       BIGINT,
            wAgentCodeIn    VARCHAR(14),
            wPaymentMethod  VARCHAR(30),
            wCheckInDate    DATE,
            wCheckOutDate   DATE,
            wBedType        VARCHAR(30),
            wUpdBy          BIGINT
        );

        DECLARE @vBookingRoom_DataSet TABLE (
            RowNum          INT,
            wRoomRID        BIGINT,
            wCheckInDate    DATE,
            wCheckOutDate   DATE,
            wCurrCode       VARCHAR(30),
            wTotalAmount    NUMERIC(18, 4),
            wNeedBreakfast  CHAR(1),
            wBreakfastAmt   NUMERIC(8, 4),
            wNeedExtraBed   CHAR(1),
            wExtrBedAmt     NUMERIC(18, 4),
            wBedType        VARCHAR(30),
            wAllowSmoking   CHAR(1),
            wAllowRoomExp   CHAR(1),
            wGetKeyMethod   VARCHAR(10)
        );

        -- 經手人
        ---------------------------------------------------------------------------------------
        DECLARE @sUpdBy BIGINT;
        SELECT TOP(1) @sUpdBy = RowID
        FROM dbo.mUsr WITH(NOLOCK) 
        WHERE wStatus = 'ACTIVE'
            AND wUsrId = 'APP' 
            AND wDept IN ('DEVELOP', 'HOUSEKEEPER','ROOM')
        ORDER BY wUsrId;

        IF ISNULL(@sUpdBy, 0) <= 0
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = N'請在任一部門MD、CS、VIP創建一個UserId為APP的用戶';
            RETURN;
        END
        ---------------------------------------------------------------------------------------

        -- 扣數櫃檯APP
        ---------------------------------------------------------------------------------------
        DECLARE @vAppServiceCounterRid BIGINT;
        SELECT TOP(1) @vAppServiceCounterRid = RowID
        FROM CRM.dbo.mServiceCounter WITH(NOLOCK)
        WHERE wStatus = 'A'
            AND wCode = 'APP';

        IF ISNULL(@vAppServiceCounterRid, 0) <= 0
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = N'請創建櫃檯APP';
            RETURN;
        END
        ---------------------------------------------------------------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        SET @sBeginTranCount = @@TRANCOUNT;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            -- 酒店數量
            SET @sRuningIndex1  = 1;
            SET @sRecCount1     = @pXML.query('count(HotelLst/Hotel)').value('.', 'INT');

            WHILE @sRuningIndex1 <= @sRecCount1 
            BEGIN
                DELETE FROM @vBookingHotel_DataSet;
                DELETE FROM @vBookingRoom_DataSet;

                SET @vXML = @pXML.query('(HotelLst/Hotel)[sql:variable("@sRuningIndex1")]');
                
                INSERT INTO @vBookingHotel_DataSet (
                    wHotelRID,
                    wAgentCodeIn,
                    wPaymentMethod,
                    wCheckInDate,
                    wCheckOutDate,
                    wBedType,
                    wUpdBy
                )
                SELECT  wHotelRID       = T.tmp.value('@wHotelRID',             'BIGINT'),
                        wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',          'VARCHAR(14)'),
                        wPaymentMethod  = T.tmp.value('@wPaymentMethod',        'VARCHAR(30)'),
                        wCheckInDate    = NULLIF(T.tmp.value('@wCheckInDate',   'VARCHAR(10)'), ''),
                        wCheckOutDate   = NULLIF(T.tmp.value('@wCheckOutDate',  'VARCHAR(10)'), ''),
                        wBedType        = T.tmp.value('@wBedType',              'VARCHAR(30)'),
                        wUpdBy          = @sUpdBy
                FROM @vXML.nodes('Hotel') T(tmp);
                
                INSERT INTO @vBookingRoom_DataSet (
                    RowNum,
                    wRoomRID,
                    wCheckInDate,
                    wCheckOutDate,
                    wCurrCode,
                    wTotalAmount,
                    wNeedBreakfast,
                    wBreakfastAmt,
                    wNeedExtraBed,
                    wExtrBedAmt,
                    wBedType,
                    wAllowSmoking,
                    wAllowRoomExp,
                    wGetKeyMethod
                )
                SELECT  RowNum          = ROW_NUMBER() OVER (ORDER BY @sNow),
                        wRoomRID        = T.tmp.value('@wRoomRID',                  'BIGINT'),
                        wCheckInDate    = NULLIF(T.tmp.value('@wCheckInDate',       'VARCHAR(10)'), ''),
                        wCheckOutDate   = NULLIF(T.tmp.value('@wCheckOutDate',      'VARCHAR(10)'), ''),
                        wCurrCode       = T.tmp.value('@wCurrCode',                 'VARCHAR(30)'),
                        wTotalAmount    = T.tmp.value('@wTotalAmount',              'NUMERIC(18, 4)'),
                        wNeedBreakfast  = T.tmp.value('@wNeedBreakfast',            'CHAR(1)'),
                        wBreakfastAmt   = T.tmp.value('@wBreakfastAmt',             'NUMERIC(18, 4)'),
                        wNeedExtraBed   = T.tmp.value('@wNeedExtraBed',             'CHAR(1)'),
                        wExtrBedAmt     = T.tmp.value('@wExtrBedAmt',               'NUMERIC(18, 4)'),
                        wBedType        = T.tmp.value('@wBedType',                  'VARCHAR(30)'),
                        wAllowSmoking   = T.tmp.value('@wAllowSmoking',             'CHAR(1)'),
                        wAllowRoomExp   = T.tmp.value('@wAllowRoomExp',             'CHAR(1)'),
                        wGetKeyMethod   = T.tmp.value('@wGetKeyMethod',             'VARCHAR(30)')
                FROM @vXML.nodes('Hotel/Room') T(tmp);
               
                -- 生成酒店訂單
                ----------------------------------------------------------------------------------------------
                SET @vXML = ( SELECT *, wRoomQty = (SELECT COUNT(1) FROM @vBookingRoom_DataSet) FROM @vBookingHotel_DataSet FOR XML RAW('Record'));
                
                EXEC apiSet.SUNTrip_SetBookingHotel @pXML               = @vXML,
                                                    @pActionType        = 'I',
                                                    @pMainCompNo        = @pMainCompNo,
                                                    @pTestMode          = @pTestMode,
                                                    @pBookingRid        = @sHotelBookingRID OUTPUT,
                                                    @pBookingHotelRid   = @sBookingHotelRID OUTPUT,
                                                    @pRefNo             = @sHotelRefNo OUTPUT,
                                                    @pErrCode           = @sErrCode OUTPUT,
                                                    @pErrMsg            = @sErrMsg OUTPUT;
                
                -- 生成房間訂單
                ----------------------------------------------------------------------------------------------
                IF NULLIF(@sErrMsg, '') IS NULL
                BEGIN
                    SET @sRuningIndex2  = 1;
                    SET @sRecCount2     = (SELECT COUNT(1) FROM @vBookingRoom_DataSet);

                    WHILE @sRuningIndex2 <= @sRecCount2
                    BEGIN
                        ----------------------------------------------------------------------------------------------
                        SET @vXML = (
                            SELECT  wHotelBookingRID  = @sHotelBookingRID,
                                    wBookingHotelRID  = @sBookingHotelRID,
                                    bh.wHotelRID,
                                    bh.wPaymentMethod,
                                    br.*,
                                    bh.wUpdBy
                            FROM @vBookingRoom_DataSet br
                            CROSS JOIN @vBookingHotel_DataSet bh
                            WHERE RowNum = @sRuningIndex2
                            FOR XML RAW('Record')
                        );
                        
                        EXEC apiSet.SUNTrip_SetBookingRoom @pXML            = @vXML,
                                                           @pActionType     = 'I',
                                                           @pMainCompNo     = @pMainCompNo,
                                                           @pTestMode       = @pTestMode,
                                                           @pBookingRid     = @sRoomBookingRid OUTPUT,
                                                           @pRefNo          = @sRoomRefNo OUTPUT,
                                                           @pGetKeyPwd      = @sGetKeyPwd OUTPUT,
                                                           @pErrCode        = @sErrCode OUTPUT,
                                                           @pErrMsg         = @sErrMsg OUTPUT;
                        
                        ----------------------------------------------------------------------------------------------
                        IF NULLIF(@sErrMsg, '') IS NOT NULL
                        BEGIN
                            BREAK;
                        END

                        INSERT INTO @vResult (
                            wHotelBookingRID,
                            wHotelRefNo,
                            wRoomBookingRID,
                            wRoomRefNo,
                            wGetKeyPwd
                        )
                        VALUES (
                            @sHotelBookingRID,
                            @sHotelRefNo,
                            @sRoomBookingRID,
                            @sRoomRefNo,
                            @sGetKeyPwd
                        );

                        ----------------------------------------------------------------------------------------------
                        SET @sRuningIndex2 = @sRuningIndex2 + 1;
                    END
                END

                ----------------------------------------------------------------------------------------------
                IF NULLIF(@sErrMsg, '') IS NOT NULL
                BEGIN
                    BREAK;
                END

                ----------------------------------------------------------------------------------------------
                SET @sRuningIndex1 = @sRuningIndex1 + 1;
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
            --------------------------------------------------------------------------------------------------
            IF @pReturnResult = 'Y'
                SELECT * FROM @vResult;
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
