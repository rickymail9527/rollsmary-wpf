CREATE PROCEDURE [spq].[GetSMSAirTicketBooking]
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
        DECLARE @sWaitTicketFeeRid AS BIGINT;

        SELECT  @sChangeTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '061';

        SELECT  @sCancelTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '062';

        SELECT  @sWaitTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '066';

        WITH    ctePassengerData
                  AS ( SELECT   CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wName ,
                                pd.wClientTicketNo
                       FROM     dbo.ePassengerDetails pd
                                LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
                       WHERE    pd.wBookingRid = @pBookingRid AND pd.wStatus='A'
                     ),
                cteAdditionExpensesData
                  AS ( SELECT   ae.wCurrcode ,
                                ae.wExpAmt ,
                                ae.wBookingRid ,
                                ae.wExpenseSubtype
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                                               AND aatl.wNonceToken = @pGuid
                                                                               AND ae.RowID = aatl.wRefRid
                                                                               AND ae.wBookingStatus = 'C'
                                                                               AND aatl.wActionType = 'I'
                     )
            SELECT  bat.wBookingRid ,
                    bat.wSeqNo ,
                    bat.wOrderNo ,
                    bat.wFlightType AS wBookingFlightType ,
                    wTravelAgency = CAST('' AS VARCHAR(10)) , --bat.wTravelAgency ,
                    bat.wExpiryDt AS wExpiryDate ,
                    bat.wQuantity ,
                    bat.wExpAmt ,
                    bat.wTotalAmt ,
                    bat.wTotalCost ,
                    bat.wIsRefund ,
                    bat.wChangeTicket ,
                    bat.wPaymentMethod ,
                    bat.wReceiptNo ,
                    bat.wCurrCode ,
                    bat.wAdditionalExp ,
                    bat.wRemark ,
                    bat.wBookingStatus ,
                    atrd.wDepartureTerminal ,
                    CASE WHEN @pLangCd = 'en-gb' THEN a_dep.wEName
                         ELSE a_dep.wCName
                    END AS wDepartureCityName ,
                    a_dep.wCity AS wDepartureCityCode ,
                    atrd.wArrivalTerminal ,
                    CASE WHEN @pLangCd = 'en-gb' THEN a_arr.wEName
                         ELSE a_arr.wCName
                    END AS wArrivalCityName ,
                    a_arr.wCity AS wArrivalCityCode ,
                    atrd.wClassCd ,
                    atrd.wPNRNo ,
                    atrd.wLine ,
                    atrd.wFlightType ,
                    atrd.wAirline , --atrd.wAirlineId ,
                    atrd.wClassCd ,
                    atrd.wIsReturn ,
                    atrd.wDepartFlightNo ,
                    atrd.wTakeOffDt AS wTakeOffDateTime ,
                    atrd.wArrivalDt AS wArrivalDateTime ,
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
                    tc.wTicCollPoint ,
                    tcp.wName AS wTicketCollectionPointName ,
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
                    STUFF(( SELECT  ',' + ctePD.wName
                            FROM    ctePassengerData ctePD
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS wPassengerName ,
                    STUFF(( SELECT  ',' + ctePD.wClientTicketNo
                            FROM    ctePassengerData ctePD
                          FOR
                            XML PATH('')
                          ), 1, 1, '') AS wPassengerTicketNo ,
                    ae_cancel.wExpAmt AS wCancelHandlingFee ,
                    ae_change.wExpAmt AS wChangeHandlingFee ,
                    ae_wait.wExpAmt AS wWaitHandlingFee ,
                    ( CASE WHEN b.wReqDepartment = 'DEVELOP' THEN CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                                                       ELSE ''
                                                                  END
                           ELSE scc.wTel
                      END ) AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName
            FROM    dbo.eBookingAirTicket bat
                    LEFT JOIN CRM.dbo.eBooking b ON bat.wBookingRid = b.RowID
                    INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON bat.RowID = atrd.wTypeRid AND atrd.wType = 'AIRTICKET' AND atrd.wStatus = 'A'
					--LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirport
					--LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirport
                    LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirportRid
                    LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirportRid
                    LEFT JOIN CRM.dbo.eBookingCheckInService cis ON cis.RowId = b.RowID
                    LEFT JOIN CRM.dbo.eTicketCollection tc ON tc.wBookingRid = cis.wBookingRid
                    LEFT JOIN CRM.dbo.mTicketCollectionPoint tcp ON tcp.wCode = tc.wTicCollPoint
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mUsr u_req ON u_req.RowID = b.wReqUserRid
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN cteAdditionExpensesData ae_cancel ON ae_cancel.wExpenseSubtype = @sCancelTicketFeeRid
                                                                   AND ae_cancel.wBookingRid = @pBookingRid
                    LEFT JOIN cteAdditionExpensesData ae_change ON ae_change.wExpenseSubtype = @sChangeTicketFeeRid
                                                                   AND ae_change.wBookingRid = @pBookingRid
                    LEFT JOIN cteAdditionExpensesData ae_wait ON ae_wait.wExpenseSubtype = @sWaitTicketFeeRid
                                                                 AND ae_wait.wBookingRid = @pBookingRid
            WHERE   b.RowID = @pBookingRid;
    END;