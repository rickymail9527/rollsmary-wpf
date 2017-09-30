
CREATE PROCEDURE [spq].[GetBookingPrivatePlaneLst]
    (
      @pRefNo VARCHAR(30) ,
      @pFromDebitDt DATETIME2 ,
      @pToDebitDt DATETIME2 ,
      @pDebitCounterRidXML XML ,
      @pReqDeptCode VARCHAR(30) ,
      @pFollowUpDeptCode VARCHAR(30) ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pReqAgentCodeIn VARCHAR(14) ,
      @pSupplier BIGINT ,
      @pDepartureAirportRid BIGINT ,
      @pTakeOffDt DATETIME2 ,
      @pArrivalAirportRid BIGINT ,
      @pArrivalDt DATETIME2 ,
      @pPaymentMethod VARCHAR(4) ,
      @pOrderNo VARCHAR(20) ,
      @pBookingStatusXML XML ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT ,
      @pPageNum INT ,
      @pTravelPackageRid BIGINT
	)
AS
    BEGIN        
        SET NOCOUNT ON; 
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vFromTakeOffDt AS DATETIME2 = '0001-01-01' ,
            @vToTakeOffDt AS DATETIME2 = '9999-12-31' ,
            @vFromArrivalDt AS DATETIME2 = '0001-01-01' ,
            @vToArrivalDt AS DATETIME2 = '9999-12-31' ,
            @vDebitCounterRidCount AS INT ,
            @vBookingStatusCount AS INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_BookingStatus AS TABLE
            (
              SelectionItem VARCHAR(5)
            );

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_DebitCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        IF CAST(@pBookingStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_BookingStatus
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'VARCHAR(5)') AS SelectionItem
                        FROM    @pBookingStatusXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vDebitCounterRidCount = ( SELECT   COUNT(1)
                                       FROM     @vData_DebitCounterRid
                                     );
        SET @vBookingStatusCount = ( SELECT COUNT(1)
                                     FROM   @vData_BookingStatus
                                   );
        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pFromDebitDt = ISNULL(@pFromDebitDt, '0001-01-01');
        SET @pToDebitDt = ISNULL(@pToDebitDt, '9999-12-31');  
        SET @pReqDeptCode = ISNULL(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = ISNULL(@pFollowUpDeptCode, '');
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        SET @pSupplier = ISNULL(@pSupplier, 0);
        SET @pDepartureAirportRid = ISNULL(@pDepartureAirportRid, 0);
        IF @pTakeOffDt IS NOT NULL
            BEGIN
                SET @vFromTakeOffDt = @pTakeOffDt;
                SET @vToTakeOffDt = DATEADD(dd, 1, @pTakeOffDt);
            END;
        SET @pArrivalAirportRid = ISNULL(@pArrivalAirportRid, 0);
        IF @pArrivalDt IS NOT NULL
            BEGIN
                SET @vFromArrivalDt = @pArrivalDt;
                SET @vToArrivalDt = DATEADD(dd, 1, @pArrivalDt);
            END;
        SET @pPaymentMethod = ISNULL(@pPaymentMethod, '');
        SET @pOrderNo = ISNULL(@pOrderNo, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);	
        SET @pTravelPackageRid = ISNULL(@pTravelPackageRid, 0);

        WITH    tResult
                  AS ( SELECT DISTINCT
                                ebpp.RowID ,
                                eb.wRefNo ,
                                ebpp.wBookingNo ,
                                ebpp.wBookingRid ,
                                ebpp.wOrderNo ,
                                eb.wDebitDt ,
                                ebpp.wPaymentMethod ,
                                ebpp.wReceiptNo ,
                                wAgentCodeIn = eb.wDebitAgentCodeIn ,
                                daAgent.wAgentCode_Display ,
                                eb.wDebitCustomerRid wDebitClient ,
                                '' AS wDebitClientName ,
                                eb.wDebitCounterRid ,
                                sc.wName AS wDebitServiceCounterName ,
                                RTD.wCityCd AS wDepartCityCd ,
                                DAP.wCode + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN DAP.wEName
                                                        ELSE DAP.wCName
                                                   END + ', ' AS wDepartureAirport ,  -- departure airport
                                DAP.wCity AS wDepartAirportCityCd ,
                                AAP.wCode + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN AAP.wEName
                                                        ELSE AAP.wCName
                                                   END + ', ' AS wArrivalAirport ,  -- Arrival Airport 
                                AAP.wCity AS wArrivalAirportCityCd ,
                                RTD.wTakeOffDt ,
                                ARRI.wArrivalDt ,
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
                                END AS wCreatedByCName ,
                                msc.wName AS wRequestedServiceCounter ,
                                eb.wReqDepartment ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                eb.wDeptFollwedCd ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName
                                     ELSE sfusr.wCName
                                END AS wStaffFollwedRidByCName ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                eb.wAsstBooker ,
                                ( CASE WHEN ebpp.wSupplier = 'HO' THEN ho.wName
                                       WHEN ebpp.wSupplier = 'TA' THEN ta.wName
                                       ELSE NULL
                                  END ) AS wSupplierByName ,
                                eb.wDepositAmt ,
                                dbo.fnGetPersonNamesByBookingRid(eb.RowID, @pLangCd) AS wClient ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM     dbo.eBookingPrivatePlane ebpp
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebpp.wBookingRid
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
	 --Get first routes details
                                INNER JOIN dbo.ePrivatePlaneRouteDtl RTD ON RTD.wBookingPrivatePlaneRid = ebpp.RowID
                                                                            AND RTD.wLine = 1
	 -- depature airport
                                LEFT JOIN dbo.mAirport DAP ON DAP.RowID = RTD.wDepartureAirportRid
	 -- arrival airport
                                LEFT JOIN ( SELECT  wBookingPrivatePlaneRid ,
                                                    MAX(wLine) AS wLine
                                            FROM    dbo.ePrivatePlaneRouteDtl
                                            WHERE   wStatus = 'A'
                                                    AND wIsReturn != 'Y'
                                            GROUP BY wBookingPrivatePlaneRid
                                          ) DEST ON DEST.wBookingPrivatePlaneRid = ebpp.RowID
                                LEFT JOIN dbo.ePrivatePlaneRouteDtl ARRI ON ARRI.wBookingPrivatePlaneRid = DEST.wBookingPrivatePlaneRid
                                                                            AND ARRI.wLine = DEST.wLine
                                                                            AND ARRI.wStatus = 'A'
                                LEFT JOIN dbo.mAirport AAP ON AAP.RowID = ARRI.wArrivalAirportRid
	 -- Return passenger routs
                                LEFT JOIN ( SELECT  * ,
                                                    ROW_NUMBER() OVER ( PARTITION BY wBookingPrivatePlaneRid ORDER BY wLine ASC ) AS ReturnFistRt
                                            FROM    dbo.ePrivatePlaneRouteDtl
                                            WHERE   wIsReturn = 'Y'
                                          ) RRTD ON RRTD.wBookingPrivatePlaneRid = ebpp.RowID
                                                    AND RRTD.ReturnFistRt = 1
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebpp.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebpp.wCrtBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = eb.wReqCounterRid
                                LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = ebpp.wHotelRid
                                LEFT JOIN dbo.mHotel ho ON ho.RowID = ebpp.wHotelRid
                                LEFT JOIN @vData_DebitCounterRid v ON v.SelectionItem = eb.wDebitCounterRid
                                LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = ebpp.wBookingStatus
						  LEFT JOIN dbo.mEventCode mec ON mec.RowID = eb.wEventCodeRid
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pFromDebitDt <= eb.wDebitDt
                                      AND @pToDebitDt >= eb.wDebitDt
                                    )
                                AND ( @vDebitCounterRidCount <= 0
                                      OR v.SelectionItem IS NOT NULL
                                    )
                                AND ( @pReqDeptCode = ''
                                      OR @pReqDeptCode = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCode = ''
                                      OR @pFollowUpDeptCode = eb.wDeptFollwedCd
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pSupplier = 0
                                      OR @pSupplier = ebpp.wHotelRid
                                      OR @pSupplier = ebpp.wTravelAgencyRid
                                    )
                                AND ( @pDepartureAirportRid = 0
                                      OR @pDepartureAirportRid = RTD.wDepartureAirportRid
                                    )
                                AND ( @vFromTakeOffDt <= RTD.wTakeOffDt
                                      AND @vToTakeOffDt >= RTD.wTakeOffDt
                                    )
                                AND ( @pArrivalAirportRid = 0
                                      OR @pArrivalAirportRid = ARRI.wArrivalAirportRid
                                    )
                                AND ( @vFromArrivalDt <= ARRI.wArrivalDt
                                      AND @vToArrivalDt >= ARRI.wArrivalDt
                                    )
                                AND ( @pPaymentMethod = ''
                                      OR @pPaymentMethod = ebpp.wPaymentMethod
                                    )
                                AND ( @pOrderNo = ''
                                      OR @pOrderNo = ebpp.wOrderNo
                                    )
                                AND ( @pTravelPackageRid = 0
                                      OR eb.wTravePkgRid = @pTravelPackageRid
                                    )
                                AND ( @vBookingStatusCount <= 0
                                      OR vs.SelectionItem IS NOT NULL
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wDebitDt
                     END DESC ,
                    CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS        
	 FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE ); 
    END;