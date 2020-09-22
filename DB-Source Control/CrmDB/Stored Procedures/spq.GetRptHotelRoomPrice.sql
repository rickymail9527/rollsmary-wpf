SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptHotelRoomPrice]
    @pXML       XML,
    @pLangCd    VARCHAR(10),
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
      --  DECLARE @vResult TABLE (
      --      wHotelCode  VARCHAR(32),
      --      wHotelName  NVARCHAR(256),
      --      wRoomCode   VARCHAR(32),
      --      wRoomName   NVARCHAR(256),
      --      wDate       DATE,
      --      wDateString NVARCHAR(16),
      --      wWeekday    NVARCHAR(8),
      --      wCurrCode   VARCHAR(16),
      --      wPrice      NUMERIC(18,4),
		    --wCost		  NUMERIC(18,4),
      --      wIsSpecial  VARCHAR(1)
      --  );

      --  SELECT * FROM @vResult;
        -----------------------------------------------------------
        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();
        DECLARE @vHotel TABLE (RowID BIGINT PRIMARY KEY);
        
        DECLARE @pStartDate DATE,
                @pEndDate   DATE,
                @pHotel     VARCHAR(MAX);

        SELECT  @pStartDate = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(10)'), ''),
                @pEndDate   = NULLIF(T.tmp.value('@wEndDate',   'VARCHAR(10)'), ''),
                @pHotel     = NULLIF(T.tmp.value('@wHotel',     'VARCHAR(MAX)'), '')
        FROM @pXML.nodes('Filter') T(tmp);

        IF @pHotel IS NOT NULL
        BEGIN
            DECLARE @vXML XML;

            SET @vXML = CONVERT(XML,'<DataSet><Record>' + REPLACE(@pHotel, ',', '</Record><Record>') + '</Record></DataSet>');

            INSERT INTO @vHotel ( RowID )
            SELECT tmp.RowID
            FROM (
                SELECT RowID = T.tmp.value('.', 'BIGINT')
                FROM @vXML.nodes('DataSet/Record') T(tmp)
            ) tmp 
            WHERE tmp.RowID IS NOT NULL 
            GROUP BY tmp.RowID;
        END

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        IF @pErrMsg = '' AND @pStartDate IS NULL
            SET @pErrMsg = N'開始日期不能為空';

        IF @pErrMsg = '' AND @pEndDate IS NULL
            SET @pErrMsg = N'結束日期不能為空';

        IF @pErrMsg = '' AND @pStartDate > @pEndDate
            SET @pErrMsg = N'開始日期不能大於結束日期';

        IF @pErrMsg = '' AND DATEDIFF(DAY, @pStartDate, @pEndDate) > 31
            SET @pErrMsg = N'日期範圍不能超過一個月';

        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END

        -- 日期範圍拆分Daily
        --------------------------------------------------------------
        CREATE TABLE #vCheckInDate (wDate DATE PRIMARY KEY, wWeekday NVARCHAR(8));
        
        DECLARE @sDay DATE = @pStartDate;
        
        DECLARE @sOldLanguage NVARCHAR(128) = @@LANGUAGE;

        IF @pLangCd = 'en-GB'
        BEGIN
            SET LANGUAGE N'english';
        END
        ELSE
        BEGIN
             SET LANGUAGE N'繁體中文';
        END

        WHILE @sDay <= @pEndDate
        BEGIN
            INSERT INTO #vCheckInDate (wDate, wWeekday) VALUES(@sDay, DATENAME(WEEKDAY, @sDay));

            SET @sDay = DATEADD(DAY, 1, @sDay);
        END

        SET LANGUAGE @sOldLanguage;
        --------------------------------------------------------------

         CREATE TABLE #vResult  (
            RowNum      INT IDENTITY(1, 1),
            wHotelCode  VARCHAR(32),
            wHotelName  NVARCHAR(256),
            wRoomRID    BIGINT,
            wRoomCode   VARCHAR(32),
            wRoomName   NVARCHAR(256),
            wDate       DATE,
            wWeekday    NVARCHAR(8),
            wCurrCode   VARCHAR(16),
            wPrice      NUMERIC(18,4),
			wCost		NUMERIC(18,4),
            wIsSpecial  VARCHAR(1)
        );

        ;WITH cteRoomPrice AS (
            SELECT  wHotelRID  = h.RowID, 
                    wHotelCode = h.wCode,
                    wHotelName = h.wName,
                    wRoomCode  = hr.wCode,
                    wRoomName  = hr.wName,
                    price.wHotelRoomRid,
                    ci.wDate,
                    ci.wWeekday
            FROM dbo.eHotelRoomPricing price
            INNER JOIN dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = price.wHotelRoomRid AND hr.wStatus = 'A'
            INNER JOIN dbo.mHotel h WITH(NOLOCK) ON h.RowID = hr.wHotelRid AND h.wStatus = 'A'
            INNER JOIN @vHotel vh ON vh.RowID = h.RowID
            CROSS JOIN #vCheckInDate ci
            WHERE price.wStatus = 'A'
                AND price.wStartDate <= ci.wDate
                AND (price.wEndDate IS NULL OR ci.wDate <= price.wEndDate)
            GROUP BY h.RowID,
                     h.wCode,
                     h.wName,
                     hr.wCode,
                     hr.wName,
                     price.wHotelRoomRid,
                     ci.wDate,
                     ci.wWeekday
        )
        
        INSERT INTO #vResult (
            wHotelCode,
            wHotelName,
            wRoomRID,
            wRoomCode,
            wRoomName,
            wDate,
            wWeekday
        )
        SELECT  wHotelCode,
                wHotelName,
                wHotelRoomRid,
                wRoomCode,
                wRoomName,
                wDate,
                wWeekday
        FROM cteRoomPrice;

        ;WITH cteRoomPrice AS (
            SELECT  RowNum = ROW_NUMBER() OVER (PARTITION BY r.wRoomRID, r.wDate ORDER BY price.wIsSpecialDate DESC, price.wCrtDt DESC),
                    r.wRoomRID, 
                    r.wDate,
                    wCurrCode  = price.wCurrCode,
                    wIsSpecial = price.wIsSpecialDate,
                    wPrice     = CASE DATEPART(WEEKDAY, r.wDate) WHEN 1 THEN price.wSunRoomPrice
                                                                 WHEN 2 THEN price.wMonRoomPrice
                                                                 WHEN 3 THEN price.wTueRoomPrice
                                                                 WHEN 4 THEN price.wWedRoomPrice
                                                                 WHEN 5 THEN price.wThuRoomPrice
                                                                 WHEN 6 THEN price.wFriRoomPrice
                                                                 WHEN 7 THEN price.wSatRoomPrice
                                                                 ELSE NULL END,
					wCost      = CASE DATEPART(WEEKDAY, r.wDate) WHEN 1 THEN price.wSunRoomCost
																 WHEN 2 THEN price.wMonRoomCost
                                                                 WHEN 3 THEN price.wTueRoomCost
                                                                 WHEN 4 THEN price.wWedRoomCost
                                                                 WHEN 5 THEN price.wThuRoomCost
                                                                 WHEN 6 THEN price.wFriRoomCost
                                                                 WHEN 7 THEN price.wSatRoomCost
																 ELSE NULL END
            FROM #vResult r
            INNER JOIN CRM.dbo.eHotelRoomPricing price WITH(NOLOCK) ON  price.wHotelRoomRid = r.wRoomRID AND price.wStartDate <= r.wDate AND (price.wEndDate IS NULL OR r.wDate <= price.wEndDate)
        )
        
        UPDATE r
        SET wCurrCode   = price.wCurrCode,
            wPrice      = price.wPrice,
			wCost		= price.wCost,
            wIsSpecial  = price.wIsSpecial
        FROM #vResult r
        INNER JOIN cteRoomPrice price ON price.wRoomRID = r.wRoomRID AND price.wDate = r.wDate AND price.RowNum = 1;

        IF @pLangCd = 'en-GB'
        BEGIN
            SELECT wHotelCode,
                   wHotelName,
                   wRoomCode,
                   wRoomName,
                   wDate,
                   wDateString = FORMAT(wDate, 'M-d'),
                   wWeekday,
                   wCurrCode,
                   wPrice,
				   wCost,
                   wIsSpecial
            FROM #vResult;
        END
        ELSE
        BEGIN
            SELECT wHotelCode,
                   wHotelName,
                   wRoomCode,
                   wRoomName,
                   wDate,
                   wDateString = FORMAT(wDate, N'M月d日'),
                   wWeekday,
                   wCurrCode,
                   wPrice,
				   wCost,
                   wIsSpecial
            FROM #vResult;
        END
        
        IF OBJECT_ID('tempdb..#vCheckInDate') IS NOT NULL
            DROP TABLE #vCheckInDate;

        IF OBJECT_ID('tempdb..#vRoomPrice') IS NOT NULL
            DROP TABLE #vRoomPrice;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
