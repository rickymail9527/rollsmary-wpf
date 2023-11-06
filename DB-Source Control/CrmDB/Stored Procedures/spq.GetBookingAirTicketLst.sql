SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBookingAirTicketLst]
    @pRefNo                 VARCHAR(30),
    @pFromDebitDt           DATETIME2(7),
    @pToDebitDt             DATETIME2(7),
    @pDebitCounterRidXML    XML,
    @pReqDeptCode           VARCHAR(30),
    @pFollowUpDeptCode      VARCHAR(30),
    @pDebitAgentCodeIn      VARCHAR(14),
    @pReqAgentCodeIn        VARCHAR(14),
    @pTravelAgencyRid       BIGINT,
    @pOrderNo               VARCHAR(20),
    @pFlightType            VARCHAR(30),
    @pDepartureAirportRid   BIGINT,
    @pTakeOffDt             DATETIME2(7),
    @pArrivalAirportRid     BIGINT,
    @pArrivalDt             DATETIME2(7),
    @pTicketCollectionCdXML XML,
    @pPaymentMethod         VARCHAR(30),
    @pIsTicketCollected     VARCHAR(10),
    @pBookingStatusXML      XML,
    @pSort                  VARCHAR(200),
    @pPageSize              INT,
    @pPageNum               INT,
    @pLangCd                VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sTakeOffFromDt         DATE,
                @sTakeOffToDt           DATE,
                @sArrivalFromDt         DATE,
                @sArrivalToDt           DATE,
                @sDebitCounterCount     INT,
                @sTicketCollectionCount INT,
                @sBookingStatusCount    INT;

        DECLARE @vFilter_DebitCounter TABLE (RowID BIGINT PRIMARY KEY);
        DECLARE @vFilter_TicketCollectionPoint TABLE (RowID BIGINT PRIMARY KEY);
        DECLARE @vFilter_BookingStatus TABLE (wBookingStatus VARCHAR(5) PRIMARY KEY);

        INSERT INTO @vFilter_DebitCounter ( RowID )
        SELECT tmp.RowID FROM (
            SELECT RowID = T.tmp.value('@SelectionItem', 'BIGINT')
            FROM @pDebitCounterRidXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        INSERT INTO @vFilter_TicketCollectionPoint ( RowID )
        SELECT tmp.RowID FROM (
            SELECT RowID = T.tmp.value('@SelectionItem', 'BIGINT')
            FROM @pTicketCollectionCdXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        INSERT INTO @vFilter_BookingStatus ( wBookingStatus )
        SELECT tmp.wBookingStatus FROM (
            SELECT wBookingStatus = T.tmp.value('@SelectionItem', 'VARCHAR(5)')
            FROM @pBookingStatusXML.nodes('DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wBookingStatus IS NOT NULL AND tmp.wBookingStatus <> '' GROUP BY tmp.wBookingStatus;

        SET @sDebitCounterCount = ( SELECT COUNT(1) FROM @vFilter_DebitCounter );
        SET @sTicketCollectionCount = ( SELECT COUNT(1) FROM @vFilter_TicketCollectionPoint );
        SET @sBookingStatusCount = ( SELECT COUNT(1) FROM @vFilter_BookingStatus );
        
        SET @pRefNo                 = NULLIF(@pRefNo, '');  
        SET @pReqDeptCode           = NULLIF(@pReqDeptCode, '');
        SET @pFollowUpDeptCode      = NULLIF(@pFollowUpDeptCode, '');
        SET @pDebitAgentCodeIn      = NULLIF(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn        = NULLIF(@pReqAgentCodeIn, '');		
        SET @pTravelAgencyRid       = IIF(@pTravelAgencyRid <= 0, NULL, @pTravelAgencyRid);
        SET @pOrderNo               = NULLIF(@pOrderNo, '');
        SET @pFlightType            = NULLIF(@pFlightType, '');
        SET @pDepartureAirportRid   = IIF(@pDepartureAirportRid <= 0, NULL, @pDepartureAirportRid);
        SET @pArrivalAirportRid     = IIF(@pArrivalAirportRid <= 0, NULL, @pArrivalAirportRid);
        SET @pPaymentMethod         = NULLIF(@pPaymentMethod, '');
        SET @pIsTicketCollected     = NULLIF(@pIsTicketCollected, '');
        SET @pFromDebitDt           = CONVERT(DATE, @pFromDebitDt);
        SET @pToDebitDt             = CONVERT(DATE, @pToDebitDt);
        SET @sTakeOffFromDt         = CONVERT(DATE, @pTakeOffDt);
        SET @sTakeOffToDt           = IIF(@sTakeOffFromDt IS NULL, NULL, DATEADD(DAY, 1, @sTakeOffFromDt));
        SET @sArrivalFromDt         = CONVERT(DATE, @pArrivalDt);
        SET @sArrivalToDt           = IIF(@sArrivalFromDt IS NULL, NULL, DATEADD(DAY, 1, @sArrivalFromDt));
        SET @pSort                  = ISNULL(NULLIF(@pSort, ''), '||');
        SET @pLangCd                = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pPageSize              = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 100);
        SET @pPageNum               = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

        CREATE TABLE #vAirPort (
            RowID   BIGINT PRIMARY KEY,
            wName   NVARCHAR(300),
            wCity   VARCHAR(10)
        );

        CREATE TABLE #vFirstAirRouteDtl(
            wTypeRid                BIGINT PRIMARY KEY, 
            wFlightType             VARCHAR(30), 
            wClassCd                NVARCHAR(50), 
            wAirline                VARCHAR(10),
            wDepartureAirportRid    BIGINT, 
            wArrivalAirportRid      BIGINT,
            wTakeOffDt              DATETIME2(7),
            wArrivalDt              DATETIME2(7),
            wDepartFlightNo         VARCHAR(20),
            wDepartureAirPortName   NVARCHAR(300),
            wDepartureAirPortCity   NVARCHAR(10),
            wArrivalAirPortName     NVARCHAR(300),
            wArrivalAirPortCity     NVARCHAR(10)
        );

        CREATE TABLE #vSecondAirRouteDtl(
            wTypeRid                BIGINT PRIMARY KEY, 
            wFlightType             VARCHAR(30), 
            wClassCd                NVARCHAR(50), 
            wAirline                VARCHAR(10), 
            wDepartureAirportRid    BIGINT, 
            wArrivalAirportRid      BIGINT,
            wTakeOffDt              DATETIME2(7),
            wArrivalDt              DATETIME2(7),
            wDepartFlightNo         VARCHAR(20),
            wDepartureAirPortName   NVARCHAR(300),
            wDepartureAirPortCity   NVARCHAR(10),
            wArrivalAirPortName     NVARCHAR(300),
            wArrivalAirPortCity     NVARCHAR(10)
        );

        CREATE TABLE #vFirstReturnAirRouteDtl(
            wTypeRid                BIGINT PRIMARY KEY, 
            wFlightType             VARCHAR(30), 
            wClassCd                NVARCHAR(50), 
            wAirline                VARCHAR(10), 
            wDepartureAirportRid    BIGINT, 
            wArrivalAirportRid      BIGINT,
            wTakeOffDt              DATETIME2(7),
            wArrivalDt              DATETIME2(7),
            wDepartFlightNo         VARCHAR(20),
            wDepartureAirPortName   NVARCHAR(300),
            wDepartureAirPortCity   NVARCHAR(10),
            wArrivalAirPortName     NVARCHAR(300),
            wArrivalAirPortCity     NVARCHAR(10)
        );

        -- 機場
        INSERT INTO #vAirPort
        SELECT  RowID,
                wName = CONCAT(wCode, ', ', IIF(@pLangCd = 'en-GB', wEName, wCName)), 
                wCity 
        FROM dbo.mAirport WITH(NOLOCK);
            
        -- 第一程
        INSERT INTO #vFirstAirRouteDtl
        SELECT  wTypeRid,
                wFlightType, 
                wClassCd, 
                wAirline,
                wDepartureAirportRid, 
                wArrivalAirportRid,
                wTakeOffDt = wTakeOffDt,
                wArrivalDt = wArrivalDt,
                wDepartFlightNo,
                wDepartureAirPortName = dptAP.wName,
                wDepartureAirPortCity = dptAP.wCity,
                wArrivalAirPortName = arrAP.wName,
                wArrivalAirPortCity = arrAP.wCity
        FROM dbo.eAirTicketRouteDtl AP WITH(NOLOCK)
        LEFT JOIN #vAirPort dptAP ON dptAP.RowID = AP.wDepartureAirportRid
        LEFT JOIN #vAirPort arrAP ON arrAP.RowID = AP.wArrivalAirportRid
        WHERE wStatus = 'A' 
            AND wLine = 1 
            AND wIsReturn = 'N' 
            AND wType = 'AIRTICKET';

        -- 第二程
        INSERT INTO #vSecondAirRouteDtl
        SELECT  wTypeRid,
                wFlightType, 
                wClassCd, 
                wAirline,
                wDepartureAirportRid, 
                wArrivalAirportRid,
                wTakeOffDt = wTakeOffDt,
                wArrivalDt = wArrivalDt,
                wDepartFlightNo,
                wDepartureAirPortName = dptAP.wName,
                wDepartureAirPortCity = dptAP.wCity,
                wArrivalAirPortName = arrAP.wName,
                wArrivalAirPortCity = arrAP.wCity
        FROM dbo.eAirTicketRouteDtl AP WITH(NOLOCK)
        LEFT JOIN #vAirPort dptAP ON dptAP.RowID = AP.wDepartureAirportRid
        LEFT JOIN #vAirPort arrAP ON arrAP.RowID = AP.wArrivalAirportRid
        WHERE wStatus = 'A' 
            AND wLine = 2
            AND wIsReturn = 'N' 
            AND wType = 'AIRTICKET';

        -- 回程
        INSERT INTO #vFirstReturnAirRouteDtl
        SELECT B.wTypeRid,
               B.wFlightType,
               B.wClassCd,
               B.wAirline,
               B.wDepartureAirportRid,
               B.wArrivalAirportRid,
               B.wTakeOffDt,
               B.wArrivalDt,
               B.wDepartFlightNo,
               B.wDepartureAirPortName,
               B.wDepartureAirPortCity,
               B.wArrivalAirPortName,
               B.wArrivalAirPortCity
        FROM (
            SELECT  wTypeRid,
                    wLine = MIN(wLine)
            FROM dbo.eAirTicketRouteDtl WITH(NOLOCK)
            WHERE wStatus = 'A'
                AND wLine <> 1 
                AND wIsReturn = 'Y'
                AND wType = 'AIRTICKET'
            GROUP BY wTypeRid
        ) A
        CROSS APPLY (
            SELECT  wTypeRid,
                    wFlightType, 
                    wClassCd, 
                    wAirline,
                    wDepartureAirportRid, 
                    wArrivalAirportRid,
                    wTakeOffDt = wTakeOffDt,
                    wArrivalDt = wArrivalDt,
                    wDepartFlightNo,
                    wDepartureAirPortName = dptAP.wName,
                    wDepartureAirPortCity = dptAP.wCity,
                    wArrivalAirPortName = arrAP.wName,
                    wArrivalAirPortCity = arrAP.wCity
            FROM dbo.eAirTicketRouteDtl AP WITH(NOLOCK)
            LEFT JOIN #vAirPort dptAP ON dptAP.RowID = AP.wDepartureAirportRid
            LEFT JOIN #vAirPort arrAP ON arrAP.RowID = AP.wArrivalAirportRid
            WHERE wStatus = 'A'
                AND wIsReturn = 'Y'
                AND wType = 'AIRTICKET'
                AND wTypeRid = A.wTypeRid
                AND wLine = A.wLine
        ) B

        ;WITH tResult AS ( 
            SELECT  bat.RowID ,
                    bat.wBookingRid ,
                    eb.wRefNo ,
                    eb.wDebitDt ,
                    wDebitServiceCounter = eb.wDebitCounterRid,
                    wDebitServiceCounterName = sc.wName,
                    wRequestedServiceCounter = msc.wName,
                    eb.wReqDepartment ,
                    wReqUserRidByCName = IIF(@pLangCd = 'en-GB', rqusr.wName, rqusr.wCName),
                    eb.wDeptFollwedCd ,
                    wStaffFollwedRidByCName = IIF(@pLangCd = 'en-GB', sfusr.wName, sfusr.wCName),
                    wAgentCodeIn = eb.wDebitAgentCodeIn,
                    daAgent.wAgentCode_Display ,
                    wReqAgentCode_Display = rqAgent.wAgentCode_Display,
                    eb.wAsstBooker ,
                    bat.wPaymentMethod ,
                    wTravelAgencyRidByName = ta.wName,
                    wOrderNo ,
                    bat.wFlightType ,
                    dptAP.wClassCd ,
                    dptAP.wAirline ,
                    wFirstDepartureAirport = dptAP.wDepartureAirPortName,
                    wFirstDepartAirportCityCd = dptAP.wDepartureAirPortCity,
                    wFirstTakeOffDt = dptAP.wTakeOffDt ,
                    wFirstDepartFlightNo = dptAP.wDepartFlightNo ,
                    wSecondArrivalAirport = COALESCE(rtnAP.wArrivalAirPortName, secAP.wArrivalAirPortName, dptAP.wArrivalAirPortName),
                    wSecondArrivalAirportCityCd = COALESCE(rtnAP.wArrivalAirPortCity, secAP.wArrivalAirPortCity, dptAP.wArrivalAirPortCity) ,
                    wSecondTakeOffDt = ISNULL(rtnAP.wTakeOffDt, secAP.wTakeOffDt) ,
                    wSecondDepartFlightNo = ISNULL(rtnAP.wDepartFlightNo, secAP.wDepartFlightNo),
                    eb.wDepositAmt ,
                    wTicCollPointByName = mtc.wName ,
                    wClient = bm.wValue,
                    bat.wTotalAmt ,
                    bat.wBookingStatus ,
                    bat.wExpiryDt ,
                    bat.wIsRefund ,
                    bat.wUpdDt ,
                    bat.wCrtDt,
                    wUpdByCName = IIF(@pLangCd = 'en-GB', usr.wName, usr.wCName),
                    wAgentCodeByName = IIF(@pLangCd = 'en-GB', daAgent.wEName, daAgent.wCName),
                    wReqAgentCodeByName = IIF(@pLangCd = 'en-GB', rqAgent.wEName, rqAgent.wCName),
                    wEventCodeByName = IIF(@pLangCd = 'en-GB', mec.wEName, mec.wCName)
            FROM dbo.eBookingAirTicket bat WITH(NOLOCK)
            INNER JOIN dbo.eBooking eb WITH(NOLOCK) ON eb.RowID = bat.wBookingRid
            INNER JOIN RollsMary.dbo.mAgent daAgent WITH(NOLOCK) ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn -- 扣數戶口
            INNER JOIN RollsMary.dbo.mAgent rqAgent WITH(NOLOCK) ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn -- 要求戶口
            INNER JOIN dbo.mServiceCounter sc WITH(NOLOCK) ON sc.RowID = eb.wDebitCounterRid -- 扣數櫃台
            INNER JOIN dbo.mServiceCounter msc WITH(NOLOCK) ON msc.RowID = eb.wReqCounterRid -- 要求櫃台
            LEFT JOIN dbo.eTicketCollection tc WITH(NOLOCK) ON tc.wBookingRid = bat.wBookingRid
            LEFT JOIN dbo.mTicketCollectionPoint mtc WITH(NOLOCK) ON mtc.wCode = tc.wTicCollPoint
            LEFT JOIN dbo.mTravelAgency ta WITH(NOLOCK) ON ta.RowID = bat.wTravelAgencyRid
            LEFT JOIN dbo.mEventCode mec WITH(NOLOCK) ON mec.RowID = eb.wEventCodeRid
            LEFT JOIN stg.eBookingMisc bm WITH(NOLOCK) ON bm.wBookingRid = bat.wBookingRid AND bm.wLangCd = @pLangCd AND bm.wItemCd = 'CUST_NAME'
            LEFT JOIN RollsMary.dbo.mUsr usr WITH(NOLOCK) ON usr.RowID = bat.wUpdBy
            LEFT JOIN RollsMary.dbo.mUsr rqusr WITH(NOLOCK) ON rqusr.RowID = eb.wReqUserRid
            LEFT JOIN RollsMary.dbo.mUsr sfusr WITH(NOLOCK) ON sfusr.RowID = eb.wStaffFollwedRid
            LEFT JOIN #vFirstAirRouteDtl dptAP ON dptAP.wTypeRid = bat.RowID -- 第一程（注意：行程會影響sp性能，需要先保存到臨時表）
            LEFT JOIN #vSecondAirRouteDtl secAP ON secAP.wTypeRid = bat.RowID -- 第二程
            LEFT JOIN #vFirstReturnAirRouteDtl rtnAP ON rtnAP.wTypeRid = bat.RowID -- 回程
            LEFT JOIN @vFilter_TicketCollectionPoint dtcp ON dtcp.RowID = mtc.RowID
            LEFT JOIN @vFilter_DebitCounter ddc ON ddc.RowID = eb.wDebitCounterRid
            LEFT JOIN @vFilter_BookingStatus dbs ON dbs.wBookingStatus = bat.wBookingStatus
            WHERE ( @pRefNo IS NULL OR @pRefNo = eb.wRefNo )
                AND ( @pFromDebitDt IS NULL OR @pFromDebitDt <= eb.wDebitDt)
                AND ( @pToDebitDt IS NULL OR @pToDebitDt >= eb.wDebitDt )
                AND ( @sBookingStatusCount = 0 OR dbs.wBookingStatus IS NOT NULL )
                AND ( @sDebitCounterCount = 0 OR ddc.RowID IS NOT NULL )
                AND ( @sTicketCollectionCount = 0 OR dtcp.RowID IS NOT NULL )
                AND ( @pReqDeptCode IS NULL OR @pReqDeptCode = eb.wReqDepartment )
                AND ( @pFollowUpDeptCode IS NULL OR @pFollowUpDeptCode = eb.wDeptFollwedCd )
                AND ( @pDebitAgentCodeIn IS NULL OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn )
                AND ( @pReqAgentCodeIn IS NULL OR @pReqAgentCodeIn = eb.wReqAgentCodeIn )
                AND ( @pTravelAgencyRid IS NULL OR @pTravelAgencyRid = bat.wTravelAgencyRid )
                AND ( @pOrderNo IS NULL OR @pOrderNo = bat.wOrderNo )
                AND ( @pFlightType IS NULL OR @pFlightType = bat.wFlightType )
                AND ( @pPaymentMethod IS NULL OR @pPaymentMethod = bat.wPaymentMethod )
                AND ( @pIsTicketCollected IS NULL OR @pIsTicketCollected = tc.wIsCollected OR ( @pIsTicketCollected = 'false' AND tc.wIsCollected IS NULL))
                AND ( @pDepartureAirportRid IS NULL OR @pDepartureAirportRid = dptAP.wDepartureAirportRid )
                AND ( @sTakeOffFromDt IS NULL OR dptAP.wTakeOffDt IS NULL OR dptAP.wTakeOffDt BETWEEN @sTakeOffFromDt AND @sTakeOffToDt )
                AND ( @sArrivalFromDt IS NULL OR dptAP.wArrivalDt IS NULL OR dptAP.wArrivalDt BETWEEN @sArrivalFromDt AND @sArrivalToDt )
                AND ( @sArrivalFromDt IS NULL OR secAP.wArrivalDt IS NULL OR secAP.wArrivalDt BETWEEN @sArrivalFromDt AND @sArrivalToDt )
                AND ( @sArrivalFromDt IS NULL OR rtnAP.wArrivalDt IS NULL OR rtnAP.wArrivalDt BETWEEN @sArrivalFromDt AND @sArrivalToDt )
                AND ( @pArrivalAirportRid IS NULL OR dptAP.wArrivalAirportRid IS NULL OR @pArrivalAirportRid = dptAP.wArrivalAirportRid )
                AND ( @pArrivalAirportRid IS NULL OR secAP.wArrivalAirportRid IS NULL OR @pArrivalAirportRid = secAP.wArrivalAirportRid )
                AND ( @pArrivalAirportRid IS NULL OR rtnAP.wArrivalAirportRid IS NULL OR @pArrivalAirportRid = rtnAP.wArrivalAirportRid)
        ),
         tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        --UAT： wRecordCount = 8479，pPageSize = 100, pPageNum = 80, Dutation ≈ 3.1103
        --UAT： wRecordCount = 8479，pPageSize = 100, pPageNum = 1, Dutation ≈ 1.0945
        SELECT
            tResult.* ,
            wRecordCount
        FROM tResult, tCount
        ORDER BY wCrtDt DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);

        --UAT： wRecordCount = 8479，pPageSize = 100, pPageNum = 80, Dutation ≈ 1.5925
        --UAT： wRecordCount = 8479，pPageSize = 100, pPageNum = 1, Dutation ≈ 1.5419
        --SELECT
        --    tResult.*,
        --    wRecordCount
        --FROM tResult, tCount
        --WHERE RowID IN (
        --    SELECT TOP (@pPageSize) RowID FROM
        --    (
        --        SELECT TOP (@pPageSize * @pPageNum) wSortRid = ROW_NUMBER() OVER(ORDER BY wCrtDt DESC), RowID FROM tResult
        --    ) AS tmp WHERE wSortRid > @pPageSize * (@pPageNum - 1)
        --)
        --ORDER BY wCrtDt DESC
        --OPTION(RECOMPILE);

        IF OBJECT_ID('tempdb..#vAirPort') IS NOT NULL
            DROP TABLE #vAirPort;

        IF OBJECT_ID('tempdb..#vFirstAirRouteDtl') IS NOT NULL
            DROP TABLE #vFirstAirRouteDtl;

        IF OBJECT_ID('tempdb..#vSecondAirRouteDtl') IS NOT NULL
            DROP TABLE #vSecondAirRouteDtl;

        IF OBJECT_ID('tempdb..#vFirstReturnAirRouteDtl') IS NOT NULL
            DROP TABLE #vFirstReturnAirRouteDtl;
    END;
GO
