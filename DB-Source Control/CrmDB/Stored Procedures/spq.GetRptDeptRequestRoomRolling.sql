SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptDeptRequestRoomRolling]
    @pXML       XML,
    @pLangCd    VARCHAR(10),
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
        --DECLARE @vResult TABLE (
        --    wAgentCodeIn        VARCHAR(14) NOT NULL,
        --    wAgentCode_Display  NVARCHAR(30) NOT NULL,
        --    wAgentCodeName      NVARCHAR(50) NOT NULL,
        --    wAgentType          NVARCHAR(50) NOT NULL,
        --    wAgentLevel         NVARCHAR(50) NOT NULL,
        --    wHotelName          NVARCHAR(100) NOT NULL,
        --    wCompanyName        NVARCHAR(30) NOT NULL,
        --    wAgentRollingAmt    NUMERIC(18, 4),
        --    wAgentWinLossAmt    NUMERIC(18, 4),
        --    wCurrCode           VARCHAR(30),
        --    wCompRollingAmt     NUMERIC(18, 4),
        --    wCompWinLossAmt     NUMERIC(18, 4),
        --    wDate               DATE NOT NULL,
        --    wBookedRoomQty      INT NOT NULL
        --);

        --SELECT * FROM @vResult;
        -----------------------------------------------------------

        DECLARE @vHotel TABLE (RowID BIGINT PRIMARY KEY);
        DECLARE @vCompany TABLE (wCompNo INT PRIMARY KEY);

        DECLARE @vXML XML;

        DECLARE @pAgentCodeIn   VARCHAR(14),
                @pStartDate     DATE,
                @pEndDate       DATE,
                @pHotelRid      VARCHAR(MAX),
                @pCompNo        VARCHAR(MAX);

        SELECT @pAgentCodeIn    = T.tmp.value('@wAgentCodeIn',      'VARCHAR(14)'),
               @pStartDate      = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(10)'), ''),
               @pEndDate        = NULLIF(T.tmp.value('@wEndDate',   'VARCHAR(10)'), ''),
               @pHotelRid       = T.tmp.value('@wHotelRid',         'VARCHAR(MAX)'),
               @pCompNo         = T.tmp.value('@wCompNo',           'VARCHAR(MAX)')
        FROM @pXML.nodes('Filter') T(tmp);
        
        SET @pAgentCodeIn   = NULLIF(@pAgentCodeIn, '');
        SET @pHotelRid      = NULLIF(@pHotelRid, '');
        SET @pCompNo        = NULLIF(@pCompNo, '');

        IF @pHotelRid IS NOT NULL
        BEGIN
            SET @vXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pHotelRid, ',', '</Record><Record>') + '</Record></DataSet>');

            INSERT INTO @vHotel(RowID)
            SELECT CONVERT(BIGINT, tmp.RowID) FROM (
                SELECT RowID = T.tmp.value('.', 'VARCHAR(64)')
                FROM @vXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE RowID IS NOT NULL AND RowID <> '' GROUP BY tmp.RowID;
        END;

        IF @pCompNo IS NOT NULL
        BEGIN
            SET @vXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pCompNo, ',', '</Record><Record>') + '</Record></DataSet>');

            INSERT INTO @vCompany ( wCompNo )
            SELECT CONVERT(INT, tmp.wCompNo) FROM (
                SELECT wCompNo = T.tmp.value('.', 'VARCHAR(64)')
                FROM @vXML.nodes('DataSet/Record') T(tmp)
            ) tmp WHERE tmp.wCompNo IS NOT NULL AND tmp.wCompNo <> '' GROUP BY tmp.wCompNo;
        END
        
        SET @pErrMsg = '';
        SET @pErrCode = 0;

        IF @pErrMsg = '' AND @pStartDate IS NULL
            SET @pErrMsg = N'開始日期不能為空';

        IF @pErrMsg = '' AND @pEndDate IS NULL
            SET @pErrMsg = N'結束日期不能為空';
            
        IF @pErrMsg = '' AND DATEDIFF(DAY, @pStartDate, @pEndDate) > 31
            SET @pErrMsg = N'日期範圍不能超過一個月';

        IF @pErrMsg <> ''
            SET @pErrCode = 50001;
        
        IF @pErrMsg = ''
        BEGIN
            -- 把時間段轉成每一日（計算每一日轉碼數）
            -----------------------------------------------------------
            CREATE TABLE #vDate(wDate DATE PRIMARY KEY);

            DECLARE @sDay DATE = @pStartDate;
            WHILE @sDay <= @pEndDate
            BEGIN
                INSERT INTO #vDate ( wDate ) VALUES (@sDay);

                SET @sDay = DATEADD(DAY, 1, @sDay);
            END

            -- 篩選條件的入住記錄
            -----------------------------------------------------------
            CREATE TABLE #vResult ( 
                wAgentCodeIn    VARCHAR(14), 
                wCompNo         INT,
                wDate           DATE, 
                wHotelRid       BIGINT, 
                wBookedRoomQty  INT 
                PRIMARY KEY (wAgentCodeIn, wCompNo, wDate, wHotelRid)
            );

            INSERT INTO #vResult (
                wAgentCodeIn, 
                wCompNo, 
                wDate, 
                wHotelRid,
                wBookedRoomQty
            )
            SELECT  req.wAgentCodeIn,
                    ISNULL(sc.wRollexCompNo, 0),
                    d.wDate,
                    resp.wHotelRid,
                    wBookedRoomQty = SUM(resp.wBigBedQty + resp.wTwinBedQty + resp.wSuiteRoom1Qty + resp.wSuiteRoom2Qty + resp.wSuiteRoom3Qty)
            FROM dbo.eDeptReqRoom req
            INNER JOIN dbo.eDeptRespRoom resp ON resp.wDeptReqRoomRid = req.RowID
            INNER JOIN dbo.mHotel mh ON mh.RowID = resp.wHotelRid
            LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = mh.wDebitServiceCounter
            LEFT JOIN @vHotel vh ON vh.RowID = resp.wHotelRid
            LEFT JOIN @vCompany vc ON vc.wCompNo = sc.wRollexCompNo
            CROSS JOIN #vDate d
            WHERE req.wStatus = 'A'
                AND resp.wStatus = 'A'
                AND resp.wRepStatus = 'C'
                AND resp.wDeptStatus NOT IN ('CS_ST', 'CS_MM')
                AND (@pAgentCodeIn IS NULL OR @pAgentCodeIn = req.wAgentCodeIn)
                AND (@pHotelRid IS NULL OR vh.RowID IS NOT NULL)
                AND (@pCompNo IS NULL OR vc.wCompNo IS NOT NULL)
                AND (resp.wStartDate <= d.wDate AND d.wDate < resp.wEndDate)
            GROUP BY req.wAgentCodeIn, sc.wRollexCompNo, d.wDate, resp.wHotelRid
            OPTION(RECOMPILE);
            -----------------------------------------------------------
            
            -- 戶口級別
            --------------------------------------------------------------------------------
            DECLARE @vAgentLevelType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentLevelType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
	        --------------------------------------------------------------------------------

            -- 戶口類型
            --------------------------------------------------------------------------------
            DECLARE @vAgentType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentType('zh-TW');
            --------------------------------------------------------------------------------

            -- 戶口身份（只需要取有投訴/需求的戶口）
            -----------------------------------------------------------------------
            CREATE TABLE #vAgentIdentity (
                wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
                wShareLevel     INT,
                wAgentLevel     INT,
                wAgentType      VARCHAR(15),
                wDirectCredit   CHAR(1),
                wIsDownLevel    CHAR(1),
                wIsCapital      CHAR(1),
                wIsCredit       CHAR(1),
                wAgentIdentity  VARCHAR(20)
            );

            SET @vXML = (SELECT wAgentCodeIn FROM #vResult GROUP BY wAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet'));

            INSERT INTO #vAgentIdentity EXEC RollsMary.spq.GetAgentIdentity @pXML = @vXML;
            -----------------------------------------------------------------------

            -- 入住期間每一日總轉碼數
            -----------------------------------------------------------
            CREATE TABLE #vAgentRollingDay (
                wAgentCodeIn VARCHAR(14),
                wDate DATE,
                PRIMARY KEY (wAgentCodeIn, wDate)
            );

            INSERT INTO #vAgentRollingDay (
                wAgentCodeIn,
                wDate
            )
            SELECT  wAgentCodeIn,
                    wDate 
            FROM #vResult
            GROUP BY wAgentCodeIn, wDate;

            SELECT vard.wAgentCodeIn,
                   vard.wDate,
                   wCurrCode = 'HKD',
                   wRollingHKD = SUM(abrd.wRollingAPlayHKD + abrd.wRollingBPlayHKD),
                   wWinLossHKD = SUM(abrd.wWinLossAPlayHKD + abrd.wWinLossBPlayHKD)
            INTO #vAgentRollingResult
            FROM #vAgentRollingDay vard
            INNER JOIN RollsMary.dbo.mAgentBalRollingDay abrd ON abrd.wAgentCodeIn = vard.wAgentCodeIn AND abrd.wDate = vard.wDate
            GROUP BY vard.wAgentCodeIn, vard.wDate;
            -----------------------------------------------------------

            -- 入住期間每一日場館轉碼數
            -----------------------------------------------------------
            CREATE TABLE #vCompRollingDay (
                wAgentCodeIn VARCHAR(14), 
                wCompNo INT, 
                wDate DATE
                PRIMARY KEY(wAgentCodeIn, wCompNo, wDate)
            );

            INSERT INTO #vCompRollingDay (
                wAgentCodeIn,
                wCompNo,
                wDate
            )
            SELECT  wAgentCodeIn, 
                    wCompNo, 
                    wDate 
            FROM #vResult 
            WHERE wCompNo > 0
            GROUP BY wAgentCodeIn, wCompNo, wDate;

            SELECT vcrd.wAgentCodeIn, 
                   vcrd.wCompNo, 
                   vcrd.wDate,
                   wCurrCode = 'HKD',
                   wRollingHKD = SUM(abrd.wRollingAPlayHKD + abrd.wRollingBPlayHKD),
                   wWinLossHKD = SUM(abrd.wWinLossAPlayHKD + abrd.wWinLossBPlayHKD)
            INTO #vCompRollingResult
            FROM #vCompRollingDay vcrd
            INNER JOIN RollsMary.dbo.mAgentBalRollingDay abrd ON abrd.wAgentCodeIn = vcrd.wAgentCodeIn AND abrd.wCompNo = vcrd.wCompNo AND abrd.wDate = vcrd.wDate
            GROUP BY vcrd.wAgentCodeIn, vcrd.wCompNo, vcrd.wDate;
            -----------------------------------------------------------

            SELECT  ma.wAgentCodeIn,
                    ma.wAgentCode_Display,
                    wAgentCodeName = ma.wCName,
                    wAgentType = ISNULL(vai.wTitle, ''),
                    wAgentLevel = ISNULL(val.wTitle, ''),
                    wHotelName = mh.wName,
                    wCompanyName = ISNULL(mc.wCName, ''),
                    wAgentRollingAmt = ISNULL(varr.wRollingHKD, 0) / 10000.0,
                    wAgentWinLossAmt = ISNULL(varr.wWinLossHKD, 0) / 10000.0,
                    wCurrCode   = IIF(mc.wCName IS NULL, NULL, ISNULL(vcrr.wCurrCode, 'HKD')),
                    wCompRollingAmt = IIF(mc.wCName IS NULL, NULL, ISNULL(vcrr.wRollingHKD, 0) / 10000.0),
                    wCompWinLossAmt = IIF(mc.wCName IS NULL, NULL, ISNULL(vcrr.wWinLossHKD, 0) / 10000.0),
                    r.wDate,
                    r.wBookedRoomQty
            FROM #vResult r
            INNER JOIN dbo.mHotel mh ON mh.RowID = r.wHotelRid
            INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = r.wAgentCodeIn
            LEFT JOIN dbo.mServiceCounter sc ON sc.RowID = mh.wDebitServiceCounter
            LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = sc.wRollexCompNo
            LEFT JOIN #vAgentRollingResult varr ON varr.wAgentCodeIn = r.wAgentCodeIn AND varr.wDate = r.wDate -- 總轉碼
            LEFT JOIN #vCompRollingResult vcrr ON vcrr.wAgentCodeIn = r.wAgentCodeIn AND vcrr.wCompNo = r.wCompNo AND vcrr.wDate = r.wDate -- 場館轉碼
            LEFT JOIN #vAgentIdentity ai ON ai.wAgentCodeIn = r.wAgentCodeIn
            LEFT JOIN @vAgentType vai ON vai.wCode = ai.wAgentIdentity -- 身份
            LEFT JOIN @vAgentLevelType val ON val.wCode = ma.wAccountType -- 級別
            ORDER BY r.wDate desc;
        END

        IF OBJECT_ID('tempdb..#vDate') IS NOT NULL
            DROP TABLE #vDate;

        IF OBJECT_ID('tempdb..#vAgentRollingDay') IS NOT NULL
            DROP TABLE #vAgentRollingDay;

        IF OBJECT_ID('temp..#vAgentRollingResult') IS NOT NULL
            DROP TABLE #vAgentRollingResult;

        IF OBJECT_ID('tempdb..#vCompRollingDay') IS NOT NULL
            DROP TABLE #vCompRollingDay;

        IF OBJECT_ID('tempdb..#vCompRollingResult') IS NOT NULL
            DROP TABLE #vCompRollingResult;

        IF OBJECT_ID('tempdb..#vAgentIdentity') IS NOT NULL
            DROP TABLE #vAgentIdentity;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
