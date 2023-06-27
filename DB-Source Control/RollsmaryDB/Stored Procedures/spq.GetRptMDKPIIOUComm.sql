SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPIIOUComm](
--2020-04-17, spa.SetProcessMDKPIComm 字段改變,跟著改
	@pUsrRid BIGINT = 0,
	@pYearMth varchar(6),
	@pRptType VARCHAR(1) = ''
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--        @pYearMth VARCHAR(6) = '201811',
--		@pRptType VARCHAR(1) = 'Y'
-- EXEC [spa].[SetProcessMDKPIComm] 1000001414, '201510','Y','API'
BEGIN

	SET NOCOUNT ON;

	CREATE TABLE #sProcessRtn(
		wRecordType                 CHAR(1),        --API H / D
		wUsrRid                     BIGINT,
		wUsrID                      VARCHAR(15),
		wUsrCName                   NVARCHAR(30),
		wSalesUsrRid                BIGINT,
		wSalesUsrID                 VARCHAR(15),
		wSalesUsrCName              NVARCHAR(30),
		wTeamName                   NVARCHAR(40),
		wTeamRid                    BIGINT,
		wRole                       VARCHAR(30),
		wRoleCommRate               NUMERIC(12, 6),
		wTotalCommAmt               NUMERIC(22, 4), --業績(1)
		wTotalCommAmtRate           NUMERIC(12, 6), --業績%(1)
		wCommM_Rate                 NUMERIC(12, 6), --M數%(2)
		wCommM_RateColor            VARCHAR(20),
		wCommM_Amt                  NUMERIC(22, 4), --M業績(2)
		wCommM_Win_Amt              NUMERIC(22, 4), --M業績上(4)
		wCommM_Loss_Amt             NUMERIC(22, 4), --M業績下(4)
		wCommC_Rate                 NUMERIC(12, 6), --現金%(2)
		wCommC_RateColor            VARCHAR(20),
		wCommC_Amt                  NUMERIC(22, 4), --現金業績(2)
		wCommC_Win_Amt              NUMERIC(22, 4), --現金業績上(4)
		wCommC_Loss_Amt             NUMERIC(22, 4), --現金業績下(4)
		wTotalSettleMRate           NUMERIC(22, 6), --回M% (1)
		wMarkerAmt                  NUMERIC(22, 4), --本月出 (2)
		wSettleMarkerAmt            NUMERIC(22, 4), --本月回 (2) 
		wTotalActiveRate            NUMERIC(12, 6), --開發比例 (1) 
		wActiveRate                 NUMERIC(12, 6), --開工率% (3)
		wActiveRateColor            VARCHAR(20),
		wActiveCount                INT,            --開工戶 (X)
		wLossRate                   NUMERIC(12, 6), --流失率% (3)
		wLossRateColor              VARCHAR(20),
		wLossCount                  INT,            --流失戶 (X)
		wAgentCount                 INT,            --總戶口 (X) 
		wApiDetailType              VARCHAR(10),    --API Detail(RollType / Location)
		wDetailTitle                NVARCHAR(10),
		wCurrCode                   VARCHAR(3),
		wLocation                   VARCHAR(50),
		wType                       CHAR(1),
		wWinLossType                CHAR(1),
		wColor                      VARCHAR(20),    --API Detail
		wDetailRate                 NUMERIC(12, 6), --API Detail
		wRollCashComm               NUMERIC(22, 4), --API Detail
		wRollIOUComm                NUMERIC(22, 4), --API Detail
		wRollCashWinComm            NUMERIC(22, 4), --API Detail
		wRollCashLossComm           NUMERIC(22, 4), --API Detail
		wRollIOUWinComm             NUMERIC(22, 4), --API Detail
		wRollIOULossComm            NUMERIC(22, 4), --API Detail
		wRollHKDComm                NUMERIC(22, 4), --API Detail
		wRollCNYComm                NUMERIC(22, 4), --API Detail
		wTotalSettleMCommRate       NUMERIC(12, 6), --回M佣% MD佣金明細報表
		wReturnIOUCommAmt           NUMERIC(22, 4), --回M佣
		wActiveCommRate             NUMERIC(12, 6), -- 開發佣%
		wFinalCashCommAmt           NUMERIC(22, 4),
		wFinalIOUCommAmt            NUMERIC(22, 4),
		wFinalRoleCommAmt           NUMERIC(22, 4),
		wCreditRatioTargetCount     NUMERIC(22, 4),
		wCreditRatioTargetRateColor VARCHAR(20),
		wCreditRatioTargetRate      NUMERIC(12, 6),
		wNextTotalActiveRate        NUMERIC(12, 6), -- 下級開發%
		wNextActiveCommRate         NUMERIC(12, 6), -- 下級開發佣%
		wNextActiveCount            INT,            -- 下級開工戶
		wNextLossCount              INT,            -- 下級流失戶
		wNextFinalRoleCommAmt       NUMERIC(22, 4), -- 下級RoleComm
		wMarkerAmtHKD               NUMERIC(22, 4),
		wOutStandingAmt             NUMERIC(22, 4), --未回M (回M)
		wOutStandingAmtHKD          NUMERIC(22, 4), --未回M (回M)
		wOutStandingComm            NUMERIC(22, 4), --未回M佣 (回M)
		wMissAgentCount             INT,            --(業績 客戶資料)
		wMissAgentRate              NUMERIC(12, 6), --(業績 客戶資料)
		wMissAgentRollHKD           NUMERIC(22, 4), --(業績 客戶資料)
		wMissAgentRateColor         VARCHAR(20),    --(業績 客戶資料)
		wNonMissAgentCount          INT,            --(業績 客戶資料)
		wNonMissAgentRate           NUMERIC(12, 6), --(業績 客戶資料)
		wNonMissAgentRollHKD        NUMERIC(22, 4), --(業績 客戶資料)
		wNonMissAgentRateColor      VARCHAR(20),    --(業績 客戶資料)
		wAgentCodeIn                VARCHAR(14),    --API Detail
		wAgentCode_Display          NVARCHAR(30),	--API Detail
		wAgentCName                 NVARCHAR(50),	--API Detail
		wAgentNickName              NVARCHAR(40),	--API Detail
		wMDBossCName                NVARCHAR(50),	--API Detail
		wMDBossNickName             NVARCHAR(40),	--API Detail
		wAccountType                NVARCHAR(50),	--API Detail
		wStayArea                   NVARCHAR(460),	--API Detail
		wLanguage                   NVARCHAR(20),	--API Detail
		wFollowTeam                 NVARCHAR(40),	--API Detail
		wFollowMember               NVARCHAR(30),	--API Detail
		wActivePeriodInDays         INT,			--API Detail
		wLatestCompCName            NVARCHAR(30),	--API Detail
		wLatestInDateTime           DATETIME2(7),   --API Detail 本月最後一次入場
		wIsBossSpecial              VARCHAR(1),		--API Detail
		wCNYRollingAmt              NUMERIC(18, 4),	--API Detail
		wNonCNYRollingAmt           NUMERIC(18, 4),	--API Detail
		wCNYRollingRatio            NUMERIC(12, 6),	--API Detail
		wIsCNYRolling				CHAR(1),		--API Detail
		wYTARollingAmt              NUMERIC(18, 4),	--API Detail
		wNonYTARollingAmt           NUMERIC(18, 4),	--API Detail
		wYTARollingRatio            NUMERIC(12, 6),	--API Detail
		wIsYTARolling				CHAR(1),		--API Detail
		wDetailRemark               NVARCHAR(100),
		wCurDateTime                DATETIME2(7),   --API Detail
		wUpdDt                      DATETIME2(7),   --API Detail
		wStatus                     CHAR(1),
		wRefNo                      VARCHAR(20),
		wYearMth                    VARCHAR(6),
		wIOUType                    VARCHAR(50),
		wIsMiss                     CHAR(1),
		wIsCurMthIOU                CHAR(1),
		wIsCurMthRTN                CHAR(1),
		wStartDate                  DATETIME2(7),
		wEndDate                    DATETIME2(7),
		wOrgCashRoleCommAmt         NUMERIC(22, 4),
		wCommM_Amt_Cur              NUMERIC(22, 4),
		wCommM_Amt_Old              NUMERIC(22, 4),
		wPreLost1Count              INT,            -- 30 - 59日流失
		wPreLost2Count              INT,            -- 60 - 89日流失
		wYTAAgentCnt                INT,            -- 有營運戶口數
		wNonYTAAgentCnt             INT,            -- 非營運戶口數
		wCNYAgentCnt                INT,            -- 有CNY戶口數
		wNonCNYAgentCnt             INT,            -- 非營運戶口數
		wActiveCommAmt				NUMERIC(18, 4)  -- 玩家組 Fixed 開發佣金 Amt
	)

	INSERT INTO #sProcessRtn
	EXEC spa.SetProcessMDKPIComm @pUsrRid = @pUsrRid,     -- bigint
	                             @pYearMth = @pYearMth,   -- varchar(6)
	                             @pTryRun = 'Y',    -- char(1)
	                             @pOutputType = 'KPIMDMARKERDTLRPT', -- varchar(50)
								 @pIncludeProgramRolling = 'N'   --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	
	SELECT * FROM #sProcessRtn AS spr

END
GO
