CREATE PROCEDURE [spa].[GenrateChangeCheckInRecord]
    (
      @pRoomBookingRid BIGINT ,
      @pUpdByRid BIGINT ,
      @pMainCompNo INT ,
      @pNewStatus VARCHAR(3) ,
      @pNonceToken VARCHAR(64) ,
	  @pHotelChangeRid BIGINT = -1 OUTPUT,		--eHotelChange.RowRid
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS
    BEGIN
        DECLARE @sOldStatus VARCHAR(3)= '' ,
            @sGenrateCheckInRecord BIT= 0 ,
            @sBookingRid BIGINT = 0;

        SELECT @sOldStatus = wBookingStatus, @sBookingRid = wBookingRid
        FROM    dbo.eBookingRoom
        WHERE   RowID = @pRoomBookingRid;

        IF ( @pNewStatus = 'C' AND @sOldStatus = 'P' )
            OR ( @pNewStatus = 'RF' AND @sOldStatus IN ( 'C', 'CI' ))
        BEGIN
            SET @sGenrateCheckInRecord = 1;
        END;
				
        IF @sGenrateCheckInRecord = 1
            BEGIN
                DECLARE @sXMLStr AS XML ,
                    @sXMLBooking AS XML,
					@sCancelDebitDt AS DATETIME2(7),
					@sNow AS DATETIME2;

                SET @sNow = dbo.fnUTC8Now();

				SELECT @sCancelDebitDt = wCancelDebitDt	FROM dbo.eBooking WHERE RowID = @sBookingRid;

                SET @sXMLBooking = ( SELECT 0 AS RowID ,
                                            'CHANGEHOTEL' AS wBookingType ,
                                            CONCAT(wRefNo, '-', @pNewStatus) AS wRefNo ,
                                            wReqCounterRid ,
                                            wDebitCounterRid ,
                                            wReqAgentCodeIn ,
                                            wDebitAgentCodeIn ,
                                            wReqCustomerRid ,
                                            wDebitCustomerRid ,
                                            wReqDepartment ,
                                            wReqUserRid ,
                                            wAsstBooker ,
                                            wAssBookerTel ,
                                            wApprovalAgentCodeIn ,
                                            ( CASE WHEN @pNewStatus = 'RF' THEN wCancelDebitDt ELSE wDebitDt END ) AS wDebitDt ,
                                            wExpDt ,
                                            wCancelDebitDt ,
                                            wCancelDt ,
                                            wCancelBy ,
                                            wCancelReasonCd ,
                                            wOtherReason ,
                                            @pUpdByRid AS wCrtBy ,
                                            @sNow AS wCrtDt ,
                                            @pUpdByRid AS wUpdBy ,
                                            @sNow AS wUpdDt ,
                                            wTravePkgRid ,
                                            wEventCodeRid ,
                                            wAsstBookerEmail ,
                                            wDeptFollwedCd ,
                                            wStaffFollwedRid ,
                                            wStaffTelephone ,
                                            wOwnerAuthTelephone ,
                                            wDepositAmt,
                                            wCoordinator,
                                            wIsUser,
                                            wUser
                                     FROM   dbo.eBooking
                                     WHERE  RowID = @sBookingRid
                                     FOR XML RAW('SetBookingResult'), ROOT('DataSet')
                                   );
                SET @sBookingRid = 0;
                IF @sXMLBooking IS NOT NULL
				BEGIN
                    EXEC [spa].[SetBooking] @sXMLBooking, 'I', @pMainCompNo, @pNonceToken, 'N', @sBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				END

                DECLARE @sTotalAmount AS NUMERIC(18, 4) = 0 ,
                    @sTotalCost AS NUMERIC(18, 4) = 0;
                SELECT  @sTotalAmount = SUM(wPrice) , @sTotalCost = SUM(wCost) FROM dbo.eHotelCheckIn WHERE wRoomBookingRid = @pRoomBookingRid AND wStatus = 'A';

                SET @sXMLStr = ( SELECT 0 AS RowID ,
                                        @sBookingRid AS wBookingRid ,
                                        @pRoomBookingRid AS wRoomBookingRid ,
                                        EBK.wAllotmentGroupRid AS wAllotmentRid ,
                                        @pNewStatus AS wAction ,
                                        EB.wReqDepartment AS wRequestDeptCd ,
                                        EB.wReqUserRid AS wRequestStaffRid ,
                                        EB.wAsstBooker AS wAsstBooker ,
                                        EB.wAssBookerTel AS wAsstBookerPhone ,
                                        EBK.wStartDate AS wOriStartDate ,
                                        EBK.wEndtDate AS wOriEndDate ,
                                        EBK.wStartDate AS wNewStartDate ,
                                        ( CASE WHEN @pNewStatus = 'RF'
                                               THEN EBK.wStartDate
                                               ELSE EBK.wEndtDate
                                          END ) AS wNewEndDate ,   --- 退款, NewEndDate 跟 wStartDate 一樣，這樣在計算 totalAmount 的時候可以變成 0
                                        EBK.wDayOfStay AS wDayOfStay ,
                                        ( CASE WHEN @pNewStatus = 'RF' THEN @sCancelDebitDt ELSE @sNow END ) AS wDebitDt ,
                                        @sNow AS wExpDt ,
                                        '' AS wVoucherNo ,
                                        EBK.wCashReceiptNo AS wCashReceiptNo ,
                                        EBK.wCashTransferReceiptNo AS wCashTransferReceiptNo ,
                                        EBK.wUseMemberCard AS wUseMemeberCard ,
                                        EBK.wUseExtraAllotment AS wUseExtraAllotment ,
                                        EBK.wUseUpAllotment AS wUseUpAllotment ,
                                        EBK.wGetKeyMethod AS wGetKeyMethod ,
                                        'N' AS wReGetKey ,
                                        'N' AS wChangeCheckinPwd ,
                                        EBK.wCurrCode AS wCurrCode ,
                                        EBK.wPaymentMethod AS wPaymentMethod ,
                                        EBK.wRemark AS wRemark ,
                                        @sNow AS wCrtDt ,
                                        @pUpdByRid AS wCrtBy ,
                                        @sNow AS wUpdDt ,
                                        @pUpdByRid AS wUpdBy ,
                                        EB.wReqCounterRid AS wReqCounterRid ,
                                        EBK.wOrderNo AS wOrderNo ,
                                        ( CASE @pNewStatus WHEN 'RF' THEN -1 * ISNULL(@sTotalAmount, 0) WHEN 'C' THEN ISNULL(@sTotalAmount, 0) ELSE 0 END ) AS wAmountChange ,  --退款，变动总值变成负数; 完成，變動總值為預訂總值
                                        ( CASE @pNewStatus WHEN 'RF' THEN -1 * ISNULL(@sTotalCost, 0) WHEN 'C' THEN ISNULL(@sTotalCost, 0) ELSE 0 END ) AS wCostChange ,      --退款，总成本变成负数；完成，變動總成本為預訂的總成本
                                        ( CASE @pNewStatus WHEN 'RF' THEN 0 ELSE ISNULL(@sTotalAmount, 0) END ) AS wTotalAmount ,		 --退款，总值为0；完成，总值为訂總值
                                        ( CASE @pNewStatus WHEN 'RF' THEN 0 ELSE ISNULL(@sTotalCost, 0) END ) AS wTotalCost ,			 --退款，總成本为0；完成，總成本為預訂總成本
                                        'I' AS RecordState
                                 FROM   dbo.eBookingRoom EBK
                                 LEFT JOIN dbo.eBooking EB ON EB.RowID=EBK.wBookingRid
                                 WHERE  EBK.RowID = @pRoomBookingRid
                                 FOR XML RAW('Record') , ROOT('DataSet')
							);
										
                EXEC [spa].[SetHotelChange] @sXMLStr, @pMainCompNo, 0, @pNonceToken, 'N', @sBookingRid, @pErrCode OUT, @pErrMsg OUT;

				SELECT TOP 1 @pHotelChangeRid = RowID FROM dbo.eHotelChange WHERE wBookingRid = @sBookingRid;
            END;
    END;