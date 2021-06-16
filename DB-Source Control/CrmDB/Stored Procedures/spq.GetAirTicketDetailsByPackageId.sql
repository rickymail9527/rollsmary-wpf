SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAirTicketDetailsByPackageId]
    (
      @pBookingStatus VARCHAR(5) ,
      @pPackageId BIGINT ,
      @pTravelPackageStatus VARCHAR(3) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  

	-- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT   ebat.RowID ,
                                ebat.wBookingRid ,
			--ebat.wClientTicketId,
                                ebat.wOrderNo ,
                                '' AS wPerson ,
                                ebat.wTravelAgencyRid ,
                                ebat.wFlightType ,
                                ebat.wExpiryDt AS wExpiryDate ,
                                ebat.wQuantity ,
                                ebat.wExpAmt ,
                                ebat.wTotalAmt ,
                                ebat.wTotalCost ,
                                ebat.wIsRefund ,
                                wChangeTicket wChangeTicketCode ,
                                lupatco.wTitle wChangeTicket ,
                                ebat.wPaymentMethod wPaymentMethodCode ,
                                luppt.wTitle wPaymentMethod ,
                                ebat.wReceiptNo ,
                                ebat.wCurrCode ,
                                lupc.wTitle wCurrency ,
                                ebat.wAdditionalExp ,
                                ebat.wRemark ,
                                ebat.wBookingStatus wStatusCode ,
                                lups.wTitle wBookingStatus ,
                                ebat.wSeqNo ,
                                RTD.wLine ,
                                RTD.wAirline ,
                                RTD.wClassCd ,
                                RTD.wIsReturn ,
                                RTD.wDepartFlightNo ,
                                RTD.wDepartureAirportRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN DAP.wEName
                                     ELSE DAP.wCName
                                END + ', ' + DPLUP.wTitle AS DepartureAirport ,
                                CASE WHEN @pLangCd = 'en-gb' THEN AAP.wEName
                                     ELSE AAP.wCName
                                END + ', ' + APLUP.wTitle AS ArrivalAirport ,
                                RTD.wArrivalAirportRid ,
                                RTD.wDepartureTerminal ,
                                RTD.wArrivalTerminal ,
                                RTD.wTakeOffDt AS wTakeOffDatetime ,
                                RTD.wArrivalDt AS wArrivalDateTime ,
                                eb.wDebitDt ,
                                '' AS wCName ,
                                sc.wName AS wDebitServiceCounterName ,
                                eb.wDebitCounterRid wDebitServiceCounter ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                CASE WHEN @pLangCd = 'en-gb'
                                     THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wDebitAccountName ,
                                eb.wDebitCustomerRid wDebitClient ,
                                '' AS wDebitClientName ,
                                eb.wTravePkgRid ,
                                ebat.wCrtDt ,
                                ebat.wCrtBy ,
                                ebat.wUpdDt ,
                                ebat.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                eb.wRefNo
                       FROM     CRM.dbo.eBookingAirTicket ebat
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebat.wBookingRid
                                                              --AND ebat.wStatus = 'A'
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mLookUp lupatco ON lupatco.wCode = ebat.wChangeTicket
                                                              AND lupatco.wLangCd = @pLangCd
                                                              AND lupatco.wType = 'AIR_TICKET_CHANGE_OPTION'
                                INNER JOIN dbo.mLookUp luppt ON luppt.wCode = ebat.wPaymentMethod
                                                              AND luppt.wLangCd = @pLangCd
                                                              AND luppt.wType = 'PAYMENT_TYPE'
                                INNER JOIN dbo.mLookUp lupc ON lupc.wCode = ebat.wCurrCode
                                                              AND lupc.wLangCd = @pLangCd
                                                              AND lupc.wType = 'CURRENCY'
                                INNER JOIN dbo.mLookUp lups ON lups.wCode = ebat.wBookingStatus
                                                              AND lups.wLangCd = @pLangCd
                                                              AND lups.wType = 'AIR_TICKET_STATUS'
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN ( SELECT  *
                                            FROM    dbo.eAirTicketRouteDtl
                                            WHERE   wType = 'AIRTICKET'
                                                    AND wLine = 1
                                                    AND wStatus = 'A'
                                          ) RTD ON RTD.wTypeRid = ebat.RowID
                                LEFT JOIN dbo.mAirport AAP ON AAP.RowID = RTD.wArrivalAirportRid
                                LEFT JOIN mLookUp (NOLOCK) APLUP ON APLUP.wCode = AAP.wCity
                                                              AND APLUP.wType = 'CITY'
                                                              AND APLUP.wLangCd = @pLangCd
                                LEFT JOIN dbo.mAirport DAP ON DAP.RowID = RTD.wDepartureAirportRid
                                LEFT JOIN mLookUp (NOLOCK) DPLUP ON DPLUP.wCode = DAP.wCity
                                                              AND DPLUP.wType = 'CITY'
                                                              AND DPLUP.wLangCd = @pLangCd
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebat.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebat.wCrtBy
                       WHERE    ( ISNULL(@pBookingStatus, '') = ''
                                  OR @pBookingStatus = ebat.wBookingStatus
                                )
                                AND ( ISNULL(@pPackageId, 0) = 0
                                      OR @pPackageId = eb.wTravePkgRid
                                    )
                                AND ( ISNULL(@pTravelPackageStatus, '') = ''
                                      OR @pTravelPackageStatus = ebtp.wBookingStatus
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
    END;
GO
