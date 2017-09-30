
CREATE PROCEDURE [spq].[GetBookingAirTicketLst]
    (
      @pRefNo VARCHAR(30) ,
      @pFromDebitDt DATETIME2 ,
      @pToDebitDt DATETIME2 ,
      @pDebitCounterRidXML XML ,
      @pReqDeptCode VARCHAR(30) ,
      @pFollowUpDeptCode VARCHAR(30) ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pReqAgentCodeIn VARCHAR(14) ,
      @pTravelAgencyRid AS BIGINT ,
      @pOrderNo VARCHAR(20) ,
      @pFlightType VARCHAR(30) ,
      @pDepartureAirportRid BIGINT ,
      @pTakeOffDt DATETIME2 ,
      @pArrivalAirportRid BIGINT ,
      @pArrivalDt DATETIME2 ,
      @pTicketCollectionCdXML AS XML ,
      @pPaymentMethod VARCHAR(4) ,
      @pIsTicketCollected AS VARCHAR(10) ,
      @pBookingStatusXML XML ,
      @pSort VARCHAR(200) ,
      @pPageSize INT ,
      @pPageNum INT ,
      @pLangCd VARCHAR(10)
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
            @vTicketCollectionCdCount INT ,
            @vBookingStatusCount INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_TicketCollectionCd AS TABLE ( SelectionItem BIGINT );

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

        IF CAST(@pTicketCollectionCdXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_TicketCollectionCd
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pTicketCollectionCdXML.nodes('/DataSet/Record') AS T ( tmp );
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
        SET @vTicketCollectionCdCount = ( SELECT    COUNT(1)
                                          FROM      @vData_TicketCollectionCd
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
        SET @pTravelAgencyRid = ISNULL(@pTravelAgencyRid, 0);
        SET @pOrderNo = ISNULL(@pOrderNo, '');
        SET @pFlightType = ISNULL(@pFlightType, '');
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
        SET @pIsTicketCollected = ISNULL(@pIsTicketCollected, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);	
	
	-- interfering with SELECT statements.

        WITH    tResult
                  AS ( SELECT   ebat.RowID ,
                                ebat.wBookingRid ,
                                eb.wRefNo ,
                                eb.wDebitDt ,
                                eb.wDebitCounterRid wDebitServiceCounter ,
                                sc.wName AS wDebitServiceCounterName ,
                                msc.wName AS wRequestedServiceCounter ,
                                eb.wReqDepartment ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                eb.wDeptFollwedCd ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName
                                     ELSE sfusr.wCName
                                END AS wStaffFollwedRidByCName ,
                                eb.wDebitAgentCodeIn AS wAgentCodeIn ,
                                daAgent.wAgentCode_Display ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                eb.wAsstBooker ,
                                ebat.wPaymentMethod ,
                                ta.wName AS wTravelAgencyRidByName ,
                                wOrderNo ,
                                ebat.wFlightType ,
                                dptAP.wClassCd ,
                                dptAP.wAirline ,
                                dptMAP.wCode + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN dptMAP.wEName
                                                        ELSE dptMAP.wCName
                                                   END + ', ' AS wFirstDepartureAirport ,
                                dptMAP.wCity AS wFirstDepartAirportCityCd ,
                                dptAP.wTakeOffDt AS wFirstTakeOffDt ,
                                dptAP.wDepartFlightNo AS wFirstDepartFlightNo ,
                                COALESCE(rtnMAP.wCode, secMAP.wCode, dptArrMAP.wCode) + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN COALESCE(rtnMAP.wEName, secMAP.wEName, dptArrMAP.wEName)
                                                                           ELSE COALESCE(rtnMAP.wCName, secMAP.wCName, dptArrMAP.wCName)
                                                                      END + ', ' AS wSecondArrivalAirport ,
                                COALESCE(rtnMAP.wCity, secMAP.wCity, dptArrMAP.wCity) AS wSecondArrivalAirportCityCd ,
                                COALESCE(rtnARD.wTakeOffDt, secAP.wTakeOffDt) AS wSecondTakeOffDt ,
                                COALESCE(rtnARD.wDepartFlightNo, secAP.wDepartFlightNo) AS wSecondDepartFlightNo ,
                                eb.wDepositAmt ,
                                mtc.wName AS wTicCollPointByName ,
                                dbo.fnGetPersonNamesByBookingRid(eb.RowID, @pLangCd) AS wClient ,
                                ebat.wTotalAmt ,
                                ebat.wBookingStatus ,
                                ebat.wExpiryDt ,
                                ebat.wIsRefund ,
                                ebat.wUpdDt ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM     dbo.eBookingAirTicket ebat
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebat.wBookingRid
                                INNER JOIN RollsMary.dbo.mAgent daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN ( SELECT  wArrivalAirportRid ,
                                                    wTypeRid ,
                                                    wClassCd ,
                                                    wAirline ,
                                                    wDepartureAirportRid ,
                                                    wTakeOffDt ,
                                                    wDepartFlightNo
                                            FROM    dbo.eAirTicketRouteDtl
                                            WHERE   wType = 'AIRTICKET'
                                                    AND wLine = 1
                                                    AND wStatus = 'A'
                                                    AND wIsReturn != 'Y'
                                          ) dptAP ON dptAP.wTypeRid = ebat.RowID
                                LEFT JOIN ( SELECT  wTypeRid ,
                                                    MIN(wLine) AS wLine
                                            FROM    dbo.eAirTicketRouteDtl
                                            WHERE   wType = 'AIRTICKET'
                                                    AND wStatus = 'A'
                                                    AND wIsReturn = 'Y'
										  AND wLine != 1
                                            GROUP BY wTypeRid
                                          ) rtnAP ON rtnAP.wTypeRid = ebat.RowID
                                LEFT JOIN ( SELECT  wTypeRid ,
										  wClassCd ,
										  wAirline ,
										  wDepartureAirportRid ,
										  wTakeOffDt ,
										  wDepartFlightNo
                                            FROM    dbo.eAirTicketRouteDtl
                                            WHERE   wType = 'AIRTICKET'
                                                    AND wStatus = 'A'
										  AND wLine = 2
										  AND wIsReturn != 'Y'
                                          ) secAP ON secAP.wTypeRid = ebat.RowID
                                LEFT JOIN dbo.eAirTicketRouteDtl rtnARD ON rtnARD.wTypeRid = rtnAP.wTypeRid
                                                                         AND rtnARD.wLine = rtnAP.wLine
                                                                         AND rtnARD.wStatus = 'A'
                                                                         AND rtnARD.wType = 'AIRTICKET'
                                LEFT JOIN dbo.mAirport rtnMAP ON rtnMAP.RowID = rtnARD.wDepartureAirportRid
                                LEFT JOIN dbo.mAirport dptMAP ON dptMAP.RowID = dptAP.wDepartureAirportRid
                                LEFT JOIN dbo.mAirport dptArrMAP ON dptArrMAP.RowID = dptAP.wArrivalAirportRid
						  LEFT JOIN dbo.mAirport secMAP ON secMAP.RowID = secAP.wDepartureAirportRid
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = ebat.wUpdBy
                                LEFT JOIN RollsMary.dbo.mUsr crusr ON crusr.RowID = ebat.wCrtBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = eb.wReqCounterRid
                                LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = ebat.wTravelAgencyRid
                                LEFT JOIN dbo.eTicketCollection tc ON tc.wBookingRid = ebat.wBookingRid
                                LEFT JOIN dbo.mTicketCollectionPoint mtc ON mtc.wCode = tc.wTicCollPoint
                                LEFT JOIN @vData_DebitCounterRid v ON v.SelectionItem = eb.wDebitCounterRid
                                LEFT JOIN @vData_TicketCollectionCd vt ON vt.SelectionItem = mtc.RowID
                                LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = ebat.wBookingStatus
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
                                AND ( @pTravelAgencyRid = 0
                                      OR @pTravelAgencyRid = ebat.wTravelAgencyRid
                                    )
                                AND ( @pOrderNo = ''
                                      OR @pOrderNo = ebat.wOrderNo
                                    )
                                AND ( @pFlightType = ''
                                      OR @pFlightType = ebat.wFlightType
                                    )
                                AND ( @pDepartureAirportRid = 0
                                      OR @pDepartureAirportRid = dptAP.wDepartureAirportRid
                                    )
                                AND ( @vFromTakeOffDt <= dptAP.wTakeOffDt
                                      AND @vToTakeOffDt >= dptAP.wTakeOffDt
                                    )
                                AND ( @pArrivalAirportRid = 0
                                      OR rtnARD.wArrivalAirportRid IS NULL
                                      OR @pArrivalAirportRid = rtnARD.wArrivalAirportRid
                                    )
                                AND ( rtnARD.wArrivalAirportRid IS NULL
                                      OR ( @vFromArrivalDt <= rtnARD.wArrivalDt
                                           AND @vToArrivalDt >= rtnARD.wArrivalDt
                                         )
                                    )
                                AND ( @vTicketCollectionCdCount <= 0
                                      OR vt.SelectionItem IS NOT NULL
                                    )
                                AND ( @pPaymentMethod = ''
                                      OR @pPaymentMethod = ebat.wPaymentMethod
                                    )
                                AND ( @pIsTicketCollected = ''
                                      OR @pIsTicketCollected = tc.wIsCollected
                                      OR ( @pIsTicketCollected = 'false'
                                           AND tc.wIsCollected IS NULL
                                         )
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
		FETCH NEXT @pPageSize ROWS ONLY;
    END;