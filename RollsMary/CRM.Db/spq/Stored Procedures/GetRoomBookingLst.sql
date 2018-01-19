

CREATE PROCEDURE [spq].[GetRoomBookingLst]
    (
      @pRefNo VARCHAR(30) ,--預訂編號
	  @pFromDt DATETIME2 ,--入住日期從
      @pToDt DATETIME2 ,--入住日期至
      @pCheckOutDt DATETIME2 ,--退房日期
	  @pDebitCounterRidXML XML ,--扣數服務櫃檯
	  @pHotelRid BIGINT ,--酒店
      @pReqAgentCodeIn VARCHAR(14) ,--使用戶口
      @pDebitAgentCodeIn VARCHAR(14) ,--扣數戶口
	  @pReqDeptCode VARCHAR(30) ,--要求部門
      @pFollowUpDeptCode VARCHAR(30) ,--跟進部門
	  @pAssBookerTel VARCHAR(100) ,--代訂人電話
      @pRoomRid BIGINT ,--房間類型
	  @pOrderNo NVARCHAR(30) ,--單號
	  @pConfirmationNo NVARCHAR(40) ,--確認號
	  @pRoomNo NVARCHAR(20) ,--房號
	  @pGetKeyPasscode VARCHAR(10) ,--取匙密碼
      @pGetKeyMethod VARCHAR(30) ,--取匙方式
      @pHasStaffGetKey CHAR(1) ,--服務部取匙
      @pHasClientGetKey CHAR(1) ,--客人取匙
	  @pIsExtension CHAR(1) ,
      @pIsConsigned CHAR(1) ,
      @pCallCustomer CHAR(1) ,
      @pQuickCollectKey CHAR(1) ,
      @pIsCleaning CHAR(1) ,
      @pNoteRemark CHAR(1) ,
      @pWarmReminderSMS CHAR(1) ,
      @pIsConnectedRoom CHAR(1) ,
      @pRoomSMSSent CHAR(1) ,
      @pSameFloor CHAR(1) ,
	  @pBookingStatusXML XML ,
      @pCounterRid BIGINT = 0,
	  @pTravelPkgRid BIGINT ,
	  @pRoomBookingRID BIGINT ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1
	)
AS
    BEGIN
       IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;	

        DECLARE @vCompNo AS INT ,
            @vYearMth AS VARCHAR(6) ,
            @vLastYearMth AS VARCHAR(6) ,
            @vDebitCounterRidCount INT ,
            @vBookingStatusCount INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_BookingStatus AS TABLE
            (
              SelectionItem VARCHAR(5)
            );

        SELECT  @vCompNo = wRollexCompNo
        FROM    CRM.dbo.mServiceCounter
        WHERE   RowID = @pCounterRid;
        SELECT  @vYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND RollsMary.dbo.fnUTC8Now() BETWEEN wStartDateTime
                                              AND     wEndDateTime;
        SELECT  @vLastYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND DATEADD(MONTH, -1, RollsMary.dbo.fnUTC8Now()) BETWEEN wStartDateTime
                                                                  AND     wEndDateTime;

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_DebitCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        IF CAST(@pBookingStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_BookingStatus
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'VARCHAR(5)') AS SelectionItem
                        FROM    @pBookingStatusXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vDebitCounterRidCount = ( SELECT   COUNT(1)
                                       FROM     @vData_DebitCounterRid
                                     );
        SET @vBookingStatusCount = ( SELECT COUNT(1)
                                     FROM   @vData_BookingStatus
                                   );
        SET @pOrderNo = NULLIF(@pOrderNo, '');
        SET @pFromDt = ISNULL(CAST(@pFromDt AS DATE), '0001-01-01');
        SET @pToDt = ISNULL(CAST(@pToDt AS DATE), '9999-12-31');  
        SET @pHotelRid = ISNULL(@pHotelRid, 0);
        SET @pDebitAgentCodeIn = NULLIF(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn = NULLIF(@pReqAgentCodeIn, '');
        SET @pReqDeptCode = NULLIF(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = NULLIF(@pFollowUpDeptCode, '');
        SET @pAssBookerTel = NULLIF(@pAssBookerTel, '');
        SET @pRoomRid = ISNULL(@pRoomRid, 0);
        SET @pRoomNo = NULLIF(@pRoomNo, '');
        SET @pGetKeyMethod = NULLIF(@pGetKeyMethod, '');
        SET @pHasClientGetKey = NULLIF(@pHasClientGetKey, ' ');
        SET @pGetKeyPasscode = NULLIF(@pGetKeyPasscode, '');
        SET @pCheckOutDt = CAST(@pCheckOutDt AS DATE);
        SET @pRefNo = NULLIF(@pRefNo, '');
        SET @pConfirmationNo = NULLIF(@pConfirmationNo, '');
        SET @pHasStaffGetKey = NULLIF(@pHasStaffGetKey, ' ');
        SET @pIsExtension = NULLIF(@pIsExtension, ' ');
        SET @pIsConsigned = NULLIF(@pIsConsigned, ' ');
        SET @pCallCustomer = NULLIF(@pCallCustomer, ' ');
        SET @pQuickCollectKey = NULLIF(@pQuickCollectKey, ' ');
        SET @pIsCleaning = NULLIF(@pIsCleaning, ' ');
        SET @pNoteRemark = NULLIF(@pNoteRemark, ' ');
        SET @pWarmReminderSMS = NULLIF(@pWarmReminderSMS, ' ');
        SET @pIsConnectedRoom = NULLIF(@pIsConnectedRoom, ' ');
        SET @pRoomSMSSent = NULLIF(@pRoomSMSSent, ' ');
        SET @pSameFloor = NULLIF(@pSameFloor, ' ');        
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
		SET @pRoomBookingRID = ISNULL(@pRoomBookingRID, 0);
		SET @pTravelPkgRid = ISNULL(@pTravelPkgRid, 0);

        WITH    cteRollingAmt
                  AS ( SELECT   wAgentCodeIn ,
                                wCompRollingHKD = SUM(CASE WHEN wCompNo = @vCompNo THEN wRollingHKD + wRollingInstantSettledHKD
                                                           ELSE 0
                                                      END)
                       FROM     RollsMary.dbo.mAgentBalRollingMth
                       WHERE    wYearMth = @vYearMth
                       GROUP BY wAgentCodeIn
                     ),
                cteLastRollingAmt
                  AS ( SELECT   wAgentCodeIn ,
                                wCompRollingHKD = SUM(CASE WHEN wCompNo = @vCompNo THEN wRollingHKD + wRollingInstantSettledHKD
                                                           ELSE 0
                                                      END)
                       FROM     RollsMary.dbo.mAgentBalRollingMth
                       WHERE    wYearMth = @vLastYearMth
                       GROUP BY wAgentCodeIn
                     ),
                cteHotelChange
                  AS ( SELECT   wRoomBookingRid ,
                                wAction
                       FROM     dbo.eHotelChange
                       WHERE    wAction = 'EX'
                       GROUP BY wRoomBookingRid ,
                                wAction
                     ),
				tmpResult
				AS(
						SELECT    r.RowID ,
                                     r.wBookingRid ,
                                     r.wHotelBookingRid ,
                                     r.wRequestRid ,
                                     r.wHotelRid ,
                                     r.wCounterRid ,
                                     r.wTravelAgencyRid ,
                                     r.wHotelRoomRid ,
                                     r.wOrderNo ,
                                     r.wBedType ,
                                     r.wStartDate ,
                                     r.wEndtDate ,
                                     r.wDayOfStay ,
                                     r.wPaymentMethod ,
                                     r.wReceiptNo ,
                                     r.wVoucherNo ,
                                     r.wConfirmationNo ,
                                     r.wCashReceiptNo ,
                                     r.wCashTransferReceiptNo ,
                                     r.wGetKeyMethod ,
                                     r.wCurrCode ,
                                     r.wUseMemberCard ,
                                     r.wIncludeBreakfast ,
                                     r.wUseExtraAllotment ,
                                     r.wUseUpAllotment ,
                                     r.wTotalAmount ,
                                     r.wAdditionalFee ,
                                     r.wActualTotalAmount ,
                                     r.wTotalCost ,
                                     r.wRoomNo ,
                                     r.wGetKeyPasscode ,
                                     r.wHasStaffGetKey ,
                                     r.wHasClientGetKey ,
                                     r.wReGetKeyDate ,
                                     r.wSmsCount ,
                                     r.wIsConsigned ,
                                     r.wSameFloor ,
                                     r.wRoomExpenseState ,
                                     r.wCallCustomer ,
                                     r.wQuickCollectKey ,
                                     r.wIsCleaning ,
                                     r.wWarmReminderSMS ,
                                     r.wNoteRemark ,
                                     r.wIsConnectedRoom ,
                                     r.wRemark ,
                                     r.wCheckoutRemarks ,
                                     r.wCrtDt ,
                                     r.wCrtBy ,
                                     r.wUpdDt ,
                                     r.wUpdBy ,
                                     r.wAllotmentGroupRid ,
                                     r.wRoomSMSSent ,
                                     r.wDisplayAgencyHotel ,
                                     r.wUseAgencyAllotment ,
                                     r.wCancelDebitDt ,
                                     r.wCancelReasonCd ,
                                     r.wCancelBy ,
                                     r.wCancelDt ,
                                     r.wStatus ,
                                     r.wSeqNo ,
                                     ISNULL(e.wReqCounterRid, r.wReqCounterRid) AS wReqCounterRid ,
                                     ISNULL(e.wAsstBooker, r.wAsstBooker) AS wAsstBooker ,
                                     ISNULL(e.wAssBookerTel, r.wAssBookerTel) AS wAssBookerTel ,
                                     ISNULL(e.wReqDepartment, r.wReqDepartment) AS wReqDepartment ,
                                     ISNULL(e.wReqUserRid, r.wReqUserRid) AS wReqUserRid ,
                                     ISNULL(e.wApprovalAgentCodeIn, r.wApprovalAgentCodeIn) AS wApprovalAgentCodeIn ,
                                     ISNULL(e.wOtherReason, r.wOtherReason) AS wOtherReason ,
                                     ISNULL(e.wAsstBookerEmail, r.wAsstBookerEmail) AS wAsstBookerEmail ,
                                     ISNULL(e.wDeptFollwedCd, r.wDeptFollwedCd) AS wDeptFollwedCd ,
                                     ISNULL(e.wStaffFollwedRid, r.wStaffFollwedRid) AS wStaffFollwedRid ,
                                     ISNULL(e.wStaffTelephone, r.wStaffTelephone) AS wStaffTelephone ,
                                     ISNULL(e.wOwnerAuthTelephone, r.wOwnerAuthTelephone) AS wOwnerAuthTelephone ,
                                     ISNULL(e.wDebitCounterRid, r.wDebitCounterRid) AS wDebitCounterRid ,
                                     r.wTravelPkgRid ,
                                     r.wUseTravelPkg,
                                     r.wEventCodeRid ,
                                     r.wBookingStatus ,
                                     r.wUnqualifiedRid
                           FROM      dbo.eBookingRoom AS r
                                     LEFT JOIN dbo.eBooking AS e ON r.wBookingRid = e.RowID 
									 LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = r.wBookingStatus  
							WHERE	r.wStatus = 'A'
								AND ( @vBookingStatusCount <= 0 OR vs.SelectionItem IS NOT NULL)
								AND ( ( @pRoomBookingRID <= 0  OR r.RowID = @pRoomBookingRID )
                                     AND ( @pTravelPkgRid <= 0 OR r.wTravelPkgRid = @pTravelPkgRid )
									 )
				),
                tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY ebr.RowID ) AS wSeqNo ,
                                ebr.RowID ,
                                ebr.wBookingRid ,
                                ISNULL(hr.wRequestNo, '') AS wRequestNo ,
                                ebr.wHotelBookingRid ,
                                ISNULL(mh.wName, '') AS wHotelName ,--酒店
                                ISNULL(mhr.wCode, '') AS wHotelRoomCode ,
                                ISNULL(mhr.wName, '') AS wHotelRoomName ,
                                eb.wRefNo ,
                                eb.GUID ,
                                ebr.wSeqNo AS wBookingSeqNo ,
                                ebr.wRequestRid ,
                                dbo.fnGetPersonNamesByRoomBookingID(ebr.RowID, @pLangCd) AS wClient ,
                                ebr.wHotelRid ,
                                ebr.wHotelRoomRid ,
                                ebr.wTravelAgencyRid ,
                                ISNULL(ALT.wName, '') AS wAllotmentName ,
                                ebr.wAllotmentGroupRid ,
                                ebr.wOrderNo ,
                                ebr.wStartDate ,
                                ebr.wEndtDate ,
                                ebr.wDayOfStay ,
                                ebr.wReceiptNo ,
                                ebr.wStatus ,
                                ebr.wVoucherNo ,
                                ebr.wConfirmationNo ,
                                ebr.wCashReceiptNo ,
                                ebr.wCashTransferReceiptNo ,
                                ebr.wGetKeyMethod ,
                                ebr.wUseMemberCard ,
                                ebr.wIncludeBreakfast ,
                                ebr.wUseExtraAllotment ,
                                ebr.wUseUpAllotment ,
                                ebr.wTotalAmount ,
                                ebr.wAdditionalFee ,
                                ebr.wActualTotalAmount ,
                                ebr.wTotalCost ,
                                ebr.wRoomNo ,
                                ebr.wGetKeyPasscode ,
                                ebr.wHasStaffGetKey ,
                                ebr.wHasClientGetKey ,
                                ebr.wReGetKeyDate ,
                                ebr.wSmsCount ,
                                ebr.wIsConsigned ,
                                ebr.wSameFloor ,
                                ebr.wRoomExpenseState ,
                                ebr.wCallCustomer ,
                                ebr.wQuickCollectKey ,
                                ebr.wIsCleaning ,
                                ebr.wWarmReminderSMS ,
                                ebr.wNoteRemark ,
                                ebr.wIsConnectedRoom ,
                                ebr.wRemark ,
                                ebr.wCheckoutRemarks ,
                                ebr.wPaymentMethod ,
                                ebr.wCurrCode ,
                                ebr.wBedType ,
                                ebr.wCrtDt ,
                                ebr.wCrtBy ,
                                ebr.wUpdDt ,
                                ebr.wUpdBy ,
                                ebr.wRoomSMSSent ,
                                ebr.wDisplayAgencyHotel ,
                                ebr.wUseAgencyAllotment ,
                                ebr.wBookingStatus ,
                                ebr.wUnqualifiedRid ,
                                ebr.wCounterRid ,
                                ISNULL(mh.wIsBase, '') wIsBase ,
                                ebr.wCancelDebitDt ,
                                ebr.wCancelReasonCd ,
                                ebr.wCancelBy ,
                                ebr.wCancelDt ,
                                ebr.wOtherReason ,
                                ebr.wTravelPkgRid ,
                                ebr.wUseTravelPkg ,
                                ebr.wEventCodeRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CAST(( CASE WHEN chc.wRoomBookingRid IS NOT NULL THEN 1
                                            ELSE 0
                                       END ) AS BIT) AS wIsExtension ,
                                ebr.wReqCounterRid ,
                                ebr.wReqDepartment ,
                                ebr.wAsstBooker ,
                                ebr.wAssBookerTel ,
                                ebr.wReqUserRid ,
                                ebr.wApprovalAgentCodeIn ,
                                ebr.wAsstBookerEmail ,
                                ebr.wDeptFollwedCd ,
                                ebr.wStaffFollwedRid ,
                                ebr.wStaffTelephone ,
                                ebr.wOwnerAuthTelephone ,
                                ebr.wDebitCounterRid ,
                                daAgent.wAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName
                                     ELSE sfusr.wCName
                                END AS wStaffFollwedRidByCName ,
                                sc.wName AS wDebitServiceCounterName ,
                                wCompRollingHKD = ISNULL(r.wCompRollingHKD, 0) ,
                                wLastCompRollingHKD = ISNULL(lr.wCompRollingHKD, 0) ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM      tmpResult ebr
                                LEFT JOIN mHotel mh ON mh.RowID = ebr.wHotelRid
                                LEFT JOIN eBookingHotel ebh ON ebh.RowID = ebr.wHotelBookingRid
                                LEFT JOIN eHotelRequest hr ON hr.RowID = ebh.wRequestRid
                                LEFT JOIN eBooking eb ON eb.RowID = ebr.wBookingRid
                                LEFT JOIN mHotelRoom mhr ON mhr.RowID = ebr.wHotelRoomRid
                                LEFT JOIN dbo.mAllotmentGroup (NOLOCK) ALT ON ALT.RowID = ebr.wAllotmentGroupRid
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = ebr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebr.wCrtBy
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                INNER JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN cteRollingAmt r ON r.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN cteLastRollingAmt lr ON lr.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN @vData_DebitCounterRid v ON eb.wDebitCounterRid = v.SelectionItem
                                LEFT JOIN cteHotelChange chc ON chc.wRoomBookingRid = ebr.RowID
                                LEFT JOIN dbo.mEventCode mec ON mec.RowID = eb.wEventCodeRid
                       WHERE    ( @pOrderNo IS NULL OR @pOrderNo = ebr.wOrderNo )
                                AND ((@pCheckOutDt IS NULL
                                      AND ((ebr.wStartDate BETWEEN @pFromDt AND @pToDt)
                                            OR (ebr.wEndtDate >= @pFromDt AND ebr.wEndtDate < @pToDt)
                                            OR ( @pFromDt BETWEEN ebr.wStartDate AND ebr.wEndtDate AND @pToDt >= ebr.wStartDate AND @pToDt < ebr.wEndtDate )
                                          )
                                     )
                                    OR (@pCheckOutDt IS NOT NULL AND ebr.wEndtDate = @pCheckOutDt))
                                AND ( @pHotelRid <= 0 OR @pHotelRid = ebr.wHotelRid)
                                AND ( @pDebitAgentCodeIn IS NULL OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn)
                                AND ( @pReqAgentCodeIn IS NULL OR @pReqAgentCodeIn = eb.wReqAgentCodeIn)
                                AND ( @pReqDeptCode IS NULL OR @pReqDeptCode = ebr.wReqDepartment)
                                AND ( @pFollowUpDeptCode IS NULL OR @pFollowUpDeptCode = ebr.wDeptFollwedCd)
                                AND ( @pAssBookerTel IS NULL OR @pAssBookerTel = ebr.wAssBookerTel)
                                AND ( @pRoomRid <= 0 OR @pRoomRid = mhr.RowID)
                                AND ( @pRoomNo IS NULL OR @pRoomNo = ebr.wRoomNo)
                                AND ( @pGetKeyMethod IS NULL OR @pGetKeyMethod = ebr.wGetKeyMethod)
                                AND ( @pHasClientGetKey IS NULL OR @pHasClientGetKey = ebr.wHasClientGetKey)
                                AND ( @pGetKeyPasscode IS NULL OR @pGetKeyPasscode = ebr.wGetKeyPasscode)
                                AND ( @pRefNo IS NULL OR eb.wRefNo = @pRefNo)
                                AND ( @pConfirmationNo IS NULL OR @pConfirmationNo = ebr.wConfirmationNo)
                                AND ( @pHasStaffGetKey IS NULL OR @pHasStaffGetKey = ebr.wHasStaffGetKey)
                                AND ( @vDebitCounterRidCount <= 0 OR v.SelectionItem IS NOT NULL)
                                AND ( @pIsExtension IS NULL
                                      OR ( @pIsExtension = 'Y'AND chc.wRoomBookingRid IS NOT NULL)
                                      OR ( @pIsExtension = 'N'AND chc.wRoomBookingRid IS NULL)
                                    )
                                AND ( @pIsConsigned IS NULL OR @pIsConsigned = ebr.wIsConsigned)
                                AND ( @pCallCustomer IS NULL OR @pCallCustomer = ebr.wCallCustomer)
                                AND ( @pQuickCollectKey IS NULL OR @pQuickCollectKey = ebr.wQuickCollectKey)
                                AND ( @pIsCleaning IS NULL OR @pIsCleaning = ebr.wIsCleaning)
                                AND ( @pNoteRemark IS NULL OR @pNoteRemark = ebr.wNoteRemark)
                                AND ( @pWarmReminderSMS IS NULL OR @pWarmReminderSMS = ebr.wWarmReminderSMS)
                                AND ( @pIsConnectedRoom IS NULL OR @pIsConnectedRoom = ebr.wIsConnectedRoom)
                                AND ( @pRoomSMSSent IS NULL OR @pRoomSMSSent = ebr.wRoomSMSSent)
                                AND ( @pSameFloor IS NULL  OR @pSameFloor = ebr.wSameFloor )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt
                     END DESC ,
                    CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;