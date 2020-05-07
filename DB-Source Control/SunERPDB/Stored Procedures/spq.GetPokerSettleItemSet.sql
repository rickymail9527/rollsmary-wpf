SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerSettleItemSet]
(
    /**************************************************************************************************************
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'LIVE', 'I', '', '2100029568', 0, '', '' ,'' , '', null, null, -1, -1, 'N', ''
	exec spq.GetSettleItemSet 10, '10_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 15, '15_201405_00', 'C', 'I', '', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 31, '31_201405_00', 'C', 'I', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	exec spq.GetSettleItemSet 30, '', '10_201410_00', 'C', 'LIVE', 'D', 'O', '', 0, '', '' ,'' , '', null, null, -1, -1, 'Y', ''
	Caution: This process run  (Table mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet)
	pType (I- Individual, D- Defaul)
	pStatus (O-Oustanding, C-Confirmed)
	@pAgentSrcMode (0-All, 1-Individual, 2-Introducer Only)
	***************************************************************************************************************/
    @pCompNo       INT,
    @pCageCodeIn   VARCHAR(14),
    @pYearMth      VARCHAR(14),
    @pRollTypeCode VARCHAR(5),
                               --@pPlayTypeCode VARCHAR(10) = NULL,
                               --@pChipCode     VARCHAR(10) = NULL,
    @pCurrCode     VARCHAR(3) = NULL,
    @pType         VARCHAR(5), -- D -default, I -Individual 
    @pStatus       VARCHAR(10),
    @pAgentCodeIn  VARCHAR(14) = '',
    @pAgentSrcMode VARCHAR(2) = '',
    @pAgentCName   NVARCHAR(30) = '',
    @pAgentEName   NVARCHAR(40) = '',
    @pTel          NVARCHAR(30) = '',
    @pLang         VARCHAR(5) = '',
    @pOpenFrDate   DATETIME = NULL,
    @pOpenToDate   DATETIME = NULL,
    @pCommRate     NUMERIC(18, 4) = -1,
                               --@pDrinkRate    NUMERIC(18, 4) = -1,
    @pRollingOnly  VARCHAR(1),
    @pLineGrp      NVARCHAR(10)
)
AS
BEGIN

    SET NOCOUNT ON;
    CREATE TABLE #sAgentLstTemp
    (
        wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );
    CREATE TABLE #sAgentLstAllTemp
    (
        wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );
    CREATE TABLE #sAgentLstSrcTemp
    (
        wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );

    --for edmx---------------------------------------------------
    /*
    DECLARE @sSettleItemSetDtl TABLE
    (
        RowID              BIGINT         NOT NULL,
        CompNo             INT            NOT NULL,
        CageCodeIn         VARCHAR(14)    NOT NULL,
        PeriodCodeIn       VARCHAR(14)    NOT NULL,
        RollTypeCode       VARCHAR(10)    NOT NULL,
        Type               VARCHAR(5)     NULL,
        AgentCodeIn        VARCHAR(14)    NULL,
        CompCodeIn         VARCHAR(14)    NULL,
        AgentCodeIn01      VARCHAR(14)    NULL,
        AgentCodeIn02      VARCHAR(14)    NULL,
        AgentCodeIn03      VARCHAR(14)    NULL,
        AgentCodeIn04      VARCHAR(14)    NULL,
        AgentCodeIn05      VARCHAR(14)    NULL,
        AgentCodeIn06      VARCHAR(14)    NULL,
        AgentCodeIn07      VARCHAR(14)    NULL,
        AgentCodeIn08      VARCHAR(14)    NULL,
        AgentCodeIn09      VARCHAR(14)    NULL,
        AgentCodeIn10      VARCHAR(14)    NULL,
        IntroducerCodeIn01 VARCHAR(14)    NULL,
        IntroducerCodeIn02 VARCHAR(14)    NULL,
        IntroducerCodeIn03 VARCHAR(14)    NULL,
        IntroducerCodeIn04 VARCHAR(14)    NULL,
        IntroducerCodeIn05 VARCHAR(14)    NULL,
        CompCommRate       NUMERIC(18, 4) NULL,
        CommRate           NUMERIC(18, 4) NULL,
        CommRate01         NUMERIC(18, 4) NULL,
        CommRate02         NUMERIC(18, 4) NULL,
        CommRate03         NUMERIC(18, 4) NULL,
        CommRate04         NUMERIC(18, 4) NULL,
        CommRate05         NUMERIC(18, 4) NULL,
        CommRate06         NUMERIC(18, 4) NULL,
        CommRate07         NUMERIC(18, 4) NULL,
        CommRate08         NUMERIC(18, 4) NULL,
        CommRate09         NUMERIC(18, 4) NULL,
        CommRate10         NUMERIC(18, 4) NULL,
        IntroCommRate01    NUMERIC(18, 4) NULL,
        IntroCommRate02    NUMERIC(18, 4) NULL,
		IntroCommRate03    NUMERIC(18, 4) NULL,
		IntroCommRate04    NUMERIC(18, 4) NULL,
		IntroCommRate05    NUMERIC(18, 4) NULL,
        Status             VARCHAR(10)    NULL,
        Confirm            INT            NULL,
        CommRateTot        NUMERIC(18, 4) NULL,
        AgentCode          NVARCHAR(20)   NULL,
        AgentCName         NVARCHAR(50)   NULL,
        AgentCode00        NVARCHAR(20)   NULL,
        AgentCode01        NVARCHAR(20)   NULL,
        AgentCode02        NVARCHAR(20)   NULL,
        AgentCode03        NVARCHAR(20)   NULL,
        AgentCode04        NVARCHAR(20)   NULL,
        AgentCode05        NVARCHAR(20)   NULL,
        AgentCode06        NVARCHAR(20)   NULL,
        AgentCode07        NVARCHAR(20)   NULL,
        AgentCode08        NVARCHAR(20)   NULL,
        AgentCode09        NVARCHAR(20)   NULL,
        AgentCode10        NVARCHAR(20)   NULL,
        IntroAgentCode01   NVARCHAR(20)   NULL,
        IntroAgentCode02   NVARCHAR(20)   NULL,
		IntroAgentCode03   NVARCHAR(20)   NULL,
		IntroAgentCode04   NVARCHAR(20)   NULL,
		IntroAgentCode05   NVARCHAR(20)   NULL,
        AgentLevel01       INT            NULL,
        AgentLevel02       INT            NULL,
        AgentLevel03       INT            NULL,
        AgentLevel04       INT            NULL,
        AgentLevel05       INT            NULL,
        AgentLevel06       INT            NULL,
        AgentLevel07       INT            NULL,
        AgentLevel08       INT            NULL,
        AgentLevel09       INT            NULL,
        AgentLevel10       INT            NULL,
        LineGrp            NVARCHAR(10)   NULL,
        AgentCode_Display  NVARCHAR(40)   NULL,
        CurrCode           VARCHAR(3)     NULL,
        FxRate             NUMERIC(18, 4) NULL, --- this is FxRate to HKD
        SettleCurrCode     VARCHAR(3)     NULL,
        UpdCName           NVARCHAR(30)   NULL,
        Remark             NVARCHAR(100)  NULL,
        ItemSetCodeIn      VARCHAR(14)    NOT NULL,
        SettleType         VARCHAR(10)    NOT NULL,
        UpdBy              BIGINT         NOT NULL,
        UpdDt              DATETIME2(7)   NOT NULL,
        Cnt                INT
    );
    SELECT *
    FROM @sSettleItemSetDtl;
    RETURN;
    --*/

    CREATE TABLE #sSettleItemSetDtlTemp
    (
        RowID              BIGINT         NOT NULL,
        CompNo             INT            NOT NULL,
        CageCodeIn         VARCHAR(14)    NOT NULL,
        RollTypeCode       VARCHAR(10)    NOT NULL,
        Type               VARCHAR(5)     NULL,
        AgentCodeIn        VARCHAR(14)    NULL,
        CompCodeIn         VARCHAR(14)    NULL,
        AgentCodeIn01      VARCHAR(14)    NULL,
        AgentCodeIn02      VARCHAR(14)    NULL,
        AgentCodeIn03      VARCHAR(14)    NULL,
        AgentCodeIn04      VARCHAR(14)    NULL,
        AgentCodeIn05      VARCHAR(14)    NULL,
        AgentCodeIn06      VARCHAR(14)    NULL,
        AgentCodeIn07      VARCHAR(14)    NULL,
        AgentCodeIn08      VARCHAR(14)    NULL,
        AgentCodeIn09      VARCHAR(14)    NULL,
        AgentCodeIn10      VARCHAR(14)    NULL,
        IntroducerCodeIn01 VARCHAR(14)    NULL,
        IntroducerCodeIn02 VARCHAR(14)    NULL,
        IntroducerCodeIn03 VARCHAR(14)    NULL,
        IntroducerCodeIn04 VARCHAR(14)    NULL,
        IntroducerCodeIn05 VARCHAR(14)    NULL,
        AgentCode          NVARCHAR(20)   NULL,
        AgentCode01        NVARCHAR(20)   NULL,
        AgentCode02        NVARCHAR(20)   NULL,
        AgentCode03        NVARCHAR(20)   NULL,
        AgentCode04        NVARCHAR(20)   NULL,
        AgentCode05        NVARCHAR(20)   NULL,
        AgentCode06        NVARCHAR(20)   NULL,
        AgentCode07        NVARCHAR(20)   NULL,
        AgentCode08        NVARCHAR(20)   NULL,
        AgentCode09        NVARCHAR(20)   NULL,
        AgentCode10        NVARCHAR(20)   NULL,
        IntroducerCode01   NVARCHAR(20)   NULL,
        IntroducerCode02   NVARCHAR(20)   NULL,
        IntroducerCode03   NVARCHAR(20)   NULL,
        IntroducerCode04   NVARCHAR(20)   NULL,
        IntroducerCode05   NVARCHAR(20)   NULL,
        AgentCode_Display  NVARCHAR(40)   NULL,
        CurrCode           VARCHAR(3)     NULL,
        FxRate             NUMERIC(18, 4) NULL,
        SettleCurrCode     VARCHAR(3)     NULL
    );
    CREATE TABLE #sSettleItemSetDtl
    (
        RowID              BIGINT         NOT NULL,
        CompNo             INT            NOT NULL,
        CageCodeIn         VARCHAR(14)    NOT NULL,
        PeriodCodeIn       VARCHAR(14)    NOT NULL,
        RollTypeCode       VARCHAR(10)    NOT NULL,
        Type               VARCHAR(5)     NULL,
        AgentCodeIn        VARCHAR(14)    NULL,
        CompCodeIn         VARCHAR(14)    NULL,
        AgentCodeIn01      VARCHAR(14)    NULL,
        AgentCodeIn02      VARCHAR(14)    NULL,
        AgentCodeIn03      VARCHAR(14)    NULL,
        AgentCodeIn04      VARCHAR(14)    NULL,
        AgentCodeIn05      VARCHAR(14)    NULL,
        AgentCodeIn06      VARCHAR(14)    NULL,
        AgentCodeIn07      VARCHAR(14)    NULL,
        AgentCodeIn08      VARCHAR(14)    NULL,
        AgentCodeIn09      VARCHAR(14)    NULL,
        AgentCodeIn10      VARCHAR(14)    NULL,
        IntroducerCodeIn01 VARCHAR(14)    NULL,
        IntroducerCodeIn02 VARCHAR(14)    NULL,
        IntroducerCodeIn03 VARCHAR(14)    NULL,
        IntroducerCodeIn04 VARCHAR(14)    NULL,
        IntroducerCodeIn05 VARCHAR(14)    NULL,
        CompCommRate       NUMERIC(18, 4) NULL,
        CommRate           NUMERIC(18, 4) NULL,
        CommRate01         NUMERIC(18, 4) NULL,
        CommRate02         NUMERIC(18, 4) NULL,
        CommRate03         NUMERIC(18, 4) NULL,
        CommRate04         NUMERIC(18, 4) NULL,
        CommRate05         NUMERIC(18, 4) NULL,
        CommRate06         NUMERIC(18, 4) NULL,
        CommRate07         NUMERIC(18, 4) NULL,
        CommRate08         NUMERIC(18, 4) NULL,
        CommRate09         NUMERIC(18, 4) NULL,
        CommRate10         NUMERIC(18, 4) NULL,
        IntroCommRate01    NUMERIC(18, 4) NULL,
        IntroCommRate02    NUMERIC(18, 4) NULL,
        IntroCommRate03    NUMERIC(18, 4) NULL,
        IntroCommRate04    NUMERIC(18, 4) NULL,
        IntroCommRate05    NUMERIC(18, 4) NULL,
        Status             VARCHAR(10)    NULL,
        Confirm            INT            NULL,
        CommRateTot        NUMERIC(18, 4) NULL,
        AgentCode          NVARCHAR(20)   NULL,
        AgentCName         NVARCHAR(50)   NULL,
        AgentCode00        NVARCHAR(20)   NULL,
        AgentCode01        NVARCHAR(20)   NULL,
        AgentCode02        NVARCHAR(20)   NULL,
        AgentCode03        NVARCHAR(20)   NULL,
        AgentCode04        NVARCHAR(20)   NULL,
        AgentCode05        NVARCHAR(20)   NULL,
        AgentCode06        NVARCHAR(20)   NULL,
        AgentCode07        NVARCHAR(20)   NULL,
        AgentCode08        NVARCHAR(20)   NULL,
        AgentCode09        NVARCHAR(20)   NULL,
        AgentCode10        NVARCHAR(20)   NULL,
        IntroAgentCode01   NVARCHAR(20)   NULL,
        IntroAgentCode02   NVARCHAR(20)   NULL,
        IntroAgentCode03   NVARCHAR(20)   NULL,
        IntroAgentCode04   NVARCHAR(20)   NULL,
        IntroAgentCode05   NVARCHAR(20)   NULL,
        AgentLevel01       INT            NULL,
        AgentLevel02       INT            NULL,
        AgentLevel03       INT            NULL,
        AgentLevel04       INT            NULL,
        AgentLevel05       INT            NULL,
        AgentLevel06       INT            NULL,
        AgentLevel07       INT            NULL,
        AgentLevel08       INT            NULL,
        AgentLevel09       INT            NULL,
        AgentLevel10       INT            NULL,
        LineGrp            NVARCHAR(10)   NULL,
        AgentCode_Display  NVARCHAR(40)   NULL,
        CurrCode           VARCHAR(3)     NULL,
        FxRate             NUMERIC(18, 4) NULL, --- this is FxRate to HKD
        SettleCurrCode     VARCHAR(3)     NULL,
        UpdCName           NVARCHAR(30)   NULL,
        Remark             NVARCHAR(100)  NULL,
        ItemSetCodeIn      VARCHAR(14)    NOT NULL,
        SettleType         VARCHAR(10)    NOT NULL,
        UpdBy              BIGINT         NOT NULL,
        UpdDt              DATETIME2(7)   NOT NULL
    );
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp NVARCHAR(10)
    );

    --------------------------------------------------------------------------------------
    DECLARE @sSrcAgentCName NVARCHAR(50),
            @sSrcAgentEName NVARCHAR(50),
            @sYearMth       VARCHAR(6);
    DECLARE @sOpenDateFrStr VARCHAR(8),
            @sOpenDateToStr VARCHAR(8),
            @sYear          VARCHAR(4),
            @sMonth         VARCHAR(2);
    DECLARE @sLocationGrp       VARCHAR(15),
            @sIsOverseaLocation NVARCHAR(1);
    ---
    SET @sSrcAgentCName = (CASE WHEN @pAgentCName != '' THEN '%' + @pAgentCName + '%' ELSE '' END);
    SET @sSrcAgentEName = (CASE WHEN @pAgentEName != '' THEN '%' + @pAgentEName + '%' ELSE '' END);
    SET @sOpenDateFrStr = CONVERT(NVARCHAR(8), @pOpenFrDate, 112);
    SET @sOpenDateToStr = CONVERT(NVARCHAR(8), @pOpenToDate, 112);
    SET @sYearMth = @pYearMth;
    SET @sYear = LEFT(@sYearMth, 4);
    SET @sMonth = SUBSTRING(@sYearMth, 5, 2);
    SET @pRollingOnly = (CASE WHEN @pType = 'D' THEN 'N' ELSE @pRollingOnly END);
    SET @sLocationGrp =
    (
        SELECT wLocationGrp FROM RollsMary.dbo.mCompany WHERE wCompNo = @pCompNo
    );
    SET @sIsOverseaLocation = RollsMary.dbo.fnIsOverseaLocation(NULL, @sLocationGrp);
    --------------------------------------------------------------------------------------
    DECLARE @sInclude SMALLINT;
    ---
    IF (@pLineGrp = '')
    BEGIN
        SET @sInclude = 0;
        INSERT INTO @sLineGrpLst
        SELECT wLineGrp
        FROM RollsMary.dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
        WHERE wLineGrp != '';
    END;
    ELSE
    BEGIN
        SET @sInclude = 1;
        INSERT INTO @sLineGrpLst
        SELECT @pLineGrp;
    END;
    --select * from @sLineGrpLst
    --------------------------------------------------------------------------------------
    -- Get Rolling Agent Only

    --DECLARE @sUseArch VARCHAR(1)
    --SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))


    DECLARE @sTable                VARCHAR(50),
            @sDateTime             VARCHAR(20),
            @sUseArchExpTran       VARCHAR(1),
            @sUseArchSettleItemSet VARCHAR(1),
            @sUseArchRollTran      VARCHAR(1);

    SET @sTable = 'eExpTran';
    SET @sDateTime = CONCAT(@pYearMth, '01');
    EXEC RollsMary.spq.GetUseArch @pTable = @sTable,                   -- varchar(50)
                                  @pDateTime = @sDateTime,             -- varchar(20)
                                  @pUseArch = @sUseArchExpTran OUTPUT; --varchar(1)

    SET @sTable = 'PokerSettleItemSet';
    SET @sDateTime = CONCAT(@pYearMth, '01');
    EXEC RollsMary.spq.GetUseArch @pTable = @sTable,                         -- varchar(50)
                                  @pDateTime = @sDateTime,                   -- varchar(20)
                                  @pUseArch = @sUseArchSettleItemSet OUTPUT; --varchar(1)

    SET @sTable = 'eRollTran';
    SET @sDateTime = CONCAT(@pYearMth, '01');
    EXEC RollsMary.spq.GetUseArch @pTable = @sTable,                    -- varchar(50)
                                  @pDateTime = @sDateTime,              -- varchar(20)
                                  @pUseArch = @sUseArchRollTran OUTPUT; --varchar(1)

    IF (@pType = 'I' AND @pRollingOnly = 'Y')
    BEGIN
        -- Get Rolling Agent
        --;WITH cteAllRollTran AS
        -- (
        --     SELECT RowID,
        --            wAgentCodeIn,
        --            wTranNo,
        --            wPlayType,
        --            wShowType,
        --            wChipCode,
        --            wCurrCode
        --     FROM arch.vwRollTran WITH (NOLOCK)
        --     WHERE @sUseArchRollTran = 'Y'
        --     UNION ALL
        --     SELECT RowID,
        --            wAgentCodeIn,
        --            wTranNo,
        --            wPlayType,
        --            wShowType,
        --            wChipCode,
        --            wCurrCode
        --     FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
        -- ),
        --      cteAllRollTranDtl AS
        -- (
        --     SELECT RowID,
        --            wAgentCodeIn,
        --            wTranNo,
        --            wCompNo,
        --            wYear,
        --            wMonth
        --     FROM arch.vwRollTranDtl WITH (NOLOCK)
        --     WHERE @sUseArchRollTran = 'Y'
        --     UNION ALL
        --     SELECT RowID,
        --            wAgentCodeIn,
        --            wTranNo,
        --            wCompNo,
        --            wYear,
        --            wMonth
        --     FROM RollsMary.dbo.eRollTranDtl WITH (NOLOCK)
        -- ),
        --      cteAllRollTranDtlRatio AS
        -- (
        --     SELECT ertdr.wRollTypeCode,
        --            ertdr.wReferRID,
        --            ertdr.wRollRatio
        --     FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
        --     UNION ALL
        --     SELECT wRollTypeCode,
        --            wReferRID,
        --            wRollRatio
        --     FROM arch.vwRollTranDtlRatio AS vrtdr WITH (NOLOCK)
        --     WHERE @sUseArchRollTran = 'Y'
        -- ),
        --      cteAgentList AS
        -- (
        --     SELECT ma.wAgentCodeIn
        --     FROM RollsMary.dbo.mAgent AS ma WITH (NOLOCK)
        --     LEFT JOIN @sLineGrpLst    AS g
        --         ON g.wLineGrp IN ( ma.wLineGrp, ma.wViewGrp )
        --     WHERE (
        --               (
        --                   @sInclude = 0
        --                   AND g.wLineGrp IS NULL
        --               )
        --               OR
        --               (
        --                   @sInclude = 1
        --                   AND g.wLineGrp IS NOT NULL
        --               )
        --           )
        -- )
		WITH ctePokerAgent AS (
			SELECT pc.RowID,
				   pc.AgentCodeIn,
				   pc.CompNo,
				   pc.CurrCode,
				   msp.wYear + msp.wMonth AS YearMth,
				   ISNULL(SUM(chip.Amount), 0) AS TtlChip,
				   ISNULL(SUM(iou.Amount), 0)  AS TtlIOU,
				   ISNULL(SUM(cash.Amount), 0) AS TtlCash
			FROM dbo.PokerCentre                   AS pc WITH (NOLOCK)
			INNER JOIN RollsMary.dbo.mSettlePeriod AS msp WITH (NOLOCK)
				ON msp.wCompNo = pc.CompNo
				   AND pc.CageDate
				   BETWEEN msp.wStartDate AND msp.wEndDate
			LEFT JOIN dbo.PokerCentre              AS chip WITH (NOLOCK)
				ON chip.PokerCentreRID = pc.RowID
				   AND chip.RecType = 'ECHIP_B'
				   AND chip.TranType = 'CR'
			LEFT JOIN dbo.PokerCentre              AS iou WITH (NOLOCK)
				ON iou.PokerCentreRID = pc.RowID
				   AND iou.RecType = 'EIOU'
				   AND iou.TranType LIKE '%O%'
			LEFT JOIN dbo.PokerCentre              AS cash WITH (NOLOCK)
				ON cash.PokerCentreRID = pc.RowID
				   AND cash.RecType = 'CASH'
			WHERE pc.RecStatus = 'T'
				  AND pc.RecType = 'FUND_IN'
			GROUP BY pc.RowID,
					 pc.AgentCodeIn,
					 pc.CompNo,
					 pc.CurrCode,
					 msp.wYear + msp.wMonth
		),
		cteAgentList AS
         (
             SELECT ma.wAgentCodeIn
             FROM RollsMary.dbo.mAgent AS ma WITH (NOLOCK)
             LEFT JOIN @sLineGrpLst    AS g
                 ON g.wLineGrp IN ( ma.wLineGrp, ma.wViewGrp )
             WHERE (
                       (
                           @sInclude = 0
                           AND g.wLineGrp IS NULL
                       )
                       OR
                       (
                           @sInclude = 1
                           AND g.wLineGrp IS NOT NULL
                       )
                   )
         )
		INSERT INTO #sAgentLstTemp
		SELECT DISTINCT
			   pa.AgentCodeIn
		FROM ctePokerAgent                AS pa
		INNER JOIN cteAgentList           AS ma WITH (NOLOCK)
			ON ma.wAgentCodeIn = pa.AgentCodeIn
		INNER JOIN RollsMary.dbo.mCompany AS mc WITH (NOLOCK)
			ON mc.wCompNo = pa.CompNo
		WHERE pa.YearMth = @sYear + @sMonth
			  AND mc.wLocationGrp = @sLocationGrp
			  AND
			  (
				  (
					  pa.TtlCash + pa.TtlChip > 0
					  AND @pRollTypeCode = 'C'
				  )
				  OR
				  (
					  pa.TtlIOU > 0
					  AND @pRollTypeCode = 'I'
				  )
			  )
			  AND
			  (
				  ISNULL(@pCurrCode, '') = ''
				  OR pa.CurrCode = @pCurrCode
			  );

        -- If Oversea, Get Expense Agent (have expense and no agent) 
        --IF (@sIsOverseaLocation = 'Y')
        --BEGIN
        --    ;WITH cteAllExpTran AS
        --     (
        --         SELECT eet.wAgentCodeIn,
        --                eet.wCompNo,
        --                eet.wCageCodeIn,
        --                eet.wPeriodCodeIn,
        --                eet.wDeductType
        --         FROM RollsMary.dbo.eExpTran AS eet WITH (NOLOCK)
        --         UNION ALL
        --         SELECT vet.wAgentCodeIn,
        --                vet.wCompNo,
        --                vet.wCageCodeIn,
        --                vet.wPeriodCodeIn,
        --                vet.wDeductType
        --         FROM arch.vwExpTran AS vet WITH (NOLOCK)
        --         WHERE @sUseArchExpTran = 'Y'
        --     )
        --    INSERT INTO #sAgentLstTemp
        --    SELECT DISTINCT
        --           e.wAgentCodeIn
        --    FROM RollsMary.dbo.mSettlePeriod  AS s WITH (NOLOCK)
        --    INNER JOIN cteAllExpTran          AS e
        --        ON e.wCompNo = s.CompNo
        --           AND e.wCageCodeIn = s.CageCodeIn
        --           AND e.wPeriodCodeIn = s.PeriodCodeIn
        --    INNER JOIN RollsMary.dbo.mCompany AS c WITH (NOLOCK)
        --        ON c.wCompNo = e.wCompNo
        --           AND c.wLocationGrp = @sLocationGrp
        --    LEFT JOIN #sAgentLstTemp          AS at
        --        ON at.wAgentCodeIn = e.wAgentCodeIn
        --    LEFT JOIN RollsMary.dbo.mAgent    AS a WITH (NOLOCK)
        --        ON a.wAgentCodeIn = e.wAgentCodeIn
        --    LEFT JOIN @sLineGrpLst            AS g
        --        ON g.wLineGrp IN ( a.wLineGrp, a.wViewGrp )
        --    WHERE s.Year = @sYear
        --          AND s.Month = @sMonth
        --          AND ISNULL(e.wDeductType, '') != 'X'
        --          AND
        --          (
        --              (
        --                  @sInclude = 0
        --                  AND g.wLineGrp IS NULL
        --              )
        --              OR
        --              (
        --                  @sInclude = 1
        --                  AND g.wLineGrp IS NOT NULL
        --              )
        --          )
        --          AND at.wAgentCodeIn IS NULL;
        --END;
        --
        SET @pAgentSrcMode = 1;
    END;
    --Select 1, * From #sAgentLstTemp


    -----------------------------------------------------------------------------------------------------------------------
    -- Process Search Agent
    IF (
           @pAgentCodeIn != ''
           OR @pAgentCName != ''
           OR @pAgentEName != ''
           OR @pTel != ''
           OR @pLang != ''
           OR @pOpenFrDate IS NOT NULL
       )
    BEGIN
        -- Find Filter Agent
        INSERT INTO #sAgentLstSrcTemp
        SELECT m.wAgentCodeIn
        FROM RollsMary.dbo.mAgent AS m WITH (NOLOCK)
        LEFT JOIN @sLineGrpLst    AS g
            ON g.wLineGrp IN ( m.wLineGrp, m.wViewGrp )
        WHERE m.wType IN ( 'agent', 'SYS' )
              AND
              (
                  @pType = 'D'
                  OR
                  (
                      (
                          @sInclude = 0
                          AND g.wLineGrp IS NULL
                      )
                      OR
                      (
                          @sInclude = 1
                          AND g.wLineGrp IS NOT NULL
                      )
                  )
              )
              AND
              (
                  @pAgentCodeIn = ''
                  OR
                  (
                      @pAgentCodeIn != ''
                      AND m.wAgentCodeIn = @pAgentCodeIn
                  )
              )
              AND
              (
                  @pAgentCName = ''
                  OR
                  (
                      @pAgentCName != ''
                      AND m.wCName LIKE '%' + @pAgentCName + '%'
                  )
              )
              AND
              (
                  @pAgentEName = ''
                  OR
                  (
                      @pAgentEName != ''
                      AND m.wEName LIKE '%' + @pAgentEName + '%'
                  )
              )
              AND
              (
                  @pTel = ''
                  OR
                  (
                      @pTel != ''
                      AND m.wTel LIKE '%' + @pTel + '%'
                  )
              )
              AND
              (
                  @pLang = ''
                  OR
                  (
                      @pLang != ''
                      AND
                      (
                          m.wLang1 = @pLang
                          OR m.wLang2 = @pLang
                      )
                  )
              )
              AND
              (
                  @pOpenFrDate IS NULL
                  OR
                  (
                      @pOpenFrDate IS NOT NULL
                      AND CONVERT(NVARCHAR(8), m.wCreateDate, 112)
              BETWEEN @sOpenDateFrStr AND @sOpenDateToStr
                  )
              )
              AND (m.wStatus = 'A');
        --
        IF (@pRollingOnly = 'Y')
        BEGIN
            -- Search Agent Result with Rolling
            DELETE t
            FROM #sAgentLstTemp         AS t
            LEFT JOIN #sAgentLstSrcTemp AS st
                ON t.wAgentCodeIn = st.wAgentCodeIn
            WHERE st.wAgentCodeIn IS NULL;
            SET @pAgentSrcMode = 1;
        END;
        ELSE
        BEGIN
            -- Search Agent Result
            INSERT INTO #sAgentLstTemp
            SELECT wAgentCodeIn
            FROM #sAgentLstSrcTemp;
        END;
    END;
    ELSE
    BEGIN
        IF (@pRollingOnly = 'N')
        BEGIN
            SET @pAgentSrcMode = 99;
            IF (@pType = 'I')
            BEGIN;
                -- Get All SettleItemSet
                WITH cteAllSettleItemSet AS
                (
                    SELECT esis.RowID,
                           esis.CompNo,
                           esis.CageCodeIn,
                           esis.RollTypeCode,
                           esis.Type,
                           esis.AgentCodeIn,
                           esis.CompCodeIn,
                           esis.AgentCodeIn01,
                           esis.AgentCodeIn02,
                           esis.AgentCodeIn03,
                           esis.AgentCodeIn04,
                           esis.AgentCodeIn05,
                           esis.AgentCodeIn06,
                           esis.AgentCodeIn07,
                           esis.AgentCodeIn08,
                           esis.AgentCodeIn09,
                           esis.AgentCodeIn10,
                           esis.IntroducerCodeIn01,
                           esis.IntroducerCodeIn02,
                           esis.IntroducerCodeIn03,
                           esis.IntroducerCodeIn04,
                           esis.IntroducerCodeIn05,
                           esis.CurrCode,
                           esis.FxRate,
                           esis.SettleCurrCode,
                           esis.EffectYearMth,
                           esis.ExpireYearMth,
                           esis.LineGrp
                    FROM dbo.PokerSettleItemSet AS esis WITH (NOLOCK)
                --  UNION ALL
                --  SELECT RowID, wCompNo, wCageCodeIn, wChipCode, wRollTypeCode, wPlayType, wType, wAgentCodeIn , wCompCodeIn, 
                --wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
                --wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
                --wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
                --  FROM arch.vwSettleItemSet AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
                )
                INSERT INTO #sSettleItemSetDtlTemp
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    RollTypeCode,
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
                    AgentCode,
                    AgentCode01,
                    AgentCode02,
                    AgentCode03,
                    AgentCode04,
                    AgentCode05,
                    AgentCode06,
                    AgentCode07,
                    AgentCode08,
                    AgentCode09,
                    AgentCode10,
                    IntroducerCode01,
                    IntroducerCode02,
                    IntroducerCode03,
                    IntroducerCode04,
                    IntroducerCode05,
                    AgentCode_Display,
                    CurrCode,
                    FxRate,
                    SettleCurrCode
                )
                SELECT s.RowID,
                       s.CompNo,
                       s.CageCodeIn,
                       s.RollTypeCode,
                       s.Type,
                       s.AgentCodeIn,
                       s.CompCodeIn,
                       s.AgentCodeIn01,
                       s.AgentCodeIn02,
                       s.AgentCodeIn03,
                       s.AgentCodeIn04,
                       s.AgentCodeIn05,
                       s.AgentCodeIn06,
                       s.AgentCodeIn07,
                       s.AgentCodeIn08,
                       s.AgentCodeIn09,
                       s.AgentCodeIn10,
                       s.IntroducerCodeIn01,
                       s.IntroducerCodeIn02,
                       s.IntroducerCodeIn03,
                       s.IntroducerCodeIn04,
                       s.IntroducerCodeIn05,
                       '' AS wAgentCode,
                       '' AS wAgentCode01,
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '' AS wAgentCode10,
                       s.CurrCode,
                       s.FxRate,
                       s.SettleCurrCode
                FROM cteAllSettleItemSet          AS s
                INNER JOIN RollsMary.dbo.mCompany AS mc
                    ON mc.wCompNo = s.CompNo
                LEFT JOIN RollsMary.dbo.mAgent    AS m WITH (NOLOCK)
                    ON m.wAgentCodeIn = s.AgentCodeIn
                LEFT JOIN @sLineGrpLst            AS g
                    ON g.wLineGrp IN ( m.wLineGrp, m.wViewGrp )
                --LEFT JOIN #sBChipList             AS sbcl
                --    ON sbcl.wPlayType = ISNULL(s.PlayType, '')
                --       AND sbcl.wChipCode = s.ChipCode
                --       AND sbcl.wLocationGrp = mc.wLocationGrp
                WHERE s.CompNo = @pCompNo
                      AND s.CageCodeIn = @pCageCodeIn
                      AND s.EffectYearMth <= @sYearMth
                      AND
                      (
                          s.ExpireYearMth = ''
                          OR s.ExpireYearMth >= @sYearMth
                      )
                      AND
                      (
                          @pRollTypeCode = 'A'
                          OR s.RollTypeCode = @pRollTypeCode
                      )
                      --AND
                      --(
                      --    @pPlayTypeCode IS NULL
                      --    OR @pPlayTypeCode = ''
                      --    OR s.PlayType = @pPlayTypeCode
                      --)
                      --AND
                      --(
                      --    @pChipCode IS NULL
                      --    OR @pChipCode = ''
                      --    OR s.ChipCode = @pChipCode
                      --)
                      AND
                      (
                          @pCurrCode IS NULL
                          OR @pCurrCode = ''
                          OR s.CurrCode = @pCurrCode
                      )
                      AND
                      (
                          @pType = ''
                          OR
                          (
                              s.Type != 'D'
                              AND s.Type = @pType
                          )
                          OR
                          (
                              s.Type = 'D'
                              AND s.LineGrp = @pLineGrp
                          )
                      )
                      AND
                      (
                          s.Type = 'D'
                          OR
                          (
                              @sInclude = 0
                              AND g.wLineGrp IS NULL
                          )
                          OR
                          (
                              @sInclude = 1
                              AND g.wLineGrp IS NOT NULL
                          )
                      )
                      --AND (m.wStatus = 'A');
            --AND sbcl.wChipCode IS NULL;
            END;
            ELSE
            BEGIN;
                -- Get All SettleItemSet
                WITH cteAllSettleItemSet AS
                (
                    SELECT esis.RowID,
                           esis.CompNo,
                           esis.CageCodeIn,
                           esis.RollTypeCode,
                           esis.Type,
                           esis.AgentCodeIn,
                           esis.CompCodeIn,
                           esis.AgentCodeIn01,
                           esis.AgentCodeIn02,
                           esis.AgentCodeIn03,
                           esis.AgentCodeIn04,
                           esis.AgentCodeIn05,
                           esis.AgentCodeIn06,
                           esis.AgentCodeIn07,
                           esis.AgentCodeIn08,
                           esis.AgentCodeIn09,
                           esis.AgentCodeIn10,
                           esis.IntroducerCodeIn01,
                           esis.IntroducerCodeIn02,
                           esis.IntroducerCodeIn03,
                           esis.IntroducerCodeIn04,
                           esis.IntroducerCodeIn05,
                           esis.CurrCode,
                           esis.FxRate,
                           esis.SettleCurrCode,
                           esis.EffectYearMth,
                           esis.ExpireYearMth,
                           esis.LineGrp
                    FROM dbo.PokerSettleItemSet AS esis WITH (NOLOCK)
                --  UNION ALL
                --  SELECT RowID, wCompNo, wCageCodeIn, wChipCode, wRollTypeCode, wPlayType, wType, wAgentCodeIn , wCompCodeIn, 
                --wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
                --wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
                --wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
                --  FROM arch.vwSettleItemSet AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
                )
                INSERT INTO #sSettleItemSetDtlTemp
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    RollTypeCode,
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
                    AgentCode,
                    AgentCode01,
                    AgentCode02,
                    AgentCode03,
                    AgentCode04,
                    AgentCode05,
                    AgentCode06,
                    AgentCode07,
                    AgentCode08,
                    AgentCode09,
                    AgentCode10,
                    IntroducerCode01,
                    IntroducerCode02,
                    IntroducerCode03,
                    IntroducerCode04,
                    IntroducerCode05,
                    AgentCode_Display,
                    CurrCode,
                    FxRate,
                    SettleCurrCode
                )
                SELECT s.RowID,
                       s.CompNo,
                       s.CageCodeIn,
                       s.RollTypeCode,
                       s.Type,
                       s.AgentCodeIn,
                       s.CompCodeIn,
                       s.AgentCodeIn01,
                       s.AgentCodeIn02,
                       s.AgentCodeIn03,
                       s.AgentCodeIn04,
                       s.AgentCodeIn05,
                       s.AgentCodeIn06,
                       s.AgentCodeIn07,
                       s.AgentCodeIn08,
                       s.AgentCodeIn09,
                       s.AgentCodeIn10,
                       s.IntroducerCodeIn01,
                       s.IntroducerCodeIn02,
                       s.IntroducerCodeIn03,
                       s.IntroducerCodeIn04,
                       s.IntroducerCodeIn05,
                       '' AS wAgentCode,
                       '' AS wAgentCode01,
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
                       '',
					   '',
					   '',
					   '',
                       '' AS wAgentCode10,
                       s.CurrCode,
                       s.FxRate,
                       s.SettleCurrCode
                FROM cteAllSettleItemSet          AS s
                INNER JOIN RollsMary.dbo.mCompany AS mc
                    ON mc.wCompNo = s.CompNo
                --LEFT JOIN #sBChipList             AS sbcl
                --    ON sbcl.wPlayType = ISNULL(s.PlayType, '')
                --       AND sbcl.wChipCode = s.ChipCode
                --       AND sbcl.wLocationGrp = mc.wLocationGrp
                WHERE s.CompNo = @pCompNo
                      AND s.CageCodeIn = @pCageCodeIn
                      AND s.EffectYearMth <= @sYearMth
                      AND
                      (
                          s.ExpireYearMth = ''
                          OR s.ExpireYearMth >= @sYearMth
                      )
                      AND
                      (
                          @pRollTypeCode = 'A'
                          OR s.RollTypeCode = @pRollTypeCode
                      )
                      --AND
                      --(
                      --    @pPlayTypeCode IS NULL
                      --    OR @pPlayTypeCode = ''
                      --    OR s.PlayType = @pPlayTypeCode
                      --)
                      --AND
                      --(
                      --    @pChipCode IS NULL
                      --    OR @pChipCode = ''
                      --    OR s.ChipCode = @pChipCode
                      --)
                      AND
                      (
                          @pCurrCode IS NULL
                          OR @pCurrCode = ''
                          OR s.CurrCode = @pCurrCode
                      )
                      AND
                      (
                          @pType = ''
                          OR
                          (
                              s.Type != 'D'
                              AND s.Type = @pType
                          )
                          OR
                          (
                              s.Type = 'D'
                              AND s.LineGrp = @pLineGrp
                          )
                      );
            --AND sbcl.wChipCode IS NULL;
            END;
        END;
    END;
    --Select 2, @pAgentSrcMode, * From #sAgentLstTemp
    ----------------------------------------------------------------------------------------------------------
    IF (@pAgentSrcMode = 0)
    BEGIN
        -- Find Below Line
        INSERT INTO #sAgentLstAllTemp
        SELECT DISTINCT
               t.AgentCodeIn
        FROM
        (
            SELECT sd.AgentCodeIn
            FROM #sAgentLstTemp                    AS t
            INNER JOIN dbo.PokerSettleItemSetLevel AS sd
                ON t.wAgentCodeIn = sd.LvlAgentCodeIn
            WHERE sd.Type = 'AGENT'
                  AND sd.EffectYearMth <= @sYearMth
                  AND
                  (
                      sd.ExpireYearMth = ''
                      OR sd.ExpireYearMth >= @sYearMth
                  )
        ) AS t;
    END;
    ELSE IF (@pAgentSrcMode = 1)
    BEGIN
        --Find Filter Agent Only
        INSERT INTO #sAgentLstAllTemp
        SELECT DISTINCT
               wAgentCodeIn
        FROM #sAgentLstTemp;
    END;
    ELSE IF (@pAgentSrcMode = 2)
    BEGIN;
        -- Find Introducer1 Only
        WITH cteAllSettleItemSet AS
        (
            SELECT esis.AgentCodeIn,
                   esis.IntroducerCodeIn01,
                   esis.CompNo,
                   esis.CageCodeIn,
                   esis.EffectYearMth,
                   esis.ExpireYearMth,
                   esis.RollTypeCode,
                   esis.CurrCode
            FROM dbo.PokerSettleItemSet AS esis WITH (NOLOCK)
        --UNION ALL
        --SELECT wAgentCodeIn, wIntroducerCodeIn01, wCompNo, wCageCodeIn, wEffectYearMth, wExpireYearMth,
        --wRollTypeCode, wPlayType, wChipCode, wCurrCode FROM arch.vwSettleItemSet AS vsis WITH (NOLOCK) WHERE @sUseArchSettleItemSet = 'Y'
        )
        INSERT INTO #sAgentLstAllTemp
        SELECT s.AgentCodeIn
        FROM #sAgentLstTemp            AS t
        INNER JOIN cteAllSettleItemSet AS s
            ON t.wAgentCodeIn = s.IntroducerCodeIn01
        WHERE s.CompNo = @pCompNo
              AND s.CageCodeIn = @pCageCodeIn
              AND s.EffectYearMth <= @sYearMth
              AND
              (
                  s.ExpireYearMth = ''
                  OR s.ExpireYearMth >= @sYearMth
              )
              AND
              (
                  @pRollTypeCode = 'A'
                  OR s.RollTypeCode = @pRollTypeCode
              )
              --AND
              --(
              --    @pPlayTypeCode IS NULL
              --    OR @pPlayTypeCode = ''
              --    OR s.PlayType = @pPlayTypeCode
              --)
              --AND
              --(
              --    @pChipCode IS NULL
              --    OR @pChipCode = ''
              --    OR s.ChipCode = @pChipCode
              --)
              AND
              (
                  @pCurrCode IS NULL
                  OR @pCurrCode = ''
                  OR s.CurrCode = @pCurrCode
              );
    END;
    --Select @pAgentSrcMode
    --Select 3, * from #sAgentLstAllTemp
    ----------------------------------------------------------------------------------------------------------	
    ---- Get SetteItemSet Setting & Agent Info
    IF (@pAgentSrcMode != 99)
    BEGIN;
        ---- eSettletItemSet
        WITH cteAllSettleItemSet AS
        (
            SELECT esis.RowID,
                   esis.CompNo,
                   esis.CageCodeIn,
                   esis.RollTypeCode,
                   esis.Type,
                   esis.AgentCodeIn,
                   esis.CompCodeIn,
                   esis.AgentCodeIn01,
                   esis.AgentCodeIn02,
                   esis.AgentCodeIn03,
                   esis.AgentCodeIn04,
                   esis.AgentCodeIn05,
                   esis.AgentCodeIn06,
                   esis.AgentCodeIn07,
                   esis.AgentCodeIn08,
                   esis.AgentCodeIn09,
                   esis.AgentCodeIn10,
                   esis.IntroducerCodeIn01,
                   esis.IntroducerCodeIn02,
                   esis.IntroducerCodeIn03,
                   esis.IntroducerCodeIn04,
                   esis.IntroducerCodeIn05,
                   esis.CurrCode,
                   esis.FxRate,
                   esis.SettleCurrCode,
                   esis.EffectYearMth,
                   esis.ExpireYearMth,
                   esis.LineGrp
            FROM dbo.PokerSettleItemSet AS esis
        --UNION ALL
        --SELECT RowID, wCompNo, wCageCodeIn, wChipCode, wRollTypeCode, wPlayType, wType, wAgentCodeIn , wCompCodeIn, 
        --wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
        --wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, 
        --wCurrCode,wFxRate, wSettleCurrCode, wEffectYearMth, wExpireYearMth, wLineGrp, wRewardsCodeIn01
        --FROM arch.vwSettleItemSet AS vsis WHERE @sUseArchSettleItemSet = 'Y'
        )
        INSERT INTO #sSettleItemSetDtlTemp
        (
            RowID,
            CompNo,
            CageCodeIn,
            RollTypeCode,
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
            AgentCode,
            AgentCode01,
            AgentCode02,
            AgentCode03,
            AgentCode04,
            AgentCode05,
            AgentCode06,
            AgentCode07,
            AgentCode08,
            AgentCode09,
            AgentCode10,
            IntroducerCode01,
            IntroducerCode02,
            IntroducerCode03,
            IntroducerCode04,
            IntroducerCode05,
            AgentCode_Display,
            CurrCode,
            FxRate,
            SettleCurrCode
        )
        SELECT s.RowID,
               s.CompNo,
               s.CageCodeIn,
               s.RollTypeCode,
               s.Type,
               s.AgentCodeIn,
               s.CompCodeIn,
               s.AgentCodeIn01,
               s.AgentCodeIn02,
               s.AgentCodeIn03,
               s.AgentCodeIn04,
               s.AgentCodeIn05,
               s.AgentCodeIn06,
               s.AgentCodeIn07,
               s.AgentCodeIn08,
               s.AgentCodeIn09,
               s.AgentCodeIn10,
               s.IntroducerCodeIn01,
               s.IntroducerCodeIn02,
               s.IntroducerCodeIn03,
               s.IntroducerCodeIn04,
               s.IntroducerCodeIn05,
               '' AS wAgentCode,
               '' AS wAgentCode01,
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '',
               '' AS wAgentCode10,
               s.CurrCode,
               s.FxRate,
               s.SettleCurrCode
        FROM #sAgentLstAllTemp            AS t
        INNER JOIN cteAllSettleItemSet    AS s
            ON t.wAgentCodeIn = s.AgentCodeIn
        INNER JOIN RollsMary.dbo.mCompany AS mc
            ON mc.wCompNo = s.CompNo
        --LEFT JOIN #sBChipList             AS sbcl
        --    ON sbcl.wPlayType = ISNULL(s.PlayType, '')
        --       AND sbcl.wChipCode = s.ChipCode
        --       AND sbcl.wLocationGrp = mc.wLocationGrp
        WHERE s.CompNo = @pCompNo
              AND s.CageCodeIn = @pCageCodeIn
              AND s.EffectYearMth <= @sYearMth
              AND
              (
                  s.ExpireYearMth = ''
                  OR s.ExpireYearMth >= @sYearMth
              )
              AND
              (
                  @pRollTypeCode = 'A'
                  OR s.RollTypeCode = @pRollTypeCode
              )
              --AND
              --(
              --    @pPlayTypeCode IS NULL
              --    OR @pPlayTypeCode = ''
              --    OR s.PlayType = @pPlayTypeCode
              --)
              --AND
              --(
              --    @pChipCode IS NULL
              --    OR @pChipCode = ''
              --    OR s.ChipCode = @pChipCode
              --)
              AND
              (
                  @pCurrCode IS NULL
                  OR @pCurrCode = ''
                  OR s.CurrCode = @pCurrCode
              );
    --AND sbcl.wChipCode IS NULL;

    END;
    --Select 4, * from #sSettleItemSetDtlTemp	
    ---- Get Agent Name
    UPDATE s
    SET s.AgentCode = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn;
    UPDATE s
    SET s.AgentCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn01;
    UPDATE s
    SET s.AgentCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn02;
    UPDATE s
    SET s.AgentCode03 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn03;
    UPDATE s
    SET s.AgentCode04 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn04;
    UPDATE s
    SET s.AgentCode05 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn05;
    UPDATE s
    SET s.AgentCode06 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn06;
    UPDATE s
    SET s.AgentCode07 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn07;
    UPDATE s
    SET s.AgentCode08 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn08;
    UPDATE s
    SET s.AgentCode09 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn09;
    UPDATE s
    SET s.AgentCode10 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn10;
    UPDATE s
    SET s.IntroducerCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.IntroducerCodeIn01;
    UPDATE s
    SET s.IntroducerCode02 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.IntroducerCodeIn02;
    UPDATE s
    SET s.IntroducerCode03 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.IntroducerCodeIn03;
    UPDATE s
    SET s.IntroducerCode04 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.IntroducerCodeIn04;
    UPDATE s
    SET s.IntroducerCode05 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.IntroducerCodeIn05;
    --UPDATE s
    --SET s.RewardsCode01 = (CASE WHEN m.wAgentCode_Old != '' THEN m.wAgentCode_Old ELSE m.wAgentCode END)
    --FROM #sSettleItemSetDtlTemp     AS s
    --INNER JOIN RollsMary.dbo.mAgent AS m
    --    ON m.wAgentCodeIn = s.RewardsCodeIn01;
    UPDATE s
    SET s.AgentCode_Display = m.wAgentCode_Display
    FROM #sSettleItemSetDtlTemp     AS s
    INNER JOIN RollsMary.dbo.mAgent AS m
        ON m.wAgentCodeIn = s.AgentCodeIn
    --Select * from #sSettleItemSetDtlTemp
    ----------------------------------------------------------------------------------------------------------
    -- Get Record base on Period
    ;
    WITH cteAllSettleItemSet AS
    (
        SELECT esis.RowID,
               esis.ItemSetCodeIn,
               esis.CompNo,
               esis.PeriodCodeIn,
               esis.SettleType,
               esis.Type,
               esis.AgentCodeIn,
               esis.CompCodeIn,
               esis.AgentCodeIn01,
               esis.AgentCodeIn02,
               esis.AgentCodeIn03,
               esis.AgentCodeIn04,
               esis.AgentCodeIn05,
               esis.AgentCodeIn06,
               esis.AgentCodeIn07,
               esis.AgentCodeIn08,
               esis.AgentCodeIn09,
               esis.AgentCodeIn10,
               esis.IntroducerCodeIn01,
               esis.IntroducerCodeIn02,
               esis.IntroducerCodeIn03,
               esis.IntroducerCodeIn04,
               esis.IntroducerCodeIn05,
               esis.RollTypeCode,
               esis.CompCommRate,
               esis.CommRate01,
               esis.CommRate02,
               esis.CommRate03,
               esis.CommRate04,
               esis.CommRate05,
               esis.CommRate06,
               esis.CommRate07,
               esis.CommRate08,
               esis.CommRate09,
               esis.CommRate10,
               esis.IntroCommRate01,
               esis.IntroCommRate02,
               esis.IntroCommRate03,
               esis.IntroCommRate04,
               esis.IntroCommRate05,
               esis.Status,
               esis.UpdBy,
               esis.UpdDt,
               esis.EffectYearMth,
               esis.ExpireYearMth,
               esis.LineGrp,
               esis.AgentLevel01,
               esis.AgentLevel02,
               esis.AgentLevel03,
               esis.AgentLevel04,
               esis.AgentLevel05,
               esis.AgentLevel06,
               esis.AgentLevel07,
               esis.AgentLevel08,
               esis.AgentLevel09,
               esis.AgentLevel10,
               esis.CurrCode,
               esis.FxRate,
               esis.SettleCurrCode,
               esis.Remark,
               esis.CageCodeIn
        FROM dbo.PokerSettleItemSet AS esis
    --UNION ALL
    --SELECT RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wPlayType, wChipCode, wCurrCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
    --wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, 
    --wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
    --wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
    --wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, 
    --wCommRate08, wCommRate09, wCommRate10, 
    --wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
    --wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, 
    --wDrinkRate08, wDrinkRate09, wDrinkRate10, 
    --wIntroDrinkRate01, wIntroDrinkRate02, wDrinkToCashRate, wDrinkToCashRate_Share
    --wLineGrp, wStatus, wEffectYearMth, wExpireYearMth, wCageCodeIn,
    --wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, 
    --    wAgentLevel05, wAgentLevel06, wAgentLevel07,
    --    wAgentLevel08, wAgentLevel09, wAgentLevel10, wDrinkToCashRate_Share, 
    --wFxRate, wSettleCurrCode, wRemark, wUpdBy, wUpdDt, wUpdBy_Drink, wUpdDt_Drink, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
    --FROM arch.vwSettleItemSet AS vsis
    )
    INSERT INTO #sSettleItemSetDtl
    SELECT sis.RowID,
           sis.CompNo,
           sis.CageCodeIn,
           sis.PeriodCodeIn,
           sis.RollTypeCode,
           sis.Type,
           sis.AgentCodeIn,
           sis.CompCodeIn,
           sis.AgentCodeIn01,
           sis.AgentCodeIn02,
           sis.AgentCodeIn03,
           sis.AgentCodeIn04,
           sis.AgentCodeIn05,
           sis.AgentCodeIn06,
           sis.AgentCodeIn07,
           sis.AgentCodeIn08,
           sis.AgentCodeIn09,
           sis.AgentCodeIn10,
           sis.IntroducerCodeIn01,
           sis.IntroducerCodeIn02,
           sis.IntroducerCodeIn03,
           sis.IntroducerCodeIn04,
           sis.IntroducerCodeIn05,
           sis.CompCommRate,
           0                   AS wCommRate,
           sis.CommRate01,
           sis.CommRate02,
           sis.CommRate03,
           sis.CommRate04,
           sis.CommRate05,
           sis.CommRate06,
           ISNULL(sis.CommRate07, 0),
           ISNULL(sis.CommRate08, 0),
           ISNULL(sis.CommRate09, 0),
           ISNULL(sis.CommRate10, 0),
           sis.IntroCommRate01,
           sis.IntroCommRate02,
           sis.IntroCommRate03,
           sis.IntroCommRate04,
           sis.IntroCommRate05,
           sis.Status,
           0                   AS wConfirm,
           (sis.CompCommRate + sis.CommRate01 + sis.CommRate02 + sis.CommRate03 + sis.CommRate04 + sis.CommRate05 + sis.CommRate06 + ISNULL(sis.CommRate07, 0) + ISNULL(sis.CommRate08, 0)
            + ISNULL(sis.CommRate09, 0) + ISNULL(sis.CommRate10, 0) + sis.IntroCommRate01 + sis.IntroCommRate02 + sis.IntroCommRate03 + sis.IntroCommRate04 + sis.IntroCommRate05
           )                   AS wCommRateTot,
           ''                  AS wAgentCName,
           ''                  AS wAgentEName,
           sd.AgentCode        AS wAgentCode00,
           sd.AgentCode01      AS wAgentCode01,
           sd.AgentCode02      AS wAgentCode02,
           sd.AgentCode03      AS wAgentCode03,
           sd.AgentCode04      AS wAgentCode04,
           sd.AgentCode05      AS wAgentCode05,
           sd.AgentCode06      AS wAgentCode06,
           sd.AgentCode07      AS wAgentCode07,
           sd.AgentCode08      AS wAgentCode08,
           sd.AgentCode09      AS wAgentCode09,
           sd.AgentCode10      AS wAgentCode10,
           sd.IntroducerCode01 AS wIntroAgentCode01,
           sd.IntroducerCode02 AS wIntroAgentCode02,
           sd.IntroducerCode03 AS wIntroAgentCode03,
           sd.IntroducerCode04 AS wIntroAgentCode04,
           sd.IntroducerCode05 AS wIntroAgentCode05,
           sis.AgentLevel01,
           sis.AgentLevel02,
           sis.AgentLevel03,
           sis.AgentLevel04,
           sis.AgentLevel05,
           sis.AgentLevel06,
           sis.AgentLevel07,
           sis.AgentLevel08,
           sis.AgentLevel09,
           sis.AgentLevel10,
           sis.LineGrp,
           sd.AgentCode_Display,
           sis.CurrCode,
           sis.FxRate,
           ISNULL(sis.SettleCurrCode, ''),
           u.wCName            AS wUpdCName,
           sis.Remark,
           sis.ItemSetCodeIn,
           sis.SettleType,
           sis.UpdBy,
           sis.UpdDt
    FROM #sSettleItemSetDtlTemp   AS sd
    LEFT JOIN cteAllSettleItemSet AS sis
        ON sis.RowID = sd.RowID
    LEFT JOIN RollsMary.dbo.mUsr  AS u WITH (NOLOCK)
        ON u.RowID = sis.UpdBy
    WHERE sd.AgentCodeIn IS NOT NULL
          AND
          (
              @pType = ''
              OR
              (
                  @pType != ''
                  AND sis.Type = @pType
              )
          )
          AND
          (
              @pStatus = ''
              OR
              (
                  @pStatus != ''
                  AND sis.Status = @pStatus
              )
          )
          AND
          (
              @pCommRate = -1
              OR
              (
                  @pCommRate != -1
                  AND
                  (
                      sis.CompCommRate = @pCommRate
                      OR sis.CommRate01 = @pCommRate
                      OR sis.CommRate02 = @pCommRate
                      OR sis.CommRate03 = @pCommRate
                      OR sis.CommRate04 = @pCommRate
                      OR sis.CommRate05 = @pCommRate
                      OR sis.CommRate06 = @pCommRate
                      OR sis.CommRate07 = @pCommRate
                      OR sis.CommRate08 = @pCommRate
                      OR sis.CommRate09 = @pCommRate
                      OR sis.CommRate10 = @pCommRate
                      OR sis.IntroCommRate01 = @pCommRate
                      OR sis.IntroCommRate02 = @pCommRate
                      OR sis.IntroCommRate03 = @pCommRate
                      OR sis.IntroCommRate04 = @pCommRate
                      OR sis.IntroCommRate05 = @pCommRate
                  )
              )
          );
    ----------------------------------------------------------------------------------------------------------
    IF (@pType = 'I')
    BEGIN
        --- Display group of company (eg. Group A Company, Group B Company.....)
        UPDATE #sSettleItemSetDtl
        SET AgentCode00 = AgentCode01;
        --- Show Commission at first line and hidden Column wAgentCodeIn10
        UPDATE #sSettleItemSetDtl
        SET AgentCode = AgentCode10,
            CommRate = CommRate10;
    END;
    ELSE IF (@pType = 'D')
    BEGIN
        UPDATE #sSettleItemSetDtl
        SET AgentCode = AgentCode10,
            CommRate = CommRate10;
    END;
    ----------------------------------------------------------------------------------------------------------
    WITH cteData AS
    (
        SELECT RowID,
               CompNo,
               CageCodeIn,
               PeriodCodeIn,
               RollTypeCode,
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
               CompCommRate,
               CommRate,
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
               Confirm,
               CommRateTot,
               AgentCode,
               AgentCode00,
               AgentCode01,
               AgentCode02,
               AgentCode03,
               AgentCode04,
               AgentCode05,
               AgentCode06,
               AgentCode07,
               AgentCode08,
               AgentCode09,
               AgentCode10,
               IntroAgentCode01,
               IntroAgentCode02,
               IntroAgentCode03,
               IntroAgentCode04,
               IntroAgentCode05,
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
               LineGrp,
               AgentCode_Display,
               CurrCode,
               FxRate,
               SettleCurrCode,
               UpdCName,
               Remark,
               ItemSetCodeIn,
               SettleType,
               UpdBy,
               UpdDt
        FROM #sSettleItemSetDtl
    ),
         cteCnt AS
    (
        SELECT COUNT(cteData.RowID) AS Cnt
        FROM cteData
    )
    SELECT *
    FROM cteData AS cd,
         cteCnt AS cc
    ORDER BY cd.RowID;

    IF OBJECT_ID('tempdb..#sAgentLstTemp') IS NOT NULL
        DROP TABLE #sAgentLstTemp;
    IF OBJECT_ID('tempdb..#sAgentLstAllTemp') IS NOT NULL
        DROP TABLE #sAgentLstAllTemp;
    IF OBJECT_ID('tempdb..#sAgentLstSrcTemp') IS NOT NULL
        DROP TABLE #sAgentLstSrcTemp;
    IF OBJECT_ID('tempdb..#sSettleItemSetDtlTemp') IS NOT NULL
        DROP TABLE #sSettleItemSetDtlTemp;
    IF OBJECT_ID('tempdb..#sSettleItemSetDtl') IS NOT NULL
        DROP TABLE #sSettleItemSetDtl;
    IF OBJECT_ID('tempdb..#sBChipList') IS NOT NULL
        DROP TABLE #sBChipList;

END;





GO
