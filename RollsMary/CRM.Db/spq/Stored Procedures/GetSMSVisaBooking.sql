CREATE PROCEDURE [spq].[GetSMSVisaBooking]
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
            SELECT  bv.RowId ,
                    bv.wBookingRid ,
                    bv.wOrderNo ,
                    bv.wApplyDt ,
                    bv.wPlaceOfIssue ,
                    bv.wCurrCode ,
                    bv.wPaymentMethod ,
                    bv.wExpAmt ,
                    ISNULL(PSDAMT.wAmount, 0) AS wTotalAmt ,
                    bv.wBookingStatus ,
                    bv.wCrtBy ,
                    bv.wCrtDt ,
                    bv.wUpdBy ,
                    bv.wUpdDt ,
                    bv.wReceiptNo ,
                    b.wBookingType ,
                    b.wRefNo ,
                    b.GUID ,
                    b.wReqCounterRid ,
                    CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN @pLangCd = 'en-gb' THEN u_req.wName
                                                                     ELSE u_req.wCName
                                                                END
                         ELSE CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName
                                   ELSE u_crt.wCName
                              END
                    END AS wReqByName ,
                    b.wDebitCounterRid ,
                    b.wReqCustomerRid ,
                    b.wDebitCustomerRid ,
                    b.wReqDepartment ,
                    b.wReqUserRid ,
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
                    vc.wTicCollPoint ,
                    tcp.wName AS wTicketCollectionPointName ,
					tcp.wAddress AS wTicketCollectionPointAddress ,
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
                          ), 1, 1, '') AS wClientName ,
                    --scc.wTel AS wServiceCounterTel ,
                    ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName
            FROM    dbo.eBookingVisa bv
                    LEFT JOIN CRM.dbo.eBooking b ON bv.wBookingRid = b.RowID
                    LEFT JOIN ( SELECT  wBookingRid ,
                                        SUM(wAmount) AS wAmount ,
                                        SUM(wCost) AS wCost
                                FROM    dbo.ePassengerDetails (NOLOCK)
                                WHERE   wStatus = 'A'
                                        AND wPassengerBookingStatus IN ( 'P', 'C', 'RF' )
                                GROUP BY wBookingRid
                              ) PSDAMT ON PSDAMT.wBookingRid = bv.wBookingRid
                    LEFT JOIN CRM.dbo.eVisaCollection vc ON vc.wBookingRid = bv.wBookingRid
                    LEFT JOIN CRM.dbo.mTicketCollectionPoint tcp ON tcp.wCode = vc.wTicCollPoint
                                                                    AND tcp.wStatus = 'A'
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
            WHERE   b.RowID = @pBookingRid;
    END;