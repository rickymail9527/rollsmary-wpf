SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditApplication]
(@pRowID AS BIGINT,
 @pUUID AS VARCHAR(30))
AS
BEGIN
    SET NOCOUNT ON;

  --  DECLARE @sRtn TABLE
  --  (
  --      CreditApplicationRid BIGINT,
  --      CreditTranRID        BIGINT,
  --      RefNo                VARCHAR(30),
  --      AgentCodeIn          VARCHAR(14),
  --      RecStatus            CHAR(1),
  --      CreditType           VARCHAR(10),
  --      EffectiveDate        DATE,
  --      CreditExpiryDate     DATE,
  --      AppliedAmt           NUMERIC(18, 4),
  --      CurrCode             VARCHAR(3),
  --      AppliedReason        NVARCHAR(MAX),
  --      ExaminedReason       NVARCHAR(MAX),
  --      ExaminedDt           DATETIME2(7),
  --      ExaminedBy           BIGINT,
		--CrtADAccount		 VARCHAR(40),
  --      UpdDt                DATETIME2(7),
  --      UpdBy                BIGINT,
  --      ApplicantUsrId       VARCHAR(15),
  --      ApplicantCName       NVARCHAR(30),
  --      ApplicantADAccount   VARCHAR(40),
  --      ExaminedByUsrId      VARCHAR(15),
  --      ExaminedByCName      NVARCHAR(30),
  --      ExaminedByADAccount  VARCHAR(40),
		--CageByUsrId			 VARCHAR(15),
  --      CageByCName			 NVARCHAR(30),
		--CageRemark			 NVARCHAR(MAX),
  --      CreditAmt            NUMERIC(18, 4),
  --      CreditPresetAmt      NUMERIC(18, 4),
  --      SumTTLOutstanding    NUMERIC(18, 4),
  --      LoyaltyRating        VARCHAR(10),
  --      LoyaltyRatingStr     NVARCHAR(500),
  --      LoyaltyRatingTitle   NVARCHAR(50),
  --      ColorCode            VARCHAR(20),
  --      StatusStr            NVARCHAR(5),
  --      TtlRolling           NUMERIC(18, 4)
  --  );
  --  SELECT *
  --  FROM @sRtn AS sr;

    DECLARE @sAgentCodeIn       VARCHAR(14)    = '',
            @sCreditAmt         NUMERIC(18, 4) = 0,
            @sCreditPresetAmt   NUMERIC(18, 4) = 0,
            @sSumTTLOutstanding NUMERIC(18, 4) = 0,
            @sTtlRolling        NUMERIC(18, 4) = 0,
            @sAgentIdentity     VARCHAR(20)    = '', 
			@sUUID				VARCHAR(30) = ISNULL(@pUUID, '');

    DECLARE @sCurYearMth  VARCHAR(6),
            @sCount       INT       = 0,
            @sAgentLvl    INT,
            @sGrpAgentLvl INT,
            @sNow         DATETIME2 = dbo.fnUTC8Now();

	DECLARE @tmpCreditApplicationResult TABLE (
		[RowID] [BIGINT] NOT NULL,
		[CreditTranRID] [BIGINT] NULL,
		[RefNo] [VARCHAR](30) NOT NULL,
		[CreatedBy] [BIGINT] NOT NULL,
		[AppliedBy] [BIGINT] NULL,
		[AgentCodeIn] [VARCHAR](14) NOT NULL,
		[RecStatus] [CHAR](1) NOT NULL,
		[CreditType] [VARCHAR](10) NOT NULL,
		[CreditExpiryDate] [DATE] NULL,
		[AppliedAmt] [NUMERIC](18, 4) NOT NULL,
		[CurrCode] [VARCHAR](3) NOT NULL,
		[AppliedReason] [NVARCHAR](MAX) NOT NULL,
		[ExaminedReason] [NVARCHAR](MAX) NULL,
		[ExaminedDt] [DATETIME2](7) NULL,
		[ExaminedBy] [BIGINT] NULL,
		[CageRemark] [NVARCHAR](MAX) NULL,
		[CageBy] [BIGINT] NULL,
		[UpdDt] [DATETIME2](7) NOT NULL,
		[UpdBy] [BIGINT] NOT NULL
	);

	IF @sUUID = ''
	BEGIN
		INSERT INTO
			@tmpCreditApplicationResult
		SELECT
			[RowID],
			[CreditTranRID],
			[RefNo],
			[CreatedBy],
			[AppliedBy],
			[AgentCodeIn],
			[RecStatus],
			[CreditType],
			--[EffectiveDate],
			[CreditExpiryDate],
			[AppliedAmt],
			[CurrCode],
			[AppliedReason],
			[ExaminedReason],
			[ExaminedDt],
			[ExaminedBy],
			[CageRemark],
			[CageBy],
			[UpdDt],
			[UpdBy]
		FROM
			dbo.CreditApplication
		WHERE 
			RowID = @pRowID;
	END
	ELSE
	BEGIN
		INSERT INTO
			@tmpCreditApplicationResult
		SELECT
			[CreditApplicationRID],
			[CreditTranRID],
			[RefNo],
			[CreatedBy],
			[AppliedBy],
			[AgentCodeIn],
			[RecStatus],
			[CreditType],
			--[EffectiveDate],
			[CreditExpiryDate],
			[AppliedAmt],
			[CurrCode],
			[AppliedReason],
			[ExaminedReason],
			[ExaminedDt],
			[ExaminedBy],
			[CageRemark],
			[CageBy],
			[UpdDt],
			[UpdBy]
		FROM
			dbo.CreditApplicationActionLog
		WHERE
			UUID = @sUUID;
	END

	SELECT @sAgentCodeIn = AgentCodeIn
		FROM @tmpCreditApplicationResult;


    SELECT @sAgentIdentity = fgai.wAgentIdentity
    FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS fgai;

    --Get ShowType, YearMth
    -- Why year end, it is for display, user ask for display whole year, but better have a flag in #tmpShowYear, to indicate that those yearmoth dun need any calculation
    DECLARE @LastDate DATE = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1);
    DECLARE @StartDate DATE;
    SELECT @StartDate = wCreateDate
    FROM RollsMary.dbo.mAgent
    WHERE wAgentCodeIn = @sAgentCodeIn;

    CREATE TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData
    (
        wAgentCodeIn               VARCHAR(14),
        wAgentCode                 NVARCHAR(40),
        wAgentCode_Display         NVARCHAR(60),
        wCName                     NVARCHAR(60),
        wAgentLevel                INT,
        wIsDirectCreditAcc         CHAR(1),
        wUpLvlAgentCodeIn          VARCHAR(14),
        wUpLvlAgentCode_Display    NVARCHAR(60),
        wUpLvlCName                NVARCHAR(60),
        wURemark                   VARCHAR(20),
        wCreditAmt                 NUMERIC(18, 4) NOT NULL,
        wCapitalAmt                NUMERIC(18, 4) NOT NULL,
        wMthInterestAmt            NUMERIC(18, 4) NOT NULL,
        wCreditCapitalAmt          NUMERIC(18, 4) NOT NULL,
        wCashLoanAmt               NUMERIC(18, 4) NOT NULL,
        wMasterCasinoCreditAmt     NUMERIC(18, 4) NOT NULL,
        wEXPCreditAmt              NUMERIC(18, 4) NOT NULL,
        wTTLEXPCreditAmt           NUMERIC(18, 4) NOT NULL,
        wCreditAmtYellow           NUMERIC(18, 4) NOT NULL,
        wCreditAmtForeign          NUMERIC(18, 4) NOT NULL,
        wPokerCreditAmt            NUMERIC(18, 4) NOT NULL,
        wFreezeAmt                 NUMERIC(18, 4) NOT NULL,
        wTTLFreezeAmt              NUMERIC(18, 4) NOT NULL,
        --凍M(自己)
        wIOUFreezeAmt              NUMERIC(18, 4) NOT NULL,
        wIOUFreezeAmt_OD           NUMERIC(18, 4) NOT NULL,
        --凍M(下線)
        wTTLIOUFreezeAmt           NUMERIC(18, 4) NOT NULL,
        wTTLIOUFreezeAmt_OD        NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸
        wOutstanding_CAP           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH           NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT        NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO           NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH            NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y             NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F             NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_loan        NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_Store       NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_NSettle     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER         NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 未過期
        wOutstanding_CAP_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_N      NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_N         NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_N          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N           NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_N_loan      NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_N       NUMERIC(18, 4) NOT NULL,
        --個人 未扣凍M 借貸 -- 已過期
        wOutstanding_CAP_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MTH_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_MASTER_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_CREDIT_OD     NUMERIC(18, 4) NOT NULL,
        wOutstanding_IOU_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CIO_OD        NUMERIC(18, 4) NOT NULL,
        wOutstanding_CH_OD         NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_Y_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD          NUMERIC(18, 4) NOT NULL,
        wOutstanding_F_OD_loan     NUMERIC(18, 4) NOT NULL,
        wOutstanding_POKER_OD      NUMERIC(18, 4) NOT NULL,
        --------------------------------------------	--------------------------

        --連下線 總 借貸
        wTTLOutstanding_CAP        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH         NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F          NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_loan     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_Store    NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_NSettle  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER      NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 未過期
        wTTLOutstanding_CAP_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_N   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_N      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_N       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N        NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_N_loan   NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_N    NUMERIC(18, 4) NOT NULL,
        --連下線 總 借貸 -- 已過期
        wTTLOutstanding_CAP_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MTH_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_MASTER_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CREDIT_OD  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_IOU_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CIO_OD     NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_CH_OD      NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_Y_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD       NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_F_OD_loan  NUMERIC(18, 4) NOT NULL,
        wTTLOutstanding_POKER_OD   NUMERIC(18, 4) NOT NULL,
        ----------------------------------------------------------------------

        --連下線 已扣凍M 借貸
        wRealOutstanding_CAP       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH        NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F         NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER     NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 未過期
        wRealOutstanding_CAP_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_N  NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_N     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_N      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_N       NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_N   NUMERIC(18, 4) NOT NULL,
        --連下線 已扣凍M 借貸 -- 已過期
        wRealOutstanding_CAP_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MTH_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_MASTER_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CREDIT_OD NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_IOU_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CIO_OD    NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_CH_OD     NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_Y_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_F_OD      NUMERIC(18, 4) NOT NULL,
        wRealOutstanding_POKER_OD  NUMERIC(18, 4) NOT NULL,
        --------------------------------------------------------------------

        --罰息
        wIOUPenalty                NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_Y              NUMERIC(18, 4) NOT NULL,
        wIOUPenalty_F              NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty             NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_Y           NUMERIC(18, 4) NOT NULL,
        wTTLIOUPenalty_F           NUMERIC(18, 4) NOT NULL,

	　　wIOUPenalty_CH				NUMERIC(18,4),
	　　wTTLIOUPenalty_CH			NUMERIC(18,4),
	　　wIOUPenalty_CH_ExpiryDate DATE,
        wDnLvlAgentCodeIn          VARCHAR(14)
    );

    CREATE INDEX ResultData_idx
    ON #GetAgentSummaryCredit_UpLvl_V3_ResultData (
                                                      wAgentCodeIn ASC,
                                                      wAgentLevel ASC
                                                  );

    DECLARE @sStausColorLst TABLE
    (
        RecStatus CHAR(1),
        ColorCode VARCHAR(20),
        Title     NVARCHAR(5)
    );

    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wYearMth        VARCHAR(6),
        PRIMARY KEY (
                        wAgentCodeIn,
                        wLvlAgentCodeIn,
                        wYearMth
                    )
    );

    --Get Currency Rate------------------------------------------------------
    CREATE TABLE #sTmpCurrRate
    (
        wCurrCode       VARCHAR(3),
        wYearMth        VARCHAR(6),
        wFxRate         DECIMAL(18, 6),
        wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (
                        wCurrCode,
                        wYearMth
                    )
    );

    CREATE TABLE #tmpShowYear
    (
        wRowID   INT,
        wYearMth VARCHAR(6)
    );

    /*********************************************************************************************************************************************/

    WITH cteDateRange AS
    (
        SELECT 0          AS RowID,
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

    INSERT INTO #sTmpCurrRate
    SELECT DF.wCurrCode,
           DF.wYearMth,
           CU.wFxRate,
           DF.DefaultFxRate
    FROM
    (
        SELECT DISTINCT
               SY.wYearMth,
               CP1.wCurrCode,
               CP1.wToCurrCode,
               ISNULL(CP1.wFxRate, 1) AS DefaultFxRate
        FROM RollsMary.dbo.mCurrencyPeriod AS CP1,
             #tmpShowYear AS SY
        WHERE CP1.wToCurrCode = 'HKD'
              AND CP1.wType = 'DEFAULT'
    ) AS DF
    LEFT JOIN
    (
        SELECT wYearMth,
               wCurrCode,
               wToCurrCode,
               wFxRate
        FROM RollsMary.dbo.mCurrencyPeriod
        WHERE wToCurrCode = 'HKD'
              AND wType = 'MONTH'
    ) AS CU
        ON DF.wYearMth = CU.wYearMth
           AND DF.wCurrCode = CU.wCurrCode;

    -- Get 下線
    BEGIN
        DECLARE @CountMth INT;
        SELECT @CountMth = COUNT(*)
        FROM #tmpShowYear;

        WHILE (@sCount <= @CountMth - 1)
        BEGIN
            SELECT @sCurYearMth = wYearMth
            FROM #tmpShowYear
            WHERE wRowID = @sCount;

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
                FROM RollsMary.dbo.mAgentLevel AS mal
                WHERE mal.wEffectYearMth <= @sCurYearMth
                      AND
                      (
                          mal.wExpireYearMth = ''
                          OR mal.wExpireYearMth >= @sCurYearMth
                      )
                      AND mal.wLvlAgentCodeIn = @sAgentCodeIn
                --AND
                --(
                --    @pShowSubLevel = 'Y'
                --    OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn
                --)
                GROUP BY mal.wAgentCodeIn,
                         mal.wLvlAgentCodeIn;
            END;
            SET @sCount += 1;
        END;
    END;

    INSERT INTO @sStausColorLst
    (
        RecStatus,
        ColorCode,
        Title
    )
    VALUES
	('W', '#FFCF61', N'待檢視'),
    ('P', '#E59393', N'申請中'),
    ('A', '#55B85D', N'已批核'),
    ('R', '#000000', N'已拒絕'),
    ('C', '#000000', N'已取消'),
    ('M', '#55B85D', N'賬房完成'),
    ('T', '#9B9B9B', N'賬房取消');

    -- Credit
    BEGIN
        SELECT @sCreditAmt       = SUM(ect.wCreditAmt * currList.wFxRate),
               @sCreditPresetAmt = SUM(ect.wCreditPresetAmt * currList.wFxRate)
        FROM RollsMary.dbo.eCreditTran                                AS ect
        INNER JOIN RollsMary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS currList
            ON ect.wCurrCode = currList.wCurrCode
        WHERE ect.wAgentCodeIn = @sAgentCodeIn
              AND ect.wStatus = 'O';

        INSERT INTO #GetAgentSummaryCredit_UpLvl_V3_ResultData
        EXEC RollsMary.spq.GetAgentSummaryCredit_UpLvl_V3 @sAgentCodeIn,
                                                          'N',
                                                          'A',
                                                          'HKD';

        SELECT @sSumTTLOutstanding
            = (gasculvrd.wTTLOutstanding_CAP_N + gasculvrd.wTTLOutstanding_MTH_N + gasculvrd.wTTLOutstanding_MASTER_N + gasculvrd.wTTLOutstanding_CREDIT_N + gasculvrd.wTTLOutstanding_IOU_N
               + gasculvrd.wTTLOutstanding_CIO_N + gasculvrd.wTTLOutstanding_CH_N + gasculvrd.wTTLOutstanding_Y_N + gasculvrd.wTTLOutstanding_F_N
              )
              + (gasculvrd.wTTLOutstanding_CAP_OD + gasculvrd.wTTLOutstanding_MTH_OD + gasculvrd.wTTLOutstanding_MASTER_OD + gasculvrd.wTTLOutstanding_CREDIT_OD + gasculvrd.wTTLOutstanding_IOU_OD
                 + gasculvrd.wTTLOutstanding_CIO_OD + gasculvrd.wTTLOutstanding_CH_OD + gasculvrd.wTTLOutstanding_Y_OD + gasculvrd.wTTLOutstanding_F_OD
                )
        FROM #GetAgentSummaryCredit_UpLvl_V3_ResultData AS gasculvrd;
    END;

    -- Rolling
    BEGIN;
        WITH cteOperate AS
        (
            SELECT SUM(eotd.wRolling * (eotd.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotd.wCustFxRate / eotd.wCustFxRateDiv))) AS OperateHKD
            FROM RollsMary.opt.eOPTranDtlSection   AS eotd --20170613 R#32953 [Rollsmary] Report operate rolling use new table instead of eOperateTranDtl 
            INNER JOIN RollsMary.dbo.mSettlePeriod AS msp
                ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
            INNER JOIN #sTmpGrpLevelList           AS ULL
                ON ULL.wAgentCodeIn = eotd.wIntroducer
                   AND (msp.wYear + msp.wMonth) = ULL.wYearMth
            LEFT JOIN #sTmpCurrRate                AS curr
                ON eotd.wCustCurrCode = curr.wCurrCode
                   AND curr.wYearMth = (msp.wYear + msp.wMonth)
            WHERE eotd.wStatusPlace = 2
                  AND eotd.wStatusOperate = 11
                  AND eotd.wRolling <> 0
        ),
             cteRollingABF AS
        (
            SELECT SUM(mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD) AS RollingHKD
            FROM RollsMary.dbo.mAgentBalRollingMonth AS mabrm
            INNER JOIN #sTmpGrpLevelList             AS GLL
                ON mabrm.wAgentCodeIn = GLL.wAgentCodeIn
                   AND mabrm.wYearMth = GLL.wYearMth
        )
        SELECT @sTtlRolling = cteRollingABF.RollingHKD + cteOperate.OperateHKD
        FROM cteRollingABF,
             cteOperate;
    END;

    WITH cteAgentMD AS
    (
        SELECT eami.AgentCodeIn   AS AgentCodeIn,
               eami.LoyaltyRating AS LoyaltyRating,
               lui.RecDesc         AS LoyaltyRatingStr,
               lui.Title           AS LoyaltyRatingTitle
        FROM dbo.AgentMDInfo AS eami
        LEFT JOIN dbo.LookUpItem        AS lui
            ON lui.RecCode = eami.LoyaltyRating
               AND lui.RecType = CASE
                                     WHEN @sAgentIdentity LIKE '%AGENT%' THEN 'MD_AGENT_LOYALTY_RATING_AGENT'
                                     WHEN @sAgentIdentity LIKE '%SHARE%' THEN 'MD_AGENT_LOYALTY_RATING_SHARE'
                                     ELSE ''
                                 END
        WHERE eami.AgentCodeIn = @sAgentCodeIn
    )
    SELECT ca.RowID                       AS CreditApplicationRid,
           ca.CreditTranRID,
           ca.RefNo,
           ca.AgentCodeIn,
           ca.RecStatus,
           ca.CreditType,
           --ca.EffectiveDate,
           ca.CreditExpiryDate,
           ca.AppliedAmt,
           ca.CurrCode,
           ca.AppliedReason,
           ca.ExaminedReason,
           ca.ExaminedDt,
           ca.ExaminedBy,
		   ISNULL(crtUsr.wADAccount, '') AS CrtADAccount,
           ca.UpdDt,
           ca.UpdBy,
           ISNULL(applUsr.wUsrId, '')     AS ApplicantUsrId,
           ISNULL(applUsr.wCName, '')     AS ApplicantCName,
           ISNULL(applUsr.wADAccount, '') AS ApplicantADAccount,
           ISNULL(examUsr.wUsrId, '')     AS ExaminedByUsrId,
           ISNULL(examUsr.wCName, '')     AS ExaminedByCName,
           ISNULL(examUsr.wADAccount, '') AS ExaminedByADAccount,
		   ISNULL(cageUsr.wUsrId, '')     AS CageByUsrId,
           ISNULL(cageUsr.wCName, '')     AS CageByCName,
		   ca.CageRemark,
           @sCreditAmt                    AS CreditAmt,
           @sCreditPresetAmt              AS CreditPresetAmt,
           @sSumTTLOutstanding            AS SumTTLOutstanding,
           eami.LoyaltyRating,
           eami.LoyaltyRatingStr,
           eami.LoyaltyRatingTitle,
           sscl.ColorCode,
           sscl.Title                     AS StatusStr,
           @sTtlRolling                   AS TtlRolling
    FROM @tmpCreditApplicationResult   AS ca
    INNER JOIN @sStausColorLst   AS sscl
        ON sscl.RecStatus = ca.RecStatus
	LEFT JOIN RollsMary.dbo.mUsr AS crtUsr
        ON crtUsr.RowID = ca.CreatedBy
    LEFT JOIN RollsMary.dbo.mUsr AS applUsr
        ON applUsr.RowID = ca.AppliedBy
    LEFT JOIN RollsMary.dbo.mUsr AS examUsr
        ON examUsr.RowID = ca.ExaminedBy
	LEFT JOIN RollsMary.dbo.mUsr AS cageUsr
        ON cageUsr.RowID = ca.CageBy
    LEFT JOIN cteAgentMD         AS eami
        ON eami.AgentCodeIn = ca.AgentCodeIn;


    IF OBJECT_ID('tempdb..#GetAgentSummaryCredit_UpLvl_V3_ResultData') IS NOT NULL
        DROP TABLE #GetAgentSummaryCredit_UpLvl_V3_ResultData;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
        DROP TABLE #tmpShowYear;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
        DROP TABLE #sTmpCurrRate;
END;



GO
