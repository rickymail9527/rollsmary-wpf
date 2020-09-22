SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptMDWinLossInfo_AchieveChart] (
    /*
		EXEC [spq].[GetRptMDV4WinLossInfo_AchieveChart] '1000010180', '201808', 'N'
	*/
    @pAgentCodeIn  VARCHAR(14),
    @pYearMth	    VARCHAR(6),
    @pShowSubLevel VARCHAR(1)
)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '2800029316',
--        @pYearMth VARCHAR(6) = '201905',
--        @pShowSubLevel VARCHAR(1) = 'N';
BEGIN
    --返回的table
    DECLARE @sRtnTable AS TABLE
    (
        wGroupType        VARCHAR(30),
        wGroupCode        VARCHAR(50),
        wGroupName        NVARCHAR(20),
        wAllRollingHKD    NUMERIC(18, 4),
        wCurMthRollingHKD NUMERIC(18, 4),
        wSeasonRollingHKD NUMERIC(18, 4),
        wCurrCode         VARCHAR(3)
    );
    --SELECT * FROM @sRtnTable;
    --RETURN;

    CREATE TABLE #sGroupLst
    (
		wCurrCode VARCHAR(3),
        wGroupType VARCHAR(30),
        wGroupCode VARCHAR(50),
        wGroupName NVARCHAR(20)
    );
    INSERT INTO #sGroupLst
    VALUES
    ('HKD', 'Area', 'Area_Cambodia', N'柬埔寨'),
    ('HKD', 'Area', 'Area_Australia', N'澳洲'),
    ('HKD', 'Area', 'Area_Macau', N'澳門'),
    ('HKD', 'Area', 'Area_Philippines', N'菲律賓'),
    ('HKD', 'Area', 'Area_Vietnam', N'越南'),
    ('HKD', 'Area', 'Area_Korea', N'韓國'),
    ('HKD', 'Area', 'Area_Foreign', N'海外點'),
	('CNY', 'Area', 'Area_Cambodia', N'柬埔寨'),
    ('CNY', 'Area', 'Area_Australia', N'澳洲'),
    ('CNY', 'Area', 'Area_Macau', N'澳門'),
    ('CNY', 'Area', 'Area_Philippines', N'菲律賓'),
    ('CNY', 'Area', 'Area_Vietnam', N'越南'),
    ('CNY', 'Area', 'Area_Korea', N'韓國'),
    ('CNY', 'Area', 'Area_Foreign', N'海外點'),
    --(
    --'AreaMacauProduct', 'AreaMacauProduct_Rolling_Op', N'營運'
    --),
    --(
    --'AreaMacauProduct', 'AreaMacauProduct_Rolling_A', N'A數'
    --),
    --(
    --'AreaMacauProduct', 'AreaMacauProduct_Rolling_B', N'B數'
    --),
    --(
    --'AreaMacauProduct', 'AreaMacauProduct_Tel', N'電投'
    --),
    --(
    --'AreaMacauProduct', 'AreaMacauProduct_EasyBet', N'好E投'
    --),
    --(
    --'AreaManilaProduct', 'AreaManilaProduct_EasyBet', N'好E投'
    --),
    --(
    --'AreaManilaProduct', 'AreaManilaProduct_Tel', N'電投'
    --),
    --(
    --'AreaManilaProduct', 'AreaManilaProduct_Rolling_A', N'A數'
    --),
    --(
    --'AreaManilaProduct', 'AreaManilaProduct_Rolling_B', N'B數'
    --),
    --(
    --'AreaManilaProduct', 'AreaManilaProduct_Rolling_Op', N'營運'
    --),
    --(
    --'AreaOversea', 'AreaOversea_Cambodia', N'柬埔寨'
    --),
    --(
    --'AreaOversea', 'AreaOversea_Aust', N'澳洲'
    --),
    --(
    --'AreaOversea', 'AreaOversea_Vietnam', N'越南'
    --),
    --(
    --'AreaOversea', 'AreaOversea_Korea', N'韓國'
    --),
    --(
    --'AreaOverseaProduct', 'AreaOverseaProduct_Rolling_A', N'A數'
    --),
    --(
    --'AreaOverseaProduct', 'AreaOverseaProduct_Rolling_B', N'B數'
    --),
    --(
    --'AreaOverseaProduct', 'AreaOverseaProduct_Rolling_Tel', N'電投'
    --),
    --(
    --'AreaOverseaProduct', 'AreaOverseaProduct_Rolling_EasyBet', N'好E投'
    --),
    --(
    --'AreaOverseaProduct', 'AreaOverseaProduct_Rolling_Op', N'營運'
    --),
    ('HKD', 'Product', 'Product_Rolling_A', N'A數'),
    ('HKD', 'Product', 'Product_Rolling_B', N'B數'),
    ('HKD', 'Product', 'Product_Rolling_Tel', N'電投'),
    ('HKD', 'Product', 'Product_Rolling_EasyBet', N'好E投'),
    ('HKD', 'Product', 'Product_Rolling_Op', N'營運'),
    ('HKD', 'Product', 'Product_Rolling_Foreign', N'海外點'),
	('CNY', 'Product', 'Product_Rolling_A', N'A數'),
    ('CNY', 'Product', 'Product_Rolling_B', N'B數'),
    ('CNY', 'Product', 'Product_Rolling_Tel', N'電投'),
    ('CNY', 'Product', 'Product_Rolling_EasyBet', N'好E投'),
    ('CNY', 'Product', 'Product_Rolling_Op', N'營運'),
    ('CNY', 'Product', 'Product_Rolling_Foreign', N'海外點');

    DECLARE @sCurYearMth VARCHAR(6),
            @sCurDateTime DATETIME2(7),
            @sCurMonthStartDateTime DATETIME2(7),
            @sCurMonthEndDateTime DATETIME2(7),
            @sCurMonthStartDate DATE,
            @sCurMonthEndDate DATE,
            @sIsCurrent VARCHAR(1) = 'Y',
            @sDefaultMainCompNo INT = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
            @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001',
            @sThreeMthBeforeYearMth VARCHAR(6);

    -- 跟進戶口
    CREATE TABLE #sTmpAgentListAmt
    (
        wAgentCodeIn      VARCHAR(14),
        wRollingHKD       NUMERIC(18, 4), --轉碼數，包括下線
        wCreditAmt        NUMERIC(18, 4), --批額戶口
        wCreditCapitalAmt NUMERIC(18, 4), --U可簽額
        wCreditAmtYellow  NUMERIC(18, 4), --營運
        wCreditAmtForeign NUMERIC(18, 4), --海外
        wRollingRatio     NUMERIC(18, 4), --轉碼倍數
        wLineGroup        NVARCHAR(10),   --線組
        wIsOverdue        VARCHAR(1),     --是否過期
        wDayPassed        INT,            --過期天數
        wIsPlaceIn        VARCHAR(1),     --Y表示已入場，N表示未入場
        wIsCredit         VARCHAR(1),     --Y表示批額戶口，N表示不是批額戶口
        wIsContact        VARCHAR(1),     --Y表示已經接觸,N表示沒接觸過
        wCapitalAmt       NUMERIC(18, 4)
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wYearMth        VARCHAR(6),
    );

    --當前港幣的匯率
    CREATE TABLE #sTmpCurrRate
    (
        wCurrCode VARCHAR(3),
        wFxRate   DECIMAL(18, 6)
    );

    --返回的table
    CREATE TABLE #sRtnTable
    (
        wGroupType        VARCHAR(30),
        wGroupCode        VARCHAR(50),
        wGroupName        NVARCHAR(20),
        wAllRollingHKD    NUMERIC(18, 4),
        wCurMthRollingHKD NUMERIC(18, 4),
        wSeasonRollingHKD NUMERIC(18, 4),
        wCurrCode         VARCHAR(3)
    );

    CREATE TABLE #tmpShowYear
    (
        wRowID   INT,
        wYearMth VARCHAR(6)
    );

    DECLARE @LastDate DATE = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1);
    DECLARE @StartDate DATE;
    SELECT @StartDate = wCreateDate
    FROM dbo.mAgent
    WHERE wAgentCodeIn = @pAgentCodeIn;

    WITH cteDateRange AS
    (
        SELECT 0 AS RowID,
               @StartDate AS dt
        UNION ALL
        SELECT s.RowID + 1,
               DATEADD(MM, 1, s.dt)
        FROM cteDateRange AS s
        WHERE DATEADD(MM, 1, s.dt) <= @LastDate
    )
    INSERT INTO #tmpShowYear
    (
        wRowID,
        wYearMth
    )
    SELECT cteDateRange.RowID,
           CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(cteDateRange.dt)), 2) AS wYearMTH
    FROM cteDateRange
    OPTION (MAXRECURSION 0);

    --SELECT * FROM #tmpShowYear AS tsy;

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT @sCurYearMth = wCurYearMth,
           @sCurDateTime = wCurDateTime,
           @sCurMonthStartDate = wCurMonthStartDate,
           @sCurMonthEndDate = wCurMonthEndDate,
           @sCurMonthStartDateTime = wCurMonthStartDateTime,
           @sCurMonthEndDateTime = wCurMonthEndDateTime,
           @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    SET @sThreeMthBeforeYearMth = dbo.fnAddYearMth(@sCurYearMth, -2);

    --當前所有貨幣換成港幣的匯率

    INSERT INTO #sTmpCurrRate
    (
        wCurrCode,
        wFxRate
    )
    SELECT wCurrCode,
           wFxRate
    FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    --獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
    DECLARE @CountMth INT,
            @sCount INT = 0;
    SELECT @CountMth = COUNT(*)
    FROM #tmpShowYear;

    WHILE (@sCount <= @CountMth - 1)
    BEGIN
        SELECT @sCurYearMth = wYearMth
        FROM #tmpShowYear
        WHERE wRowID = @sCount;

        IF @pShowSubLevel = 'N'
        BEGIN
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            VALUES
            (@pAgentCodeIn, @pAgentCodeIn, @sCurYearMth);
        END;
        ELSE
        BEGIN
            ---------------------------------------------------
            --get 本戶連下線		
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            SELECT mal.wAgentCodeIn,
                   mal.wLvlAgentCodeIn,
                   @sCurYearMth
            FROM dbo.mAgentLevel AS mal
            WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = ''
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
                  AND mal.wLvlAgentCodeIn = @pAgentCodeIn
                  AND
                  (
                      @pShowSubLevel = 'Y'
                      OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn
                  )
            GROUP BY mal.wAgentCodeIn,
                     mal.wLvlAgentCodeIn;
        END;
        SET @sCount += 1;
    END;

    BEGIN;
        --業績 --> 地區分佈     (跟進戶口[澳門] / [菲律賓] / [韓國] / [澳洲] / [越南] / [柬埔寨] / [海外團] 分佈% (HKD) )
        WITH cteData AS
        (
            SELECT otds.wCompNo,
                   tl.wLvlAgentCodeIn,
                   ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
                   SUM(IIF(tl.wYearMth = @pYearMth, ISNULL(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0), 0)) AS wCurRollingHKD,
                   SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, ISNULL(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0), 0)) AS wSeasonRollingHKD,
                   IIF(tcr.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
            FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
            INNER JOIN #sTmpCurrRate AS tcr
                ON tcr.wCurrCode = otds.wSettleCurrCode
            INNER JOIN #sTmpGrpLevelList AS tl
                ON tl.wAgentCodeIn = otds.wIntroducer
                   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
            WHERE otds.wStatusOperate NOT IN ( '4', '9' )
            --AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
            GROUP BY otds.wCompNo,
                     tl.wLvlAgentCodeIn,
                     IIF(tcr.wCurrCode = 'CNY', 'CNY', 'HKD')
            UNION ALL
            SELECT mabrd.wCompNo,
                   tl.wLvlAgentCodeIn,
                   SUM(mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant) AS wRollingHKD,
                   SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant, 0)) AS wCurRollingHKD,
                   SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wRollingAPlayHKD_WithoutInstant + mabrd.wRollingBPlayHKD_WithoutInstant, 0)) AS wSeasonRollingHKD,
                   IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
            FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
            INNER JOIN #sTmpGrpLevelList AS tl
                ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
                   AND mabrd.wYearMth = tl.wYearMth
            --WHERE mabrd.wYearMth = @sCurYearMth
            GROUP BY mabrd.wCompNo,
                     tl.wLvlAgentCodeIn,
                     IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD')
        ),
             cteResult AS
        (
            SELECT (CASE
                        WHEN c.wLocationGrp IN ( 'aust01', 'aust02' ) THEN
                            'Area_Australia'
                        WHEN c.wLocationGrp = 'kor01' THEN
                            'Area_Korea'
                        WHEN c.wLocationGrp = 'mac01' THEN
                            'Area_Macau'
                        WHEN c.wLocationGrp IN ( 'philip01', 'philip02' ) THEN
                            'Area_Philippines'
                        WHEN c.wLocationGrp = 'viet01' THEN
                            'Area_Vietnam'
                        WHEN c.wLocationGrp = 'camb01' THEN
                            'Area_Cambodia'
                    END
                   ) AS wGroupCode,
                   (IIF(c.wLocationGrp IN ( 'philip01', 'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle))) AS wGroupName,
                   cd.wLvlAgentCodeIn AS wAgentCodeIn,
                   cd.wCurrCode
            FROM cteData AS cd
            LEFT JOIN dbo.mCompany AS c WITH (NOLOCK)
                ON c.wCompNo = cd.wCompNo
            LEFT JOIN dbo.mLookUp AS mlu WITH (NOLOCK)
                ON mlu.wType = 'COUNTRY'
                   AND mlu.wCode = c.wLocation
            WHERE cd.wRollingHKD > 0
            GROUP BY CASE
                         WHEN c.wLocationGrp IN ( 'aust01', 'aust02' ) THEN
                             'Area_Australia'
                         WHEN c.wLocationGrp = 'kor01' THEN
                             'Area_Korea'
                         WHEN c.wLocationGrp = 'mac01' THEN
                             'Area_Macau'
                         WHEN c.wLocationGrp IN ( 'philip01', 'philip02' ) THEN
                             'Area_Philippines'
                         WHEN c.wLocationGrp = 'viet01' THEN
                             'Area_Vietnam'
                         WHEN c.wLocationGrp = 'camb01' THEN
                             'Area_Cambodia'
                     END,
                     IIF(c.wLocationGrp IN ( 'philip01', 'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle)),
                     cd.wLvlAgentCodeIn,
                     cd.wCurrCode
        )
        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Area',
               CASE
                   WHEN c.wLocationGrp IN ( 'aust01', 'aust02' ) THEN
                       'Area_Australia'
                   WHEN c.wLocationGrp = 'kor01' THEN
                       'Area_Korea'
                   WHEN c.wLocationGrp = 'mac01' THEN
                       'Area_Macau'
                   WHEN c.wLocationGrp IN ( 'philip01', 'philip02' ) THEN
                       'Area_Philippines'
                   WHEN c.wLocationGrp = 'viet01' THEN
                       'Area_Vietnam'
                   WHEN c.wLocationGrp = 'camb01' THEN
                       'Area_Cambodia'
               END,
               IIF(c.wLocationGrp IN ( 'philip01', 'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle)),
               --COUNT(DISTINCT cd.wLvlAgentCodeIn),
               ISNULL(SUM(cd.wRollingHKD), 0),
               ISNULL(SUM(cd.wCurRollingHKD), 0),
               ISNULL(SUM(cd.wSeasonRollingHKD), 0),
               cd.wCurrCode
        FROM cteData AS cd
        LEFT JOIN dbo.mCompany AS c WITH (NOLOCK)
            ON c.wCompNo = cd.wCompNo
        LEFT JOIN dbo.mLookUp AS mlu WITH (NOLOCK)
            ON mlu.wType = 'COUNTRY'
               AND mlu.wCode = c.wLocation
        GROUP BY CASE
                     WHEN c.wLocationGrp IN ( 'aust01', 'aust02' ) THEN
                         'Area_Australia'
                     WHEN c.wLocationGrp = 'kor01' THEN
                         'Area_Korea'
                     WHEN c.wLocationGrp = 'mac01' THEN
                         'Area_Macau'
                     WHEN c.wLocationGrp IN ( 'philip01', 'philip02' ) THEN
                         'Area_Philippines'
                     WHEN c.wLocationGrp = 'viet01' THEN
                         'Area_Vietnam'
                     WHEN c.wLocationGrp = 'camb01' THEN
                         'Area_Cambodia'
                 END,
                 IIF(c.wLocationGrp IN ( 'philip01', 'philip02' ), N'菲律賓', IIF(c.wLocationGrp IN ( 'aust01', 'aust02' ), N'澳洲', mlu.wTitle)),
                 cd.wCurrCode;

        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Area',
               'Area_Foreign',
               N'海外點',
               ISNULL(SUM(mabrd.wForeignTranHKD), 0),
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wForeignTranHKD, 0)), 0),
               ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wForeignTranHKD, 0)), 0),
               IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
        GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');
        --WHERE /*mabrd.wForeignTranHKD > 0
        --  AND*/
        --mabrd.wYearMth = @sCurYearMth;

        --業績 --> 產品分佈    (跟進戶口[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B))

		-- Get Rolling From eRollTranDtl except EasyBet
		WITH cteAllRollTranDtl AS
		(
			SELECT ertd.wAgentCodeIn,
				   ertd.wCompNo,
				   ertd.wDate,
				   ertd.wCurrCode,
				   ertd.wTranNo,
				   ertd.wRolling,
				   ertd.wFxRate,
				   ertd.wFxRateChip,
				   ertd.wYear,
				   ertd.wMonth,
				   ertd.wSettleInstantTranNo,
				   ertd.wTelbSessionID
			FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
			UNION ALL
			SELECT vrtd.wAgentCodeIn,
				   vrtd.wCompNo,
				   vrtd.wDate,
				   vrtd.wCurrCode,
				   vrtd.wTranNo,
				   vrtd.wRolling,
				   vrtd.wFxRate,
				   vrtd.wFxRateChip,
				   vrtd.wYear,
				   vrtd.wMonth,
				   vrtd.wSettleInstantTranNo,
				   vrtd.wTelbSessionID
			FROM arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
		),
			 cteAllRollTran AS
		(
			SELECT ert.wShowType,
				   ert.wTranNo,
				   ert.wTelbSessionID
			FROM dbo.eRollTran AS ert WITH (NOLOCK)
			UNION ALL
			SELECT vrt.wShowType,
				   vrt.wTranNo,
				   vrt.wTelbSessionID
			FROM arch.vwRollTran AS vrt WITH (NOLOCK)
		),
			 cteRollTran AS
		(
			SELECT ertd.wAgentCodeIn,
				   ertd.wCompNo,
				   ertd.wDate,
				   ertd.wCurrCode,
				   ertd.wTranNo,
				   SUM(ertd.wRolling) AS wRolling,
				   SUM(ertd.wRolling * ertd.wFxRate * ertd.wFxRateChip) AS wRollingHKD,
				   MAX(ertd.wYear) + MAX(ertd.wMonth) AS wYearMth,
				   (CASE WHEN ISNULL(ert.wShowType, '') IN ( '', 'BX' ) THEN 'A' ELSE 'B' END) AS wType
			FROM cteAllRollTranDtl AS ertd
			INNER JOIN #sTmpGrpLevelList AS tl
				ON tl.wAgentCodeIn = ertd.wAgentCodeIn
				   AND ertd.wYear + ertd.wMonth = tl.wYearMth
			INNER JOIN cteAllRollTran AS ert
				ON ert.wTranNo = ertd.wTranNo
			WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
				  AND ISNULL(ert.wShowType, '') NOT IN ( 'E', 'BE' )
				  AND ISNULL(ert.wTelbSessionID, '') = ''
			GROUP BY ertd.wTranNo,
					 ertd.wAgentCodeIn,
					 ertd.wCompNo,
					 ertd.wDate,
					 ertd.wCurrCode,
					 ert.wShowType
		)
		SELECT SUM(rt.wRollingHKD) AS wRollingHKD,
			   rt.wCurrCode,
			   rt.wYearMth,
			   rt.wType
		INTO #sTmpRollTranMthHKD
		FROM cteRollTran AS rt
		GROUP BY rt.wCurrCode,
				 rt.wYearMth,
				 rt.wType;

		-- Get EasyBet
		--WITH cteMonthRate AS
		--(
		--	SELECT CU.wYearMth,
		--		   DF.wCurrCode,
		--		   DF.wToCurrCode,
		--		   CU.wFxRate,
		--		   DF.DefaultFxRate
		--	FROM
		--	(
		--		SELECT DISTINCT
		--			   CP1.wCurrCode,
		--			   CP1.wToCurrCode,
		--			   ISNULL(CP1.wFxRate, 1) AS DefaultFxRate
		--		FROM dbo.mCurrencyPeriod AS CP1
		--		WHERE CP1.wToCurrCode = 'HKD'
		--			  AND CP1.wType = 'DEFAULT'
		--	) AS DF
		--	LEFT JOIN
		--	(
		--		SELECT wYearMth,
		--			   wCurrCode,
		--			   wToCurrCode,
		--			   wFxRate
		--		FROM dbo.mCurrencyPeriod
		--		WHERE wToCurrCode = 'HKD'
		--			  AND wType = 'MONTH'
		--	) AS CU
		--		ON DF.wCurrCode = CU.wCurrCode
		--),
		--	 --EasyBet
		--	 cteEasyBetData AS
		--(
		--	SELECT ett.wAgentCodeIn,
		--		   ettieb.wCompNo,
		--		   ettieb.wDate,
		--		   ett.wCurrCode,
		--		   SUM(ettieb.wCapital) AS wCapital,
		--		   SUM(ettieb.wRolling) AS wRolling,
		--		   SUM(ettieb.wRolling * ISNULL(cmr.wFxRate, 1)) AS wRollingHKD,
		--		   ettieb.wYearMth,
		--		   ett.wRatio,
		--		   (CASE WHEN ett.wRatio > 0 THEN 'B' ELSE 'A' END) AS wType
		--	FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
		--	INNER JOIN dbo.eTelebetTran AS ett WITH (NOLOCK)
		--		ON ettieb.wSessionID = ett.wSessionID
		--	LEFT JOIN cteMonthRate AS cmr
		--		ON ettieb.wYearMth = cmr.wYearMth
		--		   AND cmr.wCurrCode = ett.wCurrCode
		--	WHERE ettieb.wType = 'DAY_END_SETTLE'
		--	GROUP BY ett.wAgentCodeIn,
		--			 ettieb.wCompNo,
		--			 ettieb.wDate,
		--			 ett.wCurrCode,
		--			 ettieb.wYearMth,
		--			 ett.wRatio

		--)
		--SELECT SUM(cebd.wRollingHKD) AS wRollingHKD,
		--	   cebd.wCurrCode,
		--	   cebd.wYearMth,
		--	   cebd.wType
		--INTO #sTmpEasyBetMthHKD
		--FROM #sTmpGrpLevelList AS GLL
		--INNER JOIN cteEasyBetData AS cebd
		--	ON GLL.wAgentCodeIn = cebd.wAgentCodeIn
		--	   AND GLL.wYearMth = cebd.wYearMth
		--GROUP BY cebd.wCurrCode,
		--		 cebd.wYearMth,
		--		 cebd.wType;

		INSERT INTO #sRtnTable
		(
			wGroupType,
			wGroupCode,
			wGroupName,
			wAllRollingHKD,
			wCurMthRollingHKD,
			wSeasonRollingHKD,
			wCurrCode
		)
		SELECT 'Product',
			   'Product_Rolling_A',
			   N'A數',
			   ISNULL(SUM(mabrd.wRollingHKD), 0),
			   ISNULL(SUM(IIF(mabrd.wYearMth = @pYearMth, mabrd.wRollingHKD, 0)), 0),
			   ISNULL(SUM(IIF(mabrd.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wRollingHKD, 0)), 0),
			   IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
		FROM #sTmpRollTranMthHKD AS mabrd
		WHERE mabrd.wType = 'A'
		GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');

		INSERT INTO #sRtnTable
		(
			wGroupType,
			wGroupCode,
			wGroupName,
			wAllRollingHKD,
			wCurMthRollingHKD,
			wSeasonRollingHKD,
			wCurrCode
		)
		SELECT 'Product',
			   'Product_Rolling_B',
			   N'B數',
			   ISNULL(SUM(mabrd.wRollingHKD), 0),
			   ISNULL(SUM(IIF(mabrd.wYearMth = @pYearMth, mabrd.wRollingHKD, 0)), 0),
			   ISNULL(SUM(IIF(mabrd.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wRollingHKD, 0)), 0),
			   IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
		FROM #sTmpRollTranMthHKD AS mabrd
		WHERE mabrd.wType = 'B'
		GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');

        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Product',
               'Product_Rolling_Tel',
               N'電投',
               ISNULL(SUM(mabrd.wTelAPlayHKD_WithoutInstant + mabrd.wTelBPlayHKD_WithoutInstant), 0),
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wTelAPlayHKD_WithoutInstant + mabrd.wTelBPlayHKD_WithoutInstant, 0)), 0),
               ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wTelAPlayHKD_WithoutInstant + mabrd.wTelBPlayHKD_WithoutInstant, 0)), 0),
               IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
        GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');

        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Product',
               'Product_Rolling_EasyBet',
               N'好E投',
               ISNULL(SUM(mabrd.wEasyBetSettledAPlayHKD_WithoutInstant + mabrd.wEasyBetSettledBPlayHKD_WithoutInstant), 0),
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wEasyBetSettledAPlayHKD_WithoutInstant + mabrd.wEasyBetSettledBPlayHKD_WithoutInstant, 0)), 0),
               ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wEasyBetSettledAPlayHKD_WithoutInstant + mabrd.wEasyBetSettledBPlayHKD_WithoutInstant, 0)), 0),
               IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
		FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
        GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');
        --FROM #sTmpEasyBetMthHKD AS mabrd
        --GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');

        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Product',
               'Product_Rolling_Op',
               N'營運',
               ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0),
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0),
               ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0),
               IIF(tcr.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM opt.eOPTranDtlSection AS otds WITH (NOLOCK)
        INNER JOIN #sTmpCurrRate AS tcr
            ON tcr.wCurrCode = otds.wSettleCurrCode
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = otds.wIntroducer
               AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
        WHERE otds.wStatusOperate NOT IN ( '4', '9' )
        GROUP BY IIF(tcr.wCurrCode = 'CNY', 'CNY', 'HKD');


        INSERT INTO #sRtnTable
        (
            wGroupType,
            wGroupCode,
            wGroupName,
            wAllRollingHKD,
            wCurMthRollingHKD,
            wSeasonRollingHKD,
            wCurrCode
        )
        SELECT 'Product',
               'Product_Rolling_Foreign',
               N'海外點',
               ISNULL(SUM(mabrd.wForeignTranHKD), 0),
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wForeignTranHKD, 0)), 0),
               ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wForeignTranHKD, 0)), 0),
               IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
        GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD');


    --業績 --> 澳門產品分佈  和  馬尼拉產品分佈      跟進戶口澳門區  和  馬尼拉區[A數] / [B數] / [人民幣] / [營運] / [電投] 分佈% (HKD)  (A為單純A數, B為單純B數, 電投包含電投A & B)
    /*
	   	WITH cteData AS
	   		   (
	   			  SELECT
	   				 tl.wLvlAgentCodeIn,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A') AS wGroupCode,
	   				 mabrd.wRollingAPlayHKD - mabrd.wTelAPlayHKD - mabrd.wEasyBetAPlayHKD AS wRollingAPlayHKD,
	   				 mabrd.wYearMth
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE /*mabrd.wRollingAPlayHKD > 0
	   			          			   AND*/
	   				 c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   		   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   		   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A')
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  cd.wGroupType,
	   			  cd.wGroupCode,
	   			  N'A數',
	   			  ISNULL(SUM(cd.wRollingAPlayHKD), 0),
	   			  ISNULL(SUM(IIF(cd.wYearMth = @pYearMth, cd.wRollingAPlayHKD, 0)), 0)
	   		   FROM cteData AS cd
	   		   GROUP BY cd.wGroupType,
	   				  cd.wGroupCode;
	   	
	   	
	   		   WITH cteData AS
	   		   (
	   			  SELECT
	   				 tl.wLvlAgentCodeIn,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_B', 'AreaManilaProduct_Rolling_B') AS wGroupCode,
	   				 mabrd.wRollingBPlayHKD - mabrd.wTelBPlayHKD - mabrd.wEasyBetBPlayHKD AS wRollingBPlayHKD,
	   				 mabrd.wYearMth
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE /*mabrd.wRollingBPlayHKD > 0
	   			          			   AND*/
	   				 c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   		   --GROUP BY IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct'),
	   		   -- IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_A', 'AreaManilaProduct_Rolling_A')
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  cd.wGroupType,
	   			  cd.wGroupCode,
	   			  N'B數',
	   			  ISNULL(SUM(cd.wRollingBPlayHKD), 0),
	   			  ISNULL(SUM(IIF(cd.wYearMth = @pYearMth, cd.wRollingBPlayHKD, 0)), 0)
	   		   FROM cteData AS cd
	   		   GROUP BY cd.wGroupType,
	   				  cd.wGroupCode;
	   	
	   	
	   		   WITH cteData AS
	   		   (
	   			  SELECT
	   				 tl.wLvlAgentCodeIn,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Tel', 'AreaManilaProduct_Tel') AS wGroupCode,
	   				 ISNULL(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD, 0) AS wTelHKD,
	   				 mabrd.wYearMth
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	   			          			   AND*/
	   				 c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  cd.wGroupType,
	   			  cd.wGroupCode,
	   			  N'電投',
	   			  ISNULL(SUM(cd.wTelHKD), 0),
	   			  ISNULL(SUM(IIF(cd.wYearMth = @pYearMth, cd.wTelHKD, 0)), 0)
	   		   FROM cteData cd
	   		   GROUP BY cd.wGroupType,
	   				  cd.wGroupCode;
	   	
	   		   WITH cteData AS
	   		   (
	   			  SELECT
	   				 tl.wLvlAgentCodeIn,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_EasyBet', 'AreaManilaProduct_EasyBet') AS wGroupCode,
	   				 ISNULL(mabrd.wEasyBetAPlayHKD + mabrd.wEasyBetBPlayHKD, 0) AS wEasyBetHKD,
	   				 mabrd.wYearMth
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	   			          			   AND*/
	   				 c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  cd.wGroupType,
	   			  cd.wGroupCode,
	   			  N'好E投',
	   			  ISNULL(SUM(cd.wEasyBetHKD), 0),
	   			  ISNULL(SUM(IIF(cd.wYearMth = @pYearMth, cd.wEasyBetHKD, 0)), 0)
	   		   FROM cteData cd
	   		   GROUP BY cd.wGroupType,
	   				  cd.wGroupCode;
	   	
	   		   WITH cteData AS
	   		   (
	   			  SELECT
	   				 tl.wLvlAgentCodeIn,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct', 'AreaManilaProduct') AS wGroupType,
	   				 IIF(c.wLocationGrp = 'mac01', 'AreaMacauProduct_Rolling_Op', 'AreaManilaProduct_Rolling_Op') AS wGroupCode,
	   				 ISNULL(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0) AS wRollingOPHKD,
	   				 SUBSTRING(otds.wPeriodCodeIn, 4, 6) AS wYearMth
	   			  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   			  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   										  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   			  WHERE otds.wStatusOperate NOT IN ('4', '9')
	   				   AND c.wLocationGrp IN ('mac01', 'philip01', 'philip02')
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  cd.wGroupType,
	   			  cd.wGroupCode,
	   			  N'營運',
	   			  ISNULL(SUM(cd.wRollingOPHKD), 0),
	   			  ISNULL(SUM(IIF(cd.wYearMth = @pYearMth, cd.wRollingOPHKD, 0)), 0)
	   		   FROM cteData cd
	   		   GROUP BY cd.wGroupType,
	   				  cd.wGroupCode;
	   	
	   		   --業績 --> 海外廳轉碼分佈  除了澳門和菲律賓 之外的都是海外廳  其中 澳洲包括（澳洲和澳洲HKD），菲律賓包括 菲律賓和馬尼拉
	   		   WITH cteData AS
	   		   (
	   			  SELECT
	   				 otds.wCompNo,
	   				 tl.wLvlAgentCodeIn,
	   				 ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
	   				 ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0) AS wCurRollingHKD
	   			  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   			  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   										  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   			  WHERE otds.wStatusOperate NOT IN ('4', '9')
	   				   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
	   			  GROUP BY otds.wCompNo,
	   					 tl.wLvlAgentCodeIn
	   			  UNION ALL
	   			  SELECT
	   				 mabrd.wCompNo,
	   				 tl.wLvlAgentCodeIn,
	   				 SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD) AS wRollingHKD,
	   				 SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD, 0)) AS wRollingHKD
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
	   			  GROUP BY mabrd.wCompNo,
	   					 tl.wLvlAgentCodeIn
	   		   ),
	   			   cteResult AS
	   		   (
	   			  SELECT
	   				 CASE
	   					 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   					 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   					 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   					 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   				 END AS wGroupCode,
	   				 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle) AS wGroupName,
	   				 tl.wLvlAgentCodeIn
	   			  FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   			  INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   										  AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   			  WHERE otds.wStatusOperate NOT IN ('4', '9')
	   				   AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
	   			  GROUP BY CASE
	   						 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   						 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   						 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   						 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   					 END,
	   					 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
	   					 tl.wLvlAgentCodeIn
	   			  UNION ALL
	   			  SELECT
	   				 CASE
	   					 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   					 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   					 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   					 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   				 END AS wGroupCode,
	   				 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle) AS wGroupName,
	   				 tl.wLvlAgentCodeIn
	   			  FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   			  INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   										  AND mabrd.wYearMth = tl.wYearMth
	   			  LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   			  WHERE c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02')
	   			  GROUP BY CASE
	   						 WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   						 WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   						 WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   						 WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   					 END,
	   					 --IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
	   					 tl.wLvlAgentCodeIn
	   		   )
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOversea',
	   			  CASE
	   				  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   				  WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   				  WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   				  WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   			  END,
	   			  IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle),
	   			  ISNULL(SUM(cd.wRollingHKD), 0),
	   			  ISNULL(SUM(cd.wCurRollingHKD), 0)
	   		   FROM cteData cd
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = cd.wCompNo
	   		   LEFT JOIN dbo.mLookUp mlu WITH (NOLOCK) ON mlu.wType = 'COUNTRY'
	   											 AND mlu.wCode = c.wLocation
	   		   GROUP BY CASE
	   					  WHEN c.wLocationGrp IN ('aust01', 'aust02') THEN 'AreaOversea_Aust'
	   					  WHEN c.wLocationGrp = 'kor01' THEN 'AreaOversea_Korea'
	   					  WHEN c.wLocationGrp = 'viet01' THEN 'AreaOversea_Vietnam'
	   					  WHEN c.wLocationGrp = 'camb01' THEN 'AreaOversea_Cambodia'
	   				  END,
	   				  IIF(c.wLocationGrp IN ('aust01', 'aust02'), N'澳洲', mlu.wTitle);
	   	
	   		   --業績 --> 海外廳產品分佈
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOverseaProduct',
	   			  'AreaOverseaProduct_Rolling_A',
	   			  N'A數',
	   			  ISNULL(SUM(mabrd.wRollingAPlayHKD - mabrd.wTelAPlayHKD - mabrd.wEasyBetAPlayHKD), 0),
	   			  ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wRollingAPlayHKD - mabrd.wTelAPlayHKD - mabrd.wEasyBetAPlayHKD, 0)), 0)
	   		   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   		   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   									   AND mabrd.wYearMth = tl.wYearMth
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   		   WHERE /*mabrd.wRollingAPlayHKD > 0
	   		           		    AND*/
	   			  c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02');
	   	
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOverseaProduct',
	   			  'AreaOverseaProduct_Rolling_B',
	   			  N'B數',
	   			  ISNULL(SUM(mabrd.wRollingBPlayHKD - mabrd.wTelBPlayHKD - mabrd.wEasyBetBPlayHKD), 0),
	   			  ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wRollingBPlayHKD - mabrd.wTelBPlayHKD - mabrd.wEasyBetBPlayHKD, 0)), 0)
	   		   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   		   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   									   AND mabrd.wYearMth = tl.wYearMth
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   		   WHERE /*mabrd.wRollingBPlayHKD > 0
	   		           		    AND*/
	   			  c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02');
	   	
	   	
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOverseaProduct',
	   			  'AreaOverseaProduct_Rolling_Tel',
	   			  N'電投',
	   			  ISNULL(SUM(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD), 0),
	   			  ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD, 0)), 0)
	   		   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   		   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   									   AND mabrd.wYearMth = tl.wYearMth
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   		   WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	   		           		    AND*/
	   			  c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02');
	   	
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOverseaProduct',
	   			  'AreaOverseaProduct_Rolling_EasyBet',
	   			  N'好E投',
	   			  ISNULL(SUM(mabrd.wEasyBetAPlayHKD + mabrd.wEasyBetBPlayHKD), 0),
	   			  ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wEasyBetAPlayHKD + mabrd.wEasyBetBPlayHKD, 0)), 0)
	   		   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   		   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   									   AND mabrd.wYearMth = tl.wYearMth
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = mabrd.wCompNo
	   		   WHERE /*(mabrd.wTelAPlayHKD + mabrd.wTelBPlayHKD) > 0
	   		           		    AND*/
	   			  c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02');
	   	
	   	
	   		   INSERT INTO #sRtnTable (	wGroupType,
	   								wGroupCode,
	   								wGroupName,
	   								wAllRollingHKD,
	   								wCurMthRollingHKD
	   							 )
	   		   SELECT
	   			  'AreaOverseaProduct',
	   			  'AreaOverseaProduct_Rolling_Op',
	   			  N'營運',
	   			  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0),
	   			  ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate, 0)), 0)
	   		   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   		   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   		   INNER JOIN #sTmpGrpLevelList tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   									   AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = tl.wYearMth
	   		   LEFT JOIN dbo.mCompany c WITH (NOLOCK) ON c.wCompNo = otds.wCompNo
	   		   WHERE otds.wStatusOperate NOT IN ('4', '9')
	   			    AND c.wLocationGrp NOT IN ('mac01', 'philip01', 'philip02');
	   */
    END;

	--OP#40356, 移除電投 & 好E投section顯示, 相關舊數據歸類到"A數" & "B數"
	;WITH cteRollingTel AS(
		  SELECT 
               ISNULL(SUM(mabrd.wTelAPlayHKD_WithoutInstant), 0) wTelAPlayHKD_WithoutInstant,
			   ISNULL(SUM(mabrd.wTelBPlayHKD_WithoutInstant), 0)  wTelBPlayHKD_WithoutInstant,
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wTelAPlayHKD_WithoutInstant , 0)), 0) wCurrMthTelAPlayHKD_WithoutInstant,
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wTelBPlayHKD_WithoutInstant, 0)), 0) wCurrMthTelBPlayHKD_WithoutInstant,
			   ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wTelAPlayHKD_WithoutInstant , 0)),0) wSeasonTelAPlayHKD_WithoutInstant,
			   ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth,  mabrd.wTelBPlayHKD_WithoutInstant, 0)),0) wSeasonTelBPlayHKD_WithoutInstant,			
			   IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
       GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD')
	   )
	   UPDATE rtnt SET wAllRollingHKD=wAllRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wTelAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wTelBPlayHKD_WithoutInstant  
															ELSE 0 END,
							 wCurMthRollingHKD=wCurMthRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wCurrMthTelAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wCurrMthTelBPlayHKD_WithoutInstant  
															ELSE 0 END,
							 wSeasonRollingHKD=wSeasonRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wSeasonTelAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wSeasonTelBPlayHKD_WithoutInstant  
															ELSE 0 END
						FROM #sRtnTable rtnt
						INNER JOIN  cteRollingTel ctert ON rtnt.wCurrCode=ctert.wCurrCode
						WHERE rtnt.wGroupCode IN ('Product_Rolling_A','Product_Rolling_B')


		;WITH cteEasyBet AS(
		  SELECT 
               ISNULL(SUM(mabrd.wEasyBetSettledAPlayHKD_WithoutInstant), 0) wEasyBetSettledAPlayHKD_WithoutInstant,
			   ISNULL(SUM(mabrd.wEasyBetSettledBPlayHKD_WithoutInstant), 0)  wEasyBetSettledBPlayHKD_WithoutInstant,
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wEasyBetSettledAPlayHKD_WithoutInstant , 0)), 0) wCurrMthEasyBetSettledAPlayHKD_WithoutInstant,
               ISNULL(SUM(IIF(tl.wYearMth = @pYearMth, mabrd.wEasyBetSettledBPlayHKD_WithoutInstant, 0)), 0) wCurrMthEasyBetSettledBPlayHKD_WithoutInstant,
			   ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth, mabrd.wEasyBetSettledAPlayHKD_WithoutInstant , 0)),0) wSeasonEasyBetSettledAPlayHKD_WithoutInstant,
			   ISNULL(SUM(IIF(tl.wYearMth BETWEEN @sThreeMthBeforeYearMth AND @pYearMth,  mabrd.wEasyBetSettledBPlayHKD_WithoutInstant, 0)),0) wSeasonEasyBetSettledBPlayHKD_WithoutInstant,			
			   IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD') AS wCurrCode
        FROM dbo.mAgentBalRollingMonth AS mabrd WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS tl
            ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
               AND mabrd.wYearMth = tl.wYearMth
       GROUP BY IIF(mabrd.wCurrCode = 'CNY', 'CNY', 'HKD')
	   )
	   UPDATE rtnt SET wAllRollingHKD=wAllRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wEasyBetSettledAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wEasyBetSettledBPlayHKD_WithoutInstant  
															ELSE 0 END,
							 wCurMthRollingHKD=wCurMthRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wCurrMthEasyBetSettledAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wCurrMthEasyBetSettledBPlayHKD_WithoutInstant  
															ELSE 0 END,
							 wSeasonRollingHKD=wSeasonRollingHKD + CASE WHEN rtnt.wGroupCode='Product_Rolling_A' THEN wSeasonEasyBetSettledAPlayHKD_WithoutInstant 
														    WHEN rtnt.wGroupCode='Product_Rolling_B' THEN wSeasonEasyBetSettledBPlayHKD_WithoutInstant  
															ELSE 0 END
						FROM #sRtnTable rtnt
						INNER JOIN  cteEasyBet ctert ON rtnt.wCurrCode=ctert.wCurrCode
						WHERE rtnt.wGroupCode IN ('Product_Rolling_A','Product_Rolling_B')



    SELECT sgl.wGroupType,
           sgl.wGroupCode,
           sgl.wGroupName,
           ISNULL(r.wAllRollingHKD, 0) AS wAllRollingHKD,
           ISNULL(r.wCurMthRollingHKD, 0) AS wCurMthRollingHKD,
		   ISNULL(r.wSeasonRollingHKD, 0) AS wSeasonRollingHKD,
           sgl.wCurrCode
    FROM #sGroupLst AS sgl
    LEFT JOIN #sRtnTable AS r
        ON r.wGroupCode = sgl.wGroupCode
           AND r.wGroupType = sgl.wGroupType
           AND r.wGroupName = sgl.wGroupName
		   AND r.wCurrCode = sgl.wCurrCode
    ORDER BY sgl.wGroupType,
             sgl.wGroupCode,
             sgl.wCurrCode;

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
        DROP TABLE #sTmpAgentList;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;

    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;

    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
        DROP TABLE #sTmpAgentListAmt;

    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
        DROP TABLE #sTmpCurrRate;

    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
        DROP TABLE #sSettlePeriod;

    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
        DROP TABLE #sTmpAgentFollow;

    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
        DROP TABLE #tmpShowYear;

    IF OBJECT_ID('tempdb..#sGroupLst') IS NOT NULL
        DROP TABLE #sGroupLst;

	IF OBJECT_ID('tempdb..#sTmpRollTranMthHKD') IS NOT NULL
        DROP TABLE #sTmpRollTranMthHKD;

	IF OBJECT_ID('tempdb..#sTmpEasyBetMthHKD') IS NOT NULL
        DROP TABLE #sTmpEasyBetMthHKD;
END;






GO
