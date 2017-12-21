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
            @vTicketCollectionCdCount AS INT ,
            @vBookingStatusCount AS INT;

        DECLARE @vData_DebitCounterRid AS TABLE (SelectionItem BIGINT);
        DECLARE @vData_TicketCollectionCd AS TABLE (SelectionItem BIGINT);
        DECLARE @vData_BookingStatus AS TABLE (SelectionItem VARCHAR(5));

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
        BEGIN
            INSERT INTO @vData_DebitCounterRid ( SelectionItem )
            SELECT tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
            FROM @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
        END;

        IF CAST(@pTicketCollectionCdXML AS NVARCHAR(MAX)) != N'<DataSet/>'
        BEGIN
            INSERT INTO @vData_TicketCollectionCd ( SelectionItem )
            SELECT tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
            FROM @pTicketCollectionCdXML.nodes('/DataSet/Record') AS T ( tmp );
        END;

        IF CAST(@pBookingStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>'
        BEGIN
            INSERT INTO @vData_BookingStatus ( SelectionItem )
            SELECT tmp.value('@SelectionItem', 'VARCHAR(5)') AS SelectionItem
            FROM @pBookingStatusXML.nodes('/DataSet/Record') AS T ( tmp );
        END;

        SELECT @vDebitCounterRidCount = COUNT(1) FROM @vData_DebitCounterRid;
        SELECT @vTicketCollectionCdCount = COUNT(1) FROM @vData_TicketCollectionCd;
        SELECT @vBookingStatusCount = COUNT(1) FROM @vData_BookingStatus;

        SET @pRefNo = NULLIF(@pRefNo, '');
        SET @pFromDebitDt = ISNULL(@pFromDebitDt, '0001-01-01');
        SET @pToDebitDt = ISNULL(@pToDebitDt, '9999-12-31');  
        SET @pReqDeptCode = NULLIF(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = NULLIF(@pFollowUpDeptCode, '');
        SET @pDebitAgentCodeIn = NULLIF(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn = NULLIF(@pReqAgentCodeIn, '');		
        SET @pTravelAgencyRid = ISNULL(@pTravelAgencyRid, 0);
        SET @pOrderNo = NULLIF(@pOrderNo, '');
        SET @pFlightType = NULLIF(@pFlightType, '');
        SET @pDepartureAirportRid = ISNULL(@pDepartureAirportRid, 0);
        SET @pArrivalAirportRid = ISNULL(@pArrivalAirportRid, 0);
        SET @pPaymentMethod = NULLIF(@pPaymentMethod, '');
        SET @pIsTicketCollected = NULLIF(@pIsTicketCollected, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||' ELSE @pSort END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);	

        IF @pTakeOffDt IS NOT NULL
        BEGIN
            SET @vFromTakeOffDt = @pTakeOffDt;
            SET @vToTakeOffDt = DATEADD(dd, 1, @pTakeOffDt);
        END;

        IF @pArrivalDt IS NOT NULL
        BEGIN
            SET @vFromArrivalDt = @pArrivalDt;
            SET @vToArrivalDt = DATEADD(dd, 1, @pArrivalDt);
        END;
        
	
	-- interfering with SELECT statements.
        WITH tAirRouteDtl AS (
             SELECT * FROM dbo.eAirTicketRouteDtl WHERE wType = 'AIRTICKET' AND wStatus = 'A'
        ),
        tResult AS ( 
             SELECT
                 ebat.RowID ,
                 ebat.wBookingRid ,
                 eb.wRefNo ,
                 eb.wDebitDt ,
                 wDebitServiceCounter = eb.wDebitCounterRid,
                 wDebitServiceCounterName = sc.wName,
                 wRequestedServiceCounter = msc.wName,
                 eb.wReqDepartment ,
                 wReqUserRidByCName = CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName ELSE rqusr.wCName END,
                 eb.wDeptFollwedCd ,
                 wStaffFollwedRidByCName = CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName ELSE sfusr.wCName END,
                 wAgentCodeIn = eb.wDebitAgentCodeIn,
                 daAgent.wAgentCode_Display ,
                 wReqAgentCode_Display = rqAgent.wAgentCode_Display,
                 eb.wAsstBooker ,
                 ebat.wPaymentMethod ,
                 wTravelAgencyRidByName = ta.wName,
                 wOrderNo ,
                 ebat.wFlightType ,
                 dptAP.wClassCd ,
                 dptAP.wAirline ,
                 wFirstDepartureAirport = dptMAP.wCode + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN dptMAP.wEName ELSE dptMAP.wCName END + ', ' ,
                 wFirstDepartAirportCityCd = dptMAP.wCity ,
                 wFirstTakeOffDt = dptAP.wTakeOffDt ,
                 wFirstDepartFlightNo = dptAP.wDepartFlightNo ,
                 wSecondArrivalAirport = COALESCE(rtnMAP.wCode, secMAP.wCode, dptArrMAP.wCode) + ', ' + CASE WHEN @pLangCd = 'en-gb' THEN COALESCE(rtnMAP.wEName, secMAP.wEName, dptArrMAP.wEName) ELSE COALESCE(rtnMAP.wCName, secMAP.wCName, dptArrMAP.wCName) END + ', ',
                 wSecondArrivalAirportCityCd = COALESCE(rtnMAP.wCity, secMAP.wCity, dptArrMAP.wCity) ,
                 wSecondTakeOffDt = COALESCE(rtnARD.wTakeOffDt, secAP.wTakeOffDt) ,
                 wSecondDepartFlightNo = COALESCE(rtnARD.wDepartFlightNo, secAP.wDepartFlightNo),
                 eb.wDepositAmt ,
                 wTicCollPointByName = mtc.wName ,
                 wClient = dbo.fnGetPersonNamesByBookingRid(eb.RowID, @pLangCd),
                 ebat.wTotalAmt ,
                 ebat.wBookingStatus ,
                 ebat.wExpiryDt ,
                 ebat.wIsRefund ,
                 ebat.wUpdDt ,
                 wUpdByCName = CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END,
                 wAgentCodeByName = CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END,
                 wReqAgentCodeByName = CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName ELSE rqAgent.wCName END,
                 wEventCodeByName = CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName ELSE mec.wCName END
             FROM dbo.eBookingAirTicket AS ebat
             INNER JOIN dbo.eBooking eb ON eb.RowID = ebat.wBookingRid
             INNER JOIN RollsMary.dbo.mAgent daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
             LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
             LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
             LEFT JOIN tAirRouteDtl AS dptAP ON dptAP.wLine = 1 AND dptAP.wIsReturn != 'Y' AND dptAP.wTypeRid = ebat.RowID
             LEFT JOIN ( SELECT wTypeRid, wLine = MIN(wLine) FROM tAirRouteDtl WHERE wIsReturn = 'Y' AND wLine != 1 GROUP BY wTypeRid) AS rtnAP ON rtnAP.wTypeRid = ebat.RowID
             LEFT JOIN tAirRouteDtl AS secAP ON secAP.wLine = 2 AND secAP.wIsReturn != 'Y' AND secAP.wTypeRid = ebat.RowID
             LEFT JOIN dbo.eAirTicketRouteDtl rtnARD ON rtnARD.wTypeRid = rtnAP.wTypeRid AND rtnARD.wLine = rtnAP.wLine AND rtnARD.wStatus = 'A' AND rtnARD.wType = 'AIRTICKET'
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
             WHERE ( @pRefNo IS NULL OR @pRefNo = eb.wRefNo )
                 AND ( eb.wDebitDt BETWEEN @pFromDebitDt AND @pToDebitDt )
                 AND ( @vDebitCounterRidCount <= 0 OR v.SelectionItem IS NOT NULL )
                 AND ( @pReqDeptCode IS NULL OR @pReqDeptCode = eb.wReqDepartment )
                 AND ( @pFollowUpDeptCode IS NULL OR @pFollowUpDeptCode = eb.wDeptFollwedCd )
                 AND ( @pDebitAgentCodeIn IS NULL OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn )
                 AND ( @pReqAgentCodeIn IS NULL OR @pReqAgentCodeIn = eb.wReqAgentCodeIn )
                 AND ( @pTravelAgencyRid = 0 OR @pTravelAgencyRid = ebat.wTravelAgencyRid )
                 AND ( @pOrderNo IS NULL OR @pOrderNo = ebat.wOrderNo )
                 AND ( @pFlightType IS NULL OR @pFlightType = ebat.wFlightType )
                 AND ( @pDepartureAirportRid = 0 OR @pDepartureAirportRid = dptAP.wDepartureAirportRid )
                 AND ( dptAP.wTakeOffDt IS NULL OR (dptAP.wTakeOffDt BETWEEN @vFromTakeOffDt AND @vToTakeOffDt))
                 AND ( @pArrivalAirportRid = 0 
				      OR(secAP.wArrivalAirportRid IS NULL AND dptAP.wArrivalAirportRid =@pArrivalAirportRid)  
				      OR(rtnARD.wArrivalAirportRid IS NULL AND secAP.wArrivalAirportRid =@pArrivalAirportRid)  
				      OR @pArrivalAirportRid = rtnARD.wArrivalAirportRid )
                 AND ( (secAP.wArrivalAirportRid  IS NULL AND dptAP.wArrivalDt BETWEEN @vFromArrivalDt AND @vToArrivalDt)
				      OR (rtnARD.wArrivalAirportRid IS NULL AND secAP.wArrivalDt BETWEEN @vFromArrivalDt AND @vToArrivalDt)
				      OR ( @vFromArrivalDt <= rtnARD.wArrivalDt AND @vToArrivalDt >= rtnARD.wArrivalDt))
                 AND ( @vTicketCollectionCdCount <= 0 OR vt.SelectionItem IS NOT NULL )
                 AND ( @pPaymentMethod IS NULL OR @pPaymentMethod = ebat.wPaymentMethod )
                 AND ( @pIsTicketCollected IS NULL OR @pIsTicketCollected = tc.wIsCollected OR ( @pIsTicketCollected = 'false' AND tc.wIsCollected IS NULL))
                 AND ( @vBookingStatusCount <= 0 OR vs.SelectionItem IS NOT NULL )
             ),
         tCount AS (SELECT wRecordCount = COUNT(*) FROM tResult )

         SELECT tResult.* , wRecordCount
         FROM tResult, tCount
         ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wDebitDt END DESC ,
                  CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo END DESC
         OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
         FETCH NEXT @pPageSize ROWS ONLY
         OPTION(RECOMPILE);
    END;