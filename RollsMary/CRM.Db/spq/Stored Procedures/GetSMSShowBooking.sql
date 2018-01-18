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
       
        SELECT  bs.RowID ,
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
				mtc.wName as wTicCollPointName ,
                tc.wIsCollected ,
                tc.wCollDate ,
                tc.wCollStaff ,
                tc.wCollRemark ,
                tc.wSeqNo ,
                stp.wTicketType as wTicketPriceTypeName,
				bst.wQuantity AS wShowTicketQuantity ,                
				stp.wTicketType ,
                tp.wClassCd ,
                scc.wTel AS wServiceCounterTel,
				sc_debit.wSMSName AS wServiceCounterName,
				s.wShowCatCode,
				s.wPerformanceArea,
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
                LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid AND sc.wStatus = 'A'
		        LEFT JOIN CRM.dbo.mServiceCounterContact scc ON scc.wSeriverCounterRid =sc.RowID  AND scc.wContactType = 'CSSMS'
				LEFT JOIN CRM.dbo.mServiceCounter sc_debit ON sc_debit.RowID = b.wDebitCounterRid
				LEFT JOIN CRM.dbo.mTicketCollectionPoint mtc on mtc.wCode =tc.wTicCollPoint
        WHERE   b.RowID = @pBookingRid;
    END;