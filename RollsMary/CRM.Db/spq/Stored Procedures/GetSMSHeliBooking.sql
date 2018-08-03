
CREATE PROCEDURE [spq].[GetSMSHeliBooking]
    @pBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;              

        SET @pLangCd = LOWER(@pLangCd);  

		--Handling fee RowID in eExpenseSubtype
        DECLARE @sChangeTicketFeeRid AS BIGINT;
        DECLARE @sCancelTicketFeeRid AS BIGINT;        

        SELECT  @sChangeTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '031';

        SELECT  @sCancelTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '032';

        WITH    ctePassengerData
                  AS ( SELECT   CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wName
                       FROM     dbo.ePassengerDetails pd
                                LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
                       WHERE    pd.wBookingRid = @pBookingRid AND pd.wStatus='A'
                     ),
                cteAdditionExpensesData
                  AS ( SELECT   ae.wExpAmt ,
                                ae.wBookingRid ,
                                ae.wExpenseSubtype
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                                               AND aatl.wNonceToken = @pGuid
                                                                               AND ae.RowID = aatl.wRefRid
                                                                               AND ae.wBookingStatus = 'C'
                                                                               AND aatl.wActionType = 'I'
                     )
            SELECT  CAST(( CASE WHEN sc.wCode IN ( 'CR', 'FY-MFM' ) THEN 'SUNTRAVEL'
                                ELSE 'SUNGROUP'
                           END ) AS VARCHAR(30)) AS wHeaderType ,				--"碼頭服務部" 及 "中央訂務部"  --> 顯示 「太陽旅遊溫馨提示：」 ---> SUNTRAVEL  = CR, FY-MFM, AP-MFM (Not Sure)      tp.RowID ,
                    bh.RowID ,
                    bh.wBookingRid ,
                    bh.wTicketId ,
                    bh.wOrderNo ,
                    bh.wBookingLocation ,
                    bh.wUseBlackCardFlag ,
                    bh.wPaymentMethod ,
                    bh.wReceiptNo ,
                    bh.wRouteRid ,
                    bh.wDepartDt ,
                    bh.wUnitAmt ,
                    bh.wQuantity ,
                    bh.wCurrCode ,
                    bh.wExpAmt ,
                    bh.wTotalAmt ,
                    bh.wCost ,
                    bh.wAdditionalExp ,
                    bh.wBookingStatus ,
                    bh.wRemark ,
                    bh.wStatus ,
                    bh.wSeqNo ,
                    bh.wCrtDt ,
                    bh.wCrtBy ,
                    bh.wUpdDt ,
                    bh.wUpdBy ,
                    bh.wHandlingFee ,
                    r.wRouteFrom ,
                    r.wRouteTo ,
                    b.wBookingType ,
                    b.wRefNo ,
                    b.GUID ,
                    b.wReqCounterRid ,
                    b.wDebitCounterRid ,
                    b.wReqCustomerRid ,
                    b.wDebitCustomerRid ,
                    b.wReqDepartment ,
                    b.wReqUserRid ,
                    CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN @pLangCd = 'en-gb' THEN u_req.wName
                                                                     ELSE u_req.wCName
                                                                END
                         ELSE CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName
                                   ELSE u_crt.wCName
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
                    CASE WHEN @pLangCd = 'en-gb' THEN a_d.wEName
                         ELSE a_d.wCName
                    END AS wDebitAgentName ,
                    a_d.wAgentCode_Display AS wDebitAgentCode_Display ,
                    b.wApprovalAgentCodeIn ,
                    CASE WHEN @pLangCd = 'en-gb' THEN a_a.wEName
                         ELSE a_a.wCName
                    END AS wApprovalName ,
                    a_a.wAgentCode_Display AS wApprovalAgentCode_Display ,
                    b.wCrtDt ,
                    b.wCrtBy ,
                    CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName
                         ELSE u_crt.wCName
                    END AS wCrtByName ,
                    b.wUpdDt ,
                    b.wUpdBy ,
                    CASE WHEN @pLangCd = 'en-gb' THEN u.wName
                         ELSE u.wCName
                    END AS wUpdByName ,
                    STUFF(( SELECT  N'、' + ctePD.wName
                            FROM    ctePassengerData ctePD
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS wPassengerName ,
                    ae_cancel.wExpAmt AS wCancelHandlingFee ,
                    ae_change.wExpAmt AS wChangeHandlingFee ,
                    --scc.wTel AS wServiceCounterTel ,
                    ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    sc_debit.wSMSName AS wServiceCounterName
            FROM    dbo.eBookingHeli bh
                    LEFT JOIN CRM.dbo.eBooking b ON bh.wBookingRid = b.RowID
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mRoute r ON r.RowID = bh.wRouteRid
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN CRM.dbo.mServiceCounter sc_debit ON sc_debit.RowID = b.wDebitCounterRid
                    LEFT JOIN cteAdditionExpensesData ae_cancel ON ae_cancel.wExpenseSubtype = @sCancelTicketFeeRid
                                                                   AND ae_cancel.wBookingRid = @pBookingRid
                    LEFT JOIN cteAdditionExpensesData ae_change ON ae_change.wExpenseSubtype = @sChangeTicketFeeRid
                                                                   AND ae_change.wBookingRid = @pBookingRid
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
            WHERE   b.RowID = @pBookingRid;
    END;