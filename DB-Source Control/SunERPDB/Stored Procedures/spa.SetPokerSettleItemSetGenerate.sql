SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPokerSettleItemSetGenerate]
    /*
		新sp for Generate 佣金設定
		Old: [spa].[SetManilaSettleItemSet], [spa].[SettleItemSetCreate]
		New Rule:
		當Agent做轉碼時, 會check佢有無佣金設定, 如果無先Gen 1 set當前轉碼的設定

		-- Gen Missing
		[util].[SetSettleItemSetGenerateMissing] @sAgentCodeIn, @sYearMth, @sShowType, @sIsUpdate

		EXEC spa.SetSettleItemSetGenerate 
			@pCompNo = 10,
			@pCageCodeIn = '1000000001',
			@pAgentCodeIn = '1000010180',
			@pYearMth = '201610',
			@pCurrCode = 'HKD',
			@pFxRate = 1,
			@pChipCode = 'HKD',
			@pPlayType = '',
			@pShowType = '',
			@pUpdBy	= 0,
			@pUpdDt = RollsMary.dbo.fnUTC8Now()
	*/

    @pCompNo      INT,
    @pCageCodeIn  VARCHAR(14),
    @pAgentCodeIn VARCHAR(14),
    @pYearMth     VARCHAR(6),
    @pCurrCode    VARCHAR(3),
    @pFxRate      NUMERIC(12, 6),
    --@pChipCode    VARCHAR(10),
    --@pPlayType    VARCHAR(10),
    @pShowType    VARCHAR(5),
    @pUpdBy       BIGINT,
    @pUpdDt       DATETIME
AS
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #sCompList
    (
        wCompNo      INT,
        wCageCodeIn  VARCHAR(14),
        wLocationGrp VARCHAR(15),
        wSortSeq     INT
    );

    CREATE TABLE #sCompRollTypeList
    (
        RowID           INT,
        wCompNo         INT,
        wCageCodeIn     VARCHAR(14),
        wRollTypeCode   VARCHAR(5),
        wPeriodCodeIn   NVARCHAR(20),
        wIsUseLocalCurr CHAR(1),
        wGenStatus      CHAR(1)
    );

    DECLARE @vAgentCodeIn01      VARCHAR(14),
            @vAgentCodeIn02      VARCHAR(14),
            @vAgentCodeIn03      VARCHAR(14),
            @vAgentCodeIn04      VARCHAR(14),
            @vAgentCodeIn05      VARCHAR(14),
            @vAgentCodeIn06      VARCHAR(14),
            @vAgentCodeIn07      VARCHAR(14),
            @vAgentCodeIn08      VARCHAR(14),
            @vAgentCodeIn09      VARCHAR(14),
            @vAgentCodeIn10      VARCHAR(14),
            @vAgentLevel01       INT,
            @vAgentLevel02       INT,
            @vAgentLevel03       INT,
            @vAgentLevel04       INT,
            @vAgentLevel05       INT,
            @vAgentLevel06       INT,
            @vAgentLevel07       INT,
            @vAgentLevel08       INT,
            @vAgentLevel09       INT,
            @vAgentLevel10       INT,
            @vIntroducerCodeIn01 VARCHAR(14),
            @vIntroducerCodeIn02 VARCHAR(14),
            @vIntroducerCodeIn03 VARCHAR(14),
            @vIntroducerCodeIn04 VARCHAR(14),
            @vIntroducerCodeIn05 VARCHAR(14),

            -- For insert table
            @wAgentCodeIn01      VARCHAR(14),
            @wAgentCodeIn02      VARCHAR(14),
            @wAgentCodeIn03      VARCHAR(14),
            @wAgentCodeIn04      VARCHAR(14),
            @wAgentCodeIn05      VARCHAR(14),
            @wAgentCodeIn06      VARCHAR(14),
            @wAgentCodeIn07      VARCHAR(14),
            @wAgentCodeIn08      VARCHAR(14),
            @wAgentCodeIn09      VARCHAR(14),
            @wAgentCodeIn10      VARCHAR(14);

    DECLARE @wCompCommRate    NUMERIC(18, 4),
            @wCommRate01      NUMERIC(18, 4),
            @wCommRate02      NUMERIC(18, 4),
            @wCommRate03      NUMERIC(18, 4),
            @wCommRate04      NUMERIC(18, 4),
            @wCommRate05      NUMERIC(18, 4),
            @wCommRate06      NUMERIC(18, 4),
            @wCommRate07      NUMERIC(18, 4),
            @wCommRate08      NUMERIC(18, 4),
            @wCommRate09      NUMERIC(18, 4),
            @wCommRate10      NUMERIC(18, 4),
            @wIntroCommRate01 NUMERIC(18, 4),
            @wIntroCommRate02 NUMERIC(18, 4),
            @wIntroCommRate03 NUMERIC(18, 4),
            @wIntroCommRate04 NUMERIC(18, 4),
            @wIntroCommRate05 NUMERIC(18, 4),
            @wSettleCurrCode  VARCHAR(3),
            @wRollTypeCode    VARCHAR(5),
            @wIsUseLocalCurr  CHAR(1),
            @wRecStatus       CHAR(1),
            @wCompNo          INT,
            @wCageCodeIn      VARCHAR(14),
            @wPeriodCodeIn    VARCHAR(14);

    CREATE TABLE #AgentSettleItemList
    (
        RowID              BIGINT,
        ItemSetCodeIn      VARCHAR(14),
        CompNo             INT,
        PeriodCodeIn       VARCHAR(14),
        SettleType         VARCHAR(10),
        Type               VARCHAR(5),
        AgentCodeIn        VARCHAR(14),
        CompCodeIn         VARCHAR(10),
        AgentCodeIn01      VARCHAR(14),
        AgentCodeIn02      VARCHAR(14),
        AgentCodeIn03      VARCHAR(14),
        AgentCodeIn04      VARCHAR(14),
        AgentCodeIn05      VARCHAR(14),
        AgentCodeIn06      VARCHAR(14),
        AgentCodeIn07      VARCHAR(14),
        AgentCodeIn08      VARCHAR(14),
        AgentCodeIn09      VARCHAR(14),
        AgentCodeIn10      VARCHAR(14),
        IntroducerCodeIn01 VARCHAR(14),
        IntroducerCodeIn02 VARCHAR(14),
        IntroducerCodeIn03 VARCHAR(14),
        IntroducerCodeIn04 VARCHAR(14),
        IntroducerCodeIn05 VARCHAR(14),
        RollTypeCode       VARCHAR(5),
        CompCommRate       NUMERIC(18, 4),
        CommRate01         NUMERIC(18, 4),
        CommRate02         NUMERIC(18, 4),
        CommRate03         NUMERIC(18, 4),
        CommRate04         NUMERIC(18, 4),
        CommRate05         NUMERIC(18, 4),
        CommRate06         NUMERIC(18, 4),
        CommRate07         NUMERIC(18, 4),
        CommRate08         NUMERIC(18, 4),
        CommRate09         NUMERIC(18, 4),
        CommRate10         NUMERIC(18, 4),
        IntroCommRate01    NUMERIC(18, 4),
        IntroCommRate02    NUMERIC(18, 4),
        IntroCommRate03    NUMERIC(18, 4),
        IntroCommRate04    NUMERIC(18, 4),
        IntroCommRate05    NUMERIC(18, 4),
        Status             CHAR(1),
        UpdBy              BIGINT,
        UpdDt              DATETIME,
        EffectYearMth      VARCHAR(6),
        ExpireYearMth      VARCHAR(6),
        LineGrp            NVARCHAR(10),
        AgentLevel01       INT,
        AgentLevel02       INT,
        AgentLevel03       INT,
        AgentLevel04       INT,
        AgentLevel05       INT,
        AgentLevel06       INT,
        AgentLevel07       INT,
        AgentLevel08       INT,
        AgentLevel09       INT,
        AgentLevel10       INT,
        CurrCode           VARCHAR(3),
        FxRate             NUMERIC(12, 6),
        SettleCurrCode     VARCHAR(3),
        Remark             NVARCHAR(100),
        CageCodeIn         VARCHAR(14)
    );

    CREATE TABLE #SetSettleItemList
    (
        RowID              BIGINT,
        ItemSetCodeIn      VARCHAR(14),
        CompNo             INT,
        PeriodCodeIn       VARCHAR(14),
        SettleType         VARCHAR(10),
        Type               VARCHAR(5),
        AgentCodeIn        VARCHAR(14),
        CompCodeIn         VARCHAR(10),
        AgentCodeIn01      VARCHAR(14),
        AgentCodeIn02      VARCHAR(14),
        AgentCodeIn03      VARCHAR(14),
        AgentCodeIn04      VARCHAR(14),
        AgentCodeIn05      VARCHAR(14),
        AgentCodeIn06      VARCHAR(14),
        AgentCodeIn07      VARCHAR(14),
        AgentCodeIn08      VARCHAR(14),
        AgentCodeIn09      VARCHAR(14),
        AgentCodeIn10      VARCHAR(14),
        IntroducerCodeIn01 VARCHAR(14),
        IntroducerCodeIn02 VARCHAR(14),
        IntroducerCodeIn03 VARCHAR(14),
        IntroducerCodeIn04 VARCHAR(14),
        IntroducerCodeIn05 VARCHAR(14),
        RollTypeCode       VARCHAR(5),
        CompCommRate       NUMERIC(18, 4),
        CommRate01         NUMERIC(18, 4),
        CommRate02         NUMERIC(18, 4),
        CommRate03         NUMERIC(18, 4),
        CommRate04         NUMERIC(18, 4),
        CommRate05         NUMERIC(18, 4),
        CommRate06         NUMERIC(18, 4),
        CommRate07         NUMERIC(18, 4),
        CommRate08         NUMERIC(18, 4),
        CommRate09         NUMERIC(18, 4),
        CommRate10         NUMERIC(18, 4),
        IntroCommRate01    NUMERIC(18, 4),
        IntroCommRate02    NUMERIC(18, 4),
        IntroCommRate03    NUMERIC(18, 4),
        IntroCommRate04    NUMERIC(18, 4),
        IntroCommRate05    NUMERIC(18, 4),
        Status             CHAR(1),
        UpdBy              BIGINT,
        UpdDt              DATETIME,
        EffectYearMth      VARCHAR(6),
        ExpireYearMth      VARCHAR(6),
        LineGrp            NVARCHAR(10),
        AgentLevel01       INT,
        AgentLevel02       INT,
        AgentLevel03       INT,
        AgentLevel04       INT,
        AgentLevel05       INT,
        AgentLevel06       INT,
        AgentLevel07       INT,
        AgentLevel08       INT,
        AgentLevel09       INT,
        AgentLevel10       INT,
        CurrCode           VARCHAR(3),
        FxRate             NUMERIC(12, 6),
        SettleCurrCode     VARCHAR(3),
        Remark             NVARCHAR(100),
        CageCodeIn         VARCHAR(14)
    );

    DECLARE @sLocationGrp        VARCHAR(15),
            @sStatus             CHAR(1),
            @sIsExternalLineGrp  CHAR(1),
            @sIsExternalShareGrp CHAR(1),
            @sLineGrp            NVARCHAR(20),
            @sShareGrp           NVARCHAR(20),
            @sIsGenBXSetting     CHAR(1)     = 'N',
            @sBXChipCode         VARCHAR(10),
            @sIsDefaultStatus    CHAR(1)     = 'Y',
            @sCompLineAgentCount INT         = 0;

    -- Poker RollTypeCode, ONLY C, I
    BEGIN
        SELECT d.RollTypeCode
        INTO #sRollTypeCode
        FROM
        (SELECT 'C' AS RollTypeCode UNION SELECT 'I' AS RollTypeCode) AS d;
    END;


    SELECT @sLocationGrp = mc.wLocationGrp
    FROM RollsMary.dbo.mCompany AS mc
    WHERE mc.wCompNo = @pCompNo;

    SELECT @sLineGrp  = ma.wLineGrp,
           @sShareGrp = ma.wShareGrp
    FROM RollsMary.dbo.mAgent AS ma
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    SET @sIsExternalLineGrp = CASE
                                  WHEN EXISTS
                                       (
                                           SELECT 1
                                           FROM RollsMary.dbo.mCompanyLineGrp AS mclg
                                           WHERE mclg.wLineGrp = @sLineGrp
                                                 AND mclg.wEffectYearMth <= @pYearMth
                                                 AND
                                                 (
                                                     mclg.wExpireYearMth = ''
                                                     OR mclg.wExpireYearMth >= @pYearMth
                                                 )
                                                 AND mclg.wIsExternalLineGrp = 'Y'
                                       ) THEN 'Y'
                                  ELSE 'N'
                              END;
    SELECT @sIsExternalShareGrp = CASE
                                      WHEN EXISTS
    (
        SELECT 1
        FROM RollsMary.dbo.mCompanyLineGrp AS mclg
        WHERE mclg.wLineGrp = @sShareGrp
              AND mclg.wEffectYearMth <= @pYearMth
              AND
              (
                  mclg.wExpireYearMth = ''
                  OR mclg.wExpireYearMth >= @pYearMth
              )
              AND mclg.wIsExternalLineGrp = 'Y'
    )   THEN                              'Y'
                                      ELSE 'N'
                                  END;
    SET @sStatus = 'O';

    WITH cteCompLine AS
    (
        SELECT ma.wAgentCodeIn
        FROM RollsMary.dbo.mAgent AS ma
        WHERE ma.wAgentCode_Old IN ( 'AA', 'EE', 'EO', 'EEO', 'JJ', 'XX', 'ZZ', 'ZZS' )
    )
    SELECT @sCompLineAgentCount = COUNT(ma.wAgentCodeIn)
    FROM RollsMary.dbo.mAgent          AS ma
    INNER JOIN RollsMary.dbo.mAgentExt AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    INNER JOIN cteCompLine             AS cl
        ON cl.wAgentCodeIn = ma.wUpLvlAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn
          AND ma.wAgentLevel = 3
          AND mae.wIsCompRelate = 'Y'
          AND mae.wAgentCodeIn_CompRelate <> '';

    IF (@sCompLineAgentCount > 0)
    BEGIN
        --SET @sIsDefaultStatus = 'N';
        SET @sIsDefaultStatus = 'Y';
    END;

    -- 如果係BX的話, 睇下ChipCode有無唔同, 如果唔同就拎返A數ChipCode出黎, Gen多1 Set A數Setting
    IF (@pShowType = 'BX')
    BEGIN
        -- 因為宜家同CurrCode會有多過1條, 所以要轉方法
        --SELECT @sBXChipCode = wChipCode FROM RollsMary.dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @pPlayType AND mrc.wCurrCode = @pCurrCode AND mrc.wShowType = ''
        SELECT @sBXChipCode = mc.wSecretPlayGrpChip
        FROM RollsMary.dbo.mChip AS mc
        WHERE mc.wCompNo = @pCompNo
              AND mc.wCageCodeIn = @pCageCodeIn
              AND mc.wStatus = 'A';

        SET @sIsDefaultStatus = 'Y';
    END;

    -- Update Setting
    /*
		--mac01
		ChipCode -- HKD
		CurrCode -- HKD, CNY

		-- kor01
		ChipCode -- HKD
		CurrCode -- HKD

		-- aust01
		ChipCode -- HKD
		CurrCode -- HKD

		-- philip02
		跟RollCombo
	*/


    SET @pCurrCode = CASE WHEN @sLocationGrp IN ( 'kor01', 'aust01' ) THEN 'HKD' ELSE @pCurrCode END;
    SELECT @sLocationGrp = CASE WHEN mc.wLocationGrp = 'philip01' THEN 'philip02' ELSE mc.wLocationGrp END
    FROM RollsMary.dbo.mCompany AS mc
    WHERE mc.wCompNo = @pCompNo;

    --IF @sIsGenBXSetting = 'Y'
    --BEGIN
    --    DECLARE @vXML XML;
    --    SELECT @vXML =
    --    (
    --        SELECT @pCompNo      AS pCompNo,
    --               @pCageCodeIn  AS pCageCodeIn,
    --               @pAgentCodeIn AS pAgentCodeIn,
    --               @pYearMth     AS pYearMth,
    --               @pCurrCode    AS pCurrCode,
    --               @pFxRate      AS pFxRate,
    --               @sBXChipCode  AS pChipCode,
    --               @pPlayType    AS pPlayType,
    --               ''            AS pShowType,
    --               @pUpdBy       AS pUpdBy,
    --               @pUpdDt       AS pUpdDt
    --        FOR XML RAW('Record'), ROOT('DataSet')
    --    );

    --    EXEC spa.SetQueProcs 'SETSETTLEITEMSET', @vXML, 0, '';
    --END;

    INSERT INTO #sCompList
    (
        wCompNo,
        wCageCodeIn,
        wLocationGrp,
        wSortSeq
    )
    SELECT m.wCompNo,
           mc.wCageCodeIn,
           m.wLocationGrp,
           m.wSortSeq
    FROM RollsMary.dbo.mCompany    AS m
    INNER JOIN RollsMary.dbo.mCage AS mc
        ON mc.wCompNo = m.wCompNo
    WHERE m.wLocationGrp = @sLocationGrp
          OR @sLocationGrp = 'philip02'
             AND m.wLocationGrp IN ( 'philip01', 'philip02' );


    IF NOT EXISTS
    (
        SELECT esis.RowID
        FROM dbo.PokerSettleItemSet AS esis
        WHERE esis.AgentCodeIn = @pAgentCodeIn
              AND esis.CurrCode = @pCurrCode
              AND esis.CompNo = @pCompNo
              AND esis.CageCodeIn = @pCageCodeIn
              AND esis.Type = 'I'
              AND esis.EffectYearMth <= @pYearMth
              AND
              (
                  esis.ExpireYearMth = ''
                  OR esis.ExpireYearMth >= @pYearMth
              )
    )
       AND ISNULL(@sIsExternalLineGrp, 'N') = 'N'
       AND ISNULL(@sIsExternalShareGrp, 'N') = 'N'
    BEGIN
        IF @pShowType IN ( 'B', 'BX', 'BG' )
           AND @sLocationGrp IN ( 'philip01', 'philip02', 'viet01', 'camb01' )
        BEGIN
            SET @sStatus = 'C';
        END;

        DECLARE @vRowID BIGINT;
        DECLARE @vCompCodeIn NVARCHAR(10) = '';

        --SET @pPeriodCodeIn = CAST(@pCompNo AS VARCHAR) + RIGHT(@pPeriodCodeIn,10)
        ;
        WITH AgentLevel AS
        (
            SELECT wAgentCodeIn,
                   [1],
                   [2],
                   [3],
                   [4],
                   [5],
                   [6],
                   [7],
                   [8],
                   [9],
                   [10]
            FROM
            (
                SELECT wAgentCodeIn,
                       wExpireYearMth,
                       wLvlAgentCodeIn,
                       wIsShareGrp,
                       (wAgentLevel - ISNULL(wShareLevel, 0)) AS wAgentLevelSet
                FROM RollsMary.dbo.mAgentLevel
                WHERE wAgentCodeIn = @pAgentCodeIn
                      AND wExpireYearMth = ''
                      AND ISNULL(wIsShareGrp, '') != 'Y'
            ) AS p
            PIVOT
            (
                MIN(wLvlAgentCodeIn)
                FOR wAgentLevelSet IN ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10])
            ) AS pLevel
        ),
             AgentLevel01 AS
        (
            SELECT wAgentCodeIn,
                   [101],
                   [102],
                   [103],
                   [104],
                   [105],
                   [106],
                   [107],
                   [108],
                   [109],
                   [110]
            FROM
            (
                SELECT wAgentCodeIn,
                       wExpireYearMth,
                       wIsShareGrp,
                       wAgentLevel,
                       100 + (wAgentLevel - ISNULL(wShareLevel, 0)) AS wAgentLevelSet
                FROM RollsMary.dbo.mAgentLevel
                WHERE wAgentCodeIn = @pAgentCodeIn
                      AND wExpireYearMth = ''
                      AND ISNULL(wIsShareGrp, '') != 'Y'
            ) AS p
            PIVOT
            (
                MIN(wAgentLevel)
                FOR wAgentLevelSet IN ([101], [102], [103], [104], [105], [106], [107], [108], [109], [110])
            ) AS pLevel
        )
        SELECT @vAgentCodeIn01 = ISNULL(a.[1], ''),
               @vAgentCodeIn02 = ISNULL(a.[2], ''),
               @vAgentCodeIn03 = ISNULL(a.[3], ''),
               @vAgentCodeIn04 = ISNULL(a.[4], ''),
               @vAgentCodeIn05 = ISNULL(a.[5], ''),
               @vAgentCodeIn06 = ISNULL(a.[6], ''),
               @vAgentCodeIn07 = ISNULL(a.[7], ''),
               @vAgentCodeIn08 = ISNULL(a.[8], ''),
               @vAgentCodeIn09 = ISNULL(a.[9], ''),
               @vAgentCodeIn10 = ISNULL(a.[10], ''),
               @vAgentLevel01  = b.[101],
               @vAgentLevel02  = b.[102],
               @vAgentLevel03  = b.[103],
               @vAgentLevel04  = b.[104],
               @vAgentLevel05  = b.[105],
               @vAgentLevel06  = b.[106],
               @vAgentLevel07  = b.[107],
               @vAgentLevel08  = b.[108],
               @vAgentLevel09  = b.[109],
               @vAgentLevel10  = b.[110]
        FROM AgentLevel        AS a
        LEFT JOIN AgentLevel01 AS b
            ON a.wAgentCodeIn = b.wAgentCodeIn;

        -- Get IntroducerCodeIn
        SELECT @vIntroducerCodeIn01 = esisl.LvlAgentCodeIn
        FROM dbo.PokerSettleItemSetLevel AS esisl
        WHERE esisl.AgentCodeIn = @pAgentCodeIn
              AND esisl.Type = 'INTRO1'
              AND
              (
                  esisl.EffectYearMth <= @pYearMth
                  AND
                  (
                      esisl.ExpireYearMth = ''
                      OR esisl.ExpireYearMth >= @pYearMth
                  )
              );

        -- Set wAgentCodeIn_CompRelate 落去 IntroducerCodeIn02
        SELECT @vIntroducerCodeIn02 = esisl.LvlAgentCodeIn
        FROM dbo.PokerSettleItemSetLevel AS esisl
        WHERE esisl.AgentCodeIn = @pAgentCodeIn
              AND esisl.Type = 'INTRO2'
              AND
              (
                  esisl.EffectYearMth <= @pYearMth
                  AND
                  (
                      esisl.ExpireYearMth = ''
                      OR esisl.ExpireYearMth >= @pYearMth
                  )
              );

        -- Set wAgentCodeIn_CompRelate 落去 IntroducerCodeIn03
        SELECT @vIntroducerCodeIn03 = esisl.LvlAgentCodeIn
        FROM dbo.PokerSettleItemSetLevel AS esisl
        WHERE esisl.AgentCodeIn = @pAgentCodeIn
              AND esisl.Type = 'INTRO3'
              AND
              (
                  esisl.EffectYearMth <= @pYearMth
                  AND
                  (
                      esisl.ExpireYearMth = ''
                      OR esisl.ExpireYearMth >= @pYearMth
                  )
              );

        -- Set wAgentCodeIn_CompRelate 落去 IntroducerCodeIn04
        SELECT @vIntroducerCodeIn04 = esisl.LvlAgentCodeIn
        FROM dbo.PokerSettleItemSetLevel AS esisl
        WHERE esisl.AgentCodeIn = @pAgentCodeIn
              AND esisl.Type = 'INTRO4'
              AND
              (
                  esisl.EffectYearMth <= @pYearMth
                  AND
                  (
                      esisl.ExpireYearMth = ''
                      OR esisl.ExpireYearMth >= @pYearMth
                  )
              );

        -- Set wAgentCodeIn_CompRelate 落去 IntroducerCodeIn05
        SELECT @vIntroducerCodeIn05 = esisl.LvlAgentCodeIn
        FROM dbo.PokerSettleItemSetLevel AS esisl
        WHERE esisl.AgentCodeIn = @pAgentCodeIn
              AND esisl.Type = 'INTRO5'
              AND
              (
                  esisl.EffectYearMth <= @pYearMth
                  AND
                  (
                      esisl.ExpireYearMth = ''
                      OR esisl.ExpireYearMth >= @pYearMth
                  )
              );

        IF @vAgentCodeIn10 = ''
        BEGIN
            IF @vAgentCodeIn03 = @pAgentCodeIn
               AND (@vAgentLevel03 - @vAgentLevel02) = 1
            BEGIN
                -- if same sharelevel
                SET @vAgentCodeIn10 = @vAgentCodeIn03;
                SET @vAgentLevel10 = @vAgentLevel03;
                SET @vAgentCodeIn03 = '';
                SET @vAgentLevel03 = NULL;
            END;
            IF @vAgentCodeIn04 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn04;
                SET @vAgentLevel10 = @vAgentLevel04;
                SET @vAgentCodeIn04 = '';
                SET @vAgentLevel04 = NULL;
            END;
            IF @vAgentCodeIn05 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn05;
                SET @vAgentLevel10 = @vAgentLevel05;
                SET @vAgentCodeIn05 = '';
                SET @vAgentLevel05 = NULL;
            END;
            IF @vAgentCodeIn06 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn06;
                SET @vAgentLevel10 = @vAgentLevel06;
                SET @vAgentCodeIn06 = '';
                SET @vAgentLevel06 = NULL;
            END;
            IF @vAgentCodeIn07 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn07;
                SET @vAgentLevel10 = @vAgentLevel07;
                SET @vAgentCodeIn07 = '';
                SET @vAgentLevel07 = NULL;
            END;
            IF @vAgentCodeIn08 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn08;
                SET @vAgentLevel10 = @vAgentLevel08;
                SET @vAgentCodeIn08 = '';
                SET @vAgentLevel08 = NULL;
            END;
            IF @vAgentCodeIn09 = @pAgentCodeIn
            BEGIN
                SET @vAgentCodeIn10 = @vAgentCodeIn09;
                SET @vAgentLevel10 = @vAgentLevel09;
                SET @vAgentCodeIn09 = '';
                SET @vAgentLevel09 = NULL;
            END;
        END;

        SET @vIntroducerCodeIn01 = ISNULL(@vIntroducerCodeIn01, '');
        SET @vIntroducerCodeIn02 = ISNULL(@vIntroducerCodeIn02, '');
        SET @vIntroducerCodeIn03 = ISNULL(@vIntroducerCodeIn03, '');
        SET @vIntroducerCodeIn04 = ISNULL(@vIntroducerCodeIn04, '');
        SET @vIntroducerCodeIn05 = ISNULL(@vIntroducerCodeIn05, '');

        IF EXISTS
        (
            SELECT RowID
            FROM RollsMary.dbo.mAgent
            WHERE wAgentCodeIn = '1000000000'
        )
        BEGIN
            SET @vCompCodeIn = N'1000000000';
        END;

        INSERT INTO #sCompRollTypeList
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wRollTypeCode,
            wPeriodCodeIn,
            wIsUseLocalCurr,
            wGenStatus
        )
        SELECT ROW_NUMBER() OVER (ORDER BY mc.wSortSeq),
               mc.wCompNo,
               mc.wCageCodeIn,
               mr.RollTypeCode,
               msp.wPeriodCodeIn,
               (CASE
                    WHEN
                    (
                        ISNULL(ms.wValue, '') != ''
                        AND
                        (
                            SELECT COUNT(*)
                            FROM RollsMary.dbo.mAgentLevel
                            WHERE wAgentCodeIn = @pAgentCodeIn
                                  AND wLvlAgentCodeIn IN
                                      (
                                          SELECT item AS wUpperAgentCodeIn
                                          FROM RollsMary.dbo.fnSplit(ms.wValue, ',')
                                          WHERE item != ''
                                      )
                        ) > 0
                    ) THEN 'Y'
                    ELSE 'N'
                END
               )         AS wIsUseLocalCurr,
               CASE
                   WHEN @sIsDefaultStatus = 'Y'
                        OR
                        (
                            @sIsDefaultStatus <> 'Y'
                            AND mr.RollTypeCode NOT IN ( 'C', 'CI' )
                        ) THEN @sStatus
                   ELSE 'C'
               END
        FROM #sRollTypeCode                    AS mr
        INNER JOIN #sCompList                  AS mc
            ON 1 = 1
        INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
            ON msp.wCompNo = mc.wCompNo
               AND msp.wCageCodeIn = mc.wCageCodeIn
        LEFT JOIN RollsMary.dbo.mSysTable      AS ms
            ON ms.wLocationGrp = mc.wLocationGrp
               AND ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
        WHERE msp.wYear + msp.wMonth = @pYearMth
        ORDER BY mc.wSortSeq;

        /*
			insert table into temp table to speed up
		*/
        INSERT INTO #AgentSettleItemList
        (
            RowID,
            ItemSetCodeIn,
            CompNo,
            PeriodCodeIn,
            SettleType,
            Type,
            AgentCodeIn,
            CompCodeIn,
            AgentCodeIn01,
            AgentCodeIn02,
            AgentCodeIn03,
            AgentCodeIn04,
            AgentCodeIn05,
            AgentCodeIn06,
            AgentCodeIn07,
            AgentCodeIn08,
            AgentCodeIn09,
            AgentCodeIn10,
            IntroducerCodeIn01,
            IntroducerCodeIn02,
            IntroducerCodeIn03,
            IntroducerCodeIn04,
            IntroducerCodeIn05,
            RollTypeCode,
            CompCommRate,
            CommRate01,
            CommRate02,
            CommRate03,
            CommRate04,
            CommRate05,
            CommRate06,
            CommRate07,
            CommRate08,
            CommRate09,
            CommRate10,
            IntroCommRate01,
            IntroCommRate02,
            IntroCommRate03,
            IntroCommRate04,
            IntroCommRate05,
            Status,
            UpdBy,
            UpdDt,
            EffectYearMth,
            ExpireYearMth,
            LineGrp,
            AgentLevel01,
            AgentLevel02,
            AgentLevel03,
            AgentLevel04,
            AgentLevel05,
            AgentLevel06,
            AgentLevel07,
            AgentLevel08,
            AgentLevel09,
            AgentLevel10,
            CurrCode,
            FxRate,
            SettleCurrCode,
            Remark,
            CageCodeIn
        )
        SELECT RowID,
               ItemSetCodeIn,
               CompNo,
               PeriodCodeIn,
               SettleType,
               Type,
               AgentCodeIn,
               CompCodeIn,
               AgentCodeIn01,
               AgentCodeIn02,
               AgentCodeIn03,
               AgentCodeIn04,
               AgentCodeIn05,
               AgentCodeIn06,
               AgentCodeIn07,
               AgentCodeIn08,
               AgentCodeIn09,
               AgentCodeIn10,
               IntroducerCodeIn01,
               IntroducerCodeIn02,
               IntroducerCodeIn03,
               IntroducerCodeIn04,
               IntroducerCodeIn05,
               RollTypeCode,
               CompCommRate,
               CommRate01,
               CommRate02,
               CommRate03,
               CommRate04,
               CommRate05,
               CommRate06,
               CommRate07,
               CommRate08,
               CommRate09,
               CommRate10,
               IntroCommRate01,
               IntroCommRate02,
               IntroCommRate03,
               IntroCommRate04,
               IntroCommRate05,
               Status,
               UpdBy,
               UpdDt,
               EffectYearMth,
               ExpireYearMth,
               LineGrp,
               AgentLevel01,
               AgentLevel02,
               AgentLevel03,
               AgentLevel04,
               AgentLevel05,
               AgentLevel06,
               AgentLevel07,
               AgentLevel08,
               AgentLevel09,
               AgentLevel10,
               CurrCode,
               FxRate,
               SettleCurrCode,
               Remark,
               CageCodeIn
        FROM dbo.PokerSettleItemSet
        WHERE Type = 'I'
              AND
              (
                  EffectYearMth <= @pYearMth
                  AND
                  (
                      ExpireYearMth = ''
                      OR ExpireYearMth >= @pYearMth
                  )
              )
              AND AgentCodeIn = @pAgentCodeIn
              AND CurrCode = @pCurrCode;

        INSERT INTO #AgentSettleItemList
        (
            RowID,
            ItemSetCodeIn,
            CompNo,
            PeriodCodeIn,
            SettleType,
            Type,
            AgentCodeIn,
            CompCodeIn,
            AgentCodeIn01,
            AgentCodeIn02,
            AgentCodeIn03,
            AgentCodeIn04,
            AgentCodeIn05,
            AgentCodeIn06,
            AgentCodeIn07,
            AgentCodeIn08,
            AgentCodeIn09,
            AgentCodeIn10,
            IntroducerCodeIn01,
            IntroducerCodeIn02,
            IntroducerCodeIn03,
            IntroducerCodeIn04,
            IntroducerCodeIn05,
            RollTypeCode,
            CompCommRate,
            CommRate01,
            CommRate02,
            CommRate03,
            CommRate04,
            CommRate05,
            CommRate06,
            CommRate07,
            CommRate08,
            CommRate09,
            CommRate10,
            IntroCommRate01,
            IntroCommRate02,
            IntroCommRate03,
            IntroCommRate04,
            IntroCommRate05,
            Status,
            UpdBy,
            UpdDt,
            EffectYearMth,
            ExpireYearMth,
            LineGrp,
            AgentLevel01,
            AgentLevel02,
            AgentLevel03,
            AgentLevel04,
            AgentLevel05,
            AgentLevel06,
            AgentLevel07,
            AgentLevel08,
            AgentLevel09,
            AgentLevel10,
            CurrCode,
            FxRate,
            SettleCurrCode,
            Remark,
            CageCodeIn
        )
        SELECT RowID,
               ItemSetCodeIn,
               CompNo,
               PeriodCodeIn,
               SettleType,
               Type,
               AgentCodeIn,
               CompCodeIn,
               AgentCodeIn01,
               AgentCodeIn02,
               AgentCodeIn03,
               AgentCodeIn04,
               AgentCodeIn05,
               AgentCodeIn06,
               AgentCodeIn07,
               AgentCodeIn08,
               AgentCodeIn09,
               AgentCodeIn10,
               IntroducerCodeIn01,
               IntroducerCodeIn02,
               IntroducerCodeIn03,
               IntroducerCodeIn04,
               IntroducerCodeIn05,
               RollTypeCode,
               CompCommRate,
               CommRate01,
               CommRate02,
               CommRate03,
               CommRate04,
               CommRate05,
               CommRate06,
               CommRate07,
               CommRate08,
               CommRate09,
               CommRate10,
               IntroCommRate01,
               IntroCommRate02,
               IntroCommRate03,
               IntroCommRate04,
               IntroCommRate05,
               Status,
               UpdBy,
               UpdDt,
               EffectYearMth,
               ExpireYearMth,
               LineGrp,
               AgentLevel01,
               AgentLevel02,
               AgentLevel03,
               AgentLevel04,
               AgentLevel05,
               AgentLevel06,
               AgentLevel07,
               AgentLevel08,
               AgentLevel09,
               AgentLevel10,
               CurrCode,
               FxRate,
               SettleCurrCode,
               Remark,
               CageCodeIn
        FROM dbo.PokerSettleItemSet WITH (NOLOCK)
        WHERE Type = 'D'
              AND LineGrp = ''
              AND
              (
                  EffectYearMth <= @pYearMth
                  AND
                  (
                      ExpireYearMth = ''
                      OR ExpireYearMth >= @pYearMth
                  )
              )
              AND CurrCode = @pCurrCode;


        -- Start to get Setting
        DECLARE @sLoopStart INT = 0,
                @sLoopCount INT =
                (
                    SELECT COUNT(*) FROM #sCompRollTypeList
                );
        WHILE (@sLoopStart < @sLoopCount)
        BEGIN
            SELECT @wCompNo         = wCompNo,
                   @wCageCodeIn     = wCageCodeIn,
                   @wRollTypeCode   = wRollTypeCode,
                   @wPeriodCodeIn   = wPeriodCodeIn,
                   @wIsUseLocalCurr = wIsUseLocalCurr,
                   @wRecStatus      = wGenStatus
            FROM #sCompRollTypeList
            WHERE RowID = @sLoopStart + 1;

            IF
            (
                SELECT COUNT(RowID)
                FROM #AgentSettleItemList WITH (NOLOCK)
                WHERE ExpireYearMth = ''
                      AND Type = 'I'
                      AND CompNo = @wCompNo
                      AND CageCodeIn = @wCageCodeIn
                      AND AgentCodeIn = @pAgentCodeIn
                      AND CurrCode = @pCurrCode
                      AND RollTypeCode = @wRollTypeCode
            ) = 0
            BEGIN

                --FIND Def CommRate
                SELECT TOP 1
                       @vRowID           = RowID,
                       @wCompCommRate    = CompCommRate,
                       @wCommRate01      = CommRate01,
                       @wCommRate02
                                         = (CASE
                                                WHEN @vAgentCodeIn02 != '' THEN
                       (CASE WHEN @vIntroducerCodeIn02 = '' THEN CommRate02 ELSE 0 END)
                       + (CASE
                              WHEN @vAgentCodeIn10 = '' THEN CommRate03 + CommRate04 + CommRate05 + CommRate06 + CommRate07 + ISNULL(CommRate08, 0) + ISNULL(CommRate09, 0) + ISNULL(CommRate10, 0)
                              ELSE 0
                          END
                         )
                                                ELSE 0
                                            END
                                           ),
                       @wCommRate03      = (CASE WHEN @vAgentCodeIn03 != '' THEN CommRate03 ELSE 0 END),
                       @wCommRate04      = (CASE WHEN @vAgentCodeIn04 != '' THEN CommRate04 ELSE 0 END),
                       @wCommRate05      = (CASE WHEN @vAgentCodeIn05 != '' THEN CommRate05 ELSE 0 END),
                       @wCommRate06      = (CASE WHEN @vAgentCodeIn06 != '' THEN CommRate06 ELSE 0 END),
                       @wCommRate07      = (CASE WHEN @vAgentCodeIn07 != '' THEN ISNULL(CommRate07, 0) ELSE 0 END),
                       @wCommRate08      = (CASE WHEN @vAgentCodeIn08 != '' THEN ISNULL(CommRate08, 0) ELSE 0 END),
                       @wCommRate09      = (CASE WHEN @vAgentCodeIn09 != '' THEN ISNULL(CommRate09, 0) ELSE 0 END),
                       @wCommRate10
                                         = (CASE
                                                WHEN @vAgentCodeIn10 != '' THEN
                       (CASE WHEN @vAgentCodeIn02 = '' THEN CommRate02 ELSE 0 END) + (CASE WHEN @vAgentCodeIn03 = '' THEN CommRate03 ELSE 0 END)
                       + (CASE WHEN @vAgentCodeIn04 = '' THEN CommRate04 ELSE 0 END) + (CASE WHEN @vAgentCodeIn05 = '' THEN CommRate05 ELSE 0 END)
                       + (CASE WHEN @vAgentCodeIn06 = '' THEN CommRate06 ELSE 0 END) + (CASE WHEN @vAgentCodeIn07 = '' THEN ISNULL(CommRate07, 0) ELSE 0 END)
                       + (CASE WHEN @vAgentCodeIn08 = '' THEN ISNULL(CommRate08, 0) ELSE 0 END) + (CASE WHEN @vAgentCodeIn09 = '' THEN ISNULL(CommRate09, 0) ELSE 0 END) + CommRate10
                                                ELSE 0
                                            END
                                           ),
                       @wIntroCommRate01 = IntroCommRate01,
                       @wIntroCommRate02 = CASE WHEN @vIntroducerCodeIn02 != '' THEN CommRate02 ELSE IntroCommRate02 END,
                       @wIntroCommRate03 = CASE WHEN @vIntroducerCodeIn03 != '' THEN CommRate02 ELSE IntroCommRate03 END,
                       @wIntroCommRate04 = CASE WHEN @vIntroducerCodeIn04 != '' THEN CommRate02 ELSE IntroCommRate04 END,
                       @wIntroCommRate05 = CASE WHEN @vIntroducerCodeIn05 != '' THEN CommRate02 ELSE IntroCommRate05 END
                FROM #AgentSettleItemList WITH (NOLOCK)
                WHERE CompNo = @wCompNo
                      AND CageCodeIn = @wCageCodeIn
                      AND SettleType = 'M'
                      AND Type = 'D'
                      AND RollTypeCode = @wRollTypeCode
                      AND LineGrp = ''
                      AND
                      (
                          EffectYearMth <= @pYearMth
                          AND
                          (
                              ExpireYearMth = ''
                              OR ExpireYearMth >= @pYearMth
                          )
                      )
                      AND CurrCode = @pCurrCode
                ORDER BY PeriodCodeIn DESC;

                -- Poker 佣金設定表想預設: 街線: 現金兩點全歸出碼戶口 , marker 1點歸公司, 1點歸線頭 非街線: 不論現金定marker, 一律問上線
                -- 非街線: A,Z,X,E,J
                DECLARE @sCompLineGrp TABLE
                (
                    wLineGrp VARCHAR(5)
                );
                INSERT INTO @sCompLineGrp
                (
                    wLineGrp
                )
                VALUES
                ('A'),
                ('Z'),
                ('X'),
                ('E'),
                ('J');

                SET @wCompCommRate = IIF(@sLineGrp IN ( SELECT sclg.wLineGrp FROM @sCompLineGrp AS sclg ), 0, (CASE @wRollTypeCode WHEN 'I' THEN 1 WHEN 'C' THEN 0 END));
                SET @wAgentCodeIn01 = ISNULL(@vAgentCodeIn01, '');
                SET @wAgentCodeIn02 = ISNULL(@vAgentCodeIn02, '');
                SET @wAgentCodeIn03 = ISNULL(@vAgentCodeIn03, '');
                SET @wAgentCodeIn04 = ISNULL(@vAgentCodeIn04, '');
                SET @wAgentCodeIn05 = ISNULL(@vAgentCodeIn05, '');
                SET @wAgentCodeIn06 = ISNULL(@vAgentCodeIn06, '');
                SET @wAgentCodeIn07 = ISNULL(@vAgentCodeIn07, '');
                SET @wAgentCodeIn08 = ISNULL(@vAgentCodeIn08, '');
                SET @wAgentCodeIn09 = ISNULL(@vAgentCodeIn09, '');
                SET @wAgentCodeIn10 = ISNULL(@vAgentCodeIn10, '');
                SET @wCommRate01 = ISNULL(@wCommRate01, 0);

                IF (ISNULL(@vAgentCodeIn10, '') = '') -- Agent = 股東
                BEGIN
                    SET @wCommRate02 = IIF(@sLineGrp IN ( SELECT sclg.wLineGrp FROM @sCompLineGrp AS sclg ), 0, (CASE @wRollTypeCode WHEN 'I' THEN 1 WHEN 'C' THEN 2 END));
                END;
                ELSE
                BEGIN
                    SET @wCommRate02 = IIF(@sLineGrp IN ( SELECT sclg.wLineGrp FROM @sCompLineGrp AS sclg ), 2, (CASE @wRollTypeCode WHEN 'I' THEN 1 WHEN 'C' THEN 0 END));
                END;

                SET @wCommRate03 = ISNULL(@wCommRate03, 0);
                SET @wCommRate04 = ISNULL(@wCommRate04, 0);
                SET @wCommRate05 = ISNULL(@wCommRate05, 0);
                SET @wCommRate06 = ISNULL(@wCommRate06, 0);
                SET @wCommRate07 = ISNULL(@wCommRate07, 0);
                SET @wCommRate08 = ISNULL(@wCommRate08, 0);
                SET @wCommRate09 = ISNULL(@wCommRate09, 0);
                SET @wCommRate10
                    = IIF(@sLineGrp IN ( SELECT sclg.wLineGrp FROM @sCompLineGrp AS sclg ), 0, (CASE @wRollTypeCode WHEN 'I' THEN 0 WHEN 'C' THEN IIF(ISNULL(@vAgentCodeIn10, '') = '', 0, 2)END));
                SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01, 0);
                SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02, 0);
                SET @wIntroCommRate03 = ISNULL(@wIntroCommRate03, 0);
                SET @wIntroCommRate04 = ISNULL(@wIntroCommRate04, 0);
                SET @wIntroCommRate05 = ISNULL(@wIntroCommRate05, 0);
                SET @wSettleCurrCode = ISNULL(@wSettleCurrCode, 0);

                EXEC spa.GetRowID @pCompNo, 'PokerSettleItemSet', @vRowID OUTPUT;

                INSERT INTO #SetSettleItemList
                (
                    RowID,
                    ItemSetCodeIn,
                    CompNo,
                    PeriodCodeIn,
                    CurrCode,
                    FxRate,
                    SettleType,
                    Type,
                    AgentCodeIn,
                    CompCodeIn,
                    AgentCodeIn01,
                    AgentCodeIn02,
                    AgentCodeIn03,
                    AgentCodeIn04,
                    AgentCodeIn05,
                    AgentCodeIn06,
                    AgentCodeIn07,
                    AgentCodeIn08,
                    AgentCodeIn09,
                    AgentCodeIn10,
                    IntroducerCodeIn01,
                    IntroducerCodeIn02,
                    IntroducerCodeIn03,
                    IntroducerCodeIn04,
                    IntroducerCodeIn05,
                    RollTypeCode,
                    CompCommRate,
                    CommRate01,
                    CommRate02,
                    CommRate03,
                    CommRate04,
                    CommRate05,
                    CommRate06,
                    CommRate07,
                    CommRate08,
                    CommRate09,
                    CommRate10,
                    IntroCommRate01,
                    IntroCommRate02,
                    IntroCommRate03,
                    IntroCommRate04,
                    IntroCommRate05,
                    Status,
                    UpdBy,
                    UpdDt,
                    EffectYearMth,
                    ExpireYearMth,
                    LineGrp,
                    AgentLevel01,
                    AgentLevel02,
                    AgentLevel03,
                    AgentLevel04,
                    AgentLevel05,
                    AgentLevel06,
                    AgentLevel07,
                    AgentLevel08,
                    AgentLevel09,
                    AgentLevel10,
                    SettleCurrCode,
                    CageCodeIn
                )
                SELECT @vRowID,
                       '',
                       @wCompNo,
                       @wPeriodCodeIn,
                       @pCurrCode,
                       @pFxRate,
                       'M',
                       'I',
                       @pAgentCodeIn,
                       @vCompCodeIn,
                       @wAgentCodeIn01,
                       @wAgentCodeIn02,
                       @wAgentCodeIn03,
                       @wAgentCodeIn04,
                       @wAgentCodeIn05,
                       @wAgentCodeIn06,
                       @wAgentCodeIn07,
                       @wAgentCodeIn08,
                       @wAgentCodeIn09,
                       @wAgentCodeIn10,
                       @vIntroducerCodeIn01,
                       @vIntroducerCodeIn02,
                       @vIntroducerCodeIn03,
                       @vIntroducerCodeIn04,
                       @vIntroducerCodeIn05,
                       @wRollTypeCode,
                       @wCompCommRate,
                       @wCommRate01,
                       @wCommRate02,
                       @wCommRate03,
                       @wCommRate04,
                       @wCommRate05,
                       @wCommRate06,
                       @wCommRate07,
                       @wCommRate08,
                       @wCommRate09,
                       @wCommRate10,
                       @wIntroCommRate01,
                       @wIntroCommRate02,
                       @wIntroCommRate03,
                       @wIntroCommRate04,
                       @wIntroCommRate05,
                       @wRecStatus,
                       1000000000,
                       @pUpdDt,
                       @pYearMth,
                       '',
                       '',
                       @vAgentLevel01,
                       @vAgentLevel02,
                       @vAgentLevel03,
                       @vAgentLevel04,
                       @vAgentLevel05,
                       @vAgentLevel06,
                       @vAgentLevel07,
                       @vAgentLevel08,
                       @vAgentLevel09,
                       @vAgentLevel10,
                       NULL,
                       @wCageCodeIn;
            END;

            SET @sLoopStart = @sLoopStart + 1;
        END;
    END;

    --IF NOT EXISTS
    --(
    --    SELECT esis.RowID
    --    FROM dbo.PokerSettleItemSet AS esis
    --    WHERE esis.CurrCode = @pCurrCode
    --          AND esis.CompNo = @pCompNo
    --          AND esis.CageCodeIn = @pCageCodeIn
    --          AND esis.Type = 'OD'
    --          AND esis.EffectYearMth <= @pYearMth
    --          AND esis.LineGrp = @sLineGrp
    --          AND
    --          (
    --              wExpireYearMth = ''
    --              OR wExpireYearMth >= @pYearMth
    --          )
    --)
    --   AND ISNULL(@sIsExternalLineGrp, 'N') = 'Y'
    --BEGIN
    --    IF ((SELECT COUNT(1) FROM #sCompRollTypeList AS scrtl) = 0)
    --    BEGIN
    --        INSERT INTO #sCompRollTypeList
    --        (
    --            RowID,
    --            wCompNo,
    --            wCageCodeIn,
    --            wRollTypeCode,
    --            wPeriodCodeIn,
    --            wIsUseLocalCurr,
    --            wGenStatus
    --        )
    --        SELECT ROW_NUMBER() OVER (ORDER BY mc.wSortSeq),
    --               mc.wCompNo,
    --               mc.wCageCodeIn,
    --               mr.wRollTypeCode,
    --               msp.wPeriodCodeIn,
    --               (CASE
    --                    WHEN
    --                    (
    --                        ISNULL(ms.wValue, '') != ''
    --                        AND
    --                        (
    --                            SELECT COUNT(*)
    --                            FROM dbo.mAgentLevel
    --                            WHERE wAgentCodeIn = @pAgentCodeIn
    --                                  AND wLvlAgentCodeIn IN
    --                                      (
    --                                          SELECT item AS wUpperAgentCodeIn
    --                                          FROM RollsMary.dbo.fnSplit(ms.wValue, ',')
    --                                          WHERE item != ''
    --                                      )
    --                        ) > 0
    --                    ) THEN 'Y'
    --                    ELSE 'N'
    --                END
    --               )         AS wIsUseLocalCurr,
    --               @sStatus
    --        FROM #sRollTypeCode                    AS mr
    --        INNER JOIN #sCompList                  AS mc
    --            ON 1 = 1
    --        INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
    --            ON msp.wCompNo = mc.wCompNo
    --               AND msp.wCageCodeIn = mc.wCageCodeIn
    --        LEFT JOIN dbo.mSysTable                AS ms
    --            ON ms.wLocationGrp = mc.wLocationGrp
    --               AND ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
    --        WHERE msp.wYear + msp.wMonth = @pYearMth
    --        ORDER BY mc.wSortSeq;
    --    END;

    --    INSERT INTO #AgentSettleItemList
    --    (
    --        RowID,
    --        wItemSetCodeIn,
    --        wCompNo,
    --        wPeriodCodeIn,
    --        wChipCode,
    --        wSettleType,
    --        wType,
    --        wAgentCodeIn,
    --        wCompCodeIn,
    --        wAgentCodeIn01,
    --        wAgentCodeIn02,
    --        wAgentCodeIn03,
    --        wAgentCodeIn04,
    --        wAgentCodeIn05,
    --        wAgentCodeIn06,
    --        wAgentCodeIn07,
    --        wAgentCodeIn08,
    --        wAgentCodeIn09,
    --        wAgentCodeIn10,
    --        wIntroducerCodeIn01,
    --        wIntroducerCodeIn02,
    --        wRollTypeCode,
    --        wCompCommRate,
    --        wCommRate01,
    --        wCommRate02,
    --        wCommRate03,
    --        wCommRate04,
    --        wCommRate05,
    --        wCommRate06,
    --        wCommRate07,
    --        wCommRate08,
    --        wCommRate09,
    --        wCommRate10,
    --        wIntroCommRate01,
    --        wIntroCommRate02,
    --        wCompDrinkRate,
    --        wDrinkRate01,
    --        wDrinkRate02,
    --        wDrinkRate03,
    --        wDrinkRate04,
    --        wDrinkRate05,
    --        wDrinkRate06,
    --        wDrinkRate07,
    --        wDrinkRate08,
    --        wDrinkRate09,
    --        wDrinkRate10,
    --        wIntroDrinkRate01,
    --        wIntroDrinkRate02,
    --        wStatus,
    --        wUpdBy,
    --        wUpdDt,
    --        wDrinkToCashRate,
    --        wDrinkPeriod,
    --        wDrinkStatus,
    --        wUpdBy_Drink,
    --        wUpdDt_Drink,
    --        wEffectYearMth,
    --        wExpireYearMth,
    --        wDrinkToCashRate_Share,
    --        wLineGrp,
    --        wAgentLevel01,
    --        wAgentLevel02,
    --        wAgentLevel03,
    --        wAgentLevel04,
    --        wAgentLevel05,
    --        wAgentLevel06,
    --        wAgentLevel07,
    --        wAgentLevel08,
    --        wAgentLevel09,
    --        wAgentLevel10,
    --        wCurrCode,
    --        wFxRate,
    --        wSettleCurrCode,
    --        wRemark,
    --        wPlayType,
    --        wCageCodeIn,
    --        wRewardsCodeIn01,
    --        wRewardsCommRate01,
    --        wRewardsDrinkRate01
    --    )
    --    SELECT RowID,
    --           wItemSetCodeIn,
    --           wCompNo,
    --           wPeriodCodeIn,
    --           wChipCode,
    --           wSettleType,
    --           wType,
    --           wAgentCodeIn,
    --           wCompCodeIn,
    --           wAgentCodeIn01,
    --           wAgentCodeIn02,
    --           wAgentCodeIn03,
    --           wAgentCodeIn04,
    --           wAgentCodeIn05,
    --           wAgentCodeIn06,
    --           wAgentCodeIn07,
    --           wAgentCodeIn08,
    --           wAgentCodeIn09,
    --           wAgentCodeIn10,
    --           wIntroducerCodeIn01,
    --           wIntroducerCodeIn02,
    --           wRollTypeCode,
    --           wCompCommRate,
    --           wCommRate01,
    --           wCommRate02,
    --           wCommRate03,
    --           wCommRate04,
    --           wCommRate05,
    --           wCommRate06,
    --           wCommRate07,
    --           wCommRate08,
    --           wCommRate09,
    --           wCommRate10,
    --           wIntroCommRate01,
    --           wIntroCommRate02,
    --           wCompDrinkRate,
    --           wDrinkRate01,
    --           wDrinkRate02,
    --           wDrinkRate03,
    --           wDrinkRate04,
    --           wDrinkRate05,
    --           wDrinkRate06,
    --           wDrinkRate07,
    --           wDrinkRate08,
    --           wDrinkRate09,
    --           wDrinkRate10,
    --           wIntroDrinkRate01,
    --           wIntroDrinkRate02,
    --           wStatus,
    --           wUpdBy,
    --           wUpdDt,
    --           wDrinkToCashRate,
    --           wDrinkPeriod,
    --           wDrinkStatus,
    --           wUpdBy_Drink,
    --           wUpdDt_Drink,
    --           wEffectYearMth,
    --           wExpireYearMth,
    --           wDrinkToCashRate_Share,
    --           wLineGrp,
    --           wAgentLevel01,
    --           wAgentLevel02,
    --           wAgentLevel03,
    --           wAgentLevel04,
    --           wAgentLevel05,
    --           wAgentLevel06,
    --           wAgentLevel07,
    --           wAgentLevel08,
    --           wAgentLevel09,
    --           wAgentLevel10,
    --           wCurrCode,
    --           wFxRate,
    --           wSettleCurrCode,
    --           wRemark,
    --           wPlayType,
    --           wCageCodeIn,
    --           wRewardsCodeIn01,
    --           wRewardsCommRate01,
    --           wRewardsDrinkRate01
    --    FROM dbo.PokerSettleItemSet
    --    WHERE wType = 'OD'
    --          AND
    --          (
    --              wEffectYearMth <= @pYearMth
    --              AND
    --              (
    --                  wExpireYearMth = ''
    --                  OR wExpireYearMth >= @pYearMth
    --              )
    --          )
    --          AND wLineGrp = @sLineGrp
    --          AND wCurrCode = @pCurrCode
    --          AND wChipCode = @pChipCode
    --          AND ISNULL(wPlayType, '') = @pPlayType;

    --    IF (
    --       (
    --           SELECT COUNT(1)
    --           FROM dbo.PokerSettleItemSet AS esis
    --           WHERE wType = 'D'
    --                 AND wLineGrp = ''
    --                 AND
    --                 (
    --                     wEffectYearMth <= @pYearMth
    --                     AND
    --                     (
    --                         wExpireYearMth = ''
    --                         OR wExpireYearMth >= @pYearMth
    --                     )
    --                 )
    --                 AND wChipCode = @pChipCode
    --                 AND wCurrCode = @pCurrCode
    --                 AND ISNULL(wPlayType, '') = @pPlayType
    --       ) = 0
    --       )
    --    BEGIN
    --        INSERT INTO #AgentSettleItemList
    --        (
    --            RowID,
    --            wItemSetCodeIn,
    --            wCompNo,
    --            wPeriodCodeIn,
    --            wChipCode,
    --            wSettleType,
    --            wType,
    --            wAgentCodeIn,
    --            wCompCodeIn,
    --            wAgentCodeIn01,
    --            wAgentCodeIn02,
    --            wAgentCodeIn03,
    --            wAgentCodeIn04,
    --            wAgentCodeIn05,
    --            wAgentCodeIn06,
    --            wAgentCodeIn07,
    --            wAgentCodeIn08,
    --            wAgentCodeIn09,
    --            wAgentCodeIn10,
    --            wIntroducerCodeIn01,
    --            wIntroducerCodeIn02,
    --            wRollTypeCode,
    --            wCompCommRate,
    --            wCommRate01,
    --            wCommRate02,
    --            wCommRate03,
    --            wCommRate04,
    --            wCommRate05,
    --            wCommRate06,
    --            wCommRate07,
    --            wCommRate08,
    --            wCommRate09,
    --            wCommRate10,
    --            wIntroCommRate01,
    --            wIntroCommRate02,
    --            wCompDrinkRate,
    --            wDrinkRate01,
    --            wDrinkRate02,
    --            wDrinkRate03,
    --            wDrinkRate04,
    --            wDrinkRate05,
    --            wDrinkRate06,
    --            wDrinkRate07,
    --            wDrinkRate08,
    --            wDrinkRate09,
    --            wDrinkRate10,
    --            wIntroDrinkRate01,
    --            wIntroDrinkRate02,
    --            wStatus,
    --            wUpdBy,
    --            wUpdDt,
    --            wDrinkToCashRate,
    --            wDrinkPeriod,
    --            wDrinkStatus,
    --            wUpdBy_Drink,
    --            wUpdDt_Drink,
    --            wEffectYearMth,
    --            wExpireYearMth,
    --            wDrinkToCashRate_Share,
    --            wLineGrp,
    --            wAgentLevel01,
    --            wAgentLevel02,
    --            wAgentLevel03,
    --            wAgentLevel04,
    --            wAgentLevel05,
    --            wAgentLevel06,
    --            wAgentLevel07,
    --            wAgentLevel08,
    --            wAgentLevel09,
    --            wAgentLevel10,
    --            wCurrCode,
    --            wFxRate,
    --            wSettleCurrCode,
    --            wRemark,
    --            wPlayType,
    --            wCageCodeIn,
    --            wRewardsCodeIn01,
    --            wRewardsCommRate01,
    --            wRewardsDrinkRate01
    --        )
    --        SELECT RowID,
    --               wItemSetCodeIn,
    --               wCompNo,
    --               wPeriodCodeIn,
    --               wChipCode,
    --               wSettleType,
    --               wType,
    --               wAgentCodeIn,
    --               wCompCodeIn,
    --               wAgentCodeIn01,
    --               wAgentCodeIn02,
    --               wAgentCodeIn03,
    --               wAgentCodeIn04,
    --               wAgentCodeIn05,
    --               wAgentCodeIn06,
    --               wAgentCodeIn07,
    --               wAgentCodeIn08,
    --               wAgentCodeIn09,
    --               wAgentCodeIn10,
    --               wIntroducerCodeIn01,
    --               wIntroducerCodeIn02,
    --               wRollTypeCode,
    --               wCompCommRate,
    --               wCommRate01,
    --               wCommRate02,
    --               wCommRate03,
    --               wCommRate04,
    --               wCommRate05,
    --               wCommRate06,
    --               wCommRate07,
    --               wCommRate08,
    --               wCommRate09,
    --               wCommRate10,
    --               wIntroCommRate01,
    --               wIntroCommRate02,
    --               wCompDrinkRate,
    --               wDrinkRate01,
    --               wDrinkRate02,
    --               wDrinkRate03,
    --               wDrinkRate04,
    --               wDrinkRate05,
    --               wDrinkRate06,
    --               wDrinkRate07,
    --               wDrinkRate08,
    --               wDrinkRate09,
    --               wDrinkRate10,
    --               wIntroDrinkRate01,
    --               wIntroDrinkRate02,
    --               wStatus,
    --               wUpdBy,
    --               wUpdDt,
    --               wDrinkToCashRate,
    --               wDrinkPeriod,
    --               wDrinkStatus,
    --               wUpdBy_Drink,
    --               wUpdDt_Drink,
    --               wEffectYearMth,
    --               wExpireYearMth,
    --               wDrinkToCashRate_Share,
    --               wLineGrp,
    --               wAgentLevel01,
    --               wAgentLevel02,
    --               wAgentLevel03,
    --               wAgentLevel04,
    --               wAgentLevel05,
    --               wAgentLevel06,
    --               wAgentLevel07,
    --               wAgentLevel08,
    --               wAgentLevel09,
    --               wAgentLevel10,
    --               wCurrCode,
    --               wFxRate,
    --               wSettleCurrCode,
    --               wRemark,
    --               wPlayType,
    --               wCageCodeIn,
    --               wRewardsCodeIn01,
    --               wRewardsCommRate01,
    --               wRewardsDrinkRate01
    --        FROM dbo.PokerSettleItemSet WITH (NOLOCK)
    --        WHERE wType = 'D'
    --              AND wLineGrp = ''
    --              AND
    --              (
    --                  wEffectYearMth <= @pYearMth
    --                  AND
    --                  (
    --                      wExpireYearMth = ''
    --                      OR wExpireYearMth >= @pYearMth
    --                  )
    --              )
    --              AND wChipCode = @pChipCode
    --              AND wCurrCode = @pCurrCode
    --              AND ISNULL(wPlayType, '') = @pPlayType;
    --    END;

    --    DECLARE @sODLoopStart INT = 0,
    --            @sODLoopCount INT =
    --            (
    --                SELECT COUNT(*) FROM #sCompRollTypeList
    --            );
    --    WHILE (@sODLoopStart < @sODLoopCount)
    --    BEGIN
    --        SELECT @wCompNo         = wCompNo,
    --               @wCageCodeIn     = wCageCodeIn,
    --               @wRollTypeCode   = wRollTypeCode,
    --               @wPeriodCodeIn   = wPeriodCodeIn,
    --               @wIsUseLocalCurr = wIsUseLocalCurr,
    --               @wRecStatus      = wGenStatus
    --        FROM #sCompRollTypeList
    --        WHERE RowID = @sODLoopStart + 1;

    --        IF
    --        (
    --            SELECT COUNT(RowID)
    --            FROM #AgentSettleItemList WITH (NOLOCK)
    --            WHERE wExpireYearMth = ''
    --                  AND wType = 'OD'
    --                  AND wCompNo = @wCompNo
    --                  AND wCageCodeIn = @wCageCodeIn
    --                  AND wLineGrp = @sLineGrp
    --                  AND wCurrCode = @pCurrCode
    --                  AND wChipCode = @pChipCode
    --                  AND ISNULL(wPlayType, '') = @pPlayType
    --                  AND wRollTypeCode = @wRollTypeCode
    --        ) = 0
    --        BEGIN

    --            --FIND Def CommRate
    --            SELECT TOP 1
    --                   @vRowID              = RowID,
    --                   @wCompCommRate       = wCompCommRate,
    --                   @wCommRate01         = wCommRate01,
    --                   @wCommRate02
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn02 != '' THEN
    --                   (CASE WHEN @vIntroducerCodeIn02 = '' THEN wCommRate02 ELSE 0 END)
    --                   + (CASE
    --                          WHEN @vAgentCodeIn10 = '' THEN
    --                              wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + ISNULL(wCommRate08, 0) + ISNULL(wCommRate09, 0) + ISNULL(wCommRate10, 0)
    --                          ELSE 0
    --                      END
    --                     )
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wCommRate03         = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
    --                   @wCommRate04         = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END),
    --                   @wCommRate05         = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END),
    --                   @wCommRate06         = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END),
    --                   @wCommRate07         = (CASE WHEN @vAgentCodeIn07 != '' THEN ISNULL(wCommRate07, 0) ELSE 0 END),
    --                   @wCommRate08         = (CASE WHEN @vAgentCodeIn08 != '' THEN ISNULL(wCommRate08, 0) ELSE 0 END),
    --                   @wCommRate09         = (CASE WHEN @vAgentCodeIn09 != '' THEN ISNULL(wCommRate09, 0) ELSE 0 END),
    --                   @wCommRate10
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn10 != '' THEN
    --                   (CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) + (CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) + (CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) + (CASE WHEN @vAgentCodeIn07 = '' THEN ISNULL(wCommRate07, 0) ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn08 = '' THEN ISNULL(wCommRate08, 0) ELSE 0 END) + (CASE WHEN @vAgentCodeIn09 = '' THEN ISNULL(wCommRate09, 0) ELSE 0 END) + wCommRate10
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wIntroCommRate01    = wIntroCommRate01,
    --                   @wIntroCommRate02    = CASE WHEN @vIntroducerCodeIn02 != '' THEN wCommRate02 ELSE wIntroCommRate02 END,
    --                   @wCompDrinkRate      = wCompDrinkRate,
    --                   @wDrinkRate01        = wDrinkRate01,
    --                   @wDrinkRate02
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn02 != '' THEN
    --                   (CASE WHEN @vIntroducerCodeIn02 = '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END)
    --                   + (CASE
    --                          WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10
    --                          ELSE 0
    --                      END
    --                     )
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wDrinkRate03        = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
    --                   @wDrinkRate04        = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
    --                   @wDrinkRate05        = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
    --                   @wDrinkRate06        = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
    --                   @wDrinkRate07        = (CASE WHEN @vAgentCodeIn07 != '' THEN ISNULL(wDrinkRate07, 0) ELSE 0 END),
    --                   @wDrinkRate08        = (CASE WHEN @vAgentCodeIn08 != '' THEN ISNULL(wDrinkRate08, 0) ELSE 0 END),
    --                   @wDrinkRate09        = (CASE WHEN @vAgentCodeIn09 != '' THEN ISNULL(wDrinkRate09, 0) ELSE 0 END),
    --                   @wDrinkRate10
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn10 != '' THEN
    --                   (CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) + (CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) + (CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) + (CASE WHEN @vAgentCodeIn07 = '' THEN ISNULL(wDrinkRate07, 0) ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn08 = '' THEN ISNULL(wDrinkRate08, 0) ELSE 0 END) + (CASE WHEN @vAgentCodeIn09 = '' THEN ISNULL(wDrinkRate09, 0) ELSE 0 END) + wDrinkRate10
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wIntroDrinkRate01   = wIntroDrinkRate01,
    --                   @wIntroDrinkRate02   = CASE WHEN @vIntroducerCodeIn02 != '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END,
    --                   @wRewardsCommRate01  = wRewardsCommRate01,
    --                   @wRewardsDrinkRate01 = wRewardsDrinkRate01
    --            FROM #AgentSettleItemList WITH (NOLOCK)
    --            WHERE wCompNo = @wCompNo
    --                  AND wCageCodeIn = @wCageCodeIn
    --                  AND wSettleType = 'M'
    --                  AND wType = 'D'
    --                  AND wRollTypeCode = @wRollTypeCode
    --                  AND wLineGrp = ''
    --                  AND
    --                  (
    --                      wEffectYearMth <= @pYearMth
    --                      AND
    --                      (
    --                          wExpireYearMth = ''
    --                          OR wExpireYearMth >= @pYearMth
    --                      )
    --                  )
    --                  AND wChipCode = @pChipCode
    --                  AND wCurrCode = @pCurrCode
    --                  AND ISNULL(wPlayType, '') = @pPlayType
    --            ORDER BY wPeriodCodeIn DESC;

    --            SET @wCompCommRate = ISNULL(@wCompCommRate, 0);
    --            SET @wCommRate01 = ISNULL(@wCommRate01, 0);
    --            SET @wCommRate02 = ISNULL(@wCommRate02, 0);
    --            SET @wCommRate03 = ISNULL(@wCommRate03, 0);
    --            SET @wCommRate04 = ISNULL(@wCommRate04, 0);
    --            SET @wCommRate05 = ISNULL(@wCommRate05, 0);
    --            SET @wCommRate06 = ISNULL(@wCommRate06, 0);
    --            SET @wCommRate07 = ISNULL(@wCommRate07, 0);
    --            SET @wCommRate08 = ISNULL(@wCommRate08, 0);
    --            SET @wCommRate09 = ISNULL(@wCommRate09, 0);
    --            SET @wCommRate10 = ISNULL(@wCommRate10, 0);
    --            SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01, 0);
    --            SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02, 0);
    --            SET @wCompDrinkRate = ISNULL(@wCompDrinkRate, 0);
    --            SET @wDrinkRate01 = ISNULL(@wDrinkRate01, 0);
    --            SET @wDrinkRate02 = ISNULL(@wDrinkRate02, 0);
    --            SET @wDrinkRate03 = ISNULL(@wDrinkRate03, 0);
    --            SET @wDrinkRate04 = ISNULL(@wDrinkRate04, 0);
    --            SET @wDrinkRate05 = ISNULL(@wDrinkRate05, 0);
    --            SET @wDrinkRate06 = ISNULL(@wDrinkRate06, 0);
    --            SET @wDrinkRate07 = ISNULL(@wDrinkRate07, 0);
    --            SET @wDrinkRate08 = ISNULL(@wDrinkRate08, 0);
    --            SET @wDrinkRate09 = ISNULL(@wDrinkRate09, 0);
    --            SET @wDrinkRate10 = ISNULL(@wDrinkRate10, 0);
    --            SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01, 0);
    --            SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02, 0);
    --            SET @wSettleCurrCode = ISNULL(@wSettleCurrCode, 0);
    --            SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01, 0);
    --            SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01, 0);

    --            EXEC spa.GetRowID @pCompNo, 'PokerSettleItemSet', @vRowID OUTPUT;

    --            INSERT INTO #SetSettleItemList
    --            (
    --                RowID,
    --                wItemSetCodeIn,
    --                wCompNo,
    --                wPeriodCodeIn,
    --                wCurrCode,
    --                wFxRate,
    --                wChipCode,
    --                wSettleType,
    --                wType,
    --                wAgentCodeIn,
    --                wCompCodeIn,
    --                wAgentCodeIn01,
    --                wAgentCodeIn02,
    --                wAgentCodeIn03,
    --                wAgentCodeIn04,
    --                wAgentCodeIn05,
    --                wAgentCodeIn06,
    --                wAgentCodeIn07,
    --                wAgentCodeIn08,
    --                wAgentCodeIn09,
    --                wAgentCodeIn10,
    --                wIntroducerCodeIn01,
    --                wIntroducerCodeIn02,
    --                wRollTypeCode,
    --                wCompCommRate,
    --                wCommRate01,
    --                wCommRate02,
    --                wCommRate03,
    --                wCommRate04,
    --                wCommRate05,
    --                wCommRate06,
    --                wCommRate07,
    --                wCommRate08,
    --                wCommRate09,
    --                wCommRate10,
    --                wIntroCommRate01,
    --                wIntroCommRate02,
    --                wCompDrinkRate,
    --                wDrinkRate01,
    --                wDrinkRate02,
    --                wDrinkRate03,
    --                wDrinkRate04,
    --                wDrinkRate05,
    --                wDrinkRate06,
    --                wDrinkRate07,
    --                wDrinkRate08,
    --                wDrinkRate09,
    --                wDrinkRate10,
    --                wIntroDrinkRate01,
    --                wIntroDrinkRate02,
    --                wStatus,
    --                wUpdBy,
    --                wUpdDt,
    --                wDrinkToCashRate,
    --                wDrinkPeriod,
    --                wDrinkStatus,
    --                wUpdBy_Drink,
    --                wUpdDt_Drink,
    --                wEffectYearMth,
    --                wExpireYearMth,
    --                wDrinkToCashRate_Share,
    --                wLineGrp,
    --                wAgentLevel01,
    --                wAgentLevel02,
    --                wAgentLevel03,
    --                wAgentLevel04,
    --                wAgentLevel05,
    --                wAgentLevel06,
    --                wAgentLevel07,
    --                wAgentLevel08,
    --                wAgentLevel09,
    --                wAgentLevel10,
    --                wSettleCurrCode,
    --                wPlayType,
    --                wCageCodeIn,
    --                wRewardsCodeIn01,
    --                wRewardsCommRate01,
    --                wRewardsDrinkRate01
    --            )
    --            SELECT @vRowID,
    --                   '',
    --                   @wCompNo,
    --                   @wPeriodCodeIn,
    --                   @pCurrCode,
    --                   @pFxRate,
    --                   @pChipCode,
    --                   'M',
    --                   'OD',
    --                   '',
    --                   @vCompCodeIn,
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   @wRollTypeCode,
    --                   @wCompCommRate,
    --                   @wCommRate01,
    --                   @wCommRate02,
    --                   @wCommRate03,
    --                   @wCommRate04,
    --                   @wCommRate05,
    --                   @wCommRate06,
    --                   @wCommRate07,
    --                   @wCommRate08,
    --                   @wCommRate09,
    --                   @wCommRate10,
    --                   @wIntroCommRate01,
    --                   @wIntroCommRate02,
    --                   @wCompDrinkRate,
    --                   @wDrinkRate01,
    --                   @wDrinkRate02,
    --                   @wDrinkRate03,
    --                   @wDrinkRate04,
    --                   @wDrinkRate05,
    --                   @wDrinkRate06,
    --                   @wDrinkRate07,
    --                   @wDrinkRate08,
    --                   @wDrinkRate09,
    --                   @wDrinkRate10,
    --                   @wIntroDrinkRate01,
    --                   @wIntroDrinkRate02,
    --                   @wRecStatus,
    --                   1000000000,
    --                   @pUpdDt,
    --                   0,
    --                   0,
    --                   'O',
    --                   1000000000,
    --                   @pUpdDt,
    --                   @pYearMth,
    --                   '',
    --                   0,
    --                   @sLineGrp,
    --                   @vAgentLevel01,
    --                   @vAgentLevel02,
    --                   @vAgentLevel03,
    --                   @vAgentLevel04,
    --                   @vAgentLevel05,
    --                   @vAgentLevel06,
    --                   @vAgentLevel07,
    --                   @vAgentLevel08,
    --                   @vAgentLevel09,
    --                   @vAgentLevel10,
    --                   NULL,
    --                   @pPlayType,
    --                   @wCageCodeIn,
    --                   '',
    --                   @wRewardsCommRate01,
    --                   @wRewardsDrinkRate01;
    --        END;

    --        SET @sODLoopStart = @sODLoopStart + 1;
    --    END;
    --END;

    --IF NOT EXISTS
    --(
    --    SELECT esis.RowID
    --    FROM dbo.PokerSettleItemSet AS esis
    --    WHERE ISNULL(esis.wPlayType, '') = @pPlayType
    --          AND esis.wChipCode = @pChipCode
    --          AND esis.wCurrCode = @pCurrCode
    --          AND esis.wCompNo = @pCompNo
    --          AND esis.wCageCodeIn = @pCageCodeIn
    --          AND esis.wType = 'OD'
    --          AND esis.wEffectYearMth <= @pYearMth
    --          AND esis.wLineGrp = @sShareGrp
    --          AND
    --          (
    --              wExpireYearMth = ''
    --              OR wExpireYearMth >= @pYearMth
    --          )
    --)
    --   AND ISNULL(@sIsExternalShareGrp, 'N') = 'Y'
    --BEGIN
    --    IF ((SELECT COUNT(1) FROM #sCompRollTypeList AS scrtl) = 0)
    --    BEGIN
    --        INSERT INTO #sCompRollTypeList
    --        (
    --            RowID,
    --            wCompNo,
    --            wCageCodeIn,
    --            wRollTypeCode,
    --            wPeriodCodeIn,
    --            wIsUseLocalCurr,
    --            wGenStatus
    --        )
    --        SELECT ROW_NUMBER() OVER (ORDER BY mc.wSortSeq),
    --               mc.wCompNo,
    --               mc.wCageCodeIn,
    --               mr.wRollTypeCode,
    --               msp.wPeriodCodeIn,
    --               (CASE
    --                    WHEN
    --                    (
    --                        ISNULL(ms.wValue, '') != ''
    --                        AND
    --                        (
    --                            SELECT COUNT(*)
    --                            FROM dbo.mAgentLevel
    --                            WHERE wAgentCodeIn = @pAgentCodeIn
    --                                  AND wLvlAgentCodeIn IN
    --                                      (
    --                                          SELECT item AS wUpperAgentCodeIn
    --                                          FROM RollsMary.dbo.fnSplit(ms.wValue, ',')
    --                                          WHERE item != ''
    --                                      )
    --                        ) > 0
    --                    ) THEN 'Y'
    --                    ELSE 'N'
    --                END
    --               )         AS wIsUseLocalCurr,
    --               @sStatus
    --        FROM #sRollTypeCode                    AS mr
    --        INNER JOIN #sCompList                  AS mc
    --            ON 1 = 1
    --        INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
    --            ON msp.wCompNo = mc.wCompNo
    --               AND msp.wCageCodeIn = mc.wCageCodeIn
    --        LEFT JOIN dbo.mSysTable                AS ms
    --            ON ms.wLocationGrp = mc.wLocationGrp
    --               AND ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
    --        WHERE msp.wYear + msp.wMonth = @pYearMth
    --        ORDER BY mc.wSortSeq;
    --    END;

    --    INSERT INTO #AgentSettleItemList
    --    (
    --        RowID,
    --        wItemSetCodeIn,
    --        wCompNo,
    --        wPeriodCodeIn,
    --        wChipCode,
    --        wSettleType,
    --        wType,
    --        wAgentCodeIn,
    --        wCompCodeIn,
    --        wAgentCodeIn01,
    --        wAgentCodeIn02,
    --        wAgentCodeIn03,
    --        wAgentCodeIn04,
    --        wAgentCodeIn05,
    --        wAgentCodeIn06,
    --        wAgentCodeIn07,
    --        wAgentCodeIn08,
    --        wAgentCodeIn09,
    --        wAgentCodeIn10,
    --        wIntroducerCodeIn01,
    --        wIntroducerCodeIn02,
    --        wRollTypeCode,
    --        wCompCommRate,
    --        wCommRate01,
    --        wCommRate02,
    --        wCommRate03,
    --        wCommRate04,
    --        wCommRate05,
    --        wCommRate06,
    --        wCommRate07,
    --        wCommRate08,
    --        wCommRate09,
    --        wCommRate10,
    --        wIntroCommRate01,
    --        wIntroCommRate02,
    --        wCompDrinkRate,
    --        wDrinkRate01,
    --        wDrinkRate02,
    --        wDrinkRate03,
    --        wDrinkRate04,
    --        wDrinkRate05,
    --        wDrinkRate06,
    --        wDrinkRate07,
    --        wDrinkRate08,
    --        wDrinkRate09,
    --        wDrinkRate10,
    --        wIntroDrinkRate01,
    --        wIntroDrinkRate02,
    --        wStatus,
    --        wUpdBy,
    --        wUpdDt,
    --        wDrinkToCashRate,
    --        wDrinkPeriod,
    --        wDrinkStatus,
    --        wUpdBy_Drink,
    --        wUpdDt_Drink,
    --        wEffectYearMth,
    --        wExpireYearMth,
    --        wDrinkToCashRate_Share,
    --        wLineGrp,
    --        wAgentLevel01,
    --        wAgentLevel02,
    --        wAgentLevel03,
    --        wAgentLevel04,
    --        wAgentLevel05,
    --        wAgentLevel06,
    --        wAgentLevel07,
    --        wAgentLevel08,
    --        wAgentLevel09,
    --        wAgentLevel10,
    --        wCurrCode,
    --        wFxRate,
    --        wSettleCurrCode,
    --        wRemark,
    --        wPlayType,
    --        wCageCodeIn,
    --        wRewardsCodeIn01,
    --        wRewardsCommRate01,
    --        wRewardsDrinkRate01
    --    )
    --    SELECT RowID,
    --           wItemSetCodeIn,
    --           wCompNo,
    --           wPeriodCodeIn,
    --           wChipCode,
    --           wSettleType,
    --           wType,
    --           wAgentCodeIn,
    --           wCompCodeIn,
    --           wAgentCodeIn01,
    --           wAgentCodeIn02,
    --           wAgentCodeIn03,
    --           wAgentCodeIn04,
    --           wAgentCodeIn05,
    --           wAgentCodeIn06,
    --           wAgentCodeIn07,
    --           wAgentCodeIn08,
    --           wAgentCodeIn09,
    --           wAgentCodeIn10,
    --           wIntroducerCodeIn01,
    --           wIntroducerCodeIn02,
    --           wRollTypeCode,
    --           wCompCommRate,
    --           wCommRate01,
    --           wCommRate02,
    --           wCommRate03,
    --           wCommRate04,
    --           wCommRate05,
    --           wCommRate06,
    --           wCommRate07,
    --           wCommRate08,
    --           wCommRate09,
    --           wCommRate10,
    --           wIntroCommRate01,
    --           wIntroCommRate02,
    --           wCompDrinkRate,
    --           wDrinkRate01,
    --           wDrinkRate02,
    --           wDrinkRate03,
    --           wDrinkRate04,
    --           wDrinkRate05,
    --           wDrinkRate06,
    --           wDrinkRate07,
    --           wDrinkRate08,
    --           wDrinkRate09,
    --           wDrinkRate10,
    --           wIntroDrinkRate01,
    --           wIntroDrinkRate02,
    --           wStatus,
    --           wUpdBy,
    --           wUpdDt,
    --           wDrinkToCashRate,
    --           wDrinkPeriod,
    --           wDrinkStatus,
    --           wUpdBy_Drink,
    --           wUpdDt_Drink,
    --           wEffectYearMth,
    --           wExpireYearMth,
    --           wDrinkToCashRate_Share,
    --           wLineGrp,
    --           wAgentLevel01,
    --           wAgentLevel02,
    --           wAgentLevel03,
    --           wAgentLevel04,
    --           wAgentLevel05,
    --           wAgentLevel06,
    --           wAgentLevel07,
    --           wAgentLevel08,
    --           wAgentLevel09,
    --           wAgentLevel10,
    --           wCurrCode,
    --           wFxRate,
    --           wSettleCurrCode,
    --           wRemark,
    --           wPlayType,
    --           wCageCodeIn,
    --           wRewardsCodeIn01,
    --           wRewardsCommRate01,
    --           wRewardsDrinkRate01
    --    FROM dbo.PokerSettleItemSet
    --    WHERE wType = 'OD'
    --          AND
    --          (
    --              wEffectYearMth <= @pYearMth
    --              AND
    --              (
    --                  wExpireYearMth = ''
    --                  OR wExpireYearMth >= @pYearMth
    --              )
    --          )
    --          AND wLineGrp = @sShareGrp
    --          AND wCurrCode = @pCurrCode
    --          AND wChipCode = @pChipCode
    --          AND ISNULL(wPlayType, '') = @pPlayType;

    --    IF (
    --       (
    --           SELECT COUNT(1)
    --           FROM dbo.PokerSettleItemSet AS esis
    --           WHERE wType = 'D'
    --                 AND wLineGrp = ''
    --                 AND
    --                 (
    --                     wEffectYearMth <= @pYearMth
    --                     AND
    --                     (
    --                         wExpireYearMth = ''
    --                         OR wExpireYearMth >= @pYearMth
    --                     )
    --                 )
    --                 AND wChipCode = @pChipCode
    --                 AND wCurrCode = @pCurrCode
    --                 AND ISNULL(wPlayType, '') = @pPlayType
    --       ) = 0
    --       )
    --    BEGIN
    --        INSERT INTO #AgentSettleItemList
    --        (
    --            RowID,
    --            wItemSetCodeIn,
    --            wCompNo,
    --            wPeriodCodeIn,
    --            wChipCode,
    --            wSettleType,
    --            wType,
    --            wAgentCodeIn,
    --            wCompCodeIn,
    --            wAgentCodeIn01,
    --            wAgentCodeIn02,
    --            wAgentCodeIn03,
    --            wAgentCodeIn04,
    --            wAgentCodeIn05,
    --            wAgentCodeIn06,
    --            wAgentCodeIn07,
    --            wAgentCodeIn08,
    --            wAgentCodeIn09,
    --            wAgentCodeIn10,
    --            wIntroducerCodeIn01,
    --            wIntroducerCodeIn02,
    --            wRollTypeCode,
    --            wCompCommRate,
    --            wCommRate01,
    --            wCommRate02,
    --            wCommRate03,
    --            wCommRate04,
    --            wCommRate05,
    --            wCommRate06,
    --            wCommRate07,
    --            wCommRate08,
    --            wCommRate09,
    --            wCommRate10,
    --            wIntroCommRate01,
    --            wIntroCommRate02,
    --            wCompDrinkRate,
    --            wDrinkRate01,
    --            wDrinkRate02,
    --            wDrinkRate03,
    --            wDrinkRate04,
    --            wDrinkRate05,
    --            wDrinkRate06,
    --            wDrinkRate07,
    --            wDrinkRate08,
    --            wDrinkRate09,
    --            wDrinkRate10,
    --            wIntroDrinkRate01,
    --            wIntroDrinkRate02,
    --            wStatus,
    --            wUpdBy,
    --            wUpdDt,
    --            wDrinkToCashRate,
    --            wDrinkPeriod,
    --            wDrinkStatus,
    --            wUpdBy_Drink,
    --            wUpdDt_Drink,
    --            wEffectYearMth,
    --            wExpireYearMth,
    --            wDrinkToCashRate_Share,
    --            wLineGrp,
    --            wAgentLevel01,
    --            wAgentLevel02,
    --            wAgentLevel03,
    --            wAgentLevel04,
    --            wAgentLevel05,
    --            wAgentLevel06,
    --            wAgentLevel07,
    --            wAgentLevel08,
    --            wAgentLevel09,
    --            wAgentLevel10,
    --            wCurrCode,
    --            wFxRate,
    --            wSettleCurrCode,
    --            wRemark,
    --            wPlayType,
    --            wCageCodeIn,
    --            wRewardsCodeIn01,
    --            wRewardsCommRate01,
    --            wRewardsDrinkRate01
    --        )
    --        SELECT RowID,
    --               wItemSetCodeIn,
    --               wCompNo,
    --               wPeriodCodeIn,
    --               wChipCode,
    --               wSettleType,
    --               wType,
    --               wAgentCodeIn,
    --               wCompCodeIn,
    --               wAgentCodeIn01,
    --               wAgentCodeIn02,
    --               wAgentCodeIn03,
    --               wAgentCodeIn04,
    --               wAgentCodeIn05,
    --               wAgentCodeIn06,
    --               wAgentCodeIn07,
    --               wAgentCodeIn08,
    --               wAgentCodeIn09,
    --               wAgentCodeIn10,
    --               wIntroducerCodeIn01,
    --               wIntroducerCodeIn02,
    --               wRollTypeCode,
    --               wCompCommRate,
    --               wCommRate01,
    --               wCommRate02,
    --               wCommRate03,
    --               wCommRate04,
    --               wCommRate05,
    --               wCommRate06,
    --               wCommRate07,
    --               wCommRate08,
    --               wCommRate09,
    --               wCommRate10,
    --               wIntroCommRate01,
    --               wIntroCommRate02,
    --               wCompDrinkRate,
    --               wDrinkRate01,
    --               wDrinkRate02,
    --               wDrinkRate03,
    --               wDrinkRate04,
    --               wDrinkRate05,
    --               wDrinkRate06,
    --               wDrinkRate07,
    --               wDrinkRate08,
    --               wDrinkRate09,
    --               wDrinkRate10,
    --               wIntroDrinkRate01,
    --               wIntroDrinkRate02,
    --               wStatus,
    --               wUpdBy,
    --               wUpdDt,
    --               wDrinkToCashRate,
    --               wDrinkPeriod,
    --               wDrinkStatus,
    --               wUpdBy_Drink,
    --               wUpdDt_Drink,
    --               wEffectYearMth,
    --               wExpireYearMth,
    --               wDrinkToCashRate_Share,
    --               wLineGrp,
    --               wAgentLevel01,
    --               wAgentLevel02,
    --               wAgentLevel03,
    --               wAgentLevel04,
    --               wAgentLevel05,
    --               wAgentLevel06,
    --               wAgentLevel07,
    --               wAgentLevel08,
    --               wAgentLevel09,
    --               wAgentLevel10,
    --               wCurrCode,
    --               wFxRate,
    --               wSettleCurrCode,
    --               wRemark,
    --               wPlayType,
    --               wCageCodeIn,
    --               wRewardsCodeIn01,
    --               wRewardsCommRate01,
    --               wRewardsDrinkRate01
    --        FROM dbo.PokerSettleItemSet WITH (NOLOCK)
    --        WHERE wType = 'D'
    --              AND wLineGrp = ''
    --              AND
    --              (
    --                  wEffectYearMth <= @pYearMth
    --                  AND
    --                  (
    --                      wExpireYearMth = ''
    --                      OR wExpireYearMth >= @pYearMth
    --                  )
    --              )
    --              AND wChipCode = @pChipCode
    --              AND wCurrCode = @pCurrCode
    --              AND ISNULL(wPlayType, '') = @pPlayType;
    --    END;

    --    DECLARE @sODSLoopStart INT = 0,
    --            @sODSLoopCount INT =
    --            (
    --                SELECT COUNT(*) FROM #sCompRollTypeList
    --            );
    --    WHILE (@sODSLoopStart < @sODSLoopCount)
    --    BEGIN
    --        SELECT @wCompNo         = wCompNo,
    --               @wCageCodeIn     = wCageCodeIn,
    --               @wRollTypeCode   = wRollTypeCode,
    --               @wPeriodCodeIn   = wPeriodCodeIn,
    --               @wIsUseLocalCurr = wIsUseLocalCurr,
    --               @wRecStatus      = wGenStatus
    --        FROM #sCompRollTypeList
    --        WHERE RowID = @sODSLoopStart + 1;

    --        IF
    --        (
    --            SELECT COUNT(RowID)
    --            FROM #AgentSettleItemList WITH (NOLOCK)
    --            WHERE wExpireYearMth = ''
    --                  AND wType = 'OD'
    --                  AND wCompNo = @wCompNo
    --                  AND wCageCodeIn = @wCageCodeIn
    --                  AND wLineGrp = @sShareGrp
    --                  AND wCurrCode = @pCurrCode
    --                  AND wChipCode = @pChipCode
    --                  AND ISNULL(wPlayType, '') = @pPlayType
    --                  AND wRollTypeCode = @wRollTypeCode
    --        ) = 0
    --        BEGIN

    --            --FIND Def CommRate
    --            SELECT TOP 1
    --                   @vRowID              = RowID,
    --                   @wCompCommRate       = wCompCommRate,
    --                   @wCommRate01         = wCommRate01,
    --                   @wCommRate02
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn02 != '' THEN
    --                   (CASE WHEN @vIntroducerCodeIn02 = '' THEN wCommRate02 ELSE 0 END)
    --                   + (CASE
    --                          WHEN @vAgentCodeIn10 = '' THEN
    --                              wCommRate03 + wCommRate04 + wCommRate05 + wCommRate06 + wCommRate07 + ISNULL(wCommRate08, 0) + ISNULL(wCommRate09, 0) + ISNULL(wCommRate10, 0)
    --                          ELSE 0
    --                      END
    --                     )
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wCommRate03         = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
    --                   @wCommRate04         = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END),
    --                   @wCommRate05         = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END),
    --                   @wCommRate06         = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END),
    --                   @wCommRate07         = (CASE WHEN @vAgentCodeIn07 != '' THEN ISNULL(wCommRate07, 0) ELSE 0 END),
    --                   @wCommRate08         = (CASE WHEN @vAgentCodeIn08 != '' THEN ISNULL(wCommRate08, 0) ELSE 0 END),
    --                   @wCommRate09         = (CASE WHEN @vAgentCodeIn09 != '' THEN ISNULL(wCommRate09, 0) ELSE 0 END),
    --                   @wCommRate10
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn10 != '' THEN
    --                   (CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) + (CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) + (CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) + (CASE WHEN @vAgentCodeIn07 = '' THEN ISNULL(wCommRate07, 0) ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn08 = '' THEN ISNULL(wCommRate08, 0) ELSE 0 END) + (CASE WHEN @vAgentCodeIn09 = '' THEN ISNULL(wCommRate09, 0) ELSE 0 END) + wCommRate10
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wIntroCommRate01    = wIntroCommRate01,
    --                   @wIntroCommRate02    = CASE WHEN @vIntroducerCodeIn02 != '' THEN wCommRate02 ELSE wIntroCommRate02 END,
    --                   @wCompDrinkRate      = wCompDrinkRate,
    --                   @wDrinkRate01        = wDrinkRate01,
    --                   @wDrinkRate02
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn02 != '' THEN
    --                   (CASE WHEN @vIntroducerCodeIn02 = '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END)
    --                   + (CASE
    --                          WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03 + wDrinkRate04 + wDrinkRate05 + wDrinkRate06 + wDrinkRate07 + wDrinkRate08 + wDrinkRate09 + wDrinkRate10
    --                          ELSE 0
    --                      END
    --                     )
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wDrinkRate03        = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
    --                   @wDrinkRate04        = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
    --                   @wDrinkRate05        = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
    --                   @wDrinkRate06        = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
    --                   @wDrinkRate07        = (CASE WHEN @vAgentCodeIn07 != '' THEN ISNULL(wDrinkRate07, 0) ELSE 0 END),
    --                   @wDrinkRate08        = (CASE WHEN @vAgentCodeIn08 != '' THEN ISNULL(wDrinkRate08, 0) ELSE 0 END),
    --                   @wDrinkRate09        = (CASE WHEN @vAgentCodeIn09 != '' THEN ISNULL(wDrinkRate09, 0) ELSE 0 END),
    --                   @wDrinkRate10
    --                                        = (CASE
    --                                               WHEN @vAgentCodeIn10 != '' THEN
    --                   (CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) + (CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) + (CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) + (CASE WHEN @vAgentCodeIn07 = '' THEN ISNULL(wDrinkRate07, 0) ELSE 0 END)
    --                   + (CASE WHEN @vAgentCodeIn08 = '' THEN ISNULL(wDrinkRate08, 0) ELSE 0 END) + (CASE WHEN @vAgentCodeIn09 = '' THEN ISNULL(wDrinkRate09, 0) ELSE 0 END) + wDrinkRate10
    --                                               ELSE 0
    --                                           END
    --                                          ),
    --                   @wIntroDrinkRate01   = wIntroDrinkRate01,
    --                   @wIntroDrinkRate02   = CASE WHEN @vIntroducerCodeIn02 != '' THEN wDrinkRate02 ELSE wIntroDrinkRate02 END,
    --                   @wRewardsCommRate01  = wRewardsCommRate01,
    --                   @wRewardsDrinkRate01 = wRewardsDrinkRate01
    --            FROM #AgentSettleItemList WITH (NOLOCK)
    --            WHERE wCompNo = @wCompNo
    --                  AND wCageCodeIn = @wCageCodeIn
    --                  AND wSettleType = 'M'
    --                  AND wType = 'D'
    --                  AND wRollTypeCode = @wRollTypeCode
    --                  AND wLineGrp = ''
    --                  AND
    --                  (
    --                      wEffectYearMth <= @pYearMth
    --                      AND
    --                      (
    --                          wExpireYearMth = ''
    --                          OR wExpireYearMth >= @pYearMth
    --                      )
    --                  )
    --                  AND wChipCode = @pChipCode
    --                  AND wCurrCode = @pCurrCode
    --                  AND ISNULL(wPlayType, '') = @pPlayType
    --            ORDER BY wPeriodCodeIn DESC;

    --            SET @wCompCommRate = ISNULL(@wCompCommRate, 0);
    --            SET @wCommRate01 = ISNULL(@wCommRate01, 0);
    --            SET @wCommRate02 = ISNULL(@wCommRate02, 0);
    --            SET @wCommRate03 = ISNULL(@wCommRate03, 0);
    --            SET @wCommRate04 = ISNULL(@wCommRate04, 0);
    --            SET @wCommRate05 = ISNULL(@wCommRate05, 0);
    --            SET @wCommRate06 = ISNULL(@wCommRate06, 0);
    --            SET @wCommRate07 = ISNULL(@wCommRate07, 0);
    --            SET @wCommRate08 = ISNULL(@wCommRate08, 0);
    --            SET @wCommRate09 = ISNULL(@wCommRate09, 0);
    --            SET @wCommRate10 = ISNULL(@wCommRate10, 0);
    --            SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01, 0);
    --            SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02, 0);
    --            SET @wCompDrinkRate = ISNULL(@wCompDrinkRate, 0);
    --            SET @wDrinkRate01 = ISNULL(@wDrinkRate01, 0);
    --            SET @wDrinkRate02 = ISNULL(@wDrinkRate02, 0);
    --            SET @wDrinkRate03 = ISNULL(@wDrinkRate03, 0);
    --            SET @wDrinkRate04 = ISNULL(@wDrinkRate04, 0);
    --            SET @wDrinkRate05 = ISNULL(@wDrinkRate05, 0);
    --            SET @wDrinkRate06 = ISNULL(@wDrinkRate06, 0);
    --            SET @wDrinkRate07 = ISNULL(@wDrinkRate07, 0);
    --            SET @wDrinkRate08 = ISNULL(@wDrinkRate08, 0);
    --            SET @wDrinkRate09 = ISNULL(@wDrinkRate09, 0);
    --            SET @wDrinkRate10 = ISNULL(@wDrinkRate10, 0);
    --            SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01, 0);
    --            SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02, 0);
    --            SET @wSettleCurrCode = ISNULL(@wSettleCurrCode, 0);
    --            SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01, 0);
    --            SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01, 0);

    --            EXEC spa.GetRowID @pCompNo, 'PokerSettleItemSet', @vRowID OUTPUT;

    --            INSERT INTO #SetSettleItemList
    --            (
    --                RowID,
    --                wItemSetCodeIn,
    --                wCompNo,
    --                wPeriodCodeIn,
    --                wCurrCode,
    --                wFxRate,
    --                wChipCode,
    --                wSettleType,
    --                wType,
    --                wAgentCodeIn,
    --                wCompCodeIn,
    --                wAgentCodeIn01,
    --                wAgentCodeIn02,
    --                wAgentCodeIn03,
    --                wAgentCodeIn04,
    --                wAgentCodeIn05,
    --                wAgentCodeIn06,
    --                wAgentCodeIn07,
    --                wAgentCodeIn08,
    --                wAgentCodeIn09,
    --                wAgentCodeIn10,
    --                wIntroducerCodeIn01,
    --                wIntroducerCodeIn02,
    --                wRollTypeCode,
    --                wCompCommRate,
    --                wCommRate01,
    --                wCommRate02,
    --                wCommRate03,
    --                wCommRate04,
    --                wCommRate05,
    --                wCommRate06,
    --                wCommRate07,
    --                wCommRate08,
    --                wCommRate09,
    --                wCommRate10,
    --                wIntroCommRate01,
    --                wIntroCommRate02,
    --                wCompDrinkRate,
    --                wDrinkRate01,
    --                wDrinkRate02,
    --                wDrinkRate03,
    --                wDrinkRate04,
    --                wDrinkRate05,
    --                wDrinkRate06,
    --                wDrinkRate07,
    --                wDrinkRate08,
    --                wDrinkRate09,
    --                wDrinkRate10,
    --                wIntroDrinkRate01,
    --                wIntroDrinkRate02,
    --                wStatus,
    --                wUpdBy,
    --                wUpdDt,
    --                wDrinkToCashRate,
    --                wDrinkPeriod,
    --                wDrinkStatus,
    --                wUpdBy_Drink,
    --                wUpdDt_Drink,
    --                wEffectYearMth,
    --                wExpireYearMth,
    --                wDrinkToCashRate_Share,
    --                wLineGrp,
    --                wAgentLevel01,
    --                wAgentLevel02,
    --                wAgentLevel03,
    --                wAgentLevel04,
    --                wAgentLevel05,
    --                wAgentLevel06,
    --                wAgentLevel07,
    --                wAgentLevel08,
    --                wAgentLevel09,
    --                wAgentLevel10,
    --                wSettleCurrCode,
    --                wPlayType,
    --                wCageCodeIn,
    --                wRewardsCodeIn01,
    --                wRewardsCommRate01,
    --                wRewardsDrinkRate01
    --            )
    --            SELECT @vRowID,
    --                   '',
    --                   @wCompNo,
    --                   @wPeriodCodeIn,
    --                   @pCurrCode,
    --                   @pFxRate,
    --                   @pChipCode,
    --                   'M',
    --                   'OD',
    --                   '',
    --                   @vCompCodeIn,
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   '',
    --                   @wRollTypeCode,
    --                   @wCompCommRate,
    --                   @wCommRate01,
    --                   @wCommRate02,
    --                   @wCommRate03,
    --                   @wCommRate04,
    --                   @wCommRate05,
    --                   @wCommRate06,
    --                   @wCommRate07,
    --                   @wCommRate08,
    --                   @wCommRate09,
    --                   @wCommRate10,
    --                   @wIntroCommRate01,
    --                   @wIntroCommRate02,
    --                   @wCompDrinkRate,
    --                   @wDrinkRate01,
    --                   @wDrinkRate02,
    --                   @wDrinkRate03,
    --                   @wDrinkRate04,
    --                   @wDrinkRate05,
    --                   @wDrinkRate06,
    --                   @wDrinkRate07,
    --                   @wDrinkRate08,
    --                   @wDrinkRate09,
    --                   @wDrinkRate10,
    --                   @wIntroDrinkRate01,
    --                   @wIntroDrinkRate02,
    --                   @wRecStatus,
    --                   1000000000,
    --                   @pUpdDt,
    --                   0,
    --                   0,
    --                   'O',
    --                   1000000000,
    --                   @pUpdDt,
    --                   @pYearMth,
    --                   '',
    --                   0,
    --                   @sShareGrp,
    --                   @vAgentLevel01,
    --                   @vAgentLevel02,
    --                   @vAgentLevel03,
    --                   @vAgentLevel04,
    --                   @vAgentLevel05,
    --                   @vAgentLevel06,
    --                   @vAgentLevel07,
    --                   @vAgentLevel08,
    --                   @vAgentLevel09,
    --                   @vAgentLevel10,
    --                   NULL,
    --                   @pPlayType,
    --                   @wCageCodeIn,
    --                   '',
    --                   @wRewardsCommRate01,
    --                   @wRewardsDrinkRate01;
    --        END;

    --        SET @sODSLoopStart = @sODSLoopStart + 1;
    --    END;
    --END;

    -- Start insert table
    IF
    (
        SELECT COUNT(ssil.RowID) FROM #SetSettleItemList AS ssil
    ) > 0
    BEGIN
        BEGIN TRAN tranSettleItemSet;
        DECLARE @sRecCount INT,
                @sRID      BIGINT,
                @sStartRID BIGINT;
        SELECT @sRecCount = COUNT(*) + 1
        FROM #SetSettleItemList AS s;

        EXEC spa.GetRowID_Mut @pCompNo,
                              'PokerSettleItemSet',
                              @sRecCount,
                              @pReturnRID = @sRID OUTPUT;
        SET @sStartRID = @sRID - (@sRecCount - 1);

        INSERT INTO dbo.PokerSettleItemSet
        (
            RowID,
            ItemSetCodeIn,
            CompNo,
            PeriodCodeIn,
            SettleType,
            Type,
            AgentCodeIn,
            CompCodeIn,
            AgentCodeIn01,
            AgentCodeIn02,
            AgentCodeIn03,
            AgentCodeIn04,
            AgentCodeIn05,
            AgentCodeIn06,
            AgentCodeIn07,
            AgentCodeIn08,
            AgentCodeIn09,
            AgentCodeIn10,
            IntroducerCodeIn01,
            IntroducerCodeIn02,
            IntroducerCodeIn03,
            IntroducerCodeIn04,
            IntroducerCodeIn05,
            RollTypeCode,
            CompCommRate,
            CommRate01,
            CommRate02,
            CommRate03,
            CommRate04,
            CommRate05,
            CommRate06,
            CommRate07,
            CommRate08,
            CommRate09,
            CommRate10,
            IntroCommRate01,
            IntroCommRate02,
            IntroCommRate03,
            IntroCommRate04,
            IntroCommRate05,
            Status,
            UpdBy,
            UpdDt,
            EffectYearMth,
            ExpireYearMth,
            LineGrp,
            AgentLevel01,
            AgentLevel02,
            AgentLevel03,
            AgentLevel04,
            AgentLevel05,
            AgentLevel06,
            AgentLevel07,
            AgentLevel08,
            AgentLevel09,
            AgentLevel10,
            CurrCode,
            FxRate,
            SettleCurrCode,
            Remark,
            CageCodeIn
        )
        SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY ssil.RowID)) AS RowID,
               ssil.ItemSetCodeIn,
               ssil.CompNo,
               ssil.PeriodCodeIn,
               ssil.SettleType,
               ssil.Type,
               ssil.AgentCodeIn,
               ssil.CompCodeIn,
               ssil.AgentCodeIn01,
               ssil.AgentCodeIn02,
               ssil.AgentCodeIn03,
               ssil.AgentCodeIn04,
               ssil.AgentCodeIn05,
               ssil.AgentCodeIn06,
               ssil.AgentCodeIn07,
               ssil.AgentCodeIn08,
               ssil.AgentCodeIn09,
               ssil.AgentCodeIn10,
               ssil.IntroducerCodeIn01,
               ssil.IntroducerCodeIn02,
               ssil.IntroducerCodeIn03,
               ssil.IntroducerCodeIn04,
               ssil.IntroducerCodeIn05,
               ssil.RollTypeCode,
               ssil.CompCommRate,
               ssil.CommRate01,
               ssil.CommRate02,
               ssil.CommRate03,
               ssil.CommRate04,
               ssil.CommRate05,
               ssil.CommRate06,
               ssil.CommRate07,
               ssil.CommRate08,
               ssil.CommRate09,
               ssil.CommRate10,
               ssil.IntroCommRate01,
               ssil.IntroCommRate02,
               ssil.IntroCommRate03,
               ssil.IntroCommRate04,
               ssil.IntroCommRate05,
               ssil.Status,
               ssil.UpdBy,
               ssil.UpdDt,
               ssil.EffectYearMth,
               ssil.ExpireYearMth,
               ssil.LineGrp,
               ssil.AgentLevel01,
               ssil.AgentLevel02,
               ssil.AgentLevel03,
               ssil.AgentLevel04,
               ssil.AgentLevel05,
               ssil.AgentLevel06,
               ssil.AgentLevel07,
               ssil.AgentLevel08,
               ssil.AgentLevel09,
               ssil.AgentLevel10,
               ssil.CurrCode,
               ssil.FxRate,
               ssil.CurrCode, --ssil.SettleCurrCode,
               ssil.Remark,
               ssil.CageCodeIn
        FROM #SetSettleItemList AS ssil;
        COMMIT TRAN tranSettleItemSet;
    END;

    IF OBJECT_ID('tempdb..#sCompRollTypeList') IS NOT NULL
        DROP TABLE #sCompRollTypeList;

    IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
        DROP TABLE #sCompList;

    IF OBJECT_ID('tempdb..#SetSettleItemList') IS NOT NULL
        DROP TABLE #SetSettleItemList;

    IF OBJECT_ID('tempdb..#AgentSettleItemList') IS NOT NULL
        DROP TABLE #AgentSettleItemList;

    IF OBJECT_ID('tempdb..#sRollTypeCode') IS NOT NULL
        DROP TABLE #sRollTypeCode;
END;




GO
