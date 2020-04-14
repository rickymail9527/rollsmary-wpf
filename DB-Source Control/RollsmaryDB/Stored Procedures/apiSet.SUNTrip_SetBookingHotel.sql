SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_SetBookingHotel]
    @pXML               XML,
    @pActionType        CHAR(1),
    @pMainCompNo        INT,
    @pTestMode          INT,
    @pBookingRid        BIGINT OUTPUT,
    @pBookingHotelRid   BIGINT OUTPUT,
    @pRefNo             VARCHAR(30) OUTPUT,
    @pErrCode           INT OUTPUT,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount    INT = 0 ,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sToday             DATE = CONVERT(DATE, dbo.fnUTC8Now());

        DECLARE @vBookingHotel_DataSet TABLE (
            wHotelRID       BIGINT,
            wAgentCodeIn    VARCHAR(14),
            wPaymentMethod  VARCHAR(30),
            wCheckInDate    DATE,
            wCheckOutDate   DATE,
            wBedType        VARCHAR(30),
            wRoomQty        INT,
            wUpdBy          BIGINT
        );
        
        INSERT INTO @vBookingHotel_DataSet (
            wHotelRID,
            wAgentCodeIn,
            wPaymentMethod,
            wCheckInDate,
            wCheckOutDate,
            wBedType,
            wRoomQty,
            wUpdBy
        )
        SELECT  wHotelRID       = T.tmp.value('@wHotelRID',             'BIGINT'),
                wAgentCodeIn    = T.tmp.value('@wAgentCodeIn',          'VARCHAR(14)'),
                wPaymentMethod  = T.tmp.value('@wPaymentMethod',        'VARCHAR(30)'),
                wCheckInDate    = NULLIF(T.tmp.value('@wCheckInDate',   'VARCHAR(10)'), ''),
                wCheckOutDate   = NULLIF(T.tmp.value('@wCheckOutDate',  'VARCHAR(10)'), ''),
                wBedType        = T.tmp.value('@wBedType',              'VARCHAR(30)'),
                wRoomQty        = T.tmp.value('@wRoomQty',              'INT'),
                wUpdBy          = T.tmp.value('@wUpdBy',                'BIGINT')
        FROM @pXML.nodes('Record') T(tmp);
        
        -- Checking
        -------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = tmp.wHotelRID WHERE h.wStatus = 'A' AND h.wIsBase = 1 AND h.wIsSunTrip = 'Y')
            SET @sErrMsg = N'Hotel is invalid';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = tmp.wHotelRID WHERE h.wDebitServiceCounter > 0 )
            SET @sErrMsg = N'酒店未設置扣數櫃台';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = tmp.wAgentCodeIn WHERE ma.wStatus = 'A' AND ma.wType IN ('AGENT','STORE','STOREC'))
            SET @sErrMsg = N'AgentCode is invalid';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp INNER JOIN CRM.dbo.mLookUp lu WITH(NOLOCK) ON tmp.wPaymentMethod = lu.wCode WHERE lu.wType = 'PAYMENT_TYPE_HOTEL' AND lu.wLangCd = 'zh-tw' AND lu.wStatus = 'A')
            SET @sErrMsg = N'Paymentmethod is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp WHERE tmp.wCheckInDate IS NULL OR tmp.wCheckOutDate IS NULL OR tmp.wCheckInDate >= tmp.wCheckOutDate)
            SET @sErrMsg = N'CheckInDate or CheckOutDate is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vBookingHotel_DataSet WHERE wCheckInDate < @sToday)
            SET @sErrMsg = N'入住日期不能小於今天';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vBookingHotel_DataSet tmp WHERE ISNULL(tmp.wRoomQty, 0) <= 0)
            SET @sErrMsg = N'Not setting booking room.';
            
        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM CRM.dbo.mServiceCounter WITH(NOLOCK) WHERE wStatus = 'A' AND wCode = 'APP')
            SET @sErrMsg = N'請創建櫃檯APP';

        IF @sErrMsg IS NOT NULL
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = @sErrMsg;
            RETURN;
        END
        -------------------------------------------------------------------------------------
        
        DECLARE @vBooking TABLE (
            RowID                BIGINT             NOT NULL,
            wBookingType         VARCHAR(30)        NOT NULL,
            wRefNo               VARCHAR(30)        NOT NULL,
            [GUID]               UNIQUEIDENTIFIER   NOT NULL,
            wReqCounterRid       BIGINT             NOT NULL,
            wDebitCounterRid     BIGINT             NOT NULL,
            wReqAgentCodeIn      VARCHAR(14)        NOT NULL,
            wDebitAgentCodeIn    VARCHAR(14)        NOT NULL,
            wReqCustomerRid      BIGINT             NOT NULL,
            wDebitCustomerRid    BIGINT             NOT NULL,
            wReqDepartment       VARCHAR(30)        NOT NULL,
            wReqUserRid          BIGINT             NOT NULL,
            wAsstBooker          NVARCHAR(50)       NOT NULL,
            wAssBookerTel        VARCHAR(100)       NOT NULL,
            wApprovalAgentCodeIn VARCHAR(14)        NOT NULL,
            wDebitDt             DATETIME2(7)       NOT NULL,
            wExpDt               DATETIME2(7)       NOT NULL,
            wCancelDebitDt       DATETIME2(7)       NULL,
            wCancelReasonCd      VARCHAR(30)        NULL,
            wCancelBy            BIGINT             NULL,
            wCancelDt            DATETIME2(7)       NULL,
            wCrtDt               DATETIME2(7)       NOT NULL,
            wCrtBy               BIGINT             NOT NULL,
            wUpdDt               DATETIME2(7)       NOT NULL,
            wUpdBy               BIGINT             NOT NULL,
            wTravePkgRid         BIGINT             NOT NULL,
            wEventCodeRid        BIGINT             NOT NULL,
            wAsstBookerEmail     NVARCHAR(50)       NOT NULL,
            wDeptFollwedCd       VARCHAR(30)        NOT NULL,
            wStaffFollwedRid     BIGINT             NOT NULL,
            wStaffTelephone      VARCHAR(100)       NOT NULL,
            wOwnerAuthTelephone  VARCHAR(100)       NOT NULL,
            wOtherReason         NVARCHAR(200)      NOT NULL,
            wDepositAmt          NUMERIC(18, 4)     NOT NULL,
            wGiftReasonCd        VARCHAR(30)        NOT NULL,
            wUseTravelPkg        CHAR(1)            NULL,
            wHasDeposit          CHAR(1)            NOT NULL,
            wDepositDebitDt      DATETIME2(7)       NOT NULL,
            wBookingStatus       VARCHAR(10)        NOT NULL,
            wCoordinator         NVARCHAR(50)       NOT NULL,
            wUser                NVARCHAR(50)       NOT NULL,
            wIsUser              CHAR(1)            NOT NULL
        );

        DECLARE @vBookingHotel TABLE (
            RowID                BIGINT             NOT NULL,
            wBookingRid          BIGINT             NOT NULL,
            wRequestRid          BIGINT             NOT NULL,
            wUseTravelAgency     CHAR(1)            NOT NULL,
            wTravelAgencyRid     BIGINT             NOT NULL,
            wRoomInProgress      INT                NOT NULL,
            wRoomCompleted       INT                NOT NULL,
            wRoomNotArrange      INT                NOT NULL,
            wRoomCancelled       INT                NOT NULL,
            wRoomUnQualified     INT                NOT NULL,
            wQuantity            INT                NOT NULL,
            wRegion              VARCHAR(3)         NOT NULL,
            wIsAgentHotel        CHAR(1)            NOT NULL,
            wStartDate           DATE               NOT NULL,
            wEndDate             DATE               NOT NULL,
            wDayOfStay           INT                NOT NULL,
            wBedType             VARCHAR(30)         NOT NULL,
            wPaymentMethod       VARCHAR(30)        NOT NULL,
            wReceiptNo           NVARCHAR(50)       NOT NULL,
            wRemark              NVARCHAR(500)      NOT NULL,
            wSeqNo               INT                NOT NULL,
            wCrtDt               DATETIME2(7)       NOT NULL,
            wCrtBy               BIGINT             NOT NULL,
            wUpdDt               DATETIME2(7)       NOT NULL,
            wUpdBy               BIGINT             NOT NULL,
            wBookingStatus       VARCHAR(3)         NOT NULL,
            wCounterRid          BIGINT             NOT NULL,
            wStatus              CHAR(1)            NOT NULL,
            wSource              VARCHAR(10)        NOT NULL
        );

        -- 扣數戶口
        DECLARE @pAgentCodeIn VARCHAR(14);
        SET @pAgentCodeIn = ( SELECT TOP(1) wAgentCodeIn FROM @vBookingHotel_DataSet );

        -- 戶口 Owner
        -------------------------------------------------------------------------------
        DECLARE @sReqCustomerRid        BIGINT,
                @sDebitCustomerRid      BIGINT,
                @sAsstBooker            NVARCHAR(50),
                @sAssBookerTel          VARCHAR(100),
                @sApprovalAgentCodeIn   VARCHAR(14),
                @sApprovalAgentTel      VARCHAR(100);

        SELECT TOP(1) @sReqCustomerRid      = RowID,
                      @sDebitCustomerRid    = RowID,
                      @sAsstBooker          = wCName,
                      @sAssBookerTel        = wTel,
                      @sApprovalAgentCodeIn = wAgentCodeIn
        FROM RollsMary.dbo.mAgent WITH(NOLOCK) 
        WHERE wUpLvlAgentCodeIn = @pAgentCodeIn
            AND wType = 'AUTH'
            AND wAuthIdentity = 'OWNER'
            AND wStatus = 'A';
            
        -- 授權人電話
        SET @sApprovalAgentTel = STUFF((SELECT CONCAT(',+', wDialCode, '-', wTel)
                                        FROM RollsMary.dbo.eUsrSMSTel WITH(NOLOCK)
                                        WHERE wSMSGrp = 'TEL_GRP_TEL'
                                            AND wAgentCodeIn = CONVERT(VARCHAR(14), @sReqCustomerRid) 
											AND wStatus <> 'T'
                                        FOR XML PATH('')
                                ), 1, 1, N'');
        -------------------------------------------------------------------------------

        -- 跟進人、要求人
        -------------------------------------------------------------------------------
        -- MD轉介戶口
        DECLARE @sIsMDAgent CHAR(1)='N'; 
        -- MD跟進戶口，要求部門為：MD、VIP、FRONT
        DECLARE @sIsMDFollow CHAR(1) = 'N';
        -- 跟進部門
        DECLARE @sDeptFollwedCd VARCHAR(50);
        -- 跟進同事
        DECLARE @sStaffFollwedRid BIGINT;
        -- 跟進同事電話
        DECLARE @sStaffTelephone VARCHAR(100);
        -- 要求人
        DECLARE @sCoordinator NVARCHAR(100);

        IF EXISTS(  SELECT  1
                    FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
                    INNER JOIN RollsMary.dbo.mAgentFollow af WITH(NOLOCK) ON af.wAgentCodeIn = ma.wAgentCodeIn AND af.wStatus = 'A'
                    INNER JOIN RollsMary.dbo.mAgentFollowDtl afd WITH(NOLOCK) ON afd.wAgentFollowRid = af.RowID AND afd.wStatus = 'A'
                    INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.RowID = af.wDeptRid
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = afd.wUsrRid
                    WHERE   ma.wAgentCodeIn = @pAgentCodeIn
                        AND NULLIF(md.wUserLineGrp, '') IS NULL
                        AND NULLIF(af.wYearMth, '') IS NULL
                        AND NULLIF(afd.wYearMth, '') IS NULL
                        AND ma.wAgentType = 'GAMBLERS'
                        AND md.wCode = 'DEVELOP') 
        BEGIN
            SET @sIsMDAgent = 'Y'
        END;

        -- 如果不是MD轉介的戶口, 跟進部部門為MD、要求同事為MD / VIP / FRONT ？ 界面的跟進人還是戶口當前跟進人
        IF @sIsMDAgent = 'N' AND EXISTS (   SELECT  1
                                            FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
                                            INNER JOIN RollsMary.dbo.mAgentFollow af WITH(NOLOCK) ON af.wAgentCodeIn = ma.wAgentCodeIn AND af.wStatus = 'A'
                                            INNER JOIN RollsMary.dbo.mAgentFollowDtl afd WITH(NOLOCK) ON afd.wAgentFollowRid = af.RowID AND afd.wStatus = 'A'
                                            INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.RowID = af.wDeptRid
                                            INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = afd.wUsrRid
                                            WHERE   ma.wAgentCodeIn = @pAgentCodeIn
                                                AND NULLIF(md.wUserLineGrp, '') IS NULL
                                                AND NULLIF(af.wYearMth, '') IS NULL
                                                AND NULLIF(afd.wYearMth, '') IS NULL
                                                AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER', 'FRONT') -- 要求部門：MD、VIP、FRONT
                                            ) 
        BEGIN
            SET @sIsMDFollow = 'Y'
        END;

        IF @sIsMDAgent = 'Y' OR @sIsMDFollow = 'Y'
        BEGIN
            SELECT TOP(1) @sDeptFollwedCd = md.wCode,
                          @sStaffFollwedRid = mu.RowID,
                          @sStaffTelephone = CONCAT(CASE WHEN NULLIF(mu.wPrivateTelCountryCode, '') IS NULL THEN NULL ELSE ('+' + REPLACE(mu.wPrivateTelCountryCode, '+', '')) END,
                                                    CASE WHEN NULLIF(mu.wPrivateTel, '') IS NULL THEN NULL ELSE ('-' + REPLACE(mu.wPrivateTel, '-', '')) END), -- 刪除空白電話（原來顯示成：+-）
                          @sCoordinator = mu.wCName
            FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
            INNER JOIN RollsMary.dbo.mAgentFollow af WITH(NOLOCK) ON af.wAgentCodeIn = ma.wAgentCodeIn AND af.wStatus = 'A'
            INNER JOIN RollsMary.dbo.mAgentFollowDtl afd WITH(NOLOCK) ON afd.wAgentFollowRid = af.RowID AND afd.wStatus = 'A'
            INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.RowID = af.wDeptRid
            INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = afd.wUsrRid
            WHERE   ma.wAgentCodeIn = @pAgentCodeIn
                AND NULLIF(md.wUserLineGrp, '') IS NULL
                AND NULLIF(af.wYearMth, '') IS NULL
                AND NULLIF(afd.wYearMth, '') IS NULL
                AND md.wCode IN ('DEVELOP', 'HOUSEKEEPER', 'FRONT') -- 跟進部門：MD、VIP、FRONT
            ORDER BY md.wCode ASC, afd.wIsMainInCharge DESC
        END
        -------------------------------------------------------------------------------

        -- OP#32187，設定預設使用櫃檯（APP入的需求使用櫃檯APP）
        -------------------------------------------------------------------------------
        DECLARE @sReqServiceCounter BIGINT;
        SELECT @sReqServiceCounter = RowID 
        FROM CRM.dbo.mServiceCounter WITH(NOLOCK) 
        WHERE wStatus = 'A' 
            AND wCode = 'APP';
        -------------------------------------------------------------------------------

        INSERT INTO @vBooking
        SELECT  RowID                = 0,
                wBookingType         = 'HOTEL', -- 酒店訂單
                wRefNo               = '',
                [GUID]               = NEWID(),
                wReqCounterRid       = @sReqServiceCounter, -- 使用服務櫃台
                wDebitCounterRid     = h.wDebitServiceCounter, -- 扣數服務櫃台
                wReqAgentCodeIn      = tmp.wAgentCodeIn, -- 使用戶口
                wDebitAgentCodeIn    = tmp.wAgentCodeIn, -- 扣數戶口
                wReqCustomerRid      = ISNULL(@sReqCustomerRid, 0),     -- 使用戶口授權人Owner
                wDebitCustomerRid    = ISNULL(@sDebitCustomerRid, 0),   -- 扣數戶口授權人Owner
                wReqDepartment       = 'ROOM',  -- 要求部門
                wReqUserRid          = 0,       -- 要求人
                wAsstBooker          = ISNULL(@sAsstBooker, ''), -- 代訂人
                wAssBookerTel        = ISNULL(@sAssBookerTel, ''), -- 代訂人電話
                wApprovalAgentCodeIn = ISNULL(@sApprovalAgentCodeIn, ''), -- 戶口/授權人
                wDebitDt             = @sNow, -- 扣數日期
                wExpDt               = @sNow, -- 消費日期
                wCancelDebitDt       = NULL,  -- 取消扣數日期
                wCancelReasonCd      = NULL,  -- 取消原因
                wCancelBy            = NULL,  -- 
                wCancelDt            = NULL,  -- 取消日期時間
                wCrtDt               = @sNow,
                wCrtBy               = tmp.wUpdBy,
                wUpdDt               = @sNow,
                wUpdBy               = tmp.wUpdBy,
                wTravePkgRid         = 0,   -- 旅遊套票
                wEventCodeRid        = 0,   -- 特別事件
                wAsstBookerEmail     = '',  -- 界面填寫，默認為空
                wDeptFollwedCd       = ISNULL(@sDeptFollwedCd, ''),  -- 跟進部門
                wStaffFollwedRid     = ISNULL(@sStaffFollwedRid, 0), -- 跟進同事
                wStaffTelephone      =  ISNULL(@sStaffTelephone , ''), -- 跟進同事電話
                wOwnerAuthTelephone  = ISNULL(@sApprovalAgentTel, ''), -- 授權人電話
                wOtherReason         = '',  -- 其他取消原因
                wDepositAmt          = 0,   -- 按金
                wGiftReasonCd        = '',  -- 公司送客原因（付款方式：公司送房）
                wUseTravelPkg        = 'N', -- 不使用旅遊套票
                wHasDeposit          = 'N', -- 無按金
                wDepositDebitDt      = @sNow,
                wBookingStatus       = 'P',
                wCoordinator         = ISNULL(@sCoordinator, ''),
                wUser                = ISNULL(@sCoordinator, ''),
                wIsUser              = 'Y'
        FROM @vBookingHotel_DataSet tmp
        INNER JOIN CRM.dbo.mHotel h ON h.RowID = tmp.wHotelRid
        
        -- 生成酒店訂單
        INSERT INTO @vBookingHotel
        SELECT  RowID                = 0,
                wBookingRid          = 0,
                wRequestRid          = 0,   -- 酒店查詢
                wUseTravelAgency     = 'N', -- 使用外館酒店
                wTravelAgencyRid     = 0,   -- 供應商
                wRoomInProgress      = 0,   -- 處理中
                wRoomCompleted       = 0,   -- 完成
                wRoomNotArrange      = 0,   -- 未安排
                wRoomCancelled       = 0,   -- 取消
                wRoomUnQualified     = 0,   -- 不達標
                wQuantity            = tmp.wRoomQty,   -- 房間數量
                wRegion              = h.wRegion,   -- 地區
                wIsAgentHotel        = 'N', -- 接受外館酒店 
                wStartDate           = tmp.wCheckInDate, -- 入住日期
                wEndDate             = tmp.wCheckOutDate, -- 退房日期
                wDayOfStay           = DATEDIFF(DAY, tmp.wCheckInDate, tmp.wCheckOutDate), -- 入住天數
                wBedType             = CASE tmp.wBedType WHEN 'KING_BED'          THEN 'S' -- 床類
                                                         WHEN 'TWO_SINGLE_BEDS'   THEN 'T'
                                                         WHEN 'SUITE1'            THEN 'S1'
                                                         WHEN 'SUITE2'            THEN 'S2'
                                                         WHEN 'SUITE3'            THEN 'S3'
                                                         ELSE '' END,
                wPaymentMethod       = tmp.wPaymentMethod, -- 扣數方式
                wReceiptNo           = '', -- 單據單號
                wRemark              = '', -- 備註
                wSeqNo               = 0,
                wCrtDt               = @sNow,
                wCrtBy               = tmp.wUpdBy,
                wUpdDt               = @sNow,
                wUpdBy               = tmp.wUpdBy,
                wBookingStatus       = 'P',
                wCounterRid          = h.wDebitServiceCounter,
                wStatus              = 'A',
                wSource              = 'SunTrip'
        FROM @vBookingHotel_DataSet tmp
        INNER JOIN CRM.dbo.mHotel h ON h.RowID = tmp.wHotelRid;

        SET @pBookingRid        = 0;
        SET @pBookingHotelRid   = 0;
        SET @pRefNo             = '';
        SET @pErrCode           = 0;
        SET @pErrMsg            = '';
        SET @sBeginTranCount    = @@TRANCOUNT;
        
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            DECLARE @vBookingXML        XML,
                    @vBookingHotelXML   XML;

            DECLARE @sBookingRid        BIGINT,
                    @sBookingHotelRid   BIGINT;

            SET @vBookingXML = (SELECT * FROM @vBooking FOR XML RAW('SetBookingResult'), ROOT('DataSet'));
            SET @vBookingHotelXML = (SELECT * FROM @vBookingHotel FOR XML RAW('Record'), ROOT('DataSet'));
            
            EXEC CRM.spa.ActionBookingHotel @pXMLBooking        = @vBookingXML,
                                            @pXMLBookingHotel   = @vBookingHotelXML,
                                            @pActionType        = @pActionType,
                                            @pMainCompNo        = @pMainCompNo,
                                            @pNonceToken        = NULL,
                                            @pBookingRid        = @sBookingRid OUTPUT,
                                            @pHotelBookingRid   = @sBookingHotelRid OUTPUT,
                                            @pErrCode           = @sErrCode OUTPUT,
                                            @pErrMsg            = @sErrMsg OUTPUT;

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

            --------------------------------------------------------------------------------------------------
            SELECT  @pBookingRid        = @sBookingRid,
                    @pBookingHotelRid   = @sBookingHotelRid,
                    @pRefNo             = wRefNo
            FROM CRM.dbo.eBooking WITH(NOLOCK) 
            WHERE RowID = @sBookingRid;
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
