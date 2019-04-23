CREATE PROCEDURE [spq].[GetSMSAdditionalExpensesBooking]
    @pBookingRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;    
		
        IF ( @pBookingRid = -1 )
            BEGIN
                SELECT TOP 1
                       -- @pBookingRid = ae.wBookingRid
                        @pBookingRid = ae.wBookingRefRid
                FROM    CRM.dbo.eAdditionalExpense ae
                        INNER JOIN CRM.dbo.eActionAffectedTableLog aatl ON aatl.wRefTableName = 'eAdditionalExpense'
                                                                           AND aatl.wNonceToken = @pGuid
                                                                           AND aatl.wRefRid = ae.RowID;
                                                                           
            END;
        

        SET @pLangCd = LOWER(ISNULL(@pLangCd, ''));  

        DECLARE @sGuidRelatedBookingRid AS BIGINT;      
      
        SELECT  ae.RowID ,
                ae.wOrderNo ,
                ae.wBookingRid ,
                ae.wRoomBookingRid ,
                ae.wExpenseType ,
                et.wCode AS wExpenseTypeCode ,
                et.wName AS wExpenseTypeName ,
                ae.wExpenseSubtype ,
                est.wName AS wExpenseSubtypeName ,
                ae.wPaymentMethod ,
                ae.wReceiptNo ,
                ae.wExpAmt ,
                ae.wTotalAmt ,
                ae.wCost ,
                ae.wCurrcode ,
                ae.wIsUseBlackCard ,
                ae.wRemark ,
                ae.wBookingStatus ,
                ae.wBookingRefRid ,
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
                ISNULL(rs.wName, ISNULL(s.wName, '')) AS wShopName ,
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
        FROM    dbo.eAdditionalExpense ae
                INNER JOIN dbo.mExpenseType et ON et.RowID = ae.wExpenseType
                LEFT JOIN dbo.mExpenseSubtype est ON est.RowID = ae.wExpenseSubtype
                LEFT JOIN dbo.eBooking b ON ae.wBookingRefRid = b.RowID
                LEFT JOIN dbo.mRestaurant rs ON rs.RowID = ae.wRestaurantRid
                LEFT JOIN dbo.mSpa s ON s.RowID = ae.wSpaRid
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
        WHERE   ae.wBookingRefRid = @pBookingRid;
        --WHERE   ae.wBookingRid = @pBookingRid;
    END;