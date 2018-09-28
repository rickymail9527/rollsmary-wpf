CREATE PROCEDURE [spq].[GetSMSRestaurantBooking]
    @pBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;      

        SET @pLangCd = LOWER(@pLangCd);

        SELECT  br.RowID ,
                br.wBookingRid ,
                br.wRestaurantRid ,
                br.wNoOfPpl ,
                br.wBookingDt ,
                br.wDiningArea ,
                br.wIsMinCharge ,
                br.wMinCharge ,
                br.wReserveName ,
                br.wReservePhoneNo ,
                br.wRemark ,
                br.wBookingStatus ,
                rs.wName ,
                rs.wCuisine ,
                rs.wLevel ,
                rs.wPhone ,
                rs.wHotelRid ,
                rs.wAddress ,
                rs.wWorkHours ,
                rs.wRegion ,
                rs.wNoOfSeat ,
                rs.wIsSign ,
                rs.wIsBtm ,
                rs.wMenu ,
                rs.wDressRequire ,
                b.wBookingType ,
                b.wRefNo ,
                b.GUID ,
                b.wReqCounterRid ,
                b.wDebitCounterRid ,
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
        FROM    dbo.eBookingRestaurant br
                LEFT JOIN CRM.dbo.mRestaurant rs ON br.wRestaurantRid = rs.RowID
                LEFT JOIN CRM.dbo.eBooking b ON br.wBookingRid = b.RowID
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
        WHERE   b.RowID = @pBookingRid;
    END;