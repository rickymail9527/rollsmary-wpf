-- Stored Procedure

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
CREATE PROCEDURE [spq].[GetRoomBookingDetails]
    (
      @pBookingRid BIGINT ,
      @pRoomBookingRID BIGINT ,
	  @pCounterRid BIGINT = 0 ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;	

        DECLARE @vCompNo AS INT ,
            @vYearMth AS VARCHAR(6) ,
            @vLastYearMth AS VARCHAR(6) 

        SELECT  @vCompNo = wRollexCompNo
        FROM    CRM.dbo.mServiceCounter
        WHERE   RowID = @pCounterRid;
        SELECT  @vYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND RollsMary.dbo.fnUTC8Now() BETWEEN wStartDateTime AND wEndDateTime;

        SELECT  @vLastYearMth = CONCAT(wYear, wMonth)
        FROM    RollsMary.dbo.mSettlePeriod
        WHERE   wCompNo = @vCompNo
                AND DATEADD(MONTH, -1, RollsMary.dbo.fnUTC8Now()) BETWEEN wStartDateTime AND wEndDateTime;

        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pRoomBookingRID = ISNULL(@pRoomBookingRID, 0);
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));

        WITH    
                cteHotelChange
                  AS ( SELECT   wRoomBookingRid ,
                                wAction
                       FROM     dbo.eHotelChange
                       WHERE    wAction = 'EX'
                       GROUP BY wRoomBookingRid ,
                                wAction
                     ),
                tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY ebr.RowID ) AS wSeqNo ,
                                ebr.RowID ,
                                ebr.wBookingRid ,
                                ISNULL(hr.wRequestNo, '') AS wRequestNo ,
                                ebr.wHotelBookingRid ,
                                ISNULL(mh.wName, '') AS wHotelName ,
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
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM     ( SELECT    r.RowID ,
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
                                  WHERE     r.wStatus = 'A'
											AND (@pBookingRid >0 OR @pRoomBookingRID >0 )
                                            AND (     ( @pBookingRid <= 0 OR r.wBookingRid = @pBookingRid )
                                                  AND ( @pRoomBookingRID <= 0 OR r.RowID = @pRoomBookingRID )
                                                )
                                ) ebr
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
                                LEFT JOIN cteHotelChange chc ON chc.wRoomBookingRid = ebr.RowID
                                LEFT JOIN dbo.mEventCode mec ON mec.RowID = eb.wEventCodeRid
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
           
    END;