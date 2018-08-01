CREATE PROCEDURE [spq].[GetSMSCheckInBooking]
    @pBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;     
			
        SET @pLangCd = LOWER(@pLangCd); 

        WITH    ctePassengerData
                  AS ( SELECT   CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wName
                       FROM     dbo.ePassengerDetails pd
                                LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
                       WHERE    pd.wBookingRid = @pBookingRid AND pd.wStatus='A'
                     )
            SELECT  cis.RowId ,
                    cis.wBookingRid ,
                    cis.wDepartDt ,
                    cis.wExpAmt ,
                    cis.wTotalAmt ,
                    cis.wPaymentMethod ,
                    cis.wReceiptNo ,
                    cis.wCurrCode ,
                    cis.wExtraFee ,
                    cis.wRemark ,
                    cis.wBookingStatus ,
                    cis.wTicketCollectionRid ,
                    cis.wBookingDateRid ,
                    cis.wServiceCounterRid ,
                    cis.wArrivalTimeToG15nG16 ,
                    sc_ci.wCode AS wCheckInServiceCounterCode ,
                    sc_ci.wSMSName AS wCheckInServiceCounterName ,
                    cis.wOrderNo ,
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
                    --scc.wTel AS wServiceCounterTel ,
                    ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName ,
                    etc.wTicCollPoint ,
                    etc.wCollDate ,
                    mtc.wName AS wTicCollPointName ,
                    mtc.wAddress AS wTicCollPointAddress
            FROM    dbo.eBookingCheckInService cis
                    LEFT JOIN CRM.dbo.eBooking b ON cis.wBookingRid = b.RowID
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN CRM.dbo.mServiceCounter sc_ci ON sc_ci.RowID = cis.wServiceCounterRid
                                                               AND sc_ci.wStatus = 'A'
                    LEFT JOIN CRM.dbo.eTicketCollection etc ON etc.wBookingRid = cis.wBookingRid
                    LEFT JOIN CRM.dbo.mTicketCollectionPoint mtc ON mtc.wCode = etc.wTicCollPoint
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
            WHERE   b.RowID = @pBookingRid;
    END;