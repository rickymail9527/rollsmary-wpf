SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****93- eSettleItemSet ****/
CREATE PROCEDURE [spa].[SetPokerSettleItemSet]
(
    @pXML        XML,
    @pRowCompNo  INT = 0,
    @pLineGrp    NVARCHAR(20) = '',
    @pUpdBy      BIGINT = 0,
    @pRtnRecRID  BIGINT        OUTPUT,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sThisTableName  VARCHAR(50) = 'PokerSettleItemSet', -- For RowID
            @sBeginTranCount INT         = 0,
            @sRecCount       INT         = 0,
            @sRuningIndex    INT         = 1,
            @sRowID          BIGINT      = 0,
            @sDocHandle      INT;

    DECLARE @sRtnSettleItemList TABLE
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
        UpdDt              DATETIME2,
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
        CageCodeIn         VARCHAR(14),
        OrgRowID           BIGINT
    );
    --SELECT *
    --FROM @sRtnSettleItemList;
    --RETURN;

    CREATE TABLE #settleItemTemp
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
        UpdDt              DATETIME2,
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

    CREATE TABLE #prvSettleItemTemp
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
        UpdDt              DATETIME2,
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

    CREATE TABLE #changeLstTemp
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
        UpdDt              DATETIME2,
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

    CREATE TABLE #compLineGrpRecTemp
    (
        RowID                  INT,
        wCompNo                INT,
        wLineGrp               NVARCHAR(10),
        wEffectYearMth         VARCHAR(6),
        wExpireYearMth         VARCHAR(6),
        wSettleExcludeLineGrp  NVARCHAR(40),
        wSettleSetCopyTo       NVARCHAR(100),
        wInstantComm           NUMERIC(18, 4),
        wHaveCounter           SMALLINT,
        wCounterExcludeLineGrp NVARCHAR(20),
        wSwitchSiteTo          VARCHAR(40),
        wLineGrpCompCName      NVARCHAR(40),
        wPlaceExcludeLineGrp   NVARCHAR(20),
        wLineGrpCompEName      NVARCHAR(50)
    );

    CREATE TABLE #oldLevelRecTemp
    (
        RowID           BIGINT,
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wAgentLevel     INT,
        wType           VARCHAR(6),
        wEffectYearMth  VARCHAR(6),
        wExpireYearMth  VARCHAR(6),
        wIsShareGrp     CHAR(1),
        wShareLevel     INT
    );

    CREATE TABLE #copyCompNoLstTemp
    (
        wType   NVARCHAR(20),
        wCompNo INT
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    DECLARE @vPrintText NVARCHAR(50);
    DECLARE @sNow DATETIME2 = DATEADD(HOUR, 8, GETUTCDATE());
    DECLARE @setRecCount               INT,
            @setRecRowID               BIGINT,
            @setRecwItemSetCodeIn      VARCHAR(14),
            @setRecwCompNo             INT,
            @setRecwPeriodCodeIn       VARCHAR(14),
            @setRecwSettleType         VARCHAR(10),
            @setRecwType               VARCHAR(5),
            @setRecwAgentCodeIn        VARCHAR(14),
            @setRecwCompCodeIn         VARCHAR(10),
            @setRecwCurrCode           VARCHAR(3),
            @setRecwFxRate             NUMERIC(18, 4),
            @setRecwAgentCodeIn01      VARCHAR(14),
            @setRecwAgentCodeIn02      VARCHAR(14),
            @setRecwAgentCodeIn03      VARCHAR(14),
            @setRecwAgentCodeIn04      VARCHAR(14),
            @setRecwAgentCodeIn05      VARCHAR(14),
            @setRecwAgentCodeIn06      VARCHAR(14),
            @setRecwAgentCodeIn07      VARCHAR(14),
            @setRecwAgentCodeIn08      VARCHAR(14),
            @setRecwAgentCodeIn09      VARCHAR(14),
            @setRecwAgentCodeIn10      VARCHAR(14),
            @setRecwIntroducerCodeIn01 VARCHAR(14),
            @setRecwIntroducerCodeIn02 VARCHAR(14),
            @setRecwIntroducerCodeIn03 VARCHAR(14),
            @setRecwIntroducerCodeIn04 VARCHAR(14),
            @setRecwIntroducerCodeIn05 VARCHAR(14),
            @setRecwRollTypeCode       VARCHAR(5),
            @setRecwCompCommRate       NUMERIC(18, 4),
            @setRecwCommRate01         NUMERIC(18, 4),
            @setRecwCommRate02         NUMERIC(18, 4),
            @setRecwCommRate03         NUMERIC(18, 4),
            @setRecwCommRate04         NUMERIC(18, 4),
            @setRecwCommRate05         NUMERIC(18, 4),
            @setRecwCommRate06         NUMERIC(18, 4),
            @setRecwCommRate07         NUMERIC(18, 4),
            @setRecwCommRate08         NUMERIC(18, 4),
            @setRecwCommRate09         NUMERIC(18, 4),
            @setRecwCommRate10         NUMERIC(18, 4),
            @setRecwIntroCommRate01    NUMERIC(18, 4),
            @setRecwIntroCommRate02    NUMERIC(18, 4),
            @setRecwIntroCommRate03    NUMERIC(18, 4),
            @setRecwIntroCommRate04    NUMERIC(18, 4),
            @setRecwIntroCommRate05    NUMERIC(18, 4),
            @setRecwStatus             CHAR(1),
            @setRecwUpdBy              BIGINT,
            @setRecwUpdDt              DATETIME,
            @setRecwEffectYearMth      VARCHAR(6),
            @setRecwExpireYearMth      VARCHAR(6),
            @setRecwLineGrp            NVARCHAR(10),
            @setRecwAgentLevel01       INT,
            @setRecwAgentLevel02       INT,
            @setRecwAgentLevel03       INT,
            @setRecwAgentLevel04       INT,
            @setRecwAgentLevel05       INT,
            @setRecwAgentLevel06       INT,
            @setRecwAgentLevel07       INT,
            @setRecwAgentLevel08       INT,
            @setRecwAgentLevel09       INT,
            @setRecwAgentLevel10       INT,
            @setRecwSettleCurrCode     VARCHAR(3),
            @setRecwRemark             NVARCHAR(100),
            @setRecwCageCodeIn         VARCHAR(14);

    DECLARE @cRowID               BIGINT,
            @cwItemSetCodeIn      VARCHAR(14),
            @cwCompNo             INT,
            @cwPeriodCodeIn       VARCHAR(14),
            @cwSettleType         VARCHAR(10),
            @cwType               VARCHAR(5),
            @cwAgentCodeIn        VARCHAR(14),
            @cwCompCodeIn         VARCHAR(10),
            @cwCurrCode           VARCHAR(3),
            @cwFxRate             NUMERIC(12, 6),
            @cwAgentCodeIn01      VARCHAR(14),
            @cwAgentCodeIn02      VARCHAR(14),
            @cwAgentCodeIn03      VARCHAR(14),
            @cwAgentCodeIn04      VARCHAR(14),
            @cwAgentCodeIn05      VARCHAR(14),
            @cwAgentCodeIn06      VARCHAR(14),
            @cwAgentCodeIn07      VARCHAR(14),
            @cwAgentCodeIn08      VARCHAR(14),
            @cwAgentCodeIn09      VARCHAR(14),
            @cwAgentCodeIn10      VARCHAR(14),
            @cwIntroducerCodeIn01 VARCHAR(14),
            @cwIntroducerCodeIn02 VARCHAR(14),
            @cwIntroducerCodeIn03 VARCHAR(14),
            @cwIntroducerCodeIn04 VARCHAR(14),
            @cwIntroducerCodeIn05 VARCHAR(14),
            @cwRollTypeCode       VARCHAR(5),
            @cwCompCommRate       NUMERIC(18, 4),
            @cwCommRate01         NUMERIC(18, 4),
            @cwCommRate02         NUMERIC(18, 4),
            @cwCommRate03         NUMERIC(18, 4),
            @cwCommRate04         NUMERIC(18, 4),
            @cwCommRate05         NUMERIC(18, 4),
            @cwCommRate06         NUMERIC(18, 4),
            @cwCommRate07         NUMERIC(18, 4),
            @cwCommRate08         NUMERIC(18, 4),
            @cwCommRate09         NUMERIC(18, 4),
            @cwCommRate10         NUMERIC(18, 4),
            @cwIntroCommRate01    NUMERIC(18, 4),
            @cwIntroCommRate02    NUMERIC(18, 4),
            @cwIntroCommRate03    NUMERIC(18, 4),
            @cwIntroCommRate04    NUMERIC(18, 4),
            @cwIntroCommRate05    NUMERIC(18, 4),
            @cwStatus             CHAR(1),
            @cwUpdBy              BIGINT,
            @cwUpdDt              DATETIME,
            @cwEffectYearMth      VARCHAR(6),
            @cwExpireYearMth      VARCHAR(6),
            @cwLineGrp            NVARCHAR(10),
            @cwAgentLevel01       INT,
            @cwAgentLevel02       INT,
            @cwAgentLevel03       INT,
            @cwAgentLevel04       INT,
            @cwAgentLevel05       INT,
            @cwAgentLevel06       INT,
            @cwAgentLevel07       INT,
            @cwAgentLevel08       INT,
            @cwAgentLevel09       INT,
            @cwAgentLevel10       INT,
            @cwSettleCurrCode     VARCHAR(3),
            @cwRemark             NVARCHAR(100),
            @cwCageCodeIn         VARCHAR(14);

    DECLARE @recRowID           BIGINT,
            @recwAgentCodeIn    VARCHAR(14),
            @recwLvlAgentCodeIn VARCHAR(14),
            @recwAgentLevel     INT,
            @recwType           VARCHAR(6),
            @recwEffectYearMth  VARCHAR(6),
            @recwExpireYearMth  VARCHAR(6),
            @recwIsShareGrp     NVARCHAR(1),
            @recwShareLevel     INT;

    DECLARE @RowID               BIGINT,
            @wCompNo             INT,
            @wPeriodCodeIn       VARCHAR(14),
            @wRollTypeCode       VARCHAR(5),
            @wType               VARCHAR(5),
            @wAgentCodeIn        VARCHAR(14),
            @wCompCodeIn         VARCHAR(10),
            @wCurrCode           VARCHAR(3),
            @wFxRate             NUMERIC(12, 6),
            @wAgentCodeIn01      VARCHAR(14),
            @wAgentCodeIn02      VARCHAR(14),
            @wAgentCodeIn03      VARCHAR(14),
            @wAgentCodeIn04      VARCHAR(14),
            @wAgentCodeIn05      VARCHAR(14),
            @wAgentCodeIn06      VARCHAR(14),
            @wAgentCodeIn07      VARCHAR(14),
            @wAgentCodeIn08      VARCHAR(14),
            @wAgentCodeIn09      VARCHAR(14),
            @wAgentCodeIn10      VARCHAR(14),
            @wIntroducerCodeIn01 VARCHAR(14),
            @wIntroducerCodeIn02 VARCHAR(14),
            @wIntroducerCodeIn03 VARCHAR(14),
            @wIntroducerCodeIn04 VARCHAR(14),
            @wIntroducerCodeIn05 VARCHAR(14),
            @wCompCommRate       NUMERIC(18, 4),
            @wCommRate           NUMERIC(18, 4),
            @wCommRate01         NUMERIC(18, 4),
            @wCommRate02         NUMERIC(18, 4),
            @wCommRate03         NUMERIC(18, 4),
            @wCommRate04         NUMERIC(18, 4),
            @wCommRate05         NUMERIC(18, 4),
            @wCommRate06         NUMERIC(18, 4),
            @wCommRate07         NUMERIC(18, 4),
            @wCommRate08         NUMERIC(18, 4),
            @wCommRate09         NUMERIC(18, 4),
            @wCommRate10         NUMERIC(18, 4),
            @wIntroCommRate01    NUMERIC(18, 4),
            @wIntroCommRate02    NUMERIC(18, 4),
            @wIntroCommRate03    NUMERIC(18, 4),
            @wIntroCommRate04    NUMERIC(18, 4),
            @wIntroCommRate05    NUMERIC(18, 4),
            @wStatus             VARCHAR(3),
            @wConfirm            INT,
            @wCommRateTot        NUMERIC(18, 4),
            @wAgentCode          NVARCHAR(20),
            @wAgentCName         NVARCHAR(30),
            @wAgentCode00        NVARCHAR(20),
            @wAgentCode01        NVARCHAR(20),
            @wAgentCode02        NVARCHAR(20),
            @wAgentCode03        NVARCHAR(20),
            @wAgentCode04        NVARCHAR(20),
            @wAgentCode05        NVARCHAR(20),
            @wAgentCode06        NVARCHAR(20),
            @wAgentCode07        NVARCHAR(20),
            @wAgentCode08        NVARCHAR(20),
            @wAgentCode09        NVARCHAR(20),
            @wAgentCode10        NVARCHAR(20),
            @wIntroAgentCode01   NVARCHAR(20),
            @wIntroAgentCode02   NVARCHAR(20),
			@wIntroAgentCode03   NVARCHAR(20),
			@wIntroAgentCode04   NVARCHAR(20),
			@wIntroAgentCode05   NVARCHAR(20),
            @wAgentLevel01       INT,
            @wAgentLevel02       INT,
            @wAgentLevel03       INT,
            @wAgentLevel04       INT,
            @wAgentLevel05       INT,
            @wAgentLevel06       INT,
            @wAgentLevel07       INT,
            @wAgentLevel08       INT,
            @wAgentLevel09       INT,
            @wAgentLevel10       INT,
            @wSettleCurrCode     VARCHAR(3),
            @wLineGrp            NVARCHAR(10),
            @wAgentCode_Display  NVARCHAR(40),
            @wRemark             NVARCHAR(100),
            @wCageCodeIn         VARCHAR(14);
    --- Declare
    DECLARE @vProc NVARCHAR(50) = 'spa.SettleItemSetLstUpdate';
    DECLARE @vDocHandle INT;
    DECLARE @wSettleSetCopyTo NVARCHAR(MAX);
    DECLARE @NewYearMth          VARCHAR(6),
            @prevYearMth         VARCHAR(6),
            @lvlprvExpirePeriod  NVARCHAR(MAX) = '',
            @lvlprevYearMth      VARCHAR(6),
            @addnew              BIT           = 0,
            @changeAgent         BIT           = 0,
            @changeCommonSetting BIT           = 0,
            @copyAgentSetting    BIT           = 1,
            @ridPrvRecSkip       BIGINT,
            @ridSkip             BIGINT,
            @newPeriodCodeIn     NVARCHAR(MAX) = '',
            @prvExpirePeriod     NVARCHAR(MAX) = '',
            @curLevel            INT           = 0,
            @lvlAgentCodeIn      NVARCHAR(100) = '',
            @level               INT           = 0,
            @agentLevel          INT,
            @type                NVARCHAR(100) = '';
    DECLARE @rowwAgentCodeIn      VARCHAR(14),
            @rowwIsShareGrp       CHAR(1),
            @rowwShareLevel       INT,
            @rowwUpLvlAgentCodeIn VARCHAR(14);
    DECLARE @upLvRecwAgentCodeIn VARCHAR(14),
            @upLvRecwIsShareGrp  CHAR(1),
            @upLvRecwAgentLevel  INT,
            @upLvRecwShareLevel  INT;
    DECLARE @sRID    BIGINT,
            @sLvlRID BIGINT;
    DECLARE @lastAgentLevel INT;
    DECLARE @sLocationGrp VARCHAR(15);
    DECLARE @sIsAllSelectModeCompNo VARCHAR(1);

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eSettleItemSet
    SELECT *
    INTO #sDataSet
    FROM
        OPENXML(@sDocHandle, 'DataSet/Record', 1)
        WITH
        (
            RowID BIGINT,
            CompNo INT,
            PeriodCodeIn VARCHAR(14),
            RollTypeCode VARCHAR(10),
            Type VARCHAR(5),
            AgentCodeIn VARCHAR(14),
            CompCodeIn VARCHAR(10),
            CurrCode VARCHAR(3),
            FxRate NUMERIC(12, 6),
            AgentCodeIn01 NVARCHAR(14),
            AgentCodeIn02 NVARCHAR(14),
            AgentCodeIn03 NVARCHAR(14),
            AgentCodeIn04 NVARCHAR(14),
            AgentCodeIn05 NVARCHAR(14),
            AgentCodeIn06 NVARCHAR(14),
            AgentCodeIn07 NVARCHAR(14),
            AgentCodeIn08 NVARCHAR(14),
            AgentCodeIn09 NVARCHAR(14),
            AgentCodeIn10 NVARCHAR(14),
            IntroducerCodeIn01 NVARCHAR(14),
            IntroducerCodeIn02 NVARCHAR(14),
            IntroducerCodeIn03 NVARCHAR(14),
            IntroducerCodeIn04 NVARCHAR(14),
            IntroducerCodeIn05 NVARCHAR(14),
            CompCommRate NUMERIC(18, 4),
            CommRate NUMERIC(18, 4),
            CommRate01 NUMERIC(18, 4),
            CommRate02 NUMERIC(18, 4),
            CommRate03 NUMERIC(18, 4),
            CommRate04 NUMERIC(18, 4),
            CommRate05 NUMERIC(18, 4),
            CommRate06 NUMERIC(18, 4),
            CommRate07 NUMERIC(18, 4),
            CommRate08 NUMERIC(18, 4),
            CommRate09 NUMERIC(18, 4),
            CommRate10 NUMERIC(18, 4),
            IntroCommRate01 NUMERIC(18, 4),
            IntroCommRate02 NUMERIC(18, 4),
            IntroCommRate03 NUMERIC(18, 4),
            IntroCommRate04 NUMERIC(18, 4),
            IntroCommRate05 NUMERIC(18, 4),
            Status VARCHAR(3),
            Confirm INT,
            CommRateTot NUMERIC(18, 4),
            AgentCode NVARCHAR(20),
            AgentCName NVARCHAR(30),
            AgentCode00 NVARCHAR(20),
            AgentCode01 NVARCHAR(20),
            AgentCode02 NVARCHAR(20),
            AgentCode03 NVARCHAR(20),
            AgentCode04 NVARCHAR(20),
            AgentCode05 NVARCHAR(20),
            AgentCode06 NVARCHAR(20),
            AgentCode07 NVARCHAR(20),
            AgentCode08 NVARCHAR(20),
            AgentCode09 NVARCHAR(20),
            AgentCode10 NVARCHAR(20),
            IntroAgentCode01 NVARCHAR(20),
            IntroAgentCode02 NVARCHAR(20),
			IntroAgentCode03 NVARCHAR(20),
			IntroAgentCode04 NVARCHAR(20),
			IntroAgentCode05 NVARCHAR(20),
            AgentLevel01 INT,
            AgentLevel02 INT,
            AgentLevel03 INT,
            AgentLevel04 INT,
            AgentLevel05 INT,
            AgentLevel06 INT,
            AgentLevel07 INT,
            AgentLevel08 INT,
            AgentLevel09 INT,
            AgentLevel10 INT,
            SettleCurrCode VARCHAR(3),
            LineGrp NVARCHAR(10),
            AgentCode_Display NVARCHAR(40),
            Remark NVARCHAR(100),
            CageCodeIn VARCHAR(14)
        );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        --IF @sBeginTranCount = 0 BEGIN
        --    BEGIN TRAN
        --END

        DECLARE @sLoopCount INT =
                (
                    SELECT COUNT(*) FROM #sDataSet
                ),
                @sLoopStart INT = 0;

        --select * from #sDataSet
        WHILE (@sLoopStart < @sLoopCount)
        BEGIN

            -- Clear Temp Table Data
            DELETE #settleItemTemp;
            DELETE #prvSettleItemTemp;
            DELETE #compLineGrpRecTemp;
            DELETE #copyCompNoLstTemp;
            DELETE #changeLstTemp;
            SET @addnew = 0;

            SELECT TOP 1
                   @RowID               = ISNULL(RowID, 0),
                   @wCompNo             = ISNULL(CompNo, 0),
                   @wPeriodCodeIn       = ISNULL(PeriodCodeIn, ''),
                   @wRollTypeCode       = ISNULL(RollTypeCode, ''),
                   @wType               = Type,
                   @wAgentCodeIn        = AgentCodeIn,
                   @wCompCodeIn         = CompCodeIn,
                   @wCurrCode           = CurrCode,
                   @wFxRate             = FxRate,
                   @wAgentCodeIn01      = AgentCodeIn01,
                   @wAgentCodeIn02      = AgentCodeIn02,
                   @wAgentCodeIn03      = AgentCodeIn03,
                   @wAgentCodeIn04      = AgentCodeIn04,
                   @wAgentCodeIn05      = AgentCodeIn05,
                   @wAgentCodeIn06      = AgentCodeIn06,
                   @wAgentCodeIn07      = AgentCodeIn07,
                   @wAgentCodeIn08      = AgentCodeIn08,
                   @wAgentCodeIn09      = AgentCodeIn09,
                   @wAgentCodeIn10      = AgentCodeIn10,
                   @wIntroducerCodeIn01 = IntroducerCodeIn01,
                   @wIntroducerCodeIn02 = IntroducerCodeIn02,
                   @wIntroducerCodeIn03 = IntroducerCodeIn03,
                   @wIntroducerCodeIn04 = IntroducerCodeIn04,
                   @wIntroducerCodeIn05 = IntroducerCodeIn05,
                   @wCompCommRate       = CompCommRate,
                   @wCommRate           = CommRate,
                   @wCommRate01         = CommRate01,
                   @wCommRate02         = CommRate02,
                   @wCommRate03         = CommRate03,
                   @wCommRate04         = CommRate04,
                   @wCommRate05         = CommRate05,
                   @wCommRate06         = CommRate06,
                   @wCommRate07         = CommRate07,
                   @wCommRate08         = CommRate08,
                   @wCommRate09         = CommRate09,
                   @wCommRate10         = CommRate10,
                   @wIntroCommRate01    = IntroCommRate01,
                   @wIntroCommRate02    = IntroCommRate02,
                   @wIntroCommRate03    = IntroCommRate03,
                   @wIntroCommRate04    = IntroCommRate04,
                   @wIntroCommRate05    = IntroCommRate05,
                   @wStatus             = Status,
                   @wConfirm            = Confirm,
                   @wCommRateTot        = CommRateTot,
                   @wAgentCode          = AgentCode,
                   @wAgentCName         = AgentCName,
                   @wAgentCode00        = AgentCode00,
                   @wAgentCode01        = AgentCode01,
                   @wAgentCode02        = AgentCode02,
                   @wAgentCode03        = AgentCode03,
                   @wAgentCode04        = AgentCode04,
                   @wAgentCode05        = AgentCode05,
                   @wAgentCode06        = AgentCode06,
                   @wAgentCode07        = AgentCode07,
                   @wAgentCode08        = AgentCode08,
                   @wAgentCode09        = AgentCode09,
                   @wAgentCode10        = AgentCode10,
                   @wIntroAgentCode01   = IntroAgentCode01,
                   @wIntroAgentCode02   = IntroAgentCode02,
				   @wIntroAgentCode03   = IntroAgentCode03,
				   @wIntroAgentCode04   = IntroAgentCode04,
				   @wIntroAgentCode05   = IntroAgentCode05,
                   @wAgentLevel01       = AgentLevel01,
                   @wAgentLevel02       = AgentLevel02,
                   @wAgentLevel03       = AgentLevel03,
                   @wAgentLevel04       = AgentLevel04,
                   @wAgentLevel05       = AgentLevel05,
                   @wAgentLevel06       = AgentLevel06,
                   @wAgentLevel07       = AgentLevel07,
                   @wAgentLevel08       = AgentLevel08,
                   @wAgentLevel09       = AgentLevel09,
                   @wAgentLevel10       = AgentLevel10,
                   @wSettleCurrCode     = SettleCurrCode,
                   @wLineGrp            = LineGrp,
                   @wAgentCode_Display  = AgentCode_Display,
                   @wRemark             = Remark,
                   @wCageCodeIn         = CageCodeIn
            FROM #sDataSet;

            -- Find PlayType at here temporily
            --SET @wPlayType = ISNULL(
            --                 (
            --                     SELECT wPlayType
            --                     FROM dbo.PokerSettleItemSet
            --                     WHERE RowID = @RowID
            --                           AND wType = @wType
            --                           AND wAgentCodeIn = @wAgentCodeIn
            --                 ),
            --                 ''
            --                       );
            SET @sLocationGrp =
            (
                SELECT wLocationGrp FROM RollsMary.dbo.mCompany WHERE wCompNo = @wCompNo
            );
            SET @sIsAllSelectModeCompNo = (CASE
                                               WHEN
                                               (
                                                   SELECT COUNT(*)
                                                   FROM RollsMary.dbo.fnGetCompRollMode()
                                                   WHERE wCompNo = @wCompNo
                                                         AND wAllSelectMode = '1'
                                               ) > 0 THEN 'Y'
                                               ELSE 'N'
                                           END
                                          );
            ----------------------------------------------------------------------------------------------------------
            -- **********************************************************************************************
            -- Shift Field 
            IF (@wType IN ( 'D', 'OD' ))
            BEGIN
                SET @wCommRate10 = @wCommRate;
                SET @wSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN NULL ELSE @wSettleCurrCode END);
            END;
            ELSE IF (@wType = 'I')
            BEGIN
                -- Find Last Level
                SET @lastAgentLevel = @wAgentLevel01;
                -----
                DECLARE @i INT = 1;
                WHILE @i <= 8
                BEGIN
                    SET @i = @i + 1;
                    -----
                    IF (@i = 2)
                    BEGIN
                        IF (@wAgentCodeIn02 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel02 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel02 END);
                        END;
                    END;
                    -----
                    IF (@i = 3)
                    BEGIN
                        IF (@wAgentCodeIn03 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel03 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel03 END);
                        END;
                    END;
                    -----
                    IF (@i = 4)
                    BEGIN
                        IF (@wAgentCodeIn04 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel04 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel04 END);
                        END;
                    END;
                    -----
                    IF (@i = 5)
                    BEGIN
                        IF (@wAgentCodeIn05 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel05 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel05 END);
                        END;
                    END;
                    -----
                    IF (@i = 6)
                    BEGIN
                        IF (@wAgentCodeIn06 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel06 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel06 END);
                        END;
                    END;
                    -----
                    IF (@i = 7)
                    BEGIN
                        IF (@wAgentCodeIn07 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel07 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel07 END);
                        END;
                    END;
                    -----
                    IF (@i = 8)
                    BEGIN
                        IF (@wAgentCodeIn08 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel08 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel08 END);
                        END;
                    END;
                    -----
                    IF (@i = 9)
                    BEGIN
                        IF (@wAgentCodeIn09 != '')
                        BEGIN
                            SET @lastAgentLevel = (CASE WHEN @wAgentLevel09 IS NULL THEN @lastAgentLevel + 1 ELSE @wAgentLevel09 END);
                        END;
                    END;
                END;
                -----
                SET @wCommRate10 = @wCommRate;
                -----
                IF (@wAgentCodeIn10 != '')
                BEGIN
                    SET @wAgentLevel10 = @lastAgentLevel + 1;
                END;
                SET @wSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN NULL ELSE @wSettleCurrCode END);
            END;

            -- **********************************************************************************************
            -- Process Save
            SET @NewYearMth = RollsMary.dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
            SET @prevYearMth = SUBSTRING(CONVERT(NVARCHAR, (DATEADD(MONTH, -1, CONVERT(DATETIME, RollsMary.dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N') + '01'))), 112), 1, 6);

            -- Find the Period Setting Exist or Not
            INSERT INTO #settleItemTemp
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
            SELECT TOP 1
                   es.RowID,
                   es.ItemSetCodeIn,
                   es.CompNo,
                   es.PeriodCodeIn,
                   es.SettleType,
                   es.Type,
                   es.AgentCodeIn,
                   es.CompCodeIn,
                   es.AgentCodeIn01,
                   es.AgentCodeIn02,
                   es.AgentCodeIn03,
                   es.AgentCodeIn04,
                   es.AgentCodeIn05,
                   es.AgentCodeIn06,
                   es.AgentCodeIn07,
                   es.AgentCodeIn08,
                   es.AgentCodeIn09,
                   es.AgentCodeIn10,
                   es.IntroducerCodeIn01,
                   es.IntroducerCodeIn02,
                   es.IntroducerCodeIn03,
                   es.IntroducerCodeIn04,
                   es.IntroducerCodeIn05,
                   es.RollTypeCode,
                   es.CompCommRate,
                   es.CommRate01,
                   es.CommRate02,
                   es.CommRate03,
                   es.CommRate04,
                   es.CommRate05,
                   es.CommRate06,
                   es.CommRate07,
                   es.CommRate08,
                   es.CommRate09,
                   es.CommRate10,
                   es.IntroCommRate01,
                   es.IntroCommRate02,
                   es.IntroCommRate03,
                   es.IntroCommRate04,
                   es.IntroCommRate05,
                   es.Status,
                   es.UpdBy,
                   es.UpdDt,
                   es.EffectYearMth,
                   es.ExpireYearMth,
                   es.LineGrp,
                   es.AgentLevel01,
                   es.AgentLevel02,
                   es.AgentLevel03,
                   es.AgentLevel04,
                   es.AgentLevel05,
                   es.AgentLevel06,
                   es.AgentLevel07,
                   es.AgentLevel08,
                   es.AgentLevel09,
                   es.AgentLevel10,
                   es.CurrCode,
                   es.FxRate,
                   es.SettleCurrCode,
                   es.Remark,
                   es.CageCodeIn
            FROM dbo.PokerSettleItemSet AS es
            WHERE es.RowID = @RowID
                  AND es.PeriodCodeIn = @wPeriodCodeIn
                  AND es.Type = @wType
                  AND es.AgentCodeIn = @wAgentCodeIn;
            -----
            IF (NOT EXISTS (SELECT * FROM #settleItemTemp))
            BEGIN
                SET @addnew = 1;
            END;
            --select @addnew, @RowID, @wPeriodCodeIn, @wType, @wAgentCodeIn
            --select * from #settleItemTemp; --return;

            -----
            -- Find Old Record if addnew is true
            IF (@addnew = 1)
            BEGIN
                INSERT INTO #prvSettleItemTemp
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
                SELECT TOP 1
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
                FROM dbo.PokerSettleItemSet
                WHERE RowID = @RowID
                      AND Type = @wType
                      AND AgentCodeIn = @wAgentCodeIn;
                -----
                IF (EXISTS (SELECT * FROM #prvSettleItemTemp))
                BEGIN
                    INSERT INTO #settleItemTemp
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
                    FROM #prvSettleItemTemp;
                END;
                ELSE
                BEGIN
                    SET @pErrCode = 1;
                    SET @pErrMsg = 'Current And Previous SettleItemSet Record not found';
                    RETURN;
                END;
            END;

            --select * from #prvSettleItemTemp 
            -- **********************************************************************************************
            IF (@wType = 'I')
            BEGIN
                -- Copy Setting			
                INSERT INTO #compLineGrpRecTemp
                (
                    RowID,
                    wCompNo,
                    wLineGrp,
                    wEffectYearMth,
                    wExpireYearMth,
                    wSettleExcludeLineGrp,
                    wSettleSetCopyTo,
                    wInstantComm,
                    wHaveCounter,
                    wCounterExcludeLineGrp,
                    wSwitchSiteTo,
                    wLineGrpCompCName,
                    wPlaceExcludeLineGrp,
                    wLineGrpCompEName
                )
                SELECT TOP 1
                       mclg.RowID,
                       mclg.wCompNo,
                       mclg.wLineGrp,
                       mclg.wEffectYearMth,
                       mclg.wExpireYearMth,
                       mclg.wSettleExcludeLineGrp,
                       mclg.wSettleSetCopyTo,
                       mclg.wInstantComm,
                       mclg.wHaveCounter,
                       mclg.wCounterExcludeLineGrp,
                       mclg.wSwitchSiteTo,
                       mclg.wLineGrpCompCName,
                       mclg.wPlaceExcludeLineGrp,
                       mclg.wLineGrpCompEName
                FROM RollsMary.dbo.mCompanyLineGrp AS mclg
                WHERE mclg.wLineGrp = @pLineGrp
                      AND mclg.wCompNo = @wCompNo
                      AND
                      (
                          mclg.wEffectYearMth <= @NewYearMth
                          AND
                          (
                              mclg.wExpireYearMth = ''
                              OR mclg.wExpireYearMth >= @NewYearMth
                          )
                      );
                -----
                IF (EXISTS (SELECT * FROM #compLineGrpRecTemp))
                BEGIN
                    SET @copyAgentSetting = 0;
                    SELECT @wSettleSetCopyTo = wSettleSetCopyTo
                    FROM #compLineGrpRecTemp;
                    IF (@wSettleSetCopyTo != '')
                    BEGIN
                        SET @copyAgentSetting = 1;
                        --- Add CompNo which need to Copy Agent Setting
                        INSERT INTO #copyCompNoLstTemp
                        (
                            wType,
                            wCompNo
                        )
                        SELECT 'AGENT',
                               item
                        FROM dbo.fnSplit(
                             (
                                 SELECT wSettleSetCopyTo FROM #compLineGrpRecTemp
                             ),
                             ','
                                        );
                        --- Add Current CompNo (manila need to update same config at same compno eg. CHIP:PHPA, CURR:CNY, BOTH:電投,現場
                        IF
                        (
                            SELECT COUNT(*) FROM #copyCompNoLstTemp WHERE wCompNo = @wCompNo
                        ) = 0
                        AND @sIsAllSelectModeCompNo = 'Y'
                        BEGIN
                            INSERT INTO #copyCompNoLstTemp
                            (
                                wType,
                                wCompNo
                            )
                            SELECT 'AGENT',
                                   @wCompNo;
                        END;
                    END;
                END;
                ELSE
                    SET @copyAgentSetting = 0;

                -----------------------------------------------------------------
                -- Agent 1, 2,3 & Introducer Change need to update all type
                IF
                (
                    SELECT COUNT(*)
                    FROM #settleItemTemp AS tmp
                    WHERE AgentCodeIn01 != @wAgentCodeIn01
                          OR tmp.AgentCodeIn02 != @wAgentCodeIn02
                          OR tmp.AgentCodeIn03 != @wAgentCodeIn03
                          OR tmp.AgentCodeIn04 != @wAgentCodeIn04
                          OR tmp.AgentCodeIn05 != @wAgentCodeIn05
                          OR tmp.AgentCodeIn06 != @wAgentCodeIn06
                          OR tmp.AgentCodeIn07 != @wAgentCodeIn07
                          OR tmp.AgentCodeIn08 != @wAgentCodeIn08
                          OR tmp.AgentCodeIn09 != @wAgentCodeIn09
                          OR tmp.IntroducerCodeIn01 != @wIntroducerCodeIn01
                          OR tmp.IntroducerCodeIn02 != @wIntroducerCodeIn02
                          OR tmp.IntroducerCodeIn03 != @wIntroducerCodeIn03
                          OR tmp.IntroducerCodeIn04 != @wIntroducerCodeIn04
                          OR tmp.IntroducerCodeIn05 != @wIntroducerCodeIn05
                ) > 0
                BEGIN
                    SET @changeAgent = 1;
                END;

                -----------------------------------------------------------------
                -- Check Common Data Change (wSettleCurrCode)
                -- wSettleCurrCode for same LocationGrp
                IF
                (
                    SELECT COUNT(*)
                    FROM #settleItemTemp
                    WHERE ISNULL(SettleCurrCode, '') != ISNULL(@wSettleCurrCode, '')
                ) > 0
                BEGIN
                    SET @changeCommonSetting = 1;
                END;
            END;
            ELSE
            BEGIN
                SET @copyAgentSetting = 0;
                SET @changeAgent = 0;
                -----------------------------------------------------------------
                -- Check Common Data Change (wDrinkToCashRate, wDrinkToCashRate_Share, wSettleCurrCode)
                -- wDrinkToCashRate & wDrinkToCashRate_Share base on DrinkGrp, wSettleCurrCode for same LocationGrp
                IF
                (
                    SELECT COUNT(*)
                    FROM #settleItemTemp
                    WHERE ISNULL(SettleCurrCode, '') != ISNULL(@wSettleCurrCode, '')
                ) > 0
                BEGIN
                    SET @changeCommonSetting = 1;
                END;
            END;

            -- **********************************************************************************************
            -- Get Copy CompNo if Change Common Setting is true
            IF (@changeCommonSetting = 1)
            BEGIN
                --- Add CompNo which need to Copy Setting of same Location Grp
                INSERT INTO #copyCompNoLstTemp
                (
                    wType,
                    wCompNo
                )
                SELECT 'LOCGRP',
                       c.wCompNo
                FROM RollsMary.dbo.mCompany AS c
                INNER JOIN
                (
                    SELECT wLocationGrp
                    FROM RollsMary.dbo.mCompany
                    WHERE wCompNo = @wCompNo
                )                           AS cs
                    ON cs.wLocationGrp = c.wLocationGrp;

            END;

            --select @RowID,* from #prvSettleItemTemp
            --select @changeAgent as changeAgent, @changeCommonSetting as changeCommonSetting, @copyAgentSetting as copyAgentSetting;return;
            -- **********************************************************************************************
            --Process Add
            BEGIN TRANSACTION;
            IF (@addnew = 1)
            BEGIN
                /*
				need _prvExpirePeriod (eg. 201203 and 201205 have record, and add 201204 record, then need to exchange expireperiod)
                201203 record (eff 201203 - expire [201204]), 201205 record (eff 201205 - expire EMPTY), when user change 201204 record,then
                201203 record (201203-[201203]), 201204 record (201204-[201204]), 201205 (201205 - EMPTY)
			*/
                SET @prvExpirePeriod =
                (
                    SELECT ExpireYearMth FROM #prvSettleItemTemp
                );
                -----
                UPDATE dbo.PokerSettleItemSet
                SET ExpireYearMth = @prevYearMth
                WHERE RowID =
                (
                    SELECT TOP 1 RowID FROM #prvSettleItemTemp
                );
                -----
                -- CREATE New Record
                --EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSet', 1, @sRID OUTPUT
                EXEC spa.GetRowID @pRowCompNo, 'PokerSettleItemSet', @sRID OUTPUT;
                SET @ridSkip = @sRID;

                SELECT @setRecCount               = 1,
                       @setRecwItemSetCodeIn      = ISNULL(ItemSetCodeIn, ''),
                       @setRecwPeriodCodeIn       = ISNULL(PeriodCodeIn, ''),
                       @setRecwCompNo             = ISNULL(CompNo, 0),
                       @setRecwSettleType         = ISNULL(SettleType, ''),
                       @setRecwType               = Type,
                       @setRecwAgentCodeIn        = AgentCodeIn,
                       @setRecwCompCodeIn         = CompCodeIn,
                       @setRecwCurrCode           = CurrCode,
                       @setRecwFxRate             = FxRate,
                       @setRecwAgentCodeIn01      = AgentCodeIn01,
                       @setRecwAgentCodeIn02      = AgentCodeIn02,
                       @setRecwAgentCodeIn03      = AgentCodeIn03,
                       @setRecwAgentCodeIn04      = AgentCodeIn04,
                       @setRecwAgentCodeIn05      = AgentCodeIn05,
                       @setRecwAgentCodeIn06      = AgentCodeIn06,
                       @setRecwAgentCodeIn07      = AgentCodeIn07,
                       @setRecwAgentCodeIn08      = AgentCodeIn08,
                       @setRecwAgentCodeIn09      = AgentCodeIn09,
                       @setRecwAgentCodeIn10      = AgentCodeIn10,
                       @setRecwIntroducerCodeIn01 = IntroducerCodeIn01,
                       @setRecwIntroducerCodeIn02 = IntroducerCodeIn02,
                       @setRecwIntroducerCodeIn03 = IntroducerCodeIn03,
                       @setRecwIntroducerCodeIn04 = IntroducerCodeIn04,
                       @setRecwIntroducerCodeIn05 = IntroducerCodeIn05,
                       @setRecwRollTypeCode       = RollTypeCode,
                       @setRecwCompCommRate       = CompCommRate,
                       @setRecwCommRate01         = CommRate01,
                       @setRecwCommRate02         = CommRate02,
                       @setRecwCommRate03         = CommRate03,
                       @setRecwCommRate04         = CommRate04,
                       @setRecwCommRate05         = CommRate05,
                       @setRecwCommRate06         = CommRate06,
                       @setRecwCommRate07         = CommRate07,
                       @setRecwCommRate08         = CommRate08,
                       @setRecwCommRate09         = CommRate09,
                       @setRecwCommRate10         = CommRate10,
                       @setRecwIntroCommRate01    = IntroCommRate01,
                       @setRecwIntroCommRate02    = IntroCommRate02,
                       @setRecwIntroCommRate03    = IntroCommRate03,
                       @setRecwIntroCommRate04    = IntroCommRate04,
                       @setRecwIntroCommRate05    = IntroCommRate05,
                       @setRecwStatus             = Status,
                       @setRecwUpdBy              = UpdBy,
                       @setRecwUpdDt              = UpdDt,
                       @setRecwEffectYearMth      = EffectYearMth,
                       @setRecwExpireYearMth      = ExpireYearMth,
                       @setRecwLineGrp            = LineGrp,
                       @setRecwAgentLevel01       = AgentLevel01,
                       @setRecwAgentLevel02       = AgentLevel02,
                       @setRecwAgentLevel03       = AgentLevel03,
                       @setRecwAgentLevel04       = AgentLevel04,
                       @setRecwAgentLevel05       = AgentLevel05,
                       @setRecwAgentLevel06       = AgentLevel06,
                       @setRecwAgentLevel07       = AgentLevel07,
                       @setRecwAgentLevel08       = AgentLevel08,
                       @setRecwAgentLevel09       = AgentLevel09,
                       @setRecwAgentLevel10       = AgentLevel10,
                       @setRecwSettleCurrCode     = SettleCurrCode,
                       @setRecwRemark             = Remark,
                       @setRecwCageCodeIn         = CageCodeIn
                FROM #prvSettleItemTemp;
                -----
                SET @setRecRowID = ISNULL(@sRID, 0);
                SET @setRecwItemSetCodeIn = CAST(@sRID AS VARCHAR(MAX));
                SET @setRecwPeriodCodeIn = ISNULL(@wPeriodCodeIn, '');
                SET @setRecwEffectYearMth = @NewYearMth;
                SET @setRecwExpireYearMth = @prvExpirePeriod;
            END;
            ELSE
            BEGIN
                SET @ridSkip = @RowID;

                SELECT TOP 1
                       @setRecCount               = 1,
                       @setRecRowID               = ISNULL(RowID, 0),
                       @setRecwItemSetCodeIn      = ISNULL(ItemSetCodeIn, ''),
                       @setRecwPeriodCodeIn       = ISNULL(PeriodCodeIn, ''),
                       @setRecwCompNo             = ISNULL(CompNo, 0),
                       @setRecwSettleType         = ISNULL(SettleType, ''),
                       @setRecwType               = Type,
                       @setRecwAgentCodeIn        = AgentCodeIn,
                       @setRecwCompCodeIn         = CompCodeIn,
                       @setRecwCurrCode           = CurrCode,
                       @setRecwFxRate             = FxRate,
                       @setRecwAgentCodeIn01      = AgentCodeIn01,
                       @setRecwAgentCodeIn02      = AgentCodeIn02,
                       @setRecwAgentCodeIn03      = AgentCodeIn03,
                       @setRecwAgentCodeIn04      = AgentCodeIn04,
                       @setRecwAgentCodeIn05      = AgentCodeIn05,
                       @setRecwAgentCodeIn06      = AgentCodeIn06,
                       @setRecwAgentCodeIn07      = AgentCodeIn07,
                       @setRecwAgentCodeIn08      = AgentCodeIn08,
                       @setRecwAgentCodeIn09      = AgentCodeIn09,
                       @setRecwAgentCodeIn10      = AgentCodeIn10,
                       @setRecwIntroducerCodeIn01 = IntroducerCodeIn01,
                       @setRecwIntroducerCodeIn02 = IntroducerCodeIn02,
                       @setRecwIntroducerCodeIn03 = IntroducerCodeIn03,
                       @setRecwIntroducerCodeIn04 = IntroducerCodeIn04,
                       @setRecwIntroducerCodeIn05 = IntroducerCodeIn05,
                       @setRecwRollTypeCode       = RollTypeCode,
                       @setRecwCompCommRate       = CompCommRate,
                       @setRecwCommRate01         = CommRate01,
                       @setRecwCommRate02         = CommRate02,
                       @setRecwCommRate03         = CommRate03,
                       @setRecwCommRate04         = CommRate04,
                       @setRecwCommRate05         = CommRate05,
                       @setRecwCommRate06         = CommRate06,
                       @setRecwCommRate07         = CommRate07,
                       @setRecwCommRate08         = CommRate08,
                       @setRecwCommRate09         = CommRate09,
                       @setRecwCommRate10         = CommRate10,
                       @setRecwIntroCommRate01    = IntroCommRate01,
                       @setRecwIntroCommRate02    = IntroCommRate02,
                       @setRecwIntroCommRate03    = IntroCommRate03,
                       @setRecwIntroCommRate04    = IntroCommRate04,
                       @setRecwIntroCommRate05    = IntroCommRate05,
                       @setRecwStatus             = Status,
                       @setRecwUpdBy              = UpdBy,
                       @setRecwUpdDt              = UpdDt,
                       @setRecwEffectYearMth      = EffectYearMth,
                       @setRecwExpireYearMth      = ExpireYearMth,
                       @setRecwLineGrp            = LineGrp,
                       @setRecwAgentLevel01       = AgentLevel01,
                       @setRecwAgentLevel02       = AgentLevel02,
                       @setRecwAgentLevel03       = AgentLevel03,
                       @setRecwAgentLevel04       = AgentLevel04,
                       @setRecwAgentLevel05       = AgentLevel05,
                       @setRecwAgentLevel06       = AgentLevel06,
                       @setRecwAgentLevel07       = AgentLevel07,
                       @setRecwAgentLevel08       = AgentLevel08,
                       @setRecwAgentLevel09       = AgentLevel09,
                       @setRecwAgentLevel10       = AgentLevel10,
                       @setRecwSettleCurrCode     = SettleCurrCode,
                       @setRecwRemark             = Remark,
                       @setRecwCageCodeIn         = CageCodeIn
                FROM dbo.PokerSettleItemSet
                WHERE RowID = @RowID;
            END;

            IF (@setRecCount = 1) -- have record
            BEGIN
                -- Assign Updated Value to Record
                SET @setRecwIntroducerCodeIn01 = @wIntroducerCodeIn01;
                SET @setRecwIntroducerCodeIn02 = @wIntroducerCodeIn02;
                SET @setRecwIntroducerCodeIn03 = @wIntroducerCodeIn03;
                SET @setRecwIntroducerCodeIn04 = @wIntroducerCodeIn04;
                SET @setRecwIntroducerCodeIn05 = @wIntroducerCodeIn05;
                SET @setRecwAgentCodeIn01 = @wAgentCodeIn01;
                SET @setRecwAgentCodeIn02 = @wAgentCodeIn02;
                SET @setRecwAgentCodeIn03 = @wAgentCodeIn03;
                SET @setRecwAgentCodeIn04 = @wAgentCodeIn04;
                SET @setRecwAgentCodeIn05 = @wAgentCodeIn05;
                SET @setRecwAgentCodeIn06 = @wAgentCodeIn06;
                SET @setRecwAgentCodeIn07 = @wAgentCodeIn07;
                SET @setRecwAgentCodeIn08 = @wAgentCodeIn08;
                SET @setRecwAgentCodeIn09 = @wAgentCodeIn09;
                --SET @setRecwRollTypeCode = @wRollTypeCode
                SET @setRecwCompCommRate = @wCompCommRate;
                SET @setRecwCommRate01 = @wCommRate01;
                SET @setRecwCommRate02 = @wCommRate02;
                SET @setRecwCommRate03 = @wCommRate03;
                SET @setRecwCommRate04 = @wCommRate04;
                SET @setRecwCommRate05 = @wCommRate05;
                SET @setRecwCommRate06 = @wCommRate06;
                SET @setRecwCommRate07 = @wCommRate07;
                SET @setRecwCommRate08 = @wCommRate08;
                SET @setRecwCommRate09 = @wCommRate09;
                SET @setRecwCommRate10 = @wCommRate10;
                SET @setRecwIntroCommRate01 = @wIntroCommRate01;
                SET @setRecwIntroCommRate02 = @wIntroCommRate02;
                SET @setRecwIntroCommRate03 = @wIntroCommRate03;
                SET @setRecwIntroCommRate04 = @wIntroCommRate04;
                SET @setRecwIntroCommRate05 = @wIntroCommRate05;
                SET @setRecwAgentLevel01 = @wAgentLevel01;
                SET @setRecwAgentLevel02 = @wAgentLevel02;
                SET @setRecwAgentLevel03 = @wAgentLevel03;
                SET @setRecwAgentLevel04 = @wAgentLevel04;
                SET @setRecwAgentLevel05 = @wAgentLevel05;
                SET @setRecwAgentLevel06 = @wAgentLevel06;
                SET @setRecwAgentLevel07 = @wAgentLevel07;
                SET @setRecwAgentLevel08 = @wAgentLevel08;
                SET @setRecwAgentLevel09 = @wAgentLevel09;
                SET @setRecwAgentLevel10 = @wAgentLevel10;
                SET @setRecwStatus = (CASE WHEN @wStatus = 'CC' THEN 'C' ELSE 'O' END);
                SET @setRecwUpdBy = @pUpdBy;
                SET @setRecwUpdDt = @sNow;
                --SET @setRecwLineGrp = @wLineGrp
                --SET @setRecwCurrCode = @wCurrCode
                --SET @setRecwFxRate = @wFxRate
                SET @setRecwSettleCurrCode = (CASE WHEN @wSettleCurrCode = '' THEN NULL ELSE @wSettleCurrCode END);
                SET @setRecwRemark = @wRemark;
                -----
                SET @pRtnRecRID = @setRecRowID;
                SET @wStatus = @setRecwStatus;
                -----

                IF (@addnew = 1)
                BEGIN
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
                    SELECT ISNULL(@setRecRowID, 0),
                           ISNULL(@setRecwItemSetCodeIn, ''),
                           ISNULL(@setRecwCompNo, 0),
                           ISNULL(@setRecwPeriodCodeIn, ''),
                           ISNULL(@setRecwSettleType, ''),
                           @setRecwType,
                           @setRecwAgentCodeIn,
                           @setRecwCompCodeIn,
                           @setRecwAgentCodeIn01,
                           @setRecwAgentCodeIn02,
                           @setRecwAgentCodeIn03,
                           @setRecwAgentCodeIn04,
                           @setRecwAgentCodeIn05,
                           @setRecwAgentCodeIn06,
                           @setRecwAgentCodeIn07,
                           @setRecwAgentCodeIn08,
                           @setRecwAgentCodeIn09,
                           @setRecwAgentCodeIn10,
                           @setRecwIntroducerCodeIn01,
                           @setRecwIntroducerCodeIn02,
                           @setRecwIntroducerCodeIn03,
                           @setRecwIntroducerCodeIn04,
                           @setRecwIntroducerCodeIn05,
                           @setRecwRollTypeCode,
                           @setRecwCompCommRate,
                           @setRecwCommRate01,
                           @setRecwCommRate02,
                           @setRecwCommRate03,
                           @setRecwCommRate04,
                           @setRecwCommRate05,
                           @setRecwCommRate06,
                           @setRecwCommRate07,
                           @setRecwCommRate08,
                           @setRecwCommRate09,
                           @setRecwCommRate10,
                           @setRecwIntroCommRate01,
                           @setRecwIntroCommRate02,
                           @setRecwIntroCommRate03,
                           @setRecwIntroCommRate04,
                           @setRecwIntroCommRate05,
                           @setRecwStatus,
                           @setRecwUpdBy,
                           @setRecwUpdDt,
                           @setRecwEffectYearMth,
                           @setRecwExpireYearMth,
                           @setRecwLineGrp,
                           @setRecwAgentLevel01,
                           @setRecwAgentLevel02,
                           @setRecwAgentLevel03,
                           @setRecwAgentLevel04,
                           @setRecwAgentLevel05,
                           @setRecwAgentLevel06,
                           @setRecwAgentLevel07,
                           @setRecwAgentLevel08,
                           @setRecwAgentLevel09,
                           @setRecwAgentLevel10,
                           @setRecwCurrCode,
                           @setRecwFxRate,
                           @setRecwSettleCurrCode,
                           @setRecwRemark,
                           @setRecwCageCodeIn;


                    INSERT INTO @sRtnSettleItemList
                    (
                        RowID,
                        ItemSetCodeIn,
                        CompNo,
                        PeriodCodeIn,
                        SettleType,
                        Type,
                        AgentCodeIn,
                        CompCodeIn,
                        CurrCode,
                        FxRate,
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
                        Remark,
                        CageCodeIn,
                        OrgRowID
                    )
                    SELECT ISNULL(@setRecRowID, 0),
                           ISNULL(@setRecwItemSetCodeIn, ''),
                           ISNULL(@setRecwCompNo, 0),
                           ISNULL(@setRecwPeriodCodeIn, ''),
                           ISNULL(@setRecwSettleType, ''),
                           @setRecwType,
                           @setRecwAgentCodeIn,
                           @setRecwCompCodeIn,
                           @setRecwCurrCode,
                           @setRecwFxRate,
                           @setRecwAgentCodeIn01,
                           @setRecwAgentCodeIn02,
                           @setRecwAgentCodeIn03,
                           @setRecwAgentCodeIn04,
                           @setRecwAgentCodeIn05,
                           @setRecwAgentCodeIn06,
                           @setRecwAgentCodeIn07,
                           @setRecwAgentCodeIn08,
                           @setRecwAgentCodeIn09,
                           @setRecwAgentCodeIn10,
                           @setRecwIntroducerCodeIn01,
                           @setRecwIntroducerCodeIn02,
                           @setRecwIntroducerCodeIn03,
                           @setRecwIntroducerCodeIn04,
                           @setRecwIntroducerCodeIn05,
                           @setRecwRollTypeCode,
                           @setRecwCompCommRate,
                           @setRecwCommRate01,
                           @setRecwCommRate02,
                           @setRecwCommRate03,
                           @setRecwCommRate04,
                           @setRecwCommRate05,
                           @setRecwCommRate06,
                           @setRecwCommRate07,
                           @setRecwCommRate08,
                           @setRecwCommRate09,
                           @setRecwCommRate10,
                           @setRecwIntroCommRate01,
                           @setRecwIntroCommRate02,
                           @setRecwIntroCommRate03,
                           @setRecwIntroCommRate04,
                           @setRecwIntroCommRate05,
                           @setRecwStatus,
                           @setRecwUpdBy,
                           @setRecwUpdDt,
                           @setRecwEffectYearMth,
                           @setRecwExpireYearMth,
                           @setRecwLineGrp,
                           @setRecwAgentLevel01,
                           @setRecwAgentLevel02,
                           @setRecwAgentLevel03,
                           @setRecwAgentLevel04,
                           @setRecwAgentLevel05,
                           @setRecwAgentLevel06,
                           @setRecwAgentLevel07,
                           @setRecwAgentLevel08,
                           @setRecwAgentLevel09,
                           @setRecwAgentLevel10,
                           @setRecwSettleCurrCode,
                           @setRecwRemark,
                           @setRecwCageCodeIn,
                           @RowID;
                END;
                ELSE
                BEGIN
                    UPDATE dbo.PokerSettleItemSet
                    SET --RowID = isnull(@setRecRowID, 0)
                        --,wItemSetCodeIn = isnull(@setRecwItemSetCodeIn, '')
                        --,wCompNo = isnull(@setRecwCompNo, 0)
                        --,wPeriodCodeIn = isnull(@setRecwPeriodCodeIn, '')
                        --,wChipCode = isNull(@setRecwChipCode, '')
                        --,wSettleType = isnull(@setRecwSettleType, '')
                        --,wType = @setRecwType
                        --,wAgentCodeIn = @setRecwAgentCodeIn
                        CompCodeIn = @setRecwCompCodeIn,
                        --,wCurrCode = @setRecwCurrCode
                        --,wFxRate = @setRecwFxRate
                        AgentCodeIn01 = @setRecwAgentCodeIn01,
                        AgentCodeIn02 = @setRecwAgentCodeIn02,
                        AgentCodeIn03 = @setRecwAgentCodeIn03,
                        AgentCodeIn04 = @setRecwAgentCodeIn04,
                        AgentCodeIn05 = @setRecwAgentCodeIn05,
                        AgentCodeIn06 = @setRecwAgentCodeIn06,
                        AgentCodeIn07 = @setRecwAgentCodeIn07,
                        AgentCodeIn08 = @setRecwAgentCodeIn08,
                        AgentCodeIn09 = @setRecwAgentCodeIn09,
                        AgentCodeIn10 = @setRecwAgentCodeIn10,
                        IntroducerCodeIn01 = @setRecwIntroducerCodeIn01,
                        IntroducerCodeIn02 = @setRecwIntroducerCodeIn02,
                        IntroducerCodeIn03 = @setRecwIntroducerCodeIn03,
                        IntroducerCodeIn04 = @setRecwIntroducerCodeIn04,
                        IntroducerCodeIn05 = @setRecwIntroducerCodeIn05,
                        --,wRollTypeCode = @setRecwRollTypeCode
                        CompCommRate = @setRecwCompCommRate,
                        CommRate01 = @setRecwCommRate01,
                        CommRate02 = @setRecwCommRate02,
                        CommRate03 = @setRecwCommRate03,
                        CommRate04 = @setRecwCommRate04,
                        CommRate05 = @setRecwCommRate05,
                        CommRate06 = @setRecwCommRate06,
                        CommRate07 = @setRecwCommRate07,
                        CommRate08 = @setRecwCommRate08,
                        CommRate09 = @setRecwCommRate09,
                        CommRate10 = @setRecwCommRate10,
                        IntroCommRate01 = @setRecwIntroCommRate01,
                        IntroCommRate02 = @setRecwIntroCommRate02,
                        IntroCommRate03 = @setRecwIntroCommRate03,
                        IntroCommRate04 = @setRecwIntroCommRate04,
                        IntroCommRate05 = @setRecwIntroCommRate05,
                        Status = @setRecwStatus,
                        UpdBy = @setRecwUpdBy,
                        UpdDt = @setRecwUpdDt,
                        --,wEffectYearMth = @setRecwEffectYearMth
                        --,wExpireYearMth = @setRecwExpireYearMth					
                        --,wLineGrp = @setRecwLineGrp
                        AgentLevel01 = @setRecwAgentLevel01,
                        AgentLevel02 = @setRecwAgentLevel02,
                        AgentLevel03 = @setRecwAgentLevel03,
                        AgentLevel04 = @setRecwAgentLevel04,
                        AgentLevel05 = @setRecwAgentLevel05,
                        AgentLevel06 = @setRecwAgentLevel06,
                        AgentLevel07 = @setRecwAgentLevel07,
                        AgentLevel08 = @setRecwAgentLevel08,
                        AgentLevel09 = @setRecwAgentLevel09,
                        AgentLevel10 = @setRecwAgentLevel10,
                        SettleCurrCode = @setRecwSettleCurrCode,
                        Remark = @setRecwRemark
                    WHERE RowID = @setRecRowID;

                    INSERT INTO @sRtnSettleItemList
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
                        CageCodeIn,
                        OrgRowID
                    )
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
                           esis.CageCodeIn,
                           @setRecRowID
                    FROM dbo.PokerSettleItemSet AS esis
                    WHERE esis.RowID = @setRecRowID;
                END;
            END;

            -- ********************************************************************************************************************
            -- if Agent 1,2,3 introducer or some line , need to update all type, otherwise copy setting only
            SET @ridPrvRecSkip = -1;
            IF (EXISTS (SELECT * FROM #prvSettleItemTemp))
            BEGIN
                SET @ridPrvRecSkip =
                (
                    SELECT RowID FROM #prvSettleItemTemp
                );
            END;

            -----
            IF (@changeAgent = 1)
            BEGIN
                -- change Agent (need to copy to all Company) (eg. 10,15,16,18,31), 全球 Setting (no need to filter locationGrp)
                INSERT INTO #changeLstTemp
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
                WHERE RowID != @ridSkip
                      AND RowID != @ridPrvRecSkip
                      AND
                      (
                          EffectYearMth <= @NewYearMth
                          AND
                          (
                              ExpireYearMth = ''
                              OR ExpireYearMth >= @NewYearMth
                          )
                      )
                      AND AgentCodeIn = @wAgentCodeIn
                      AND Type = @wType
                      AND CurrCode = @wCurrCode;
            END;
            ELSE IF (@changeCommonSetting = 1)
            BEGIN
                -- change Common setting (need to copy to same location grp and some setting base on drinkGrp) (eg. 10,15,16,18)
                INSERT INTO #changeLstTemp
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
                WHERE RowID != @ridSkip
                      AND RowID != @ridPrvRecSkip
                      AND
                      (
                          EffectYearMth <= @NewYearMth
                          AND
                          (
                              ExpireYearMth = ''
                              OR ExpireYearMth >= @NewYearMth
                          )
                      )
                      AND AgentCodeIn = @wAgentCodeIn
                      AND Type = @wType
                      AND LineGrp = @wLineGrp
                      AND CompNo IN
                          (
                              SELECT wCompNo FROM #copyCompNoLstTemp WHERE wType = 'LOCGRP'
                          );
            END;
            ELSE IF (@copyAgentSetting = 1)
            BEGIN
                -- change Setting (need to copy setting to CompNo which include at Copy Comp List)  (eg. 10,15,16)
                INSERT INTO #changeLstTemp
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
                WHERE RowID != @ridSkip
                      AND RowID != @ridPrvRecSkip
                      AND
                      (
                          EffectYearMth <= @NewYearMth
                          AND
                          (
                              ExpireYearMth = ''
                              OR ExpireYearMth >= @NewYearMth
                          )
                      )
                      AND AgentCodeIn = @wAgentCodeIn
                      AND Type = @wType
                      AND RollTypeCode = @wRollTypeCode
                      AND
                      (
                          @sIsAllSelectModeCompNo = 'N'
                          OR
                          (
                              @sIsAllSelectModeCompNo = 'Y'
                              AND CurrCode = @wCurrCode
                          )
                      )
                      AND CompNo IN
                          (
                              SELECT wCompNo FROM #copyCompNoLstTemp WHERE wType = 'AGENT'
                          )
                      AND CurrCode = @wCurrCode;

                -- 拎要Copy既Setting時, 如果要Copy既Setting個wEffectYearMth後過Base果條, 會拎唔到, 所以再重新拎多1次, 拎最新果條
                INSERT INTO #changeLstTemp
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
                SELECT s.RowID,
                       s.ItemSetCodeIn,
                       s.CompNo,
                       s.PeriodCodeIn,
                       s.SettleType,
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
                       s.RollTypeCode,
                       s.CompCommRate,
                       s.CommRate01,
                       s.CommRate02,
                       s.CommRate03,
                       s.CommRate04,
                       s.CommRate05,
                       s.CommRate06,
                       s.CommRate07,
                       s.CommRate08,
                       s.CommRate09,
                       s.CommRate10,
                       s.IntroCommRate01,
                       s.IntroCommRate02,
                       s.IntroCommRate03,
                       s.IntroCommRate04,
                       s.IntroCommRate05,
                       s.Status,
                       s.UpdBy,
                       s.UpdDt,
                       s.EffectYearMth,
                       s.ExpireYearMth,
                       s.LineGrp,
                       s.AgentLevel01,
                       s.AgentLevel02,
                       s.AgentLevel03,
                       s.AgentLevel04,
                       s.AgentLevel05,
                       s.AgentLevel06,
                       s.AgentLevel07,
                       s.AgentLevel08,
                       s.AgentLevel09,
                       s.AgentLevel10,
                       s.CurrCode,
                       s.FxRate,
                       s.SettleCurrCode,
                       s.Remark,
                       s.CageCodeIn
                FROM dbo.PokerSettleItemSet AS s
                LEFT JOIN #changeLstTemp    AS clt
                    ON clt.AgentCodeIn = s.AgentCodeIn
                       AND clt.Type = s.Type
                       AND clt.RollTypeCode = s.RollTypeCode
                       AND clt.CurrCode = s.CurrCode
                WHERE s.RowID != @ridSkip
                      AND s.RowID != @ridPrvRecSkip
                      AND s.ExpireYearMth = ''
                      AND s.AgentCodeIn = @wAgentCodeIn
                      AND s.Type = @wType
                      AND s.RollTypeCode = @wRollTypeCode
                      AND
                      (
                          @sIsAllSelectModeCompNo = 'N'
                          OR
                          (
                              @sIsAllSelectModeCompNo = 'Y'
                              AND s.CurrCode = @wCurrCode
                          )
                      )
                      AND s.CompNo IN
                          (
                              SELECT wCompNo FROM #copyCompNoLstTemp WHERE wType = 'AGENT'
                          )
                      AND s.CurrCode = @wCurrCode
                      AND clt.AgentCodeIn IS NULL;
            END;

            --select @ridSkip, @ridPrvRecSkip
            --select * from #copyCompNoLstTemp;
            --select * from #changeLstTemp; 

            -- ********************************************************************************************************************
            IF (@changeAgent = 1 OR @changeCommonSetting = 1 OR @copyAgentSetting = 1)
            BEGIN
                DECLARE getemp_curs CURSOR FOR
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
                FROM #changeLstTemp;
                OPEN getemp_curs;
                FETCH NEXT FROM getemp_curs
                INTO @cRowID,
                     @cwItemSetCodeIn,
                     @cwCompNo,
                     @cwPeriodCodeIn,
                     @cwSettleType,
                     @cwType,
                     @cwAgentCodeIn,
                     @cwCompCodeIn,
                     @cwAgentCodeIn01,
                     @cwAgentCodeIn02,
                     @cwAgentCodeIn03,
                     @cwAgentCodeIn04,
                     @cwAgentCodeIn05,
                     @cwAgentCodeIn06,
                     @cwAgentCodeIn07,
                     @cwAgentCodeIn08,
                     @cwAgentCodeIn09,
                     @cwAgentCodeIn10,
                     @cwIntroducerCodeIn01,
                     @cwIntroducerCodeIn02,
                     @cwIntroducerCodeIn03,
                     @cwIntroducerCodeIn04,
                     @cwIntroducerCodeIn05,
                     @cwRollTypeCode,
                     @cwCompCommRate,
                     @cwCommRate01,
                     @cwCommRate02,
                     @cwCommRate03,
                     @cwCommRate04,
                     @cwCommRate05,
                     @cwCommRate06,
                     @cwCommRate07,
                     @cwCommRate08,
                     @cwCommRate09,
                     @cwCommRate10,
                     @cwIntroCommRate01,
                     @cwIntroCommRate02,
                     @cwIntroCommRate03,
                     @cwIntroCommRate04,
                     @cwIntroCommRate05,
                     @cwStatus,
                     @cwUpdBy,
                     @cwUpdDt,
                     @cwEffectYearMth,
                     @cwExpireYearMth,
                     @cwLineGrp,
                     @cwAgentLevel01,
                     @cwAgentLevel02,
                     @cwAgentLevel03,
                     @cwAgentLevel04,
                     @cwAgentLevel05,
                     @cwAgentLevel06,
                     @cwAgentLevel07,
                     @cwAgentLevel08,
                     @cwAgentLevel09,
                     @cwAgentLevel10,
                     @cwCurrCode,
                     @cwFxRate,
                     @cwSettleCurrCode,
                     @cwRemark,
                     @cwCageCodeIn;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    -- PeriodCodeIn Format ***
                    DECLARE @newCageCode  VARCHAR(50),
                            @checkYearMth VARCHAR(6),
                            @cwYearMth    VARCHAR(6),
                            @OrgYearMth   VARCHAR(6);
                    SELECT @newCageCode = mc.wCageCode
                    FROM RollsMary.dbo.mCage AS mc
                    WHERE mc.wCompNo = @cwCompNo
                          AND mc.wCageCodeIn = @cwCageCodeIn;

                    -- 原方法會update原紀錄令 ExpireYearMth > EffectYearMth, 所以更新Check是否新增record的方法
                    SET @cwYearMth = RollsMary.dbo.fnGetPeriodCodeInYearMth(@cwPeriodCodeIn, 'N', 'N');
                    SET @OrgYearMth = RollsMary.dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
                    SET @checkYearMth = CASE WHEN @cwYearMth > @OrgYearMth THEN @cwYearMth ELSE @OrgYearMth END;

                    SET @newPeriodCodeIn = SUBSTRING(@cwPeriodCodeIn, 1, CHARINDEX('_', @cwPeriodCodeIn) - 1) + N'_' + @checkYearMth + N'_' + @newCageCode;
                    --SUBSTRING(@cwPeriodCodeIn, LEN(@cwPeriodCodeIn) - CHARINDEX('_', REVERSE(@cwPeriodCodeIn)) + 2, CHARINDEX('_', REVERSE(@cwPeriodCodeIn)) - 1)
                    -----
                    IF (@cwPeriodCodeIn != @newPeriodCodeIn)
                    BEGIN
                        SET @prvExpirePeriod = @cwExpireYearMth;
                        SET @cwExpireYearMth = @prevYearMth;
                        -----
                        UPDATE dbo.PokerSettleItemSet
                        SET ExpireYearMth = @prevYearMth
                        WHERE RowID = @cRowID;
                        --- CREATE New record
                        SET @addnew = 1;
                        SET @setRecRowID = ISNULL(@cRowID, 0);
                        SET @setRecwItemSetCodeIn = ISNULL(@cwItemSetCodeIn, '');
                        SET @setRecwCompNo = ISNULL(@cwCompNo, 0);
                        SET @setRecwCageCodeIn = ISNULL(@cwCageCodeIn, '');
                        SET @setRecwPeriodCodeIn = ISNULL(@cwPeriodCodeIn, '');
                        SET @setRecwSettleType = ISNULL(@cwSettleType, '');
                        SET @setRecwType = @cwType;
                        SET @setRecwAgentCodeIn = @cwAgentCodeIn;
                        SET @setRecwCompCodeIn = @cwCompCodeIn;
                        SET @setRecwCurrCode = @cwCurrCode;
                        SET @setRecwFxRate = @cwFxRate;
                        SET @setRecwAgentCodeIn01 = @cwAgentCodeIn01;
                        SET @setRecwAgentCodeIn02 = @cwAgentCodeIn02;
                        SET @setRecwAgentCodeIn03 = @cwAgentCodeIn03;
                        SET @setRecwAgentCodeIn04 = @cwAgentCodeIn04;
                        SET @setRecwAgentCodeIn05 = @cwAgentCodeIn05;
                        SET @setRecwAgentCodeIn06 = @cwAgentCodeIn06;
                        SET @setRecwAgentCodeIn07 = @cwAgentCodeIn07;
                        SET @setRecwAgentCodeIn08 = @cwAgentCodeIn08;
                        SET @setRecwAgentCodeIn09 = @cwAgentCodeIn09;
                        SET @setRecwAgentCodeIn10 = @cwAgentCodeIn10;
                        SET @setRecwIntroducerCodeIn01 = @cwIntroducerCodeIn01;
                        SET @setRecwIntroducerCodeIn02 = @cwIntroducerCodeIn02;
                        SET @setRecwIntroducerCodeIn03 = @cwIntroducerCodeIn03;
                        SET @setRecwIntroducerCodeIn04 = @cwIntroducerCodeIn04;
                        SET @setRecwIntroducerCodeIn05 = @cwIntroducerCodeIn05;
                        SET @setRecwRollTypeCode = @cwRollTypeCode;
                        SET @setRecwCompCommRate = @cwCompCommRate;
                        SET @setRecwCommRate01 = @cwCommRate01;
                        SET @setRecwCommRate02 = @cwCommRate02;
                        SET @setRecwCommRate03 = @cwCommRate03;
                        SET @setRecwCommRate04 = @cwCommRate04;
                        SET @setRecwCommRate05 = @cwCommRate05;
                        SET @setRecwCommRate06 = @cwCommRate06;
                        SET @setRecwCommRate07 = @cwCommRate07;
                        SET @setRecwCommRate08 = @cwCommRate08;
                        SET @setRecwCommRate09 = @cwCommRate09;
                        SET @setRecwCommRate10 = @cwCommRate10;
                        SET @setRecwIntroCommRate01 = @cwIntroCommRate01;
                        SET @setRecwIntroCommRate02 = @cwIntroCommRate02;
                        SET @setRecwIntroCommRate03 = @cwIntroCommRate03;
                        SET @setRecwIntroCommRate04 = @cwIntroCommRate04;
                        SET @setRecwIntroCommRate05 = @cwIntroCommRate05;
                        SET @setRecwStatus = @cwStatus;
                        SET @setRecwUpdBy = @cwUpdBy;
                        SET @setRecwUpdDt = @cwUpdDt;
                        SET @setRecwEffectYearMth = @cwEffectYearMth;
                        SET @setRecwExpireYearMth = @cwExpireYearMth;
                        SET @setRecwLineGrp = @cwLineGrp;
                        SET @setRecwAgentLevel01 = @cwAgentLevel01;
                        SET @setRecwAgentLevel02 = @cwAgentLevel02;
                        SET @setRecwAgentLevel03 = @cwAgentLevel03;
                        SET @setRecwAgentLevel04 = @cwAgentLevel04;
                        SET @setRecwAgentLevel05 = @cwAgentLevel05;
                        SET @setRecwAgentLevel06 = @cwAgentLevel06;
                        SET @setRecwAgentLevel07 = @cwAgentLevel07;
                        SET @setRecwAgentLevel08 = @cwAgentLevel08;
                        SET @setRecwAgentLevel09 = @cwAgentLevel09;
                        SET @setRecwAgentLevel10 = @cwAgentLevel10;
                        SET @setRecwSettleCurrCode = @cwSettleCurrCode;
                        SET @setRecwRemark = @cwRemark;
                        -----
                        --EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSet', 1, @sRID OUTPUT
                        EXEC spa.GetRowID @pRowCompNo, 'eSettleItemSet', @sRID OUTPUT;
                        SET @setRecRowID = @sRID;
                        SET @setRecwItemSetCodeIn = CAST(@sRID AS VARCHAR(MAX));
                        SET @setRecwPeriodCodeIn = @newPeriodCodeIn;
                        SET @setRecwEffectYearMth = @NewYearMth;
                        SET @setRecwExpireYearMth = @prvExpirePeriod;
                    END;
                    ELSE
                    BEGIN
                        SET @addnew = 0;
                        SET @setRecRowID = ISNULL(@cRowID, 0);
                        SET @setRecwItemSetCodeIn = ISNULL(@cwItemSetCodeIn, '');
                        SET @setRecwCompNo = ISNULL(@cwCompNo, 0);
                        SET @setRecwCageCodeIn = ISNULL(@cwCageCodeIn, '');
                        SET @setRecwPeriodCodeIn = ISNULL(@cwPeriodCodeIn, '');
                        SET @setRecwSettleType = ISNULL(@cwSettleType, '');
                        SET @setRecwType = @cwType;
                        SET @setRecwAgentCodeIn = @cwAgentCodeIn;
                        SET @setRecwCompCodeIn = @cwCompCodeIn;
                        SET @setRecwCurrCode = @cwCurrCode;
                        SET @setRecwFxRate = @cwFxRate;
                        SET @setRecwAgentCodeIn01 = @cwAgentCodeIn01;
                        SET @setRecwAgentCodeIn02 = @cwAgentCodeIn02;
                        SET @setRecwAgentCodeIn03 = @cwAgentCodeIn03;
                        SET @setRecwAgentCodeIn04 = @cwAgentCodeIn04;
                        SET @setRecwAgentCodeIn05 = @cwAgentCodeIn05;
                        SET @setRecwAgentCodeIn06 = @cwAgentCodeIn06;
                        SET @setRecwAgentCodeIn07 = @cwAgentCodeIn07;
                        SET @setRecwAgentCodeIn08 = @cwAgentCodeIn08;
                        SET @setRecwAgentCodeIn09 = @cwAgentCodeIn09;
                        SET @setRecwAgentCodeIn10 = @cwAgentCodeIn10;
                        SET @setRecwIntroducerCodeIn01 = @cwIntroducerCodeIn01;
                        SET @setRecwIntroducerCodeIn02 = @cwIntroducerCodeIn02;
                        SET @setRecwIntroducerCodeIn03 = @cwIntroducerCodeIn03;
                        SET @setRecwIntroducerCodeIn04 = @cwIntroducerCodeIn04;
                        SET @setRecwIntroducerCodeIn05 = @cwIntroducerCodeIn05;
                        SET @setRecwRollTypeCode = @cwRollTypeCode;
                        SET @setRecwCompCommRate = @cwCompCommRate;
                        SET @setRecwCommRate01 = @cwCommRate01;
                        SET @setRecwCommRate02 = @cwCommRate02;
                        SET @setRecwCommRate03 = @cwCommRate03;
                        SET @setRecwCommRate04 = @cwCommRate04;
                        SET @setRecwCommRate05 = @cwCommRate05;
                        SET @setRecwCommRate06 = @cwCommRate06;
                        SET @setRecwCommRate07 = @cwCommRate07;
                        SET @setRecwCommRate08 = @cwCommRate08;
                        SET @setRecwCommRate09 = @cwCommRate09;
                        SET @setRecwCommRate10 = @cwCommRate10;
                        SET @setRecwIntroCommRate01 = @cwIntroCommRate01;
                        SET @setRecwIntroCommRate02 = @cwIntroCommRate02;
                        SET @setRecwIntroCommRate03 = @cwIntroCommRate03;
                        SET @setRecwIntroCommRate04 = @cwIntroCommRate04;
                        SET @setRecwIntroCommRate05 = @cwIntroCommRate05;
                        SET @setRecwStatus = @cwStatus;
                        SET @setRecwUpdBy = @cwUpdBy;
                        SET @setRecwUpdDt = @cwUpdDt;
                        SET @setRecwEffectYearMth = @cwEffectYearMth;
                        SET @setRecwExpireYearMth = @cwExpireYearMth;
                        SET @setRecwLineGrp = @cwLineGrp;
                        SET @setRecwAgentLevel01 = @cwAgentLevel01;
                        SET @setRecwAgentLevel02 = @cwAgentLevel02;
                        SET @setRecwAgentLevel03 = @cwAgentLevel03;
                        SET @setRecwAgentLevel04 = @cwAgentLevel04;
                        SET @setRecwAgentLevel05 = @cwAgentLevel05;
                        SET @setRecwAgentLevel06 = @cwAgentLevel06;
                        SET @setRecwAgentLevel07 = @cwAgentLevel07;
                        SET @setRecwAgentLevel08 = @cwAgentLevel08;
                        SET @setRecwAgentLevel09 = @cwAgentLevel09;
                        SET @setRecwAgentLevel10 = @cwAgentLevel10;
                        SET @setRecwSettleCurrCode = @cwSettleCurrCode;
                        SET @setRecwRemark = @cwRemark;
                    END;

                    -----
                    -- Change Agent
                    SET @cwStatus = 'O';
                    IF (@changeAgent = 1)
                    BEGIN
                        SET @setRecwAgentCodeIn01 = @wAgentCodeIn01;
                        SET @setRecwAgentCodeIn02 = @wAgentCodeIn02;
                        SET @setRecwAgentCodeIn03 = @wAgentCodeIn03;
                        SET @setRecwAgentCodeIn04 = @wAgentCodeIn04;
                        SET @setRecwAgentCodeIn05 = @wAgentCodeIn05;
                        SET @setRecwAgentCodeIn06 = @wAgentCodeIn06;
                        SET @setRecwAgentCodeIn07 = @wAgentCodeIn07;
                        SET @setRecwAgentCodeIn08 = @wAgentCodeIn08;
                        SET @setRecwAgentCodeIn09 = @wAgentCodeIn09;
                        SET @setRecwIntroducerCodeIn01 = @wIntroducerCodeIn01;
                        SET @setRecwIntroducerCodeIn02 = @wIntroducerCodeIn02;
                        SET @setRecwIntroducerCodeIn03 = @wIntroducerCodeIn03;
                        SET @setRecwIntroducerCodeIn04 = @wIntroducerCodeIn04;
                        SET @setRecwIntroducerCodeIn05 = @wIntroducerCodeIn05;
                        SET @setRecwAgentLevel01 = @wAgentLevel01;
                        SET @setRecwAgentLevel02 = @wAgentLevel02;
                        SET @setRecwAgentLevel03 = @wAgentLevel03;
                        SET @setRecwAgentLevel04 = @wAgentLevel04;
                        SET @setRecwAgentLevel05 = @wAgentLevel05;
                        SET @setRecwAgentLevel06 = @wAgentLevel06;
                        SET @setRecwAgentLevel07 = @wAgentLevel07;
                        SET @setRecwAgentLevel08 = @wAgentLevel08;
                        SET @setRecwAgentLevel09 = @wAgentLevel09;
                        SET @setRecwAgentLevel10 = @wAgentLevel10;
                    -- SET @setRecwRemark = @wRemark
                    END;
                    -----
                    -- change common setting of same location Grp
                    IF (@changeCommonSetting = 1)
                    BEGIN
                        --IF
                        --(
                        --    SELECT COUNT(*)
                        --    FROM #copyCompNoLstTemp
                        --    WHERE wType = 'DRINKGRP'
                        --          AND wCompNo = @setRecwCompNo
                        --) > 0
                        --BEGIN
                        --    SET @setRecwDrinkToCashRate = @wDrinkToCashRate;
                        --    SET @setRecwDrinkToCashRate_Share = @wDrinkToCashRate_Share;
                        --END;
                        IF
                        (
                            SELECT COUNT(*)
                            FROM #copyCompNoLstTemp
                            WHERE wType = 'LOCGRP'
                                  AND wCompNo = @setRecwCompNo
                        ) > 0
                        BEGIN
                            SET @setRecwSettleCurrCode = @wSettleCurrCode;
                        END;
                    END;
                    -----
                    -- copy agent setting
                    IF (
                           @copyAgentSetting = 1
                           AND
                           (
                               SELECT COUNT(*)
                               FROM #copyCompNoLstTemp
                               WHERE wType = 'AGENT'
                                     AND wCompNo = @setRecwCompNo
                           ) > 0
                           AND @setRecwRollTypeCode = ISNULL(@wRollTypeCode, '')
                           AND
                           (
                               @sIsAllSelectModeCompNo = 'N'
                               OR
                               (
                                   @sIsAllSelectModeCompNo = 'Y'
                                   AND @setRecwCurrCode = ISNULL(@wCurrCode, '')
                               )
                           )
                       )
                    BEGIN
                        SET @setRecwCompCommRate = @wCompCommRate;
                        SET @setRecwCommRate01 = @wCommRate01;
                        SET @setRecwCommRate02 = @wCommRate02;
                        SET @setRecwCommRate03 = @wCommRate03;
                        SET @setRecwCommRate04 = @wCommRate04;
                        SET @setRecwCommRate05 = @wCommRate05;
                        SET @setRecwCommRate06 = @wCommRate06;
                        SET @setRecwCommRate07 = @wCommRate07;
                        SET @setRecwCommRate08 = @wCommRate08;
                        SET @setRecwCommRate09 = @wCommRate09;
                        SET @setRecwCommRate10 = @wCommRate10;
                        SET @setRecwIntroCommRate01 = @wIntroCommRate01;
                        SET @setRecwIntroCommRate02 = @wIntroCommRate02;
                        SET @setRecwIntroCommRate03 = @wIntroCommRate03;
                        SET @setRecwIntroCommRate04 = @wIntroCommRate04;
                        SET @setRecwIntroCommRate05 = @wIntroCommRate05;
                        SET @setRecwStatus = @wStatus;
                        SET @setRecwRemark = @wRemark;
                    END;
                    -----
                    SET @setRecwUpdBy = @pUpdBy;
                    SET @setRecwUpdDt = @sNow;
                    -----
                    IF (@addnew = 1)
                    BEGIN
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
                            CurrCode,
                            FxRate,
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
                            Remark,
                            CageCodeIn
                        )
                        SELECT ISNULL(@setRecRowID, 0),
                               ISNULL(@setRecwItemSetCodeIn, ''),
                               ISNULL(@setRecwCompNo, 0),
                               ISNULL(@setRecwPeriodCodeIn, ''),
                               ISNULL(@setRecwSettleType, ''),
                               @setRecwType,
                               @setRecwAgentCodeIn,
                               @setRecwCompCodeIn,
                               @setRecwCurrCode,
                               @setRecwFxRate,
                               @setRecwAgentCodeIn01,
                               @setRecwAgentCodeIn02,
                               @setRecwAgentCodeIn03,
                               @setRecwAgentCodeIn04,
                               @setRecwAgentCodeIn05,
                               @setRecwAgentCodeIn06,
                               @setRecwAgentCodeIn07,
                               @setRecwAgentCodeIn08,
                               @setRecwAgentCodeIn09,
                               @setRecwAgentCodeIn10,
                               @setRecwIntroducerCodeIn01,
                               @setRecwIntroducerCodeIn02,
                               @setRecwIntroducerCodeIn03,
                               @setRecwIntroducerCodeIn04,
                               @setRecwIntroducerCodeIn05,
                               @setRecwRollTypeCode,
                               @setRecwCompCommRate,
                               @setRecwCommRate01,
                               @setRecwCommRate02,
                               @setRecwCommRate03,
                               @setRecwCommRate04,
                               @setRecwCommRate05,
                               @setRecwCommRate06,
                               @setRecwCommRate07,
                               @setRecwCommRate08,
                               @setRecwCommRate09,
                               @setRecwCommRate10,
                               @setRecwIntroCommRate01,
                               @setRecwIntroCommRate02,
                               @setRecwIntroCommRate03,
                               @setRecwIntroCommRate04,
                               @setRecwIntroCommRate05,
                               @setRecwStatus,
                               @setRecwUpdBy,
                               @setRecwUpdDt,
                               @setRecwEffectYearMth,
                               @setRecwExpireYearMth,
                               @setRecwLineGrp,
                               @setRecwAgentLevel01,
                               @setRecwAgentLevel02,
                               @setRecwAgentLevel03,
                               @setRecwAgentLevel04,
                               @setRecwAgentLevel05,
                               @setRecwAgentLevel06,
                               @setRecwAgentLevel07,
                               @setRecwAgentLevel08,
                               @setRecwAgentLevel09,
                               @setRecwAgentLevel10,
                               @setRecwSettleCurrCode,
                               @setRecwRemark,
                               @setRecwCageCodeIn;


                        -- Update #sDataSet to match the record, when Expire old record and add a new record
                        --select @cRowID, @setRecRowID
                        --select wCompNo, RowID, @setRecRowID from #sDataSet where RowID = @cRowID

                        UPDATE #sDataSet
                        SET RowID = @setRecRowID,
                            PeriodCodeIn = @setRecwPeriodCodeIn
                        WHERE RowID = @cRowID;

                        INSERT INTO @sRtnSettleItemList
                        (
                            RowID,
                            ItemSetCodeIn,
                            CompNo,
                            PeriodCodeIn,
                            SettleType,
                            Type,
                            AgentCodeIn,
                            CompCodeIn,
                            CurrCode,
                            FxRate,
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
                            Remark,
                            CageCodeIn,
                            OrgRowID
                        )
                        SELECT ISNULL(@setRecRowID, 0),
                               ISNULL(@setRecwItemSetCodeIn, ''),
                               ISNULL(@setRecwCompNo, 0),
                               ISNULL(@setRecwPeriodCodeIn, ''),
                               ISNULL(@setRecwSettleType, ''),
                               @setRecwType,
                               @setRecwAgentCodeIn,
                               @setRecwCompCodeIn,
                               @setRecwCurrCode,
                               @setRecwFxRate,
                               @setRecwAgentCodeIn01,
                               @setRecwAgentCodeIn02,
                               @setRecwAgentCodeIn03,
                               @setRecwAgentCodeIn04,
                               @setRecwAgentCodeIn05,
                               @setRecwAgentCodeIn06,
                               @setRecwAgentCodeIn07,
                               @setRecwAgentCodeIn08,
                               @setRecwAgentCodeIn09,
                               @setRecwAgentCodeIn10,
                               @setRecwIntroducerCodeIn01,
                               @setRecwIntroducerCodeIn02,
                               @setRecwIntroducerCodeIn03,
                               @setRecwIntroducerCodeIn04,
                               @setRecwIntroducerCodeIn05,
                               @setRecwRollTypeCode,
                               @setRecwCompCommRate,
                               @setRecwCommRate01,
                               @setRecwCommRate02,
                               @setRecwCommRate03,
                               @setRecwCommRate04,
                               @setRecwCommRate05,
                               @setRecwCommRate06,
                               @setRecwCommRate07,
                               @setRecwCommRate08,
                               @setRecwCommRate09,
                               @setRecwCommRate10,
                               @setRecwIntroCommRate01,
                               @setRecwIntroCommRate02,
                               @setRecwIntroCommRate03,
                               @setRecwIntroCommRate04,
                               @setRecwIntroCommRate05,
                               @setRecwStatus,
                               @setRecwUpdBy,
                               @setRecwUpdDt,
                               @setRecwEffectYearMth,
                               @setRecwExpireYearMth,
                               @setRecwLineGrp,
                               @setRecwAgentLevel01,
                               @setRecwAgentLevel02,
                               @setRecwAgentLevel03,
                               @setRecwAgentLevel04,
                               @setRecwAgentLevel05,
                               @setRecwAgentLevel06,
                               @setRecwAgentLevel07,
                               @setRecwAgentLevel08,
                               @setRecwAgentLevel09,
                               @setRecwAgentLevel10,
                               @setRecwSettleCurrCode,
                               @setRecwRemark,
                               @setRecwCageCodeIn,
                               @cRowID;

                    END;
                    ELSE
                    BEGIN
                        UPDATE dbo.PokerSettleItemSet
                        SET --RowID = isnull(@setRecRowID, 0)
                            --,wItemSetCodeIn = isnull(@setRecwItemSetCodeIn, '')
                            --,wCompNo = isnull(@setRecwCompNo, 0)
                            --,wPeriodCodeIn = isnull(@setRecwPeriodCodeIn, '')
                            --,wChipCode = isnull(@setRecwChipCode, '')
                            --,wSettleType = isnull(@setRecwSettleType, '')
                            --,wType = @setRecwType
                            --,wAgentCodeIn = @setRecwAgentCodeIn
                            CompCodeIn = @setRecwCompCodeIn,
                            --,wCurrCode = @setRecwCurrCode
                            --,wFxRate = @setRecwFxRate
                            AgentCodeIn01 = @setRecwAgentCodeIn01,
                            AgentCodeIn02 = @setRecwAgentCodeIn02,
                            AgentCodeIn03 = @setRecwAgentCodeIn03,
                            AgentCodeIn04 = @setRecwAgentCodeIn04,
                            AgentCodeIn05 = @setRecwAgentCodeIn05,
                            AgentCodeIn06 = @setRecwAgentCodeIn06,
                            AgentCodeIn07 = @setRecwAgentCodeIn07,
                            AgentCodeIn08 = @setRecwAgentCodeIn08,
                            AgentCodeIn09 = @setRecwAgentCodeIn09,
                            AgentCodeIn10 = @setRecwAgentCodeIn10,
                            IntroducerCodeIn01 = @setRecwIntroducerCodeIn01,
                            IntroducerCodeIn02 = @setRecwIntroducerCodeIn02,
                            IntroducerCodeIn03 = @setRecwIntroducerCodeIn03,
                            IntroducerCodeIn04 = @setRecwIntroducerCodeIn04,
                            IntroducerCodeIn05 = @setRecwIntroducerCodeIn05,
                            --,wRollTypeCode = @setRecwRollTypeCode
                            CompCommRate = @setRecwCompCommRate,
                            CommRate01 = @setRecwCommRate01,
                            CommRate02 = @setRecwCommRate02,
                            CommRate03 = @setRecwCommRate03,
                            CommRate04 = @setRecwCommRate04,
                            CommRate05 = @setRecwCommRate05,
                            CommRate06 = @setRecwCommRate06,
                            CommRate07 = @setRecwCommRate07,
                            CommRate08 = @setRecwCommRate08,
                            CommRate09 = @setRecwCommRate09,
                            CommRate10 = @setRecwCommRate10,
                            IntroCommRate01 = @setRecwIntroCommRate01,
                            IntroCommRate02 = @setRecwIntroCommRate02,
                            IntroCommRate03 = @setRecwIntroCommRate03,
                            IntroCommRate04 = @setRecwIntroCommRate04,
                            IntroCommRate05 = @setRecwIntroCommRate05,
                            Status = @setRecwStatus,
                            UpdBy = @setRecwUpdBy,
                            UpdDt = @setRecwUpdDt,
                            --,wEffectYearMth = @setRecwEffectYearMth
                            --,wExpireYearMth = @setRecwExpireYearMth
                            --,wLineGrp = @setRecwLineGrp
                            AgentLevel01 = @setRecwAgentLevel01,
                            AgentLevel02 = @setRecwAgentLevel02,
                            AgentLevel03 = @setRecwAgentLevel03,
                            AgentLevel04 = @setRecwAgentLevel04,
                            AgentLevel05 = @setRecwAgentLevel05,
                            AgentLevel06 = @setRecwAgentLevel06,
                            AgentLevel07 = @setRecwAgentLevel07,
                            AgentLevel08 = @setRecwAgentLevel08,
                            AgentLevel09 = @setRecwAgentLevel09,
                            AgentLevel10 = @setRecwAgentLevel10,
                            SettleCurrCode = @setRecwSettleCurrCode,
                            Remark = @setRecwRemark
                        --,wPlayType = @setRecwPlayType
                        WHERE RowID = @setRecRowID;


                        INSERT INTO @sRtnSettleItemList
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
                            CageCodeIn,
                            OrgRowID
                        )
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
                               esis.CageCodeIn,
                               @setRecRowID
                        FROM dbo.PokerSettleItemSet AS esis
                        WHERE esis.RowID = @setRecRowID;
                    END;

                    FETCH NEXT FROM getemp_curs
                    INTO @cRowID,
                         @cwItemSetCodeIn,
                         @cwCompNo,
                         @cwPeriodCodeIn,
                         @cwSettleType,
                         @cwType,
                         @cwAgentCodeIn,
                         @cwCompCodeIn,
                         @cwAgentCodeIn01,
                         @cwAgentCodeIn02,
                         @cwAgentCodeIn03,
                         @cwAgentCodeIn04,
                         @cwAgentCodeIn05,
                         @cwAgentCodeIn06,
                         @cwAgentCodeIn07,
                         @cwAgentCodeIn08,
                         @cwAgentCodeIn09,
                         @cwAgentCodeIn10,
                         @cwIntroducerCodeIn01,
                         @cwIntroducerCodeIn02,
                         @cwIntroducerCodeIn03,
                         @cwIntroducerCodeIn04,
                         @cwIntroducerCodeIn05,
                         @cwRollTypeCode,
                         @cwCompCommRate,
                         @cwCommRate01,
                         @cwCommRate02,
                         @cwCommRate03,
                         @cwCommRate04,
                         @cwCommRate05,
                         @cwCommRate06,
                         @cwCommRate07,
                         @cwCommRate08,
                         @cwCommRate09,
                         @cwCommRate10,
                         @cwIntroCommRate01,
                         @cwIntroCommRate02,
                         @cwIntroCommRate03,
                         @cwIntroCommRate04,
                         @cwIntroCommRate05,
                         @cwStatus,
                         @cwUpdBy,
                         @cwUpdDt,
                         @cwEffectYearMth,
                         @cwExpireYearMth,
                         @cwLineGrp,
                         @cwAgentLevel01,
                         @cwAgentLevel02,
                         @cwAgentLevel03,
                         @cwAgentLevel04,
                         @cwAgentLevel05,
                         @cwAgentLevel06,
                         @cwAgentLevel07,
                         @cwAgentLevel08,
                         @cwAgentLevel09,
                         @cwAgentLevel10,
                         @cwCurrCode,
                         @cwFxRate,
                         @cwSettleCurrCode,
                         @cwRemark,
                         @cwCageCodeIn;
                END;
                -----
                CLOSE getemp_curs;
                DEALLOCATE getemp_curs;

                --select * from #copyCompNoLstTemp;		
                -----------------------------------------------------------------------------------
                IF (@changeAgent = 1)
                BEGIN
                    SET @lvlprevYearMth = SUBSTRING(CONVERT(NVARCHAR, (DATEADD(MONTH, -1, CONVERT(DATETIME, (SUBSTRING(@NewYearMth, 1, 6) + '01')))), 112), 1, 6);

                    -----------------------------------------------------
                    -- For Old Record
                    INSERT INTO #oldLevelRecTemp
                    (
                        RowID,
                        wAgentCodeIn,
                        wLvlAgentCodeIn,
                        wAgentLevel,
                        wType,
                        wEffectYearMth,
                        wExpireYearMth,
                        wIsShareGrp,
                        wShareLevel
                    )
                    SELECT RowID,
                           AgentCodeIn,
                           LvlAgentCodeIn,
                           AgentLevel,
                           Type,
                           EffectYearMth,
                           ExpireYearMth,
                           IsShareGrp,
                           ShareLevel
                    FROM dbo.PokerSettleItemSetLevel
                    WHERE AgentCodeIn = @wAgentCodeIn
                          AND
                          (
                              EffectYearMth <= @NewYearMth
                              AND
                              (
                                  ExpireYearMth = ''
                                  OR ExpireYearMth >= @NewYearMth
                              )
                          );
                    -----
                    DECLARE temp_curs CURSOR FOR
                    SELECT RowID,
                           wAgentCodeIn,
                           wLvlAgentCodeIn,
                           wAgentLevel,
                           wType,
                           wEffectYearMth,
                           wExpireYearMth,
                           wIsShareGrp,
                           wShareLevel
                    FROM #oldLevelRecTemp;

                    OPEN temp_curs;
                    FETCH NEXT FROM temp_curs
                    INTO @recRowID,
                         @recwAgentCodeIn,
                         @recwLvlAgentCodeIn,
                         @recwAgentLevel,
                         @recwType,
                         @recwEffectYearMth,
                         @recwExpireYearMth,
                         @recwIsShareGrp,
                         @recwShareLevel;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        IF (@recwEffectYearMth = @NewYearMth)
                        BEGIN
                            DELETE FROM dbo.PokerSettleItemSetLevel
                            WHERE RowID = @recRowID;
                        END;
                        ELSE
                        BEGIN
                            UPDATE dbo.PokerSettleItemSetLevel
                            SET ExpireYearMth = @lvlprevYearMth
                            WHERE RowID = @recRowID;
                        END;
                        -----
                        FETCH NEXT FROM temp_curs
                        INTO @recRowID,
                             @recwAgentCodeIn,
                             @recwLvlAgentCodeIn,
                             @recwAgentLevel,
                             @recwType,
                             @recwEffectYearMth,
                             @recwExpireYearMth,
                             @recwIsShareGrp,
                             @recwShareLevel;
                    END;
                    CLOSE temp_curs;
                    DEALLOCATE temp_curs;

                    -----------------------------------------------------
                    -- For New Record
                    DECLARE @j INT = 0;
                    SET @curLevel = 0;
                    SET @level = 0;
                    -----
                    WHILE @j <= 14
                    BEGIN
                        SET @j = @j + 1;
                        SET @curLevel = @curLevel + 1;
                        SET @type = N'AGENT';

                        -----
                        IF (@j = 1)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn01;
                            SET @agentLevel = @wAgentLevel01;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel01 IS NULL) THEN @level + 1 ELSE @wAgentLevel01 END);
                        END;
                        -----
                        IF (@j = 2)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn02;
                            SET @agentLevel = @wAgentLevel02;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel02 IS NULL) THEN @level + 1 ELSE @wAgentLevel02 END);
                        END;
                        -----
                        IF (@j = 3)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn03;
                            SET @agentLevel = @wAgentLevel03;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel03 IS NULL) THEN @level + 1 ELSE @wAgentLevel03 END);
                        END;
                        -----
                        IF (@j = 4)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn04;
                            SET @agentLevel = @wAgentLevel04;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel04 IS NULL) THEN @level + 1 ELSE @wAgentLevel04 END);
                        END;
                        -----
                        IF (@j = 5)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn05;
                            SET @agentLevel = @wAgentLevel05;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel05 IS NULL) THEN @level + 1 ELSE @wAgentLevel05 END);
                        END;
                        -----
                        IF (@j = 6)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn06;
                            SET @agentLevel = @wAgentLevel06;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel06 IS NULL) THEN @level + 1 ELSE @wAgentLevel06 END);
                        END;
                        -----
                        IF (@j = 7)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn07;
                            SET @agentLevel = @wAgentLevel07;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel07 IS NULL) THEN @level + 1 ELSE @wAgentLevel07 END);
                        END;
                        -----
                        IF (@j = 8)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn08;
                            SET @agentLevel = @wAgentLevel08;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel08 IS NULL) THEN @level + 1 ELSE @wAgentLevel08 END);
                        END;
                        -----
                        IF (@j = 9)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn09;
                            SET @agentLevel = @wAgentLevel09;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel09 IS NULL) THEN @level + 1 ELSE @wAgentLevel09 END);
                        END;
                        -----
                        IF (@j = 10)
                        BEGIN
                            SET @lvlAgentCodeIn = @wAgentCodeIn10;
                            SET @agentLevel = @wAgentLevel10;
                            IF (@lvlAgentCodeIn != '')
                                SET @level = (CASE WHEN (@wAgentLevel10 IS NULL) THEN @level + 1 ELSE @wAgentLevel10 END);
                        END;
                        -----
                        IF (@j = 11)
                        BEGIN
                            SET @lvlAgentCodeIn = @wIntroducerCodeIn01;
                            SET @level = 99;
                            SET @agentLevel = 99;
                            SET @type = N'INTRO1';
                        END;
                        -----
                        IF (@j = 12)
                        BEGIN
                            SET @lvlAgentCodeIn = @wIntroducerCodeIn02;
                            SET @level = 99;
                            SET @agentLevel = 99;
                            SET @type = N'INTRO2';
                        END;
                        -----
                        IF (@j = 13)
                        BEGIN
                            SET @lvlAgentCodeIn = @wIntroducerCodeIn03;
                            SET @level = 99;
                            SET @agentLevel = 99;
                            SET @type = N'INTRO3';
                        END;
                        -----
                        IF (@j = 14)
                        BEGIN
                            SET @lvlAgentCodeIn = @wIntroducerCodeIn04;
                            SET @level = 99;
                            SET @agentLevel = 99;
                            SET @type = N'INTRO4';
                        END;
                        -----
                        IF (@j = 15)
                        BEGIN
                            SET @lvlAgentCodeIn = @wIntroducerCodeIn05;
                            SET @level = 99;
                            SET @agentLevel = 99;
                            SET @type = N'INTRO5';
                        END;

                        --select @j, @curLevel, @level, @type, @lvlAgentCodeIn;
                        -----------------------------------
                        IF (@lvlAgentCodeIn != '')
                        BEGIN
                            SELECT TOP 1
                                   @rowwAgentCodeIn      = wAgentCodeIn,
                                   @rowwIsShareGrp       = wIsShareGrp,
                                   @rowwShareLevel       = wShareLevel,
                                   @rowwUpLvlAgentCodeIn = wUpLvlAgentCodeIn
                            FROM RollsMary.dbo.mAgent
                            WHERE wAgentCodeIn = @lvlAgentCodeIn;

                            -- add upper level if it is share group level
                            IF (@curLevel != @level AND @level != 99 AND @agentLevel IS NOT NULL)
                            BEGIN
                                SELECT TOP 1
                                       @upLvRecwAgentCodeIn = wAgentCodeIn,
                                       @upLvRecwIsShareGrp  = wIsShareGrp,
                                       @upLvRecwAgentLevel  = wAgentLevel,
                                       @upLvRecwShareLevel  = wShareLevel
                                FROM RollsMary.dbo.mAgent
                                WHERE wAgentCodeIn = @rowwUpLvlAgentCodeIn;
                                -----
                                IF (
                                       EXISTS
                                (
                                    SELECT TOP 1
                                           *
                                    FROM RollsMary.dbo.mAgent
                                    WHERE wAgentCodeIn = @rowwUpLvlAgentCodeIn
                                )
                                       AND @upLvRecwIsShareGrp = 'Y'
                                   )
                                BEGIN
                                    --EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', 1, @sLvlRID OUTPUT
                                    EXEC spa.GetRowID @pRowCompNo, 'PokerSettleItemSetLevel', @sLvlRID OUTPUT;
                                    INSERT INTO dbo.PokerSettleItemSetLevel
                                    (
                                        RowID,
                                        AgentCodeIn,
                                        LvlAgentCodeIn,
                                        AgentLevel,
                                        EffectYearMth,
                                        ExpireYearMth,
                                        IsShareGrp,
                                        ShareLevel,
                                        Type
                                    )
                                    SELECT @sLvlRID,
                                           @wAgentCodeIn,
                                           @upLvRecwAgentCodeIn,
                                           CAST(@upLvRecwAgentLevel AS INT),
                                           @NewYearMth,
                                           '',
                                           @upLvRecwIsShareGrp,
                                           @upLvRecwShareLevel,
                                           @type;
                                END;
                                SET @curLevel = @level;
                            END;

                            -- add Current level
                            --EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', 1, @sLvlRID OUTPUT
                            EXEC spa.GetRowID @pRowCompNo, 'PokerSettleItemSetLevel', @sLvlRID OUTPUT;
                            INSERT INTO dbo.PokerSettleItemSetLevel
                            (
                                RowID,
                                AgentCodeIn,
                                LvlAgentCodeIn,
                                AgentLevel,
                                EffectYearMth,
                                ExpireYearMth,
                                IsShareGrp,
                                ShareLevel,
                                Type
                            )
                            SELECT @sLvlRID,
                                   @wAgentCodeIn,
                                   @lvlAgentCodeIn,
                                   CAST(@level AS INT),
                                   @NewYearMth,
                                   '',
                                   @rowwIsShareGrp,
                                   @rowwShareLevel,
                                   @type;
                        END;
                    END;
                END;
            END;
            -----
            DECLARE @vXML     XML,
                    @dYearMth AS VARCHAR(6);

            IF @pActionType IN ( 'I', 'U', 'D' )
            BEGIN
                SELECT @dYearMth = RollsMary.dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');

                --EXEC spa.SetSettleTranGenUpdate
                --(
                /*
				@pAgentCodeIn	varchar(14),
				@pYearMth		varchar(6),
				@pCompNo		int,
				@pMainCompNo    int,
				@pErrCode		int = 0 OUTPUT,
				@pErrMsg		nvarchar(200) OUTPUT
				*/
                --)
                SELECT @vXML =
                (
                    SELECT @wAgentCodeIn AS pAgentCodeIn,
                           @dYearMth     AS pYearMth,
                           @wCompNo      AS pCompNo,
                           @pMainCompNo  AS pMainCompNo
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                --EXEC spa.SetQueProcs 'SETTLEGENUPDATE',
                --                     @vXML,
                --                     @pErrCode OUTPUT,
                --                     @pErrMsg OUTPUT;

                IF @pErrCode <> 0
                    RAISERROR(@pErrMsg, 16, 1);
            END;

            -----		
            COMMIT;
            --ROLLBACK TRAN
            SET @pErrCode = 0;
            SET @pErrMsg = 'OK';


            --DELETE FROM #sDataSet WHERE RowID = (SELECT TOP 1 RowID FROM #sDataSet)
            DELETE TOP (1)
            FROM #sDataSet;
            SET @sLoopStart = @sLoopStart + 1;
        END;

        -- Return RowID affected
        --SELECT RowID = RowID FROM #sDataSet;
        SELECT *
        FROM @sRtnSettleItemList AS srsil;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

        SELECT @sErrorNum          = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate             = XACT_STATE(),
               @sProcedureName     = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        SELECT ERROR_LINE() AS ErrorLine;
        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;

        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
							   'DB',
                               'ERROR',
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#settleItemTemp') IS NOT NULL
        DROP TABLE #settleItemTemp;
    IF OBJECT_ID('tempdb..#prvSettleItemTemp') IS NOT NULL
        DROP TABLE #prvSettleItemTemp;
    IF OBJECT_ID('tempdb..#compLineGrpRecTemp') IS NOT NULL
        DROP TABLE #compLineGrpRecTemp;
    IF OBJECT_ID('tempdb..#oldLevelRecTemp') IS NOT NULL
        DROP TABLE #oldLevelRecTemp;
    IF OBJECT_ID('tempdb..#copyCompNoLstTemp') IS NOT NULL
        DROP TABLE #copyCompNoLstTemp;
    IF OBJECT_ID('tempdb..#changeLstTemp') IS NOT NULL
        DROP TABLE #changeLstTemp;
    IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
        DROP TABLE #sDataSet;

END;


GO
