CREATE PROCEDURE [spq].[GetSMSShowBooking]
    @pBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pLangCd = LOWER(@pLangCd);  
       
        SELECT  CAST(( CASE WHEN sc.wCode IN ( 'CR', 'FY-MFM' ) THEN 'SUNTRAVEL'
                            ELSE 'SUNGROUP'
                       END ) AS VARCHAR(30)) AS wHeaderType ,				--"碼頭服務部" 及 "中央訂務部"  --> 顯示 「太陽旅遊溫馨提示：」 ---> SUNTRAVEL  = CR, FY-MFM, AP-MFM (Not Sure)      tp.RowID ,
                bs.RowID ,
                bs.wBookingRid ,
                bs.wShowRid ,
                bs.wOrderNo ,
                bs.wTravelAgencyRid ,
                bs.wSupplier ,
                bs.wShowDt ,
                bs.wCurrCode ,
                bs.wTotalAmt ,
                bs.wExpenseAmt ,
                bs.wTotalCost ,
                bs.wPaymentMethod ,
                bs.wUseBlackCard ,
                bs.wRemark ,
                bs.wStatus ,
                bs.wBookingStatus ,
                bs.wTotalQuantity ,
                bs.wReceiptNo ,
                bs.wHaveTicket ,
                bs.wOtherName ,
                s.wName AS wShowName ,
                s.wVenue ,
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
                tc.wTicCollPoint ,
                mtc.wName AS wTicCollPointName ,
				mtc.wAddress AS wTicCollPointAddress ,
                tc.wIsCollected ,
                tc.wCollDate ,
                tc.wCollStaff ,
                tc.wCollRemark ,
                tc.wSeqNo ,
                stp.wTicketType AS wTicketPriceTypeName ,
                bst.wQuantity AS wShowTicketQuantity ,
                stp.wTicketType ,
                tp.wClassCd ,
                --scc.wTel AS wServiceCounterTel ,
                ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                   ELSE ''
                                                              END
                       ELSE scc.wTel
                  END ) AS wServiceCounterTel ,
                sc_debit.wSMSName AS wServiceCounterName ,
                s.wShowCatCode ,
                s.wPerformanceArea ,
                s.wIsFullDay
        FROM    dbo.eBookingShow bs
                INNER JOIN CRM.dbo.eBooking b ON bs.wBookingRid = b.RowID
                INNER JOIN dbo.mShow s ON s.RowID = bs.wShowRid
                LEFT JOIN CRM.dbo.eTicketCollection tc ON tc.wBookingRid = bs.wBookingRid
                LEFT JOIN CRM.dbo.eBookingShowTicket bst ON bst.wBookingShowRid = bs.RowID
                LEFT JOIN CRM.dbo.mShowTicketPrice stp ON stp.RowID = bst.wShowTicketPriceRid
                LEFT JOIN CRM.dbo.eTicketPricing tp ON tp.RowID = bst.wShowTicketPriceRid
                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                        AND sc.wStatus = 'A'
                LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                AND scc.wContactType = 'CSSMS'
                LEFT JOIN CRM.dbo.mServiceCounter sc_debit ON sc_debit.RowID = b.wDebitCounterRid
                LEFT JOIN CRM.dbo.mTicketCollectionPoint mtc ON mtc.wCode = tc.wTicCollPoint
                LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
        WHERE   b.RowID = @pBookingRid;
    END;