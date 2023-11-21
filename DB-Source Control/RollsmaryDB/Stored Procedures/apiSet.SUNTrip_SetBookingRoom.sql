SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNTrip_SetBookingRoom]
    @pXML           XML,
    @pActionType    CHAR(1),
    @pMainCompNo    INT,
    @pTestMode      INT,
    @pBookingRid    BIGINT OUTPUT,
    @pRefNo         VARCHAR(30) OUTPUT,
    @pGetKeyPwd     VARCHAR(10) OUTPUT,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount    INT = 0 ,
                @sErrCode           INT,
                @sErrMsg            NVARCHAR(200),
                @sNow               DATETIME2(7) = dbo.fnUTC8Now(),
                @sToday             DATE = CONVERT(DATE, dbo.fnUTC8Now());

        DECLARE @vBookingRoom_DataSet TABLE (
            wHotelBookingRID    BIGINT,         -- CRM.dbo.eBooking.RowID & wBookingType = "HOTEL"
            wBookingHotelRID    BIGINT,         -- CRM.dbo.eBookingHotel.RowID
            wHotelRID           BIGINT,         -- CRM.dbo.mHotel.RowID  
            wRoomRID            BIGINT,         -- CRM.dbo.mHotelRoom.RowID
            wCheckInDate        DATE,           -- 入住日期
            wCheckOutDate       DATE,           -- 退房日期
            wCurrCode           VARCHAR(30),    -- 貨幣
            wTotalAmount        NUMERIC(18, 4),
            wNeedBreakfast      CHAR(1),        -- 早餐
            wBreakfastAmt       NUMERIC(8, 4),      
            wNeedExtraBed       CHAR(1),        -- 加床
            wExtrBedAmt         NUMERIC(18, 4),
            wBedType            VARCHAR(30),    -- 床類
            wAllowSmoking       CHAR(1),        -- 吸煙
            wAllowRoomExp       CHAR(1),        -- 開通房間消費
            wGetKeyMethod       VARCHAR(10),    -- 取匙方式
            wPaymentMethod      VARCHAR(30),    -- 付款方式
            wUpdBy              BIGINT          -- 經手人      
        );

        INSERT INTO @vBookingRoom_DataSet (
            wHotelBookingRID,
            wBookingHotelRID,
            wHotelRID,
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
            wGetKeyMethod,
            wPaymentMethod,
            wUpdBy
        )
        SELECT  wHotelBookingRID    = T.tmp.value('@wHotelBookingRID',      'BIGINT'),
                wBookingHotelRID    = T.tmp.value('@wBookingHotelRID',      'BIGINT'),
                wHotelRID           = T.tmp.value('@wHotelRID',             'BIGINT'),
                wRoomRID            = T.tmp.value('@wRoomRID',              'BIGINT'),
                wCheckInDate        = NULLIF(T.tmp.value('@wCheckInDate',   'VARCHAR(10)'), ''),
                wCheckOutDate       = NULLIF(T.tmp.value('@wCheckOutDate',  'VARCHAR(10)'), ''),
                wCurrCode           = T.tmp.value('@wCurrCode',             'VARCHAR(30)'),
                wTotalAmount        = T.tmp.value('@wTotalAmount',          'NUMERIC(18, 4)'),
                wNeedBreakfast      = T.tmp.value('@wNeedBreakfast',        'CHAR(1)'),
                wBreakfastAmt       = T.tmp.value('@wBreakfastAmt',         'NUMERIC(18, 4)'),
                wNeedExtraBed       = T.tmp.value('@wNeedExtraBed',         'CHAR(1)'),
                wExtrBedAmt         = T.tmp.value('@wExtrBedAmt',           'NUMERIC(18, 4)'),
                wBedType            = T.tmp.value('@wBedType',              'VARCHAR(30)'),
                wAllowSmoking       = T.tmp.value('@wAllowSmoking',         'CHAR(1)'),
                wAllowRoomExp       = T.tmp.value('@wAllowRoomExp',         'CHAR(1)'),
                wGetKeyMethod       = T.tmp.value('@wGetKeyMethod',         'VARCHAR(30)'),
                wPaymentMethod      = T.tmp.value('@wPaymentMethod',        'VARCHAR(30)'),
                wUpdBy              = T.tmp.value('@wUpdBy',                'BIGINT')
        FROM @pXML.nodes('Record') T(tmp);
        
        -- Checking
        ------------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingRoom_DataSet tmp INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = tmp.wHotelRID WHERE h.wStatus = 'A' AND h.wIsBase = 1 AND h.wIsSunTrip = 'Y')
            SET @sErrMsg = N'Hotel is invalid';
        
        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingRoom_DataSet tmp INNER JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = tmp.wRoomRID WHERE hr.wStatus = 'A' AND hr.wIsSunTrip = 'Y')
            SET @sErrMsg = N'Hotel Room is invalid';

        IF @sErrMsg IS NULL AND NOT EXISTS (SELECT 1 FROM @vBookingRoom_DataSet tmp INNER JOIN CRM.dbo.mLookUp lu WITH(NOLOCK) ON tmp.wPaymentMethod = lu.wCode WHERE lu.wType = 'PAYMENT_TYPE_HOTEL' AND lu.wLangCd = 'zh-tw' AND lu.wStatus = 'A')
            SET @sErrMsg = N'Paymentmethod is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vBookingRoom_DataSet tmp WHERE tmp.wCheckInDate IS NULL OR tmp.wCheckOutDate IS NULL OR tmp.wCheckInDate >= tmp.wCheckOutDate)
            SET @sErrMsg = N'CheckInDate or CheckOutDate is invalid';

        IF @sErrMsg IS NULL AND EXISTS (SELECT 1 FROM @vBookingRoom_DataSet WHERE wCheckInDate < @sToday)
            SET @sErrMsg = N'入住日期不能小於今天';
        ------------------------------------------------------------------------------------------
        
        IF @sErrMsg IS NOT NULL
        BEGIN
            SET @pErrCode = 50001;
            SET @pErrMsg = @sErrMsg;
            RETURN;
        END

        -- 房間配額
        ------------------------------------------------------------------------------------------
        IF @sErrMsg IS NULL
        BEGIN
            DECLARE @pHotelRid      BIGINT,
                    @pRoomRid       BIGINT,
                    @pCheckInDate   DATE,
                    @pCheckOutDate  DATE;

            SELECT  @pHotelRid       = wHotelRID,
                    @pRoomRid        = wRoomRID,
                    @pCheckInDate    = wCheckInDate,
                    @pCheckOutDate   = wCheckOutDate
            FROM @vBookingRoom_DataSet;
            
            DECLARE @vAllotmentHotelDaily TABLE(
                RowNum               INT            NOT NULL,
                wHotelRid            BIGINT         NOT NULL,
                wHotelRoomRid        BIGINT         NOT NULL,
                wAllotmentGroupRid   BIGINT         NOT NULL,
                wRoomCName           NVARCHAR(200)  NOT NULL,
                wRoomEName           VARCHAR(100)   NOT NULL,
                wDate                DATE           NOT NULL,
                wCurrCode            VARCHAR(30)    NOT NULL,
                wRoomLeft            INT            NOT NULL,
                wRoomPrice           NUMERIC(18,4)  NOT NULL,
                wRoomCost            NUMERIC(18,4)  NOT NULL,
                wBreakfastPrice      NUMERIC(18,4)  NOT NULL,
                wExtraBedPrice       NUMERIC(18,4)  NOT NULL,
                wCanExtBedType       CHAR(1)        NOT NULL,
                wBreakfastType       VARCHAR(50)    NOT NULL,
                wCheckInDate         DATE           NOT NULL,
                wCheckOutDate        DATE           NOT NULL
            );

            INSERT INTO @vAllotmentHotelDaily 
            EXEC [apiGet].[SUNTrip_GetAvailableRoomsAndPrice]   @pHotelRid     = @pHotelRid,
                                                                @pRoomRid      = @pRoomRid,
                                                                @pRoomCount    = 1,
                                                                @pAdultCount   = 1,
                                                                @pCheckInDate  = @pCheckInDate,
                                                                @pCheckOutDate = @pCheckOutDate,
                                                                @pErrCode      = @sErrCode OUTPUT,
                                                                @pErrMsg       = @sErrMsg OUTPUT;
                                                                
            IF NULLIF(@sErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM @vAllotmentHotelDaily)
                SET @sErrMsg = N'房額不足';

            -- 只留第一組房額
            DELETE FROM @vAllotmentHotelDaily WHERE RowNum > 1;
        END
        ------------------------------------------------------------------------------------------

        IF NULLIF(@sErrMsg, '') IS NOT NULL
        BEGIN
            SET @pErrCode = ISNULL(IIF(@sErrCode <= 0, NULL, @sErrCode), 70001);
            SET @pErrMsg = @sErrMsg;
            RETURN;
        END
        ------------------------------------------------------------------------------------------

        -- 取匙密碼
        DECLARE @vGetKeyPasscode VARCHAR(30);
        EXEC CRM.spq.GetRoomKeyPasscode @vGetKeyPasscode OUTPUT;
        ------------------------------------------------------------------------------------------
        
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

        DECLARE @vBookingRoom TABLE (
            RowID                  BIGINT           NOT NULL,
            wHotelBookingRid       BIGINT           NOT NULL,
            wRequestRid            BIGINT           NOT NULL,
            wHotelRid              BIGINT           NOT NULL,
            wHotelRoomRid          BIGINT           NOT NULL,
            wCounterRid            BIGINT           NOT NULL,
            wTravelAgencyRid       BIGINT           NOT NULL,
            wOrderNo               NVARCHAR(60)     NOT NULL,
            wBedType               VARCHAR(30)      NOT NULL,
            wStartDate             DATE             NOT NULL,
            wEndtDate              DATE             NOT NULL,
            wDayOfStay             INT              NOT NULL,
            wPaymentMethod         VARCHAR(30)      NOT NULL,
            wReceiptNo             NVARCHAR(50)     NOT NULL,
            wVoucherNo             VARCHAR(40)      NOT NULL,
            wConfirmationNo        NVARCHAR(40)     NOT NULL,
            wCashReceiptNo         NVARCHAR(40)     NOT NULL,
            wCashTransferReceiptNo VARCHAR(40)      NOT NULL,
            wGetKeyMethod          VARCHAR(30)      NOT NULL,
            wCurrCode              CHAR(3)          NOT NULL,
            wUseMemberCard         CHAR(1)          NOT NULL,
            wIncludeBreakfast      CHAR(1)          NOT NULL,
            wUseExtraAllotment     CHAR(1)          NOT NULL,
            wUseUpAllotment        CHAR(1)          NOT NULL,
            wTotalAmount           NUMERIC(18, 4)   NOT NULL,
            wAdditionalFee         NUMERIC(18, 4)   NOT NULL,
            wActualTotalAmount     NUMERIC(18, 4)   NOT NULL,
            wTotalCost             NUMERIC(18, 4)   NOT NULL,
            wRoomNo                NVARCHAR(20)     NOT NULL,
            wGetKeyPasscode        VARCHAR(10)      NOT NULL,
            wHasStaffGetKey        CHAR(1)          NOT NULL,
            wHasClientGetKey       CHAR(1)          NOT NULL,
            wReGetKeyDate          DATE             NULL,
            wSmsCount              INT              NOT NULL,
            wIsConsigned           CHAR(1)          NOT NULL,
            wSameFloor             CHAR(1)          NOT NULL,
            wRoomExpenseState      VARCHAR(30)      NOT NULL,
            wCallCustomer          CHAR(1)          NOT NULL,
            wQuickCollectKey       CHAR(1)          NOT NULL,
            wIsCleaning            CHAR(1)          NOT NULL,
            wWarmReminderSMS       CHAR(1)          NOT NULL,
            wNoteRemark            CHAR(1)          NOT NULL,
            wIsConnectedRoom       CHAR(1)          NOT NULL,
            wRemark                NVARCHAR(500)    NOT NULL,
            wCrtDt                 DATETIME2(7)     NOT NULL,
            wCrtBy                 BIGINT           NOT NULL,
            wUpdDt                 DATETIME2(7)     NOT NULL,
            wUpdBy                 BIGINT           NOT NULL,
            wAllotmentGroupRid     BIGINT           NOT NULL,
            wRoomSMSSent           CHAR(1)          NOT NULL,
            wDisplayAgencyHotel    CHAR(1)          NOT NULL,
            wUseAgencyAllotment    CHAR(1)          NOT NULL,
            wStatus                CHAR(1)          NOT NULL,
            wSeqNo                 INT              NOT NULL,
            wBookingStatus         VARCHAR(5)       NOT NULL,
            wUnqualifiedRid        BIGINT           NOT NULL,
            wBookingRid            BIGINT           NOT NULL,
            wCheckoutRemarks       NVARCHAR(500)    NULL,
            wIsSmoke               CHAR(1)          NOT NULL,
            wIsExtraBed            CHAR(1)          NOT NULL
        );
        
        INSERT INTO @vBooking
        SELECT  RowID                = 0,
                wBookingType         = 'ROOM',
                wRefNo               = eb.wRefNo,
                [GUID]               = NEWID(),
                wReqCounterRid       = eb.wReqCounterRid,
                wDebitCounterRid     = eb.wDebitCounterRid,
                wReqAgentCodeIn      = eb.wReqAgentCodeIn,
                wDebitAgentCodeIn    = eb.wDebitAgentCodeIn,
                wReqCustomerRid      = eb.wReqCustomerRid,
                wDebitCustomerRid    = eb.wDebitCustomerRid,
                wReqDepartment       = eb.wReqDepartment,
                wReqUserRid          = eb.wReqUserRid,
                wAsstBooker          = eb.wAsstBooker,
                wAssBookerTel        = eb.wAssBookerTel,
                wApprovalAgentCodeIn = eb.wApprovalAgentCodeIn,
                wDebitDt             = eb.wDebitDt,
                wExpDt               = eb.wExpDt,
                wCancelDebitDt       = eb.wCancelDebitDt,
                wCancelReasonCd      = eb.wCancelReasonCd,
                wCancelBy            = eb.wCancelBy,
                wCancelDt            = eb.wCancelDt,
                wCrtDt               = @sNow,
                wCrtBy               = tmp.wUpdBy,
                wUpdDt               = @sNow,
                wUpdBy               = tmp.wUpdBy,
                wTravePkgRid         = eb.wTravePkgRid,
                wEventCodeRid        = eb.wEventCodeRid,
                wAsstBookerEmail     = eb.wAsstBookerEmail,
                wDeptFollwedCd       = eb.wDeptFollwedCd,
                wStaffFollwedRid     = eb.wStaffFollwedRid,
                wStaffTelephone      = eb.wStaffTelephone,
                wOwnerAuthTelephone  = eb.wOwnerAuthTelephone,
                wOtherReason         = eb.wOtherReason,
                wDepositAmt          = eb.wDepositAmt,
                wGiftReasonCd        = eb.wGiftReasonCd,
                wUseTravelPkg        = eb.wUseTravelPkg,
                wHasDeposit          = eb.wHasDeposit,
                wDepositDebitDt      = eb.wDepositDebitDt,
                wBookingStatus       = 'P',
                wCoordinator         = eb.wCoordinator,
                wUser                = eb.wUser,
                wIsUser              = eb.wIsUser
        FROM @vBookingRoom_DataSet tmp
        INNER JOIN CRM.dbo.eBooking eb WITH(NOLOCK) ON eb.RowID = tmp.wHotelBookingRID;
        
        ;WITH tAllotmentHotelSummary AS (
            SELECT wAllotmentGroupRid,
                    wRoomAmt = SUM(wRoomPrice),
                    wRoomCost = SUM(wRoomCost),
                    wBreakfastAmt = SUM(wBreakfastPrice),
                    wExtraBedAmt = SUM(wExtraBedPrice) 
            FROM @vAllotmentHotelDaily 
            GROUP BY wAllotmentGroupRid
        )
                
        -- 生成房間訂單，根據RoomCount生成對應訂單數量
        INSERT INTO @vBookingRoom
        SELECT  RowID                  = 0,
                wHotelBookingRid       = tmp.wBookingHotelRID, -- 酒店訂單 CRM.dbo.eBookingHotel.RowID
                wRequestRid            = 0, -- 酒店查詢 CRM.dbo.eHotelRequest.RowID
                wHotelRid              = tmp.wHotelRID, -- 酒店 
                wHotelRoomRid          = tmp.wRoomRID, -- 房間
                wCounterRid            = h.wDebitServiceCounter, -- 訂單創建服務櫃台
                wTravelAgencyRid       = 0,     -- 外館房供應商
                wOrderNo               = '',    -- 單號 
                wBedType               = CASE tmp.wBedType WHEN 'KING_BED'          THEN 'S' -- 床類
                                                           WHEN 'TWO_SINGLE_BEDS'   THEN 'T'
                                                           WHEN 'SUITE1'            THEN 'S1'
                                                           WHEN 'SUITE2'            THEN 'S2'
                                                           WHEN 'SUITE3'            THEN 'S3'
                                                           ELSE '' END,
                wStartDate             = tmp.wCheckInDate,  -- 入住日期
                wEndtDate              = tmp.wCheckOutDate, -- 退房日期
                wDayOfStay             = DATEDIFF(DAY, tmp.wCheckInDate, tmp.wCheckOutDate), -- 入住天數
                wPaymentMethod         = tmp.wPaymentMethod, -- 付款方式
                wReceiptNo             = '',    -- 單據單號
                wVoucherNo             = '',    -- 消費券
                wConfirmationNo        = '',
                wCashReceiptNo         = '',    -- 現金單號
                wCashTransferReceiptNo = '',
                wGetKeyMethod          = IIF(tmp.wGetKeyMethod = 'FO', '2', '1'),
                wCurrCode              = COALESCE(NULLIF(tmp.wCurrCode, ''), NULLIF(sc.wCurrCode, ''), 'HKD'),
                wUseMemberCard         = 'N', -- 黑卡
                wIncludeBreakfast      = IIF(tmp.wNeedBreakfast = 'Y', 'Y', 'N'), -- 含早餐
                wUseExtraAllotment     = 'N', -- 使用額外房
                wUseUpAllotment        = 'N', -- 用盡房額
                wTotalAmount           = ah.wRoomAmt + IIF(tmp.wNeedBreakfast = 'Y', ah.wBreakfastAmt, 0) + IIF (tmp.wNeedExtraBed = 'Y', ah.wExtraBedAmt, 0),
                wAdditionalFee         = 0, -- 其他消費
                wActualTotalAmount     = IIF(tmp.wPaymentMethod IN ('DA', 'GC', 'ST-CASH', 'ST-AP', 'ST-BT', 'ST-CC', 'ST-WC', 'PR'), ah.wRoomAmt + IIF(tmp.wNeedBreakfast = 'Y', ah.wBreakfastAmt, 0) + IIF (tmp.wNeedExtraBed = 'Y', ah.wExtraBedAmt, 0), 0),
                wTotalCost             = ah.wRoomCost + IIF(tmp.wNeedBreakfast = 'Y', ah.wBreakfastAmt, 0) + IIF (tmp.wNeedExtraBed = 'Y', ah.wExtraBedAmt, 0),
                wRoomNo                = '', -- 房號
                wGetKeyPasscode        = @vGetKeyPasscode, 
                wHasStaffGetKey        = 'N',   -- 服務部取匙
                wHasClientGetKey       = 'N',   -- 客人取匙
                wReGetKeyDate          = NULL,  -- 取匙日期
                wSmsCount              = 0,     -- SMS
                wIsConsigned           = 'N',   
                wSameFloor             = 'N',   -- 同層
                wRoomExpenseState      = IIF(tmp.wAllowRoomExp = 'Y', 'AP', 'AL'), -- 房間消費
                wCallCustomer          = 'N', -- 有匙電客
                wQuickCollectKey       = 'N', -- 快匙
                wIsCleaning            = 'N', -- 清潔中
                wWarmReminderSMS       = 'N', -- 已發送溫馨提示SMS
                wNoteRemark            = 'N', -- 注意備註
                wIsConnectedRoom       = 'N', -- 相連房
                wRemark                = N'', -- 備註
                wCrtDt                 = @sNow,
                wCrtBy                 = tmp.wUpdBy,
                wUpdDt                 = @sNow,
                wUpdBy                 = tmp.wUpdBy,
                wAllotmentGroupRid     = ah.wAllotmentGroupRid, -- 房間配額
                wRoomSMSSent           = 'N', -- 已發送房務SMS
                wDisplayAgencyHotel    = 'N', -- 顯示外館酒店
                wUseAgencyAllotment    = 'N', -- 使用外館酒店
                wStatus                = 'A',
                wSeqNo                 = 0, --spv.number,
                wBookingStatus         = 'P',
                wUnqualifiedRid        = 0, -- 不達標
                wBookingRid            = 0,
                wCheckoutRemarks       = '', -- 退房備註
                wIsSmoke               = IIF(tmp.wAllowSmoking = 'Y', 'Y', 'N'), -- 吸煙
                wIsExtraBed            = IIF(tmp.wNeedExtraBed = 'Y', 'Y', 'N')  -- 加床
        FROM @vBookingRoom_DataSet tmp
        INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = tmp.wHotelRid
        INNER JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = tmp.wRoomRid
        INNER JOIN CRM.dbo.mServiceCounter sc WITH(NOLOCK) ON sc.RowID = h.wDebitServiceCounter
        CROSS JOIN tAllotmentHotelSummary ah;

        DECLARE @vBookingXML        XML,
                @vBookingRoomXML    XML,
                @vHotelCheckInXML   XML;

        DECLARE @vBookingRID        BIGINT,
                @vBookingRoomRID    BIGINT,
                @vBookingRoomSeqNo  INT;
                
        SET @vBookingXML = (SELECT * FROM @vBooking FOR XML RAW('SetBookingResult'), ROOT('DataSet'));
        SET @vBookingRoomXML = (SELECT * FROM @vBookingRoom FOR XML RAW('Record'), ROOT('DataSet'));
        SET @vHotelCheckInXML = (
            SELECT  RowID               = 0,
                    wRoomBookingRid     = 0,
                    wHotelRid           = ah.wHotelRid,
                    wRoomRid            = ah.wHotelRoomRid,
                    wAllotmentGroupRid  = ah.wAllotmentGroupRid,
                    wRoomNo             = br.wRoomNo,
                    wBookingDate        = ah.wDate,
                    wCurrCode           = br.wCurrCode,
                    wPrice              = ah.wRoomPrice,
                    wCost               = ah.wRoomCost,
                    wIncludeBreakfast   = br.wIncludeBreakfast,
                    wExtraRoom          = 'N',
                    wDismiss            = 'N',
                    wExtent             = 'N',
                    wAgencyRoom         = 'N',
                    wStatus             = 'A',
                    wCrtDt              = @sNow,
                    wCrtBy              = br.wUpdBy,
                    wUpdDt              = @sNow,
                    wUpdBy              = br.wUpdBy,
                    wHotelChangeRid     = 0,
                    wBreakfastPrice     = IIF(br.wIncludeBreakfast = 'Y', ah.wBreakfastPrice, 0),
                    wExtraBedPrice      = IIF(br.wIsExtraBed = 'Y', ah.wExtraBedPrice, 0),
                    wExtraBed           = br.wIsExtraBed
            FROM @vBookingRoom br
            CROSS JOIN @vAllotmentHotelDaily ah
            FOR XML RAW('GetHotelDailyCheckInRecordByRoombookingIdResult') , ROOT('DataSet')
        );

        SET @pErrCode    = 0;
        SET @pErrMsg     = '';
        SET @sBeginTranCount = @@TRANCOUNT;
       
        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END

            -- 生成訂單
            EXEC CRM.spa.ActionRoomBookingDetails @pXMLBooking              = @vBookingXML,
                                                  @pXMLRoomBookingDetail    = @vBookingRoomXML,
                                                  @pXMLPassengerDetail      = NULL,
                                                  @pXMLPassengerTravelDoc   = NULL,
                                                  @pXMLHotelCheckIn         = @vHotelCheckInXML,
                                                  @pActionType              = 'I',
                                                  @pMainCompNo              = @pMainCompNo,
                                                  @pNonceToken              = NULL,
                                                  @pRoomBookingDetailRid    = @vBookingRoomRID,
                                                  @pBookingRid              = @vBookingRID OUTPUT,
                                                  @pBookingRoomRid          = @vBookingRoomRID OUTPUT,
                                                  @pSeqNo                   = @vBookingRoomSeqNo OUTPUT,
                                                  @pErrCode                 = @sErrCode OUTPUT,
                                                  @pErrMsg                  = @sErrMsg OUTPUT;

            -- 完成訂單
            IF NULLIF(@sErrMsg, '') IS NULL
            BEGIN
                SET @vBookingXML = (SELECT *, wOldBookingStatus=wBookingStatus FROM CRM.dbo.eBooking WITH(NOLOCK) WHERE RowID = @vBookingRID FOR XML RAW('SetBookingResult'), ROOT('DataSet'));
                SET @vBookingRoomXML = (SELECT *, wOldBookingStatus=wBookingStatus FROM CRM.dbo.eBookingRoom  WITH(NOLOCK) WHERE RowID = @vBookingRoomRID FOR XML RAW('Record'), ROOT('DataSet'));
                SET @vHotelCheckInXML = (SELECT * FROM CRM.dbo.eHotelCheckIn  WITH(NOLOCK) WHERE wRoomBookingRid = @vBookingRoomRID FOR XML RAW('GetHotelDailyCheckInRecordByRoombookingIdResult') , ROOT('DataSet'));
                            
                SET @vBookingXML.modify('replace value of(/DataSet[1]/SetBookingResult[1]/@wBookingStatus) with ("C")');
                SET @vBookingRoomXML.modify('replace value of(/DataSet[1]/Record[1]/@wBookingStatus) with ("C")');

                EXEC CRM.spa.ActionRoomBookingDetails @pXMLBooking              = @vBookingXML,
                                                      @pXMLRoomBookingDetail    = @vBookingRoomXML,
                                                      @pXMLPassengerDetail      = NULL,
                                                      @pXMLPassengerTravelDoc   = NULL,
                                                      @pXMLHotelCheckIn         = @vHotelCheckInXML,
                                                      @pActionType              = 'U',
                                                      @pMainCompNo              = @pMainCompNo,
                                                      @pNonceToken              = NULL,
                                                      @pRoomBookingDetailRid    = @vBookingRoomRID,
                                                      @pBookingRid              = @vBookingRID OUTPUT,
                                                      @pBookingRoomRid          = @vBookingRoomRID OUTPUT,
                                                      @pSeqNo                   = @vBookingRoomSeqNo OUTPUT,
                                                      @pErrCode                 = @sErrCode OUTPUT,
                                                      @pErrMsg                  = @sErrMsg OUTPUT;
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

            SELECT  @pBookingRid    = @vBookingRID,
                    @pRefNo         = wRefNo,
                    @pGetKeyPwd     = @vGetKeyPasscode
            FROM CRM.dbo.eBooking WITH(NOLOCK) 
            WHERE RowID = @vBookingRID;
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
