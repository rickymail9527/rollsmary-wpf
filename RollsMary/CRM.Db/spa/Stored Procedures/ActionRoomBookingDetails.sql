CREATE PROCEDURE [spa].[ActionRoomBookingDetails]
    @pXMLBooking XML = NULL ,
    @pXMLRoomBookingDetail XML = NULL ,
    @pXMLAdditionalExpense XML = NULL ,
    @pXMLPassengerDetail XML = NULL ,
    @pXMLPassengerTravelDoc XML = NULL ,
    @pXMLHotelCheckIn XML = NULL ,
    @pActionType CHAR(1) ,
    @pMainCompNo INT ,
    @pNonceToken VARCHAR(64) ,
    @pRoomBookingDetailRid BIGINT = 0 ,
    @pRoomBookingId BIGINT = 0 OUTPUT ,
    @pBookingRid BIGINT = 0 OUTPUT ,
    @pSeqNo INT OUTPUT ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    --SELECT COUNT(*) AS wRecordCount  FROM eBookingRoom

    DECLARE	@sBeginTranCount INT = 0 ,
        @sUseAgencyAlloment CHAR(1),
        @sUseExtraAllotment CHAR(1),
        @sOldBookingStatus VARCHAR(5),
        @sNewBookingStatus VARCHAR(5), 
        @sHasAlloment INT = 0, --- 大於 0 就代表有 alloment
        @sXMLHotelCheckIn XML;
         
    SET @sBeginTranCount = @@trancount;
    SELECT	@pErrCode = 0 ,
            @pErrMsg = '';

    BEGIN TRY
            -- Try to make the transaction scope as small as possible to reduce locking

        DECLARE	@tbl TABLE
            (
              RowID BIGINT NULL ,
              wHotelBookingRid BIGINT NULL ,
              wRequestRid BIGINT NULL ,
              wHotelRid BIGINT NULL ,
              wHotelRoomRid BIGINT NULL ,
              wCounterRid BIGINT NULL ,
              wTravelAgencyRid BIGINT NULL ,
              wOrderNo NVARCHAR(60) NULL ,
              wBedType VARCHAR(30) NULL ,
              wStartDate DATE NULL ,
              wEndtDate DATE NULL ,
              wDayOfStay INT NULL ,
              wPaymentMethod VARCHAR(30) NULL ,
              wReceiptNo NVARCHAR(50) NULL ,
              wVoucherNo VARCHAR(40) NULL ,
              wConfirmationNo NVARCHAR(40) NULL ,
              wCashReceiptNo NVARCHAR(40) NULL ,
              wCashTransferReceiptNo VARCHAR(40) NULL ,
              wGetKeyMethod VARCHAR(30) NULL ,
              wCurrCode CHAR(3) NULL ,
              wUseMemberCard CHAR(1) NULL
                                     DEFAULT ( 'N' ) ,
              wIncludeBreakfast CHAR(1) NULL
                                        DEFAULT ( 'N' ) ,
              wUseExtraAllotment CHAR(1) NULL
                                         DEFAULT ( 'N' ) ,
              wUseUpAllotment CHAR(1) NULL
                                      DEFAULT ( 'N' ) ,
              wTotalAmount DECIMAL(18, 4) NULL
                                          DEFAULT ( (0) ) ,
              wAdditionalFee DECIMAL(18, 4) NULL
                                            DEFAULT ( (0) ) ,
              wActualTotalAmount DECIMAL(18, 4) NULL ,
              wTotalCost DECIMAL(18, 4) NULL ,
              wRoomNo NVARCHAR(20) NULL
                                   DEFAULT ( '' ) ,
              wGetKeyPasscode VARCHAR(10) NULL
                                          DEFAULT ( '' ) ,
              wHasStaffGetKey CHAR(1) NULL
                                      DEFAULT ( 'N' ) ,
              wHasClientGetKey CHAR(1) NULL
                                       DEFAULT ( 'N' ) ,
              wReGetKeyDate DATE NULL ,
              wSmsCount INT NULL ,
              wIsConsigned CHAR(1) NULL
                                   DEFAULT ( 'N' ) ,
              wSameFloor CHAR(1) NULL
                                 DEFAULT ( 'N' ) ,
              wRoomExpenseState VARCHAR(30) NULL ,
              wCallCustomer CHAR(1) NULL
                                    DEFAULT ( 'N' ) ,
              wQuickCollectKey CHAR(1) NULL
                                       DEFAULT ( 'N' ) ,
              wIsCleaning CHAR(1) NULL
                                  DEFAULT ( 'N' ) ,
              wWarmReminderSMS CHAR(1) NULL
                                       DEFAULT ( 'N' ) ,
              wNoteRemark CHAR(1) NULL
                                  DEFAULT ( 'N' ) ,
              wIsConnectedRoom CHAR(1) NULL
                                       DEFAULT ( 'N' ) ,
              wRemark NVARCHAR(500) NULL
                                    DEFAULT ( '' ) ,
              wCrtDt DATETIME2 NULL ,
              wCrtBy BIGINT NULL ,
              wUpdDt DATETIME2 NULL ,
              wUpdBy BIGINT NULL ,
              wAllotmentGroupRid BIGINT NULL ,
              wRoomSMSSent CHAR(1) NULL
                                   DEFAULT ( 'N' ) ,
              wDisplayAgencyHotel CHAR(1) NULL
                                          DEFAULT ( 'N' ) ,
              wUseAgencyAllotment CHAR(1) NULL
                                          DEFAULT ( 'N' ) ,
              wCancelDebitDt DATETIME2 NULL ,
              wCancelReasonCd VARCHAR(30) NULL ,
              wCancelBy BIGINT NULL ,
              wCancelDt DATETIME2 NULL ,
              wStatus CHAR(1) NULL
                              DEFAULT ( 'A' ) ,
              wSeqNo INT NULL
                         DEFAULT ( (1) ) ,
              wReqCounterRid BIGINT NULL
                                    DEFAULT ( ( -1) ) ,
              wAsstBooker NVARCHAR(50) NULL
                                       DEFAULT ( '' ) ,
              wAssBookerTel VARCHAR(100) NULL
                                         DEFAULT ( '' ) ,
              wReqDepartment VARCHAR(30) NULL
                                         DEFAULT ( '' ) ,
              wReqUserRid BIGINT NULL
                                 DEFAULT ( ( -1) ) ,
              wApprovalAgentCodeIn VARCHAR(14) NULL
                                               DEFAULT ( '' ) ,
              wBookingStatus VARCHAR(5) NULL
                                        DEFAULT ( 'P' ) ,
              wOtherReason NVARCHAR(200) NULL
                                         DEFAULT ( '' ) ,
              wUseTravelPkg CHAR(1)NULL
                                         DEFAULT ( 'N' ) ,
              wTravelPkgRid BIGINT NULL
                                   DEFAULT ( ( -1) ) ,
              wEventCodeRid BIGINT NULL
                                   DEFAULT ( ( -1) ) ,
              wAsstBookerEmail NVARCHAR(50) NULL
                                            DEFAULT ( '' ) ,
              wDeptFollwedCd VARCHAR(30) NULL
                                         DEFAULT ( '' ) ,
              wStaffFollwedRid BIGINT NULL
                                      DEFAULT ( ( -1) ) ,
              wStaffTelephone VARCHAR(100) NULL
                                           DEFAULT ( '' ) ,
              wOwnerAuthTelephone VARCHAR(100) NULL
                                               DEFAULT ( '' ) ,
              wDebitCounterRid BIGINT NULL
                                      DEFAULT ( ( -1) ) ,
              wUnqualifiedRid BIGINT NULL
                                     DEFAULT ( (0) ) ,
              wBookingRid BIGINT NULL
                                 DEFAULT ( (0) ) ,
              wCheckoutRemarks NVARCHAR(500) NULL
            );
    
        INSERT	INTO @tbl
                ( RowID ,
                  wHotelBookingRid ,
                  wRequestRid ,
                  wHotelRid ,
                  wHotelRoomRid ,
                  wCounterRid ,
                  wTravelAgencyRid ,
                  wOrderNo ,
                  wBedType ,
                  wStartDate ,
                  wEndtDate ,
                  wDayOfStay ,
                  wPaymentMethod ,
                  wReceiptNo ,
                  wVoucherNo ,
                  wConfirmationNo ,
                  wCashReceiptNo ,
                  wCashTransferReceiptNo ,
                  wGetKeyMethod ,
                  wCurrCode ,
                  wUseMemberCard ,
                  wIncludeBreakfast ,
                  wUseExtraAllotment ,
                  wUseUpAllotment ,
                  wTotalAmount ,
                  wAdditionalFee ,
                  wActualTotalAmount ,
                  wTotalCost ,
                  wRoomNo ,
                  wGetKeyPasscode ,
                  wHasStaffGetKey ,
                  wHasClientGetKey ,
                  wReGetKeyDate ,
                  wSmsCount ,
                  wIsConsigned ,
                  wSameFloor ,
                  wRoomExpenseState ,
                  wCallCustomer ,
                  wQuickCollectKey ,
                  wIsCleaning ,
                  wWarmReminderSMS ,
                  wNoteRemark ,
                  wIsConnectedRoom ,
                  wRemark ,
                  wCrtDt ,
                  wCrtBy ,
                  wUpdDt ,
                  wUpdBy ,
                  wAllotmentGroupRid ,
                  wRoomSMSSent ,
                  wDisplayAgencyHotel ,
                  wUseAgencyAllotment ,
                  wCancelDebitDt ,
                  wCancelReasonCd ,
                  wCancelBy ,
                  wCancelDt ,
                  wStatus ,
                  wSeqNo ,
                  wReqCounterRid ,
                  wAsstBooker ,
                  wAssBookerTel ,
                  wReqDepartment ,
                  wReqUserRid ,
                  wApprovalAgentCodeIn ,
                  wBookingStatus ,
                  wOtherReason ,
                  wUseTravelPkg,
                  wTravelPkgRid ,
                  wEventCodeRid ,
                  wAsstBookerEmail ,
                  wDeptFollwedCd ,
                  wStaffFollwedRid ,
                  wStaffTelephone ,
                  wOwnerAuthTelephone ,
                  wDebitCounterRid ,
                  wUnqualifiedRid ,
                  wBookingRid ,
                  wCheckoutRemarks
                )
                ( SELECT	b.value('@RowID[1]', 'bigint') AS RowID,
                            b.value('@wHotelBookingRid[1]', 'bigint') AS wHotelBookingRid,
                            b.value('@wRequestRid[1]', 'bigint') AS wRequestRid,
                            b.value('@wHotelRid[1]', 'bigint') AS wHotelRid,
                            b.value('@wHotelRoomRid[1]', 'bigint') AS wHotelRoomRid,
                            b.value('@wCounterRid[1]', 'bigint') AS wCounterRid,
                            b.value('@wTravelAgencyRid[1]', 'bigint') AS wTravelAgencyRid,
                            b.value('@wOrderNo[1]', 'nvarchar(60)') AS wOrderNo,
                            b.value('@wBedType[1]', 'varchar(30)') AS wBedType,
                            b.value('@wStartDate[1]', 'date') AS wStartDate,
                            b.value('@wEndtDate[1]', 'date') AS wEndtDate,
                            b.value('@wDayOfStay[1]', 'int') AS wDayOfStay,
                            b.value('@wPaymentMethod[1]', 'varchar(30)') AS wPaymentMethod,
                            b.value('@wReceiptNo[1]', 'nvarchar(50)') AS wReceiptNo,
                            b.value('@wVoucherNo[1]', 'varchar(40)') AS wVoucherNo,
                            b.value('@wConfirmationNo[1]', 'nvarchar(40)') AS wConfirmationNo,
                            b.value('@wCashReceiptNo[1]', 'nvarchar(40)') AS wCashReceiptNo,
                            b.value('@wCashTransferReceiptNo[1]', 'varchar(40)') AS wCashTransferReceiptNo,
                            b.value('@wGetKeyMethod[1]', 'varchar(30)') AS wGetKeyMethod,
                            b.value('@wCurrCode[1]', 'char(3)') AS wCurrCode,
                            b.value('@wUseMemberCard[1]', 'char(1)') AS wUseMemberCard,
                            b.value('@wIncludeBreakfast[1]', 'char(1)') AS wIncludeBreakfast,
                            b.value('@wUseExtraAllotment[1]', 'char(1)') AS wUseExtraAllotment,
                            b.value('@wUseUpAllotment[1]', 'char(1)') AS wUseUpAllotment,
                            b.value('@wTotalAmount[1]', 'decimal(18,4)') AS wTotalAmount,
                            b.value('@wAdditionalFee[1]', 'decimal(18,4)') AS wAdditionalFee,
                            b.value('@wActualTotalAmount[1]', 'decimal(18,4)') AS wActualTotalAmount,
                            b.value('@wTotalCost[1]', 'decimal(18,4)') AS wTotalCost,
                            b.value('@wRoomNo[1]', 'nvarchar(20)') AS wRoomNo,
                            b.value('@wGetKeyPasscode[1]', 'varchar(10)') AS wGetKeyPasscode,
                            b.value('@wHasStaffGetKey[1]', 'char(1)') AS wHasStaffGetKey,
                            b.value('@wHasClientGetKey[1]', 'char(1)') AS wHasClientGetKey,
                            b.value('@wReGetKeyDate[1]', 'date') AS wReGetKeyDate,
                            b.value('@wSmsCount[1]', 'int') AS wSmsCount,
                            b.value('@wIsConsigned[1]', 'char(1)') AS wIsConsigned,
                            b.value('@wSameFloor[1]', 'char(1)') AS wSameFloor,
                            b.value('@wRoomExpenseState[1]', 'varchar(30)') AS wRoomExpenseState,
                            b.value('@wCallCustomer[1]', 'char(1)') AS wCallCustomer,
                            b.value('@wQuickCollectKey[1]', 'char(1)') AS wQuickCollectKey,
                            b.value('@wIsCleaning[1]', 'char(1)') AS wIsCleaning,
                            b.value('@wWarmReminderSMS[1]', 'char(1)') AS wWarmReminderSMS,
                            b.value('@wNoteRemark[1]', 'char(1)') AS wNoteRemark,
                            b.value('@wIsConnectedRoom[1]', 'char(1)') AS wIsConnectedRoom,
                            b.value('@wRemark[1]', 'nvarchar(500)') AS wRemark,
                            b.value('@wCrtDt[1]', 'datetime2') AS wCrtDt,
                            b.value('@wCrtBy[1]', 'bigint') AS wCrtBy,
                            b.value('@wUpdDt[1]', 'datetime2') AS wUpdDt,
                            b.value('@wUpdBy[1]', 'bigint') AS wUpdBy,
                            b.value('@wAllotmentGroupRid[1]', 'bigint') AS wAllotmentGroupRid,
                            b.value('@wRoomSMSSent[1]', 'char(1)') AS wRoomSMSSent,
                            b.value('@wDisplayAgencyHotel[1]', 'char(1)') AS wDisplayAgencyHotel,
                            b.value('@wUseAgencyAllotment[1]', 'char(1)') AS wUseAgencyAllotment,
                            b.value('@wCancelDebitDt[1]', 'datetime2') AS wCancelDebitDt,
                            b.value('@wCancelReasonCd[1]', 'varchar(30)') AS wCancelReasonCd,
                            b.value('@wCancelBy[1]', 'bigint') AS wCancelBy,
                            b.value('@wCancelDt[1]', 'datetime2') AS wCancelDt,
                            b.value('@wStatus[1]', 'char(1)') AS wStatus,
                            b.value('@wSeqNo[1]', 'int') AS wSeqNo,
                            b.value('@wReqCounterRid[1]', 'bigint') AS wReqCounterRid,
                            b.value('@wAsstBooker[1]', 'nvarchar(50)') AS wAsstBooker,
                            b.value('@wAssBookerTel[1]', 'varchar(100)') AS wAssBookerTel,
                            b.value('@wReqDepartment[1]', 'varchar(30)') AS wReqDepartment,
                            b.value('@wReqUserRid[1]', 'bigint') AS wReqUserRid,
                            b.value('@wApprovalAgentCodeIn[1]', 'varchar(14)') AS wApprovalAgentCodeIn,
                            b.value('@wBookingStatus[1]', 'varchar(5)') AS wBookingStatus,
                            b.value('@wOtherReason[1]', 'nvarchar(200)') AS wOtherReason,
                            b.value('@wUseTravelPkg[1]', 'char(1)') AS wUseTravelPkg,
                            b.value('@wTravelPkgRid[1]', 'bigint') AS wTravelPkgRid,
                            b.value('@wEventCodeRid[1]', 'bigint') AS wEventCodeRid,
                            b.value('@wAsstBookerEmail[1]', 'nvarchar(50)') AS wAsstBookerEmail,
                            b.value('@wDeptFollwedCd[1]', 'varchar(30)') AS wDeptFollwedCd,
                            b.value('@wStaffFollwedRid[1]', 'bigint') AS wStaffFollwedRid,
                            b.value('@wStaffTelephone[1]', 'varchar(100)') AS wStaffTelephone,
                            b.value('@wOwnerAuthTelephone[1]', 'varchar(100)') AS wOwnerAuthTelephone,
                            b.value('@wDebitCounterRid[1]', 'bigint') AS wDebitCounterRid,
                            b.value('@wUnqualifiedRid[1]', 'bigint') AS wUnqualifiedRid,
                            b.value('@wBookingRid[1]', 'bigint') AS wBookingRid,
                            b.value('@wCheckoutRemarks[1]', 'nvarchar(500)') AS wCheckoutRemarks
                  FROM		@pXMLRoomBookingDetail.nodes('/DataSet/Record') a ( b )
                );
    

        DECLARE	@tblCheckIn TABLE
            (
              RowID BIGINT NULL ,
              wRoomBookingRid BIGINT NULL ,
              wHotelRid BIGINT NULL ,
              wRoomRid BIGINT NULL ,
              wAllotmentGroupRid BIGINT NULL ,
              wRoomNo NVARCHAR(20) NULL ,
              wBookingDate DATE NULL ,
              wCurrCode CHAR(3) NULL ,
              wPrice DECIMAL(18, 4) NULL
                                    DEFAULT ( (0) ) ,
              wCost DECIMAL(18, 4) NULL
                                   DEFAULT ( (0) ) ,
              wIncludeBreakfast CHAR(1) NULL
                                        DEFAULT ( 'N' ) ,
              wExtraRoom CHAR(1) NULL
                                 DEFAULT ( 'N' ) ,
              wDismiss CHAR(1) NULL
                               DEFAULT ( 'N' ) ,
              wExtent CHAR(1) NULL
                              DEFAULT ( 'N' ) ,
              wAgencyRoom CHAR(1) NULL
                                  DEFAULT ( 'N' ) ,
              wStatus CHAR(1) NULL
                              DEFAULT ( 'A' ) ,
              wBookingStatus VARCHAR(5) NULL
                                        DEFAULT ( 'P' ) ,
              wCrtDt DATETIME2 NULL ,
              wCrtBy BIGINT NULL ,
              wUpdDt DATETIME2 NULL ,
              wUpdBy BIGINT NULL
            );
    
        INSERT	INTO @tblCheckIn
                ( RowID ,
                  wRoomBookingRid ,
                  wHotelRid ,
                  wRoomRid ,
                  wAllotmentGroupRid ,
                  wRoomNo ,
                  wBookingDate ,
                  wCurrCode ,
                  wPrice ,
                  wCost ,
                  wIncludeBreakfast ,
                  wExtraRoom ,
                  wDismiss ,
                  wExtent ,
                  wAgencyRoom ,
                  wStatus ,
                  wCrtDt ,
                  wCrtBy ,
                  wUpdDt ,
                  wUpdBy
                )
                ( SELECT	b.value('@RowID[1]', 'bigint') AS RowID,
                            b.value('@wRoomBookingRid[1]', 'bigint') AS wRoomBookingRid,
                            b.value('@wHotelRid[1]', 'bigint') AS wHotelRid,
                            b.value('@wRoomRid[1]', 'bigint') AS wRoomRid,
                            b.value('@wAllotmentGroupRid[1]', 'bigint') AS wAllotmentGroupRid,
                            b.value('@wRoomNo[1]', 'nvarchar(20)') AS wRoomNo,
                            b.value('@wBookingDate[1]', 'date') AS wBookingDate,
                            b.value('@wCurrCode[1]', 'char(3)') AS wCurrCode,
                            b.value('@wPrice[1]', 'decimal(18,4)') AS wPrice,
                            b.value('@wCost[1]', 'decimal(18,4)') AS wCost,
                            b.value('@wIncludeBreakfast[1]', 'char(1)') AS wIncludeBreakfast,
                            b.value('@wExtraRoom[1]', 'char(1)') AS wExtraRoom,
                            b.value('@wDismiss[1]', 'char(1)') AS wDismiss,
                            b.value('@wExtent[1]', 'char(1)') AS wExtent,
                            b.value('@wAgencyRoom[1]', 'char(1)') AS wAgencyRoom,
                            b.value('@wStatus[1]', 'char(1)') AS wStatus,
                            b.value('@wCrtDt[1]', 'datetime2') AS wCrtDt,
                            b.value('@wCrtBy[1]', 'bigint') AS wCrtBy,
                            b.value('@wUpdDt[1]', 'datetime2') AS wUpdDt,
                            b.value('@wUpdBy[1]', 'bigint') AS wUpdBy
                  FROM		@pXMLHotelCheckIn.nodes('//DataSet/GetHotelDailyCheckInRecordByRoombookingIdResult') a ( b )
                );

        SELECT @sOldBookingStatus = wBookingStatus FROM dbo.eBookingRoom WHERE RowID = @pRoomBookingDetailRid;
        SELECT	@sNewBookingStatus = wBookingStatus, @sUseAgencyAlloment = wUseAgencyAllotment, @sUseExtraAllotment = wUseExtraAllotment FROM @tbl WHERE RowID = @pRoomBookingDetailRid;
        
        -- 由P --> C，CL，UQ，RF，按金必須為0，退按金（房間完成后依然可以設按金，P->C不可以設置按金，如果要設，必須完成單后，再設；如果確認消費時有輸入按金，自動變0）
        SET @sOldBookingStatus = ISNULL(@sOldBookingStatus, '');
        SET @sNewBookingStatus = ISNULL(@sNewBookingStatus, '');
        IF(@pXMLBooking IS NOT NULL AND ((@sOldBookingStatus = 'P' AND @sNewBookingStatus = 'C') OR @sNewBookingStatus IN ('CL', 'UQ', 'RF', 'CO')))
        BEGIN
            SET @pXMLBooking.modify('replace value of(/DataSet[1]/SetBookingResult[1]/@wDepositAmt) with ("0")')
        END;

        -- P状态下不Check房额
        IF @sNewBookingStatus != 'P' AND @sNewBookingStatus != 'RF' AND @sNewBookingStatus != 'CL' AND @sNewBookingStatus != 'UQ'
        BEGIN
            SELECT @sHasAlloment = COUNT(1) FROM @tbl AS t 
                INNER JOIN dbo.eAllotmentHotel AS ah ON t.wHotelRid = ah.wHotelRid AND t.wHotelRoomRid = ah.wRoomRid
                INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ah.RowID = ahd.wAllotmentHotelRid
                INNER JOIN dbo.mAllotmentGroupDtl AS agd ON ahd.wAllotmentGroupRid = agd.wAllotmentGroupRid AND agd.wCounterRid = t.wDebitCounterRid
                WHERE t.wUseAgencyAllotment = 'N' AND t.RowID = @pRoomBookingDetailRid;
                    
            IF @sUseAgencyAlloment = 'N' AND @sHasAlloment = 0
                THROW 50001, N'選擇的扣數場館沒有相應的房額，請確認', 1;

            IF @sUseAgencyAlloment = 'N' AND @sHasAlloment > 0
            BEGIN
                SET @sHasAlloment = 0;
                SELECT @sHasAlloment = COUNT(1) FROM @tbl AS t 
                    INNER JOIN dbo.eAllotmentHotelDaily AS ahd ON t.wAllotmentGroupRid = ahd.wAllotmentGroupRid AND ahd.wRoomRid = t.wHotelRoomRid
                        AND ahd.wDate >= t.wStartDate
                        AND ahd.wDate <= t.wEndtDate
                        AND ahd.wStatus = 'A'
                    WHERE t.wUseExtraAllotment = 'N' AND t.RowID = @pRoomBookingDetailRid;
                IF @sUseExtraAllotment = 'N' AND @sHasAlloment = 0
                    THROW 50001, N'沒有足夠房額', 1;
            END
        END
        UPDATE	@tblCheckIn	SET	wBookingStatus = @sNewBookingStatus, wRoomBookingRid = @pRoomBookingDetailRid;

        SET @sXMLHotelCheckIn = ( SELECT	*
                                  FROM		@tblCheckIn
                                  FOR XML RAW('GetHotelDailyCheckInRecordByRoombookingIdResult') , ROOT('DataSet')
                                );
                                
        IF ((@sNewBookingStatus = @sOldBookingStatus AND @sOldBookingStatus = 'C') OR @sNewBookingStatus = 'RF') AND @sUseAgencyAlloment = 'Y'
        BEGIN
            DECLARE @sOldPrice numeric(18,4), @sOldCost numeric(18,4), @sNewPrice numeric(18,4), @sNewCost numeric(18,4);
            SELECT @sOldPrice = SUM(ISNULL(wAmountChange,0)), @sOldCost = SUM(ISNULL(wCostChange,0)) FROM dbo.eHotelChange WHERE wRoomBookingRid = @pRoomBookingDetailRid;

            --SELECT * FROM dbo.eHotelChange AS hc INNER JOIN @tblCheckIn AS t ON hc.wRoomBookingRid = t.wRoomBookingRid AND t.wStatus = 'A'
            --SELECT @sOldPrice = SUM(ISNULL(wPrice,0)), @sOldCost = SUM(ISNULL(wCost,0)) FROM dbo.eHotelCheckIn WHERE wRoomBookingRid = @pRoomBookingDetailRid AND wStatus = 'A';
            SELECT @sNewPrice = SUM(ISNULL(wPrice,0)), @sNewCost = SUM(ISNULL(wCost,0)) FROM @tblCheckIn WHERE wRoomBookingRid = @pRoomBookingDetailRid;
        
            IF ISNULL(@sNewPrice, 0) != ISNULL(@sOldPrice, 0) OR ISNULL(@sNewCost, 0) != ISNULL(@sOldCost, 0)
                THROW 50001, N'輸入金額及成本與總值不符', 1;
        END
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
                                
        DECLARE	@pClientTicketId BIGINT = 0;
        DECLARE	@pAirPassengerInfoId BIGINT = 0;
        DECLARE	@pTempRid BIGINT = 0;
                
        DECLARE	@pResetAllotment VARCHAR(1) = 'N' ,
            @sInsertCheckInFirst VARCHAR(1) = 'N';
        IF ( @pRoomBookingDetailRid > 0 )
            SELECT	@pResetAllotment = ( CASE WHEN wBookingStatus IN ( 'C', 'CI', 'CO', 'RF' ) THEN 'Y' ELSE 'N' END )
            FROM	dbo.eBookingRoom
            WHERE	RowID = @pRoomBookingDetailRid;
        IF @pActionType = 'U'
            AND @pXMLHotelCheckIn IS NOT NULL
            AND ( NOT EXISTS ( SELECT	1
                               FROM		dbo.eHotelCheckIn
                               WHERE	wRoomBookingRid = @pRoomBookingDetailRid
                                        AND wStatus = 'A' )
                  OR NOT EXISTS ( SELECT	1
                                  FROM		dbo.eHotelChange
                                  WHERE		wRoomBookingRid = @pRoomBookingDetailRid
                                            AND wAction = 'C' )
                )
            SET @sInsertCheckInFirst = 'Y';

        --由於按金插入數據的時候拿不到 hotel 的資料，所以此處需要用此參數傳值到 setBooking -- navin  -- 2017-11-03
        SELECT TOP 1 @pBookingRid = wHotelBookingRid FROM @tbl;

        IF @pXMLBooking IS NOT NULL
            EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

        IF @sInsertCheckInFirst = 'Y'
            EXEC [spa].[SetHotelCheckIn] @sXMLHotelCheckIn, @pActionType, @pMainCompNo, @pNonceToken, @pResetAllotment, 'N', @pRoomBookingDetailRid,
                @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pXMLPassengerDetail IS NOT NULL AND @pActionType != 'I' AND ISNULL(@pRoomBookingDetailRid, -1) > 0
            EXEC [spa].[SetPassengerDetailsRoomBooking] @pXMLPassengerDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pRoomBookingDetailRid, 0, 0,
                @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pXMLRoomBookingDetail IS NOT NULL
            EXEC [spa].[SetRoomBookingDetails] @pXMLRoomBookingDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid,
                @pRoomBookingDetailRid OUTPUT, @pSeqNo OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
        IF @pBookingRid IS NOT NULL	AND @pSeqNo IS NOT NULL
            UPDATE	dbo.eBooking
            SET		wRefNo = CONCAT(SUBSTRING(wRefNo, 0, CASE WHEN CHARINDEX('-', wRefNo) = 0 THEN LEN(wRefNo) + 2
                                                              ELSE CHARINDEX('-', wRefNo)
                                                         END), '-', FORMAT(@pSeqNo, '000'))
            WHERE	RowID = @pBookingRid;
        
        IF @pXMLPassengerDetail IS NOT NULL AND @pActionType = 'I'
            EXEC [spa].[SetPassengerDetailsRoomBooking] @pXMLPassengerDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pRoomBookingDetailRid, 0, 0,
                @pErrCode OUTPUT, @pErrMsg OUTPUT;				
        IF @pXMLPassengerTravelDoc IS NOT NULL
            EXEC [spa].[SetPassengerTravelDocRoomBooking] @pXMLPassengerTravelDoc, 'I', @pMainCompNo, @pNonceToken, 'N', @pRoomBookingDetailRid,
                @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @sInsertCheckInFirst = 'N'
            AND @pXMLHotelCheckIn IS NOT NULL
            EXEC [spa].[SetHotelCheckIn] @sXMLHotelCheckIn, @pActionType, @pMainCompNo, @pNonceToken, @pResetAllotment, 'N', @pRoomBookingDetailRid,
                @pErrCode OUTPUT, @pErrMsg OUTPUT;
                -- EXEC [spa].[SetActivityLog] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pRoomBookingDetailRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
            
        SET @pRoomBookingId = @pRoomBookingDetailRid;

        -- 【Calendar】 --> 【Mary】
        IF @pBookingRid IS NOT NULL AND @pBookingRid > 0 BEGIN
            EXEC util.WriteMaryAgentActivitiesApiLog @pBookingRid = @pBookingRid, @pBookingType = 'ROOM';
        END;

        -- Update RollsMary.dbo.eExpTran 中的 remark.
        IF @pActionType = 'U'
        BEGIN
            DECLARE @vXMLUpdExp NVARCHAR(MAX) = '' ,
                        @vErrCode INT = 0 ,
                        @vErrMsg NVARCHAR(MAX);

            SET @vXMLUpdExp = (SELECT e.* 
                    FROM RollsMary.dbo.eExpTran AS e 
                         INNER JOIN dbo.eHotelChange AS hc ON e.wBookingActionRid = hc.RowID AND e.wRefRid = hc.wRoomBookingRid
                         INNER JOIN dbo.eBookingRoom br ON hc.wRoomBookingRid = br.RowID
                         INNER JOIN dbo.eBookingHotel bh ON br.wHotelBookingRid = bh.RowID AND bh.wBookingRid = e.wBookingRid
                     WHERE e.wExpGroup = 'RCRM' AND e.wExpType = 'I' AND e.wDeductType = 'DC' AND e.wIsDeposit <> 'Y' AND hc.wRoomBookingRid = @pRoomBookingDetailRid
                FOR XML RAW('Record') , ROOT('DataSet'));

            IF @vXMLUpdExp != ''
            BEGIN
                EXEC spa.SetCrmExpTran @pXML = @vXMLUpdExp, -- xml
                    @pActionType = 'U', -- char(1)
                    @pMainCompNo = @pMainCompNo, -- int
                    @pNonceToken = @pNonceToken, -- varchar(64)
                    @pErrCode = @vErrCode OUTPUT, -- int
                    @pErrMsg = @vErrMsg OUTPUT; -- nvarchar(200)
                IF @vErrCode != 0
                    BEGIN
                        SET @pErrMsg = @vErrMsg;
                        THROW 50001, @pErrMsg, 1;
                    END;
            END;			
        END

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                COMMIT;		
            END;
                    
        RETURN;
    END TRY
    BEGIN CATCH
        DECLARE	@sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
            
        SELECT	@sErrorNum = ERROR_NUMBER() ,
                @sCatchErrorMessage = ERROR_MESSAGE() ,
                @xstate = XACT_STATE() ,
                @sProcedureName = OBJECT_NAME(@@PROCID);
            
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
        
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        
        IF @sBeginTranCount = 0
        BEGIN
            IF (@xstate = 1 OR @xstate = -1) AND @@TRANCOUNT > 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END;