CREATE PROCEDURE [spq].[GetSMSAirTicketStandby]
    @pPassengerBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sBookingRid BIGINT;
		
        SELECT  @sBookingRid = wBookingRid
        FROM    dbo.ePassengerDetails
        WHERE   RowID = @pPassengerBookingRid;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;    
		
        SET @pLangCd = LOWER(@pLangCd);  

		--Handling fee RowID in eExpenseSubtype
        DECLARE @sChangeTicketFeeRid AS BIGINT;
        DECLARE @sCancelTicketFeeRid AS BIGINT;
        DECLARE @sWaitTicketFeeRid AS BIGINT;

        SELECT  @sChangeTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '10061';

        SELECT  @sCancelTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '10062';

        SELECT  @sWaitTicketFeeRid = RowID
        FROM    dbo.mExpenseSubtype
        WHERE   wCode = '10066';

        WITH    cteAdditionExpensesData
                  AS ( SELECT   ae.wExpAmt ,
                                ae.wBookingRid ,
                                ae.wExpenseType
                       FROM     dbo.eAdditionalExpense ae
                                INNER JOIN dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                              AND aatl.wNonceToken = @pGuid
                                                              AND ae.wBookingStatus = 'A'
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
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wClassCd
                         ELSE atrd_pax.wClassCd
                    END AS wClassCd ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wPNRNo
                         ELSE atrd_pax.wPNRNo
                    END AS wPNRNo ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wLine
                         ELSE atrd_pax.wLine
                    END AS wLine ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wFlightType
                         ELSE atrd_pax.wFlightType
                    END AS wFlightType ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wAirline
                         ELSE atrd_pax.wAirline
                    END AS wAirline ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wIsReturn
                         ELSE atrd_pax.wIsReturn
                    END AS wIsReturn ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wDepartFlightNo
                         ELSE atrd_pax.wDepartFlightNo
                    END AS wDepartFlightNo ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wTakeOffDt
                         ELSE atrd_pax.wTakeOffDt
                    END AS wTakeOffDateTime ,
                    CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wArrivalDt
                         ELSE atrd_pax.wArrivalDt
                    END AS wArrivalDateTime ,
                    b.wBookingType ,
                    b.wRefNo ,
                    b.GUID ,
                    b.wReqCounterRid ,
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
                    CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                         ELSE p.wCName
                    END AS wPassengerName ,
                    pd.wClientTicketNo AS wPassengerTicketNo ,
                    ae_cancel.wExpAmt AS wCancelHandlingFee ,
                    ae_change.wExpAmt AS wChangeHandlingFee ,
                    ae_wait.wExpAmt AS wWaitHandlingFee ,
                    scc.wTel AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName
            FROM    dbo.eBookingAirTicket bat
                    LEFT JOIN CRM.dbo.eBooking b ON bat.wBookingRid = b.RowID
                    INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON bat.RowID = atrd.wTypeRid
                                                              AND atrd.wType = 'AIRTICKET'
                                                              AND atrd.wStatus = 'A'
                    INNER JOIN CRM.dbo.ePassengerDetails pd ON pd.wBookingRid = b.RowID
                    LEFT JOIN CRM.dbo.eAirTicketRouteDtl atrd_pax ON atrd_pax.wType = 'PASSENGER'
                                                              AND atrd_pax.wLine = atrd.wLine
                                                              AND atrd_pax.wTypeRid = @pPassengerBookingRid
                                                              AND atrd_pax.wStatus = 'A'
                    LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirportRid
                    LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirportRid
                    LEFT JOIN CRM.dbo.eBookingCheckInService cis ON cis.RowId = b.RowID
                    LEFT JOIN CRM.dbo.eTicketCollection tc ON tc.wBookingRid = cis.wBookingRid
                    LEFT JOIN CRM.dbo.mTicketCollectionPoint tcp ON tcp.wCode = tc.wTicCollPoint
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                              AND scc.wContactType = 'CSSMS'
                    LEFT JOIN cteAdditionExpensesData ae_cancel ON ae_cancel.wExpenseType = @sCancelTicketFeeRid
                                                              AND ae_cancel.wBookingRid = @sBookingRid
                    LEFT JOIN cteAdditionExpensesData ae_change ON ae_change.wExpenseType = @sChangeTicketFeeRid
                                                              AND ae_change.wBookingRid = @sBookingRid
                    LEFT JOIN cteAdditionExpensesData ae_wait ON ae_wait.wExpenseType = @sWaitTicketFeeRid
                                                              AND ae_wait.wBookingRid = @sBookingRid
                    LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
            WHERE   pd.RowID = @pPassengerBookingRid;
    END;