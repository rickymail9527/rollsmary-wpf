SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

create PROCEDURE [test].[GetSMSAirTicketBooking_Reminder]
	/*
		EXEC spq.GetSMSAirTicketBooking_Reminder '9500020535', '<DataSet><Record wBookingRid="19000000010300"/><Record wBookingRid="19000000010326"/><Record wBookingRid="19000000010329"/><Record wBookingRid="19000000010342"/><Record wBookingRid="19000000010343"/><Record wBookingRid="19000000010346"/><Record wBookingRid="19000000010348"/></DataSet>', '', 'zh-TW'
		
	*/
    @pAgentCodeIn VARCHAR(14) ,
    @pBookingRidXML XML ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;    
		
        SET @pLangCd = LOWER(@pLangCd);  

        DECLARE @sDocHandle INT;

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pBookingRidXML;    
        SELECT  *
        INTO    #sData_BookingRid
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (wBookingRid BIGINT); 

		;
        WITH    ctePassengerData
                  AS ( SELECT   pd.wBookingRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN p.wEName
                                     ELSE p.wCName
                                END AS wName ,
                                pd.wClientTicketNo
                       FROM     dbo.ePassengerDetails pd
                                INNER JOIN #sData_BookingRid bk ON bk.wBookingRid = pd.wBookingRid
                                LEFT JOIN mPerson p ON p.RowID = pd.wPersonRid
                     )
            SELECT  bat.wBookingRid ,
                    bat.wSeqNo ,
                    bat.wOrderNo ,
                    bat.wFlightType AS wBookingFlightType ,
				   -- wTravelAgency = CAST('' AS VARCHAR(10)) , --bat.wTravelAgency ,
                    bat.wExpiryDt AS wExpiryDate ,
				  --  bat.wQuantity ,
				  --  bat.wExpAmt ,
				  --  bat.wTotalAmt ,
				  --  bat.wTotalCost ,
				  --  bat.wIsRefund ,
				  --  bat.wChangeTicket ,
				  --  bat.wPaymentMethod ,
				  --  bat.wReceiptNo ,
				  --  bat.wCurrCode ,
				  --  bat.wAdditionalExp ,
				  --  bat.wRemark ,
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
                    b.wAsstBooker ,
                    b.wAssBookerTel ,
				 --   b.wDebitDt ,
				 --   b.wExpDt ,
				 --   b.wCancelDebitDt ,
				--    b.wCancelReasonCd ,
				--    b.wCancelBy ,
				--    b.wCancelDt ,
				--    b.wTravePkgRid ,
                    b.wReqAgentCodeIn ,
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
				--    tc.wTicCollPoint ,
				--    tcp.wName AS wTicketCollectionPointName ,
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
                    ISNULL(STUFF(( SELECT   ',' + ctePD.wName
                                 FOR
                                   XML PATH('')
                                 ), 1, 1, ''), '') AS wPassengerName ,
                    ISNULL(STUFF(( SELECT   ',' + ctePD.wClientTicketNo
                                 FOR
                                   XML PATH('')
                                 ), 1, 1, ''), '') AS wPassengerTicketNo ,
                    scc.wTel AS wServiceCounterTel ,
                    sc.wSMSName AS wServiceCounterName
            FROM    dbo.eBookingAirTicket bat
                    INNER JOIN #sData_BookingRid bk ON bk.wBookingRid = bat.wBookingRid
                    LEFT JOIN CRM.dbo.eBooking b ON bat.wBookingRid = b.RowID
                    INNER JOIN CRM.dbo.eAirTicketRouteDtl atrd ON bat.RowID = atrd.wTypeRid
                                                                  AND atrd.wType = 'AIRTICKET'
					--LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirport
					--LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirport
                    LEFT JOIN mAirport a_dep ON a_dep.RowID = atrd.wDepartureAirportRid
                    LEFT JOIN mAirport a_arr ON a_arr.RowID = atrd.wArrivalAirportRid
				 --   LEFT JOIN CRM.dbo.eBookingCheckInService cis ON cis.RowId = b.RowID
				 --   LEFT JOIN CRM.dbo.eTicketCollection tc ON tc.wBookingRid = cis.wBookingRid
				  --  LEFT JOIN CRM.dbo.mTicketCollectionPoint tcp ON tcp.wCode = tc.wTicCollPoint
                    LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = b.wUpdBy
                    LEFT JOIN RollsMary.dbo.mUsr u_crt ON u_crt.RowID = b.wCrtBy
                    LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = b.wReqAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_d ON a_d.wAgentCodeIn = b.wDebitAgentCodeIn
                    LEFT JOIN RollsMary.dbo.mAgent a_a ON a_a.wAgentCodeIn = b.wApprovalAgentCodeIn
                    LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                                                            AND sc.wStatus = 'A'
                    LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid = sc.RowID
                                                                    AND scc.wContactType = 'CSSMS'
                    LEFT JOIN ctePassengerData ctePD ON ctePD.wBookingRid = bat.wBookingRid
            WHERE   b.wApprovalAgentCodeIn = @pAgentCodeIn;
		
        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sData_BookingRid') IS NOT NULL
            DROP TABLE #sData_BookingRid;
    END;



GO
