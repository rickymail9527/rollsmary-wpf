CREATE PROCEDURE [spq].[GetSMSAirTicketChange]
/*
declare @pBookingRid bigint,
			@pChangeActionXML XML,
			@pGuid VARCHAR(50),
			@pLangCd VARCHAR(30)
	set @pChangeActionXML=N'<DataSet><Record RowID="10000000010665" wChangeActionType="CO"/>
								<Record RowID="10000000010666" wChangeActionType="CO"/>
							</DataSet>'
	set @pBookingRid =10000000011562
	set @pGuid ='6ae7c30d-abeb-495d-a2e6-e934b065759c'
	exec  [spq].[GetSMSAirTicketChange] @pBookingRid , @pChangeActionXML, @pGuid , @pLangCd


*/  @pBookingRid BIGINT ,
    @pChangeActionXML XML ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sDocHandle INT;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;    
		
        SET @pLangCd = LOWER(@pLangCd);  
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pChangeActionXML;
		
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_ChangeActionList
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT ,
				wChangeActionType VARCHAR(30)
			);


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


        WITH    cteAdditionExpensesData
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
                     ),
                cteRtnList
                  AS ( SELECT   bat.wBookingRid ,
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
                                CASE WHEN atrd_pax.RowID IS NULL THEN ( CASE WHEN @pLangCd = 'en-gb' THEN a_dep.wEName
                                                                             ELSE a_dep.wCName
                                                                        END )
                                     ELSE ( CASE WHEN @pLangCd = 'en-gb' THEN a_dep_pax.wEName
                                                 ELSE a_dep_pax.wCName
                                            END )
                                END AS wDepartureCityName ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN a_dep.wCity
                                     ELSE a_dep_pax.wCity
                                END AS wDepartureCityCode ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN ( CASE WHEN @pLangCd = 'en-gb' THEN a_arr.wEName
                                                                             ELSE a_arr.wCName
                                                                        END )
                                     ELSE ( CASE WHEN @pLangCd = 'en-gb' THEN a_arr_pax.wEName
                                                 ELSE a_arr_pax.wCName
                                            END )
                                END AS wArrivalCityName ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN a_arr.wCity
                                     ELSE a_arr_pax.wCity
                                END AS wArrivalCityCode ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wDepartureAirportRid
                                     ELSE atrd_pax.wDepartureAirportRid
                                END AS wDepartureAirportRid ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wArrivalAirportRid
                                     ELSE atrd_pax.wArrivalAirportRid
                                END AS wArrivalAirportRid ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wDepartureTerminal
                                     ELSE atrd_pax.wDepartureTerminal
                                END AS wDepartureTerminal ,
                                CASE WHEN atrd_pax.RowID IS NULL THEN atrd.wArrivalTerminal
                                     ELSE atrd_pax.wArrivalTerminal
                                END AS wArrivalTerminal ,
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
                                atrd_pax.wIsWaiting ,
                                b.wBookingType ,
                                b.wRefNo ,
                                b.GUID ,
                                b.wReqCounterRid ,
                                b.wDebitCounterRid ,
                                b.wReqCustomerRid ,
                                b.wDebitCustomerRid ,
                                b.wReqDepartment ,
                                b.wReqUserRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN u_req.wName
                                     ELSE u_req.wCName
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
                                CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wPassengerName ,
                                pd.RowID AS wPassengerBookingRid ,
                                pd.wClientTicketNo AS wPassengerTicketNo ,
                                pd.wAmount ,
                                ae_cancel.wCurrcode wCancelHandlingFeeCurrCode ,
                                ae_cancel.wExpAmt AS wCancelHandlingFee ,
                                ae_change.wCurrcode wChangeHandlingFeeCurrCode ,
                                ae_change.wExpAmt AS wChangeHandlingFee ,
                                ae_wait.wCurrcode wWaitHandlingFeeCurrCode ,
                                ae_wait.wExpAmt AS wWaitHandlingFee ,
                                --scc.wTel AS wServiceCounterTel ,
                                ( CASE WHEN ISNULL(u_req.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u_req.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u_req.wPrivateTel, '')
                                       ELSE scc.wTel
                                  END ) AS wServiceCounterTel ,
                                sc.wSMSName AS wServiceCounterName ,
                                chg.wChangeActionType
								-- dbmtl
								--CAST('CO' AS VARCHAR(30)) AS wChangeActionType
                       FROM     dbo.eBookingAirTicket bat
                                LEFT JOIN CRM.dbo.eBooking b ON bat.wBookingRid = b.RowID
                                INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON bat.RowID = atrd.wTypeRid
                                                                              AND atrd.wType = 'AIRTICKET'
                                                                              AND atrd.wStatus = 'A'
                                INNER JOIN CRM.dbo.ePassengerDetails pd ON pd.wBookingRid = b.RowID
                                INNER JOIN #sDataSet_ChangeActionList chg ON chg.RowID = pd.RowID
                                LEFT JOIN CRM.dbo.eAirTicketRouteDtl atrd_pax ON atrd_pax.wType = 'PASSENGER'
                                                                                 AND atrd_pax.wLine = atrd.wLine
                                                                                 AND atrd_pax.wTypeRid = pd.RowID
                                                                                 AND atrd_pax.wStatus='A'
                                LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirportRid
                                LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirportRid
                                LEFT JOIN mAirport a_dep_pax ON a_dep_pax.RowID = atrd_pax.wDepartureAirportRid
                                LEFT JOIN mAirport a_arr_pax ON a_arr_pax.RowID = atrd_pax.wArrivalAirportRid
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
                                LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
                     ),
                cteCheckCommonRoute
                  AS ( SELECT   e.wBookingRid ,
                                e.wLine ,
                                e.wDepartureAirportRid ,
                                e.wArrivalAirportRid ,
                                e.wTakeOffDateTime ,
                                e.wClassCd ,
                                e.wDepartFlightNo ,
                                e.wDepartureTerminal ,
                                e.wExpiryDate,
								e.wIsWaiting
                       FROM     cteRtnList e
                       GROUP BY e.wBookingRid ,
                                e.wLine ,
                                e.wDepartureAirportRid ,
                                e.wArrivalAirportRid ,
                                e.wTakeOffDateTime ,
                                e.wClassCd ,
                                e.wDepartFlightNo ,
                                e.wDepartureTerminal ,
                                e.wExpiryDate,
								e.wIsWaiting
                     ),
                cteIsCommonRoute
                  AS ( SELECT   e.wBookingRid ,
                                COUNT(*) AS wCount
                       FROM     cteCheckCommonRoute e
                       GROUP BY e.wBookingRid
                     )
            SELECT  rtn.* ,
                    ( CASE WHEN c.wCount > 1 THEN 'N'
                           ELSE 'Y'
                      END ) AS wIsCommonRoute
            FROM    cteRtnList rtn
                    LEFT JOIN cteIsCommonRoute c ON rtn.wBookingRid = c.wBookingRid;

        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_ChangeActionList') IS NOT NULL
            DROP TABLE #sDataSet_ChangeActionList;
		
    END;