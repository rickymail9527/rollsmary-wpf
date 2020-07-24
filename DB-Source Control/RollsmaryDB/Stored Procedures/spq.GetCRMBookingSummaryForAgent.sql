SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spq].[GetCRMBookingSummaryForAgent]
    @pFilterXML XML,
    @pLangCd    VARCHAR(10) = 'zh-TW',
    @pPageSize  INT = 15,
    @pPageNum   INT = 1
AS
    BEGIN
        SET NOCOUNT ON;
        
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pPageSize  = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 15);
        SET @pPageNum   = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

        ------------------------dbml-----------------------
        DECLARE @tResult TABLE (
            wBookingSource          VARCHAR(30),
            wBookingRid             BIGINT PRIMARY KEY,
            wBookingRefNo           VARCHAR(30),
            wBookingType            VARCHAR(30),
            wDebitDate              VARCHAR(10),
            wExpTranDate            VARCHAR(10),
            wDebitCounter           NVARCHAR(30),
            wDebitAgentCodeDisplay  NVARCHAR(30),
            wDebitAgentCodeName     NVARCHAR(30),
            wPaymentMethod          NVARCHAR(30),
            wBookingStatus          NVARCHAR(30),
            wBookingStatusType      VARCHAR(50),
            wQuantity               INT,
            wCurrency               NVARCHAR(30),
            wUnitPrice              NUMERIC(18, 4),
            wTotalAmt               NUMERIC(18, 4),
            wRemark                 NVARCHAR(MAX),
            wRecordCount            INT
        );

        --SELECT 
        --    wBookingSource,
        --    wBookingRid,
        --    wBookingRefNo,
        --    wBookingType,
        --    wBookingTypeName = N'',
        --    wDebitDate,
        --    wExpTranDate,
        --    wDebitCounter,
        --    wDebitAgentCodeDisplay,
        --    wDebitAgentCodeName,
        --    wPaymentMethod = N'',
        --    wBookingStatus = N'',
        --    wQuantity,
        --    wCurrency,
        --    wUnitPrice,
        --    wTotalAmt,
        --    wRemark,
        --    wRecordCount
        --FROM @tResult;
        ----------------------End dbml---------------------
        
        ------------------------Filter---------------------
        DECLARE @sDateTime              VARCHAR(20), -- 臨時保存日期字符串，判斷是否是空
                @sDebitDtFrom           DATE,
                @sDebitDtTo             DATE,
                @sExpTranDtFrom         DATE,
                @sExpTranDtTo           DATE,
                @sAgentCodeIn           VARCHAR(30),
                @sBookingStatus         VARCHAR(1000),
                @sBookingStatusCount    BIGINT,
                @sBookingType           VARCHAR(4000),
                @sBookingTypeCount      BIGINT,
                @sDebitCounter          VARCHAR(4000),
                @sDebitCounterCount     BIGINT,
                @sStatus                CHAR(1),
                @sSort                  VARCHAR(100);

        DECLARE @tFilterBookingType   TABLE ( wBookingType     VARCHAR(30) PRIMARY KEY);
        DECLARE @tFilterBookingStatus TABLE ( wBookingStatus   VARCHAR(5) PRIMARY KEY);
        DECLARE @tFilterDebitCounter  TABLE ( wDebitCounterRid BIGINT PRIMARY KEY)

        IF @pFilterXML IS NOT NULL
        BEGIN
            -- 扣數日期
            SET @sDateTime      = @pFilterXML.value('(Filter/@pDebitDtFrom)[1]', 'VARCHAR(20)');
            SET @sDebitDtFrom   = IIF(NULLIF(@sDateTime, '') IS NULL, NULL, CAST(@sDateTime AS DATE));
            -- 扣數日期
            SET @sDateTime      = @pFilterXML.value('(Filter/@pDebitDtTo)[1]', 'VARCHAR(20)');
            SET @sDebitDtTo     = IIF(NULLIF(@sDateTime, '') IS NULL, NULL, CAST(@sDateTime AS DATE));
            -- 入數日期
            SET @sDateTime      = @pFilterXML.value('(Filter/@pExpTranDtFrom)[1]', 'VARCHAR(20)');
            SET @sExpTranDtFrom = IIF(NULLIF(@sDateTime, '') IS NULL, NULL, CAST(@sDateTime AS DATE));
            -- 入數日期
            SET @sDateTime      = @pFilterXML.value('(Filter/@pExpTranDtTo)[1]', 'VARCHAR(20)');
            SET @sExpTranDtTo   = IIF(NULLIF(@sDateTime, '') IS NULL, NULL, CAST(@sDateTime AS DATE));

            SET @sAgentCodeIn   = @pFilterXML.value('(Filter/@pAgentCodeIn)[1]',    'VARCHAR(30)');
            SET @sBookingStatus = @pFilterXML.value('(Filter/@pBookingStatus)[1]',  'VARCHAR(1000)');
            SET @sBookingType   = @pFilterXML.value('(Filter/@pBookingType)[1]',    'VARCHAR(4000)');
            SET @sDebitCounter  = @pFilterXML.value('(Filter/@pDebitCounter)[1]',   'VARCHAR(4000)');
            SET @sStatus        = @pFilterXML.value('(Filter/@pStatus)[1]',         'CHAR(1)');
            SET @sSort          = @pFilterXML.value('(Filter/@pSort)[1]',           'CHAR(100)');

            SET @sDebitDtFrom   = NULLIF(@sDebitDtFrom,   '0001-01-01');
            SET @sDebitDtTo     = NULLIF(@sDebitDtTo,     '0001-01-01');
            SET @sExpTranDtFrom = NULLIF(@sExpTranDtFrom, '0001-01-01');
            SET @sExpTranDtTo   = NULLIF(@sExpTranDtTo,   '0001-01-01');
            SET @sBookingStatus = NULLIF(@sBookingStatus, '');
            SET @sAgentCodeIn   = NULLIF(@sAgentCodeIn,   '');
            SET @sBookingType   = NULLIF(@sBookingType,   '');
            SET @sDebitCounter  = NULLIF(@sDebitCounter,  '');
            SET @sStatus        = NULLIF(ISNULL(@sStatus, 'A'), '');
            SET @sSort          = NULLIF(@sSort,          '');
            
            -- 預訂類型
            INSERT INTO @tFilterBookingType (wBookingType)
            SELECT DISTINCT wBookingStyle = LTRIM(RTRIM(item))
            FROM dbo.fnSplit(@sBookingType, ',')
            WHERE NULLIF(item, '') IS NOT NULL;
            SELECT @sBookingTypeCount = COUNT(1) FROM @tFilterBookingType;

            -- 預訂狀態
            INSERT INTO @tFilterBookingStatus (wBookingStatus)
            SELECT DISTINCT wBookingStatus = LTRIM(RTRIM(item))
            FROM dbo.fnSplit(@sBookingStatus, ',')
            WHERE NULLIF(item, '') IS NOT NULL;
            SELECT @sBookingStatusCount = COUNT(1) FROM @tFilterBookingStatus;

            -- 扣數櫃檯
            INSERT INTO @tFilterDebitCounter (wDebitCounterRid)
            SELECT DISTINCT wDebitCounterRid = CAST(LTRIM(RTRIM(item)) AS BIGINT)
            FROM dbo.fnSplit(@sDebitCounter, ',')
            WHERE NULLIF(item, '') IS NOT NULL;
            SELECT @sDebitCounterCount = COUNT(1) FROM @tFilterDebitCounter;
        END;
        ----------------------End Filter--------------------
        
        DECLARE @vResult TABLE (
            wBookingRid     BIGINT PRIMARY KEY,
            wBookingStatus  VARCHAR(5),
            wPaymentMethod  VARCHAR(30),
            wRecordCount    INT
        );

        ;WITH tBooking AS (
            SELECT
                wBookingRid = eb.RowID,
                wDebitDate = eb.wDebitDt,
                wBookingStatus = COALESCE(ae.wBookingStatus, bat.wBookingStatus, cs.wBookingStatus, bf.wBookingStatus, heli.wBookingStatus, lead.wBookingStatus, 
                                          pu.wBookingStatus, pp.wBookingStatus, rest.wBookingStatus, room.wBookingStatus, show.wBookingStatus, tour.wBookingStatus, pkg.wBookingStatus, visa.wBookingStatus),
                wPaymentMethod = COALESCE(ae.wPaymentMethod, bat.wPaymentMethod, cs.wPaymentMethod, bf.wPaymentMethod, heli.wPaymentMethod, lead.wPaymentMethod, 
                                          pu.wPaymentMethod, pp.wPaymentMethod, IIF(rest.RowID IS NULL, NULL, ''), room.wPaymentMethod, show.wPaymentMethod, tour.wPaymentMethod, pkg.wPaymentMethod, visa.wPaymentMethod),
                wStatus = COALESCE(ae.wStatus, bat.wStatus, cs.wStatus, bf.wStatus, heli.wStatus, lead.wStatus, pu.wStatus, pp.wStatus, rest.wStatus, room.wStatus, show.wStatus, tour.wStatus, pkg.wStatus, visa.wStatus)
            FROM CRM.dbo.eBooking AS eb
            LEFT JOIN CRM.dbo.eAdditionalExpense AS ae ON eb.wBookingType = 'ADDITIONALEXPENSES' AND ae.wBookingRefRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingAirTicket AS bat ON eb.wBookingType = 'AIRTICKET' AND bat.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingCheckInService AS cs ON eb.wBookingType = 'CHK_IN_SVC' AND cs.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingFerry AS bf on eb.wBookingType = 'FERRY' AND bf.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingHeli AS heli ON eb.wBookingType = 'HELI' AND heli.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingLeading AS lead ON eb.wBookingType = 'LEADING_SERVICE' AND lead.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingPickUpService AS pu ON eb.wBookingType = 'PickUp_SERVICE' AND pu.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingPrivatePlane AS pp ON eb.wBookingType = 'PP' AND pp.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingRestaurant AS rest ON eb.wBookingType = 'RESTAURANT' AND rest.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingRoom AS room ON eb.wBookingType = 'ROOM' AND room.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingShow AS show ON eb.wBookingType = 'SHOWTICKET' AND show.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingTourGuide AS tour ON eb.wBookingType = 'TOUR' AND tour.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingTravelPackage AS pkg ON eb.wBookingType = 'TRAVEL_PACKAGE' AND pkg.wBookingRid = eb.RowID
            LEFT JOIN CRM.dbo.eBookingVisa AS visa ON eb.wBookingType = 'Visa' AND visa.wBookingRid = eb.RowID
            LEFT JOIN @tFilterBookingType AS fbt ON fbt.wBookingType = eb.wBookingType
            LEFT JOIN @tFilterDebitCounter AS fdc ON fdc.wDebitCounterRid = eb.wDebitCounterRid
            WHERE @sAgentCodeIn = eb.wDebitAgentCodeIn
                AND (@sDebitDtFrom IS NULL OR @sDebitDtFrom <= eb.wDebitDt)
                AND (@sDebitDtTo IS NULL OR @sDebitDtTo >= eb.wDebitDt)
                AND (@sExpTranDtFrom IS NULL OR @sExpTranDtFrom <= eb.wExpDt)
                AND (@sExpTranDtTo IS NULL OR @sExpTranDtTo >= eb.wExpDt)
                AND (@sBookingTypeCount = 0 OR fbt.wBookingType IS NOT NULL)
                AND (@sDebitCounterCount = 0 OR fdc.wDebitCounterRid IS NOT NULL) 
        ),
        tResult AS (
            SELECT
                b.wBookingRid,
                b.wBookingStatus,
                b.wPaymentMethod
            FROM tBooking AS b
            LEFT JOIN @tFilterBookingStatus AS fbs ON fbs.wBookingStatus = b.wBookingStatus
            WHERE b.wStatus IS NOT NULL
                AND b.wBookingStatus IS NOT NULL
                AND (@sStatus IS NULL OR @sStatus = b.wStatus)
                AND (@sBookingStatusCount = 0 OR fbs.wBookingStatus IS NOT NULL)
        ),
        tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        INSERT INTO @vResult(wBookingRid, wBookingStatus, wPaymentMethod, wRecordCount)
        SELECT
            wBookingRid,
            wBookingStatus,
            wPaymentMethod,
            wRecordCount
        FROM tResult, tCount
        OPTION(RECOMPILE);

        INSERT INTO @tResult(
            wBookingSource,
            wBookingRid,
            wBookingRefNo,
            wBookingType,
            wDebitDate,
            wExpTranDate,
            wDebitCounter,
            wDebitAgentCodeDisplay,
            wDebitAgentCodeName,
            wPaymentMethod,
            wBookingStatus,
            wQuantity,
            wCurrency,
            wUnitPrice,
            wTotalAmt,
            wRemark,
            wRecordCount
        )
        SELECT
            wBookingSource = 'CRM',
            wBookingRid = r.wBookingRid,
            wBookingRefNo = eb.wRefNo,
            wBookingType = eb.wBookingType,
            wDebitDate = FORMAT(eb.wDebitDt, 'yyyy-MM-dd'),
            wExpTranDate = FORMAT(eb.wExpDt, 'yyyy-MM-dd'),
            wDebitCounter = ms.wName,
            wDebitAgentCodeDisplay = ma.wAgentCode_Display,
            wDebitAgentCodeName = IIF(@pLangCd = 'en-GB', ma.wEName, ma.wCName),
            wPaymentMethod = N'',
            wBookingStatus = N'',
            wQuantity = 0,
            wCurrency = N'HKD',
            wUnitPrice = 0,
            wTotalAmt = 0,
            wRemark = N'',
            wRecordCount = r.wRecordCount
        FROM @vResult AS r
        INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = r.wBookingRid
        INNER JOIN CRM.dbo.mServiceCounter AS ms ON ms.RowID = eb.wDebitCounterRid
        INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = eb.wDebitAgentCodeIn
        ORDER BY CASE @sSort WHEN 'wExpTranDate ASC'    THEN eb.wExpDt END ASC,
                 CASE @sSort WHEN 'wExpTranDate DESC'   THEN eb.wExpDt END DESC,
                 CASE @sSort WHEN 'wDebitDate ASC'      THEN eb.wDebitDt END ASC,
                 CASE @sSort WHEN 'wDebitDate DESC'     THEN eb.wDebitDt END DESC,
                 CASE @sSort WHEN 'wDebitCounter ASC'   THEN ms.wName END ASC,
                 CASE @sSort WHEN 'wDebitCounter DESC'  THEN ms.wName END DESC,
                 CASE @sSort WHEN 'wPaymentMethod ASC'  THEN r.wPaymentMethod END ASC,
                 CASE @sSort WHEN 'wPaymentMethod DESC' THEN r.wPaymentMethod END DESC,
                 CASE @sSort WHEN 'wBookingRefNo ASC'   THEN eb.wRefNo END ASC,
                 CASE @sSort WHEN 'wBookingRefNo DESC'  THEN eb.wRefNo END DESC,
                 --CASE @sSort WHEN 'wBookingSource ASC'  THEN 1 END ASC,
                 --CASE @sSort WHEN 'wBookingSource DESC' THEN 1 END DESC,
                 CASE @sSort WHEN 'wBookingStatus ASC'  THEN r.wBookingStatus END ASC,
                 CASE @sSort WHEN 'wBookingStatus DESC' THEN r.wBookingStatus END DESC,
                 CASE @sSort WHEN 'wBookingType ASC'    THEN eb.wBookingType END ASC,
                 CASE @sSort WHEN 'wBookingType DESC'   THEN eb.wBookingType END DESC
        OFFSET @pPageSize * (@pPageNum - 1) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);

        -- 其他消費
        UPDATE t
        SET t.wPaymentMethod = ae.wPaymentMethod,
            t.wBookingStatusType = 'ADDITIONAL_EXPENSES_STATUS',
            t.wBookingStatus = ae.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = ae.wCurrcode,
            t.wUnitPrice = ae.wTotalAmt,
            t.wTotalAmt = ae.wTotalAmt,
            t.wRemark = N''
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eAdditionalExpense AS ae ON ae.wBookingRefRid = t.wBookingRid
        WHERE t.wBookingType = 'ADDITIONALEXPENSES';

        -- 機票
        WITH tPassenger AS (
            SELECT
                t.wBookingRid,
                wPassenger = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', p.wEName, p.wCName))
                                    FROM CRM.dbo.ePassengerDetails AS pd
                                    INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                    WHERE pd.wBookingRid = t.wBookingRid FOR XML PATH('')), 1, 1, N'')
            FROM @tResult AS t
            WHERE t.wBookingType = 'AIRTICKET'
        )
        
        UPDATE t
        SET t.wPaymentMethod = bat.wPaymentMethod,
            t.wBookingStatusType = 'AIR_TICKET_BOOKING_STATUS',
            t.wBookingStatus = bat.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = bat.wCurrCode,
            t.wUnitPrice = bat.wTotalAmt,
            t.wTotalAmt = bat.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                    NULLIF(al.wTitle + ',', ','),  -- 航空公司
                    NULLIF(CRM.dbo.fnTrim(NULLIF(da.wCName + '>' + aa.wCName, '>'), '>') + ',', ','),  -- 航線
                    NULLIF(IIF(rout.wTakeOffDt IS NULL, NULL, N'去程：' + FORMAT(rout.wTakeOffDt, 'yyyy-MM-dd HH:mm')) + ',', ','), -- 出發時間
                    NULLIF(rout.wDepartFlightNo + ',', ','), -- 航班
                    NULLIF(ac.wTitle + ',', ','), -- 艙等
                    pd.wPassenger -- 乘客
                    ), N',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingAirTicket AS bat ON bat.wBookingRid = t.wBookingRid
        LEFT JOIN tPassenger AS pd ON pd.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON rout.wType = 'AIRTICKET' AND rout.wTypeRid = bat.RowID AND rout.wLine = 1 AND rout.wStatus = 'A'
        LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
        LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
        LEFT JOIN CRM.dbo.mLookUp AS al ON al.wType = 'AIRLINES' AND al.wCode = rout.wAirline AND al.wLangCd = @pLangCd
        LEFT JOIN CRM.dbo.mLookUp AS ac ON ac.wType = 'AIR_CLASS' AND ac.wCode = rout.wClassCd AND ac.wLangCd = @pLangCd
        WHERE t.wBookingType = 'AIRTICKET';
        
        -- 流動登機
        WITH tPassenger AS (
            SELECT
                t.wBookingRid,
                wPassenger = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', p.wEName, p.wCName))
                                    FROM CRM.dbo.ePassengerDetails AS pd
                                    INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                    WHERE pd.wBookingRid = t.wBookingRid FOR XML PATH('')), 1, 1, N'')
            FROM @tResult AS t
            WHERE t.wBookingType = 'CHK_IN_SVC'
        )

        UPDATE t
        SET t.wPaymentMethod = cs.wPaymentMethod,
            t.wBookingStatusType = 'PRIVATE_PLANE_BOOKING_STATUS',
            t.wBookingStatus = cs.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = cs.wCurrCode,
            t.wUnitPrice = cs.wTotalAmt,
            t.wTotalAmt = cs.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(IIF(cs.wArrivalDt IS NULL, NULL, N'辦理日期：' + FORMAT(cs.wArrivalDt, 'yyyy-MM-dd HH:mm')) + ',', ','),
                pd.wPassenger), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingCheckInService AS cs ON cs.wBookingRid = t.wBookingRid
        LEFT JOIN tPassenger AS pd ON pd.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'CHK_IN_SVC';

        -- 船票
        WITH tFerryRoute AS (
            SELECT 
                mr.RowID,
                wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
            FROM CRM.dbo.mRoute AS mr
            INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = @pLangCd AND mr.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
            INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = @pLangCd AND mr.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'
        )

        UPDATE t
        SET t.wPaymentMethod = bf.wPaymentMethod,
            t.wBookingStatusType = 'FERRY_STATUS',
            t.wBookingStatus = bf.wBookingStatus,
            t.wQuantity = bf.wQuantity,
            t.wCurrency = bf.wCurrCode,
            t.wUnitPrice = bf.wUnitAmt,
            t.wTotalAmt = bf.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(fr.wRouteTitle + ',', ','),
                NULLIF(fc.wTitle + ',', ','),
                FORMAT(bf.wDepartDt, 'yyyy-MM-dd HH:mm')), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingFerry AS bf ON bf.wBookingRid = t.wBookingRid
        LEFT JOIN tFerryRoute AS fr ON fr.RowID = bf.wRouteRid
        LEFT JOIN CRM.dbo.mLookUp AS fc ON fc.wType = 'FERRY_CLASS' AND fc.wCode = bf.wClassCd AND fc.wLangCd = @pLangCd
        WHERE t.wBookingType = 'FERRY';

        -- 直升機
        WITH tPassenger AS (
            SELECT
                t.wBookingRid,
                wPassenger = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', p.wEName, p.wCName))
                                    FROM CRM.dbo.ePassengerDetails AS pd
                                    INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                    WHERE pd.wBookingRid = t.wBookingRid FOR XML PATH('')), 1, 1, N'')
            FROM @tResult AS t
            WHERE t.wBookingType = 'HELI'
        ),
        tHeliRoute AS (
            SELECT 
                mr.RowID,
                wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
            FROM CRM.dbo.mRoute AS mr
            INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = @pLangCd AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
            INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = @pLangCd AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION'
        )

        UPDATE t
        SET t.wPaymentMethod = heli.wPaymentMethod,
            t.wBookingStatusType = 'HELICOPTER_BOOKING_STATUS',
            t.wBookingStatus = heli.wBookingStatus,
            t.wQuantity = IIF(heli.wIsCharteredFlight = 'Y', 1, heli.wQuantity),
            t.wCurrency = heli.wCurrCode,
            t.wUnitPrice = heli.wUnitAmt,
            t.wTotalAmt = heli.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(hr.wRouteTitle + ',', ','),
                NULLIF(FORMAT(heli.wDepartDt, 'yyyy-MM-dd HH:mm') + ',', ','),
                pd.wPassenger), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingHeli AS heli ON heli.wBookingRid = t.wBookingRid
        LEFT JOIN tPassenger AS pd ON pd.wBookingRid = t.wBookingRid
        LEFT JOIN tHeliRoute AS hr ON hr.RowID = heli.wRouteRid
        WHERE t.wBookingType = 'HELI';

        -- 警察開路
        UPDATE t
        SET t.wPaymentMethod = lead.wPaymentMethod,
            t.wBookingStatusType = 'LEADING_SERVICE_STATUS',
            t.wBookingStatus = lead.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = lead.wCurrCode,
            t.wUnitPrice = lead.wTotalAmt,
            t.wTotalAmt = lead.wTotalAmt,
            t.wRemark = N''
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingLeading AS lead ON lead.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'LEADING_SERVICE';

        -- 機場服務
        UPDATE t
        SET t.wPaymentMethod = ps.wPaymentMethod,
            t.wBookingStatusType = 'PICK_UP_SERVICE_STATUS',
            t.wBookingStatus = ps.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = ps.wCurrCode,
            t.wUnitPrice = ps.wTotalAmt,
            t.wTotalAmt = ps.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(CRM.dbo.fnTrim(NULLIF(da.wCName + '>' + aa.wCName, '>'), '>') + ',', ','),
                NULLIF(FORMAT(ps.wApplyDt, 'yyyy-MM-dd HH:mm') + ',', ','),
                NULLIF((CASE ps.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE '' END) + ',', ','),
                IIF(NULLIF(eb.wAsstBooker, '') IS NULL, NULL, N'代訂人:' + eb.wAsstBooker + ','),
                IIF(NULLIF(eb.wAssBookerTel, '') IS NULL, NULL, N'電話：' + eb.wAssBookerTel + ','),
                N'現金單號：' + ps.wReceiptNo,
                '(' + eb.wRefNo + ')'
                ), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = t.wBookingRid
        INNER JOIN CRM.dbo.eBookingPickUpService AS ps ON ps.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = ps.wDepartAirport
        LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = ps.wDestination
        WHERE t.wBookingType = 'PickUp_SERVICE';

        -- 私人飛機
         WITH tPassenger AS (
            SELECT
                t.wBookingRid,
                wPassenger = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', p.wEName, p.wCName))
                                    FROM CRM.dbo.ePassengerDetails AS pd
                                    INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                    WHERE pd.wBookingRid = t.wBookingRid FOR XML PATH('')), 1, 1, N'')
            FROM @tResult AS t
            WHERE t.wBookingType = 'PP'
        )

        UPDATE t
        SET t.wPaymentMethod = pp.wPaymentMethod,
            t.wBookingStatusType = 'PRIVATE_PLANE_BOOKING_STATUS',
            t.wBookingStatus = pp.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = pp.wCurrCode,
            t.wUnitPrice = pp.wTotalAmt,
            t.wTotalAmt = pp.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(CRM.dbo.fnTrim(NULLIF(da.wCName + '>' + aa.wCName, '>'), '>') + ',', ','),
                NULLIF(IIF(pprd.wTakeOffDt IS NULL, NULL, N'去程：' + FORMAT(pprd.wTakeOffDt, 'yyyy-MM-dd HH:mm')) + ',', ','),
                pd.wPassenger), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingPrivatePlane AS pp ON pp.wBookingRid = t.wBookingRid
        LEFT JOIN tPassenger AS pd ON pd.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.ePrivatePlaneRouteDtl AS pprd ON pprd.wBookingPrivatePlaneRid = pp.RowID AND pprd.wLine = 1 AND pprd.wStatus = 'A'
        LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pprd.wDepartureAirportRid
        LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pprd.wArrivalAirportRid
        WHERE t.wBookingType = 'PP';

        -- 餐廳
        UPDATE t
        SET t.wPaymentMethod = '',
            t.wBookingStatusType = 'RESTAURANT_BOOKING_STATUS',
            t.wBookingStatus = br.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = '',
            t.wUnitPrice = br.wMinCharge,
            t.wTotalAmt = br.wMinCharge,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(r.wName + ',', ','),
                NULLIF(FORMAT(br.wBookingDt, 'yyyy-MM-dd HH:mm') + ',', ','),
                IIF(br.wNoOfPpl <= 0, NULL, N'客人數目：' + CAST(br.wNoOfPpl AS VARCHAR))
                ), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingRestaurant AS br ON br.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
        WHERE t.wBookingType = 'RESTAURANT';

        -- 房間
         WITH tPassenger AS (
            SELECT
                t.wBookingRid,
                wPassenger = STUFF((SELECT CONCAT(',', IIF(@pLangCd = 'en-GB', p.wEName, p.wCName))
                                    FROM CRM.dbo.ePassengerDetails AS pd
                                    INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                    WHERE pd.wRoomBookingRid = br.RowID FOR XML PATH('')), 1, 1, N'')
            FROM @tResult AS t
            INNER JOIN CRM.dbo.eBookingRoom AS br ON br.wBookingRid = t.wBookingRid
            WHERE t.wBookingType = 'ROOM'
        )

        UPDATE t
        SET t.wBookingRid = br.RowID, -- 房間預訂比較特殊，需要的參數為eBookingRoom.RowID
            t.wPaymentMethod = br.wPaymentMethod,
            t.wBookingStatusType = 'ROOM_BOOKING_STATUS',
            t.wBookingStatus = br.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = br.wCurrCode,
            t.wUnitPrice = br.wTotalAmount,
            t.wTotalAmt = br.wTotalAmount,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(h.wName + NULLIF(hr.wName, '') + ',', ','),
                N'入住日期：' + FORMAT(br.wStartDate, 'yyyy-MM-dd') + ',',
                N'退房日期：' + FORMAT(br.wEndtDate, 'yyyy-MM-dd') + ',',
                IIF(pd.wPassenger IS NULL, NULL, N'登記人：' + pd.wPassenger)
                ), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingRoom AS br ON br.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.mHotel AS h ON h.RowID = br.wHotelRid
        LEFT JOIN CRM.dbo.mHotelRoom AS hr ON hr.RowID = br.wHotelRoomRid
        LEFT JOIN tPassenger AS pd ON pd.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'ROOM';

        -- 門票
        WITH tShowTicket AS (
            SELECT
                t.wBookingRid,
                wTicket = STUFF((
                    SELECT CONCAT(N', ', price.wTicketType, '-', CAST(bst.wQuantity AS VARCHAR), N'張') 
                    FROM CRM.dbo.eBookingShowTicket AS bst
                    INNER JOIN CRM.dbo.mShowTicketPrice AS price ON price.RowID = bst.wShowTicketPriceRid
                    WHERE bst.wQuantity > 0 AND bst.wBookingShowRid = bs.RowID FOR XML PATH('')), 1, 2, N'')
            FROM @tResult AS t
            INNER JOIN CRM.dbo.eBookingShow AS bs ON bs.wBookingRid = t.wBookingRid
            WHERE t.wBookingType = 'SHOWTICKET'
        )

        UPDATE t
        SET t.wPaymentMethod = bs.wPaymentMethod,
            t.wBookingStatusType = 'PERFORMANCE_TICKET_STATUS',
            t.wBookingStatus = bs.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = bs.wCurrCode,
            t.wUnitPrice = bs.wTotalAmt,
            t.wTotalAmt = bs.wTotalAmt,
            t.wRemark = CRM.dbo.fnTrim(CONCAT(
                NULLIF(show.wName + ',', ','),
                NULLIF(FORMAT(bs.wShowDt, 'yyyy-MM-dd HH:mm') + ',', ','),
                st.wTicket), ',')
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingShow AS bs ON bs.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.mShow AS show ON show.RowID = bs.wShowRid
        LEFT JOIN tShowTicket AS st ON st.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'SHOWTICKET';

        -- 導遊
        UPDATE t
        SET t.wPaymentMethod = tour.wPaymentMethod,
            t.wBookingStatusType = 'TOUR_GUIDE_STATUS',
            t.wBookingStatus = tour.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = tour.wCurrCode,
            t.wUnitPrice = tour.wTotalAmt,
            t.wTotalAmt = tour.wTotalAmt,
            t.wRemark = IIF(NULLIF(tour.wRegion, '') IS NULL, N'', N'地區：' + region.wTitle )
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingTourGuide AS tour ON tour.wBookingRid = t.wBookingRid
        LEFT JOIN CRM.dbo.mLookUp AS region ON region.wType = 'REGION' AND region.wCode = tour.wRegion AND region.wLangCd = @pLangCd
        WHERE t.wBookingType = 'TOUR';

        -- 旅遊套票
        UPDATE t
        SET t.wPaymentMethod = pkg.wPaymentMethod,
            t.wBookingStatusType = 'TRAVEL_PACKAGE_STATUS',
            t.wBookingStatus = pkg.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = pkg.wCurrCode,
            t.wUnitPrice = pkg.wTotalAmt,
            t.wTotalAmt = pkg.wTotalAmt,
            t.wRemark = N''
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingTravelPackage AS pkg ON pkg.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'TRAVEL_PACKAGE';

        -- 簽證
        UPDATE t
        SET t.wPaymentMethod = visa.wPaymentMethod,
            t.wBookingStatusType = 'VISA_APPLICATION_STATUS',
            t.wBookingStatus = visa.wBookingStatus,
            t.wQuantity = 1,
            t.wCurrency = visa.wCurrCode,
            t.wUnitPrice = visa.wTotalAmt,
            t.wTotalAmt = visa.wTotalAmt,
            t.wRemark = N''
        FROM @tResult AS t
        INNER JOIN CRM.dbo.eBookingVisa AS visa ON visa.wBookingRid = t.wBookingRid
        WHERE t.wBookingType = 'Visa';

        SELECT 
            wBookingSource,
            wBookingRid,
            wBookingRefNo,
            wBookingType,
            wBookingTypeName = CRM.dbo.fnGetBookingTypeName(t.wBookingType),
            wDebitDate,
            wExpTranDate,
            wDebitCounter,
            wDebitAgentCodeDisplay,
            t.wDebitAgentCodeName,
            wPaymentMethod = pm.wTitle,
            wBookingStatus = bs.wTitle,
            wQuantity,
            wCurrency,
            wUnitPrice,
            wTotalAmt,
            wRemark,
            wRecordCount
        FROM @tResult AS t
        LEFT JOIN CRM.dbo.mLookUp AS bs ON bs.wType = t.wBookingStatusType AND bs.wCode = t.wBookingStatus AND bs.wLangCd = @pLangCd
        LEFT JOIN CRM.dbo.mLookUp AS pm ON pm.wType = 'PAYMENT_TYPE' AND pm.wCode = t.wPaymentMethod AND pm.wLangCd = @pLangCd;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END;
GO
