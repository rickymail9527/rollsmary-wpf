SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingPrivatePlane_Master]
    (
      @pLangCd VARCHAR(10) = 'en-gb' ,
      @pBookingRid BIGINT = 0 ,
      @pTravelPackageRid BIGINT = 0 ,
      @pBookingPrivatePlaneRid BIGINT = 0
	)
AS
    BEGIN        
        SET NOCOUNT ON; 
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pTravelPackageRid = ISNULL(@pTravelPackageRid, 0);
        SET @pBookingPrivatePlaneRid = ISNULL(@pBookingPrivatePlaneRid, 0);

 
        SELECT DISTINCT
                ebpp.RowID ,
                eb.wRefNo ,
                ebpp.wBookingNo ,
                ebpp.wBookingRid ,
                ebpp.wOrderNo ,
                eb.wDebitDt ,
                ebpp.wPaymentMethod ,
                ebpp.wReceiptNo ,
                eb.wDebitAgentCodeIn wDebitAccount ,
                daAgent.wAgentCode_Display ,
                eb.wDebitCustomerRid wDebitClient ,
                '' AS wDebitClientName ,
                eb.wDebitCounterRid ,
                sc.wName AS wDebitServiceCounterName ,
                RTD.wCityCd AS wDepartCityCd ,
                DAP.wCode + ', '
                + CASE WHEN @pLangCd = 'en-gb' THEN DAP.wEName
                       ELSE DAP.wCName
                  END + ', ' AS DepartureAirport ,  -- departure airport
                DAP.wCity AS wDepartAirportCityCd ,
                AAP.wCode + ', '
                + CASE WHEN @pLangCd = 'en-gb' THEN AAP.wEName
                       ELSE AAP.wCName
                  END + ', ' AS ArrivalAirport ,  -- Arrival Airport 
                AAP.wCity AS wArrivalAirportCityCd ,
                RTD.wTakeOffDt ,
                RTD.wArrivalDt ,
                '  ' AS wReturnDepartureAirport ,
                ISNULL(RRTD.wTakeOffDt, '0001-01-01 00:00:00.0000000') AS wReturnDepartureDateTime ,
                ebpp.wPlaneModel ,
                ebpp.wBookingType ,
                ebpp.wSupplier ,
                ebpp.wHotelRid ,
                ebpp.wTravelAgencyRid ,
                ebpp.wSeatNo ,
                ebpp.wIsSmoking ,
                ebpp.wServiceLang ,
                ebpp.wHasWifi ,
                ebpp.wNoOfServiceStaff ,
                ebpp.wExpAmt ,
                ebpp.wTotalAmt ,
                ebpp.wCurrCode ,
                ebpp.wExtraFee ,
                ebpp.wConfirmPassengerNo ,
                ebpp.wChangeOrderCount ,
                ebpp.wBookingStatus ,
                ebpp.wUnqualifiedRid ,       
	 --luphts.wTitle wBookingStatus,     
                ebpp.wRemark ,
                ebpp.wCrtDt ,
                ebpp.wCrtBy ,
                ebpp.wUpdDt ,
                ebpp.wUpdBy ,
                ebpp.wTotalCost ,
                ebpp.wIsUseBlackCard ,
                ebpp.wStatus ,
                ebpp.wCancelDt ,
                ebpp.wCancelReason ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName
        FROM    ( SELECT    *
                  FROM      [dbo].eBookingPrivatePlane
                  WHERE     ( @pBookingPrivatePlaneRid <= 0
                              OR RowID = @pBookingPrivatePlaneRid
                            )
                ) ebpp
                INNER JOIN ( SELECT *
                             FROM   dbo.eBooking
                             WHERE  ( @pBookingRid = ''
                                      OR @pBookingRid IS NULL
                                      OR RowID = @pBookingRid
                                    )
                           ) eb ON eb.RowID = ebpp.wBookingRid
                LEFT JOIN ( SELECT  *
                            FROM    dbo.eBookingTravelPackage
                            WHERE   ( @pTravelPackageRid IS NULL
                                      OR @pTravelPackageRid = 0
                                      OR RowID = @pTravelPackageRid
                                    )
                          ) ebtp ON ebtp.RowID = eb.wTravePkgRid
                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn    	 
	 --Get first routes details
                INNER JOIN ( SELECT *
                             FROM   dbo.ePrivatePlaneRouteDtl
                             WHERE  ( @pBookingPrivatePlaneRid <= 0
                                      OR wBookingPrivatePlaneRid = @pBookingPrivatePlaneRid
                                    )
                                    AND wLine = 1
                           ) RTD ON RTD.wBookingPrivatePlaneRid = ebpp.RowID
	 --LEFT JOIN mLookUp lupCT ON lupCT.wCode = RTD.wCityCd AND lupCT.wType = 'CITY' AND lupCT.wLangCd = @pLangCd  
	 -- depature airport
                LEFT JOIN dbo.mAirport DAP ON DAP.RowID = RTD.wDepartureAirportRid
	 --LEFT JOIN mLookUp LUPDAP ON LUPDAP.wCode = DAP.wCity AND LUPDAP.wType = 'CITY' AND LUPDAP.wLangCd = @pLangCd  
	 -- arrival airport
                LEFT JOIN dbo.mAirport AAP ON AAP.RowID = RTD.wArrivalAirportRid
	 --LEFT JOIN mLookUp LUPAAP ON LUPAAP.wCode = AAP.wCity AND LUPAAP.wType = 'CITY' AND LUPAAP.wLangCd = @pLangCd  

	 --LEFT JOIN dbo.mLookUp luppt ON luppt.wCode = ebpp.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pLangCd          
	 --LEFT JOIN dbo.mLookUp lupc ON lupc.wCode = ebpp.wCurrCode AND lupc.wType = 'CURRENCY' AND lupc.wLangCd = @pLangCd          
	 --LEFT JOIN dbo.mLookUp luphts ON luphts.wCode = ebpp.wBookingStatus AND luphts.wType = 'PRIVATE_PLANE_BOOKING_STATUS' AND luphts.wLangCd = @pLangCd 
	 
	 -- Return passenger routs
                LEFT JOIN ( SELECT  * ,
                                    ROW_NUMBER() OVER ( PARTITION BY wBookingPrivatePlaneRid ORDER BY wLine DESC ) AS ReturnFistRt
                            FROM    dbo.ePrivatePlaneRouteDtl
                            WHERE   wIsReturn = 'Y'
                          ) RRTD ON RRTD.wBookingPrivatePlaneRid = ebpp.RowID
                                    AND RRTD.ReturnFistRt = 1
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebpp.wUpdBy
                LEFT  JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebpp.wCrtBy
        WHERE   ( ISNULL(@pTravelPackageRid, 0) = 0
                  OR eb.wTravePkgRid = @pTravelPackageRid
                );
  
    END;
GO
