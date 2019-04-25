CREATE PROCEDURE [spq].[GetSMSTravelPackageBooking]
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
                tp.wBookingRid ,
                tp.wStartDt ,
                tp.wEndDt ,
                tp.wDeptCd ,
                tp.wDestCd ,
                tp.wPkgTypeCd ,
                tp.wTravelPkgTypeRid ,
                tpt.wName AS wTravelPackageName ,
                tp.wPaymentMethod ,
                tp.wCurrCode ,
                tp.wExpAmt ,
                tp.wTotalAmt ,
                tp.wTotalCost ,
                tp.wRemark ,
                tp.wBookingStatus ,
                tp.wReceiptNo ,
                tp.wSeqNo ,
                tp.wStatus ,
                tp.wTravelAgencyRid ,
                b.wBookingType ,
                b.wRefNo ,
                b.GUID ,
                b.wReqCounterRid ,
                b.wDebitCounterRid ,
                b.wReqAgentCodeIn ,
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
                b.wCrtDt ,
                b.wCrtBy ,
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
                CASE WHEN @pLangCd = 'en-gb' THEN u_crt.wName
                     ELSE u_crt.wCName
                END AS wCrtByName ,
                b.wUpdDt ,
                b.wUpdBy ,
                CASE WHEN @pLangCd = 'en-gb' THEN u.wName
                     ELSE u.wCName
                END AS wUpdByName ,
                --scc.wTel AS wServiceCounterTel ,
                ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                   ELSE ''
                                                              END
                       ELSE scc.wTel
                  END ) AS wServiceCounterTel ,
                sc_debit.wSMSName AS wServiceCounterName
        FROM    dbo.eBookingTravelPackage tp
                INNER JOIN CRM.dbo.eBooking b ON tp.wBookingRid = b.RowID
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
                LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
                LEFT JOIN CRM.dbo.mTravelPackageType tpt ON tpt.RowID = tp.wTravelPkgTypeRid
        WHERE   tp.wPkgTypeCd = 'PACKAGE'
                AND b.RowID = @pBookingRid;
    END;