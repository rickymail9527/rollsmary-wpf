CREATE PROCEDURE [spq].[GetSMSRoomBooking]
    @pBookingRoomRowID BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pLangCd = LOWER(@pLangCd);

        WITH    cteAdditionExpensesData
                  AS ( SELECT TOP 1
                                ae.wCurrcode ,
                                ae.wTotalAmt ,
                                ae.wRoomBookingRid ,
                                ae.wExpenseSubtype
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                                               AND aatl.wNonceToken = @pGuid
                                                                               AND ae.RowID = aatl.wRefRid
                       WHERE    aatl.wRefRid > 0
                     ),
                cteClientMin
                  AS ( SELECT   wRoomBookingRid ,
                                wMinSeqNo = ISNULL(MIN(wSeqNo), -1)
                       FROM     ePassengerDetails pd
                       WHERE    wRoomBookingRid = @pBookingRoomRowID
                                AND wStatus = 'A'
                       GROUP BY wRoomBookingRid
                     ),
                cteClient
                  AS ( SELECT   pd.wRoomBookingRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wName
                       FROM     ePassengerDetails pd
                                INNER JOIN cteClientMin AS cm ON pd.wRoomBookingRid = cm.wRoomBookingRid
                                                                 AND pd.wSeqNo = cm.wMinSeqNo
                                INNER JOIN mPerson p ON pd.wPersonRid = p.RowID
                     ),
                cteSMSSendToPeople
                    AS( SELECT top 1 a.wAgentCodeIn,
                                     wReqByName= CASE WHEN @pLangCd = 'en-gb' THEN u.wName ELSE u.wCName END,
                                     wServiceCounterTel=CASE WHEN ISNULL(u.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u.wPrivateTel, '') ELSE '' END
                          FROM       RollsMary.dbo.mAgent AS a
                                     INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
                                     INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
                                     INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
                                     INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
                                     INNER JOIN eBooking b ON b.wReqAgentCodeIn=a.wAgentCodeIn
                                     INNER JOIN eBookingRoom br ON br.wBookingRid = b.RowID
                          WHERE      a.wAgentType = 'GAMBLERS' AND d.wCode = 'DEVELOP' AND d.wUserLineGrp = '' AND br.RowID=@pBookingRoomRowID AND NULLIF(f.wYearMth, '') IS NULL AND NULLIF(l.wYearMth, '') IS NULL
                    )
            SELECT  bh.RowID ,
                    bh.wBookingRid ,
                    bh.wRequestRid ,
                    wUseTravelAgency = br.wUseAgencyAllotment,
                    br.wTravelAgencyRid ,
                    bh.wRoomInProgress ,
                    bh.wRoomCompleted ,
                    bh.wRoomNotArrange ,
                    bh.wRoomCancelled ,
                    bh.wRoomUnQualified ,
                    --bh.wQuantity ,
                    CAST(1 AS INT) AS wQuantity ,
                    bh.wRegion ,
                    bh.wIsAgentHotel ,
                    --bh.wStartDate ,
                    --bh.wEndDate ,
                    br.wStartDate ,
                    br.wEndtDate AS wEndDate ,
                    --bh.wDayOfStay ,
                    br.wDayOfStay ,
                    bh.wBedType ,
                    bh.wPaymentMethod ,
                    bh.wReceiptNo ,
                    bh.wRemark ,
                    br.wQuickCollectKey ,
                    br.wGetKeyPasscode ,
                    br.wCurrCode ,
                    br.wTotalAmount ,
                    hr.wName AS wRoomName ,
                    ( CASE WHEN br.wUseAgencyAllotment = 'Y' THEN h_ag.wName
                           ELSE h.wName
                      END ) AS wHotelName ,
                    b.wBookingType ,
                    b.wRefNo ,
                    b.GUID ,
                    b.wReqCounterRid ,
                    b.wDebitCounterRid ,
                    b.wReqCustomerRid ,
                    b.wDebitCustomerRid ,
                    b.wReqDepartment ,
                    b.wReqUserRid ,
                    CASE WHEN ISNULL(ss.wReqByName, '') <> '' THEN ss.wReqByName
                         WHEN b.wReqDepartment = 'DEVELOP' THEN (CASE WHEN @pLangCd = 'en-gb' THEN u_req.wName ELSE u_req.wCName END)
                         ELSE CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName ELSE u_crt.wCName
                    END
                    END AS wReqByName ,
                    b.wAsstBooker ,
                    b.wAssBookerTel ,
                    b.wDebitDt ,
                    b.wExpDt ,
                    b.wCancelDebitDt ,
                    b.wCancelReasonCd ,
                    b.wCancelBy ,
                    b.wCancelDt ,
                    b.wTravePkgRid ,
                    b.wReqAgentCodeIn ,
                    b.wCoordinator,
                    b.wUser,
                    b.wIsUser,
                    CASE WHEN @pLangCd = 'en-gb' THEN a_r.wEName
                         ELSE a_r.wCName
                    END AS wReqAgentName ,
                    a_r.wAgentCode_Display AS wReqAgentCode_Display ,
                    b.wDebitAgentCodeIn ,
                    a_d.wCName AS wDebitAgentCName ,
                    a_d.wEName AS wDebitAgentEName ,
                    a_d.wAgentCode_Display AS wDebitAgentCode_Display ,
                    b.wApprovalAgentCodeIn ,
                    a_a.wCName AS wApprovalCName ,
                    a_a.wEName AS wApprovalEName ,
                    a_a.wAgentCode_Display AS wApprovalAgentCode_Display ,
                    b.wCrtDt ,
                    b.wCrtBy ,
                    CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName
                         ELSE u_crt.wCName
                    END AS wCrtByName ,
                    b.wUpdDt ,
                    b.wUpdBy ,
                    u.wName AS wUpdByEName ,
                    u.wCName AS wUpdByCName ,
                    ISNULL(c.wName, '') AS wClientName ,
                    --scc.wTel AS wServiceCounterTel ,
                    ( CASE WHEN ISNULL(ss.wServiceCounterTel, '') <> '' THEN ss.wServiceCounterTel
                           WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName ,
                    h.wSmsRemark ,
                    ISNULL(cg.wTotalAmt, 0) AS wChargeAmount ,
                    ( ISNULL(hc.wAmountChange, 0) * -1 ) AS wAmountChange
            FROM    eBookingRoom br
                    INNER JOIN eBookingHotel bh ON br.wHotelBookingRid = bh.RowID                    
					--INNER JOIN eBooking b ON bh.wBookingRid = b.RowID
                    INNER JOIN eBooking b ON br.wBookingRid = b.RowID
                    LEFT JOIN dbo.eHotelChange hc ON hc.wRoomBookingRid = br.RowID
                                                     AND hc.wAction = 'RF'
                    LEFT JOIN mHotelRoom hr ON hr.RowID = br.wHotelRoomRid
                    LEFT JOIN mHotel h ON h.RowID = hr.wHotelRid
                    LEFT JOIN mHotel h_ag ON h_ag.RowID = br.wHotelRid
                    LEFT JOIN cteClient c ON br.RowID = c.wRoomBookingRid
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN cteAdditionExpensesData cg ON cg.wRoomBookingRid = br.RowID
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
                    LEFT JOIN cteSMSSendToPeople ss ON ss.wAgentCodeIn = b.wReqAgentCodeIn
            WHERE   br.RowID = @pBookingRoomRowID;
    END;