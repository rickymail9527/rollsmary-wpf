SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUWarnList_V2]
(
    @pAgentCodeIn AS  VARCHAR(14) = NULL,
    @pTranType AS     VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
    @pShowSubLevel AS VARCHAR(1)  = NULL, -- N = 單一 / Y = 包括下線 / D = 直接授信(包括下線) /
    @pShowOverDue AS  VARCHAR(1),         -- Y = 只顯示過期M / N= 只顯示未過期M / I = 只有利息	
    @pDate AS         DATETIME    = NULL,
    @pShowLevel AS    VARCHAR(2),         -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
    @pShowLineGrp AS  NVARCHAR(10),       -- 只顯示 one line Group (A-Z)	
    @pOverDueDays AS  INT,                -- (-5) 5 日後到期
    @pLineGrp         NVARCHAR(10),
    @pGenSMS          VARCHAR(1)  = 'N',
    @pUpdBy           BIGINT,
	@sTesting VARCHAR(1) = 'N' -- for testing to skip insert update
)
WITH RECOMPILE --clear cache
AS
    BEGIN

		--DECLARE
		--@pAgentCodeIn AS  VARCHAR(14) = NULL,
		--   @pTranType AS     VARCHAR(10) = NULL, -- 搜尋類型 (O = 顯示未歸還)
		--   @pShowSubLevel AS VARCHAR(1)  = NULL, -- N = 單一 / Y = 包括下線 / D = 直接授信(包括下線) /
		--   @pShowOverDue AS  VARCHAR(1),         -- Y = 只顯示過期M / N= 只顯示未過期M / I = 只有利息	
		--   @pDate AS         DATETIME    = NULL,
		--   @pShowLevel AS    VARCHAR(2),         -- 層 : 0 = 全部, 3 = 股東  (vwLevelSet)
		--   @pShowLineGrp AS  NVARCHAR(10),       -- 只顯示 one line Group (A-Z)	
		--   @pOverDueDays AS  INT,                -- (-5) 5 日後到期
		--   @pLineGrp         NVARCHAR(10),
		--   @pGenSMS          VARCHAR(1)  = 'N',
		--   @pUpdBy           BIGINT

		-- SELECT
		-- 	@pAgentCodeIn =  '',
		-- 	@pTranType =  'O',
		-- 	@pShowSubLevel =  'Y',
		-- 	@pShowOverDue =  'Y',
		-- 	@pDate =  '2013-02-02T00:00:00Z',
		-- 	@pShowLevel =  '0',
		-- 	@pShowLineGrp =  '',
		-- 	@pOverDueDays =  -5,
		-- 	@pLineGrp =  '',
		-- 	@pGenSMS =  'N',
		-- 	@pUpdBy =  1000003986

        SET NOCOUNT ON;
        SET XACT_ABORT ON; --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error



        -- PRINT 'start: '+ (CONVERT( VARCHAR(24), GETDATE(), 121));
        --create temp table
        BEGIN
            --result pool
            CREATE TABLE #sIOUWarnList
            (
                wReportType            VARCHAR(20),
                wRecType               VARCHAR(5),
                -- Share Info
                wAgentCodeIn           VARCHAR(14),
                wAgentCode             NVARCHAR(20)  DEFAULT '',
                wAgentName             NVARCHAR(50)  DEFAULT '',
                wAgentTelSMS           NVARCHAR(200) DEFAULT '',
                wTotIOUAmt             NUMERIC(18, 4),
                wTotOutstandAmt        NUMERIC(18, 4),
                wTotOverDueAmt         NUMERIC(18, 4),
                wCutOffDate            DATETIME,
                wDueDate               DATETIME,
                wMaxOverdueDay         INT,
                wFreezeAmt             NUMERIC(18, 4),
                wMasterCasinoCreditAmt NUMERIC(18, 4),
                wMthInterestAmt        NUMERIC(18, 4),
                wBadDebtAmt            NUMERIC(18, 4),
                wCurDatePenalty        NUMERIC(18, 4),
                wCurMthPenalty         NUMERIC(18, 4),
                wTotPenalty            NUMERIC(18, 4),
                -- DownLine Info
                wDnAgentCodeIn         VARCHAR(14),
                wDnAgentCode           NVARCHAR(20)  DEFAULT '',
                wDnAgentName           NVARCHAR(50)  DEFAULT '',
                wDnAgentCodeInOrg      VARCHAR(14),
                wDnIOUAmt              NUMERIC(18, 4),
                wDnOutstandAmt         NUMERIC(18, 4),
                wDnOverDueAmt          NUMERIC(18, 4),
                wDnPenalty             NUMERIC(18, 4),
                wDnMaxOverdueDay       INT,
                -- IOU Info
                wCompNo                INT,
                wCompName              NVARCHAR(30)  DEFAULT '',
                wCageCodeIn            VARCHAR(14),
                wCageCName             NVARCHAR(30),
                wIOURid                BIGINT,
                wRefNo                 VARCHAR(15)   DEFAULT '',
                wIOUAmt                NUMERIC(18, 4),
                wOutstandAmt           NUMERIC(18, 4),
                wOverDueAmt            NUMERIC(18, 4),
                wOverdueDay            NUMERIC(18, 4),
                wPenalty               NUMERIC(18, 4),
                wCurrCode              VARCHAR(3),
                -- Sorting
                wSort1                 NVARCHAR(20),
                wSort2                 NVARCHAR(20),
                wSort3                 NVARCHAR(20),
                wDnSort1               NVARCHAR(20),
                wDnSort2               NVARCHAR(20),
                wDnSort3               NVARCHAR(20),
                wIOUType               VARCHAR(10)
            );
			CREATE CLUSTERED INDEX IDX_TIOUWL
                ON #sIOUWarnList (wAgentCodeIn,wDnAgentCodeIn, wRecType, wReportType, wIOURid,wIOUType,wRefNo, wDnOverDueAmt, wDnPenalty, wCurrCode);
            CREATE TABLE #sIOUWarnList_MC
            (
                wReportType       VARCHAR(20),
                wRecType          VARCHAR(5),
                -- Share Info
                wAgentCodeIn      VARCHAR(14),
                wAgentCode        NVARCHAR(20)  DEFAULT '',
                wAgentName        NVARCHAR(50)  DEFAULT '',
                wAgentTelSMS      NVARCHAR(200) DEFAULT '',
                wCutOffDate       DATETIME,
                wDueDate          DATETIME,
                wFreezeAmt        NUMERIC(18, 4),
                wFreezeAmtHKD     NUMERIC(18, 4),
                -- DownLine Info
                wDnAgentCodeIn    VARCHAR(14),
                wDnAgentCode      NVARCHAR(20)  DEFAULT '',
                wDnAgentName      NVARCHAR(50)  DEFAULT '',
                wDnAgentCodeInOrg VARCHAR(14),
                -- IOU Info
                wCompNo           INT,
                wCompName         NVARCHAR(30)  DEFAULT '',
                wCageCodeIn       VARCHAR(14),
                wCageCName        NVARCHAR(30),
                wIOURid           BIGINT,
                wRefNo            VARCHAR(15)   DEFAULT '',
                wIOUAmt           NUMERIC(18, 4),
                wIOUAmtHKD        NUMERIC(18, 4),
                wOutstandAmt      NUMERIC(18, 4),
                wOutstandAmtHKD   NUMERIC(18, 4),
                wOverDueAmt       NUMERIC(18, 4),
                wOverDueAmtHKD    NUMERIC(18, 4),
                wOverdueDay       NUMERIC(18, 4),
                wPenalty          NUMERIC(18, 4),
                wPenaltyHKD       NUMERIC(18, 4),
                wCurrCode         VARCHAR(3),
                -- Sorting
                wSort1            NVARCHAR(20),
                wSort2            NVARCHAR(20),
                wSort3            NVARCHAR(20),
                wDnSort1          NVARCHAR(20),
                wDnSort2          NVARCHAR(20),
                wDnSort3          NVARCHAR(20),
                wIOUType          VARCHAR(10)
            );
			CREATE CLUSTERED INDEX IDX_TIOUWLMC
                ON #sIOUWarnList_MC (wAgentCodeIn,wDnAgentCodeIn, wRecType,wIOURid,wRefNo, wCurrCode);
            DECLARE @sLineGrpLst TABLE
            (
                wLineGrp NVARCHAR(10)
            );
            CREATE TABLE #sTmpLevelList
            (
                wAgentCodeIn              VARCHAR(14),
                wLvlAgentCodeIn           VARCHAR(14),
                wAgentLevel               INT,
                wLvlAgentLevel            INT,
                wLevelDiff                INT,
                wAgentCodeInGrp           VARCHAR(14),
                wAgentCodeIn_ShowLevel    VARCHAR(14),
                wAgentCodeIn_ShowSubLevel VARCHAR(14)
            );
            CREATE CLUSTERED INDEX IDX_TVF1
                ON #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn);
            CREATE TABLE #sIOUWarnSMS
            (
                wAgentCodeIn VARCHAR(14),
                wAgentCode   NVARCHAR(20) DEFAULT '',
                wMessage     NVARCHAR(MAX),
                wNeedNotSend VARCHAR(1) -- Need not Send
            );
            CREATE TABLE #sIOUPenalty_MC
            (
                wAgentCodeIn      VARCHAR(14),
                wDnAgentCodeIn    VARCHAR(14),
                wDnAgentCodeInOrg VARCHAR(14),
                wIOURid           BIGINT,
                wRefNo            VARCHAR(15)   DEFAULT '',
                wDnTotPenalty     NUMERIC(18, 4),
                wDnMthPenalty     NUMERIC(18, 4),
                wDnTotPenaltyHKD  NUMERIC(18, 4),
                wDnMthPenaltyHKD  NUMERIC(18, 4),
                wCurrCode         VARCHAR(3)
            );
			CREATE CLUSTERED INDEX IDX_TIOUP
                ON #sIOUPenalty_MC (wAgentCodeIn, wDnAgentCodeIn,wIOURid, wCurrCode);
            CREATE TABLE #TmpIOUPenaltyDaily_MC
            (
                wIOURid        BIGINT,
                wPrvDayPenalty NUMERIC(18, 4),
                wCurDayPenalty NUMERIC(18, 4),
                wDayPenalty    NUMERIC(18, 4),
                wCurrCode      VARCHAR(3)
            );
            CREATE TABLE #sIOUPenalty_CurDate_MC
            (
                wAgentCodeIn  VARCHAR(14),
                wDnDayPenalty NUMERIC(18, 4),
                wCurrCode     VARCHAR(3)
            );
        END;

        --SET variable
        BEGIN
            DECLARE
                -- constanct value
                @sMType                 VARCHAR(10) = 'IOU', -- MType
                @sBase                  INT         = 10000, --  display bace fOR money
                @sIncludeLineGrp        BIT,                 -- is include lineGrp
                @sCurDateTime           DATETIME    = GETDATE(),

                                                             --Report dates
                @sCurrentDate           DATETIME,
                @sCutOffDate            DATETIME    = @pDate,
                @sCutOffDateStr         NVARCHAR(10),
                @sYearMth               VARCHAR(6),
                @sYearMth_CutOff        VARCHAR(6),
                @sYear_CutOff           VARCHAR(4),
                @sMonth_CutOff          VARCHAR(2),
                @sPrvCutOffDate         DATETIME,

                                                             --other DEFAULT variable
                @sDefaultMainCompNo     INT         = dbo.fnGetMainCompNo( NULL, '' ),
                @sDefaultMainCageCodeIn VARCHAR(14),
                @sReportType            VARCHAR(20),
                @sIsTelb                VARCHAR(1);

            --SET @sDefaultMainCompNo = dbo.fnGetMainCompNo( NULL, '' );
            SELECT @sDefaultMainCageCodeIn = wCageCodeIn
            FROM   dbo.mCage
            WHERE  wCompNo = @sDefaultMainCompNo AND wCageCode = '001';

            SELECT @sIsTelb = wValue FROM dbo.mSysTable WHERE wItemCode = 'ON_TELB'; --2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
            --SELECT @sDefaultMainCompNo AS'@sDefaultMainCompNo',@sDefaultMainCageCodeIn AS '@sDefaultMainCageCodeIn' --testing

            --	Report period OR dates
            SET @sCurrentDate
                = (CASE WHEN @pDate > CONVERT( DATE, @sCurDateTime ) THEN CONVERT( DATE, @sCurDateTime )ELSE @pDate END);
            SET @sPrvCutOffDate = DATEADD( d, -1, @sCutOffDate );
            SET @sCutOffDateStr = CONVERT( NVARCHAR(10), @sCurrentDate, 112 );

            SELECT @sYearMth = wYear + wMonth
            FROM   dbo.mSettlePeriod
            WHERE  wCompNo = @sDefaultMainCompNo
               AND wCageCodeIn = @sDefaultMainCageCodeIn
               AND CONVERT( DATE, GETDATE()) BETWEEN wStartDate AND wEndDate;
            SELECT @sYearMth_CutOff = wYear + wMonth, @sYear_CutOff = wYear, @sMonth_CutOff = wMonth
            FROM   dbo.mSettlePeriod
            WHERE  wCompNo = @sDefaultMainCompNo
               AND wCageCodeIn = @sDefaultMainCageCodeIn
               AND @sCutOffDate BETWEEN wStartDate AND wEndDate;
            --SELECT	@sYearMth AS '@sYearMth', @sYearMth_CutOff AS '@sYearMth_CutOff',@sYear_CutOff '@sYear_CutOff',@sMonth_CutOff '@sMonth_CutOff' --testing

            -- Report Type (到期M/過期M + 單一/包括下線 + 所有/過期日數)
            SET @sReportType
                = (CASE WHEN @pShowOverDue = 'N' THEN 'NORM' ELSE 'OVER' END) + +'_'
                  + (CASE WHEN @pShowSubLevel = 'Y' THEN 'SHARE' ELSE 'AGENT' END) + +'_'
                  + (CASE WHEN @pOverDueDays IS NULL THEN 'ALL' ELSE CAST(@pOverDueDays AS VARCHAR(10))END);

            IF (@pLineGrp = '')
            BEGIN
                SET @sIncludeLineGrp = 0;

                INSERT INTO @sLineGrpLst
                SELECT wLineGrp
                FROM   dbo.fnSettleExcludeLineGrp( '', @sYearMth, '' )
                WHERE  wLineGrp <> '';
            END;
            ELSE
            BEGIN
                SET @sIncludeLineGrp = 1;

                INSERT INTO @sLineGrpLst SELECT @pLineGrp;
            END;
        END;
        -- PRINT 'start prepare: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
        --start prepare
        -- get agent
        BEGIN
            IF @pShowSubLevel = 'D'
            BEGIN
                INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp, wAgentCodeIn_ShowLevel,
                                       wAgentCodeIn_ShowSubLevel)
                SELECT wAgentCodeIn,
                       wLvlAgentCodeIn,
                       wAgentCodeIn,
                       wAgentCodeIn,   --CASE WHEN @pShowLevel = 0 THEN wAgentCodeIn ELSE l.wAgentCodeInGrp END
                       wLvlAgentCodeIn --CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN l.wLvlAgentCodeIn ELSE l.wAgentCodeInGrp END
                FROM   dbo.fnGetDirectCreditAccAgentList( @pAgentCodeIn, 'Y' )
                WHERE  (@pAgentCodeIn = '' OR wLvlAgentCodeIn = @pAgentCodeIn);
            END;
            ELSE IF @pShowLevel = 0 -- not direct
            BEGIN
                INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentCodeInGrp, wAgentCodeIn_ShowLevel,
                                       wAgentCodeIn_ShowSubLevel)
                SELECT vs.wAgentCodeIn,
                       vs.wLvlAgentCodeIn,
                       vs.wAgentCodeIn,
                       wAgentCodeIn, --CASE WHEN @pShowLevel = 0 THEN wAgentCodeIn ELSE l.wAgentCodeInGrp END
                       CASE WHEN @pShowSubLevel = 'Y' THEN wLvlAgentCodeIn ELSE wAgentCodeIn END
                FROM   dbo.mAgentLevel vs
                WHERE  (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth = '' OR vs.wExpireYearMth >= @sYearMth))
                   AND ((@pShowSubLevel = 'N' AND vs.wAgentCodeIn = vs.wLvlAgentCodeIn) OR (@pShowSubLevel = 'Y'))
                   AND (@pAgentCodeIn = '' OR wLvlAgentCodeIn = @pAgentCodeIn);
            END;
            ELSE
            BEGIN
                INSERT #sTmpLevelList (wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel)
                SELECT         ag.wAgentCodeIn, ag.wLvlAgentCodeIn, ag.wLevel
                FROM           dbo.fnGetLevelList( NULL, @sYearMth, 'N', 'N' ) AS sh
                    INNER JOIN dbo.fnGetLevelList( NULL, @sYearMth, 'N', 'N' ) AS ag
                               ON ag.wLvlAgentCodeIn = sh.wLvlAgentCodeIn
                WHERE          (sh.wLevel = @pShowLevel AND sh.wIsShare = 1 AND sh.wLvlAgentCodeIn = sh.wAgentCodeIn)
                           AND (((@pShowSubLevel = 'N' AND ag.wAgentCodeIn = ag.wLvlAgentCodeIn) OR (@pShowSubLevel IN ( 'Y' )))
                                 AND (@pAgentCodeIn = '' OR ag.wLvlAgentCodeIn = @pAgentCodeIn));

                -- Group all down line agent which is greater than level 4 to level 4 
                -- (because the Share Level (3) only know Level 4 agent AND don't know the agent under level 4)
                SELECT vs.wAgentCodeIn, vs.wLvlAgentCodeIn, vs.wAgentLevel AS wLevel, vs.wShareLevel, vs.wIsShareGrp
                INTO   #sTmpLevelList2 --(wAgentCodeIn, wLvlAgentCodeIn, wLevel, wShareLevel,wIsShareGrp)
                FROM   dbo.mAgentLevel vs
                WHERE  (vs.wEffectYearMth <= @sYearMth AND (vs.wExpireYearMth = '' OR vs.wExpireYearMth >= @sYearMth));
                CREATE CLUSTERED INDEX IDX_TLV1
                    ON #sTmpLevelList2 (wAgentCodeIn, wLvlAgentCodeIn);

                -- Find Level Diff
                UPDATE         v1
                SET            v1.wAgentLevel = v3.wLevel,
                               v1.wLvlAgentLevel = v2.wLevel,
                               v1.wLevelDiff = v3.wLevel - v2.wLevel,
                               v1.wAgentCodeInGrp = (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE v4.wLvlAgentCodeIn END),
                               v1.wAgentCodeIn_ShowLevel = (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE
                                                                                                                     v4.wLvlAgentCodeIn END),
                               v1.wAgentCodeIn_ShowSubLevel = CASE WHEN @pShowSubLevel = 'Y' THEN v1.wLvlAgentCodeIn ELSE
                               (CASE WHEN v3.wLevel = v2.wLevel THEN v1.wAgentCodeIn ELSE v4.wLvlAgentCodeIn END) END
                FROM           #sTmpLevelList v1
                    INNER JOIN #sTmpLevelList2 v2
                               ON v2.wAgentCodeIn = v1.wAgentCodeIn AND v2.wLvlAgentCodeIn = v1.wLvlAgentCodeIn -- Share Level (eg. 3)
                    INNER JOIN #sTmpLevelList2 v3
                               ON v3.wAgentCodeIn = v3.wLvlAgentCodeIn AND v3.wAgentCodeIn = v1.wAgentCodeIn -- Agent Level (eg. 6) 
                    LEFT JOIN  #sTmpLevelList2 v4
                               ON v4.wAgentCodeIn = v1.wAgentCodeIn AND v4.wLevel = (v2.wLevel + 1); -- Agent Level (Share level +1) (eg. 3+1)

            END;
            --SET look up field
            --BEGIN
            --	UPDATE l
            --	SET	l.wAgentCodeIn_ShowLevel = CASE WHEN @pShowLevel = 0 THEN l.wAgentCodeIn ELSE l.wAgentCodeInGrp END,
            --		l.wAgentCodeIn_ShowSubLevel = CASE WHEN @pShowSubLevel IN ('Y', 'D') THEN l.wLvlAgentCodeIn ELSE l.wAgentCodeInGrp END
            --	FROM #sTmpLevelList l
            --END
            -- PRINT 'get agent prelist end: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));

            -- OP#15900, 借貸提示短訊不需顯示U線的M, 27/04/2018
            DELETE         tll
            FROM           #sTmpLevelList AS tll
                INNER JOIN dbo.mAgent AS ma
                           ON ma.wAgentCodeIn = tll.wAgentCodeIn
            WHERE          ma.wLineGrp IN ( 'U' );

        -- PRINT 'get agent end: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
        --SELECT * FROM #sTmpLevelList -- WHERE wAgentCodeIn = '1000010180' OR wAgentCodeIn_ShowLevel = '1000010180' --testing
        END;


        --start data logic
        BEGIN
            -- Find Penalty Record (Penalty can only calculate base on month, can't backward to any date of the month)
            BEGIN
                IF (@pShowOverDue IN ( 'Y', 'I' )) --Y = 只顯示過期M / N= 只顯示未過期M / I = 只有利息	
                BEGIN
                    --get Settle list
                    BEGIN
                        IF OBJECT_ID( 'tempdb..#sIOUSettleList_MC' ) IS NOT NULL
                            DROP TABLE #sIOUSettleList_MC;
                        SELECT         bs.wPenaltyRID,
                                       SUM( bs.wAmount ) AS wTotSetAmt,
                                       SUM( bs.wAmountHKD ) AS wTotSetAmtHKD,
                                       ISNULL(
                                           SUM((CASE WHEN p.wYear + p.wMonth = @sYearMth_CutOff THEN bs.wAmount ELSE 0 END)), 0 ) AS wMthSetAmt,
                                       ISNULL(
                                           SUM((CASE WHEN p.wYear + p.wMonth = @sYearMth_CutOff THEN bs.wAmountHKD ELSE 0 END)),
                                           0 ) AS wMthSetAmtHKD,
                                       bs.wCurrCode
                        INTO           #sIOUSettleList_MC
                        FROM           dbo.eIOUPenaltySettle bs WITH (NOLOCK)
                            INNER JOIN dbo.eIOUPenalty m WITH (NOLOCK)
                                       ON m.RowID = bs.wSettleRID
                            INNER JOIN dbo.mSettlePeriod p WITH (NOLOCK)
                                       ON p.wPeriodCodeIn = m.wPeriodCodeIn
                            INNER JOIN dbo.mAgent ag WITH (NOLOCK)
                                       ON m.wAgentCodeIn = ag.wAgentCodeIn
                        WHERE          (p.wYear < @sYear_CutOff OR (p.wYear = @sYear_CutOff AND p.wMonth <= @sMonth_CutOff))
                                   AND m.wMType = @sMType
                        GROUP BY       bs.wPenaltyRID, bs.wCurrCode;

                    --SELECT * FROM #sIOUSettleList_MC --testing
                    END;
                    --get IOU penaltylist
                    BEGIN
                        IF OBJECT_ID( 'tempdb..#sIOUPenaltyList_MC' ) IS NOT NULL
                            DROP TABLE #sIOUPenaltyList_MC;
                        SELECT         ip.RowID AS wPenaltyRID,
                                       e.wRefNo,
                                       MAX( CASE WHEN e.wAgentCodeIn IS NULL THEN ip.wAgentCodeIn ELSE e.wAgentCodeIn END ) AS wAgentCodeIn_IOU,
                                       MAX(
                                           CASE WHEN e.wAgentCodeIn IS NULL THEN ip.wAgentCodeIn ELSE
                                           (CASE WHEN ISNULL( e.wAgentCodeInRoll, '' ) = '' THEN e.wAgentCodeIn ELSE
                                                                                                                    e.wAgentCodeInRoll END) END ) AS wAgentCodeIn_ROLL,
                                       ip.wCurPenalty AS wCurPenalty,
                                       ip.wCurPenaltyHKD AS wCurPenaltyHKD,
                                       ISNULL( SUM( s.wTotSetAmt ), 0 ) AS wSettleAmt,
                                       ISNULL( SUM( s.wTotSetAmtHKD ), 0 ) AS wSettleAmtHKD,
                                       ip.wCurrCode
                        INTO           #sIOUPenaltyList_MC --(wPenaltyRID, wRefNo, wAgentCodeIn_IOU, wAgentCodeIn_ROLL, wCurPenalty, wSettleAmt, wCurrCode)
                        FROM           dbo.mSettlePeriod p
                            INNER JOIN dbo.mSettlePeriod pg
                                       ON pg.wCompNo = p.wCompNo
                                      AND pg.wCageCodeIn = p.wCageCodeIn
                                      AND pg.wYear = @sYear_CutOff
                                      AND pg.wMonth = @sMonth_CutOff
                            INNER JOIN dbo.eIOUPenalty ip WITH (NOLOCK)
                                       ON ip.wPeriodCodeIn = p.wPeriodCodeIn
                            INNER JOIN dbo.mAgent ag
                                       ON ag.wAgentCodeIn = ip.wAgentCodeIn
                            LEFT JOIN  @sLineGrpLst g
                                       ON g.wLineGrp IN ( ag.wLineGrp, ag.wViewGrp )
                            LEFT JOIN  #sIOUSettleList_MC s
                                       ON s.wPenaltyRID = ip.RowID AND s.wCurrCode = ip.wCurrCode
                            LEFT JOIN  dbo.eIOUTran e WITH (NOLOCK)
                                       ON e.RowID = ip.wIOURid
                        WHERE          ip.wActionType = ''
                                   AND ip.wDisable_Current != 1
                                   AND ip.wDisable_Permanent != 1
                                   AND (p.wYear < @sYear_CutOff OR (p.wYear = @sYear_CutOff AND p.wMonth <= @sMonth_CutOff))
                                   AND (ip.wStatus = 'O' OR ip.wLastSettleDate IS NULL OR ip.wLastSettleDate > pg.wEndDate)
                                   AND ((@sIncludeLineGrp = 0 AND g.wLineGrp IS NULL)
                                         OR (@sIncludeLineGrp = 1 AND g.wLineGrp IS NOT NULL))
                                   AND ip.wMType = @sMType
                        GROUP BY       ip.RowID, e.wRefNo, ip.wCurPenalty, ip.wCurPenaltyHKD, ip.wCurrCode
                        HAVING         (ISNULL( ip.wCurPenalty, 0 ) - ISNULL( SUM( s.wTotSetAmt ), 0 )) <> 0;

                        CREATE CLUSTERED INDEX IDX_IPL1 ON #sIOUPenaltyList_MC (wPenaltyRID);
                    --SELECT * FROM #sIOUPenaltyList_MC --testing
                    END;
                    --#sIOUPenaltyDtl
                    BEGIN
                        IF OBJECT_ID( 'tempdb..#sIOUPenaltyDtl_MC' ) IS NOT NULL
                            DROP TABLE #sIOUPenaltyDtl_MC;
                        SELECT        i.wPenaltyRID,
                                      sd.wIOURid,
                                      SUM( sd.wCurPenaltyHKD ) AS wTotPenalty, -- Question: use HKD?? keep first
                                      SUM( sd.wCurPenaltyHKD ) AS wTotPenaltyHKD,
                                      SUM((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenalty ELSE 0 END)) AS wMthPenalty,
                                      SUM((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN sd.wCurPenaltyHKD ELSE 0 END)) AS wMthPenaltyHKD,
                                      MAX((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmt ELSE 0 END)) AS wMthSettle,
                                      MAX((CASE WHEN sd.wYearMth = @sYearMth_CutOff THEN ss.wMthSetAmtHKD ELSE 0 END)) AS wMthSettleHKD,
                                      i.wCurrCode
                        INTO          #sIOUPenaltyDtl_MC -- (wPenaltyRID, wIOURid, wTotPenalty, wMthPenalty, wMthSettle, wCurrCode)
                        FROM          #sIOUPenaltyList_MC i
                            LEFT JOIN dbo.eIOUPenaltyDtl sd WITH (NOLOCK)
                                      ON sd.wPenaltyRID = i.wPenaltyRID AND sd.wType = 'D'
                            LEFT JOIN #sIOUSettleList_MC ss
                                      ON ss.wPenaltyRID = i.wPenaltyRID
                        WHERE         sd.wStatus = 'A'
                        GROUP BY      i.wPenaltyRID, sd.wIOURid, i.wCurrCode;
						CREATE CLUSTERED INDEX IDX_TIOUPDMC
							ON #sIOUPenaltyDtl_MC (wPenaltyRID,wIOURid, wCurrCode);

                    --SELECT * FROM #sIOUPenaltyDtl_MC; --testing
                    END;
                    --#sIOUPenalty
                    BEGIN
                        INSERT INTO #sIOUPenalty_MC
                        SELECT         v.wAgentCodeIn_ShowSubLevel AS wAgentCodeIn,
                                       v.wAgentCodeInGrp AS wDnAgentCodeIn,
                                       v.wAgentCodeIn AS wDnAgentCodeInOrg,
                                       s.wIOURid,
                                       i.wRefNo,
                                       SUM((CASE WHEN (@pShowSubLevel IN ( 'Y', 'D' )
                                                        OR (@pShowSubLevel = 'N' AND i.wAgentCodeIn_IOU = i.wAgentCodeIn_ROLL)) THEN
                                                     ISNULL( i.wCurPenalty, 0 ) - ISNULL( i.wSettleAmt, 0 )ELSE 0 END))
                                       / @sBase AS wDnTotPenalty,
                                       SUM((CASE WHEN (@pShowSubLevel IN ( 'Y', 'D' )
                                                        OR (@pShowSubLevel = 'N' AND i.wAgentCodeIn_IOU = i.wAgentCodeIn_ROLL)) THEN
                                                     ISNULL( sd.wMthPenalty, 0 ) - ISNULL( sd.wMthSettle, 0 )ELSE 0 END))
                                       / @sBase AS wDnMthPenalty,
                                       SUM((CASE WHEN (@pShowSubLevel IN ( 'Y', 'D' )
                                                        OR (@pShowSubLevel = 'N' AND i.wAgentCodeIn_IOU = i.wAgentCodeIn_ROLL)) THEN
                                                     ISNULL( i.wCurPenaltyHKD, 0 ) - ISNULL( i.wSettleAmtHKD, 0 )ELSE 0 END))
                                       / @sBase AS wDnTotPenaltyHKD,
                                       SUM((CASE WHEN (@pShowSubLevel IN ( 'Y', 'D' )
                                                        OR (@pShowSubLevel = 'N' AND i.wAgentCodeIn_IOU = i.wAgentCodeIn_ROLL)) THEN
                                                     ISNULL( sd.wMthPenaltyHKD, 0 ) - ISNULL( sd.wMthSettleHKD, 0 )ELSE 0 END))
                                       / @sBase AS wDnMthPenaltyHKD,
                                       i.wCurrCode
                        FROM           #sIOUPenaltyList_MC i
                            INNER JOIN dbo.eIOUPenalty s WITH (NOLOCK)
                                       ON s.RowID = i.wPenaltyRID
                            INNER JOIN #sTmpLevelList v
                                       ON v.wAgentCodeIn = i.wAgentCodeIn_IOU
                            LEFT JOIN  #sIOUPenaltyDtl_MC sd
                                       ON sd.wPenaltyRID = s.RowID
                        WHERE          s.wMType = @sMType
                        GROUP BY       v.wAgentCodeIn_ShowSubLevel,
                                       v.wAgentCodeInGrp,
                                       v.wAgentCodeIn,
                                       s.wIOURid,
                                       i.wRefNo,
                                       i.wCurrCode;

                        --CREATE CLUSTERED INDEX IDX_IP2 ON #sIOUPenalty_MC (wIOURid);
                    --SELECT * FROM #sIOUPenalty_MC --testing
                    END;

                    -- Find Daily Penalty if show downline
                    IF (@pShowSubLevel IN ( 'Y', 'D' ))
                    BEGIN
                        -- cal daily penalty
                        BEGIN
                            INSERT INTO #TmpIOUPenaltyDaily_MC (wIOURid, wPrvDayPenalty, wCurDayPenalty, wDayPenalty,
                                                                wCurrCode)
                            SELECT         d.wIOURid,
                                           ISNULL( SUM((CASE WHEN d.wDate = @sPrvCutOffDate THEN d.wCurPenalty ELSE 0 END)), 0 )
                                           / @sBase AS wPrvDayPenalty,
                                           ISNULL( SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)), 0 )
                                           / @sBase AS wCurDayPenalty,
                                           ISNULL( SUM((CASE WHEN d.wDate = @sCutOffDate THEN d.wCurPenalty ELSE 0 END)), 0 )
                                           / @sBase AS wDayPenalty,
                                           d.wCurrCode
                            FROM           dbo.eIOUPenaltyDtl d WITH (NOLOCK)
                                INNER JOIN dbo.eIOUPenalty i WITH (NOLOCK)
                                           ON i.wIOURid = d.wIOURid
                            WHERE          d.wDate IN ( @sCutOffDate, @sPrvCutOffDate )
                                       AND d.wType = 'D'
                                       AND d.wStatus = 'A'
                                       AND i.wDisable_Current <> 1
                                       AND i.wDisable_Permanent <> 1
                                       AND i.wMType = @sMType
                            GROUP BY       d.wIOURid, d.wCurrCode;
                        END;
                        -- #sIOUPenalty_CurDate
                        BEGIN
                            INSERT INTO #sIOUPenalty_CurDate_MC (wAgentCodeIn, wDnDayPenalty, wCurrCode)
                            SELECT         v.wLvlAgentCodeIn AS wAgentCodeIn,
                                           SUM( p.wDayPenalty ) AS wDnDayPenalty,
                                           p.wCurrCode
                            FROM           #TmpIOUPenaltyDaily_MC p
                                INNER JOIN dbo.eIOUTran i WITH (NOLOCK)
                                           ON i.RowID = p.wIOURid
                                INNER JOIN #sTmpLevelList v
                                           ON v.wAgentCodeIn = i.wAgentCodeIn
                                INNER JOIN dbo.mAgent ag
                                           ON ag.wAgentCodeIn = v.wAgentCodeInGrp
                                LEFT JOIN  dbo.mAgent ag2
                                           ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn
                            WHERE          p.wDayPenalty > 0
                                       AND (i.wTranType IN ( 'IO', 'CIO' )
                                             OR (i.wTranType IN ( 'SO' ) AND ag2.wShareLevel = ag.wShareLevel)
                                             OR ag2.wShareLevel IS NULL)
                                       AND ISNULL( i.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                            GROUP BY       v.wLvlAgentCodeIn, p.wCurrCode;
                        END;
                    END;
                END;
                -- PRINT 'show overdue end: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
                -- Show Agent
                BEGIN
                    --prepare warnlist with multi currency
                    BEGIN
                        --#sIOUWarnList_MC
                        ;WITH
                         TmpTotPenalty_MC AS
                            (   SELECT   wIOURid,
                                         SUM( CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty END ) AS wTotMthPenalty,
                                         SUM(
                                             CASE WHEN @pShowOverDue = 'I' THEN wDnTotPenaltyHKD ELSE wDnMthPenaltyHKD END ) AS wTotMthPenaltyHKD,
                                         wCurrCode
                                FROM     #sIOUPenalty_MC
                                GROUP BY wIOURid, wCurrCode),
                         TmpTotFreeze_MC AS -- get the freeze amount
                            (   SELECT        iou.wAgentCodeIn,
                                              SUM( ISNULL( fd.wFreezeAmt, 0 ) - ISNULL( fd.wSettleAmt, 0 )) AS wFreezeAmt,
                                              SUM( ISNULL( fd.wFreezeAmtHKD, 0 ) - ISNULL( fd.wSettleAmtHKD, 0 )) AS wFreezeAmtHKD,
                                              fd.wCurrCode
                                FROM          TmpAgentInfo a
									INNER JOIN dbo.mAgentIOU iou ON a.wAgentCodeIn_list = iou.wAgentCodeIn --the downline agent
                                    LEFT JOIN eCapitalTranFreezeDtl fd
                                              ON iou.wRefNo = fd.wIOURefNo
                                WHERE         iou.wMType <> 'CH'
                                GROUP BY      iou.wAgentCodeIn, fd.wCurrCode),
                         TmpAgentInfo AS
                            (   SELECT         v.wAgentCodeIn AS wAgentCodeIn_list,
                                               ag.wAgentCodeIn AS wAgentCodeIn_ag,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN
                                                         ag2.wAgentCodeIn ELSE ag.wAgentCodeIn END) AS wAgentCodeIn,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN
                                                         ag2.wAgentCode ELSE ag.wAgentCode END) AS wAgentCode,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN ag2.wCName ELSE
                                                                                                                                  ag.wCName END) AS wAgentName,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN ag2.wTelSMS ELSE
                                                                                                                                   ag.wTelSMS END) AS wAgentTelSMS,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN ag2.wSort1 ELSE
                                                                                                                                  ag.wSort1 END) AS wSort1,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN ag2.wSort2 ELSE
                                                                                                                                  ag.wSort2 END) AS wSort2,
                                               (CASE WHEN @pShowLevel <> 0 AND @pShowSubLevel IN ( 'Y', 'D' ) THEN ag2.wSort3 ELSE
                                                                                                                                  ag.wSort3 END) AS wSort3,
                                               ag.wAgentCodeIn AS wDnAgentCodeIn,
                                               (CASE WHEN @pShowLevel = 0 THEN NULL ELSE ag.wAgentCode END) AS wDnAgentCode,
                                               (CASE WHEN @pShowLevel = 0 THEN NULL ELSE ag.wCName END) AS wDnAgentName,
                                               ag.wSort1 AS wDnSort1,
                                               ag.wSort2 AS wDnSort2,
                                               ag.wSort3 AS wDnSort3,
                                               ag.wLineGrp,
                                               ag.wViewGrp,
                                               ag2.wLineGrp AS wLineGrp_ag2,
                                               ag.wShareLevel AS wShareLevel_ag,
                                               ag2.wShareLevel AS wShareLevel_ag2,
                                               v.wLvlAgentCodeIn
                                FROM           #sTmpLevelList v
                                    INNER JOIN dbo.mAgent ag
                                               ON ag.wAgentCodeIn = v.wAgentCodeIn_ShowLevel
                                    LEFT JOIN  dbo.mAgent ag2
                                               ON ag2.wAgentCodeIn = v.wLvlAgentCodeIn),
                         sAfterRtnList_MC AS
                            ( ---- Get Return IOU List after the cutoffDate
                                SELECT         REPLACE( e.wTranType, 'R', 'O' ) AS wTranType,
                                               e.wRefNo,
                                               e.wAgentCodeIn,
                                               SUM( e.wAmount ) AS wAfterSettleAmt,
                                               SUM( e.wAmountHKD ) AS wAfterSettleAmtHKD,
                                               e.wCurrCode
                                FROM           dbo.eIOUTran e WITH (NOLOCK)
                                    INNER JOIN #sTmpLevelList v
                                               ON v.wAgentCodeIn = e.wAgentCodeIn --use to filter duplicate OR other level record
                                WHERE          CONVERT( DATE, ISNULL( e.wCheckOutDateTime, e.wCurDateTime )) > @pDate
                                           AND e.wTranType IN ( 'SR', 'IR', 'CIR', 'PR' )
                                --AND (@pAgentCodeIn = '' OR v.wLvlAgentCodeIn = @pAgentCodeIn)
                                GROUP BY       e.wTranType, e.wRefNo, e.wAgentCodeIn, e.wCurrCode)
                        INSERT INTO #sIOUWarnList_MC (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                      wAgentTelSMS, wCutOffDate, wDueDate, wFreezeAmt, wFreezeAmtHKD,
                                                      wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnAgentCodeInOrg,
                                                      wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo,
                                                      wIOUAmt, wIOUAmtHKD, wOutstandAmt, wOutstandAmtHKD, wOverDueAmt,
                                                      wOverDueAmtHKD, wOverdueDay, wPenalty, wPenaltyHKD, wCurrCode,
                                                      wSort1, wSort2, wSort3, wDnSort1, wDnSort2, wDnSort3, wIOUType)
                        SELECT         DISTINCT
                                       @sReportType AS wReportType,
                                       'DD_MC' AS wRecType,
                                       ta.wAgentCodeIn AS wAgentCodeIn,
                                       ta.wAgentCode AS wAgentCode,
                                       ta.wAgentName AS wAgentName,
                                       ta.wAgentTelSMS AS wAgentTelSMS,
                                       (CASE WHEN @pShowOverDue IN ( 'Y', 'I' ) THEN @sCutOffDate ELSE
                                                                                                      CONVERT(
                                                                                                          DATE,
                                                                                                          ISNULL(
                                                                                                              iou.wCheckOutDateTime,
                                                                                                              iou.wCurDateTime ))END) AS wCutOffDate,
                                       DATEADD(
                                           DAY, iou.wCreditDay - 1,
                                           CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime ))) AS wDueDate,
                                       ISNULL( f.wFreezeAmt, 0 ) / @sBase AS wFreezeAmt,
                                       ISNULL( f.wFreezeAmtHKD, 0 ) / @sBase AS wFreezeAmtHKD,
                                       ta.wDnAgentCodeIn AS wDnAgentCodeIn,
                                       ta.wDnAgentCode AS wDnAgentCode,
                                       ta.wDnAgentName AS wDnAgentName,
                                       (CASE WHEN @pShowLevel = 0 THEN ta.wAgentCodeIn_ag ELSE iou.wAgentCodeIn END) AS wDnAgentCodeInOrg,
                                       iou.wCompNo,
                                       comp.wCName AS wCompName,
                                       iou.wCageCodeIn,
                                       cg.wCName AS wCageCName,
                                       iou.RowID AS wIOURid,
                                       iou.wRefNo,
                                       (CASE WHEN @pShowLevel <> 0
                                              AND @pTranType = 'O'
                                              AND @pShowOverDue = 'I'
                                              AND iou.wStatus <> 'O' THEN 0 ELSE iou.wAmount END / @sBase) AS wIOUAmt,
                                       (CASE WHEN @pShowLevel <> 0
                                              AND @pTranType = 'O'
                                              AND @pShowOverDue = 'I'
                                              AND iou.wStatus <> 'O' THEN 0 ELSE iou.wAmountHKD END / @sBase) AS wIOUAmtHKD,
                                       ((iou.wAmount - ISNULL( iou.wTotSetAmt, 0 ) + ISNULL( ir.wAfterSettleAmt, 0 )) / @sBase) AS wOutstandAmt,
                                       ((iou.wAmountHKD - ISNULL( iou.wTotSetAmtHKD, 0 ) + ISNULL( ir.wAfterSettleAmt, 0 ))
                                        / @sBase) AS wOutstandAmtHKD,
                                       (CASE WHEN (DATEDIFF(
                                                       DAY, CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime )),
                                                       @sCutOffDate ) + 1 - iou.wCreditDay) > 0 THEN
                                       ((iou.wAmountHKD - ISNULL( iou.wTotSetAmt, 0 ) + ISNULL( ir.wAfterSettleAmt, 0 )) / @sBase) ELSE
                                                                                                                                       0 END) AS wOverDueAmt,
                                       (CASE WHEN (DATEDIFF(
                                                       DAY, CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime )),
                                                       @sCutOffDate ) + 1 - iou.wCreditDay) > 0 THEN
                                       ((iou.wAmountHKD - ISNULL( iou.wTotSetAmtHKD, 0 ) + ISNULL( ir.wAfterSettleAmt, 0 ))
                                        / @sBase) ELSE 0 END) AS wOverDueAmtHKD,
                                       ((DATEDIFF(
                                             DAY, CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime )), @sCutOffDate ))
                                        + 1 - iou.wCreditDay) AS wOverdueDay,
                                       ISNULL( p.wTotMthPenalty, 0 ) AS wPenalty,
                                       ISNULL( p.wTotMthPenaltyHKD, 0 ) AS wPenaltyHKD,
                                       iou.wCurrCode,
                                       ta.wSort1 AS wSort1,
                                       ta.wSort2 AS wSort2,
                                       ta.wSort3 AS wSort3,
                                       ta.wDnSort1 AS wDnSort1,
                                       ta.wDnSort2 AS wDnSort2,
                                       ta.wDnSort3 AS wDnSort3,
                                       iou.wIOUType
                        FROM           dbo.eIOUTran iou WITH (NOLOCK)
                            INNER JOIN dbo.mCompany comp
                                       ON iou.wCompNo = comp.wCompNo
                            INNER JOIN dbo.mCage cg
                                       ON iou.wCageCodeIn = cg.wCageCodeIn
                            INNER JOIN TmpAgentInfo ta
                                       ON ta.wAgentCodeIn_list = iou.wAgentCodeIn
                            LEFT JOIN  dbo.mUsr usr
                                       ON iou.wUpdBy = usr.RowID
                            LEFT JOIN  sAfterRtnList_MC ir
                                       ON ir.wTranType = iou.wTranType
                                      AND ir.wRefNo = iou.wRefNo
                                      AND ir.wAgentCodeIn = iou.wAgentCodeIn
                                      AND ir.wCurrCode = iou.wCurrCode
                            LEFT JOIN  @sLineGrpLst g
                                       ON g.wLineGrp IN ( ta.wLineGrp, ta.wViewGrp )
                            LEFT JOIN  TmpTotPenalty_MC p
                                       ON p.wIOURid = iou.RowID AND p.wCurrCode = iou.wCurrCode
                            LEFT JOIN  TmpTotFreeze_MC f
                                       ON f.wAgentCodeIn = iou.wAgentCodeIn AND f.wCurrCode = iou.wCurrCode
                        WHERE          (@pShowLineGrp = '' OR ta.wLineGrp_ag2 = @pShowLineGrp)
                                   AND (iou.wTranType IN ( 'IO', 'CIO' )
                                         OR (iou.wTranType IN ( 'SO' ) AND ta.wShareLevel_ag2 = ta.wShareLevel_ag)
                                         OR ta.wShareLevel_ag2 IS NULL)
                                   AND iou.wTranType IN ( 'SO', 'IO', 'CIO', 'PO' )
                                   AND (@pTranType = 'C'
                                         OR @pShowOverDue = 'I'
                                         OR (iou.wStatus = 'O' OR CONVERT( DATE, iou.wLastSettleDate ) > @pDate))
                                   AND CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime )) <= @pDate
                                   AND ((@sIncludeLineGrp = 0 AND g.wLineGrp IS NULL)
                                         OR (@sIncludeLineGrp = 1 AND g.wLineGrp IS NOT NULL))
                                   AND (@pOverDueDays IS NULL
                                         OR (DATEDIFF(
                                                 DAY, CONVERT( DATE, ISNULL( iou.wCheckOutDateTime, iou.wCurDateTime )),
                                                 @sCutOffDate ) + 1 - iou.wCreditDay) = @pOverDueDays);
                    -- SELECT * FROM #sIOUWarnList_MC; --testing
                    -- PRINT 'gened sIOUWarnList_MC: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
                    END;

                    -- (DD/DD_MC) Detail of iou
                    BEGIN
                        --DD_MC
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2,
                                                   wDnSort3, wDnAgentCodeInOrg, wCompNo, wCompName, wCageCodeIn,
                                                   wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt,
                                                   wOverdueDay, wPenalty, wFreezeAmt, wIOUType, wCurrCode)
                        SELECT wReportType,
                               wRecType,
                               wAgentCodeIn,
                               wAgentCode,
                               wAgentName,
                               wAgentTelSMS,
                               wSort1,
                               wSort2,
                               wSort3,
                               wCutOffDate,
                               wDueDate,
                               wDnAgentCodeIn,
                               wDnAgentCode,
                               wDnAgentName,
                               wDnSort1,
                               wDnSort2,
                               wDnSort3,
                               wDnAgentCodeInOrg,
                               wCompNo,
                               wCompName,
                               wCageCodeIn,
                               wCageCName,
                               wIOURid,
                               wRefNo,
                               wIOUAmt,
                               wOutstandAmt,
                               wOverDueAmt,
                               wOverdueDay,
                               wPenalty,
                               wFreezeAmt,
                               wIOUType,
                               wCurrCode
                        FROM   #sIOUWarnList_MC;
                        --DD
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2,
                                                   wDnSort3, wDnAgentCodeInOrg, wCompNo, wCompName, wCageCodeIn,
                                                   wCageCName, wIOURid, wRefNo, wIOUAmt, wOutstandAmt, wOverDueAmt,
                                                   wOverdueDay, wPenalty, wFreezeAmt, wIOUType)
                        SELECT wReportType,
                               'DD' AS wRecType,
                               wAgentCodeIn,
                               wAgentCode,
                               wAgentName,
                               wAgentTelSMS,
                               wSort1,
                               wSort2,
                               wSort3,
                               wCutOffDate,
                               wDueDate,
                               wDnAgentCodeIn,
                               wDnAgentCode,
                               wDnAgentName,
                               wDnSort1,
                               wDnSort2,
                               wDnSort3,
                               wDnAgentCodeInOrg,
                               wCompNo,
                               wCompName,
                               wCageCodeIn,
                               wCageCName,
                               wIOURid,
                               wRefNo,
                               wIOUAmtHKD,
                               wOutstandAmtHKD,
                               wOverDueAmtHKD,
                               wOverdueDay,
                               wPenaltyHKD AS wPenalty,
                               wFreezeAmtHKD AS wFreezeAmtHKD,
                               wIOUType
                        FROM   #sIOUWarnList_MC;
                    --GROUP BY wReportType, wAgentCodeIn, wAgentCode, wAgentName, wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate, 
                    --	wDnAgentCodeIn, wDnAgentCode, wDnAgentName, wDnSort1, wDnSort2, wDnSort3, wDnAgentCodeInOrg,
                    --	wCompNo, wCompName, wCageCodeIn, wCageCName, wIOURid, wRefNo, wIOUType;
                    -- PRINT 'finish dd: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
                    END;

                    IF @pShowLevel <> 0 --(D) Detail of downline agent (group all iou)
                    BEGIN
                        ;WITH
                         TmpTotPenalty AS
                            (   SELECT         wDnAgentCodeIn, SUM( wDnTotPenalty ) AS wTotPenalty, i.wCurrCode
                                FROM           #sIOUPenalty_MC i
                                    INNER JOIN dbo.eIOUTran t WITH (NOLOCK)
                                               ON i.wIOURid = t.RowID AND ISNULL( t.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                                GROUP BY       wDnAgentCodeIn, i.wCurrCode)
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wMaxOverdueDay, wDnAgentCodeIn, wDnAgentCode, wDnAgentName,
                                                   wDnSort1, wDnSort2, wDnSort3, wDnIOUAmt, wDnOutstandAmt,
                                                   wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, wFreezeAmt, wCurrCode)
                        SELECT        @sReportType,
                                      'D_MC',
                                      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      MAX( i.wCutOffDate ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN MAX( i.wDueDate )ELSE NULL END) AS wDueDate,
                                      MAX( i.wOverdueDay ),
                                      i.wDnAgentCodeIn,
                                      i.wDnAgentCode,
                                      i.wDnAgentName,
                                      i.wDnSort1,
                                      i.wDnSort2,
                                      i.wDnSort3,
                                      SUM( i.wIOUAmt ),
                                      SUM( i.wOutstandAmt ),
                                      SUM( i.wOverDueAmt ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE MAX( i.wOverdueDay )END) AS wDnMaxOverdueDay,
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE ISNULL( MAX( p.wTotPenalty ), 0 )END) AS wDnPenalty,
                                      MAX( wFreezeAmt ),
                                      i.wCurrCode
                        FROM          #sIOUWarnList i
                            LEFT JOIN TmpTotPenalty p
                                      ON p.wDnAgentCodeIn = i.wDnAgentCodeIn AND p.wCurrCode = i.wCurrCode
                        WHERE         i.wRecType = 'DD_MC'
                        GROUP BY      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      i.wDnAgentCodeIn,
                                      i.wDnAgentCode,
                                      i.wDnAgentName,
                                      i.wDnSort1,
                                      i.wDnSort2,
                                      i.wDnSort3,
                                      i.wCurrCode;
                        WITH
                        TmpTotPenalty AS
                           (   SELECT         wDnAgentCodeIn, SUM( wDnTotPenalty ) AS wTotPenalty
                               FROM           #sIOUPenalty_MC i
                                   INNER JOIN dbo.eIOUTran t WITH (NOLOCK)
                                              ON i.wIOURid = t.RowID AND ISNULL( t.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                               GROUP BY       wDnAgentCodeIn)
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wMaxOverdueDay, wDnAgentCodeIn, wDnAgentCode, wDnAgentName,
                                                   wDnSort1, wDnSort2, wDnSort3, wDnIOUAmt, wDnOutstandAmt,
                                                   wDnOverDueAmt, wDnMaxOverdueDay, wDnPenalty, wFreezeAmt)
                        SELECT        @sReportType,
                                      'D',
                                      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      MAX( i.wCutOffDate ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN MAX( i.wDueDate )ELSE NULL END) AS wDueDate,
                                      MAX( i.wOverdueDay ),
                                      i.wDnAgentCodeIn,
                                      i.wDnAgentCode,
                                      i.wDnAgentName,
                                      i.wDnSort1,
                                      i.wDnSort2,
                                      i.wDnSort3,
                                      SUM( i.wIOUAmt ),
                                      SUM( i.wOutstandAmt ),
                                      SUM( i.wOverDueAmt ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE MAX( i.wOverdueDay )END) AS wDnMaxOverdueDay,
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE ISNULL( MAX( p.wTotPenalty ), 0 )END) AS wDnPenalty,
                                      MAX( i.wFreezeAmt )
                        FROM          #sIOUWarnList i
                            LEFT JOIN TmpTotPenalty p
                                      ON p.wDnAgentCodeIn = i.wDnAgentCodeIn
                        WHERE         i.wRecType = 'DD'
                        GROUP BY      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      i.wDnAgentCodeIn,
                                      i.wDnAgentCode,
                                      i.wDnAgentName,
                                      i.wDnSort1,
                                      i.wDnSort2,
                                      i.wDnSort3;
                    -- PRINT 'finish d: ' + + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
                    END;

                    -- (H) Detail of agent (group all iou)
                    -- Need to Update Monthly AND Total Penalty
                    BEGIN
                        ;WITH
                         TmpTotPenalty AS
                            (   SELECT         i.wAgentCodeIn,
                                               SUM( i.wDnTotPenalty ) AS wTotPenalty, --Questing: no need check?? (@pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty) ??
                                               i.wCurrCode
                                FROM           #sIOUPenalty_MC i
                                    INNER JOIN dbo.eIOUTran t WITH (NOLOCK)
                                               ON i.wIOURid = t.RowID AND ISNULL( t.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                                GROUP BY       i.wAgentCodeIn, i.wCurrCode),
                         TmpCreditList AS
                            (   SELECT   c.wAgentCodeIn,
                                         MAX( ISNULL( c.wMasterCasinoCreditAmt, 0 ) / @sBase ) AS wMasterCasinoCreditAmt,
                                         c.wCurrCode
                                FROM     dbo.eCreditTran c WITH (NOLOCK)
                                WHERE    c.wCreateDate <= @sCutOffDate AND (c.wStatus = 'O' OR c.wUpdDt > @sCutOffDate)
                                --AND (c.wCurrCode = 'HKD') --2017-03-22 這裡的wCurrCode要用港幣，參考GetIOUWarnListRollex	
                                GROUP BY c.wAgentCodeIn, c.wCurrCode),
                         TmpMthInterestList AS
                            (   SELECT   ct.wAgentCodeIn,
                                         SUM(
                                             ISNULL( ct.wAmount, 0 ) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))
                                         / @sBase AS wMthInterestAmt,
                                         wCurrCode
                                FROM     dbo.eCapitalTran AS ct WITH (NOLOCK)
                                WHERE    (ct.wDate <= @sCutOffDate) AND ct.wType = 'M'
                                GROUP BY ct.wAgentCodeIn, wCurrCode)
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay,
                                                   wCurMthPenalty, wCurDatePenalty, wTotPenalty, wFreezeAmt,
                                                   wMasterCasinoCreditAmt, wMthInterestAmt, wCurrCode)
                        SELECT        @sReportType,
                                      'H_MC',
                                      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      MAX( i.wCutOffDate ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN MAX( i.wDueDate )ELSE NULL END) AS wDueDate,
                                      SUM( i.wIOUAmt ) AS wTotIOUAmt,
                                      SUM( CASE WHEN @pShowLevel = 0 THEN i.wOutstandAmt ELSE i.wDnOutstandAmt END ) AS wTotOutstandAmt,
                                      SUM( CASE WHEN @pShowLevel = 0 THEN i.wOverDueAmt ELSE i.wDnOverDueAmt END ) AS wTotOverDueAmt,
                                      MAX(
                                          CASE WHEN @pShowLevel = 0 AND @pShowOverDue IN ( 'Y', 'I' ) THEN NULL ELSE
                                                                                                                    i.wMaxOverdueDay END ) AS wMaxOverdueDay,
                                      (CASE WHEN @pShowLevel = 0 OR @pShowOverDue = 'N' THEN NULL ELSE SUM( i.wDnPenalty )END) AS wCurMthPenalty,
                                      (CASE WHEN @pShowLevel = 0 OR @pShowOverDue = 'N' THEN NULL ELSE
                                                                                                      ISNULL(
                                                                                                          MAX(
                                                                                                              pc.wDnDayPenalty ),
                                                                                                          0 )END) AS wCurDatePenalty,
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE ISNULL( MAX( p.wTotPenalty ), 0 )END) AS wTotPenalty,
                                      SUM( CASE WHEN i.wRecType = 'D_MC' THEN i.wFreezeAmt ELSE 0 end) AS wFreezeAmt,--only get the distinct value
                                      (CASE WHEN @pShowLevel = 0 OR @pShowOverDue = 'N' THEN NULL ELSE
                                                                                                      ISNULL(
                                                                                                          MAX(
                                                                                                              cr.wMasterCasinoCreditAmt ),
                                                                                                          0 )END) AS wMasterCasinoCreditAmt,
                                      (CASE WHEN @pShowLevel = 0 OR @pShowOverDue = 'N' THEN NULL ELSE
                                                                                                      ISNULL(
                                                                                                          MAX(
                                                                                                              mi.wMthInterestAmt ),
                                                                                                          0 )END) AS wMthInterestAmt,
                                      i.wCurrCode
                        FROM          #sIOUWarnList i
                            LEFT JOIN TmpTotPenalty p
                                      ON p.wAgentCodeIn = i.wAgentCodeIn AND p.wCurrCode = i.wCurrCode
                            LEFT JOIN TmpCreditList cr
                                      ON cr.wAgentCodeIn = i.wAgentCodeIn AND cr.wCurrCode = i.wCurrCode
                            LEFT JOIN TmpMthInterestList mi
                                      ON mi.wAgentCodeIn = i.wAgentCodeIn AND mi.wCurrCode = i.wCurrCode
                            LEFT JOIN #sIOUPenalty_CurDate_MC pc
                                      ON pc.wAgentCodeIn = i.wAgentCodeIn AND pc.wCurrCode = i.wCurrCode
                        WHERE         ((@pShowLevel <> 0 AND i.wRecType = 'D_MC') OR (@pShowLevel = 0 AND i.wRecType = 'DD_MC'))
                        GROUP BY      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      i.wCurrCode;
                        WITH
                        TmpTotPenalty AS
                           (   SELECT         i.wAgentCodeIn, SUM( i.wDnTotPenalty ) AS wTotPenalty --Questing: no need check?? (@pShowOverDue = 'I' THEN wDnTotPenalty ELSE wDnMthPenalty) ??
                               FROM           #sIOUPenalty_MC i
                                   INNER JOIN dbo.eIOUTran t WITH (NOLOCK)
                                              ON i.wIOURid = t.RowID AND ISNULL( t.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                               GROUP BY       i.wAgentCodeIn),
                        TmpCreditList AS
                           (   SELECT   c.wAgentCodeIn,
                                        MAX( ISNULL( c.wMasterCasinoCreditAmt, 0 ) / @sBase ) AS wMasterCasinoCreditAmt
                               FROM     dbo.eCreditTran c WITH (NOLOCK)
                               WHERE    c.wCreateDate <= @sCutOffDate
                                    AND (c.wStatus = 'O' OR c.wUpdDt > @sCutOffDate)
                                    AND (c.wCurrCode = 'HKD') --2017-03-22 這裡的wCurrCode要用港幣，參考GetIOUWarnListRollex	
                               GROUP BY c.wAgentCodeIn)
                        INSERT INTO #sIOUWarnList (wReportType, wRecType, wAgentCodeIn, wAgentCode, wAgentName,
                                                   wAgentTelSMS, wSort1, wSort2, wSort3, wCutOffDate, wDueDate,
                                                   wTotIOUAmt, wTotOutstandAmt, wTotOverDueAmt, wMaxOverdueDay,
                                                   wCurMthPenalty, wCurDatePenalty, wTotPenalty, wFreezeAmt,
                                                   wMasterCasinoCreditAmt, wMthInterestAmt)
                        SELECT        @sReportType,
                                      'H',
                                      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3,
                                      MAX( i.wCutOffDate ),
                                      MAX( i.wDueDate ),
                                      SUM( i.wTotIOUAmt ),
                                      SUM( i.wTotOutstandAmt ),
                                      SUM( i.wTotOverDueAmt ),
                                      MAX( i.wMaxOverdueDay ),
                                      SUM( i.wCurMthPenalty ),
                                      MAX( i.wCurDatePenalty ),
                                      (CASE WHEN @pShowOverDue = 'N' THEN NULL ELSE ISNULL( MAX( p.wTotPenalty ), 0 )END) AS wTotPenalty,
                                      MAX( i.wFreezeAmt ),
                                      (CASE WHEN @pShowLevel = 0 OR @pShowOverDue = 'N' THEN NULL ELSE
                                                                                                      ISNULL(
                                                                                                          MAX(
                                                                                                              cr.wMasterCasinoCreditAmt ),
                                                                                                          0 )END) AS wMasterCasinoCreditAmt,
                                      MAX( i.wMthInterestAmt )
                        FROM          #sIOUWarnList i
                            LEFT JOIN TmpTotPenalty p
                                      ON p.wAgentCodeIn = i.wAgentCodeIn
                            LEFT JOIN TmpCreditList cr
                                      ON cr.wAgentCodeIn = i.wAgentCodeIn
                        WHERE         i.wRecType = 'H_MC'
                        GROUP BY      i.wAgentCodeIn,
                                      i.wAgentCode,
                                      i.wAgentName,
                                      i.wAgentTelSMS,
                                      i.wSort1,
                                      i.wSort2,
                                      i.wSort3;

                    -- PRINT 'finish h: ' + (CONVERT( VARCHAR(24), GETDATE(), 121 ));
                    END;
                END;
            END;
        END;
        -- result at end
        -- SELECT wRecType,wAgentCodeIn,wIOURid,wRefNo,* FROM #sIOUWarnList ORDER BY 1,2,3,4; --testing

        -- Report No need get
        -------------------------------------------------------------------------------------------------------------
        -- Generate SMS Message
        IF @pGenSMS = 'Y'
        BEGIN
            DECLARE @sTemplate_Hdr     NVARCHAR(1000),
                    @sTemplate_Dtl     NVARCHAR(1000),
                    @sTemplate_Hdr_Eng NVARCHAR(1000),
                    @sTemplate_Dtl_Eng NVARCHAR(1000),
                    @sSMS              NVARCHAR(MAX),
                    @sSMS_Dtl          NVARCHAR(4000),
                    @sSMS_DtlTmp       NVARCHAR(4000);
            DECLARE @sTemplate_MultiCurrAmt           NVARCHAR(1000),
                    @sTemplate_MultiCurrAmt_Eng       NVARCHAR(1000),
                    @sSMS_MultiCurrAmt                NVARCHAR(4000),
                    @sSMS_MultiCurrAmtTmp             NVARCHAR(4000),
                    @sTemplate_Dtl_MultiCurrAmt       NVARCHAR(1000),
                    @sTemplate_Dtl_MultiCurrAmt_Eng   NVARCHAR(1000),
                    @sSMS_Dtl_MultiCurrAmt            NVARCHAR(4000),
                    @sSMS_Dtl_MultiCurrAmtTmp         NVARCHAR(4000),
                    @sTemplate_MultiCurrAmt_Other     NVARCHAR(1000),
                    @sTemplate_MultiCurrAmt_Other_Eng NVARCHAR(1000),
                    @sSMS_MultiCurrAmt_Other          NVARCHAR(4000),
                    @sSMS_MultiCurrAmtTmp_Other       NVARCHAR(4000);
            DECLARE @sTemplate_MC_OsAmt           NVARCHAR(1000),
                    @sTemplate_MC_OsAmt_Eng       NVARCHAR(1000),
                    @sSMS_MC_OsAmt                NVARCHAR(4000),
                    @sSMS_MC_OsAmtTmp             NVARCHAR(4000),
                    @sTemplate_MC_DebtAmt         NVARCHAR(1000),
                    @sTemplate_MC_DebtAmt_Eng     NVARCHAR(1000),
                    @sSMS_MC_DebtAmt              NVARCHAR(4000),
                    @sSMS_MC_DebtAmtTmp           NVARCHAR(4000),
                    @sTemplate_MC_DueAmt          NVARCHAR(1000),
                    @sTemplate_MC_DueAmt_Eng      NVARCHAR(1000),
                    @sSMS_MC_DueAmt               NVARCHAR(4000),
                    @sSMS_MC_DueAmtTmp            NVARCHAR(4000),
                    @sTemplate_MC_FreezeAmt       NVARCHAR(1000),
                    @sTemplate_MC_FreezeAmt_Eng   NVARCHAR(1000),
                    @sSMS_MC_FreezeAmt            NVARCHAR(4000),
                    @sSMS_MC_FreezeAmtTmp         NVARCHAR(4000),
                    @sTemplate_MC_CreditAmt       NVARCHAR(1000),
                    @sTemplate_MC_CreditAmt_Eng   NVARCHAR(1000),
                    @sSMS_MC_CreditAmt            NVARCHAR(4000),
                    @sSMS_MC_CreditAmtTmp         NVARCHAR(4000),
                    @sTemplate_MC_DatePenalty     NVARCHAR(1000),
                    @sTemplate_MC_DatePenalty_Eng NVARCHAR(1000),
                    @sSMS_MC_DatePenalty          NVARCHAR(4000),
                    @sSMS_MC_DatePenaltyTmp       NVARCHAR(4000),
                    @sTemplate_MC_MthPenalty      NVARCHAR(1000),
                    @sTemplate_MC_MthPenalty_Eng  NVARCHAR(1000),
                    @sSMS_MC_MthPenalty           NVARCHAR(4000),
                    @sSMS_MC_MthPenaltyTmp        NVARCHAR(4000),
                    @sTemplate_MC_InterestAmt     NVARCHAR(1000),
                    @sTemplate_MC_InterestAmt_Eng NVARCHAR(1000),
                    @sSMS_MC_InterestAmt          NVARCHAR(4000),
                    @sSMS_MC_InterestAmtTmp       NVARCHAR(4000),
                    @sTemplate_Dtl_MC_OsAmt       NVARCHAR(1000),
                    @sTemplate_Dtl_MC_OsAmt_Eng   NVARCHAR(1000),
                    @sSMS_Dtl_MC_OsAmt            NVARCHAR(4000),
                    @sSMS_Dtl_MC_OsAmtTmp         NVARCHAR(4000),
                    @sTemplate_Dtl_MC_DueAmt      NVARCHAR(1000),
                    @sTemplate_Dtl_MC_DueAmt_Eng  NVARCHAR(1000),
                    @sSMS_Dtl_MC_DueAmt           NVARCHAR(4000),
                    @sSMS_Dtl_MC_DueAmtTmp        NVARCHAR(4000),
                    @sTemplate_Dtl_MC_Penalty     NVARCHAR(1000),
                    @sTemplate_Dtl_MC_Penalty_Eng NVARCHAR(1000),
                    @sSMS_Dtl_MC_Penalty          NVARCHAR(4000),
                    @sSMS_Dtl_MC_PenaltyTmp       NVARCHAR(4000);
            DECLARE @sTemplate_PenaltyDtl     NVARCHAR(1000),
                    @sTemplate_PenaltyDtl_Eng NVARCHAR(1000),
                    @sSMS_PenaltyDtlTmp       NVARCHAR(4000),
                    @cIOUType                 VARCHAR(10);
            DECLARE @sPrvDate DATETIME;
            DECLARE @cReportType            NVARCHAR(20),
                    @cAgentCode             NVARCHAR(20),
                    @cAgentCodeIn           VARCHAR(14),
                    @cAgentCode_Display     NVARCHAR(30),
                    @cIOUDateStr            VARCHAR(10),
                    @cOverDueAmt            NUMERIC(18, 4),
                    @cMaxOverDueDay         INT,
                    @cDueDateStr            VARCHAR(10),
                    @cLineGrp               NVARCHAR(10),
                    @cWrittenLang           VARCHAR(50),
                    @cCutOffDateStr         VARCHAR(10),
                    @cTotPenalty            NUMERIC(18, 4),
                    @cShareGrp              NVARCHAR(10),
                    @cFreezeAmt             NUMERIC(18, 4),
                    @cMasterCasinoCreditAmt NUMERIC(18, 4),
                    @cMthInterestAmt        NUMERIC(18, 4),
                    @cBadDebtAmt            NUMERIC(18, 4),
                    @cCurDatePenalty        NUMERIC(18, 4),
                    @cCurMthPenalty         NUMERIC(18, 4),
                    @cIOUAmt                NUMERIC(18, 4);
            DECLARE @cMultiCurr_OutstandAmt      NUMERIC(18, 4),
                    @cMultiCurr_CurrCodeName     NVARCHAR(20),
                    @cMultiCurr_CurrCodeName_Eng NVARCHAR(20),
                    @cMultiCurr_Amt              NUMERIC(18, 4),
                    @cMultiCurr_Penalty          NUMERIC(18, 4),
                    @cMultiCurr_Day              INT;
            DECLARE @cMultiCurr_OsAmt       NUMERIC(18, 4),
                    @cMultiCurr_DebtAmt     NUMERIC(18, 4),
                    @cMultiCurr_DueAmt      NUMERIC(18, 4),
                    @cMultiCurr_FreezeAmt   NUMERIC(18, 4),
                    @cMultiCurr_CreditAmt   NUMERIC(18, 4),
                    @cMultiCurr_DatePenalty NUMERIC(18, 4),
                    @cMultiCurr_MthPenalty  NUMERIC(18, 4),
                    @cMultiCurr_InterestAmt NUMERIC(18, 4);
            DECLARE @cDnAgentCode         NVARCHAR(20),
                    @cDnAgentCode_Display NVARCHAR(30),
                    @cDnAgentCodeIn       VARCHAR(14),
                    @cDnAgentCName        NVARCHAR(30),
                    @cDnAgentEName        NVARCHAR(40),
                    @cDnIOUDateStr        VARCHAR(10),
                    @cDnIOUAmt            NUMERIC(18, 4),
                    @cDnOutstandAmt       NUMERIC(18, 4),
                    @cDnOverDueAmt        NUMERIC(18, 4),
                    @cMaxDnOverdueDay     INT,
                    @cDnPenalty           NUMERIC(18, 4);
            DECLARE @cCompName    NVARCHAR(30),
                    @cRefNo       VARCHAR(15),
                    @cOutStandAmt NUMERIC(18, 4),
                    @cOverDueDay  INT,
                    @cPenalty     NUMERIC(18, 4);
            DECLARE @cCageCName NVARCHAR(30), @cCageEName NVARCHAR(30), @cPreCageName NVARCHAR(30);
            DECLARE @sCompanyGrpName     NVARCHAR(30),
                    @sCompanyGrpId       VARCHAR(30),
                    @sPenaltyDecPls      INT,
                    @sCompanyGrpName_ENG NVARCHAR(30);
            DECLARE @sAcctPhoneNo_LineA     VARCHAR(50),
                    @sAcctPhoneNo_LineOther VARCHAR(50),
                    @sDeptmentName          NVARCHAR(40),
                    @sDeptmentName_Eng      NVARCHAR(40);
            SELECT @sCompanyGrpName = wValue
            FROM   dbo.mSysTable
            WHERE  wItemCode = 'COMPANY_GROUP';
            SELECT @sCompanyGrpId = wValue
            FROM   dbo.mSysTable
            WHERE  wItemCode = 'COMPANY_GROUP_ID';
            SELECT @sCompanyGrpName_ENG = wValue
            FROM   dbo.mSysTable
            WHERE  wItemCode = 'COMPANY_GROUP_ENG';
            SET @sPenaltyDecPls = 4;
            SET @sAcctPhoneNo_LineA = '';
            SET @sAcctPhoneNo_LineOther = '';
            SET @sDeptmentName = N'中央信貸部';
            SET @sDeptmentName_Eng = N'Central Credit Hotline: ';
            IF (@sCompanyGrpId = 'SUNCITY' AND @pLineGrp = '')
            BEGIN
                -- SET @sCompanyGrpName = @sCompanyGrpName;
                SET @sPenaltyDecPls = 1;
                SET @sAcctPhoneNo_LineA = '(+63) 2 8912 9999';
                SET @sAcctPhoneNo_LineOther = '(+63) 2 8912 9999';
            END;

            --2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
            --因為COMPANY_GROUP， COMPANY_GROUP_ID，COMPANY_GROUP_ENG 多個地方用，又和SMS不同，所以這裡先寫死
            IF @sIsTelb = 'Y'
            BEGIN
                SET @sCompanyGrpName = N'';
                SET @sCompanyGrpName_ENG = N'';
                SET @sDeptmentName = N'貸款部';
                SET @sDeptmentName_Eng = N'Credit Hotline: ';
                SET @sAcctPhoneNo_LineA = '(+63) 2 8912 9999';
                SET @sAcctPhoneNo_LineOther = '(+63) 2 8912 9999';
            END;
            ---
            SET @sPrvDate = DATEADD( DAY, -1, @pDate );
            -----------------------------------------------------------------------------------------------------------
            /*********************************************************************************************************/
            /******* 未到期簽賬 (戶口/股東) *********/
            IF (@pShowOverDue = 'N')
            BEGIN
                -- (?天後/當天)到期簽賬
                IF @pShowSubLevel = 'N'
                BEGIN
                    SET @sTemplate_Hdr
                        = N'您好,截到<wWarnDate>閣下'
                          + (CASE WHEN @pOverDueDays IS NULL THEN N'今天到期'
                                  WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: '
                          + CHAR( 13 ) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'<wAgentCode> 簽賬共 <MULTI_CURR_AMT>' + CHAR( 13 ) + N'若有疑問,歡迎致電' + @sCompanyGrpName
                          + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 ) + N'辦公時間: 10:00至19:30';

                    --  <wTotOutstandAmt> 萬
                    SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOutstandAmt> 萬,';

                    -- ENG Version
                    SET @sTemplate_Hdr_Eng
                        = N'This is to inform you that '
                          + (CASE WHEN @pOverDueDays IS NULL THEN N'today you have overdue marker(s) '
                                  WHEN @pOverDueDays = 0 THEN N'today you have overdue marker(s) ' ELSE
                                                                                                       N'will have overdue markers(s) <wOverDueDays> days later ' END)
                          + N'(by <wWarnDate>): ' + CHAR( 13 )
                          + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'The balance of <wAgentCode> is <MULTI_CURR_AMT>' + CHAR( 13 ) + N'For enquires, please contact '
                          + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + CHAR( 13 )
                          + N'Office hour: 10:00-19:30 ';

                    --  <wTotOutstandAmt> 萬
                    SET @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s).,';
                END;
                ELSE
                BEGIN
                    SET @sTemplate_Hdr
                        = N'您好,截到<wWarnDate>' + N'您的下線'
                          + (CASE WHEN @pOverDueDays IS NULL THEN N'今天到期'
                                  WHEN @pOverDueDays = 0 THEN N'今天到期' ELSE N'<wOverDueDays>天後到期' END) + N'簽賬提示: '
                          + CHAR( 13 ) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'<SMS_DETAIL>'      + (CASE WHEN @pOverDueDays IS NULL THEN N''
                                                 WHEN @pOverDueDays = 0 THEN N'' ELSE N'於<wDueDate>到期' + CHAR( 13 )END)
                          + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'若有疑問,歡迎致電'         + @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 )
                          + N'辦公時間: 10:00至19:30';
                    SET @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 簽賬共 <DTL_MULTI_CURR_AMT>';
                    --<wDnOutstandAmt> 萬
                    SET @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wDnOutstandAmt> 萬,';

                    -- ENG Version
                    SET @sTemplate_Hdr_Eng
                        = N'This is to inform you that your sub-agent '
                          + (CASE WHEN @pOverDueDays IS NULL THEN N'today have overdue marker(s) '
                                  WHEN @pOverDueDays = 0 THEN N'today have overdue marker(s) ' ELSE
                                                                                                   N'will have overdue marker(s) <wOverDueDays> days later ' END)
                          + N'(by <wWarnDate>): ' + CHAR( 13 )
                          + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'<SMS_DETAIL>'
                          + (CASE WHEN @pOverDueDays IS NULL THEN N'expire on <wDueDate>'
                                  WHEN @pOverDueDays = 0 THEN N'expire on <wDueDate>' ELSE
                                                                                          N'and will be expired on <wDueDate>' END)
                          + CHAR( 13 ) + --@pOverDueDays is null 參考GetSpecialIOUWarnList 2017-04-10
                    N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng
                          + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30 ';
                    SET @sTemplate_Dtl_Eng = N'<wDnAgentCode> <wDnAgentCName> have <DTL_MULTI_CURR_AMT>';
                    --<wDnOutstandAmt> 萬
                    SET @sTemplate_Dtl_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wDnOutstandAmt> marker(s),';
                END;
                -- Generate
                DECLARE smscursor CURSOR FOR
                    SELECT         s.wReportType,
                                   s.wAgentCode,
                                   s.wAgentCodeIn,
                                   CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                   s.wTotOutstandAmt,
                                   ISNULL( s.wMaxOverdueDay, 0 ) * (CASE WHEN s.wMaxOverdueDay < 0 THEN -1 ELSE 1 END) AS wMaxOverdueDay,
                                   CONVERT( VARCHAR(10), s.wDueDate, 112 ) AS wDueDateStr,
                                   m.wLineGrp,
                                   m.wWrittenLang,
                                   m.wAgentCode_Display
                    FROM           #sIOUWarnList s
                        INNER JOIN dbo.mAgent m
                                   ON m.wAgentCodeIn = s.wAgentCodeIn
                    WHERE          s.wRecType = 'H'
                    ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                OPEN smscursor;
                FETCH NEXT FROM smscursor
                INTO @cReportType,
                     @cAgentCode,
                     @cAgentCodeIn,
                     @cIOUDateStr,
                     @cOutStandAmt,
                     @cMaxOverDueDay,
                     @cDueDateStr,
                     @cLineGrp,
                     @cWrittenLang,
                     @cAgentCode_Display;
                WHILE @@FETCH_STATUS = 0
                BEGIN

                    IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                    BEGIN -- Checking agent main lang for sms format
                        SET @sSMS = REPLACE( @sTemplate_Hdr, '<wAgentCode>', ISNULL( @cAgentCode, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wWarnDate>',
                                  ISNULL( --cast(cast(substring(@sCutOffDateStr,1,4) as int) as varchar)+'年'+
                                      CAST(CAST(SUBSTRING( @sCutOffDateStr, 5, 2 ) AS INT) AS NVARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @sCutOffDateStr, 7, 2 ) AS INT) AS NVARCHAR) + N'日', '' ));
                        IF (ISNULL( @pOverDueDays, 0 ) != 0)
                        BEGIN
                            SET @sSMS = REPLACE( @sSMS, '<wOverDueDays>', CAST(ABS( @pOverDueDays ) AS VARCHAR));
                        END;
                        --Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(cast(cast(substring(@cIOUDateStr,5,2) as int) as nvarchar)+N'月'+
                        --												cast(cast(substring(@cIOUDateStr,7,2) as int) as nvarchar)+N'日',''))
                        -----轉為多貨幣顯示
                        -----Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
                        --Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wDueDate>',
                                  ISNULL(
                                      CAST(CAST(SUBSTRING( @cDueDateStr, 5, 2 ) AS INT) AS NVARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @cDueDateStr, 7, 2 ) AS INT) AS NVARCHAR) + N'日', '' ));
                    END;
                    ELSE
                    BEGIN
                        SET @sSMS = REPLACE( @sTemplate_Hdr_Eng, '<wAgentCode>', ISNULL( @cAgentCode_Display, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wWarnDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@sCutOffDateStr AS DATE), 103 ), '' ));
                        IF (ISNULL( @pOverDueDays, 0 ) != 0)
                        BEGIN
                            SET @sSMS = REPLACE( @sSMS, '<wOverDueDays>', CAST(ABS( @pOverDueDays ) AS VARCHAR));
                        END;
                        --Set @sSMS = REPLACE(@sSMS, '<wIOUDate>', isnull(cast(cast(substring(@cIOUDateStr,5,2) as int) as nvarchar)+N'月'+
                        --												cast(cast(substring(@cIOUDateStr,7,2) as int) as nvarchar)+N'日',''))
                        -----轉為多貨幣顯示
                        -----Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutstandAmt, default, default))
                        --Set @sSMS = REPLACE(@sSMS, '<wMaxOverDueDays>', isnull(convert(varchar(5), @cMaxOverDueDay),''))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wDueDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@cDueDateStr AS DATE), 103 ), '' ));
                    END;
                    SET @sSMS
                        = REPLACE(
                              @sSMS, '<wAcctDeptPhoneNo>',
                              (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    --轉為多貨幣顯示
                    IF @pShowSubLevel = 'N'
                    BEGIN
                        SET @sSMS_MultiCurrAmt = N'';
                        DECLARE sms_osamt_cursor CURSOR FOR
                            SELECT              s.wTotOutstandAmt, ISNULL( c.wCName, s.wCurrCode ), s.wCurrCode
                            FROM                #sIOUWarnList s
                                LEFT OUTER JOIN dbo.mCurrency AS c
                                                ON c.wCurrCode = s.wCurrCode
                            WHERE               s.wRecType = 'H_MC'
                                            AND s.wReportType = @cReportType
                                            AND s.wAgentCodeIn = @cAgentCodeIn;
                        OPEN sms_osamt_cursor;
                        FETCH NEXT FROM sms_osamt_cursor
                        INTO @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                            BEGIN -- Checking agent main lang for sms format
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE(
                                          @sTemplate_MultiCurrAmt, '<wTotOutstandAmt>',
                                          dbo.FormatNumber( @cMultiCurr_OutstandAmt, DEFAULT, DEFAULT ));
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                            END;
                            ELSE
                            BEGIN
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE(
                                          @sTemplate_MultiCurrAmt_Eng, '<wTotOutstandAmt>',
                                          dbo.FormatNumber( @cMultiCurr_OutstandAmt / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                            END;
                            SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + N' ' + @sSMS_MultiCurrAmtTmp;

                            FETCH NEXT FROM sms_osamt_cursor
                            INTO @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                        END;

                        CLOSE sms_osamt_cursor;
                        DEALLOCATE sms_osamt_cursor;
                        SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_AMT>', @sSMS_MultiCurrAmt );
                    END;
                    -----end多貨幣顯示-----------------------------------
                    ------------------------------------------------------------------------------------------------------------
                    ELSE IF @pShowSubLevel IN ( 'Y', 'D' )
                    BEGIN --直接授信（包括下線） 和 股東（包括下線）
                        PRINT ('@pShowSubLevel');
                        PRINT (@cReportType);
                        PRINT (@cAgentCodeIn);
                        --select * from #sIOUWarnList;
                        SET @sSMS_Dtl = N'';
                        DECLARE smsdtlcursor CURSOR FOR
                            SELECT         s.wDnAgentCode,
                                           s.wDnAgentName,
                                           CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                           s.wDnOutstandAmt,
                                           m.wAgentCode_Display,
                                           m.wEName
                            FROM           #sIOUWarnList s
                                INNER JOIN dbo.mAgent m
                                           ON m.wAgentCodeIn = s.wDnAgentCodeIn
                            WHERE          s.wRecType = 'D' AND s.wReportType = @cReportType AND s.wAgentCodeIn = @cAgentCodeIn
                            ORDER BY       s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo;
                        OPEN smsdtlcursor;
                        FETCH NEXT FROM smsdtlcursor
                        INTO @cDnAgentCode,
                             @cDnAgentCName,
                             @cDnIOUDateStr,
                             @cDnOutstandAmt,
                             @cDnAgentCode_Display,
                             @cDnAgentEName;
                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            PRINT ('----');
                            IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                            BEGIN
                                SET @sSMS_DtlTmp
                                    = REPLACE( @sTemplate_Dtl, '<wDnAgentCode>', ISNULL( @cDnAgentCode, '' ));
                                --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                                --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
                                SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wDnIOUDate>',
                                          ISNULL(
                                              CAST(CAST(SUBSTRING( @cDnIOUDateStr, 5, 2 ) AS INT) AS NVARCHAR) + N'月'
                                              + CAST(CAST(SUBSTRING( @cDnIOUDateStr, 7, 2 ) AS INT) AS NVARCHAR) + N'日',
                                              '' ));
                            END;
                            ELSE
                            BEGIN
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_Eng, '<wDnAgentCode>', ISNULL( @cDnAgentCode_Display, '' ));
                                --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                                --	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
                                SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wDnIOUDate>',
                                          ISNULL( CONVERT( VARCHAR(10), CAST(@cDnIOUDateStr AS DATE), 103 ), '' ));
                            END;
                            --轉為多語言 
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))

                            --轉為多貨幣顯示
                            SET @sSMS_Dtl_MultiCurrAmt = N'';
                            DECLARE sms_dtl_osamt_cursor CURSOR FOR
                                SELECT              s.wDnOutstandAmt, ISNULL( c.wCName, s.wCurrCode ), s.wCurrCode
                                FROM                #sIOUWarnList s
                                    LEFT OUTER JOIN dbo.mCurrency AS c
                                                    ON c.wCurrCode = s.wCurrCode
                                WHERE               s.wRecType = 'D_MC'
                                                AND s.wReportType = @cReportType
                                                AND s.wAgentCodeIn = @cAgentCodeIn
                                                AND s.wDnAgentCode = @cDnAgentCode;
                            OPEN sms_dtl_osamt_cursor;
                            FETCH NEXT FROM sms_dtl_osamt_cursor
                            INTO @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                            WHILE @@FETCH_STATUS = 0
                            BEGIN
                                IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                                BEGIN
                                    SET @sSMS_Dtl_MultiCurrAmtTmp
                                        = REPLACE(
                                              @sTemplate_Dtl_MultiCurrAmt, '<wDnOutstandAmt>',
                                              dbo.FormatNumber( @cMultiCurr_OutstandAmt, DEFAULT, DEFAULT ));
                                    SET @sSMS_Dtl_MultiCurrAmtTmp
                                        = REPLACE(
                                              @sSMS_Dtl_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                                END;
                                ELSE
                                BEGIN
                                    SET @sSMS_Dtl_MultiCurrAmtTmp
                                        = REPLACE(
                                              @sTemplate_Dtl_MultiCurrAmt_Eng, '<wDnOutstandAmt>',
                                              dbo.FormatNumber( @cMultiCurr_OutstandAmt / 100, DEFAULT, DEFAULT ));
                                    SET @sSMS_Dtl_MultiCurrAmtTmp
                                        = REPLACE(
                                              @sSMS_Dtl_MultiCurrAmtTmp, '<wCurrCodeName>',
                                              @cMultiCurr_CurrCodeName_Eng );
                                END;
                                SET @sSMS_Dtl_MultiCurrAmt = @sSMS_Dtl_MultiCurrAmt + N' ' + @sSMS_Dtl_MultiCurrAmtTmp;
                                FETCH NEXT FROM sms_dtl_osamt_cursor
                                INTO @cMultiCurr_OutstandAmt, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                            END;

                            CLOSE sms_dtl_osamt_cursor;
                            DEALLOCATE sms_dtl_osamt_cursor;

                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<DTL_MULTI_CURR_AMT>', @sSMS_Dtl_MultiCurrAmt );
                            -----end多貨幣顯示-----------------------------------

                            SET @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + CHAR( 13 );
                            ----
                            FETCH NEXT FROM smsdtlcursor
                            INTO @cDnAgentCode,
                                 @cDnAgentCName,
                                 @cDnIOUDateStr,
                                 @cDnOutstandAmt,
                                 @cDnAgentCode_Display,
                                 @cDnAgentEName;
                        END;
                        CLOSE smsdtlcursor;
                        DEALLOCATE smsdtlcursor;
                    END;
                    ------------------------------------------------------------------------------------------------------------				
                    --select @sSMS_Dtl, @sSMS
                    SET @sSMS = REPLACE( @sSMS, '<SMS_DETAIL>', ISNULL( @sSMS_Dtl, '' ));
                    INSERT INTO #sIOUWarnSMS SELECT @cAgentCodeIn, @cAgentCode, @sSMS, '';
                    --Select @sSMS
                    ---
                    FETCH NEXT FROM smscursor
                    INTO @cReportType,
                         @cAgentCode,
                         @cAgentCodeIn,
                         @cIOUDateStr,
                         @cOutStandAmt,
                         @cMaxOverDueDay,
                         @cDueDateStr,
                         @cLineGrp,
                         @cWrittenLang,
                         @cAgentCode_Display;
                END;
                CLOSE smscursor;
                DEALLOCATE smscursor;
            END;
            -----------------------------------------------------------------------------------------------------------
            /*********************************************************************************************************/
            /******* 過期簽賬 (戶口) *********/
            ELSE IF (@pShowOverDue = 'Y' AND @pShowSubLevel = 'N')
            BEGIN
                SET @sTemplate_Hdr
                    = N'您好,截到<wCutOffDate> 閣下<wAgentCode>逾期簽賬共 <MULTI_CURR_AMT>費用共 <MULTI_CURR_AMT_OTHER>' + CHAR( 13 )
                      + N'<SMS_DETAIL>' + N'若有疑問,歡迎致電' + @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>'
                      + CHAR( 13 ) + N'辦公時間: 10:00至19:30';
                SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotOverDueAmt> 萬,';
                SET @sTemplate_MultiCurrAmt_Other = N'<wCurrCodeName> <wTotPenalty> 萬,';

                SET @sTemplate_Hdr_Eng
                    = N'This is to inform you that <wAgentCode> have overdue marker(s) <MULTI_CURR_AMT>' + CHAR( 13 )
                      + N'and charge is <MULTI_CURR_AMT_OTHER> (by <wCutOffDate>):' + CHAR( 13 ) + N'<SMS_DETAIL>'
                      + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng
                      + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30';
                SET @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt> million(s) ';
                SET @sTemplate_MultiCurrAmt_Other_Eng = N'(<wCurrCodeName>) <wTotPenalty> misllion(s) ';
                IF @sIsTelb = 'Y'
                BEGIN
                    SET @sTemplate_Dtl = N'<wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, <PENALTY_DETAIL>';
                    SET @sTemplate_Dtl_Eng = N'<wRefNo>,<wOutStandAmt> million(s),<PENALTY_DETAIL>';
                END;
                ELSE
                BEGIN
                    SET @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>,<wCurrCodeName> <wOutStandAmt> 萬, <PENALTY_DETAIL>';
                    SET @sTemplate_Dtl_Eng
                        = N'<wCageCName>marker number <wRefNo>,<wOutStandAmt> million(s),<PENALTY_DETAIL>';
                END;
                SET @sTemplate_PenaltyDtl = N'逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,';
                SET @sTemplate_PenaltyDtl_Eng
                    = N'<wOverDueDay> days overdue,charge <wCurrCodeName> <wPenalty> millions(s),';

                -- Generate
                DECLARE smscursor CURSOR FOR
                    -- 只顯示本月有罰息之IOU
                    WITH
                    TmpWarnDtl AS
                       (
                           SELECT         DISTINCT
                                          s.wAgentCodeIn,
                                          m.wCName AS wAgentCName,
                                          m.wLineGrp AS wLineGrp,
                                          m.wWrittenLang,
                                          m.wAgentCode_Display
                           FROM           #sIOUWarnList s
                               INNER JOIN dbo.mAgent m
                                          ON m.wAgentCodeIn = s.wAgentCodeIn
                           WHERE          s.wRecType = 'DD' AND s.wOverDueAmt <> 0 AND s.wPenalty > 0)
                    SELECT         s.wReportType,
                                   s.wAgentCode,
                                   s.wAgentCodeIn,
                                   CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                   s.wTotOverDueAmt,
                                   s.wTotPenalty,
                                   wd.wLineGrp,
                                   wd.wWrittenLang,
                                   wd.wAgentCode_Display
                    FROM           #sIOUWarnList s
                        INNER JOIN TmpWarnDtl wd
                                   ON wd.wAgentCodeIn = s.wAgentCodeIn
                    WHERE          s.wRecType = 'H'
                    ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                OPEN smscursor;
                FETCH NEXT FROM smscursor
                INTO @cReportType,
                     @cAgentCode,
                     @cAgentCodeIn,
                     @cCutOffDateStr,
                     @cOverDueAmt,
                     @cTotPenalty,
                     @cLineGrp,
                     @cWrittenLang,
                     @cAgentCode_Display;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr, '<wCutOffDate>',
                                  ISNULL(
                                      CAST(CAST(SUBSTRING( @cCutOffDateStr, 5, 2 ) AS INT) AS VARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @cCutOffDateStr, 7, 2 ) AS INT) AS VARCHAR) + N'日', '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode, '' ));
                        --轉為多貨幣
                        --Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
                        --Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ELSE
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr_Eng, '<wCutOffDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@cCutOffDateStr AS DATE), 103 ), '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode_Display, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;

                    -------轉為多貨幣顯示
                    SET @sSMS_MultiCurrAmt = N'';
                    SET @sSMS_MultiCurrAmt_Other = N'';
                    DECLARE sms_amt_cursor CURSOR FOR WITH
                                                      TmpWarnDtl AS
                                                         (
                                                             SELECT         DISTINCT
                                                                            s.wAgentCodeIn,
                                                                            m.wCName AS wAgentCName,
                                                                            m.wLineGrp AS wLineGrp
                                                             FROM           #sIOUWarnList s
                                                                 INNER JOIN dbo.mAgent m
                                                                            ON m.wAgentCodeIn = s.wAgentCodeIn
                                                             WHERE          s.wRecType = 'DD_MC'
                                                                        AND s.wOverDueAmt <> 0
                                                                        AND s.wPenalty > 0)
                        SELECT              s.wTotOverDueAmt, s.wTotPenalty, ISNULL( c.wCName, s.wCurrCode ), s.wCurrCode
                        FROM                #sIOUWarnList s
                            INNER JOIN      TmpWarnDtl wd
                                            ON wd.wAgentCodeIn = s.wAgentCodeIn
                            LEFT OUTER JOIN dbo.mCurrency AS c
                                            ON c.wCurrCode = s.wCurrCode
                        WHERE               s.wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
                        ORDER BY            s.wReportType, s.wSort1, s.wSort2, s.wSort3;

                    OPEN sms_amt_cursor;
                    FETCH NEXT FROM sms_amt_cursor
                    INTO @cMultiCurr_Amt, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                        BEGIN
                            SET @sSMS_MultiCurrAmtTmp
                                = REPLACE(
                                      @sTemplate_MultiCurrAmt, '<wTotOverDueAmt>',
                                      dbo.FormatNumber( @cMultiCurr_Amt, DEFAULT, DEFAULT ));
                            SET @sSMS_MultiCurrAmtTmp
                                = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            SET @sSMS_MultiCurrAmtTmp_Other
                                = REPLACE(
                                      @sTemplate_MultiCurrAmt_Other, '<wTotPenalty>',
                                      dbo.FormatNumber( @cMultiCurr_Penalty, DEFAULT, DEFAULT ));
                            SET @sSMS_MultiCurrAmtTmp_Other
                                = REPLACE( @sSMS_MultiCurrAmtTmp_Other, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                        END;
                        ELSE
                        BEGIN
                            SET @sSMS_MultiCurrAmtTmp
                                = REPLACE(
                                      @sTemplate_MultiCurrAmt_Eng, '<wTotOverDueAmt>',
                                      dbo.FormatNumber( @cMultiCurr_Amt / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MultiCurrAmtTmp
                                = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            SET @sSMS_MultiCurrAmtTmp_Other
                                = REPLACE(
                                      @sTemplate_MultiCurrAmt_Other_Eng, '<wTotPenalty>',
                                      dbo.FormatNumber( @cMultiCurr_Penalty / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MultiCurrAmtTmp_Other
                                = REPLACE( @sSMS_MultiCurrAmtTmp_Other, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                        END;

                        SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + N' ' + @sSMS_MultiCurrAmtTmp;
                        SET @sSMS_MultiCurrAmt_Other = @sSMS_MultiCurrAmt_Other + N' ' + @sSMS_MultiCurrAmtTmp_Other;

                        FETCH NEXT FROM sms_amt_cursor
                        INTO @cMultiCurr_Amt,
                             @cMultiCurr_Penalty,
                             @cMultiCurr_CurrCodeName,
                             @cMultiCurr_CurrCodeName_Eng;
                    END;

                    CLOSE sms_amt_cursor;
                    DEALLOCATE sms_amt_cursor;

                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_AMT>', @sSMS_MultiCurrAmt );
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_AMT_OTHER>', @sSMS_MultiCurrAmt_Other );
                    -----end多貨幣顯示-----------------------------------
                    ------------------------------------------------------------------------------------------------------------
                    SET @sSMS_Dtl = N'';
                    SET @cPreCageName = NULL;
                    DECLARE smsdtlcursor CURSOR FOR
                        --Select s.wCompName, s.wRefNo, s.wOutstandAmt, s.wOverdueDay, s.wPenalty
                        SELECT         s.wCageCName,
                                       ca.wEName,
                                       s.wRefNo,
                                       s.wOutstandAmt,
                                       s.wOverdueDay,
                                       s.wPenalty,
                                       ISNULL( c.wCName, s.wCurrCode ),
                                       s.wCurrCode,
                                       s.wIOUType
                        FROM           #sIOUWarnList s
                            INNER JOIN dbo.mCage ca
                                       ON ca.wCageCodeIn = s.wCageCodeIn
                            LEFT JOIN  dbo.mCurrency c
                                       ON c.wCurrCode = s.wCurrCode
                        WHERE          s.wRecType = 'DD_MC'
                                   AND s.wOverDueAmt <> 0
                                   AND s.wPenalty > 0
                                   AND s.wReportType = @cReportType
                                   AND s.wAgentCodeIn = @cAgentCodeIn
                        ORDER BY       s.wReportType, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wOverdueDay, s.wRecType, s.wRefNo;
                    OPEN smsdtlcursor;
                    --FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
                    FETCH NEXT FROM smsdtlcursor
                    INTO @cCageCName,
                         @cCageEName,
                         @cRefNo,
                         @cOutStandAmt,
                         @cOverDueDay,
                         @cPenalty,
                         @cMultiCurr_CurrCodeName,
                         @cMultiCurr_CurrCodeName_Eng,
                         @cIOUType;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                        BEGIN
                            IF @cPreCageName IS NULL OR @cPreCageName <> @cCageCName
                            BEGIN
                                SET @cPreCageName = ISNULL( @cCageCName, '' );
                                SET @sSMS_DtlTmp
                                    = REPLACE( @sTemplate_Dtl, '<wCageCName>', CONCAT( @cPreCageName, '-' ));
                            END;
                            ELSE
                            BEGIN
                                SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wCageCName>', '' );
                            END;
                            --Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))

                            --轉為多貨幣
                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wOutStandAmt>',
                                      dbo.FormatNumber( @cOutStandAmt, DEFAULT, DEFAULT ));
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty, default, default))
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE(
                                      @sTemplate_PenaltyDtl, '<wOverDueDay>',
                                      ISNULL( CONVERT( VARCHAR(5), @cOverDueDay ), '' ));
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE(
                                      @sSMS_PenaltyDtlTmp, '<wPenalty>',
                                      dbo.FormatNumber( @cPenalty, DEFAULT, DEFAULT ));
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE( @sSMS_PenaltyDtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                        END;
                        ELSE
                        BEGIN
                            IF @cPreCageName IS NULL OR @cPreCageName <> @cCageEName
                            BEGIN
                                SET @cPreCageName = ISNULL( @cCageEName, '' );
                                SET @sSMS_DtlTmp
                                    = REPLACE( @sTemplate_Dtl, '<wCageCName>', CONCAT( @cPreCageName, ' – ' ));
                            END;
                            ELSE
                            BEGIN
                                SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wCageCName>', '' );
                            END;
                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wOutStandAmt>',
                                      dbo.FormatNumber( @cOutStandAmt / 100, DEFAULT, DEFAULT ));
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wOverDueDay>', isnull(convert(varchar(5), @cOverDueDay),''))
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber(@cPenalty / 100, default, default))
                            SET @sSMS_DtlTmp
                                = REPLACE( @sSMS_DtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE(
                                      @sTemplate_PenaltyDtl_Eng, '<wOverDueDay>',
                                      ISNULL( CONVERT( VARCHAR(5), @cOverDueDay ), '' ));
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE(
                                      @sSMS_PenaltyDtlTmp, '<wPenalty>',
                                      dbo.FormatNumber( @cPenalty / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_PenaltyDtlTmp
                                = REPLACE( @sSMS_PenaltyDtlTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                        END; --Set Common value
                        SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wRefNo>', ISNULL( @cRefNo, '' ));
                        SET @sSMS_DtlTmp
                            = REPLACE(
                                  @sSMS_DtlTmp, '<PENALTY_DETAIL>',
                                  IIF(ISNULL( @cIOUType, '' ) = 'CH', '', ISNULL( @sSMS_PenaltyDtlTmp, '' ))); --2020-06-19 OP#39092,個人借貸單不顯示罰息
                        --2017-03-22 Dtl不需要再分多貨幣了，一種貨幣對應一條記錄
                        --Dtl 轉為多貨幣顯示
                        --SET @sSMS_Dtl_MultiCurrAmt = '';
                        --DECLARE sms_dtl_amt_cursor CURSOR FOR
                        --	SELECT s.wOutstandAmt,s.wOverdueDay, s.wPenalty, c.wCName
                        --		From #sIOUWarnList s LEFT OUTER JOIN dbo.mCurrency AS c ON c.wCurrCode = s.wCurrCode
                        --			Where wRecType = 'DD_MC' And wOverDueAmt <> 0 And s.wPenalty > 0 And wReportType = @cReportType And wAgentCodeIn = @cAgentCodeIn AND
                        --					s.wRefNo = @cRefNo
                        --			Order by c.wCName;
                        --OPEN sms_dtl_amt_cursor
                        --FETCH NEXT FROM sms_dtl_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Day, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName
                        --WHILE @@FETCH_STATUS = 0
                        --BEGIN
                        --	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sTemplate_Dtl_MultiCurrAmt,'<wOutStandAmt>', dbo.FormatNumber(@cMultiCurr_Amt, default, default));
                        --	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wOverDueDay>',  ISNULL(CONVERT(varchar(5), @cOverDueDay),''));
                        --	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wPenalty>',dbo.FormatNumber(@cMultiCurr_Penalty, default, default));
                        --	SET @sSMS_Dtl_MultiCurrAmtTmp = REPLACE(@sSMS_Dtl_MultiCurrAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName );
                        --	SET @sSMS_Dtl_MultiCurrAmt = @sSMS_Dtl_MultiCurrAmt + ' ' + @sSMS_Dtl_MultiCurrAmtTmp;

                        --	FETCH NEXT FROM sms_dtl_amt_cursor INTO  @cMultiCurr_Amt, @cMultiCurr_Day, @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName
                        --END

                        --CLOSE sms_dtl_amt_cursor;
                        --DEALLOCATE sms_dtl_amt_cursor;

                        --SET @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<DTL_MULTI_CURR_AMT>',@sSMS_Dtl_MultiCurrAmt);
                        -----end dtl多貨幣顯示-----------------------------------

                        SET @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + CHAR( 13 );
                        ----
                        --FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cOutStandAmt, @cOverDueDay, @cPenalty
                        FETCH NEXT FROM smsdtlcursor
                        INTO @cCageCName,
                             @cCageEName,
                             @cRefNo,
                             @cOutStandAmt,
                             @cOverDueDay,
                             @cPenalty,
                             @cMultiCurr_CurrCodeName,
                             @cMultiCurr_CurrCodeName_Eng,
                             @cIOUType;
                    END;
                    CLOSE smsdtlcursor;
                    DEALLOCATE smsdtlcursor;
                    ------------------------------------------------------------------------------------------------------------				
                    --select @sSMS_Dtl, @sSMS
                    SET @sSMS = REPLACE( @sSMS, '<SMS_DETAIL>', ISNULL( @sSMS_Dtl, '' ));
                    INSERT INTO #sIOUWarnSMS SELECT @cAgentCodeIn, @cAgentCode, @sSMS, '';
                    --Select @sSMS
                    ---
                    FETCH NEXT FROM smscursor
                    INTO @cReportType,
                         @cAgentCode,
                         @cAgentCodeIn,
                         @cCutOffDateStr,
                         @cOverDueAmt,
                         @cTotPenalty,
                         @cLineGrp,
                         @cWrittenLang,
                         @cAgentCode_Display;
                END;
                CLOSE smscursor;
                DEALLOCATE smscursor;
            END;
            -----------------------------------------------------------------------------------------------------------
            /*********************************************************************************************************/
            /******* 過期簽賬 (股東) *********/
            ELSE IF (@pShowOverDue = 'Y' AND @pShowSubLevel IN ( 'Y', 'D' ))
            BEGIN --股東（包括下線）和 直接授信（包括下線） 用相同的template
                --2019-08-15 11:00 OP#32722，UE罰息報表（現況及歸還）， UE 環球客戶SMS
                IF @sIsTelb = 'Y'
                BEGIN
                    IF @pShowSubLevel = 'D'
                    BEGIN
                        SET @sTemplate_Hdr
                            = N'您好,截到<wCutOffDate> 您的下線' + CHAR( 13 ) + N'<SMS_DETAIL>' + N'若有疑問,歡迎致電'
                              + @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 )
                              + N'辦公時間: 10:00至19:30';

                        SET @sTemplate_Hdr_Eng
                            = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + CHAR( 13 )
                              + N'<SMS_DETAIL>' + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' '
                              + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30';
                    END;
                    ELSE
                    BEGIN
                        SET @sTemplate_Hdr
                            = N'您好,截到<wCutOffDate> 您的下線' + CHAR( 13 ) + N'<SMS_DETAIL>' + N'<wShareGrp> 線本日逾期費用明細如下:'
                              + CHAR( 13 ) + N'總簽賬: <MULTI_CURR_OSAMT>' + CHAR( 13 ) + N'逾期簽賬: <MULTI_CURR_DUEAMT>'
                              + CHAR( 13 ) + N'凍結數: <MULTI_CURR_FREEZEAMT>' + CHAR( 13 )
                              + N'本月應收費用共 <MULTI_CURR_MTHPENALTY>' + CHAR( 13 ) + N'若有疑問,歡迎致電' + @sCompanyGrpName
                              + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 ) + N'辦公時間: 早上10:00至19:30';

                        SET @sTemplate_Hdr_Eng
                            = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + CHAR( 13 )
                              + N'<SMS_DETAIL>' + N'Outstanding balance: <MULTI_CURR_OSAMT>' + CHAR( 13 )
                              + N'Overdue marker(s): <MULTI_CURR_DUEAMT>' + CHAR( 13 )
                              + N'Freeze amount: <MULTI_CURR_FREEZEAMT>' + CHAR( 13 )
                              + N'Total charge for current month: <MULTI_CURR_MTHPENALTY>' + CHAR( 13 )
                              + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng
                              + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30';
                    END;
                END;
                ELSE
                BEGIN
                    SET @sTemplate_Hdr
                        = N'您好,截到<wCutOffDate> 您的下線' + CHAR( 13 ) + N'<SMS_DETAIL>' + N'<wShareGrp> 線本日逾期費用明細如下:'
                          + CHAR( 13 ) + N'總簽賬: <MULTI_CURR_OSAMT>' + CHAR( 13 ) + N'逾期簽賬: <MULTI_CURR_DUEAMT>'
                          + CHAR( 13 ) + N'凍結數: <MULTI_CURR_FREEZEAMT>' + CHAR( 13 )
                          + N'全線本日逾期費用 <MULTI_CURR_DATEPENALTY>' + CHAR( 13 ) + N'本月應收費用共 <MULTI_CURR_MTHPENALTY>'
                          + CHAR( 13 ) + N'月息存款: <MULTI_CURR_INTERESTAMT>' + CHAR( 13 ) +
                    -- N'累積費用合共: <wTotPenalty> 萬, ' + char(13) +
                    N'若有疑問,歡迎致電'         + @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 )
                          + N'辦公時間: 10:00至19:30';

                    SET @sTemplate_Hdr_Eng
                        = N'This is to inform you that your Sub-Agent (by <wCutOffDate>):' + CHAR( 13 )
                          + N'<SMS_DETAIL>' + N'Outstanding balance: <MULTI_CURR_OSAMT>' + CHAR( 13 )
                          + N'Overdue marker(s): <MULTI_CURR_DUEAMT>' + CHAR( 13 )
                          + N'Freeze amount: <MULTI_CURR_FREEZEAMT>' + CHAR( 13 )
                          + N'Overdue charge(s): <MULTI_CURR_DATEPENALTY>' + CHAR( 13 )
                          + N'Total charge for current month: <MULTI_CURR_MTHPENALTY>' + CHAR( 13 )
                          + N'Monthly fix deposit: <MULTI_CURR_INTERESTAMT>' + CHAR( 13 )
                          + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng
                          + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30';
                END;


                SET @sTemplate_Dtl
                    = N'<wDnAgentCode> <wDnAgentCName> 連下線簽賬共 <DTL_MULTI_CURR_OSAMT> 逾期 <DTL_MULTI_CURR_DUEAMT>(最長 <wMaxDnOverdueDay> 天), '
                      + N'費用<DTL_MULTI_CURR_PENALTY> ';

                SET @sTemplate_Dtl_Eng
                    = N'The balance of <wDnAgentCode> <wDnAgentCName> (including sub-agent) is <DTL_MULTI_CURR_OSAMT> overdue amount is <DTL_MULTI_CURR_DUEAMT> '
                      + N'(the longest is <wMaxDnOverdueDay> days overdue), charge <DTL_MULTI_CURR_PENALTY> .';

                SET @sTemplate_MC_OsAmt = N'(<wCurrCodeName>) <wTotOutstandAmt> 萬,';
                --Set @sTemplate_MC_DebtAmt = N'(<wCurrCodeName>) <wBadDebtAmt> 萬,';
                SET @sTemplate_MC_DueAmt = N'(<wCurrCodeName>) <wTotOverDueAmt> 萬,';
                SET @sTemplate_MC_FreezeAmt = N'(<wCurrCodeName>) <wFreezeAmt> 萬,';
                --Set @sTemplate_MC_CreditAmt = N'(<wCurrCodeName>) <wMasterCasinoCreditAmt> 萬,';
                SET @sTemplate_MC_DatePenalty = N'(<wCurrCodeName>) <wCurDatePenalty> 萬,';
                SET @sTemplate_MC_MthPenalty = N'(<wCurrCodeName>) <wCurMthPenalty> 萬,';
                SET @sTemplate_MC_InterestAmt = N'(<wCurrCodeName>) <wMthInterestAmt> 萬,';

                SET @sTemplate_Dtl_MC_OsAmt = N'(<wCurrCodeName>) <wDnOutstandAmt> 萬,';
                SET @sTemplate_Dtl_MC_DueAmt = N'(<wCurrCodeName>) <wDnOverDueAmt> 萬,';
                SET @sTemplate_Dtl_MC_Penalty = N'(<wCurrCodeName>) <wDnPenalty> 萬,';

                SET @sTemplate_MC_OsAmt_Eng = N'(<wCurrCodeName>) <wTotOutstandAmt> million(s),';
                --Set @sTemplate_MC_DebtAmt_Eng = N'(<wCurrCodeName>) <wBadDebtAmt>  million(s),';
                SET @sTemplate_MC_DueAmt_Eng = N'(<wCurrCodeName>) <wTotOverDueAmt>  million(s),';
                SET @sTemplate_MC_FreezeAmt_Eng = N'(<wCurrCodeName>) <wFreezeAmt>  million(s),';
                --Set @sTemplate_MC_CreditAmt_Eng = N'(<wCurrCodeName>) <wMasterCasinoCreditAmt>  million(s),';
                SET @sTemplate_MC_DatePenalty_Eng = N'(<wCurrCodeName>) <wCurDatePenalty>  million(s),';
                SET @sTemplate_MC_MthPenalty_Eng = N'(<wCurrCodeName>) <wCurMthPenalty>  million(s),';
                SET @sTemplate_MC_InterestAmt_Eng = N'(<wCurrCodeName>) <wMthInterestAmt>  million(s),';

                SET @sTemplate_Dtl_MC_OsAmt_Eng = N'(<wCurrCodeName>) <wDnOutstandAmt>  million(s),';
                SET @sTemplate_Dtl_MC_DueAmt_Eng = N'(<wCurrCodeName>) <wDnOverDueAmt>  million(s),';
                SET @sTemplate_Dtl_MC_Penalty_Eng = N'(<wCurrCodeName>) <wDnPenalty>  million(s),';

                -- Generate
                DECLARE smscursor CURSOR FOR WITH
                                             TmpShareGrpList AS
                                                (
                                                    SELECT         vs.wAgentCodeIn, m.wAgentCode AS wShareGrp
                                                    FROM           dbo.mAgentLevel vs
                                                        INNER JOIN (SELECT s.wAgentCodeIn FROM #sIOUWarnList s WHERE s.wRecType = 'H') a
                                                                   ON a.wAgentCodeIn = vs.wAgentCodeIn
                                                        INNER JOIN dbo.mAgent m
                                                                   ON m.wAgentCodeIn = vs.wLvlAgentCodeIn
                                                    WHERE          (vs.wEffectYearMth <= @sYearMth
                                                                     AND (vs.wExpireYearMth = ''
                                                                           OR vs.wExpireYearMth >= @sYearMth))
                                                               AND vs.wAgentLevel = 2),
                                             TmpWarnDtl AS
                                                (   SELECT         DISTINCT
                                                                   s.wAgentCodeIn,
                                                                   m.wCName AS wAgentCName,
                                                                   m.wLineGrp AS wLineGrp,
                                                                   m.wWrittenLang
                                                    FROM           #sIOUWarnList s
                                                        INNER JOIN dbo.mAgent m
                                                                   ON m.wAgentCodeIn = s.wAgentCodeIn
                                                    WHERE          s.wRecType = 'D'
                                                               AND s.wDnOverDueAmt <> 0
                                                               AND s.wDnPenalty > 0)
                    SELECT         s.wReportType,
                                   s.wAgentCode,
                                   s.wAgentCodeIn,
                                   CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                   g.wShareGrp,
                                   ISNULL( s.wTotOutstandAmt, 0 ),
                                   ISNULL( s.wFreezeAmt, 0 ),
                                   ISNULL( s.wMasterCasinoCreditAmt, 0 ),
                                   ISNULL( s.wMthInterestAmt, 0 ),
                                   ISNULL( s.wBadDebtAmt, 0 ),
                                   ISNULL( s.wTotOverDueAmt, 0 ),
                                   ISNULL( s.wCurDatePenalty, 0 ),
                                   ISNULL( s.wCurMthPenalty, 0 ),
                                   ISNULL( s.wTotPenalty, 0 ),
                                   wd.wLineGrp,
                                   wd.wWrittenLang
                    FROM           #sIOUWarnList s
                        INNER JOIN TmpWarnDtl wd
                                   ON wd.wAgentCodeIn = s.wAgentCodeIn
                        INNER JOIN TmpShareGrpList g
                                   ON g.wAgentCodeIn = s.wAgentCodeIn
                    WHERE          s.wRecType = 'H'
                    ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                OPEN smscursor;
                FETCH NEXT FROM smscursor
                INTO @cReportType,
                     @cAgentCode,
                     @cAgentCodeIn,
                     @cCutOffDateStr,
                     @cShareGrp,
                     @cOutStandAmt,
                     @cFreezeAmt,
                     @cMasterCasinoCreditAmt,
                     @cMthInterestAmt,
                     @cBadDebtAmt,
                     @cOverDueAmt,
                     @cCurDatePenalty,
                     @cCurMthPenalty,
                     @cTotPenalty,
                     @cLineGrp,
                     @cWrittenLang;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr, '<wCutOffDate>',
                                  ISNULL(
                                      CAST(CAST(SUBSTRING( @cCutOffDateStr, 5, 2 ) AS INT) AS VARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @cCutOffDateStr, 7, 2 ) AS INT) AS VARCHAR) + N'日', '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wShareGrp>', ISNULL( @cShareGrp, '' ));
                        --1 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wTotOutstandAmt>', dbo.FormatNumber(@cOutStandAmt, default, default))
                        --2 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wBadDebtAmt>', dbo.FormatNumber(@cBadDebtAmt, default, default))
                        --3 轉為多貨幣  	Set @sSMS = REPLACE(@sSMS, '<wTotOverDueAmt>', dbo.FormatNumber(@cOverDueAmt, default, default))
                        --4 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wFreezeAmt>', dbo.FormatNumber(@cFreezeAmt, default, default))
                        --5 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMasterCasinoCreditAmt, default, default))
                        --6 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wMthInterestAmt>', dbo.FormatNumber(@cMthInterestAmt, default, default))
                        --7 轉為多貨幣  Set @sSMS = REPLACE(@sSMS, '<wCurDatePenalty>', dbo.FormatNumber(@cCurDatePenalty, default, default))
                        --8 轉為多貨幣 Set @sSMS = REPLACE(@sSMS, '<wCurMthPenalty>', dbo.FormatNumber(@cCurMthPenalty, default, default))
                        -- Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ELSE
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr_Eng, '<wCutOffDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@cCutOffDateStr AS DATE), 103 ), '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wShareGrp>', ISNULL( @cShareGrp, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;

                    /******************1~8轉為多貨幣*****************/
                    SET @sSMS_MC_OsAmt = N'';
                    SET @sSMS_MC_DebtAmt = N'';
                    SET @sSMS_MC_DueAmt = N'';
                    SET @sSMS_MC_FreezeAmt = N'';
                    SET @sSMS_MC_CreditAmt = N'';
                    SET @sSMS_MC_DatePenalty = N'';
                    SET @sSMS_MC_MthPenalty = N'';
                    SET @sSMS_MC_InterestAmt = N'';
                    DECLARE sms_amt_cursor CURSOR FOR WITH
                                                      TmpShareGrpList AS
                                                         (
                                                             SELECT         vs.wAgentCodeIn, m.wAgentCode AS wShareGrp
                                                             FROM           dbo.mAgentLevel vs
                                                                 INNER JOIN (   SELECT DISTINCT
                                                                                       s.wAgentCodeIn
                                                                                FROM   #sIOUWarnList s
                                                                                WHERE  s.wRecType = 'H_MC') a
                                                                            ON a.wAgentCodeIn = vs.wAgentCodeIn
                                                                 INNER JOIN dbo.mAgent m
                                                                            ON m.wAgentCodeIn = vs.wLvlAgentCodeIn
                                                             WHERE          (vs.wEffectYearMth <= @sYearMth
                                                                              AND (vs.wExpireYearMth = ''
                                                                                    OR vs.wExpireYearMth >= @sYearMth))
                                                                        AND vs.wAgentLevel = 2),
                                                      TmpWarnDtl AS
                                                         (   SELECT         DISTINCT
                                                                            s.wAgentCodeIn,
                                                                            m.wCName AS wAgentCName,
                                                                            m.wLineGrp AS wLineGrp
                                                             FROM           #sIOUWarnList s
                                                                 INNER JOIN dbo.mAgent m
                                                                            ON m.wAgentCodeIn = s.wAgentCodeIn
                                                             WHERE          s.wRecType = 'D_MC'
                                                                        AND s.wDnOverDueAmt <> 0
                                                                        AND s.wDnPenalty > 0)
                        SELECT              ISNULL( s.wTotOutstandAmt, 0 ),
                                            ISNULL( s.wFreezeAmt, 0 ),
                                            ISNULL( s.wMasterCasinoCreditAmt, 0 ),
                                            ISNULL( s.wMthInterestAmt, 0 ),
                                            ISNULL( s.wBadDebtAmt, 0 ),
                                            ISNULL( s.wTotOverDueAmt, 0 ),
                                            ISNULL( s.wCurDatePenalty, 0 ),
                                            ISNULL( s.wCurMthPenalty, 0 ),
                                            ISNULL( c.wCName, s.wCurrCode ),
                                            s.wCurrCode
                        FROM                #sIOUWarnList s
                            INNER JOIN      TmpWarnDtl wd
                                            ON wd.wAgentCodeIn = s.wAgentCodeIn
                            INNER JOIN      TmpShareGrpList g
                                            ON g.wAgentCodeIn = s.wAgentCodeIn
                            LEFT OUTER JOIN dbo.mCurrency AS c
                                            ON c.wCurrCode = s.wCurrCode
                        WHERE               s.wRecType = 'H_MC' AND s.wAgentCodeIn = @cAgentCodeIn
                        ORDER BY            s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                    OPEN sms_amt_cursor;
                    FETCH NEXT FROM sms_amt_cursor
                    INTO @cMultiCurr_OsAmt,
                         @cMultiCurr_FreezeAmt,
                         @cMultiCurr_CreditAmt,
                         @cMultiCurr_InterestAmt,
                         @cMultiCurr_DebtAmt,
                         @cMultiCurr_DueAmt,
                         @cMultiCurr_DatePenalty,
                         @cMultiCurr_MthPenalty,
                         @cMultiCurr_CurrCodeName,
                         @cMultiCurr_CurrCodeName_Eng;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN

                        IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                        BEGIN
                            --1 wTotOutstandAmt
                            SET @sSMS_MC_OsAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_OsAmt, '<wTotOutstandAmt>',
                                      dbo.FormatNumber( @cMultiCurr_OsAmt, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_OsAmtTmp
                                = REPLACE( @sSMS_MC_OsAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            --2 wBadDebtAmt
                            --SET @sSMS_MC_DebtAmtTmp = REPLACE(@sTemplate_MC_DebtAmt,'<wBadDebtAmt>', dbo.FormatNumber(@cMultiCurr_DebtAmt, default, default));
                            --SET @sSMS_MC_DebtAmtTmp = REPLACE(@sSMS_MC_DebtAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

                            --3 wTotOverDueAmt
                            SET @sSMS_MC_DueAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_DueAmt, '<wTotOverDueAmt>',
                                      dbo.FormatNumber( @cMultiCurr_DueAmt, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_DueAmtTmp
                                = REPLACE( @sSMS_MC_DueAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            --4 wFreezeAmt
                            SET @sSMS_MC_FreezeAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_FreezeAmt, '<wFreezeAmt>',
                                      dbo.FormatNumber( @cMultiCurr_FreezeAmt, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_FreezeAmtTmp
                                = REPLACE( @sSMS_MC_FreezeAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            --5 wMasterCasinoCreditAmt
                            --SET @sSMS_MC_CreditAmtTmp = REPLACE(@sTemplate_MC_CreditAmt,'<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMultiCurr_CreditAmt, default, default));
                            --SET @sSMS_MC_CreditAmtTmp = REPLACE(@sSMS_MC_CreditAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName);

                            --6 wCurDatePenalty
                            SET @sSMS_MC_DatePenaltyTmp
                                = REPLACE(
                                      @sTemplate_MC_DatePenalty, '<wCurDatePenalty>',
                                      dbo.FormatNumber( @cMultiCurr_DatePenalty, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_DatePenaltyTmp
                                = REPLACE( @sSMS_MC_DatePenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            --7 wCurMthPenalty
                            SET @sSMS_MC_MthPenaltyTmp
                                = REPLACE(
                                      @sTemplate_MC_MthPenalty, '<wCurMthPenalty>',
                                      dbo.FormatNumber( @cMultiCurr_MthPenalty, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_MthPenaltyTmp
                                = REPLACE( @sSMS_MC_MthPenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                            --8 wMthInterestAmt
                            SET @sSMS_MC_InterestAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_InterestAmt, '<wMthInterestAmt>',
                                      dbo.FormatNumber( @cMultiCurr_InterestAmt, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_InterestAmtTmp
                                = REPLACE( @sSMS_MC_InterestAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                        END;
                        ELSE
                        BEGIN
                            --1 wTotOutstandAmt
                            SET @sSMS_MC_OsAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_OsAmt_Eng, '<wTotOutstandAmt>',
                                      dbo.FormatNumber( @cMultiCurr_OsAmt / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_OsAmtTmp
                                = REPLACE( @sSMS_MC_OsAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            --2 wBadDebtAmt
                            --SET @sSMS_MC_DebtAmtTmp = REPLACE(@sTemplate_MC_DebtAmt_Eng,'<wBadDebtAmt>', dbo.FormatNumber(@cMultiCurr_DebtAmt / 100, default, default));
                            --SET @sSMS_MC_DebtAmtTmp = REPLACE(@sSMS_MC_DebtAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

                            --3 wTotOverDueAmt
                            SET @sSMS_MC_DueAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_DueAmt_Eng, '<wTotOverDueAmt>',
                                      dbo.FormatNumber( @cMultiCurr_DueAmt / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_DueAmtTmp
                                = REPLACE( @sSMS_MC_DueAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            --4 wFreezeAmt
                            SET @sSMS_MC_FreezeAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_FreezeAmt_Eng, '<wFreezeAmt>',
                                      dbo.FormatNumber( @cMultiCurr_FreezeAmt / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_FreezeAmtTmp
                                = REPLACE( @sSMS_MC_FreezeAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            --5 wMasterCasinoCreditAmt
                            --SET @sSMS_MC_CreditAmtTmp = REPLACE(@sTemplate_MC_CreditAmt_Eng,'<wMasterCasinoCreditAmt>', dbo.FormatNumber(@cMultiCurr_CreditAmt / 100, default, default));
                            --SET @sSMS_MC_CreditAmtTmp = REPLACE(@sSMS_MC_CreditAmtTmp,'<wCurrCodeName>',@cMultiCurr_CurrCodeName_Eng);

                            --6 wCurDatePenalty
                            SET @sSMS_MC_DatePenaltyTmp
                                = REPLACE(
                                      @sTemplate_MC_DatePenalty_Eng, '<wCurDatePenalty>',
                                      dbo.FormatNumber( @cMultiCurr_DatePenalty / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_DatePenaltyTmp
                                = REPLACE( @sSMS_MC_DatePenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            --7 wCurMthPenalty
                            SET @sSMS_MC_MthPenaltyTmp
                                = REPLACE(
                                      @sTemplate_MC_MthPenalty_Eng, '<wCurMthPenalty>',
                                      dbo.FormatNumber( @cMultiCurr_MthPenalty / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_MthPenaltyTmp
                                = REPLACE( @sSMS_MC_MthPenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                            --8 wMthInterestAmt
                            SET @sSMS_MC_InterestAmtTmp
                                = REPLACE(
                                      @sTemplate_MC_InterestAmt_Eng, '<wMthInterestAmt>',
                                      dbo.FormatNumber( @cMultiCurr_InterestAmt / 100, DEFAULT, DEFAULT ));
                            SET @sSMS_MC_InterestAmtTmp
                                = REPLACE( @sSMS_MC_InterestAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                        END;

                        SET @sSMS_MC_OsAmt = @sSMS_MC_OsAmt + ISNULL( @sSMS_MC_OsAmtTmp, '' );
                        SET @sSMS_MC_DebtAmt = @sSMS_MC_DebtAmt + ISNULL( @sSMS_MC_DebtAmtTmp, '' );
                        SET @sSMS_MC_DueAmt = @sSMS_MC_DueAmt + ISNULL( @sSMS_MC_DueAmtTmp, '' );
                        SET @sSMS_MC_FreezeAmt = @sSMS_MC_FreezeAmt + ISNULL( @sSMS_MC_FreezeAmtTmp, '' );
                        SET @sSMS_MC_CreditAmt = @sSMS_MC_CreditAmt + ISNULL( @sSMS_MC_CreditAmtTmp, '' );
                        SET @sSMS_MC_DatePenalty = @sSMS_MC_DatePenalty + ISNULL( @sSMS_MC_DatePenaltyTmp, '' );
                        SET @sSMS_MC_MthPenalty = @sSMS_MC_MthPenalty + ISNULL( @sSMS_MC_MthPenaltyTmp, '' );
                        SET @sSMS_MC_InterestAmt = @sSMS_MC_InterestAmt + ISNULL( @sSMS_MC_InterestAmtTmp, '' );

                        FETCH NEXT FROM sms_amt_cursor
                        INTO @cMultiCurr_OsAmt,
                             @cMultiCurr_FreezeAmt,
                             @cMultiCurr_CreditAmt,
                             @cMultiCurr_InterestAmt,
                             @cMultiCurr_DebtAmt,
                             @cMultiCurr_DueAmt,
                             @cMultiCurr_DatePenalty,
                             @cMultiCurr_MthPenalty,
                             @cMultiCurr_CurrCodeName,
                             @cMultiCurr_CurrCodeName_Eng;

                    END;

                    CLOSE sms_amt_cursor;
                    DEALLOCATE sms_amt_cursor;

                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_OSAMT>', @sSMS_MC_OsAmt );
                    --SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_DEBTAMT>',@sSMS_MC_DebtAmt);
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_DUEAMT>', @sSMS_MC_DueAmt );
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_FREEZEAMT>', @sSMS_MC_FreezeAmt );
                    --SET @sSMS = REPLACE(@sSMS, '<MULTI_CURR_CREDITAMT>',@sSMS_MC_CreditAmt);
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_DATEPENALTY>', @sSMS_MC_DatePenalty );
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_MTHPENALTY>', @sSMS_MC_MthPenalty );
                    SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_INTERESTAMT>', @sSMS_MC_InterestAmt );
                    /******************End 1~8轉為多貨幣*****************/
                    ------------------------------------------------------------------------------------------------------------
                    SET @sSMS_Dtl = N'';
                    DECLARE smsdtlcursor CURSOR FOR
                        SELECT         s.wDnAgentCode,
                                       s.wDnAgentName,
                                       s.wDnOutstandAmt,
                                       s.wDnOverDueAmt,
                                       s.wMaxOverdueDay,
                                       s.wDnPenalty,
                                       m.wEName,
                                       m.wAgentCode_Display
                        FROM           #sIOUWarnList s
                            INNER JOIN dbo.mAgent m
                                       ON m.wAgentCodeIn = s.wDnAgentCodeIn
                        WHERE          s.wRecType = 'D'
                                   AND s.wDnOverDueAmt <> 0
                                   AND s.wDnPenalty > 0
                                   AND s.wReportType = @cReportType
                                   AND s.wAgentCodeIn = @cAgentCodeIn
                        ORDER BY       s.wReportType,
                                       s.wDnMaxOverdueDay,
                                       s.wDnSort1,
                                       s.wDnSort2,
                                       s.wDnSort3,
                                       s.wRecType,
                                       s.wRefNo;
                    --Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
                    OPEN smsdtlcursor;
                    FETCH NEXT FROM smsdtlcursor
                    INTO @cDnAgentCode,
                         @cDnAgentCName,
                         @cDnOutstandAmt,
                         @cDnOverDueAmt,
                         @cMaxDnOverdueDay,
                         @cDnPenalty,
                         @cDnAgentEName,
                         @cDnAgentCode_Display;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        ----*******
                        IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                        BEGIN
                            SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wDnAgentCode>', ISNULL( @cDnAgentCode, '' ));
                            --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                            --	Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );

                            --1 dtl 設為多貨幣 Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOutstandAmt>', dbo.FormatNumber(@cDnOutstandAmt, default, default))
                            --2 dtl 設為多貨幣  Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnOverDueAmt>', dbo.FormatNumber(@cDnOverDueAmt, default, default))
                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wMaxDnOverdueDay>',
                                      dbo.FormatNumber( @cMaxDnOverdueDay, DEFAULT, DEFAULT ));
                        --3 dtl 設為多貨幣  Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber(@cDnPenalty, default, default))
                        END;
                        ELSE
                        BEGIN
                            SET @sSMS_DtlTmp
                                = REPLACE( @sTemplate_Dtl_Eng, '<wDnAgentCode>', ISNULL( @cDnAgentCode_Display, '' ));

                            --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );

                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wMaxDnOverdueDay>',
                                      dbo.FormatNumber( @cMaxDnOverdueDay, DEFAULT, DEFAULT ));
                        END;

                        /*******dtl 多貨幣*************/
                        SET @sSMS_Dtl_MC_OsAmt = N'';
                        SET @sSMS_Dtl_MC_DueAmt = N'';
                        SET @sSMS_Dtl_MC_Penalty = N'';
                        DECLARE smsdtl_amt_cursor CURSOR FOR
                            SELECT              s.wDnOutstandAmt,
                                                s.wDnOverDueAmt,
                                                s.wDnPenalty,
                                                ISNULL( c.wCName, s.wCurrCode ),
                                                s.wCurrCode
                            FROM                #sIOUWarnList s
                                LEFT OUTER JOIN dbo.mCurrency AS c
                                                ON c.wCurrCode = s.wCurrCode
                            WHERE               s.wRecType = 'D_MC'
                                            AND s.wDnOverDueAmt <> 0
                                            AND s.wDnPenalty > 0
                                            AND s.wReportType = @cReportType
                                            AND s.wAgentCodeIn = @cAgentCodeIn
                                            AND s.wDnAgentCode = @cDnAgentCode
                            ORDER BY            s.wReportType,
                                                s.wDnMaxOverdueDay,
                                                s.wDnSort1,
                                                s.wDnSort2,
                                                s.wDnSort3,
                                                s.wRecType,
                                                s.wRefNo;
                        --Order by  s.wDnSort1, s.wDnSort2, s.wDnSort3, wRecType, wRefNo
                        OPEN smsdtl_amt_cursor;
                        FETCH NEXT FROM smsdtl_amt_cursor
                        INTO @cMultiCurr_Amt,
                             @cMultiCurr_DueAmt,
                             @cMultiCurr_Penalty,
                             @cMultiCurr_CurrCodeName,
                             @cMultiCurr_CurrCodeName_Eng;
                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                            BEGIN
                                --1 wDnOutstandAmt
                                SET @sSMS_Dtl_MC_OsAmtTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_OsAmt, '<wDnOutstandAmt>',
                                          dbo.FormatNumber( @cMultiCurr_Amt, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_OsAmtTmp
                                    = REPLACE( @sSMS_Dtl_MC_OsAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                                --2 wDnOverDueAmt
                                SET @sSMS_Dtl_MC_DueAmtTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_DueAmt, '<wDnOverDueAmt>',
                                          dbo.FormatNumber( @cMultiCurr_DueAmt, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_DueAmtTmp
                                    = REPLACE( @sSMS_Dtl_MC_DueAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );

                                --2 wDnPenalty
                                SET @sSMS_Dtl_MC_PenaltyTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_Penalty, '<wDnPenalty>',
                                          dbo.FormatNumber( @cMultiCurr_Penalty, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_PenaltyTmp
                                    = REPLACE( @sSMS_Dtl_MC_PenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                            END;
                            ELSE
                            BEGIN
                                --1 wDnOutstandAmt
                                SET @sSMS_Dtl_MC_OsAmtTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_OsAmt_Eng, '<wDnOutstandAmt>',
                                          dbo.FormatNumber( @cMultiCurr_Amt / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_OsAmtTmp
                                    = REPLACE( @sSMS_Dtl_MC_OsAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                                --2 wDnOverDueAmt
                                SET @sSMS_Dtl_MC_DueAmtTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_DueAmt_Eng, '<wDnOverDueAmt>',
                                          dbo.FormatNumber( @cMultiCurr_DueAmt / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_DueAmtTmp
                                    = REPLACE( @sSMS_Dtl_MC_DueAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );

                                --2 wDnPenalty
                                SET @sSMS_Dtl_MC_PenaltyTmp
                                    = REPLACE(
                                          @sTemplate_Dtl_MC_Penalty_Eng, '<wDnPenalty>',
                                          dbo.FormatNumber( @cMultiCurr_Penalty / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_Dtl_MC_PenaltyTmp
                                    = REPLACE( @sSMS_Dtl_MC_PenaltyTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                            END;

                            SET @sSMS_Dtl_MC_OsAmt
                                = ISNULL( @sSMS_Dtl_MC_OsAmt, '' ) + ISNULL( @sSMS_Dtl_MC_OsAmtTmp, '' );
                            SET @sSMS_Dtl_MC_DueAmt = @sSMS_Dtl_MC_DueAmt + @sSMS_Dtl_MC_DueAmtTmp;
                            SET @sSMS_Dtl_MC_Penalty = @sSMS_Dtl_MC_Penalty + @sSMS_Dtl_MC_PenaltyTmp;

                            FETCH NEXT FROM smsdtl_amt_cursor
                            INTO @cMultiCurr_Amt,
                                 @cMultiCurr_DueAmt,
                                 @cMultiCurr_Penalty,
                                 @cMultiCurr_CurrCodeName,
                                 @cMultiCurr_CurrCodeName_Eng;
                        END;
                        CLOSE smsdtl_amt_cursor;
                        DEALLOCATE smsdtl_amt_cursor;

                        SET @sSMS_DtlTmp
                            = REPLACE( @sSMS_DtlTmp, '<DTL_MULTI_CURR_OSAMT>', ISNULL( @sSMS_Dtl_MC_OsAmt, '' ));
                        SET @sSMS_DtlTmp
                            = REPLACE( @sSMS_DtlTmp, '<DTL_MULTI_CURR_DUEAMT>', ISNULL( @sSMS_Dtl_MC_DueAmt, '' ));
                        SET @sSMS_DtlTmp
                            = REPLACE( @sSMS_DtlTmp, '<DTL_MULTI_CURR_PENALTY>', ISNULL( @sSMS_Dtl_MC_Penalty, '' ));
                        /*******end dtl 多貨幣************/

                        SET @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + CHAR( 13 );

                        ----
                        FETCH NEXT FROM smsdtlcursor
                        INTO @cDnAgentCode,
                             @cDnAgentCName,
                             @cDnOutstandAmt,
                             @cDnOverDueAmt,
                             @cMaxDnOverdueDay,
                             @cDnPenalty,
                             @cDnAgentEName,
                             @cDnAgentCode_Display;
                    END;
                    CLOSE smsdtlcursor;
                    DEALLOCATE smsdtlcursor;
                    ------------------------------------------------------------------------------------------------------------				
                    --select @sSMS_Dtl, @sSMS
                    SET @sSMS = REPLACE( @sSMS, '<SMS_DETAIL>', ISNULL( @sSMS_Dtl, '' ));
                    INSERT INTO #sIOUWarnSMS SELECT @cAgentCodeIn, @cAgentCode, @sSMS, '';
                    --Select @sSMS
                    ---
                    FETCH NEXT FROM smscursor
                    INTO @cReportType,
                         @cAgentCode,
                         @cAgentCodeIn,
                         @cCutOffDateStr,
                         @cShareGrp,
                         @cOutStandAmt,
                         @cFreezeAmt,
                         @cMasterCasinoCreditAmt,
                         @cMthInterestAmt,
                         @cBadDebtAmt,
                         @cOverDueAmt,
                         @cCurDatePenalty,
                         @cCurMthPenalty,
                         @cTotPenalty,
                         @cLineGrp,
                         @cWrittenLang;
                END;
                CLOSE smscursor;
                DEALLOCATE smscursor;
            END;
            -----------------------------------------------------------------------------------------------------------
            /*********************************************************************************************************/
            /******* 只有利息 (戶口) *********/
            ELSE IF (@pShowOverDue = 'I' AND @pShowSubLevel = 'N')
            BEGIN
                SET @sTemplate_Hdr
                    = N'您好,截到<wCutOffDate> 閣下<wAgentCode> 逾期費用共 <MULTI_CURR_AMT>' + CHAR( 13 ) + N'<SMS_DETAIL>'
                      + N'若有疑問,歡迎致電' + @sCompanyGrpName + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 )
                      + N'辦公時間: 11:00至19:00';
                SET @sTemplate_MultiCurrAmt = N'<wCurrCodeName> <wTotPenalty> 萬,';
                --Set @sTemplate_Dtl = N'<wCompName>-單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wPenalty> 萬,'
                SET @sTemplate_Dtl = N'<wCageCName>單號 <wRefNo>, 逾期 <wOverDueDay> 天,費用 <wCurrCodeName> <wPenalty> 萬,';
                --SET @sTemplate_Dtl_MultiCurrAmt = N'逾期 <wOverDueDay> 天,費用 <wPenalty> 萬'
                SET @sTemplate_Hdr_Eng
                    = N'This is to inform you that <wAgentCode> have overdue charge is <MULTI_CURR_AMT> (by <wCutOffDate>)'
                      + CHAR( 13 ) + N'<SMS_DETAIL>' + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' '
                      + @sDeptmentName_Eng + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30 ';
                SET @sTemplate_Dtl_Eng
                    = N'<wCageCName>marker number <wRefNo>, <wOverDueDay> days overdue, charge (<wCurrCodeName>) <wPenalty> million(s),';
                --  <wTotOutstandAmt> 萬
                SET @sTemplate_MultiCurrAmt_Eng = N'(<wCurrCodeName>) <wTotPenalty> million(s).';
                -- Generate
                DECLARE smscursor CURSOR FOR
                    -- 只顯示本月有罰息之IOU
                    WITH
                    TmpWarnDtl AS
                       (
                           SELECT         DISTINCT
                                          s.wAgentCodeIn, m.wCName AS wAgentCName, m.wLineGrp AS wLineGrp
                           FROM           #sIOUWarnList s
                               INNER JOIN dbo.mAgent m
                                          ON m.wAgentCodeIn = s.wAgentCodeIn
                           WHERE          s.wRecType = 'DD'
                                      AND s.wOverDueAmt = 0
                                      AND s.wPenalty > 0
                                      AND ISNULL( s.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                    )
                    SELECT         s.wReportType,
                                   s.wAgentCode,
                                   s.wAgentCodeIn,
                                   CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                   s.wTotPenalty,
                                   wd.wLineGrp,
                                   m.wWrittenLang,
                                   m.wAgentCode_Display
                    FROM           #sIOUWarnList s
                        INNER JOIN TmpWarnDtl wd
                                   ON wd.wAgentCodeIn = s.wAgentCodeIn
                        INNER JOIN dbo.mAgent m
                                   ON s.wAgentCodeIn = m.wAgentCodeIn
                    WHERE          s.wRecType = 'H'
                    ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                OPEN smscursor;
                FETCH NEXT FROM smscursor
                INTO @cReportType,
                     @cAgentCode,
                     @cAgentCodeIn,
                     @cCutOffDateStr,
                     @cTotPenalty,
                     @cLineGrp,
                     @cWrittenLang,
                     @cAgentCode_Display;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr, '<wCutOffDate>',
                                  ISNULL(
                                      CAST(CAST(SUBSTRING( @cCutOffDateStr, 5, 2 ) AS INT) AS VARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @cCutOffDateStr, 7, 2 ) AS INT) AS VARCHAR) + N'日', '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode, '' ));
                        --Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ELSE
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr_Eng, '<wCutOffDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@cCutOffDateStr AS DATE), 103 ), '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode_Display, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ------------------------------------------------------------------------------------------------------------

                    ---------轉為多貨幣顯示
                    IF @pShowSubLevel = 'N'
                    BEGIN
                        SET @sSMS_MultiCurrAmt = N'';
                        DECLARE sms_amt_cursor CURSOR FOR WITH
                                                          TmpWarnDtl AS
                                                             (
                                                                 SELECT         DISTINCT
                                                                                s.wAgentCodeIn,
                                                                                m.wCName AS wAgentCName,
                                                                                m.wLineGrp AS wLineGrp
                                                                 FROM           #sIOUWarnList s
                                                                     INNER JOIN dbo.mAgent m
                                                                                ON m.wAgentCodeIn = s.wAgentCodeIn
                                                                 WHERE          s.wRecType = 'DD_MC'
                                                                            AND s.wOverDueAmt = 0
                                                                            AND s.wPenalty > 0)
                            SELECT         s.wTotPenalty, ISNULL( c.wCName, s.wCurrCode ), s.wCurrCode
                            FROM           #sIOUWarnList s
                                INNER JOIN TmpWarnDtl wd
                                           ON wd.wAgentCodeIn = s.wAgentCodeIn
                                LEFT JOIN  dbo.mCurrency c
                                           ON c.wCurrCode = s.wCurrCode
                            WHERE          s.wRecType = 'H_MC'
                                       AND s.wReportType = @cReportType
                                       AND s.wAgentCodeIn = @cAgentCodeIn
                            ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;

                        OPEN sms_amt_cursor;
                        FETCH NEXT FROM sms_amt_cursor
                        INTO @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                            BEGIN
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE(
                                          @sTemplate_MultiCurrAmt, '<wTotPenalty>',
                                          dbo.FormatNumber( @cMultiCurr_Penalty, DEFAULT, DEFAULT ));
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName );
                                SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + N' ' + @sSMS_MultiCurrAmtTmp;
                            END;
                            ELSE
                            BEGIN
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE(
                                          @sTemplate_MultiCurrAmt_Eng, '<wTotPenalty>',
                                          dbo.FormatNumber( @cMultiCurr_Penalty / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_MultiCurrAmtTmp
                                    = REPLACE( @sSMS_MultiCurrAmtTmp, '<wCurrCodeName>', @cMultiCurr_CurrCodeName_Eng );
                                SET @sSMS_MultiCurrAmt = @sSMS_MultiCurrAmt + N' ' + @sSMS_MultiCurrAmtTmp;
                            END;

                            FETCH NEXT FROM sms_amt_cursor
                            INTO @cMultiCurr_Penalty, @cMultiCurr_CurrCodeName, @cMultiCurr_CurrCodeName_Eng;
                        END;

                        CLOSE sms_amt_cursor;
                        DEALLOCATE sms_amt_cursor;

                        SET @sSMS = REPLACE( @sSMS, '<MULTI_CURR_AMT>', @sSMS_MultiCurrAmt );

                        SET @sSMS_Dtl = N'';
                        SET @cPreCageName = NULL;
                        DECLARE smsdtlcursor CURSOR FOR
                            --Select s.wCompName, s.wRefNo, s.wPenalty, s.wOverdueDay
                            SELECT         s.wCageCName,
                                           s.wRefNo,
                                           s.wPenalty,
                                           s.wOverdueDay,
                                           ISNULL( c.wCName, s.wCurrCode ),
                                           ca.wEName,
                                           s.wCurrCode
                            FROM           #sIOUWarnList s
                                LEFT JOIN  dbo.mCurrency c
                                           ON c.wCurrCode = s.wCurrCode
                                INNER JOIN dbo.mCage ca
                                           ON ca.wCageCodeIn = s.wCageCodeIn
                            WHERE          s.wRecType = 'DD_MC'
                                       AND s.wOverDueAmt = 0
                                       AND s.wPenalty > 0
                                       AND s.wReportType = @cReportType
                                       AND s.wAgentCodeIn = @cAgentCodeIn
                                       AND ISNULL( s.wIOUType, '' ) <> 'CH' --2020-06-19 OP#39092,不包括個人借貸單所產生的罰息
                            ORDER BY       s.wReportType,
                                           s.wDnSort1,
                                           s.wDnSort2,
                                           s.wDnSort3,
                                           s.wOverdueDay,
                                           s.wRecType,
                                           s.wRefNo;
                        OPEN smsdtlcursor;
                        --FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
                        FETCH NEXT FROM smsdtlcursor
                        INTO @cCageCName,
                             @cRefNo,
                             @cIOUAmt,
                             @cOverDueDay,
                             @cMultiCurr_CurrCodeName,
                             @cCageEName,
                             @cMultiCurr_CurrCodeName_Eng;
                        WHILE @@FETCH_STATUS = 0
                        BEGIN
                            IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                            BEGIN
                                --Set @sSMS_DtlTmp = REPLACE(@sTemplate_Dtl, '<wCompName>', isnull(@cCompName, ''))
                                IF @cPreCageName IS NULL OR @cPreCageName <> @cCageCName
                                BEGIN
                                    SET @cPreCageName = ISNULL( @cCageCName, '' );
                                    SET @sSMS_DtlTmp
                                        = REPLACE( @sTemplate_Dtl, '<wCageCName>', CONCAT( @cPreCageName, '-' ));
                                END;
                                ELSE
                                BEGIN
                                    SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wCageCName>', '' );
                                END;
                                SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wRefNo>', ISNULL( @cRefNo, '' ));
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wPenalty>', dbo.FormatNumber( @cIOUAmt, DEFAULT, DEFAULT ));
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wOverDueDay>',
                                          ISNULL( CONVERT( VARCHAR(5), @cOverDueDay ), '' ));
                                SET @sSMS_DtlTmp
                                    = REPLACE( @sSMS_DtlTmp, '<wCurrCodeName>', ISNULL( @cMultiCurr_CurrCodeName, '' ));
                            END;
                            ELSE
                            BEGIN
                                IF @cPreCageName IS NULL OR @cPreCageName <> @cCageEName
                                BEGIN
                                    SET @cPreCageName = ISNULL( @cCageEName, '' );
                                    SET @sSMS_DtlTmp
                                        = REPLACE( @sTemplate_Dtl, '<wCageCName>', CONCAT( @cPreCageName, ' – ' ));
                                END;
                                ELSE
                                BEGIN
                                    SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wCageCName>', '' );
                                END;
                                SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wRefNo>', ISNULL( @cRefNo, '' ));
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wPenalty>',
                                          dbo.FormatNumber( @cIOUAmt / 100, DEFAULT, DEFAULT ));
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wOverDueDay>',
                                          ISNULL( CONVERT( VARCHAR(5), @cOverDueDay ), '' ));
                                SET @sSMS_DtlTmp
                                    = REPLACE(
                                          @sSMS_DtlTmp, '<wCurrCodeName>', ISNULL( @cMultiCurr_CurrCodeName_Eng, '' ));
                            END;

                            SET @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + CHAR( 13 );
                            ----
                            --FETCH NEXT FROM smsdtlcursor INTO @cCompName, @cRefNo, @cIOUAmt, @cOverDueDay
                            FETCH NEXT FROM smsdtlcursor
                            INTO @cCageCName,
                                 @cRefNo,
                                 @cIOUAmt,
                                 @cOverDueDay,
                                 @cMultiCurr_CurrCodeName,
                                 @cCageEName,
                                 @cMultiCurr_CurrCodeName_Eng;
                        END;
                    END;
                    CLOSE smsdtlcursor;
                    DEALLOCATE smsdtlcursor;
                    ------------------------------------------------------------------------------------------------------------				
                    --select @sSMS_Dtl, @sSMS
                    SET @sSMS = REPLACE( @sSMS, '<SMS_DETAIL>', ISNULL( @sSMS_Dtl, '' ));
                    INSERT INTO #sIOUWarnSMS SELECT @cAgentCodeIn, @cAgentCode, @sSMS, '';
                    --Select @sSMS
                    ---
                    FETCH NEXT FROM smscursor
                    INTO @cReportType,
                         @cAgentCode,
                         @cAgentCodeIn,
                         @cCutOffDateStr,
                         @cTotPenalty,
                         @cLineGrp,
                         @cWrittenLang,
                         @cAgentCode_Display;
                END;
                CLOSE smscursor;
                DEALLOCATE smscursor;
            END;
            -----------------------------------------------------------------------------------------------------------
            /*********************************************************************************************************/
            /******* 只有利息 (股東或直接授信) *********/
            ELSE IF (@pShowOverDue = 'I' AND @pShowSubLevel IN ( 'Y', 'D' ))
            BEGIN
                SET @sTemplate_Hdr
                    = N'您好,截到<wCutOffDate>' + N'您的下線' + CHAR( 13 ) + N'<SMS_DETAIL>' + N'若有疑問,歡迎致電' + @sCompanyGrpName
                      + @sDeptmentName + N':<wAcctDeptPhoneNo>' + CHAR( 13 ) + N'辦公時間: 10:00至19:30';
                SET @sTemplate_Dtl = N'<wDnAgentCode> <wDnAgentCName> 逾期費用 <wDnPenalty> 萬 (最長 <wMaxDnOverdueDay> 天),';
                --<wDnOutstandAmt> 萬
                SET @sTemplate_Dtl_MultiCurrAmt = N'<wCurrCodeName> <wPenalty> 萬,';
                SET @sTemplate_Hdr_Eng
                    = N'This is to inform you that your Sub-Agent (by <wCutOffDate>)' + CHAR( 13 ) + N'<SMS_DETAIL>'
                      + N'For enquires, please contact ' + @sCompanyGrpName_ENG + N' ' + @sDeptmentName_Eng
                      + N': <wAcctDeptPhoneNo>' + CHAR( 13 ) + N'Office hour: 10:00-19:30 ';
                SET @sTemplate_Dtl_Eng
                    = N'The balance of <wDnAgentCode> <wDnAgentCName> have overdue charge <wDnPenalty> million(s),(the longest is <wMaxDnOverdueDay> days overdue).';
                SET @sTemplate_Dtl_MultiCurrAmt_Eng = N'<wCurrCodeName> <wPenalty> million(s),';
                -- Generate
                DECLARE smscursor CURSOR FOR
                    -- 只顯示本月有罰息之IOU
                    WITH
                    TmpWarnDtl AS
                       (
                           SELECT         DISTINCT
                                          s.wAgentCodeIn, m.wCName AS wAgentCName, m.wLineGrp AS wLineGrp
                           FROM           #sIOUWarnList s
                               INNER JOIN dbo.mAgent m
                                          ON m.wAgentCodeIn = s.wAgentCodeIn
                           WHERE          s.wRecType = 'D' AND s.wDnOverDueAmt = 0 AND s.wDnPenalty > 0)
                    SELECT         s.wReportType,
                                   s.wAgentCode,
                                   s.wAgentCodeIn,
                                   CONVERT( VARCHAR(10), s.wCutOffDate, 112 ),
                                   s.wTotPenalty,
                                   wd.wLineGrp,
                                   m.wWrittenLang,
                                   m.wAgentCode_Display
                    FROM           #sIOUWarnList s
                        INNER JOIN TmpWarnDtl wd
                                   ON wd.wAgentCodeIn = s.wAgentCodeIn
                        INNER JOIN dbo.mAgent m
                                   ON s.wAgentCodeIn = m.wAgentCodeIn
                    WHERE          s.wRecType = 'H'
                    ORDER BY       s.wReportType, s.wSort1, s.wSort2, s.wSort3;
                OPEN smscursor;
                FETCH NEXT FROM smscursor
                INTO @cReportType,
                     @cAgentCode,
                     @cAgentCodeIn,
                     @cCutOffDateStr,
                     @cTotPenalty,
                     @cLineGrp,
                     @cWrittenLang,
                     @cAgentCode_Display;
                WHILE @@FETCH_STATUS = 0
                BEGIN
                    IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr, '<wCutOffDate>',
                                  ISNULL(
                                      CAST(CAST(SUBSTRING( @cCutOffDateStr, 5, 2 ) AS INT) AS VARCHAR) + N'月'
                                      + CAST(CAST(SUBSTRING( @cCutOffDateStr, 7, 2 ) AS INT) AS VARCHAR) + N'日', '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode, '' ));
                        --Set @sSMS = REPLACE(@sSMS, '<wTotPenalty>', dbo.FormatNumber(@cTotPenalty, default, default))
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ELSE
                    BEGIN
                        SET @sSMS
                            = REPLACE(
                                  @sTemplate_Hdr_Eng, '<wCutOffDate>',
                                  ISNULL( CONVERT( VARCHAR(10), CAST(@cCutOffDateStr AS DATE), 103 ), '' ));
                        SET @sSMS = REPLACE( @sSMS, '<wAgentCode>', ISNULL( @cAgentCode_Display, '' ));
                        SET @sSMS
                            = REPLACE(
                                  @sSMS, '<wAcctDeptPhoneNo>',
                                  (CASE WHEN @cLineGrp = 'A' THEN @sAcctPhoneNo_LineA ELSE @sAcctPhoneNo_LineOther END));
                    END;
                    ------------------------------------------------------------------------------------------------------------

                    ---------轉為多貨幣顯示
                    SET @sSMS_Dtl = N'';
                    DECLARE smsdtlcursor CURSOR FOR
                        SELECT        s.wDnAgentCode,
                                      s.wDnAgentName,
                                      s.wMaxOverdueDay,
                                      s.wDnPenalty,
                                      m.wEName,
                                      m.wAgentCode_Display
                        FROM          #sIOUWarnList s
                            LEFT JOIN dbo.mAgent m
                                      ON m.wAgentCodeIn = s.wDnAgentCodeIn
                        WHERE         s.wRecType IN ( 'H', 'D' )
                                  AND s.wDnOverDueAmt = 0
                                  AND s.wDnPenalty > 0
                                  AND s.wReportType = @cReportType
                                  AND s.wAgentCodeIn = @cAgentCodeIn
                        ORDER BY      s.wReportType,
                                      s.wDnMaxOverdueDay,
                                      s.wDnSort1,
                                      s.wDnSort2,
                                      s.wDnSort3,
                                      s.wRecType,
                                      s.wRefNo;
                    OPEN smsdtlcursor;
                    FETCH NEXT FROM smsdtlcursor
                    INTO @cDnAgentCode,
                         @cDnAgentCName,
                         @cMaxDnOverdueDay,
                         @cDnPenalty,
                         @cDnAgentEName,
                         @cDnAgentCode_Display;
                    WHILE @@FETCH_STATUS = 0
                    BEGIN
                        IF (@cWrittenLang IN ( 'CHN', 'HKG' ) OR @cWrittenLang = '')
                        BEGIN
                            SET @sSMS_DtlTmp = REPLACE( @sTemplate_Dtl, '<wDnAgentCode>', ISNULL( @cDnAgentCode, '' ));
                            --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentCName, ''))
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );


                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wDnPenalty>', dbo.FormatNumber( @cDnPenalty, DEFAULT, DEFAULT ));
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wMaxDnOverdueDay>', @cMaxDnOverdueDay );
                        END;
                        ELSE
                        BEGIN
                            SET @sSMS_DtlTmp
                                = REPLACE( @sTemplate_Dtl_Eng, '<wDnAgentCode>', ISNULL( @cDnAgentCode_Display, '' ));

                            --2020-08-03 OP#39858 借貸訊息提示訊息內容移除戶口名稱
                            --Set @sSMS_DtlTmp = REPLACE(@sSMS_DtlTmp, '<wDnAgentCName>', isnull(@cDnAgentEName, ''))
                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wDnAgentCName>', '' );

                            SET @sSMS_DtlTmp = REPLACE( @sSMS_DtlTmp, '<wMaxDnOverdueDay>', @cMaxDnOverdueDay );
                            SET @sSMS_DtlTmp
                                = REPLACE(
                                      @sSMS_DtlTmp, '<wDnPenalty>',
                                      dbo.FormatNumber( @cDnPenalty / 100, DEFAULT, DEFAULT ));
                        END;
                        ----
                        SET @sSMS_Dtl = @sSMS_Dtl + @sSMS_DtlTmp + CHAR( 13 );

                        FETCH NEXT FROM smsdtlcursor
                        INTO @cDnAgentCode,
                             @cDnAgentCName,
                             @cMaxDnOverdueDay,
                             @cDnPenalty,
                             @cDnAgentEName,
                             @cDnAgentCode_Display;
                    END;
                    CLOSE smsdtlcursor;
                    DEALLOCATE smsdtlcursor;
                    ------------------------------------------------------------------------------------------------------------				
                    --select @sSMS_Dtl, @sSMS
                    SET @sSMS = REPLACE( @sSMS, '<SMS_DETAIL>', ISNULL( @sSMS_Dtl, '' ));
                    INSERT INTO #sIOUWarnSMS SELECT @cAgentCodeIn, @cAgentCode, @sSMS, '';
                    --Select @sSMS
                    ---
                    FETCH NEXT FROM smscursor
                    INTO @cReportType,
                         @cAgentCode,
                         @cAgentCodeIn,
                         @cCutOffDateStr,
                         @cTotPenalty,
                         @cLineGrp,
                         @cWrittenLang,
                         @cAgentCode_Display;
                END;
                CLOSE smscursor;
                DEALLOCATE smscursor;
            END;

        END;

        --Select * from #sIOUWarnSMS;

        -----------------------------------------------------------------------------
        --- Update data
		IF @sTesting = 'N'
        BEGIN TRY
            BEGIN TRAN;
            --- Clear Old Data
            /*
		Delete FROM eIOUWarn
			FROM eIOUWarn w
				INNER JOIN mAgent ag ON ag.wAgentCodeIn = w.wAgentCodeIn
				LEFT JOIN @sLineGrpLst g ON g.wLineGrp = ag.wLineGrp
			WHERE wDate = @pDate AND wReportType = @sReportType
				AND ((@sInclude=0 AND g.wLineGrp is NULL) OR (@sInclude=1 AND g.wLineGrp is not NULL))
				AND (@pShowLineGrp='' OR ag.wLineGrp=@pShowLineGrp)
		*/
            UPDATE         w
            SET            w.wStatus = 'X'
            FROM           dbo.eIOUWarn w
                INNER JOIN dbo.mAgent ag
                           ON ag.wAgentCodeIn = w.wAgentCodeIn
                --LEFT JOIN @sLineGrpLst g ON g.wLineGrp = ag.wLineGrp
                LEFT JOIN  @sLineGrpLst g
                           ON g.wLineGrp IN ( ag.wLineGrp, ag.wViewGrp )
            WHERE          w.wDate = @pDate
                       AND w.wReportType = @sReportType
                       AND ((@sIncludeLineGrp = 0 AND g.wLineGrp IS NULL) OR (@sIncludeLineGrp = 1 AND g.wLineGrp IS NOT NULL))
                       AND (@pShowLineGrp = '' OR ag.wLineGrp = @pShowLineGrp)
                       AND (@pAgentCodeIn = '' OR w.wAgentCodeIn = @pAgentCodeIn)
                       AND (w.wMType = @sMType);
            --- Update Need Not Send to 'N'
            UPDATE #sIOUWarnSMS SET wNeedNotSend = 'N'
            --- Find Last Status of Warn List of each agent (some agent need to SET to Not Send)
            ;
            WITH
            TmpWarnList AS
               (   SELECT   wReportType, wAgentCodeIn, MAX( wDate ) AS wLastDate --, MAX(wUpdDt) AS wLastUpdDt 
                   FROM     dbo.eIOUWarn
                   WHERE    wReportType = @sReportType AND wMType = @sMType
                   GROUP BY wReportType, wAgentCodeIn),
            cteTmpWarnUpdDtList AS
               (   SELECT         eiw.wReportType, eiw.wAgentCodeIn, MAX( eiw.wUpdDt ) AS wLastUpdDt
                   FROM           dbo.eIOUWarn eiw
                       INNER JOIN TmpWarnList twl
                                  ON twl.wAgentCodeIn = eiw.wAgentCodeIn
                                 AND twl.wReportType = eiw.wReportType
                                 AND eiw.wDate = twl.wLastDate
                                 AND eiw.wMType = @sMType
                   GROUP BY       eiw.wReportType, eiw.wAgentCodeIn)
            UPDATE        s
            SET           s.wNeedNotSend = 'Y'
            FROM          #sIOUWarnSMS s
                LEFT JOIN TmpWarnList tw
                          ON tw.wReportType = @sReportType AND tw.wAgentCodeIn = s.wAgentCodeIn
                LEFT JOIN cteTmpWarnUpdDtList ctw
                          ON ctw.wReportType = @sReportType AND ctw.wAgentCodeIn = s.wAgentCodeIn
                LEFT JOIN dbo.eIOUWarn iw
                          ON iw.wReportType = @sReportType
                         AND iw.wAgentCodeIn = s.wAgentCodeIn
                         AND iw.wDate = tw.wLastDate
                         AND iw.wNeedNotSend = 'Y'
                         AND iw.wMType = @sMType
                         AND iw.wUpdDt = ctw.wLastUpdDt
            WHERE         iw.RowID IS NOT NULL;
            --- Insert SMS Message (Status - S [Send], O [Have Not Send])
            INSERT INTO dbo.eIOUWarn (wDate, wReportType, wRecType, wAgentCodeIn, wShowOverDue, wShowSubLevel,
                                      wOverDueDays, wMessage, wNeedNotSend, wSendDateTime, wStatus, wUpdBy, wUpdDt,
                                      wMType)
            SELECT        @pDate,
                          @sReportType,
                          'H',
                          s.wAgentCodeIn,
                          @pShowOverDue,
                          @pShowSubLevel,
                          @pOverDueDays,
                          s.wMessage,
                          s.wNeedNotSend,
                          NULL,
                          'O',
                          @pUpdBy,
                          @sCurDateTime,
                          @sMType
            FROM          #sIOUWarnSMS s
                LEFT JOIN dbo.eIOUWarn iw
                          ON iw.wReportType = @sReportType
                         AND iw.wAgentCodeIn = s.wAgentCodeIn
                         AND iw.wDate = @pDate
                         AND iw.wStatus != 'X'
                         AND iw.wMType = @sMType
            WHERE         iw.RowID IS NULL;
            -----------------------------------------------------------------------------
            COMMIT;
        END TRY
        BEGIN CATCH
            IF @@TRANCOUNT <> 0
                ROLLBACK;
        END CATCH;
    END;
    -------------------------------------------------------------------------------------------------------------
    IF @pGenSMS = 'Y'
    BEGIN
        SELECT   TOP 1
                 s.*
        FROM     #sIOUWarnList s
        WHERE    s.wRecType IN ( 'H' )
        ORDER BY s.wReportType, s.wSort1, s.wSort2, s.wSort3, s.wDnSort1, s.wDnSort2, s.wDnSort3, s.wRecType, s.wRefNo;
    END;
    ELSE
    BEGIN
        IF (@pShowOverDue = 'Y' AND @pShowSubLevel = 'N')
        BEGIN
            SELECT   s.*
            FROM     #sIOUWarnList s
            WHERE    ((s.wRecType = 'H' AND s.wTotOverDueAmt <> 0 AND s.wTotPenalty > 0)
                       OR (s.wRecType = 'DD' AND s.wOverDueAmt <> 0 AND s.wPenalty > 0)) --2017-04-09在生成SMS的時候有判斷wDnPenalty > 0 
            ORDER BY s.wReportType,
                     s.wSort1,
                     s.wSort2,
                     s.wSort3,
                     s.wDnSort1,
                     s.wDnSort2,
                     s.wDnSort3,
                     s.wRecType,
                     s.wRefNo;
        END;
        ELSE
        BEGIN
            IF (@pShowOverDue = 'Y')
            BEGIN --2017-03-22 直接授信（包括下線） 和 股東（包括下線）找出wRecType = 'D'
                SELECT   s.*
                FROM     #sIOUWarnList s
                WHERE    ((s.wRecType = 'H' AND s.wTotOverDueAmt <> 0 AND s.wTotPenalty > 0)
                           OR (s.wRecType = 'D' AND s.wDnOverDueAmt <> 0 AND s.wDnPenalty > 0)) --2017-04-09在生成SMS的時候有判斷wDnPenalty > 0 
                --WHERE wDnAgentCodeIn In ('9000028847', '1000011872')
                ORDER BY s.wReportType,
                         s.wSort1,
                         s.wSort2,
                         s.wSort3,
                         s.wDnSort1,
                         s.wDnSort2,
                         s.wDnSort3,
                         s.wRecType,
                         s.wRefNo;
            END;
            ELSE IF (@pShowOverDue = 'N')
            BEGIN
                SELECT   s.*
                FROM     #sIOUWarnList s
                WHERE    s.wRecType IN ( 'H', 'D' )
                ORDER BY s.wReportType,
                         s.wSort1,
                         s.wSort2,
                         s.wSort3,
                         s.wDnSort1,
                         s.wDnSort2,
                         s.wDnSort3,
                         s.wRecType,
                         s.wRefNo;
            END;
            ELSE IF (@pShowOverDue = 'I')
            BEGIN
                ;WITH
                 TmpWarnDtl AS
                    (   SELECT DISTINCT
                               s.wAgentCodeIn
                        FROM   #sIOUWarnList s
                        WHERE  s.wRecType = 'DD' AND s.wOverDueAmt = 0 AND s.wPenalty > 0)
                SELECT         s.*
                FROM           #sIOUWarnList s
                    INNER JOIN TmpWarnDtl wd
                               ON wd.wAgentCodeIn = s.wAgentCodeIn
                WHERE          s.wRecType IN ( 'H', 'D' )
                ORDER BY       s.wReportType,
                               s.wSort1,
                               s.wSort2,
                               s.wSort3,
                               s.wDnSort1,
                               s.wDnSort2,
                               s.wDnSort3,
                               s.wRecType,
                               s.wRefNo;
            END;
        END;
    END;
    exitsp:
    --------------------------------------------------------------------------------------------------------------------------
    -- Add Log when update
    DECLARE @sCageCodeIn  VARCHAR(14),
            @sAgentCodeIn VARCHAR(14),
            @sContentNew  NVARCHAR(1000),
            @sUpdDt       DATETIME2(7),
            @sLogRtnCode  NVARCHAR(1000),
            @sLogErrMsg   NVARCHAR(1000);
    SET @sAgentCodeIn = ISNULL( @pAgentCodeIn, '' );
    SET @sContentNew
        = N'pAgentCodeIn:' + fns.ToString( @pAgentCodeIn ) + N',' + N'pTranType:' + fns.ToString( @pTranType ) + N','
          + N'pShowSubLevel:' + fns.ToString( @pShowSubLevel ) + N',' + N'pShowOverDue:'
          + fns.ToString( @pShowOverDue ) + N',' + N'pDate:' + fns.ToString( @pDate ) + N',' + N'pShowLevel:'
          + fns.ToString( @pShowLevel ) + N',' + N'pShowLineGrp:' + fns.ToString( @pShowLineGrp ) + N','
          + N'pOverDueDays:' + fns.ToString( @pOverDueDays ) + N',' + N'pLineGrp:' + fns.ToString( @pLineGrp ) + N','
          + N'pGenSMS:' + fns.ToString( @pGenSMS ) + N',' + N'pUpdBy:' + fns.ToString( @pUpdBy );
    SET @sUpdDt = GETDATE();
    --
    EXEC spa.WriteTableLog @sDefaultMainCompNo,
                           @sCageCodeIn,
                           @sAgentCodeIn,
                           0,
                           'spqGetIOUWarnList',
                           NULL,
                           @sContentNew,
                           'i',
                           @pUpdBy,
                           @sUpdDt,
                           @sLogRtnCode OUTPUT,
                           @sLogErrMsg OUTPUT;
    --
    --clear temp table
    BEGIN
        IF OBJECT_ID( 'tempdb..#sIOUSettleList_MC' ) IS NOT NULL
            DROP TABLE #sIOUSettleList_MC;
        IF OBJECT_ID( 'tempdb..#sIOUPenaltyList_MC' ) IS NOT NULL
            DROP TABLE #sIOUPenaltyList_MC;
        IF OBJECT_ID( 'tempdb..#sIOUPenaltyDtl_MC' ) IS NOT NULL
            DROP TABLE #sIOUPenaltyDtl_MC;
        IF OBJECT_ID( 'tempdb..#sIOUPenalty_MC' ) IS NOT NULL
            DROP TABLE #sIOUPenalty_MC;
        IF OBJECT_ID( 'tempdb..#TmpIOUPenaltyDaily_MC' ) IS NOT NULL
            DROP TABLE #TmpIOUPenaltyDaily_MC;
        IF OBJECT_ID( 'tempdb..#sIOUWarnList_MC' ) IS NOT NULL
            DROP TABLE #sIOUWarnList_MC;
        IF OBJECT_ID( 'tempdb..#sTmpLevelList' ) IS NOT NULL
            DROP TABLE #sTmpLevelList;
        IF OBJECT_ID( 'tempdb..#sTmpLevelList2' ) IS NOT NULL
            DROP TABLE #sTmpLevelList2;
        IF OBJECT_ID( 'tempdb..#sIOUWarnList' ) IS NOT NULL
            DROP TABLE #sIOUWarnList;
        IF OBJECT_ID( 'tempdb..#sIOUPenalty_CurDate_MC' ) IS NOT NULL
            DROP TABLE #sIOUPenalty_CurDate_MC;
        IF OBJECT_ID( 'tempdb..#sIOUWarnSMS' ) IS NOT NULL
            DROP TABLE #sIOUWarnSMS;
        IF OBJECT_ID( 'tempdb..#sAllCapitalTran' ) IS NOT NULL
            DROP TABLE #sAllCapitalTran;
    END;

GO
