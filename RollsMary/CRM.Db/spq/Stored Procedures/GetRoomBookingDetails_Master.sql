
/*預訂編號 (default null)
每日入住管理(房間入住記錄)
日期 (default  今天, not allow null)
狀態 (default 使用中)
扣數櫃台 (default by login user, allow multiple choice)
酒店 (default null)
扣數戶口 (default null)
使用戶口 (default null)
要求部門 (default null)
跟進部門 (default null)
代訂人電話 (default null)
房型 (default null)
房間編碼 (default null)
單號 (default null)
確認號 (default null)
房號 (default null)
取房密碼 (default null)
入住日期 (default null)
提示 (default null)
狀態原因 (default null)
*/
CREATE PROCEDURE [spq].[GetRoomBookingDetails_Master]
    (
      @pOrderNo VARCHAR(60) ,
      @pDate DATE ,
      @pDebitCounterRid BIGINT ,
      @pHotelRid BIGINT ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pRequestAgentCodeIn VARCHAR(14) ,
      @pRequestDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pBookerTel VARCHAR(30) ,
      @pRoomRid BIGINT ,
      @pRoomSerialNo VARCHAR(30) ,
      @pReceiptNo VARCHAR(30) ,
      @pConfirmNo VARCHAR(30) ,
      @pRoomNo NVARCHAR(20) ,
      @pGetKeyMethod VARCHAR(30) ,
      @pHasClientGetKey CHAR(1) ,
      @pGetKeyPasscode VARCHAR(30) ,
      @pCheckInDate DATE ,
      @pNote NVARCHAR(100) ,
      @pHotelBookingRID BIGINT ,
      @pRoomBookingRID BIGINT ,
      @pTravelPkgRid BIGINT ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1
	)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pOrderNo = ISNULL(@pOrderNo, '');
        SET @pDate = ISNULL(@pDate, '1900-01-01');
        SET @pDebitCounterRid = ISNULL(@pDebitCounterRid, 0);
        SET @pHotelRid = ISNULL(@pHotelRid, 0);
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pRequestAgentCodeIn = ISNULL(@pRequestAgentCodeIn, '');
        SET @pRequestDeptCd = ISNULL(@pRequestDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
        SET @pBookerTel = ISNULL(@pBookerTel, '');
        SET @pRoomRid = ISNULL(@pRoomRid, 0);
        SET @pRoomSerialNo = ISNULL(@pRoomSerialNo, '');
        SET @pReceiptNo = ISNULL(@pReceiptNo, '');
        SET @pConfirmNo = ISNULL(@pConfirmNo, '');
        SET @pRoomNo = ISNULL(@pRoomNo, '');
        SET @pGetKeyMethod = ISNULL(@pGetKeyMethod, '');
        SET @pHasClientGetKey = ISNULL(@pHasClientGetKey, ' ');
        SET @pGetKeyPasscode = ISNULL(@pGetKeyPasscode, '');
        SET @pCheckInDate = ISNULL(@pCheckInDate, '1900-01-01');
        SET @pNote = ISNULL(@pNote, '');
        SET @pHotelBookingRID = ISNULL(@pHotelBookingRID, 0);
        SET @pRoomBookingRID = ISNULL(@pRoomBookingRID, 0);
        SET @pTravelPkgRid = ISNULL(@pTravelPkgRid, 0);
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');	        
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wCrtDt_DESC|'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));

        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY ebr.RowID ) AS wSeqNo ,
                                ebr.RowID ,
                                ISNULL(hr.wRequestNo, '') AS wRequestNo ,
                                ebr.wHotelBookingRid ,
                                mh.wName AS wHotelName ,
                                mhr.wName AS wHotelRoomName ,
                                CONCAT(eb.wRefNo, '-',
                                       REPLICATE('0',
                                                 3 - LEN(RTRIM(ebr.wSeqNo)))
                                       + RTRIM(ebr.wSeqNo)) AS wBookingNo ,
                                ebr.wRequestRid ,
                                dbo.fnGetPersonNamesByRoomBookingID(ebr.RowID,
                                                              @pLangCd) AS wClient ,
                                ebr.wHotelRid ,
                                ebr.wHotelRoomRid ,
                                ebr.wTravelAgencyRid ,
                                ALT.wName AS wAllotmentName ,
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
                                ebr.wGetKeyMethod wGetKeyMethodCode ,
                                lupg.wTitle wGetKeyMethod ,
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
                                luppt.wTitle wPaymentMethod ,
                                ebr.wPaymentMethod wPaymentMethodCode ,
                                lupc.wTitle wCurrency ,
                                ebr.wCurrCode ,
                                ebr.wBedType wBedTypeCode ,
                                lupb.wTitle wBedType ,
                                ebr.wCrtDt ,
                                ebr.wCrtBy ,
                                ebr.wUpdDt ,
                                ebr.wUpdBy ,
                                ebr.wRoomSMSSent ,
                                ebr.wDisplayAgencyHotel ,
                                ebr.wUseAgencyAllotment ,
                                ebr.wBookingStatus ,
                                ebr.wUnqualifiedRid ,
                                lu.wTitle AS wRoomBoookingStatusName ,
                                ebr.wCounterRid ,
                                mh.wIsBase ,
                                ebr.wCancelDebitDt ,
                                ebr.wCancelReasonCd ,
                                ebr.wCancelBy ,
                                ebr.wCancelDt ,
                                ebr.wOtherReason ,
                                ebr.wTravelPkgRid ,
                                ebr.wEventCodeRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CAST(( CASE WHEN EXISTS ( SELECT TOP 1
                                                              wAction
                                                          FROM
                                                              dbo.eHotelChange(NOLOCK)
                                                          WHERE
                                                              wRoomBookingRid = ebr.RowID
                                                              AND wAction = 'EX'
                                                          ORDER BY wUpdDt DESC )
                                            THEN 1
                                            ELSE 0
                                       END ) AS BIT) AS IsExtension ,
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
                                ebr.wDebitCounterRid
                       FROM     ( SELECT    *
                                  FROM      dbo.eBookingRoom
                                  WHERE     wStatus = 'A'
                                            AND ( @pBookingStatus = ''
                                                  OR wBookingStatus = @pBookingStatus
                                                )
                                            AND ( ( @pHotelBookingRID <= 0
                                                    OR wHotelBookingRid = @pHotelBookingRID
                                                  )
                                                  AND ( @pRoomBookingRID <= 0
                                                        OR RowID = @pRoomBookingRID
                                                      )
                                                  AND ( @pTravelPkgRid <= 0
                                                        OR wTravelPkgRid = @pTravelPkgRid
                                                      )
                                                )
                                ) ebr
                                LEFT JOIN dbo.mLookUp luppt ON luppt.wCode = ebr.wPaymentMethod
                                                              AND luppt.wLangCd = @pLangCd
                                                              AND luppt.wType = 'PAYMENT_TYPE_HOTEL'
                                LEFT JOIN dbo.mLookUp lupc ON lupc.wCode = ebr.wCurrCode
                                                              AND lupc.wLangCd = @pLangCd
                                                              AND lupc.wType = 'CURRENCY'
                                LEFT JOIN dbo.mLookUp lupb ON lupb.wCode = ebr.wBedType
                                                              AND lupb.wLangCd = @pLangCd
                                                              AND lupb.wType = 'BED_TYPE'
                                LEFT JOIN dbo.mLookUp lupg ON lupg.wCode = ebr.wGetKeyMethod
                                                              AND lupg.wLangCd = @pLangCd
                                                              AND lupg.wType = 'GET_KEY_METHOD'
                                LEFT JOIN mLookUp lu ON lu.wCode = ebr.wBookingStatus
                                                        AND lu.wLangCd = @pLangCd
                                                        AND lu.wType = 'ROOM_BOOKING_STATUS'
                                INNER JOIN mHotel mh ON mh.RowID = ebr.wHotelRid
                                INNER JOIN eBookingHotel ebh ON ebh.RowID = ebr.wHotelBookingRid
                                LEFT JOIN eHotelRequest hr ON hr.RowID = ebh.wRequestRid
                                INNER JOIN eBooking eb ON eb.RowID = ebh.wBookingRid
                                LEFT JOIN mHotelRoom mhr ON mhr.RowID = ebr.wHotelRoomRid
                                LEFT JOIN dbo.mAllotmentGroup (NOLOCK) ALT ON ALT.RowID = ebr.wAllotmentGroupRid
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = ebr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebr.wCrtBy
                       WHERE    ( @pOrderNo = ''
                                  OR @pOrderNo = ebr.wOrderNo
                                )
                                AND ( @pDate = '1900-01-01'
                                      OR ( @pDate >= ebr.wStartDate
                                           AND @pDate <= ebr.wEndtDate
                                         )
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = ebr.wBookingStatus
                                    )
                                AND ( @pHotelRid <= 0
                                      OR @pHotelRid = ebr.wHotelRid
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pRequestAgentCodeIn = ''
                                      OR @pRequestAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pRequestDeptCd = ''
                                      OR @pRequestDeptCd = ebr.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = ebr.wDeptFollwedCd
                                    )
                                AND ( @pBookerTel = ''
                                      OR @pBookerTel = ebr.wAssBookerTel
                                    )
                                AND ( @pRoomRid <= 0
                                      OR @pRoomRid = mhr.RowID
                                    )
                                AND ( @pRoomNo = ''
                                      OR @pRoomNo = ebr.wRoomNo
                                    )
                                AND ( @pGetKeyMethod = ''
                                      OR @pGetKeyMethod = ebr.wGetKeyMethod
                                    )
                                AND ( @pHasClientGetKey = ' '
                                      OR @pHasClientGetKey = ebr.wHasClientGetKey
                                    )
                                AND ( @pGetKeyPasscode = ''
                                      OR @pGetKeyPasscode = ebr.wGetKeyPasscode
                                    )
                                AND ( @pCheckInDate = '1900-01-01'
                                      OR ( @pCheckInDate = ''
                                           OR @pCheckInDate = ebr.wStartDate
                                         )
                                    )
                                AND ( @pNote = ''
                                      OR @pNote = ebr.wNoteRemark
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = ebr.wDeptFollwedCd
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = ebr.wDeptFollwedCd
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = ebr.wDeptFollwedCd
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = ebr.wDeptFollwedCd
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('|wCrtDt_DESC|', @pSort) = 1
                          THEN tResult.wCrtDt
                     END DESC ,
					 CASE WHEN CHARINDEX('|wOrderNo_DESC|', @pSort) = 1
                          THEN tResult.wOrderNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wOrderNo|', @pSort) = 1
                         THEN tResult.wOrderNo
                    END ,
                    CASE WHEN CHARINDEX('|wStartDate_DESC|', @pSort) = 1
                         THEN tResult.wStartDate
                    END DESC ,
                    CASE WHEN CHARINDEX('|wStartDate|', @pSort) = 1
                         THEN tResult.wStartDate
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
    END;