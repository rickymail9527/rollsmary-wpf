SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMDKPIComm](
	@pUsrRid bigint,
	@pYearMth varchar(6),
	@pTryRun char(1) = 'Y',
	@pOutputType varchar(50) = 'API',
	@pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
)
AS
--DECLARE @pUsrRid BIGINT = 0, --10000000011933,
--        @pYearMth VARCHAR(6) = '202004',
--        @pTryRun CHAR(1) = 'Y',
--        @pOutputType VARCHAR(50) = 'KPIMDCOMMISSIONDTLRPT', --KPIMDCOMMISSIONSUMMARYRPT , KPIMDCOMMISSIONDTLRPT,KPIMDCOMMISSIONDTLRPT_OP, KPIMDMARKERDTLRPT, KPIMDMARKERDTLRPT_OP
--		@pIncludeProgramRolling AS VARCHAR(1) = 'N';

PRINT '0'
PRINT dbo.fnUTC8Now()
BEGIN

	SET NOCOUNT ON;

	DECLARE @sDB_Address varchar(50)
	SELECT @sDB_Address = CAST(CONNECTIONPROPERTY('local_net_address') AS varchar(50))
	--IF (@sDB_Address = '192.201.200.20') BEGIN
	--	SET @pYearMth = '201807';
	--END
	 /*
	DECLARE @sRtn TABLE
	(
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
		wActiveCommAmt				NUMERIC(18, 4) , -- 玩家組 Fixed 開發佣金 Amt		
		wOperateRefNo				VARCHAR(20),    --YTA
		wRollSource					VARCHAR(15),	--本金類型
		wCapitalAmtHKD					NUMERIC(18, 4),	--本金
		wAgentLevelIsStopM			VARCHAR(1)      --上線戶口停M
	)
	select *
	from @sRtn
	return;
	--*/
	--SET @pYearMth = '201802'

	/*
		Get Usr Team & Role
		--Get Team Leader/Manager
		--GetMDKPI_AgentFollow
		--Missing data follow agent
		Check agent more than 1 follower
		TeamRoles Comm
		GetAgent Rolling -> #sTmpAgentRollTran
		Rolling * 佣率 eKPICommSet
		x回M率
		x回M佣
		xM價值
		x實M佣
		x開發率
		x實出佣
		x實出職級佣 
		xHandle manager & leader
	*/

	DECLARE @sRole VARCHAR(30) = 'MEMBER',
			@sHaveHistory CHAR(1) = 'N',
			@sCreditRollingRatioStd NUMERIC(12, 6) = 3.15; -- 批額倍數N倍目標, OP#22126
	
	DECLARE @sBeginTranCount INT = 0

	SET @sBeginTranCount = @@trancount;

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y',
			@sDateBeforeThreeMth DATE,
			@sEndDateOfThreeMth DATE;

	SELECT  @sCurYearMth = wCurYearMth ,
            @sCurDateTime = wCurDateTime ,
            @sCurMonthStartDateTime = wCurMonthStartDateTime ,
            @sCurMonthEndDateTime = wCurMonthEndDateTime ,
            @sIsCurrent = wIsCurrent
    FROM    dbo.fnGetMD_MthPeriod(@pYearMth)

	SET @pYearMth = @sCurYearMth

	CREATE TABLE #sRtn
	(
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
		wActiveCommAmt				NUMERIC(18, 4), -- 玩家組 Fixed 開發佣金 Amt
		wOperateRefNo				VARCHAR(20),    --YTA
		wRollSource					VARCHAR(15),	--本金類型
		wCapitalAmtHKD					NUMERIC(18, 4),	--本金
		wAgentLevelIsStopM			VARCHAR(1)      --上線戶口停M
	);

	--跟進戶口連下線
	CREATE TABLE #sTmpAgentFollow
	(
		wTeamRID                  BIGINT,
		wGroupID                  NVARCHAR(100),
		wUsrRiD                   BIGINT,
		wRole                     VARCHAR(30),
		wLvlAgentCodeIn           VARCHAR(14),
		wAgentCodeIn              VARCHAR(14),
		wIsFollow                 VARCHAR(1),
		wKPIDevelopmentRateType   VARCHAR(10),
		wIncludeCreditRatioTarget VARCHAR(1),
		wIsBossSpecial			  VARCHAR(1),
		wIsBossCustomer			  VARCHAR(1),
		wAgentLevelIsStopM		  VARCHAR(1)
	);

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

	CREATE TABLE #sTmpAgentMiss(
		wAgentCodeIn VARCHAR(14),
		wUsrRID BIGINT,
		wTeamRID BIGINT,
		wIsNickName CHAR(1),
		wIsNationality CHAR(1),
		wRollAmtHKD NUMERIC(22,4),
		wIsMDCompInfo CHAR(1),
		wIsMDLoyaltyRating CHAR(1)
	)

	CREATE TABLE #sTmpAgentRollTran(
		wLvlAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollCashAmt numeric(22,4),
		wRollIOUAmt numeric(22,4),
		wRollCashComm numeric(22,4),
		wRollIOUComm numeric(22,4),
		wRollCashAmtHKD numeric(22,4),
		wRollIOUAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	CREATE TABLE #sTmpMDCommTranRoll(
		wUsrRID bigint,
		--wTeamRID bigint,
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollCashAmt numeric(22,4),
		wRollIOUAmt numeric(22,4),
		wRollCashAmtHKD numeric(22,4),
		wRollIOUAmtHKD numeric(22,4),
		wRollCashComm numeric(22,4),
		wRollIOUComm numeric(22,4),
		wMiss_RollCashAmtHKD numeric(22,4),
		wMiss_RollIOUAmtHKD numeric(22,4)
	)

	CREATE TABLE #sTmpMDCommTran(
		wUsrRID bigint,
		wTeamRID bigint,
		wOrgCashCommAmt numeric(18,4),
		wOrgIOUCommAmt numeric(18,4),
		wOrgCashRoleCommAmt numeric(18,4),
		wOrgIOURoleCommAmt numeric(18,4),
		wMRateIOUCommAmt numeric(18,4),
		wReturnIOUCommAmt numeric(18,4),
		wFinalCashCommAmt numeric(18,4),
		wFinalIOUCommAmt numeric(18,4),
		wFinalRoleCommAmt numeric(18,4),
		wOp_OrgIOUCommAmt numeric(18,4),
		wOp_ReturnIOUCommAmt numeric(18,4),
		wOp_FinalIOUCommAmt numeric(18,4),
		wOp_FinalRoleCommAmt numeric(18,4)
	)

	--本月借/還Marker 
	CREATE TABLE #sTmpIOUTran (
		wAgentCodeIn varchar(14),
		wUsrRid bigint,
		wMType varchar(5),
		wRefNo varchar(15),
		wRefRID bigint,
		wCurrCode char(3),
		wAmount numeric(18,4),
		wAmountHKD numeric(18,4),
		wTotSetAmt numeric(18,4),
		wTotSetAmtHKD numeric(18,4),
		wOrgCommAmt numeric(18,4),
		wIsCurMthIOU char(1),
		wIsCurMthSettle char(1),
		wLastSettleDate date,
		wType varchar(50),
		wTranType varchar(50),
		wOperateRefNo varchar(20),
		wOpRollAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	-- Outstanding Marker 
	CREATE TABLE #sTmpOutstandingIOUTran (
		wAgentCodeIn varchar(14),
		wUsrRid bigint,
		wMType varchar(5),
		wRefNo varchar(15),
		wRefRID bigint,
		wCurrCode char(3),
		wAmount numeric(18,4),
		wAmountHKD numeric(18,4),
		wTotSetAmt numeric(18,4),
		wTotSetAmtHKD numeric(18,4),
		wOrgCommAmt numeric(18,4),
		wIsCurMthIOU char(1),
		wIsCurMthSettle char(1),
		wLastSettleDate date,
		wType varchar(50),
		wTranType varchar(50),
		wOperateRefNo varchar(20),
		wOpRollAmtHKD numeric(22,4),
		wIsMiss CHAR(1)

	)
	CREATE TABLE #sTmpMDCommRateTran(
		wUsrRID bigint,
		wIOUAmtHKD numeric(22,4),
		wNonOP_Miss_IOUAmtHKD NUMERIC(22,4), 
		wOp_IOUAmtHKD numeric(22,4),
		wSettleIOUAmtHKD numeric(22,4),
		wReturnMRate numeric(22,6),
		wReturnMCommRate numeric(12,6),
		wAgentCount int,
		wActiveCount int,
		wLoseCount int,
		wActiveRate numeric(12,6),
		wActiveCommRate numeric(12,6),
		wCreditRatioTargetCount INT,
		wMissAgentCount INT, --(業績 客戶資料)
		wMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wNonMissAgentCount INT, --(業績 客戶資料)
		wNonMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wNonMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wPreLost1Count int, -- 30 - 59日流失
		wPreLost2Count INT --60 - 89日流失
	)

	CREATE TABLE #sTmpMDCommRateTranByTeam(
		wUsrRID bigint,
		wTeamRID bigint,
		wActiveCommRate numeric(12,6),
		wActiveCommAmt numeric(18, 4) -- OP#29639, 玩家組: (只針對玩家組) 實出佣金 = 產出佣金 + 開發率相對應的佣金
	)

	CREATE TABLE #sExcludedIOU (
		wRefNo VARCHAR(50)
	)

	CREATE TABLE #sTmpOpRollTran(
		wRefNo varchar(20),
		wLvlAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1),
		wWinLossType char(1),   --W /L
		wRollAmt numeric(22,4),
		wRollComm numeric(22,4),
		wRollAmtHKD numeric(22,4),
		wIsMiss CHAR(1)
	)

	CREATE TABLE #sTmpLocationColor(
		wSorting INT,
		wLocation VARCHAR(50),
		wTitle NVARCHAR(50),
		wColor VARCHAR(50)
	)
	--INSERT INTO #sTmpLocationColor VALUES (1,'macau',N'澳門','rgb(114, 102, 186)')
	--INSERT INTO #sTmpLocationColor VALUES (2,'philippines',N'菲律賓','rgb(4, 159, 233)')
	--INSERT INTO #sTmpLocationColor VALUES (5,'korea',N'韓國','rgb(23, 180, 152)')
	--INSERT INTO #sTmpLocationColor VALUES (4,'australia',N'澳洲','rgb(153, 195, 33)')
	--INSERT INTO #sTmpLocationColor VALUES (3,'vietnam',N'越南','rgb(222, 161, 61)')
	--INSERT INTO #sTmpLocationColor VALUES (6,'cambodia',N'柬埔寨','rgb(209, 89, 104)')
	--INSERT INTO #sTmpLocationColor VALUES (7,'foreign',N'海外團','rgb(18, 100, 193)')
	INSERT INTO #sTmpLocationColor VALUES (1,'macau',N'澳門','7266BA')
	INSERT INTO #sTmpLocationColor VALUES (2,'philippines',N'菲律賓','049FE9')
	INSERT INTO #sTmpLocationColor VALUES (5,'korea',N'韓國','17B498')
	INSERT INTO #sTmpLocationColor VALUES (4,'australia',N'澳洲','99C321')
	INSERT INTO #sTmpLocationColor VALUES (3,'vietnam',N'越南','DEA13D')
	INSERT INTO #sTmpLocationColor VALUES (6,'cambodia',N'柬埔寨','D15968')
	INSERT INTO #sTmpLocationColor VALUES (7,'foreign',N'海外團','1264C1')

	CREATE TABLE #sTmpTypeColor(
		wSorting INT,
		wType VARCHAR(50),
		wTitle NVARCHAR(50),
		wColor VARCHAR(50)
	)
	--INSERT INTO #sTmpTypeColor VALUES (1,'A',N'A數','rgb(114, 102, 186)')
	--INSERT INTO #sTmpTypeColor VALUES (2,'B',N'B數','rgb(23, 180, 152)')
	--INSERT INTO #sTmpTypeColor VALUES (3,'Y',N'營運','rgb(222, 161, 61)')
	INSERT INTO #sTmpTypeColor VALUES (1,'A',N'A數','7266BA')
	INSERT INTO #sTmpTypeColor VALUES (2,'B',N'B數','17B498')
	INSERT INTO #sTmpTypeColor VALUES (3,'Y',N'營運','DEA13D')

	CREATE TABLE #sRecentThreeYearMth
	(
		RN             INT,
		wYearMth       VARCHAR(6),
		wYear          VARCHAR(4),
		wMonth         VARCHAR(2),
		wStartDate     DATE,
		wEndDate       DATE,
		wStartDateTime DATETIME2(7),
		wEndDateTime   DATETIME2(7)
	);
	INSERT INTO #sRecentThreeYearMth
	(
		RN,
		wYearMth,
		wYear,
		wMonth,
		wStartDate,
		wEndDate,
		wStartDateTime,
		wEndDateTime
	)
	SELECT ROW_NUMBER() OVER (ORDER BY msp.wYear + msp.wMonth DESC) - 1,
		   msp.wYear + msp.wMonth,
		   msp.wYear,
		   msp.wMonth,
		   msp.wStartDate,
		   msp.wEndDate,
		   msp.wStartDateTime,
		   msp.wEndDateTime
	FROM dbo.mSettlePeriod AS msp
	WHERE msp.wCompNo = 95
		  AND msp.wYear + msp.wMonth
		  BETWEEN dbo.fnAddYearMth(@pYearMth, -2) AND @pYearMth;

	SELECT @sDateBeforeThreeMth = srtym.wStartDate
	FROM #sRecentThreeYearMth AS srtym
	WHERE srtym.RN = 2;

	SELECT @sEndDateOfThreeMth = CAST(srtym.wEndDateTime AS DATE)
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 0;

	CREATE TABLE #sTmpTotalCommAmtRate(
		wRole varchar(30),
		wMaxCommAmt numeric(18,6)
	)
	INSERT INTO #sTmpTotalCommAmtRate VALUES ('MEMBER', 24000),('LEADER',36000),('MANAGER',70000)

	CREATE TABLE #sTmpCurrRateMth
	(
		wCurrCode VARCHAR(3),
		wFxRate   DECIMAL(18, 6)
	);

	INSERT INTO #sTmpCurrRateMth
	(
		wCurrCode,
		wFxRate
	)
	SELECT wCurrCode,
		   wFxRate
	FROM dbo.fnGetCurrList_All('', 'HKD', @pYearMth, '');

	SELECT wCurrCode,
           wCName,
           wEName,
           wFxRate,
           wFxRateDivide,
           wFxRate_Mth,
           wFxRateDivide_Mth,
           wToCurrCode,
           wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())

	CREATE TABLE #tmpCurrRateOpRoll(
		wCurrCode VARCHAR(3),
		wYearMth  VARCHAR(6),
		wFxRate DECIMAL(18, 6),
		wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (wCurrCode, wYearMth)
	);

	INSERT INTO #tmpCurrRateOpRoll
	Select DF.wCurrCode, DF.wYearMth, CU.wFxRate, DF.DefaultFxRate From
	(
		Select distinct srtym.wYearMth AS wYearMth, CP1.wCurrCode, CP1.wToCurrCode, ISNULL(CP1.wFxRate, 1) AS DefaultFxRate  
		From dbo.mCurrencyPeriod CP1
		INNER JOIN #sRecentThreeYearMth AS srtym ON 1 = 1
		Where CP1.wToCurrCode ='HKD' and CP1.wType = 'DEFAULT'
	) AS DF Left Join
	(
		Select wYearMth, wCurrCode, wToCurrCode, wFxRate 
		From  dbo.mCurrencyPeriod
		Where wToCurrCode ='HKD' and wType = 'MONTH'
	) AS CU
	ON DF.wYearMth = CU.wYearMth AND DF.wCurrCode = CU.wCurrCode

	CREATE TABLE #sTmpMCommAdj(
		wTeamName NVARCHAR(40),
		wRate NUMERIC(12,6)
	)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-JJ', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-冬', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-SUNNY', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-HUNK', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-BILLY', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'A-YAN', 0.27)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-STEVEN', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-桃', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-CRYSTAL', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-LENG', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-EMILY', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'P-光', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-A 李婉琪', 0.5)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-A 蔣永發', 0.5)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-P 李國民', 0.75)
	INSERT INTO #sTmpMCommAdj VALUES (N'菲-韓 李旼愛', 0.75)

	CREATE TABLE #sLastRolling
	(
		RN                      INT,
		wUsrRiD                 BIGINT,
		wLvlAgentCodeIn         BIGINT,
		wKPIDevelopmentRateType VARCHAR(10),
		wCompNo                 INT,
		wDate                   DATE,
		wYearMth                VARCHAR(6),
		wIsForeign              VARCHAR(1)
	);

	--***********Get Usr Team & Role******************************************
	--If member > Following Agent & LevelList
	DECLARE @pLineGrp		NVARCHAR(10) = '',
			@pRole			VARCHAR(10),			--身份 MEMBER | LEADER
			@pIsCurrent		VARCHAR(1),
			@pTeamList		VARCHAR(1000) = ''      --Filter Team

	SELECT @pRole = CASE WHEN etm.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE etm.wRole END,
		   @sRole =  CASE WHEN etm.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE etm.wRole END
    FROM dbo.eTeamMembers AS etm
    WHERE (etm.wUsrRID = @pUsrRid OR (ISNULL(@pUsrRid, 0) = 0))
          AND etm.wStatus = 'A'
          AND
          (
              (
                  etm.wYearMth = @pYearMth
                  AND @sIsCurrent = 'N'
              )
              OR
              (
                  etm.wYearMth = ''
                  AND @sIsCurrent = 'Y'
              )
          );

	IF (ISNULL(@pUsrRid, 0) = 0)
	BEGIN
		SET @sRole = '';
	    SET @pRole = 'LEADER';
	END

	CREATE TABLE #sAllTeamLeader
	(
		RowID    BIGINT,
		wRole    VARCHAR(30),
		wTeamRID BIGINT,
		wStatus  CHAR(1),
		wYearMth VARCHAR(6),
		wUsrRID  BIGINT
	);

	CREATE TABLE #sTeamStructure
	(
		wTeamRID      BIGINT,
		wGroupID      NVARCHAR(100),
		wLeaderRole   VARCHAR(30),
		wLeaderUsrRID BIGINT,		
		wMemberUsrRID BIGINT,
		wKPIDevelopmentRateType VARCHAR(10)
	);

	CREATE TABLE #sTeamRoleCommRate
	(
		wTeamRID      BIGINT,
		wRole   VARCHAR(30),
		wCommRate numeric(12,6)
	);

	-- Get Team Leader/Manager
	INSERT INTO #sAllTeamLeader
	(
		RowID,
		wRole,
		wTeamRID,
		wStatus,
		wYearMth,
		wUsrRID
	)
	SELECT etm.RowID,
		   etm.wRole,
		   etm.wTeamRID,
		   etm.wStatus,
		   etm.wYearMth,
		   etm.wUsrRID
	FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
	WHERE (
			  (
				  @sIsCurrent = 'Y'
				  AND etm.wYearMth = ''
			  )
			  OR
			  (
				  @sIsCurrent = 'N'
				  AND etm.wYearMth = @sCurYearMth
			  )
		  )
		  AND etm.wStatus = 'A'
		  AND etm.wRole != 'MEMBER'
		  AND (etm.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0)
	UNION ALL
	SELECT vtm.RowID,
		   vtm.wRole,
		   vtm.wTeamRID,
		   vtm.wStatus,
		   vtm.wYearMth,
		   vtm.wUsrRID
	FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
	WHERE @sIsCurrent = 'N'
		  AND vtm.wYearMth = @sCurYearMth
		  AND vtm.wStatus = 'A'
		  AND vtm.wRole != 'MEMBER'
		  AND (vtm.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

	--SELECT '#732',* FROM #sAllTeamLeader AS satl;

	--GetMDKPI_AgentFollow
	DECLARE @pJsonOutput NVARCHAR(MAX);
	EXEC spq.GetMDKPI_AgentFollow @pUsrRid = @pUsrRid,                       
								  @pYearMth = @sCurYearMth,               
								  @pLineGrp = @pLineGrp,                    
								  @pRole = @pRole,                  
								  @pIsCurrent = @sIsCurrent,                  
								  @pTeamList = '',                    
								  @pJsonOutput = @pJsonOutput OUTPUT; 

	INSERT INTO #sTmpAgentFollow
	(
	    wTeamRID,
	    wGroupID,
	    wUsrRiD,
	    wRole,
	    wLvlAgentCodeIn,
	    wAgentCodeIn,
	    wIsFollow,
	    wKPIDevelopmentRateType,
		wIncludeCreditRatioTarget,
		wIsBossSpecial,
		wIsBossCustomer,
		wAgentLevelIsStopM
	)
	SELECT faf.wTeamRID,
		   faf.wGroupID,
		   faf.wUsrRiD,
		   faf.wRole,
		   faf.wLvlAgentCodeIn,
		   faf.wAgentCodeIn,
		   faf.wIsFollow,
		   faf.wKPIDevelopmentRateType,
		   faf.wIncludeCreditRatioTarget,
		   faf.wIsBossSpecial,
		   faf.wIsBossCustomer,
		   faf.wAgentLevelIsStopM
	--FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') as faf
	FROM
		OPENJSON(@pJsonOutput)
		WITH
		(
			wTeamRID BIGINT '$.wTeamRID',
			wGroupID NVARCHAR(100) '$.wGroupID',
			wUsrRiD BIGINT '$.wUsrRiD',
			wRole VARCHAR(10) '$.wRole',
			wLvlAgentCodeIn VARCHAR(14) '$.wLvlAgentCodeIn',
			wAgentCodeIn VARCHAR(14) '$.wAgentCodeIn',
			wIsFollow VARCHAR(1) '$.wIsFollow', -- 'Y' = Follow Agent    
			wKPIDevelopmentRateType VARCHAR(10) '$.wKPIDevelopmentRateType',
			wIncludeCreditRatioTarget VARCHAR(1) '$.wIncludeCreditRatioTarget',
			wIsBossSpecial VARCHAR(1) '$.wIsBossSpecial',
			wIsBossCustomer VARCHAR(1) '$.wIsBossCustomer',
			wAgentLevelIsStopM		VARCHAR(1) '$.wAgentLevelIsStopM'
		) AS faf
	WHERE faf.wRole = 'MEMBER';

		--SELECT '#762',* FROM #sTmpAgentFollow AS staf WHERE staf.wRole = 'MEMBER';

		--Missing data follow agent
		;WITH cteAgentFollow AS (
			SELECT staf.wAgentCodeIn,staf.wUsrRiD, staf.wTeamRID 
			FROM #sTmpAgentFollow AS staf 
			WHERE staf.wLvlAgentCodeIn = staf.wAgentCodeIn 
			GROUP BY staf.wAgentCodeIn,staf.wUsrRiD, staf.wTeamRID
		), cteAgentRollDayCount AS (
			SELECT caf.wAgentCodeIn, COUNT(DISTINCT mabrd.wDate) AS wRollDayCount
			FROM cteAgentFollow caf 
			LEFT JOIN dbo.mAgentBalRollingDay AS mabrd ON mabrd.wAgentCodeIn = caf.wAgentCodeIn
			GROUP BY caf.wAgentCodeIn
		), cteAgentMD AS (
			SELECT caf.wAgentCodeIn, COUNT(amci.RowID) AS wCompCnt, ISNULL(ami.LoyaltyRating, '') AS wLoyaltyRating 
			FROM cteAgentFollow caf
			LEFT JOIN SUNERP.dbo.AgentMD AS am ON am.AgentCodeIn = caf.wAgentCodeIn AND am.RecStatus <> 'D'
			LEFT JOIN sunerp.dbo.AgentMDInfo AS ami ON ami.RefRID = am.RowID
			LEFT JOIN SUNERP.dbo.AgentMDCompInfo AS amci ON amci.RefRID = am.RowID AND amci.RecStatus = 'A'
			GROUP BY ISNULL(ami.LoyaltyRating, ''),
                     caf.wAgentCodeIn
		), cteIsCredit AS (
			SELECT caf.wAgentCodeIn,
				   (CASE
						WHEN SUM(ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)) > 0 THEN
							'Y'
						ELSE
							'N'
					END
				   ) AS wIsCredit
			FROM cteAgentFollow       AS caf
			LEFT JOIN dbo.eCreditTran AS ect
				ON ect.wAgentCodeIn = caf.wAgentCodeIn AND ect.wStatus = 'O'
			GROUP BY caf.wAgentCodeIn
		)
		INSERT INTO #sTmpAgentMiss
		(
		    wAgentCodeIn,
		    wUsrRID,
		    wTeamRID,
		    wIsNickName,
		    wIsNationality,
		    wRollAmtHKD,
			wIsMDCompInfo,
			wIsMDLoyaltyRating
		)
		SELECT caf.wAgentCodeIn,
			   caf.wUsrRiD,
			   caf.wTeamRID,
			   (CASE WHEN ISNULL(ma.wNickName, '') = '' THEN 'Y' ELSE 'N' END) AS wIsNickName,
			   (CASE
					WHEN
					(
						ISNULL(ma.wNationality, '') = ''
						OR
						(
							ISNULL(ma.wNationality, '') = 'CHN'
							AND ISNULL(mae.wProvinceCode, '') = ''
						)
					) THEN 'Y'
					ELSE 'N'
				END
			   )                                                               AS wIsNationality,
				0,
				IIF(amd.wCompCnt = 0 AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDCompInfo,
				IIF((fgai.wIsCapital = 'Y' OR fgai.wAgentType = 'AGENT') AND amd.wLoyaltyRating = '' AND cis.wIsCredit = 'Y', 'Y', 'N') AS wIsMDLoyaltyRating
				--'N' AS wIsMDCompInfo,
				--'N' AS wIsMDLoyaltyRating
		FROM cteAgentFollow                                 AS caf
		INNER JOIN dbo.mAgent                               AS ma
			ON ma.wAgentCodeIn = caf.wAgentCodeIn
		CROSS APPLY dbo.fnGetAgentIdentity(ma.wAgentCodeIn) AS fgai
		INNER JOIN dbo.mAgentExt        AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN cteAgentRollDayCount AS ardc
			ON ardc.wAgentCodeIn = caf.wAgentCodeIn
		INNER JOIN cteAgentMD           AS amd
			ON amd.wAgentCodeIn = caf.wAgentCodeIn
		INNER JOIN cteIsCredit AS		cis
			ON cis.wAgentCodeIn = caf.wAgentCodeIn
		WHERE (
				  ISNULL(ma.wNickName, '') = ''
				  OR
				  (
					  ISNULL(ma.wNationality, '') = ''
					  OR
					  (
						  ISNULL(ma.wNationality, '') = 'CHN'
						  AND ISNULL(mae.wProvinceCode, '') = ''
					  )
				  )
				  OR
				  (
					  ((
						  (
							  fgai.wIsCapital = 'Y'
							  OR fgai.wAgentType = 'AGENT'
						  )
						  AND
						  (
							  amd.wCompCnt = 0
							  OR amd.wLoyaltyRating = ''
						  )
					  )
					  OR
					  (
						  fgai.wAgentType = 'GAMBLERS'
						  AND amd.wCompCnt = 0
					  ))
					  AND cis.wIsCredit = 'Y'
				  )
			  )
			  AND ardc.wRollDayCount >= 3;

		----/*  For Testing
		--INSERT INTO #sTmpAgentMiss
		--(
		--    wAgentCodeIn,
		--    wUsrRID,
		--    wTeamRID,
		--    wIsNickName,
		--    wIsNationality,
		--    wRollAmtHKD
		--)
		--VALUES
		--(   '1000034763',  -- wAgentCodeIn - varchar(14)
		--    1000002390,   -- wUsrRID - bigint
		--    10000000010080,   -- wTeamRID - bigint
		--    'Y',  -- wIsNickName - char(1)
		--    '',  -- wIsNationality - char(1)
		--    10000 -- wRollAmtHKD - numeric(22, 4)
		-- )
		--*/
		--
		INSERT INTO #sTeamStructure
		(
			wTeamRID,
			wGroupID,
			wLeaderRole,
			wLeaderUsrRID,
			wMemberUsrRID,
			wKPIDevelopmentRateType
		)
		SELECT DISTINCT
			   satl.wTeamRID,
			   mt.wGroupID,
			   satl.wRole,
			   satl.wUsrRID,
			   staf.wUsrRiD,
			   mt.wKPIDevelopmentRateType
		FROM #sAllTeamLeader AS satl
		LEFT JOIN #sTmpAgentFollow AS staf
			ON staf.wTeamRID = satl.wTeamRID
		LEFT JOIN dbo.mTeam AS mt ON mt.RowId = satl.wTeamRID;

		UPDATE tmp SET 
			tmp.wLeaderRole = 'MANAGER'
		FROM #sTeamStructure tmp
		WHERE tmp.wLeaderRole LIKE '%MANAGER%';

		WITH cteIsDevelop AS (
			SELECT sts.wLeaderUsrRID FROM #sTeamStructure AS sts WHERE sts.wKPIDevelopmentRateType = 'DEVELOP'
		)
		UPDATE sts SET sts.wKPIDevelopmentRateType = 'DEVELOP'
		FROM #sTeamStructure AS sts
		INNER JOIN cteIsDevelop AS id ON id.wLeaderUsrRID = sts.wLeaderUsrRID;

		--SELECT '#848', * FROM #sTeamStructure AS sts;

        INSERT INTO #sTmpAgentList
                ( wUsrRiD,
                  wRole,
                  wAgentCodeIn,
                  wTeamRID
		      )
                SELECT  wUsrRiD ,
                        wRole ,
                        wAgentCodeIn ,
                        wTeamRID
                FROM    #sTmpAgentFollow
                WHERE   wIsFollow = 'Y';

	--獲取戶口的所有下線
        INSERT  INTO #sTmpGrpLevelList
                ( wAgentCodeIn ,
                  wLvlAgentCodeIn ,
                  wUsrRiD ,
                  wRole
		      )
                SELECT  wAgentCodeIn ,
                        wLvlAgentCodeIn ,
                        wUsrRiD ,
                        wRole
                FROM    #sTmpAgentFollow;

	SELECT DISTINCT
           wAgentCodeIn
    INTO #sAgentList
    FROM #sTmpGrpLevelList;	

	--****Check agent more than 1 follower  (Carey)*********************

	--*****TeamRoles Comm (Carey)**********************
	--#sTeamRoleCommRate , wKPIType = 'RollComm_MD', if m team more than 1 leader / manager(include SR.1,SR.2), commRate = commRate/Count
	;With cteTeamRoleCount AS (
		SELECT satl.wTeamRID, (CASE WHEN satl.wRole LIKE '%MANAGER%' THEN 'MANAGER' ELSE satl.wRole END) wRole, COUNT(1) AS wCount
 		FROM #sAllTeamLeader satl
		WHERE satl.wRole = 'LEADER' OR satl.wRole LIKE '%MANAGER%'
		GROUP BY (CASE
                 WHEN satl.wRole LIKE '%MANAGER%' THEN
                 'MANAGER'
                 ELSE
                 wRole
                 END
                 ),
                 satl.wTeamRID
	)
	INSERT INTO #sTeamRoleCommRate
	(
		wTeamRID,
		wRole,
		wCommRate
	)
	SELECT ctrc.wTeamRID,
		   ctrc.wRole,
		   ROUND(erms.wCommRate / ctrc.wCount, 6, 1)
	FROM cteTeamRoleCount AS ctrc
	INNER JOIN dbo.mTeam AS mt
		ON ctrc.wTeamRID = mt.RowId
	INNER JOIN dbo.eReturnMCommSet AS erms
		ON erms.wRole = ctrc.wRole
		   AND erms.wKPIType = 'RollComm_MD'
		   --AND erms.wGroupID = mt.wGroupID
		   AND erms.wTeamRid = mt.RowId
		   AND erms.wYearMth = @pYearMth
		   AND erms.wStatus = 'A';

	--SELECT * FROM #sTeamRoleCommRate AS strcr ORDER BY strcr.wTeamRID;

	SELECT @sHaveHistory = IIF(COUNT(1) > 0, 'Y', 'N') FROM dbo.eMDCommTran AS emct WHERE emct.wYear + emct.wMonth = @pYearMth;

	--SET @sHaveHistory = 'N'

	PRINT @sHaveHistory;

	--RETURN;
	IF (@sHaveHistory = 'N')
	BEGIN 
	-- Perpare Rolling Data
		BEGIN
			--SELECT ert.*
			--INTO #sTmpAllRollTran
			--FROM #sAgentList AS sal
			--INNER JOIN dbo.eRollTran AS ert
			--	ON ert.wAgentCodeIn = sal.wAgentCodeIn
			--WHERE SUBSTRING(ert.wPeriodCodeIn, 4, 6) <= @pYearMth;
			CREATE TABLE #sTmpAllRollTranDtl ( [RowID] bigint, [wAgentCodeIn] varchar(14), [wTranNo] varchar(14), [wCurrCode] varchar(3), [wCompNo] int, [wYear] varchar(4), [wMonth] varchar(2), [wYearMth] varchar(6), [wSettleInstantTranNo] varchar(20), [wShift] char(1), [wRolling] decimal(22,4), [wDate] date, [wFxRate] decimal(12,6), [wFxRateChip] decimal(12,6) )

			INSERT INTO #sTmpAllRollTranDtl
			(
			    RowID,
			    wAgentCodeIn,
			    wTranNo,
			    wCurrCode,
			    wCompNo,
			    wYear,
			    wMonth,
			    wYearMth,
			    wSettleInstantTranNo,
			    wShift,
			    wRolling,
			    wDate,
			    wFxRate,
			    wFxRateChip
			)
			SELECT ertd.RowID,
				   ertd.wAgentCodeIn,
				   ertd.wTranNo,
				   ertd.wCurrCode,
				   ertd.wCompNo,
				   ertd.wYear,
				   ertd.wMonth,
				   ertd.wYear + ertd.wMonth AS wYearMth,
				   ertd.wSettleInstantTranNo,
				   ertd.wShift,
				   ertd.wRolling,
				   ertd.wDate,
				   ertd.wFxRate,
				   ertd.wFxRateChip
			--INTO #sTmpAllRollTranDtl
			FROM #sAgentList AS sal
				INNER JOIN dbo.eRollTranDtl AS ertd
					ON ertd.wAgentCodeIn = sal.wAgentCodeIn
			WHERE ertd.wYear + ertd.wMonth <= @pYearMth;
		END
	-- Calculation Logic
		INSERT INTO #sTmpMDCommRateTran
		(
		    wUsrRID,
		    wIOUAmtHKD,
		    wSettleIOUAmtHKD,
		    wReturnMRate,
			wReturnMCommRate,
		    wAgentCount,
		    wActiveCount,
		    wLoseCount,
		    wActiveRate,
			wActiveCommRate,
			wCreditRatioTargetCount,
			wMissAgentCount,
			wMissAgentRate,
			wMissAgentRollHKD,
			wNonMissAgentCount,
			wNonMissAgentRate,
			wNonMissAgentRollHKD,
			wPreLost1Count,
			wPreLost2Count
		)
		SELECT staf.wUsrRiD, 0, 0, 0, 0, COUNT(DISTINCT staf.wLvlAgentCodeIn), 0, 0, 0, 0, 0,0,0,0,0,0,0, 0, 0
		FROM #sTmpAgentFollow AS staf
		GROUP BY staf.wUsrRiD;

		--SELECT '#955', * FROM #sTmpMDCommRateTran AS stmcrt ORDER BY stmcrt.wUsrRID;

	    --*****GetAgent Rolling (David)****************************************** 
	    	--INSERT INTO #sTmpAgentRollTran by agent, Type(A,B,Y), wCurr, wLocation(包海外), W/L
	    	--sum rollingCash & RollingM (現金 = (CASH, CAPITAL, MIOU月息) MARKER = (IOU, CIOU))
	    	WITH cteRollingAB AS
	        (
	            SELECT ertd.wAgentCodeIn,
	                   ertd.wTranNo,
	                   ertd.wCurrCode,
	                   mc.wLocation,
	                   IIF(ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ), 'A', 'B') AS wShowType,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0)) AS wRollingCash,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0)) AS wRollingIOU,
	                   IIF(ert.wCustWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingCashHKD,
	                   SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio * ertd.wFxRate * ertd.wFxRateChip, 0)) AS wRollingIOUHKD
	            FROM dbo.eRollTran AS ert WITH (NOLOCK)
	            INNER JOIN #sAgentList AS sal
	                ON sal.wAgentCodeIn = ert.wAgentCodeIn
	            INNER JOIN #sTmpAllRollTranDtl AS ertd WITH (NOLOCK)
	                ON ertd.wTranNo = ert.wTranNo
	            INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	                ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollTypeCode <> ''
	            INNER JOIN dbo.mCompany AS mc
	                ON mc.wCompNo = ertd.wCompNo
	            WHERE /*ertd.wYear + ertd.wMonth*/ ertd.wYearMth = @pYearMth
	                  --AND ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' )
	                  AND ISNULL(ertd.wSettleInstantTranNo, '') = '' AND ertd.wShift <> 4
					  AND ((@pIncludeProgramRolling='Y') OR (@pIncludeProgramRolling='N' AND ISNULL(ert.wProgramCentreRID,0)=0) OR (@pIncludeProgramRolling='O' AND ISNULL(ert.wProgramCentreRID,0)<>0))  --OP#36774,介面&報表加入Program數Section顯示
	            GROUP BY IIF(ISNULL(ert.wShowType, '') IN ( '', 'BX', 'E' ), 'A', 'B'),
	                     IIF(ert.wCustWinLoss >= 0, 'W', 'L'),
	                     ertd.wAgentCodeIn,
	                     ertd.wTranNo,
	                     ertd.wCurrCode,
	                     mc.wLocation
	            UNION ALL
	            SELECT eftd.wAgentCodeIn,
	                   eftd.wRollTranNo AS wTranNo,
	                   eftd.wCustCurrCode AS wCurrCode,
	                   'foreign' AS wLocation,
	                   'A' AS wShowType,
	                   SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling, 0)) AS wRollingCash,
	                   SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling, 0)) AS wRollingIOU,
	                   IIF(eftd.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   --SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingCashHKD,
	       --            SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * (eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) * (mfgs.wCustFxRate / mfgs.wCustFxRateDiv), 0)) AS wRollingIOUHKD
					   SUM(IIF(eftd.wCapitalType IN ( 'C', 'S' ), eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv), 0)) AS wRollingCashHKD,
	                   SUM(IIF(eftd.wCapitalType IN ( 'I', 'CI' ), eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv), 0)) AS wRollingIOUHKD
	            FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
	            INNER JOIN #sAgentList AS sal
	                ON sal.wAgentCodeIn = eftd.wAgentCodeIn
	            --INNER JOIN dbo.mForeignGameSite mfgs WITH (NOLOCK)
	            --    ON eftd.wGameSite = mfgs.wGameSiteCode
	            --INNER JOIN dbo.mSettlePeriod AS msp WITH (NOLOCK)
	            --    ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
				LEFT JOIN dbo.mCurrencyPeriod mcp ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
				LEFT JOIN dbo.mCurrencyPeriod mcp2 ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
	            LEFT JOIN dbo.mLookUp mluGameSite ON eftd.wGameSite = mluGameSite.wCode AND mluGameSite.wType = 'F_GAMESITE'
				WHERE eftd.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
	                  AND eftd.wStatusForeign NOT IN ( '4', '9' )
					  AND mluGameSite.wParentCode NOT IN ('USA') AND mluGameSite.wActive = 'Y'
					  AND eftd.wGameSite NOT IN ('203', '205') -- OP#32059, Exclude 墨爾本皇冠和悉尼星城的海外點業績
	            GROUP BY IIF(eftd.wWinLoss >= 0, 'W', 'L'),
	                     eftd.wAgentCodeIn,
	                     eftd.wRollTranNo,
	                     eftd.wCustCurrCode
	        )
	        INSERT INTO #sTmpAgentRollTran
	        (
	            wLvlAgentCodeIn,
	            wCurrCode,
	            wLocation,
	            wType,
	            wWinLossType,
	            wRollCashAmt,
	            wRollIOUAmt,
				wRollCashAmtHKD,
				wRollIOUAmtHKD,
				wIsMiss
	        )
	        SELECT stgll.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wShowType,
	               r.wWinLossType,
	               SUM(r.wRollingCash),
	               SUM(r.wRollingIOU),
				   SUM(r.wRollingCashHKD),
	               SUM(r.wRollingIOUHKD),
				   'N'
	        FROM #sTmpGrpLevelList AS stgll
	        INNER JOIN cteRollingAB AS r
	            ON r.wAgentCodeIn = stgll.wAgentCodeIn
	        GROUP BY stgll.wLvlAgentCodeIn,
	                 r.wCurrCode,
	                 r.wLocation,
	                 r.wShowType,
	                 r.wWinLossType;
	    
	        ;WITH cteOperateLocation AS (
				SELECT eods.wRefNo, ISNULL(mc.wLocation, 'foreign') AS wLocation 
				FROM opt.eOPTranDtlSection eods
				LEFT JOIN dbo.eRollTranDtlOperate AS ertdo ON ertdo.wOperateTranRefNo = eods.wRefNo
				LEFT JOIN dbo.eRollTran ert ON ertdo.wTranNo = ert.wTranNo
				LEFT JOIN dbo.mCompany mc ON ert.wCompNo = mc.wCompNo
				GROUP BY eods.wRefNo, mc.wLocation
			), cteSettleOperateInThisMth AS (
				SELECT eotds.wRefNo
				FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				WHERE eotds.wStatusOperate = '11'
				AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
				GROUP BY eotds.wRefNo
			), cteSettleOperate AS (
				SELECT sotm.wRefNo
				FROM cteSettleOperateInThisMth AS sotm
				LEFT JOIN opt.eOPTranDtlSection AS eotds WITH (NOLOCK) ON eotds.wRefNo = sotm.wRefNo AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) > @pYearMth
				WHERE eotds.wRefNo IS NULL
				GROUP BY sotm.wRefNo
			--), cteSettleOperate AS (
			--	SELECT eotds.wRefNo
			--	FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
			--	WHERE eotds.wStatusOperate = '11'
			--	AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) = @pYearMth
			--	GROUP BY eotds.wRefNo
			), cteOperate AS
	        (
	            SELECT 
					   eotds.wRefNo,
					   eotds.wIntroducer AS wAgentCodeIn,
	                   eotds.wSettleCurrCode AS wCurrCode,
	                   mc.wLocation,
	                   'Y' AS wShowType,
	                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingCash,
	                   --SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * eotds.wMutiplyPercentage / 100) AS wRollingIOU,
					   0 AS wRollingCash,
					   SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100)) AS wRollingIOU,
	                   IIF(eotds.wWinLoss >= 0, 'W', 'L') AS wWinLossType,
					   --SUM(IIF(ertdr.wRollTypeCode IN ( 'C', 'MI', 'S' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingCashHKD,
	       --            SUM(IIF(ertdr.wRollTypeCode IN ( 'I', 'CI' ), ertdr.wRollRatio, 0) * ertd.wFxRate * ertd.wFxRateChip * eotds.wMutiplyPercentage / 100) AS wRollingIOUHKD
						0 AS wRollingCashHKD,
						SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wRollingIOUHKD
	            FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				INNER JOIN cteSettleOperate cso ON eotds.wRefNo = cso.wRefNo
				INNER JOIN #sAgentList AS sal
                ON sal.wAgentCodeIn = eotds.wIntroducer
				--INNER JOIN dbo.eRollTran ert ON eotds.wRefNo = ert.wRefNoOperate
				--INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
    --            ON ertd.wTranNo = ert.wTranNo
	   --         INNER JOIN dbo.eRollTranDtlRatio AS ertdr WITH (NOLOCK)
	   --             ON ertdr.wReferRID = ertd.RowID
				LEFT JOIN #tmpCurrRateOpRoll curr
				ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
	            INNER JOIN cteOperateLocation AS mc
	                ON mc.wRefNo = eotds.wRefNo
	            WHERE eotds.wStatusOperate NOT IN ( '4', '9' ) AND SUBSTRING(eotds.wPeriodCodeIn, 4, 6) <> '201808'
	            GROUP BY IIF(eotds.wWinLoss >= 0, 'W', 'L'),
	                     eotds.wIntroducer,
	                     eotds.wSettleCurrCode,
	                     mc.wLocation,
						 eotds.wRefNo
	        )
			INSERT INTO #sTmpOpRollTran
			(
			    wRefNo,
				wLvlAgentCodeIn,
			    wCurrCode,
			    wLocation,
			    wType,
			    wWinLossType,
			    wRollAmt,
			    wRollComm,
			    wRollAmtHKD,
				wIsMiss
			)
			SELECT r.wRefNo,
				   stgll.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wShowType,
	               r.wWinLossType,
	               SUM(r.wRollingIOU),
				   0,
	               SUM(r.wRollingIOUHKD),
				   'N'
	        FROM #sTmpGrpLevelList AS stgll
	        INNER JOIN cteOperate AS r ON r.wAgentCodeIn = stgll.wAgentCodeIn
	        GROUP BY r.wRefNo,
					 stgll.wLvlAgentCodeIn,
					 r.wCurrCode,
	                 r.wLocation,
	                 r.wShowType,
	                 r.wWinLossType;

	        INSERT INTO #sTmpAgentRollTran
	        (
	            wLvlAgentCodeIn,
	            wCurrCode,
	            wLocation,
	            wType,
	            wWinLossType,
	            wRollCashAmt,
	            wRollIOUAmt,
				wRollCashAmtHKD,
				wRollIOUAmtHKD,
				wIsMiss
	        )
	        SELECT r.wLvlAgentCodeIn,
	               r.wCurrCode,
	               r.wLocation,
	               r.wType,
	               r.wWinLossType,
	               0,
	               SUM(r.wRollAmt),
				   0,
	               SUM(r.wRollAmtHKD),
				   'N'
	        FROM #sTmpOpRollTran AS r
	        GROUP BY r.wLvlAgentCodeIn,
	                 r.wCurrCode,
	                 r.wLocation,
	                 r.wType,
	                 r.wWinLossType;

			UPDATE ort SET 
				ort.wIsMiss = 'Y'
			FROM #sTmpOpRollTran AS ort
			INNER JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = ort.wLvlAgentCodeIn

			UPDATE tart SET 
				tart.wIsMiss = 'Y'
			FROM #sTmpAgentRollTran AS tart
			INNER JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = tart.wLvlAgentCodeIn

			;WITH cteMissDataAgentSum AS (
				SELECT stam.wAgentCodeIn, SUM(stam.wRollAmtHKD) AS wRollAmtHKD
				FROM #sTmpAgentMiss AS stam
				LEFT JOIN #sTmpAgentRollTran AS tart ON tart.wLvlAgentCodeIn = stam.wAgentCodeIn
				GROUP BY stam.wAgentCodeIn
			)
			UPDATE stam SET
				stam.wRollAmtHKD = cte.wRollAmtHKD
			FROM #sTmpAgentMiss AS stam
			INNER JOIN cteMissDataAgentSum cte ON cte.wAgentCodeIn = stam.wAgentCodeIn
	    
	    	--SELECT '#1198',*
	     --   FROM #sTmpAgentRollTran AS sard
	    	--ORDER BY sard.wLvlAgentCodeIn, sard.wLocation, sard.wType;
	    
	    	--*****Rolling * 佣率 eKPICommSet (David)********************************************
	    	--#sTmpAgentRollTran > #sTmpMDCommTran wRollCashAmt, wRollIOUAmt, wOrgCashCommAmt, wOrgIOUCommAmt
	    	SELECT ekcs.RowID,
	               ekcs.wYear,
	               ekcs.wMonth,
	               ekcs.wDeptRid,
	               ekcs.wGroupID,
	               ekcs.wCommType,
	               ekcs.wLocation,
	               ekcs.wType,
	               ekcs.wWinLossType,
	               ekcs.wCurrCode,
	               ekcs.wCommRate,
	               ekcs.wStatus,
	               ekcs.wUpdBy,
	               ekcs.wUpdDt,
				   ekcs.wTeamLocation,
				   ekcs.wIsBossCustomer
			INTO #sTmpMDCommRateRoll 
	    	FROM dbo.eKPICommSet AS ekcs 
	    	WHERE ekcs.wYear + ekcs.wMonth = @pYearMth
	    	AND ekcs.wStatus = 'A';
	    
	    	--SELECT '#1224', * FROM #sTmpMDCommRateRoll AS tmcrr;
	    	
			--計算#sTmpAgentRollTran 的佣金價值
	    	;WITH cteRollCommRate AS
	    	(
	    		SELECT DISTINCT
	    			   staf.wLvlAgentCodeIn,
	    			   staf.wGroupID,
	    			   tart.wCurrCode,
	    			   tart.wLocation,
	    			   tart.wType,
	    			   tart.wWinLossType,
	    			   tart.wRollCashAmt,
	    			   tart.wRollIOUAmt,
	    			   stmcrr.wDeptRid,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'CASH', ISNULL(stmcrr.wCommRate, 0), 0)) AS wCashCommRate,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'IOU', ISNULL(stmcrr.wCommRate, 0), 0)) AS wIOUCommRate
	    		FROM #sTmpAgentFollow AS staf
				INNER JOIN dbo.mTeam AS mt ON staf.wTeamRID = mt.RowID
	    		INNER JOIN #sTmpAgentRollTran AS tart
	    			ON tart.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
	    		LEFT JOIN #sTmpMDCommRateRoll AS stmcrr
	    			ON stmcrr.wCurrCode = IIF(tart.wCurrCode NOT IN ( 'HKD', 'CNY', 'PHP' ), 'HKD', tart.wCurrCode) --OP#21057 Use HKD, IIF(tart.wLocation = 'foreign' AND tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'OTHERS', tart.wCurrCode)
	    			   AND stmcrr.wGroupID = staf.wGroupID
	    			   AND stmcrr.wLocation = tart.wLocation
	    			   AND stmcrr.wType = tart.wType
	    			   AND stmcrr.wWinLossType = tart.wWinLossType
					   AND mt.wLocation = stmcrr.wTeamLocation
					   AND stmcrr.wIsBossCustomer = staf.wIsBossCustomer
	    		GROUP BY staf.wLvlAgentCodeIn,
	    				 staf.wGroupID,
	    				 tart.wCurrCode,
	    				 tart.wLocation,
	    				 tart.wType,
	    				 tart.wWinLossType,
	    				 tart.wRollCashAmt,
	    				 tart.wRollIOUAmt,
	    				 stmcrr.wDeptRid
	    	)
	    	UPDATE tart
	    	SET tart.wRollCashComm = ISNULL(tart.wRollCashAmtHKD / 100000 * cr.wCashCommRate, 0),
	    		tart.wRollIOUComm = ISNULL(tart.wRollIOUAmtHKD / 100000 * cr.wIOUCommRate, 0)
	    	FROM #sTmpAgentRollTran AS tart
	    	INNER JOIN cteRollCommRate AS cr
	    		ON cr.wLvlAgentCodeIn = tart.wLvlAgentCodeIn
	    		   AND cr.wCurrCode = tart.wCurrCode
	    		   AND cr.wLocation = tart.wLocation
	    		   AND cr.wType = tart.wType
	    		   AND cr.wWinLossType = tart.wWinLossType
			WHERE tart.wIsMiss <> 'Y';

			--計算#sTmpOpRollTran 的佣金價值
			;WITH cteRollCommRate AS
	    	(
	    		SELECT DISTINCT
	    			   staf.wLvlAgentCodeIn,
	    			   staf.wGroupID,
	    			   tart.wCurrCode,
	    			   tart.wLocation,
	    			   tart.wType,
	    			   tart.wWinLossType,
	    			   tart.wRollAmt,
	    			   stmcrr.wDeptRid,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'CASH', ISNULL(stmcrr.wCommRate, 0), 0)) AS wCashCommRate,
	    			   MAX(IIF(ISNULL(stmcrr.wCommType, '') = 'IOU', ISNULL(stmcrr.wCommRate, 0), 0)) AS wIOUCommRate
	    		FROM #sTmpAgentFollow AS staf
				INNER JOIN dbo.mTeam AS mt ON staf.wTeamRID = mt.RowID
	    		INNER JOIN #sTmpOpRollTran AS tart
	    			ON tart.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
	    		LEFT JOIN #sTmpMDCommRateRoll AS stmcrr
	    			ON stmcrr.wCurrCode = IIF(tart.wCurrCode NOT IN ( 'HKD', 'CNY', 'PHP' ), 'HKD', tart.wCurrCode) --OP#21057 Use HKD, IIF(tart.wLocation = 'foreign' AND tart.wCurrCode NOT IN ( 'HKD', 'CNY' ), 'OTHERS', tart.wCurrCode)
	    			   AND stmcrr.wGroupID = staf.wGroupID
	    			   AND stmcrr.wLocation = tart.wLocation
	    			   AND stmcrr.wType = tart.wType
	    			   AND stmcrr.wWinLossType = tart.wWinLossType
					   AND mt.wLocation = stmcrr.wTeamLocation
					   AND stmcrr.wIsBossCustomer = staf.wIsBossCustomer
	    		GROUP BY staf.wLvlAgentCodeIn,
	    				 staf.wGroupID,
	    				 tart.wCurrCode,
	    				 tart.wLocation,
	    				 tart.wType,
	    				 tart.wWinLossType,
	    				 tart.wRollAmt,
	    				 stmcrr.wDeptRid
	    	)
	    	UPDATE tart
	    	SET tart.wRollComm = ISNULL(tart.wRollAmtHKD / 100000 * cr.wIOUCommRate, 0)
	    	FROM #sTmpOpRollTran AS tart
	    	INNER JOIN cteRollCommRate AS cr
	    		ON cr.wLvlAgentCodeIn = tart.wLvlAgentCodeIn
	    		   AND cr.wCurrCode = tart.wCurrCode
	    		   AND cr.wLocation = tart.wLocation
	    		   AND cr.wType = tart.wType
	    		   AND cr.wWinLossType = tart.wWinLossType
			WHERE tart.wIsMiss <> 'Y';
	    
		--Member Rolling & Roll佣金 #sTmpMDCommTranRoll, miss data不計算
	    	INSERT INTO #sTmpMDCommTranRoll
	    	(
	    	    wUsrRID,
	    	    --wTeamRID,
	    	    wCurrCode,
	    	    wLocation,
	    	    wType,
	    	    wWinLossType,
	    	    wRollCashAmt,
	    	    wRollIOUAmt,
	    	    wRollCashComm,
	    	    wRollIOUComm,
				wRollCashAmtHKD,
				wRollIOUAmtHKD,
				wMiss_RollCashAmtHKD,
				wMiss_RollIOUAmtHKD
	    	)
	    	SELECT stal.wUsrRiD,
	    		   --stal.wTeamRID,
	    		   tart.wCurrCode,
	    		   tart.wLocation,
	    		   tart.wType,
	    		   tart.wWinLossType,
	    		   SUM(tart.wRollCashAmt),
	    		   SUM(tart.wRollIOUAmt),
	    		   SUM(CASE WHEN tart.wIsMiss = 'Y' THEN 0 ELSE tart.wRollCashComm END),
	    		   SUM(CASE WHEN tart.wIsMiss = 'Y' THEN 0 ELSE tart.wRollIOUComm END),
				   SUM(tart.wRollCashAmtHKD),
	    		   SUM(tart.wRollIOUAmtHKD),
				   SUM(CASE WHEN tart.wIsMiss = 'Y' THEN tart.wRollCashAmtHKD ELSE 0 END),
	    		   SUM(CASE WHEN tart.wIsMiss = 'Y' THEN tart.wRollIOUAmtHKD ELSE 0 END)
	    	FROM #sTmpAgentRollTran AS tart
	    	INNER JOIN #sTmpAgentList AS stal
	    		ON tart.wLvlAgentCodeIn = stal.wAgentCodeIn
	    	GROUP BY stal.wUsrRiD,
	    			 --stal.wTeamRID,
	    			 tart.wCurrCode,
	    			 tart.wLocation,
	    			 tart.wType,
	    			 tart.wWinLossType;
	    
	    	--SELECT '#1361',* FROM #sTmpMDCommTranRoll;
	    
	    	INSERT INTO #sTmpMDCommTran
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wOrgCashCommAmt,
	    	    wOrgIOUCommAmt,
				wOrgCashRoleCommAmt,
	    	    wOrgIOURoleCommAmt,
	    	    wMRateIOUCommAmt,
	    	    wReturnIOUCommAmt,
	    	    wFinalCashCommAmt,
	    	    wFinalIOUCommAmt,
				wFinalRoleCommAmt,
				wOp_OrgIOUCommAmt,
				wOp_ReturnIOUCommAmt,
				wOp_FinalIOUCommAmt,
				wOp_FinalRoleCommAmt
	    	)
	    	SELECT DISTINCT stal.wUsrRiD, stal.wTeamRID, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 FROM #sTmpAgentList AS stal;
	    	
			--Member 佣金result, 計算OrgCommAmt
	    	;WITH cteData AS
	    	(
	    		SELECT stmtr.wUsrRID,
	    			   --stmtr.wTeamRID,
	    			   SUM(stmtr.wRollCashComm) AS wRollCashComm,
	    			   SUM(stmtr.wRollIOUComm) AS wRollIOUComm,
					   SUM(CASE WHEN stmtr.wType = 'Y' THEN stmtr.wRollIOUComm ELSE 0 END) AS wOp_RollIOUComm,
	    			   0 AS wMRateIOUCommAmt,
	    			   0 AS wReturnIOUCommAmt,
	    			   0 AS wFinalCashCommAmt,
	    			   0 AS wFinalIOUCommAmt
	    		FROM #sTmpMDCommTranRoll AS stmtr
	    		GROUP BY stmtr.wUsrRID
	    	)
	    	UPDATE stmtr
	    	SET stmtr.wOrgCashCommAmt = d.wRollCashComm,
	    		stmtr.wOrgIOUCommAmt = d.wRollIOUComm,
				stmtr.wOp_OrgIOUCommAmt = d.wOp_RollIOUComm
	    	FROM #sTmpMDCommTran AS stmtr
	    	INNER JOIN cteData AS d
	    		ON d.wUsrRID = stmtr.wUsrRID;
	    
	    	--SELECT * FROM #sTmpMDCommTran AS stmct ORDER BY stmct.wUsrRID;

			;WITH cteUsrAgentMiss AS 
			(
				SELECT stam.wUsrRID,COUNT(1) AS wMissCount
				FROM #sTmpAgentMiss AS stam
				GROUP BY stam.wUsrRID
			), cteUsrMissRollingAmt AS 
			(
				SELECT stmctr.wUsrRID, SUM(stmctr.wRollCashAmtHKD + stmctr.wRollIOUAmtHKD) AS wTotRollAmtHKD, SUM(stmctr.wMiss_RollCashAmtHKD + stmctr.wMiss_RollIOUAmtHKD) AS wTotMissRollAmtHKD
				FROM #sTmpMDCommTranRoll AS stmctr
				GROUP BY stmctr.wUsrRID
			)
			UPDATE stmcrt SET
				stmcrt.wMissAgentCount = ISNULL(uam.wMissCount,0),
				stmcrt.wMissAgentRate = CAST(ISNULL(uam.wMissCount,0) AS NUMERIC(12,6)) / CAST(stmcrt.wAgentCount AS NUMERIC(12,6)),
				stmcrt.wMissAgentRollHKD = ISNULL(mra.wTotMissRollAmtHKD,0),
				stmcrt.wNonMissAgentCount = stmcrt.wAgentCount - ISNULL(uam.wMissCount,0),
				stmcrt.wNonMissAgentRate = (CAST(stmcrt.wAgentCount AS NUMERIC(12,6)) - CAST(ISNULL(uam.wMissCount,0) AS NUMERIC(12,6))) / CAST(stmcrt.wAgentCount AS NUMERIC(12,6)),
				stmcrt.wNonMissAgentRollHKD = wTotRollAmtHKD - wTotMissRollAmtHKD
			FROM #sTmpMDCommRateTran AS stmcrt
            LEFT JOIN cteUsrAgentMiss AS uam ON uam.wUsrRID = stmcrt.wUsrRID
 	    	LEFT JOIN cteUsrMissRollingAmt AS mra ON mra.wUsrRID = stmcrt.wUsrRID

			--********EXCLUDE [無轉碼 & 100% M回M 整張單]既MARKER 單*********************************
			
			;WITH cteAllMReturnM AS
			(
				-- 100% M回M 整張單
				SELECT iou.wRefNo
				FROM dbo.eIOUTran AS iou
				INNER JOIN dbo.eIOUTran AS rtn
					ON rtn.wRefNo = iou.wRefNo
					   AND rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
				WHERE iou.wTranType LIKE '%O'
					  AND ISNULL(rtn.wReturnType,'') IN ( 'R', 'M' )
					  AND rtn.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY iou.wRefNo
				HAVING MAX(iou.wAmount) - SUM(rtn.wAmount) = 0
				UNION
				SELECT iou.wRefNo
				FROM dbo.eSpecialIOUTran AS iou
				INNER JOIN dbo.eSpecialIOUTran AS rtn
					ON rtn.wRefNo = iou.wRefNo
					   AND rtn.wTranType IN ( 'SR', 'IR', 'CIR' )
				WHERE iou.wTranType LIKE '%O'
					  AND ISNULL(rtn.wReturnType,'') IN ( 'R', 'M' )
					  AND rtn.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY iou.wRefNo
				HAVING MAX(iou.wAmount) - SUM(rtn.wAmount) = 0
			),
				 cteNoRolling AS
			(
				-- 無轉碼
				SELECT eit.wRefNo
				FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				LEFT JOIN dbo.eRollTranDtlIOU AS rtdi WITH (NOLOCK) 
				    ON eit.wRefNo = rtdi.wIOURefNo
				LEFT JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
					ON ertd.RowID = rtdi.wReferRID AND ertd.wTranNo = rtdi.wTranNo
				WHERE eit.wTranType LIKE '%O'
					  AND eit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY eit.wRefNo
				HAVING SUM(ISNULL(ertd.wRolling, 0)) = 0
				UNION
				SELECT esit.wRefNo
				FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
				LEFT JOIN opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
					ON eotds.wRefNo = esit.wOperateRefNo
				WHERE esit.wType = 'Y'
					  AND esit.wTranType LIKE '%O'
					  AND esit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY esit.wRefNo
				HAVING SUM(ISNULL(eotds.wRolling, 0)) = 0
				UNION
				SELECT esit.wRefNo
				FROM dbo.eSpecialIOUTran AS esit WITH (NOLOCK)
				LEFT JOIN dbo.eForeignTran AS eft WITH (NOLOCK)
					ON eft.wForeignTourNo = eft.wForeignTourNo
				WHERE esit.wType = 'F'
					  AND esit.wTranType LIKE '%O'
					  AND esit.wCurDateTime
					  BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
				GROUP BY esit.wRefNo
				HAVING SUM(ISNULL(eft.wRolling, 0)) = 0
			)
			INSERT INTO #sExcludedIOU
			(
				wRefNo
			)
			SELECT mrm.wRefNo
			FROM cteAllMReturnM AS mrm
			INNER JOIN cteNoRolling AS nor
				ON nor.wRefNo = mrm.wRefNo;

			--SELECT * FROM #sExcludedIOU AS sei;
	    
	    	--********回M率 (Carey)*********************************
	    	--Insert into #sTmpIOUTran, 回M率以 HKD 計算, IOU 本月借/還marker 但不包營運
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo,wOpRollAmtHKD,wIsMiss)
	    	SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'IOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				'',
				ei.wTranType,
				'',
				0, --wOpRollAmtHKD
				'N' --isMiss
	    	FROM #sAgentList AS sal
			INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			AND ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY')
			AND ei.wAmount <> 0
			AND sei.wRefNo IS NULL;

	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo,wOpRollAmtHKD,wIsMiss)
	    	SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'SIOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				ei.wType,
				ei.wTranType,
				ei.wOperateRefNo,
				0,
				'N'  --isMiss
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE (ei.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime)
	    	AND ei.wTranType NOT IN ('CWR','TSO','TSR')  --CWO 營運公司下數 客人未取 當已經還單
			AND (ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY') OR ei.wType = 'Y')  --營運
			AND sei.wRefNo IS NULL
			AND ei.wAmount <> 0
			AND (ei.wType <> 'Y' OR RIGHT(ei.wTranType, 1) <> 'O')

			--營運 本月
			;WITH cteOpRef AS (
				SELECT stort.wRefNo FROM #sTmpOpRollTran stort
				GROUP BY stort.wRefNo
			)
	    	INSERT INTO #sTmpIOUTran
	    	(wAgentCodeIn, wUsrRid, wMType, wRefNo, wRefRID, wCurrCode, wAmount, wAmountHKD, wTotSetAmt, wTotSetAmtHKD, wOrgCommAmt, wIsCurMthIOU, wIsCurMthSettle, wLastSettleDate
			,wType,wTranType,wOperateRefNo,wOpRollAmtHKD,wIsMiss)
	    	SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'SIOU' AS wMType, ei.wRefNo, 
	    		--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
				ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN 'Y' ELSE 'N' END),
				'N',
				ei.wLastSettleDate,
				ei.wType,
				ei.wTranType,
				ei.wOperateRefNo,
				0,
				'N'  --isMiss
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN cteOpRef cor ON cor.wRefNo = ei.wOperateRefNo
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode
	    	WHERE ei.wTranType NOT IN ('CWR','TSO','TSR')  --CWO 營運公司下數 客人未取 當已經還單
			AND (ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY') OR ei.wType = 'Y')  --營運
			AND sei.wRefNo IS NULL
			AND ei.wAmount <> 0
			AND ei.wType = 'Y' AND RIGHT(ei.wTranType, 1) = 'O'

			--將IOU 上線AGENT IS MISS 轉為Y
			UPDATE stit SET
				stit.wIsMiss = 'Y'
			FROM #sTmpIOUTran AS stit
			INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = stit.wAgentCodeIn
			INNER JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = stgll.wLvlAgentCodeIn
	    	
	    	;WITH cteIOUTranByUsr AS (
	    		SELECT sti.wUsrRid,
	    			   SUM(sti.wAmountHKD) AS wIOUAmtHKD,
					   SUM(CASE WHEN sti.wIsMiss = 'Y' AND sti.wType <> 'Y' THEN sti.wAmountHKD ELSE 0 END) AS wNonOPMissIOUAmtHKD,
					   SUM(CASE WHEN sti.wType = 'Y' THEN sti.wAmountHKD ELSE 0 END) AS wOp_IOUAmtHKD,
	    			   SUM(sti.wTotSetAmtHKD) AS wSettleIOUAmtHKD,
	    			   (SUM(sti.wTotSetAmtHKD) / (CASE
	    											 WHEN SUM(sti.wAmountHKD) > 0 THEN
	    												 SUM(sti.wAmountHKD)
	    											 ELSE
	    												 1
	    										 END
	    										)) * 100 AS wReturnMRate
	    		FROM #sTmpIOUTran AS sti
				WHERE sti.wTranType <> 'CWO'   
	    		GROUP BY sti.wUsrRid
	    	)
			UPDATE stmrt
			SET stmrt.wIOUAmtHKD = ISNULL(sti.wIOUAmtHKD,0),
				stmrt.wNonOP_Miss_IOUAmtHKD = ISNULL(sti.wNonOPMissIOUAmtHKD,0),
				stmrt.wOp_IOUAmtHKD = ISNULL(sti.wOp_IOUAmtHKD,0),
				stmrt.wSettleIOUAmtHKD = ISNULL(sti.wSettleIOUAmtHKD,0),
				stmrt.wReturnMRate = ISNULL(sti.wReturnMRate,0)
			FROM #sTmpMDCommRateTran AS stmrt
			LEFT JOIN cteIOUTranByUsr AS sti
				ON stmrt.wUsrRID = sti.wUsrRid
	    		
	    	--********回M佣 (Carey)*********************************
	    	--RollingM * 回M佣金率 > #sTmpMDCommTran wOrgIOUCommAmt > wMRateIOUCommAmt
	    	;WITH cteGroupID AS (
	    		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	    			   staf.wUsrRiD,
	    			   staf.wGroupID
	    		FROM #sTmpAgentFollow AS staf
	    	),
	    	cteMRateComm AS (
	    		SELECT stmrt.wUsrRID, ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate
	    		FROM #sTmpMDCommRateTran stmrt
	    		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	    		LEFT JOIN dbo.eTeamTarget ett ON IIF(stmrt.wReturnMRate < 0,0,stmrt.wReturnMRate) >= ett.wTarget AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = (CASE WHEN sts.wGroupID = '' THEN 'AGENT' ELSE sts.wGroupID END)
	    		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	    		GROUP BY stmrt.wUsrRID
	    	)
	    	UPDATE stmrt SET 
	    		stmrt.wReturnMCommRate = cmc.wReturnMCommRate
	    	FROM #sTmpMDCommRateTran stmrt
	    	LEFT JOIN cteMRateComm cmc ON stmrt.wUsrRID = cmc.wUsrRID

			--SELECT '#1663',* FROM #sTmpMDCommRateTran

			--SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	  --  			   staf.wUsrRiD,
	  --  			   staf.wGroupID
	  --  		FROM #sTmpAgentFollow AS staf
			--;WITH cteGroupID AS (
	  --  		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	  --  			   staf.wUsrRiD,
	  --  			   staf.wGroupID
	  --  		FROM #sTmpAgentFollow AS staf
	  --  	)
	  --  	SELECT stmrt.wUsrRID--, ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate
	  --  	FROM #sTmpMDCommRateTran stmrt
	  --  	INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	  --  	LEFT JOIN dbo.eTeamTarget ett ON IIF(stmrt.wReturnMRate < 0,0,ISNULL(stmrt.wReturnMRate,0)) >= ett.wTarget AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = (CASE WHEN sts.wGroupID = '' THEN 'AGENT' ELSE sts.wGroupID END)
	  --  	WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	  --  	GROUP BY stmrt.wUsrRID
	    
	    	UPDATE stmt SET 
	    		stmt.wMRateIOUCommAmt = (stmt.wOrgIOUCommAmt - stmt.wOp_OrgIOUCommAmt) * stmrt.wReturnMCommRate / 100 --wOrgIOUCommAmt & wOp_OrgIOUCommAmt 已不包括Miss
	    	FROM #sTmpMDCommTran stmt
	    	INNER JOIN #sTmpMDCommRateTran stmrt ON stmt.wUsrRID = stmrt.wUsrRID
	    
	    	--********M價值 < Rolling * 回M率 > M單 (Carey)*********************************
	    	-- wMRateIOUCommAmt > #sTmpIOUTran wIsCurMthIOU = 'Y',wOrgCommAmt
	    	UPDATE sti SET 
	    		--sti.wOrgCommAmt = (CASE WHEN sti.wIsMiss = 'Y' THEN 0 ELSE ROUND((sti.wAmountHKD / (stmrt.wIOUAmtHKD - stmrt.wNonOP_Miss_IOUAmtHKD - stmrt.wOp_IOUAmtHKD)) * stmt.wMRateIOUCommAmt,4,1) END)
	    		sti.wOrgCommAmt = (CASE WHEN sti.wIsMiss = 'Y' THEN 0 ELSE (sti.wAmountHKD / (stmrt.wIOUAmtHKD - stmrt.wNonOP_Miss_IOUAmtHKD - stmrt.wOp_IOUAmtHKD)) * stmt.wMRateIOUCommAmt END)
			FROM #sTmpIOUTran sti 
	    	LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sti.wUsrRid
	    	WHERE sti.wIsCurMthIOU = 'Y' AND sti.wAmountHKD > 0 AND stmrt.wIOUAmtHKD > 0 
			AND sti.wType <> 'Y'

			-- Operate Marker CommAmt
			;WITH cteOpRollComm AS (
				SELECT stort.wRefNo, 
					SUM(stort.wRollComm) AS wRollComm,
					SUM(stort.wRollAmtHKD) AS wRollAmtHKD
				FROM #sTmpOpRollTran stort
				GROUP BY stort.wRefNo
			)
	    	UPDATE sti SET
				sti.wOrgCommAmt = (CASE WHEN sti.wIsMiss = 'Y' THEN 0 ELSE stort.wRollComm END),
				sti.wOpRollAmtHKD = stort.wRollAmtHKD
			FROM #sTmpIOUTran sti 
			INNER JOIN cteOpRollComm stort ON sti.wOperateRefNo = stort.wRefNo
			WHERE sti.wIsCurMthIOU = 'Y'
			AND sti.wType = 'Y'

			--SELECT '1269',* FROM #sTmpIOUTran sti WHERE sti.wIsCurMthIOU = 'Y'

	    	--********實M佣 (Carey)*********************************
			--舊單 找出舊單的價值
			;WITH cteUsrTeam AS (
				SELECT staf.wUsrRiD, MIN(staf.wTeamRID) AS wTeamRID FROM #sTmpAgentFollow AS staf
				GROUP BY staf.wUsrRiD
			)
	    	UPDATE sti SET 
	    		sti.wOrgCommAmt = (ISNULL(ema.wOrgCommAmt,0) * stmcrt.wReturnMCommRate / 100) * (CASE WHEN ema.wYear + ema.wMonth < '201901' AND @pYearMth > '201812' THEN ISNULL(stmca.wRate,1) ELSE 1 END), 
				sti.wAmount = ISNULL(ei.wAmount, esi.wAmount), 
	    		sti.wAmountHKD = ISNULL(ei.wAmount, esi.wAmount) * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(ei.wFxRate,esi.wFxRate) END)
	    	FROM #sTmpIOUTran sti 
			LEFT JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = sti.wUsrRid
	    	LEFT JOIN dbo.eMDIOUCommAmt ema ON ema.wRefNo = sti.wRefNo AND ema.wMType = sti.wMType AND ema.wIsCurMthIOU = 'Y'
	    	LEFT JOIN dbo.eIOUTran ei ON RIGHT(ei.wTranType, 1) = 'O' AND ei.wRefNo = sti.wRefNo
	    	LEFT JOIN dbo.eSpecialIOUTran esi ON RIGHT(esi.wTranType, 1) = 'O' AND esi.wRefNo = sti.wRefNo
	    	LEFT JOIN #sCurrRate scr ON sti.wCurrCode = scr.wToCurrCode
			LEFT JOIN cteUsrTeam cut ON cut.wUsrRiD = sti.wUsrRid
			LEFT JOIN dbo.mTeam AS mt ON mt.RowId = cut.wTeamRID
			LEFT JOIN #sTmpMCommAdj AS stmca ON stmca.wTeamName = mt.wName
	    	WHERE sti.wIsCurMthIOU <> 'Y' AND sti.wIsMiss <> 'Y'
			
			--本月借單, 並還款 join借單 以得出價值
	    	UPDATE sti SET
	    		sti.wOrgCommAmt = ISNULL(sti2.wOrgCommAmt,0), sti.wAmount = ISNULL(sti2.wAmount,0), sti.wAmountHKD = ISNULL(sti2.wAmountHKD,0), sti.wOpRollAmtHKD = ISNULL(sti2.wOpRollAmtHKD,0)
	    	FROM #sTmpIOUTran sti 
	    	INNER JOIN #sTmpIOUTran sti2 ON sti.wRefNo = sti2.wRefNo AND sti.wMType = sti2.wMType AND sti.wAgentCodeIn = sti2.wAgentCodeIn AND sti.wCurrCode = sti2.wCurrCode AND sti2.wIsCurMthIOU = 'Y'
	    	WHERE sti.wOrgCommAmt = 0 AND sti.wIsMiss <> 'Y' --AND sti.wAmount = 0

			;WITH cteIOURef AS (
				SELECT sti.wRefNo, MAX(sti.wLastSettleDate) AS wLastSettleDate, MAX(sti.wAmount) AS wAmount
				FROM #sTmpIOUTran sti
				WHERE sti.wTotSetAmt <> 0
				GROUP BY sti.wRefNo
			), cteIOUReturnSum AS (
				SELECT ci.wRefNo, SUM(ISNULL(ei.wAmount,esi.wAmount)) AS wTotSetAmt
				FROM cteIOURef ci
				LEFT JOIN dbo.eIOUTran ei ON ei.wRefNo = ci.wRefNo AND RIGHT(ei.wTranType, 1) = 'R' AND ei.wLastSettleDate <= ci.wLastSettleDate
	    		LEFT JOIN dbo.eSpecialIOUTran esi ON esi.wRefNo = ci.wRefNo AND RIGHT(esi.wTranType, 1) = 'R' AND esi.wLastSettleDate <= ci.wLastSettleDate
				GROUP BY ci.wRefNo
			),cteOrgIOU AS (
				SELECT ci.wRefNo, ISNULL(ci.wAmount,0) - ISNULL(ei.wTotSetAmt, 0) AS wOutStandingAmt
				FROM cteIOURef ci
				LEFT JOIN cteIOUReturnSum ei ON ei.wRefNo = ci.wRefNo
			)
			--cteOrgIOU AS (
			--	SELECT ci.wRefNo, ISNULL(ei.wAmount,esi.wAmount) - ISNULL(ei.wTotSetAmt, esi.wTotSetAmt) AS wOutStandingAmt
			--	FROM cteIOURef ci
			--	LEFT JOIN dbo.eIOUTran ei ON ei.wRefNo = ci.wRefNo AND RIGHT(ei.wTranType, 1) = 'O' AND ei.wLastSettleDate = ci.wLastSettleDate
	  --  		LEFT JOIN dbo.eSpecialIOUTran esi ON esi.wRefNo = ci.wRefNo AND RIGHT(esi.wTranType, 1) = 'O' AND esi.wLastSettleDate = ci.wLastSettleDate
			--)
			UPDATE sti SET
				sti.wIsCurMthSettle = 'Y'
			FROM #sTmpIOUTran sti
			INNER JOIN cteOrgIOU coi ON coi.wRefNo = sti.wRefNo AND coi.wOutStandingAmt = 0
			WHERE sti.wTotSetAmt <> 0 --OR sti.wTranType = 'CWO'

			UPDATE sti SET
				sti.wIsCurMthSettle = 'Y'
			FROM #sTmpIOUTran sti
			WHERE sti.wTranType = 'CWO'

			;WITH cteReturn AS (
				SELECT sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType
				FROM #sTmpIOUTran sti
				WHERE sti.wIsCurMthSettle = 'Y' OR sti.wTranType = 'CWO'
				GROUP BY sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType
			),
			cteReturnIOUComm AS (
				SELECT cr.wUsrRid, SUM(ISNULL(cr.wOrgCommAmt,0)) AS wReturnIOUCommAmt,
					SUM(ISNULL((CASE WHEN cr.wType = 'Y' then cr.wOrgCommAmt ELSE 0 END),0)) AS wOp_ReturnIOUCommAmt
				FROM cteReturn cr
				GROUP BY cr.wUsrRid
			)
			UPDATE stmt SET 
	    		stmt.wReturnIOUCommAmt = cri.wReturnIOUCommAmt,
				stmt.wOp_ReturnIOUCommAmt = cri.wOp_ReturnIOUCommAmt
	    	FROM #sTmpMDCommTran stmt 
	    	INNER JOIN cteReturnIOUComm cri ON cri.wUsrRid = stmt.wUsrRID

			--SELECT '1343', sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType, sti.wIsCurMthSettle, sti2.wIsCurMthIOU
			--FROM #sTmpIOUTran sti
			--LEFT JOIN #sTmpIOUTran sti2 ON sti.wRefNo = sti2.wRefNo AND sti2.wIsCurMthIOU = 'Y'
			--WHERE sti.wIsCurMthIOU <> 'Y' OR sti.wTranType = 'CWO'
			--GROUP BY sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType,sti.wIsCurMthSettle, sti2.wIsCurMthIOU

			--SELECT '#1801', * FROM #sTmpMDCommTran stmt 
	    
		/* --OP#21057
	    	;WITH cteReturnIOUComm AS (
	    		SELECT sti.wUsrRid, SUM((sti.wTotSetAmtHKD / sti.wAmountHKD) * sti.wOrgCommAmt) AS wReturnIOUCommAmt
	    		FROM #sTmpIOUTran sti
	    		WHERE sti.wTotSetAmtHKD > 0 AND sti.wOrgCommAmt > 0
	    		GROUP BY sti.wUsrRid
	    	)
	    	UPDATE stmt SET 
	    		stmt.wReturnIOUCommAmt = cri.wReturnIOUCommAmt
	    	FROM #sTmpMDCommTran stmt 
	    	INNER JOIN cteReturnIOUComm cri ON cri.wUsrRid = stmt.wUsrRID
	    */
	    	--******開發率 (David)*******************************************************


			-- 最後轉碼日期
			;WITH cteData AS
	    	(
	    		SELECT stafl.wAgentCodeIn,
	    			   MAX(ert.wDate) AS wDate
	    		FROM #sTmpAgentFollow       AS stafl
	    		INNER JOIN #sTmpAllRollTranDtl AS ert WITH (NOLOCK)
	    			ON stafl.wAgentCodeIn = ert.wAgentCodeIn		
	    		--INNER JOIN dbo.mAgent       AS ma WITH (NOLOCK)
	    		--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
	    		--	   AND
	    		--	   (
	    		--		   (
	    		--			   ma.wAgentType = 'GAMBLERS'
	    		--			   AND stafl.wIsFollow = 'Y'
	    		--		   )
	    		--		   OR ma.wAgentType <> 'GAMBLERS'
	    		--	   )
	    		WHERE /*ert.wYear + ert.wMonth*/ ert.wYearMth <= @pYearMth
	    		GROUP BY stafl.wAgentCodeIn
	    	)
	    	SELECT * INTO #sLastRollDate FROM cteData;
				
			;WITH cteData AS
			(
				SELECT stafl.wUsrRiD          AS wUsrRiD,
					   stafl.wLvlAgentCodeIn,
					   --stafl.wAgentCodeIn,
					   stafl.wKPIDevelopmentRateType,
					   ert.wCompNo,
					   ert.wDate,
					   --ert.wYear + ert.wMonth AS wYearMth,
					   ert.wYearMth AS wYearMth,
					   'N' AS wIsForeign
				FROM #sTmpAgentFollow AS stafl
				INNER JOIN #sLastRollDate AS slrd ON slrd.wAgentCodeIn = stafl.wAgentCodeIn
				INNER JOIN #sTmpAllRollTranDtl       AS ert WITH (NOLOCK)
					ON slrd.wAgentCodeIn = ert.wAgentCodeIn AND ert.wDate = slrd.wDate
				--INNER JOIN dbo.mAgent       AS ma
				--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--	   AND
				--	   (
				--		   (
				--			   ma.wAgentType = 'GAMBLERS'
				--			   AND stafl.wIsFollow = 'Y'
				--		   )
				--		   OR ma.wAgentType <> 'GAMBLERS'
				--	   )
				--INNER JOIN dbo.mSettlePeriod AS msp
				--	ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
				WHERE /*ert.wYear + ert.wMonth*/ert.wYearMth <= @pYearMth
				UNION
				SELECT stafl.wUsrRiD                    AS wUsrRiD,
					   stafl.wLvlAgentCodeIn,
					   --stafl.wAgentCodeIn,
					   stafl.wKPIDevelopmentRateType,
					   ettieb.CompNo                    AS wCompNo,
					   ettieb.PitDate                   AS wDate,
					   ettieb.PitYear + ettieb.PitMonth AS wYearMth,
					   'N' AS wIsForeign
				FROM #sTmpAgentFollow                          AS stafl
				INNER JOIN SUNERP.dbo.TelebetTran              AS ett WITH (NOLOCK)
					ON stafl.wAgentCodeIn = ett.AgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranDailySnapshot AS ettieb WITH (NOLOCK)
					ON ettieb.AdmissionID = ett.AdmissionID
				--INNER JOIN dbo.mAgent                          AS ma
				--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--	   AND
				--	   (
				--		   (
				--			   ma.wAgentType = 'GAMBLERS'
				--			   AND stafl.wIsFollow = 'Y'
				--		   )
				--		   OR ma.wAgentType <> 'GAMBLERS'
				--	   )
				WHERE ettieb.PitYear + ettieb.PitMonth <= @pYearMth
				UNION
				SELECT stafl.wUsrRiD AS wUsrRiD,
				   stafl.wLvlAgentCodeIn,
				   --stafl.wAgentCodeIn,
				   stafl.wKPIDevelopmentRateType,
				   ettieb.wCompNo,
				   ett.wDate,
				   ettieb.wYearMth,
				   'N' AS wIsForeign
				FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
				INNER JOIN dbo.eTelebetTran       AS ett WITH (NOLOCK)
					ON ettieb.wSessionID = ett.wSessionID
				INNER JOIN #sTmpAgentFollow       AS stafl
					ON stafl.wAgentCodeIn = ett.wAgentCodeIn
				--INNER JOIN dbo.mAgent             AS ma
				--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--	   AND
				--	   (
				--		   (
				--			   ma.wAgentType = 'GAMBLERS'
				--			   AND stafl.wIsFollow = 'Y'
				--		   )
				--		   OR ma.wAgentType <> 'GAMBLERS'
				--	   )
				WHERE ettieb.wYearMth <= @pYearMth
					  AND ettieb.wType = 'DAY_END_SETTLE'
				UNION
				SELECT stafl.wUsrRiD AS wUsrRiD,
				   stafl.wLvlAgentCodeIn,
				   --stafl.wAgentCodeIn,
				   stafl.wKPIDevelopmentRateType,
				   eftd.wCompNo,
				   eftd.wDate,
				   msp.wYear + msp.wMonth AS wYearMth,
				   'Y' AS wIsForeign
				FROM dbo.eForeignTranDtl     AS eftd WITH (NOLOCK)
				INNER JOIN #sTmpAgentFollow  AS stafl
					ON stafl.wAgentCodeIn = eftd.wAgentCodeIn
				--INNER JOIN dbo.mAgent        AS ma
				--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--	   AND
				--	   (
				--		   (
				--			   ma.wAgentType = 'GAMBLERS'
				--			   AND stafl.wIsFollow = 'Y'
				--		   )
				--		   OR ma.wAgentType <> 'GAMBLERS'
				--	   )
				INNER JOIN dbo.mSettlePeriod AS msp
					ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
				WHERE msp.wYear + msp.wMonth <= @pYearMth
					  AND eftd.wStatusForeign NOT IN ( '4', '9' )
				UNION
				SELECT stafl.wUsrRiD                                                                                                                   AS wUsrRiD,
					   stafl.wLvlAgentCodeIn,
					   --stafl.wAgentCodeIn,
					   stafl.wKPIDevelopmentRateType,
					   eotds.wCompNo,
					   eotds.wDate,
					   msp.wYear + msp.wMonth                                                                                                          AS wYearMth,
					   'N'                                                                                                                             AS wIsForeign
				FROM opt.eOPTranDtlSection     AS eotds WITH (NOLOCK)
				INNER JOIN dbo.mSettlePeriod   AS msp
					ON msp.wPeriodCodeIn = eotds.wPeriodCodeIn
				INNER JOIN #sTmpAgentFollow AS stafl
					ON stafl.wAgentCodeIn = eotds.wIntroducer
				WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
			),
			cteLastRolling AS
			(
				SELECT ROW_NUMBER() OVER (PARTITION BY cteData.wLvlAgentCodeIn ORDER BY cteData.wDate DESC) AS RN,
					   cteData.wUsrRiD,
                       cteData.wLvlAgentCodeIn,
                       --cteData.wAgentCodeIn,
                       cteData.wKPIDevelopmentRateType,
                       cteData.wCompNo,
                       cteData.wDate,
                       cteData.wYearMth,
					   cteData.wIsForeign
				FROM cteData
			)
			INSERT INTO #sLastRolling
			(
			    RN,
			    wUsrRiD,
			    wLvlAgentCodeIn,
			    wKPIDevelopmentRateType,
			    wCompNo,
			    wDate,
			    wYearMth,
			    wIsForeign
			)
			SELECT cteLastRolling.RN,
                   cteLastRolling.wUsrRiD,
                   cteLastRolling.wLvlAgentCodeIn,
                   cteLastRolling.wKPIDevelopmentRateType,
                   cteLastRolling.wCompNo,
                   cteLastRolling.wDate,
                   cteLastRolling.wYearMth,
                   cteLastRolling.wIsForeign
			--INTO #sLastRolling
			FROM cteLastRolling
			WHERE cteLastRolling.RN = 1;


			;WITH cteRolling AS (
				--SELECT ert.wAgentCodeIn, ert.wDate AS wInDateTime FROM dbo.eRollTranDtl AS ert WITH (NOLOCK)
				--UNION ALL
				--SELECT eftd.wAgentCodeIn, eftd.wDate AS wInDateTime FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK) 
				--WHERE eftd.wStatusForeign NOT IN ('4', '9')
				--UNION ALL
				--SELECT ett.wAgentCodeIn, ettieb.wCurDateTime AS wInDateTime FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
				--INNER JOIN dbo.eTelebetTran AS ett WITH (NOLOCK) ON ettieb.wSessionID = ett.wSessionID
				--WHERE ettieb.wType = 'DAY_END_SETTLE'
				--UNION
				--SELECT tt.AgentCodeIn AS wAgentCodeIn, ttds.PitDate AS wInDateTime FROM SUNERP.dbo.TelebetTranDailySnapshot AS ttds WITH (NOLOCK)
				--INNER JOIN SUNERP.dbo.TelebetTran AS tt WITH (NOLOCK) ON tt.AdmissionID = ttds.AdmissionID

				SELECT slr.wLvlAgentCodeIn AS wAgentCodeIn, slr.wDate AS wInDateTime FROM #sLastRolling AS slr
			), 
			cteIsLost AS
			(
				SELECT stafl.wUsrRiD AS wUsrRiD,
					   stafl.wLvlAgentCodeIn AS wAgentCodeIn,
					   IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, ma.wCreateDate))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
					   --MAX(ISNULL(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign, 0)) AS wCreditAmt,
					   CAST(ROUND(DATEDIFF(MINUTE, MAX(ISNULL(ert.wInDateTime, ma.wCreateDate)), @sCurDateTime) / (60.0 * 24.0), 4) AS NUMERIC(18, 4)) AS wDaysNoRoll
				FROM #sTmpAgentFollow AS stafl
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--INNER JOIN dbo.mAgent AS ma
    --            ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
    --               AND
    --               (
    --                   (
    --                       ma.wAgentType = 'GAMBLERS'
    --                       AND stafl.wIsFollow = 'Y'
    --                   )
    --                   OR ma.wAgentType <> 'GAMBLERS'
    --               )
				LEFT JOIN cteRolling AS ert
					ON stafl.wAgentCodeIn = ert.wAgentCodeIn
				--LEFT JOIN dbo.mAgentCredit AS mac
				--	ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
				--	   AND
				--	   (
				--		   (
				--			   mac.wType = 'LIVE'
				--			   AND @sIsCurrent = 'Y'
				--		   )
				--		   OR
				--		   (
				--			   mac.wType = 'DATE'
				--			   AND mac.wDate = CAST(@sCurDateTime AS DATE)
				--			   AND @sIsCurrent = 'N'
				--		   )
				--	   )
				WHERE stafl.wIsBossSpecial = 'N'
				GROUP BY stafl.wUsrRiD,
						 stafl.wLvlAgentCodeIn
			)
			SELECT *
			INTO #sRollingIn90Days
			FROM cteIsLost;

			--SELECT * FROM #sRollingIn90Days AS srid;

			-- 流失戶口
			SELECT DISTINCT
                   sla.wAgentCodeIn
			INTO #sLostAgent
			FROM #sRollingIn90Days AS sla
			WHERE /*sla.wCreditAmt = 0
				  AND*/ ISNULL(sla.wRollIn90Days, 'N') = 'N';
			
			-- (本月KPI週期 + 前2個月)總轉碼數(A+B+Y+F) 
			;WITH cteAllThreeMthRolling AS
			(
				SELECT staf.wLvlAgentCodeIn,
					   ISNULL(SUM(mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD), 0) AS wRollingHKD
				FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
				INNER JOIN #sRecentThreeYearMth AS srtym
					ON srtym.wYearMth = mabrm.wYearMth
				--INNER JOIN #sAgentList AS sal
				--	ON sal.wAgentCodeIn = mabrm.wAgentCodeIn
				INNER JOIN #sTmpAgentFollow AS staf
					ON staf.wAgentCodeIn = mabrm.wAgentCodeIn
				LEFT JOIN #sLostAgent AS sla
					ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
				WHERE ISNULL(sla.wAgentCodeIn, '') = ''
				GROUP BY staf.wLvlAgentCodeIn
				UNION ALL
				SELECT staf.wLvlAgentCodeIn AS wAgentCodeIn,
					   ISNULL(SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))), 0) AS wRollingHKD
				FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
				INNER JOIN #sRecentThreeYearMth AS srtym
					ON eotds.wPeriodCodeIn LIKE '%' + srtym.wYearMth + '%'
				--INNER JOIN #sAgentList AS sal
				--	ON sal.wAgentCodeIn = eotds.wIntroducer
				INNER JOIN #sTmpAgentFollow AS staf
					ON staf.wAgentCodeIn = eotds.wIntroducer
				LEFT JOIN #sLostAgent AS sla
					ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
				LEFT JOIN #tmpCurrRateOpRoll AS curr
					ON eotds.wCustCurrCode = curr.wCurrCode
					   AND curr.wYearMth = srtym.wYearMth
				INNER JOIN dbo.mCompany AS mc
					ON mc.wCompNo = eotds.wCompNo
				WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
					  AND ISNULL(sla.wAgentCodeIn, '') = ''
				GROUP BY staf.wLvlAgentCodeIn
			)
			SELECT rt.wLvlAgentCodeIn,
                   SUM(rt.wRollingHKD) AS wRollingHKD
			INTO #sAllThreeMthRolling
			FROM cteAllThreeMthRolling AS rt
			GROUP BY rt.wLvlAgentCodeIn;

			-- (本月KPI週期 + 前2個月) 月尾最後一天IOU+公U+營運+海外 額度
			-- OP#22447, MD KPI批額轉碼倍數批額計算公式修改, 2018-10-08
			BEGIN;
				SELECT ect.RowID,
					ect.wCompNo,
					ect.wCageCodeIn,
					ect.wCurDateTime,
					ect.wAgentCodeIn,
					ect.wType,
					ect.wCreditDay,
					ect.wCreditAmt,
					ect.wCapitalAmt,
					ect.wMthInterestAmt,
					ect.wPercent,
					ect.wGuarantorCodeIn,
					ect.wCreateDate,
					ect.wRemark,
					ect.wUpdBy,
					ect.wUpdDt,
					ect.wCreditCapitalAmt,
					ect.wStatus,
					ect.wURemark,
					ect.wMasterCasinoCreditAmt,
					ect.wCashLoanAmt,
					ect.wCreditAmtYellow,
					ect.wCreditAmtForeign,
					ect.wCreditYellow_Type,
					ect.wCreditForeign_Type,
					ect.wCreditAmtDiff,
					ect.wCapitalAmtDiff,
					ect.wMthInterestAmtDiff,
					ect.wCreditCapitalAmtDiff,
					ect.wMasterCasinoCreditAmtDiff,
					ect.wCashLoanAmtDiff,
					ect.wCreditAmtYellowDiff,
					ect.wCreditAmtForeignDiff,
					ect.wURemarkDiff,
					ect.wCreditYellow_TypeDiff,
					ect.wCreditForeign_TypeDiff,
					ect.wIOUContractNo,
					ect.wAuthBy,
					ect.wLocationGrp,
					ect.wCurrCode,
					ect.wExpiryDateTime,
					ect.wForeignCapitalAmt,
					ect.wForeignCapitalAmtDiff,
					ect.wFxRate,
					ect.wShareDate,
					ect.wCreditExpiryDate,
					ect.wExtGrpCreditAmt,
					ect.wExtGrpCreditAmtDiff,
					ect.wCentralCreditUpdBy,
					ect.wCentralCreditUpdDt,
					ect.wCreditPresetAmt
				INTO #tmpCreditTran 
				FROM #sTmpAgentList stal
				INNER JOIN dbo.eCreditTran ect
				        ON stal.wAgentCodeIn = ect.wAgentCodeIn

				--SELECT ectp.wAgentCodeIn, ectp.wCurrCode,ectp.wCreditCapitalAmt,ectp.wCreditTranRefRID,ectp.wCreditPresetEndRID
				--INTO #tmpCreditTranPreset
				--FROM #sTmpAgentList cal 
				--INNER JOIN dbo.eCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
				--WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'

				;WITH cteAgentLst as (
					SELECT safl.wAgentCodeIn
					FROM #sTmpAgentList AS safl
					INNER JOIN #tmpCreditTran ect
						ON safl.wAgentCodeIn = ect.wAgentCodeIn
						AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
						GROUP BY safl.wAgentCodeIn
				),cteCreditTranSort AS (
					SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
						ect.RowID
					FROM cteAgentLst cal
					INNER JOIN #tmpCreditTran ect ON cal.wAgentCodeIn = ect.wAgentCodeIn
				)/*, cteCreditPresetSort AS (
		   					SELECT ectp.wAgentCodeIn, wCurrCode,wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
		   					FROM cteAgentLst cal 
		   					INNER JOIN #tmpCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
		   					LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
		   					LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
		   					WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
		   				)*/
				SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
															   ect.wCurrCode,
															   msp.wYear + msp.wMonth
												  ORDER BY ect.wCurDateTime
												 ) AS RN,
							   ect.wAgentCodeIn,
							   ect.wCurrCode,
							   CAST(ect.wCurDateTime AS DATE) AS wCurDateTime,
							   (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
							   - ISNULL(ect.wCreditPresetAmt, 0)/*ISNULL(ectp.wCreditCapitalAmt, 0)*/) AS wTtlCreditAmt,
							   msp.wYear,
							   msp.wMonth,
							   msp.wStartDate,
							   msp.wEndDate,
							   msp.wStartDateTime,
							   msp.wEndDateTime,
							   DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
						INTO #sCreditTran
						FROM cteAgentLst AS cts
						INNER JOIN #tmpCreditTran AS ect
						ON cts.wAgentCodeIn = ect.wAgentCodeIn
						INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
						INNER JOIN #sRecentThreeYearMth AS msp
						ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
						--LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
						--	   AND ectp.wCurrCode = ect.wCurrCode
						--	   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
						WHERE ect.wCurDateTime < @sEndDateOfThreeMth
						--AND ect.wAgentCodeIn = '8600022264'

				--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'
				--RETURN

				;WITH cteAgentLst as (
					SELECT safl.wAgentCodeIn, ect.wCurrCode, max(ect.wCurDateTime) AS wMaxCurDateTime, MAX(msp.RN) as wMthRN --最小月份
					FROM #sTmpAgentList AS safl
					INNER JOIN #tmpCreditTran ect
						ON safl.wAgentCodeIn = ect.wAgentCodeIn
						AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
					INNER JOIN #sRecentThreeYearMth AS msp
						ON ect.wCurDateTime < msp.wEndDateTime
					GROUP BY safl.wAgentCodeIn, ect.wCurrCode
				),cteCreditTranSort AS (
					SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
						ect.RowID
					FROM #tmpCreditTran ect
					INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ect.wAgentCodeIn
				)/*, cteCreditPresetSort AS (
		   					SELECT ectp.wAgentCodeIn, ectp.wCurrCode,ectp.wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
		   					FROM #tmpCreditTranPreset ectp
		   					INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ectp.wAgentCodeIn
		   					LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
		   					LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
		   					WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
		   				)*/
				INSERT INTO #sCreditTran
				(
					RN,
					wAgentCodeIn,
					wCurrCode,
					wCurDateTime,
					wTtlCreditAmt,
					wYear,
					wMonth,
					wStartDate,
					wEndDate,
					wStartDateTime,
					wEndDateTime,
					wNumOfDays
				)
				SELECT DISTINCT	0,
							   ect.wAgentCodeIn,
							   ect.wCurrCode,
							   msp.wStartDate AS  wCurDateTime,
							   (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
							   - ISNULL(ect.wCreditPresetAmt, 0)/*ISNULL(ectp.wCreditCapitalAmt, 0)*/) AS wTtlCreditAmt,
							   msp.wYear,
							   msp.wMonth,
							   msp.wStartDate,
							   msp.wEndDate,
							   msp.wStartDateTime,
							   msp.wEndDateTime,
							   DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
						FROM #tmpCreditTran AS ect
						INNER JOIN cteAgentLst AS cts
						ON cts.wAgentCodeIn = ect.wAgentCodeIn AND cts.wMaxCurDateTime = ect.wCurDateTime AND cts.wCurrCode = ect.wCurrCode
						--INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
						INNER JOIN #sRecentThreeYearMth AS msp
						ON wMthRN = msp.RN
						--LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
						--	   AND ectp.wCurrCode = ect.wCurrCode
						--	   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
			--            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
						----AND 
						--ect.wAgentCodeIn = '8600022264'

					--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'			

					;WITH cteAgentMth AS (
						SELECT sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
						FROM #sRecentThreeYearMth msp 
						LEFT JOIN #sCreditTran sct ON sct.wCurDateTime <= msp.wEndDateTime
						GROUP BY sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
					), cteAgentMthSum AS (
						SELECT cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode, SUM(CASE WHEN ISNULL(sct.wAgentCodeIn,'') <> '' THEN 1 ELSE 0 END) AS wSum
						FROM cteAgentMth cam 
						LEFT JOIN #sCreditTran sct ON cam.wAgentCodeIn = sct.wAgentCodeIn AND cam.wYear = sct.wYear AND cam.wMonth = sct.wMonth AND sct.wCurrCode = cam.wCurrCode
						GROUP BY cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode
					), cteAgentMthMiss AS (
						SELECT cams.wAgentCodeIn, cams.wYear, cams.wMonth,cams.wCurrCode
						FROM cteAgentMthSum cams 
						WHERE cams.wSum = 0
					), cteAgentMthRN AS (
						SELECT camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth, MAX(sct.wYear) AS wRefYear, MAX(sct.wMonth) AS wRefMonth, MAX(sct.RN) AS wRefRN
						FROM cteAgentMthMiss camm
						LEFT JOIN #sCreditTran sct ON sct.wAgentCodeIn = camm.wAgentCodeIn AND sct.wYear + sct.wMonth < camm.wYear + camm.wMonth AND sct.wCurrCode = camm.wCurrCode
						GROUP BY camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth/*, sct.wYear, sct.wMonth*/
					)--SELECT * FROM cteAgentMthRN
					INSERT INTO #sCreditTran(
						RN,
						wAgentCodeIn,
						wCurrCode,
						wCurDateTime,
						wTtlCreditAmt,
						wYear,
						wMonth,
						wStartDate,
						wEndDate,
						wStartDateTime,
						wEndDateTime,
						wNumOfDays
					)
					SELECT DISTINCT 
							   1,
							   camr.wAgentCodeIn,
							   camr.wCurrCode,
							   msp.wStartDate AS wCurDateTime,
							   sct.wTtlCreditAmt,
							   msp.wYear,
							   msp.wMonth,
							   msp.wStartDate,
							   msp.wEndDate,
							   msp.wStartDateTime,
							   msp.wEndDateTime,
							   DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
						FROM cteAgentMthRN camr
						INNER JOIN #sRecentThreeYearMth AS msp ON msp.wYear = camr.wYear AND msp.wMonth = camr.wMonth
						INNER JOIN #sCreditTran sct ON sct.wAgentCodeIn = camr.wAgentCodeIn AND sct.wCurrCode = camr.wCurrCode 
							AND sct.wYear = camr.wRefYear AND sct.wMonth = camr.wRefMonth AND sct.RN = camr.wRefRN
						LEFT JOIN #sCurrLst AS curr
							  ON curr.wCurrCode = sct.wCurrCode
			--            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
						----AND 
						--camr.wAgentCodeIn = '8600022264'

						--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'

				-- 如果YearMth 第一日冇 CreditTran, 補番一條上個月last果條Credit既Amt
				;WITH cteTmpAgentMthMissStart AS
				(
					SELECT sct.wAgentCodeIn,
						   sct.wCurrCode,
						   sct.wYear,
						   sct.wMonth
					FROM #sCreditTran AS sct
					GROUP BY sct.wAgentCodeIn,
							 sct.wCurrCode,
							 sct.wYear,
							 sct.wMonth
					HAVING COUNT(IIF(sct.RN = 0, 1, NULL)) = 0
				),
					  cteLastMthCredit AS
				(
						SELECT ROW_NUMBER() OVER (PARTITION BY sct.wAgentCodeIn,
															   sct.wCurrCode,
															   sct.wYear,
															   sct.wMonth
												  ORDER BY sct.RN DESC
												 ) AS RN,
							   sct.wAgentCodeIn,
							   sct.wCurrCode,
							   sct.wCurDateTime,
							   sct.wTtlCreditAmt,
							   sct.wYear,
							   sct.wMonth,
							   sct.wStartDate,
							   sct.wEndDate,
							   sct.wStartDateTime,
							   sct.wEndDateTime,
							   sct.wNumOfDays
						FROM #sCreditTran AS sct
				)
				INSERT INTO #sCreditTran(
						RN,
						wAgentCodeIn,
						wCurrCode,
						wCurDateTime,
						wTtlCreditAmt,
						wYear,
						wMonth,
						wStartDate,
						wEndDate,
						wStartDateTime,
						wEndDateTime,
						wNumOfDays
					)
				SELECT 0,
					   sct.wAgentCodeIn,
					   sct.wCurrCode,
					   sct.wStartDate AS wCurDateTime,
					   lmc.wTtlCreditAmt,
					   sct.wYear,
					   sct.wMonth,
					   sct.wStartDate,
					   sct.wEndDate,
					   sct.wStartDateTime,
					   sct.wEndDateTime,
					   sct.wNumOfDays
				FROM cteTmpAgentMthMissStart AS amms
				INNER JOIN #sCreditTran      AS sct
					ON sct.wAgentCodeIn = amms.wAgentCodeIn
					   AND sct.wCurrCode = amms.wCurrCode
					   AND sct.wYear = amms.wYear
					   AND sct.wMonth = amms.wMonth
				INNER JOIN cteLastMthCredit  AS lmc
					ON lmc.wAgentCodeIn = amms.wAgentCodeIn
					   AND lmc.wCurrCode = amms.wCurrCode
					   AND dbo.fnAddYearMth(lmc.wYear + lmc.wMonth, 1) = amms.wYear + amms.wMonth
					   AND lmc.RN = 1
				WHERE sct.RN = 1
					  AND sct.wCurDateTime <> sct.wStartDate

						--SELECT * FROM #sCreditTran

				;WITH cteToDoLst AS
				(
				    /**********START Get 當月 beginning Credit Amt**********/
				    SELECT i.RN,
				           i.wAgentCodeIn,
				           i.wCurrCode,
				           i.wTtlCreditAmt,
				           i.wCurDateTime AS wCurDate,
				           i.wYear,
				           i.wMonth,
				           i.wStartDate,
				           i.wEndDate,
				           i.wStartDateTime,
				           i.wEndDateTime,
				           i.wNumOfDays
				    FROM #sCreditTran i
				--	WHERE i.RN = 1
				--UNION ALL
  --			      SELECT tr.RN,
  --			             tr.wAgentCodeIn,
  --			             tr.wCurrCode,
  --			             tr.wTtlCreditAmt,
  --			             IIF(tr.wCurDate BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE), tr.wCurDate, tr.wStartDate) AS wCurDate,
  --			             tr.wYear,
  --			             tr.wMonth,
  --			             tr.wStartDate,
  --			             tr.wEndDate,
  --			             tr.wStartDateTime,
  --			             tr.wEndDateTime,
  --			             tr.wNumOfDays
  --			      FROM #sTmpCreditTranResult AS tr
  --			  --WHERE tr.wCurDate
  --			  --BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
				)
				SELECT *
				INTO #sToDoLst
				FROM cteToDoLst ctdl
				ORDER BY ctdl.wAgentCodeIn, ctdl.wCurrCode, ctdl.wYear,ctdl.wMonth, ctdl.RN;

						;WITH cteProcess AS
						(
							SELECT p.RN,
								   p.wAgentCodeIn,
								   p.wCurrCode,
								   p.wTtlCreditAmt,
								   p.wCurDate,
								   p.wYear,
								   p.wMonth,
								   p.wStartDate,
								   p.wEndDate,
								   p.wStartDateTime,
								   p.wEndDateTime,
								   CAST(p.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
								   CAST(p.wEndDateTime AS DATE) AS wNextTxDate,
								   CAST(DATEDIFF(DAY, p.wCurDate, CAST(p.wEndDateTime AS DATE)) AS NUMERIC(12, 4)) AS wDays
							FROM #sToDoLst AS p
							INNER JOIN
							(
								SELECT MAX(tdl.RN) AS RN,
									   tdl.wAgentCodeIn,
									   tdl.wCurrCode,
									   tdl.wYear + tdl.wMonth AS wYearMth
								FROM #sToDoLst AS tdl
								GROUP BY tdl.wYear + tdl.wMonth,
										 tdl.wAgentCodeIn,
										 tdl.wCurrCode
							) AS d
								ON d.wAgentCodeIn = p.wAgentCodeIn
								   AND d.wCurrCode = p.wCurrCode
								   AND d.RN = p.RN
								   AND p.wYear + p.wMonth = d.wYearMth
							UNION ALL
							SELECT t.RN,
								   t.wAgentCodeIn,
								   t.wCurrCode,
								   t.wTtlCreditAmt,
								   t.wCurDate,
								   t.wYear,
								   t.wMonth,
								   t.wStartDate,
								   t.wEndDate,
								   t.wStartDateTime,
								   t.wEndDateTime,
								   CAST(t.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
								   p.wCurDate AS wNextTxDate,
								   CAST(DATEDIFF(DAY, t.wCurDate, p.wCurDate) AS NUMERIC(12, 4)) AS wDays
							FROM #sToDoLst AS t
							INNER JOIN cteProcess AS p
								ON p.wAgentCodeIn = t.wAgentCodeIn
								   AND p.wCurrCode = t.wCurrCode
								   AND p.wYear = t.wYear
								   AND p.wMonth = t.wMonth
							WHERE t.RN + 1 = p.RN
						),
							 cteTmpResult AS
						(
							SELECT p.wAgentCodeIn,
								   p.wCurrCode,
								   p.wYear + p.wMonth AS wYearMth,
								   p.wTtlCreditAmt,
								   p.wCurDate,
								   p.wNumOfDays,
								   p.wDays,
								   CAST((p.wDays / p.wNumOfDays) AS NUMERIC(12, 4)) AS wRatio
							FROM cteProcess AS p
						)
						SELECT r.wAgentCodeIn AS wLvlAgentCodeIn,
							   SUM(r.wTtlCreditAmt * r.wRatio * ISNULL(stcr.wFxRate, 1)) AS wTtlCredit
						INTO #sAllThreeMthCreditTran
						FROM cteTmpResult AS r
						LEFT JOIN #sTmpCurrRateMth AS stcr
							ON stcr.wCurrCode = r.wCurrCode
						GROUP BY r.wAgentCodeIn;

					--SELECT sctr.wLvlAgentCodeIn,
					--       sctr.wTtlCredit
					--FROM #sAllThreeMthCreditTran AS sctr;
			END;

			-- 批額轉碼倍數
			SELECT DISTINCT
				   staf.wUsrRiD,
				   staf.wLvlAgentCodeIn,
				   ISNULL(satmr.wRollingHKD, 0) AS wRollingHKD,
				   ISNULL(satmct.wTtlCredit, 0) AS wTtlCredit,
				   IIF(ISNULL(satmct.wTtlCredit, 0) = 0, @sCreditRollingRatioStd, ISNULL(satmr.wRollingHKD, 0) / ISNULL(satmct.wTtlCredit, 0)) AS wCreditRollingRatio
			INTO #sCreditRollingRatio
			FROM #sTmpAgentFollow AS staf
			LEFT JOIN #sAllThreeMthCreditTran AS satmct
				ON satmct.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
			LEFT JOIN #sAllThreeMthRolling AS satmr
				ON satmr.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
			WHERE staf.wIsFollow = 'Y' AND staf.wIncludeCreditRatioTarget = 'Y';

			--SELECT * FROM #sLastRolling;			

	    	;WITH cteActiveAgent AS
	        (
				SELECT slr.wUsrRiD,
                       slr.wLvlAgentCodeIn,
                       slr.wKPIDevelopmentRateType
				FROM #sLastRolling AS slr 
				WHERE slr.wYearMth = @pYearMth
	        ),
	    	--cteIsLost AS
	     --   (
	    	--	SELECT stafl.wUsrRiD AS wUsrRiD,
	    	--		   stafl.wLvlAgentCodeIn AS wAgentCodeIn,
	    	--		   IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, '1900-01-01'))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
	    	--		   MAX(ISNULL(mac.wCreditAmt, 0)) AS wCreditAmt
	    	--	FROM #sTmpAgentFollow AS stafl
	    	--	LEFT JOIN dbo.eRollTran AS ert
	    	--		ON stafl.wAgentCodeIn = ert.wAgentCodeIn
	    	--	LEFT JOIN dbo.mAgentCredit AS mac
	    	--		ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
	    	--		   AND ((mac.wType = 'LIVE' AND @sIsCurrent = 'Y') OR (mac.wType = 'DATE' AND mac.wDate = CAST(@sCurDateTime AS DATE) AND @sIsCurrent = 'N'))
	    	--	GROUP BY stafl.wUsrRiD,
	    	--			 stafl.wLvlAgentCodeIn
	     --   ),
	    	cteActiveCount AS (
	    		SELECT aa.wUsrRiD, COUNT(DISTINCT aa.wLvlAgentCodeIn) AS wCnt FROM cteActiveAgent AS aa GROUP BY aa.wUsrRiD
	    	),
	    	cteLostCount AS (
	    		SELECT il.wUsrRiD, COUNT(IIF(/*il.wCreditAmt = 0 AND*/ ISNULL(il.wRollIn90Days, 'N') = 'N', 1, NULL)) AS wCnt FROM #sRollingIn90Days AS il GROUP BY il.wUsrRiD
	    	),
			cteDevelopmentRateType AS (
				SELECT aa.wUsrRiD, aa.wKPIDevelopmentRateType, aa.wIncludeCreditRatioTarget FROM #sTmpAgentFollow AS aa GROUP BY aa.wUsrRiD,aa.wKPIDevelopmentRateType, aa.wIncludeCreditRatioTarget
			),
			cteUsrCreditRollingRatio AS (
				SELECT il.wUsrRiD, COUNT(IIF(ISNULL(scrr.wCreditRollingRatio, 4) < @sCreditRollingRatioStd, 1, NULL)) AS wCnt 
				FROM cteActiveAgent AS il
				LEFT JOIN #sCreditRollingRatio AS scrr ON il.wLvlAgentCodeIn = scrr.wLvlAgentCodeIn
				GROUP BY il.wUsrRiD
			),
			ctePreLost1Count AS (
				SELECT il.wUsrRiD, COUNT(IIF(/*il.wCreditAmt = 0 AND*/ (il.wDaysNoRoll >= 30 AND il.wDaysNoRoll < 60), 1, NULL)) AS wCnt FROM #sRollingIn90Days AS il
				LEFT JOIN cteActiveAgent AS aa ON il.wAgentCodeIn = aa.wLvlAgentCodeIn
				WHERE aa.wLvlAgentCodeIn IS NULL
				GROUP BY il.wUsrRiD
			),
			ctePreLost2Count AS (
				SELECT il.wUsrRiD, COUNT(IIF(/*il.wCreditAmt = 0 AND*/ (il.wDaysNoRoll >= 60 AND il.wDaysNoRoll < 90), 1, NULL)) AS wCnt FROM #sRollingIn90Days AS il GROUP BY il.wUsrRiD
			)
			UPDATE rt
			SET rt.wActiveCount = ISNULL(aa.wCnt, 0),
				rt.wLoseCount = ISNULL(il.wCnt, 0),
				rt.wCreditRatioTargetCount = ISNULL(crr.wCnt, 0),
				rt.wActiveRate = --開發率
				(IIF(drt.wKPIDevelopmentRateType = 'DEVELOP',
					 (
					 --DEVELOP calculation (開工戶口數 / 總戶口數) - (流失戶口數 / 總戶口數) 
					 IIF(
						 IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						 - IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						 0,
						 (IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						  - IIF(rt.wAgentCount <> 0, (CAST(ISNULL(il.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)
						 ))
					 ),
					 --RETENTION calculation (開工戶口數 / 總戶口數)
					 IIF(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0) < 0,
						 0,
						 (IIF(rt.wAgentCount <> 0, (CAST(ISNULL(aa.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0)))) -
				--批額不達標戶口%
				(IIF(rt.wAgentCount <> 0, (CAST(ISNULL(crr.wCnt, 0) AS NUMERIC(12, 4)) / CAST(rt.wAgentCount AS NUMERIC(12, 4))), 0))
				) * 100,
				rt.wPreLost1Count = ISNULL(preLost1.wCnt, 0),
				rt.wPreLost2Count = ISNULL(preLost2.wCnt, 0 )
			FROM #sTmpMDCommRateTran AS rt
			LEFT JOIN cteActiveCount AS aa
				ON aa.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteLostCount AS il
				ON il.wUsrRiD = rt.wUsrRID
			LEFT JOIN cteDevelopmentRateType AS drt
				ON rt.wUsrRID = drt.wUsrRiD
			LEFT JOIN cteUsrCreditRollingRatio AS crr
				ON crr.wUsrRiD = rt.wUsrRID
			LEFT JOIN ctePreLost1Count AS preLost1
				ON preLost1.wUsrRiD = rt.wUsrRID
			LEFT JOIN ctePreLost2Count AS preLost2
				ON preLost2.wUsrRiD = rt.wUsrRID;

			-- handle negative wActiveRate
			UPDATE rt SET rt.wActiveRate = 0 FROM #sTmpMDCommRateTran AS rt WHERE rt.wActiveCount < 0;

			--SELECT '#2544', * FROM #sTmpMDCommRateTran AS stmcrt;
	    
	   -- 	;WITH cteGroupID AS (
	   -- 		SELECT 
	   -- 			   staf.wUsrRiD,
	   -- 			   staf.wGroupID
	   -- 		FROM #sTmpAgentFollow AS staf
				--GROUP BY staf.wUsrRiD,
	   -- 			   staf.wGroupID
	   -- 	),
	   -- 	cteActiveRateComm AS
	   -- 	(
	   -- 		SELECT stmrt.wUsrRID,
	   -- 			   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	   -- 		FROM #sTmpMDCommRateTran AS stmrt
	   -- 		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	   -- 		LEFT JOIN dbo.eTeamTarget AS ett
	   -- 			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	   -- 			   AND ett.wKPIType = 'RollComm_MD'
	   -- 			   AND ett.wStatus = 'A'
	   -- 			   AND ett.wType LIKE 'KPI_DEVELOP'
	   -- 			   AND sts.wGroupID = ett.wGroupID
	   -- 		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	   -- 		GROUP BY stmrt.wUsrRID
	   -- 	)
	   -- 	UPDATE stmrt
	   -- 	SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	   -- 	FROM #sTmpMDCommRateTran AS stmrt
	   -- 	LEFT JOIN cteActiveRateComm AS cmc
	   -- 		ON stmrt.wUsrRID = cmc.wUsrRID;
	    
	    	--SELECT * FROM #sTmpMDCommRateTran AS stmcrt;
	    
	    
	    	--******實出佣 (佣 * 開發率)  (David)*****************************************
	    	INSERT INTO #sTmpMDCommRateTranByTeam
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wActiveCommRate,
				wActiveCommAmt
	    	)
			SELECT mdc.wUsrRID, mdc.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate, ISNULL(MAX(ett.wAmount), 0) AS wActiveCommAmt
			FROM #sTmpMDCommTran AS mdc 
			INNER JOIN #sTmpMDCommRateTran AS stmrt on stmrt.wUsrRID = mdc.wUsrRID
			LEFT JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND mdc.wTeamRID = ett.wTeamRid
				   AND ett.wYearMth = @pYearMth
			GROUP BY mdc.wUsrRID, mdc.wTeamRID

			UPDATE stmrt
	    	SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	    	FROM #sTmpMDCommRateTran AS stmrt
	    	LEFT JOIN #sTmpMDCommRateTranByTeam AS cmc
	    		ON stmrt.wUsrRID = cmc.wUsrRID; 
			
			UPDATE mdc
	    	SET mdc.wFinalCashCommAmt = mdc.wOrgCashCommAmt * (stmcrt.wActiveCommRate / 100)/* + stmcrt.wActiveCommAmt*/,
	    		mdc.wFinalIOUCommAmt = mdc.wReturnIOUCommAmt * (stmcrt.wActiveCommRate / 100)/* + stmcrt.wActiveCommAmt*/,
				mdc.wFinalRoleCommAmt = (mdc.wOrgCashCommAmt + mdc.wReturnIOUCommAmt) * (stmcrt.wActiveCommRate / 100) + stmcrt.wActiveCommAmt,
				mdc.wOp_FinalIOUCommAmt = mdc.wOp_ReturnIOUCommAmt * (stmcrt.wActiveCommRate / 100)
	    	FROM #sTmpMDCommTran AS mdc
	    	INNER JOIN #sTmpMDCommRateTranByTeam AS stmcrt
	    		ON stmcrt.wUsrRID = mdc.wUsrRID AND mdc.wTeamRID = stmcrt.wTeamRID

			--*******實出職級佣 ****************************************************************
			;WITH cteMemberUsrLst AS (
				SELECT staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
				FROM #sTmpAgentFollow staf
				GROUP BY staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
			)
			UPDATE mdc SET
				mdc.wOrgCashRoleCommAmt = mdc.wOrgCashCommAmt * erms.wCommRate,
				mdc.wOrgIOURoleCommAmt = mdc.wOrgIOUCommAmt * erms.wCommRate,
				mdc.wFinalRoleCommAmt = ROUND(mdc.wFinalRoleCommAmt * erms.wCommRate, 0 ,1),
				mdc.wOp_FinalRoleCommAmt = ROUND((mdc.wOp_FinalIOUCommAmt) * erms.wCommRate, 0 ,1)
			FROM #sTmpMDCommTran mdc
			INNER JOIN cteMemberUsrLst cmul ON cmul.wUsrRiD = mdc.wUsrRID
			INNER JOIN dbo.eReturnMCommSet erms 
			ON erms.wRole = 'MEMBER' 
				AND erms.wYearMth = @pYearMth 
				--AND erms.wGroupID = cmul.wGroupID 
				AND erms.wStatus = 'A' 
				AND erms.wKPIType = 'RollComm_MD'
				AND erms.wTeamRid = mdc.wTeamRID;
	    
	    	--******Handle manager & leader**********************************************
	    	BEGIN
	    		WITH cteLeaderMember AS (
	    			SELECT 
	    				DISTINCT
                        sts.wLeaderRole,
                        sts.wLeaderUsrRID,
                        sts.wMemberUsrRID,
                        sts.wKPIDevelopmentRateType
	    			FROM #sTeamStructure AS sts
	    		)
	    	    INSERT INTO #sTmpMDCommRateTran
	    	    (
	    	        wUsrRID,
	    	        wIOUAmtHKD,
	    	        wSettleIOUAmtHKD,
	    	        wReturnMRate,
	    	        wReturnMCommRate,
	    	        wAgentCount,
	    	        wActiveCount,
	    	        wLoseCount,
	    	        wActiveRate,
	    	        wActiveCommRate,
					wCreditRatioTargetCount,
					wMissAgentCount,
					wMissAgentRate,
					wMissAgentRollHKD,
					wNonMissAgentCount,
					wNonMissAgentRate,
					wNonMissAgentRollHKD,
					wPreLost1Count,
					wPreLost2Count
	    	    )
				SELECT sts.wLeaderUsrRID,
					   SUM(stmcrt.wIOUAmtHKD),
					   SUM(stmcrt.wSettleIOUAmtHKD),
					   IIF(SUM(stmcrt.wIOUAmtHKD) = 0, SUM(stmcrt.wSettleIOUAmtHKD), SUM(stmcrt.wSettleIOUAmtHKD) / SUM(stmcrt.wIOUAmtHKD)) * 100,
					   0,
					   SUM(stmcrt.wAgentCount),
					   SUM(stmcrt.wActiveCount),
					   SUM(stmcrt.wLoseCount),
					   (IIF(SUM(stmcrt.wAgentCount) = 0,
							0,
							IIF(
								SUM(CAST(stmcrt.wActiveCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))
								- IIF(MIN(sts.wKPIDevelopmentRateType) <> 'DEVELOP',
									  0,
									  SUM(CAST(stmcrt.wLoseCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))) < 0,
								0,
								(SUM(CAST(stmcrt.wActiveCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6)))
								 - IIF(MIN(sts.wKPIDevelopmentRateType) <> 'DEVELOP',
									   0,
									   SUM(CAST(stmcrt.wLoseCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))))
								)))
						- (SUM(CAST(stmcrt.wCreditRatioTargetCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))))
					   ) * 100,
					   0,
					   0,
					   SUM(stmcrt.wMissAgentCount),
					   SUM(CAST(stmcrt.wMissAgentCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))),
					   SUM(stmcrt.wMissAgentRollHKD),
					   SUM(stmcrt.wNonMissAgentCount),
					   SUM(CAST(stmcrt.wNonMissAgentCount AS NUMERIC(12, 6))) / SUM(CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))),
					   SUM(stmcrt.wNonMissAgentRollHKD),
					   SUM(stmcrt.wPreLost1Count),
					   SUM(stmcrt.wPreLost2Count)
				FROM #sTmpMDCommRateTran AS stmcrt
				INNER JOIN cteLeaderMember AS sts
					ON sts.wMemberUsrRID = stmcrt.wUsrRID
				GROUP BY sts.wLeaderUsrRID;

				-- handle negative wActiveRate
				UPDATE rt SET rt.wActiveRate = 0 FROM #sTmpMDCommRateTran AS rt WHERE rt.wActiveCount < 0;
	    
				--WITH cteGroupID AS (
	   -- 			SELECT 
	   -- 				DISTINCT
				--		sts.wGroupID,
    --                    sts.wLeaderRole,
    --                    sts.wLeaderUsrRID AS wUsrRiD
	   -- 			FROM #sTeamStructure AS sts
	   -- 		),
	   -- 		cteActiveRateComm AS
	   -- 		(
	   -- 			SELECT stmrt.wUsrRID,
	   -- 				   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	   -- 			FROM #sTmpMDCommRateTran AS stmrt
	   -- 			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	   -- 			LEFT JOIN dbo.eTeamTarget AS ett
	   -- 				ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	   -- 				   AND ett.wKPIType = 'RollComm_MD'
	   -- 				   AND ett.wStatus = 'A'
	   -- 				   AND ett.wType LIKE 'KPI_DEVELOP'
	   -- 				   AND sts.wGroupID = ett.wGroupID
	   -- 			WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	   -- 			GROUP BY stmrt.wUsrRID
	   -- 		)
	   -- 		UPDATE stmrt
	   -- 		SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	   -- 		FROM #sTmpMDCommRateTran AS stmrt
	   -- 		INNER JOIN cteActiveRateComm AS cmc
	   -- 			ON stmrt.wUsrRID = cmc.wUsrRID;


				;WITH cteGroupID AS (
	    			SELECT 
	    				DISTINCT
						sts.wTeamRID,
                        sts.wLeaderRole,
                        sts.wLeaderUsrRID AS wUsrRiD
	    			FROM #sTeamStructure AS sts
	    		)
				INSERT INTO #sTmpMDCommRateTranByTeam
	    		(
	    		    wUsrRID,
	    		    wTeamRID,
	    		    wActiveCommRate,
					wActiveCommAmt
	    		)
				SELECT stmrt.wUsrRID, sts.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate, ISNULL(MAX(ett.wAmount), 0) AS wActiveCommAmt
				FROM #sTmpMDCommRateTran AS stmrt
	  			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
				INNER JOIN dbo.eTeamTarget AS ett
	    			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    			   AND ett.wKPIType = 'RollComm_MD'
	    			   AND ett.wStatus = 'A'
	    			   AND ett.wType = 'KPI_DEVELOP'
	    			   AND ett.wTeamRid = sts.wTeamRID
					   AND ett.wYearMth = @pYearMth
				GROUP BY stmrt.wUsrRID, sts.wTeamRID
				
	    
	    		INSERT INTO #sTmpMDCommTranRoll
	    		(
	    			wUsrRID,
	    			--wTeamRID,
	    			wCurrCode,
	    			wLocation,
	    			wType,
	    			wWinLossType,
	    			wRollCashAmt,
	    			wRollIOUAmt,
					wRollCashAmtHKD,
					wRollIOUAmtHKD,
	    			wRollCashComm,
	    			wRollIOUComm,
					wMiss_RollCashAmtHKD,
					wMiss_RollIOUAmtHKD
	    		)
	    		SELECT sts.wLeaderUsrRID,
	    			   --sts.wTeamRID,
	    			   stmctr.wCurrCode,
	    			   stmctr.wLocation,
	    			   stmctr.wType,
	    			   stmctr.wWinLossType,
	    			   SUM(ISNULL(stmctr.wRollCashAmt,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUAmt,0)),
					   SUM(ISNULL(stmctr.wRollCashAmtHKD,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUAmtHKD,0)),
	    			   SUM(ISNULL(stmctr.wRollCashComm,0)),
	    			   SUM(ISNULL(stmctr.wRollIOUComm,0)),
					   SUM(ISNULL(stmctr.wMiss_RollCashAmtHKD,0)),
					   SUM(ISNULL(stmctr.wMiss_RollIOUAmtHKD,0))
	    		FROM #sTmpMDCommTranRoll AS stmctr
	    		INNER JOIN #sTeamStructure AS sts
	    			ON sts.wMemberUsrRID = stmctr.wUsrRID
	    		GROUP BY sts.wLeaderUsrRID,
	                     --sts.wTeamRID,
	                     stmctr.wCurrCode,
	                     stmctr.wLocation,
	                     stmctr.wType,
	                     stmctr.wWinLossType;
	    
	    
	    		INSERT INTO #sTmpMDCommTran
	    		(
	    		    wUsrRID,
	    		    wTeamRID,
	    		    wOrgCashCommAmt,
	    		    wOrgIOUCommAmt,
					wOrgCashRoleCommAmt,
	    		    wOrgIOURoleCommAmt,
	    		    wMRateIOUCommAmt,
	    		    wReturnIOUCommAmt,
	    		    wFinalCashCommAmt,
	    		    wFinalIOUCommAmt,
					wFinalRoleCommAmt,
					wOp_OrgIOUCommAmt,
					wOp_ReturnIOUCommAmt,
					wOp_FinalIOUCommAmt,
					wOp_FinalRoleCommAmt
	    		)
	    		SELECT sts.wLeaderUsrRID,
	                   sts.wTeamRID,
	                   SUM(stmct.wOrgCashCommAmt),
	                   SUM(stmct.wOrgIOUCommAmt),
					   SUM(stmct.wOrgCashCommAmt * strcr.wCommRate),
					   SUM(stmct.wOrgIOUCommAmt * strcr.wCommRate),
	                   SUM(stmct.wMRateIOUCommAmt),
	                   SUM(stmct.wReturnIOUCommAmt),
	                   SUM(stmct.wOrgCashCommAmt * (stmrtbt.wActiveCommRate / 100)/* + stmrtbt.wActiveCommAmt*/),  --wFinalCashCommAmt
	                   SUM(stmct.wReturnIOUCommAmt * (stmrtbt.wActiveCommRate / 100)/* + stmrtbt.wActiveCommAmt*/),  --wFinalIOUCommAmt
					   --SUM((stmct.wFinalCashCommAmt + stmct.wFinalIOUCommAmt) * strcr.wCommRate)
					   SUM(((stmct.wOrgCashCommAmt + stmct.wReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100) + stmrtbt.wActiveCommAmt) * strcr.wCommRate),
					   SUM(stmct.wOp_OrgIOUCommAmt),
					   SUM(stmct.wOp_ReturnIOUCommAmt),
					   SUM(stmct.wOp_ReturnIOUCommAmt * (stmrtbt.wActiveCommRate / 100)),  --wOp_FinalIOUCommAmt
					   SUM((stmct.wOp_ReturnIOUCommAmt * (stmrtbt.wActiveCommRate / 100)) * strcr.wCommRate) --wOp_FinalRoleCommAmt
	    		FROM #sTmpMDCommTran AS stmct
	    		INNER JOIN #sTeamStructure AS sts
	    			ON sts.wMemberUsrRID = stmct.wUsrRID AND stmct.wTeamRID = sts.wTeamRID
				INNER JOIN #sTeamRoleCommRate strcr ON strcr.wTeamRID = sts.wTeamRID AND strcr.wRole = sts.wLeaderRole
				--INNER JOIN #sTmpMDCommRateTran crt ON crt.wUsrRID = sts.wLeaderUsrRID
				INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
	    		GROUP BY sts.wLeaderUsrRID,
						 sts.wTeamRID;
	    
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommRateTran AS stmcrt;
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommTranRoll;
	    
	    		--SELECT *
	    		--FROM #sTmpMDCommTran;
	    
	    		--SELECT @sRole
	    
	    	END
	END
	ELSE
	BEGIN -- Get Existing Record from DB
		--SELECT 'Existing'
		CREATE TABLE #sTeamMember
		(
			wTeamRID BIGINT,
			wUsrRiD BIGINT
		);

		INSERT INTO #sTeamMember
		(
		    wTeamRID,
		    wUsrRiD
		)
		SELECT d.wTeamRID,
               d.wUsrRiD 
		FROM (
			SELECT DISTINCT staf.wTeamRID, staf.wUsrRiD FROM #sTmpAgentFollow AS staf
			UNION
			SELECT DISTINCT satl.wTeamRID, satl.wUsrRID FROM #sAllTeamLeader AS satl
		) AS d
		
		BEGIN -- #sTmpIOUTran
			INSERT INTO #sTmpIOUTran
			(
			    wAgentCodeIn,
			    wUsrRid,
			    wMType,
			    wRefNo,
			    wRefRID,
			    wCurrCode,
			    wAmount,
			    wAmountHKD,
			    wTotSetAmt,
			    wTotSetAmtHKD,
			    wOrgCommAmt,
			    wIsCurMthIOU
			)
			SELECT eit.wAgentCodeIn,
				   emca.wFollowUsrRid,
				   emca.wMType,
				   emca.wRefNo,
				   emca.wRefRID,
				   eit.wCurrCode,
				   emca.wAmount,
				   emca.wAmountHKD,
				   emca.wTotSetAmt,
				   emca.wTotSetAmtHKD,
				   emca.wOrgCommAmt,
				   emca.wIsCurMthIOU
			FROM dbo.eMDIOUCommAmt AS emca
			INNER JOIN dbo.eIOUTran AS eit
				ON eit.wRefNo = emca.wRefNo
				   AND eit.wTranType IN ( 'IO', 'SO', 'CIO' )
			WHERE emca.wYear + emca.wMonth = @pYearMth
			AND (emca.wFollowUsrRid = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

			INSERT INTO #sTmpIOUTran
			(
			    wAgentCodeIn,
			    wUsrRid,
			    wMType,
			    wRefNo,
			    wRefRID,
			    wCurrCode,
			    wAmount,
			    wAmountHKD,
			    wTotSetAmt,
			    wTotSetAmtHKD,
			    wOrgCommAmt,
			    wIsCurMthIOU,
				wIsCurMthSettle,
				wLastSettleDate,
				wType,
				wTranType,
				wOperateRefNo,
				wIsMiss
			)
			SELECT eit.wAgentCodeIn,
				   emca.wFollowUsrRid,
				   emca.wMType,
				   emca.wRefNo,
				   emca.wRefRID,
				   eit.wCurrCode,
				   emca.wAmount,
				   emca.wAmountHKD,
				   emca.wTotSetAmt,
				   emca.wTotSetAmtHKD,
				   emca.wOrgCommAmt,
				   emca.wIsCurMthIOU,
				   emca.wIsCurMthSettle,
				   emca.wLastSettleDate,
				   emca.wType,
				   emca.wTranType,
				   emca.wOperateRefNo,
				   emca.wIsMiss
			FROM dbo.eMDIOUCommAmt AS emca
			INNER JOIN dbo.eSpecialIOUTran AS eit
				ON eit.wRefNo = emca.wRefNo
				   AND eit.wTranType IN ( 'IO', 'SO', 'CIO' )
			WHERE emca.wYear + emca.wMonth = @pYearMth
			AND (emca.wFollowUsrRid = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);
		END;

		BEGIN -- #sTmpMDCommRateTran
		    INSERT INTO #sTmpMDCommRateTran
		    (
		        wUsrRID,
		        wIOUAmtHKD,
				wOp_IOUAmtHKD,
		        wSettleIOUAmtHKD,
		        wReturnMRate,
		        wReturnMCommRate,
		        wAgentCount,
		        wActiveCount,
				wCreditRatioTargetCount,
		        wLoseCount,
		        wActiveRate,
		        wActiveCommRate,
				wMissAgentCount,
				wMissAgentRate,
				wMissAgentRollHKD,
				wNonMissAgentCount,
				wNonMissAgentRate,
				wNonMissAgentRollHKD,
				wPreLost1Count,
				wPreLost2Count
		    )
		    SELECT emcrt.wUsrRID,
                   emcrt.wIOUAmtHKD,
				   emcrt.wOp_IOUAmtHKD,
                   emcrt.wSettleIOUAmtHKD,
                   emcrt.wReturnMRate,
				   0,
                   emcrt.wAgentCount,
                   emcrt.wActiveCount,
				   emcrt.wCreditRatioTargetCount,
                   emcrt.wLoseCount,
                   emcrt.wActiveRate,
				   0,
				   emcrt.wMissAgentCount,
				   emcrt.wMissAgentRate,
				   emcrt.wMissAgentRollHKD,
				   emcrt.wNonMissAgentCount,
				   emcrt.wNonMissAgentRate,
				   emcrt.wNonMissAgentRollHKD,
				   emcrt.wPreLost1Count,
				   emcrt.wPreLost2Count
				   --0, 0
			FROM dbo.eMDCommRateTran AS emcrt
			WHERE emcrt.wYear + emcrt.wMonth = @pYearMth
			AND (emcrt.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

			;WITH cteGroupID AS (
	    		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	    			   staf.wUsrRiD,
	    			   staf.wGroupID
	    		FROM #sTmpAgentFollow AS staf
	    	),
	    	cteMRateComm AS (
	    		SELECT stmrt.wUsrRID, ISNULL(MAX(ett.wPoint), 0) AS wReturnMCommRate
	    		FROM #sTmpMDCommRateTran stmrt
	    		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	    		LEFT JOIN dbo.eTeamTarget ett ON stmrt.wReturnMRate >= ett.wTarget AND ett.wKPIType = 'RollComm_MD' AND ett.wStatus = 'A' AND ett.wType = 'KPI_RETURNM' AND ett.wGroupID = (CASE WHEN sts.wGroupID = '' THEN 'AGENT' ELSE sts.wGroupID END)
	    		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	    		GROUP BY stmrt.wUsrRID
	    	)
	    	UPDATE stmrt SET 
	    		stmrt.wReturnMCommRate = cmc.wReturnMCommRate
	    	FROM #sTmpMDCommRateTran stmrt
	    	LEFT JOIN cteMRateComm cmc ON stmrt.wUsrRID = cmc.wUsrRID;

			BEGIN
			    INSERT INTO #sTmpMDCommTranRoll
			    (
			        wUsrRID,
			        --wTeamRID,
			        wCurrCode,
			        wLocation,
			        wType,
			        wWinLossType,
			        wRollCashAmt,
			        wRollIOUAmt,
			        wRollCashComm,
			        wRollIOUComm,
					wRollCashAmtHKD,
					wRollIOUAmtHKD,
					wMiss_RollCashAmtHKD,
					wMiss_RollIOUAmtHKD
			    )
			    SELECT slm.wUsrRiD,
					   --slm.wTeamRID,
			           emctr.wCurrCode,
			           emctr.wLocation,
			           emctr.wType,
			           emctr.wWinLossType,
			           emctr.wRollCashAmt,
			           emctr.wRollIOUAmt,
			           emctr.wRollCashCommAmt,
			           emctr.wRollIOUCommAmt,
					   emctr.wRollCashAmtHKD,
					   emctr.wRollIOUAmtHKD,
					   emctr.wMiss_RollCashAmtHKD,
					   emctr.wMiss_RollIOUAmtHKD
				FROM dbo.eMDCommTranRoll AS emctr
				INNER JOIN #sTeamMember AS slm ON slm.wUsrRiD = emctr.wUsrRID
				WHERE emctr.wYear + emctr.wMonth = @pYearMth 
				AND (emctr.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);

			END
			
			BEGIN -- #sTmpMDCommTran

				INSERT INTO #sTmpMDCommTran
				(
				    wUsrRID,
					wTeamRID,
				    wOrgCashCommAmt,
				    wOrgIOUCommAmt,
					wOrgCashRoleCommAmt,
				    wOrgIOURoleCommAmt,
				    wMRateIOUCommAmt,
				    wReturnIOUCommAmt,
				    wFinalCashCommAmt,
				    wFinalIOUCommAmt,
				    wFinalRoleCommAmt,
					wOp_OrgIOUCommAmt,
					wOp_ReturnIOUCommAmt,
					wOp_FinalIOUCommAmt,
					wOp_FinalRoleCommAmt
				)
				SELECT emct.wUsrRID,
					   emct.wTeamRID,
			           emct.wOrgCashCommAmt,
			           emct.wOrgIOUCommAmt,
					   emct.wOrgCashRoleCommAmt,
					   emct.wOrgIOURoleCommAmt,
			           emct.wMRateIOUCommAmt,
			           emct.wReturnIOUCommAmt,
			           emct.wFinalCashCommAmt,
			           emct.wFinalIOUCommAmt,
			           emct.wFinalRoleCommAmt,
					   emct.wOp_OrgIOUCommAmt,
					   emct.wOp_ReturnIOUCommAmt,
					   emct.wOp_FinalIOUCommAmt,
					   emct.wOp_FinalRoleCommAmt
			    FROM dbo.eMDCommTran AS emct
				WHERE emct.wYear + emct.wMonth = @pYearMth 
				AND (emct.wUsrRID = @pUsrRid OR ISNULL(@pUsrRid, 0) = 0);
				
			END

			-- Update User's ActiveCommRate
			--;WITH cteGroupID AS (
	  --  		SELECT ROW_NUMBER() OVER (PARTITION BY staf.wUsrRiD ORDER BY staf.wGroupID) AS RN,
	  --  			   staf.wUsrRiD,
	  --  			   staf.wGroupID
	  --  		FROM #sTmpAgentFollow AS staf
	  --  	),
	  --  	cteActiveRateComm AS
	  --  	(
	  --  		SELECT stmrt.wUsrRID,
	  --  			   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	  --  		FROM #sTmpMDCommRateTran AS stmrt
	  --  		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID AND sts.RN = 1
	  --  		LEFT JOIN dbo.eTeamTarget AS ett
	  --  			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  			   AND ett.wKPIType = 'RollComm_MD'
	  --  			   AND ett.wStatus = 'A'
	  --  			   AND ett.wType = 'KPI_DEVELOP'
	  --  			   AND sts.wGroupID = ett.wGroupID
	  --  		WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	  --  		GROUP BY stmrt.wUsrRID
	  --  	)
	  --  	UPDATE stmrt
	  --  	SET stmrt.wActiveCommRate = cmc.wActiveCommRate
	  --  	FROM #sTmpMDCommRateTran AS stmrt
	  --  	LEFT JOIN cteActiveRateComm AS cmc
	  --  		ON stmrt.wUsrRID = cmc.wUsrRID;
			INSERT INTO #sTmpMDCommRateTranByTeam
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wActiveCommRate,
				wActiveCommAmt
	    	)
			SELECT mdc.wUsrRID, mdc.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate, ISNULL(MAX(ett.wAmount), 0) AS wActiveCommAmt
			FROM #sTmpMDCommTran AS mdc 
			INNER JOIN #sTmpMDCommRateTran AS stmrt on stmrt.wUsrRID = mdc.wUsrRID
			LEFT JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND mdc.wTeamRID = ett.wTeamRid
				   AND ett.wYearMth = @pYearMth
			GROUP BY mdc.wUsrRID, mdc.wTeamRID

			UPDATE stmrt
	    	SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	    	FROM #sTmpMDCommRateTran AS stmrt
	    	LEFT JOIN #sTmpMDCommRateTranByTeam AS cmc
	    		ON stmrt.wUsrRID = cmc.wUsrRID; 

			-- Update Leader/Manager's ActiveCommRate
			--;WITH cteGroupID AS (
	  --  			SELECT 
	  --  				DISTINCT
			--			sts.wGroupID,
   --                     sts.wLeaderRole,
   --                     sts.wLeaderUsrRID AS wUsrRiD
	  --  			FROM #sTeamStructure AS sts
	  --  		),
	  --  		cteActiveRateComm AS
	  --  		(
	  --  			SELECT stmrt.wUsrRID,
	  --  				   ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
	  --  			FROM #sTmpMDCommRateTran AS stmrt
	  --  			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
	  --  			LEFT JOIN dbo.eTeamTarget AS ett
	  --  				ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  				   AND ett.wKPIType = 'RollComm_MD'
	  --  				   AND ett.wStatus = 'A'
	  --  				   AND ett.wType LIKE 'KPI_DEVELOP'
	  --  				   AND sts.wGroupID = ett.wGroupID
	  --  			WHERE ett.wYearMth = @pYearMth AND ett.wTeamRid = 0
	  --  			GROUP BY stmrt.wUsrRID
	  --  		)
	  --  		UPDATE stmrt
	  --  		SET stmrt.wActiveCommRate = ISNULL(cmc.wActiveCommRate, 0)
	  --  		FROM #sTmpMDCommRateTran AS stmrt
	  --  		LEFT JOIN cteActiveRateComm AS cmc
	  --  			ON stmrt.wUsrRID = cmc.wUsrRID;

			--;WITH cteGroupID AS (
	  --  		SELECT 
	  --  			DISTINCT
			--		sts.wTeamRID,
   --                    sts.wLeaderRole,
   --                    sts.wLeaderUsrRID AS wUsrRiD
	  --  		FROM #sTeamStructure AS sts
	  --  	)
			--INSERT INTO #sTmpMDCommRateTranByTeam
	  --  	(
	  --  	    wUsrRID,
	  --  	    wTeamRID,
	  --  	    wActiveCommRate
	  --  	)
			--SELECT stmrt.wUsrRID, sts.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate
			--	FROM #sTmpMDCommRateTran AS stmrt
	  --			INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
			--	LEFT JOIN dbo.eTeamTarget AS ett
	  --  			ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	  --  			   AND ett.wKPIType = 'RollComm_MD'
	  --  			   AND ett.wStatus = 'A'
	  --  			   AND ett.wType = 'KPI_DEVELOP'
	  --  			   AND ett.wTeamRID = sts.wTeamRid
			--		   AND ett.wYearMth = @pYearMth
			--	GROUP BY stmrt.wUsrRiD, sts.wTeamRID
		END

		--SELECT *
		--FROM #sTmpMDCommTran;

		--SELECT *
		--FROM #sTmpMDCommRateTran AS stmcrt;

		--SELECT *
		--FROM #sTmpMDCommTranRoll;

		--SELECT * FROM #sTmpIOUTran AS stit;
	END

	--******Output result********************************************************
	    	/*
	    	INSERT INTO #sRtn
	    	(
	    	    wRecordType, wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid,wRole,wRoleCommRate,
	    		wTotalCommAmt, wTotalCommAmtRate, 
	    		wCommM_Rate, wCommM_RateColor, wCommM_Amt, wCommM_Win_Amt, wCommM_Loss_Amt,
	    		wCommC_Rate, wCommC_RateColor, wCommC_Amt, wCommC_Win_Amt, wCommC_Loss_Amt, 
	    		wTotalSettleMRate, wMarkerAmt, wSettleMarkerAmt, 
	    		wTotalActiveRate, wActiveRate, wActiveRateColor, wActiveCount, wLossRate, wLossRateColor, wLossCount, wAgentCount,
	    		wApiDetailType, wDetailTitle,
	    		wCurrCode, wLocation, wType, wWinLossType,
	    		wColor, wDetailRate, wRollCashComm, wRollIOUComm, wRollCashWinComm, wRollCashLossComm, wRollIOUWinComm, wRollIOULossComm,
	    		wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
	    	)
	    	*/

	IF @pOutputType = 'API' BEGIN

		-- OP#26459, 人民幣/ 其他(非人民幣)的業績Bar Chart (人民幣轉碼比例), 營運 / 其他(非營運) 的業績Bar Chart (轉碼比例)
		SELECT COUNT(DISTINCT IIF(tart.wType = 'Y', tart.wLvlAgentCodeIn, NULL))       AS wYTAAgentCnt,
			   COUNT(DISTINCT IIF(tart.wCurrCode = 'CNY', tart.wLvlAgentCodeIn, NULL)) AS wCNYAgentCnt
		INTO #sYTACNYAgentCnt
		FROM #sTmpAgentRollTran AS tart;

		--Marker List
		CREATE TABLE #sAgentAPIMarkerLst(
			wAgentCodeIn VARCHAR(14),
			wAgentCode_Display NVARCHAR(30),
			wAgentCName        NVARCHAR(50),
			wAgentNickName     NVARCHAR(40),
			wAmount NUMERIC(18,4),
			wAmountHKD NUMERIC(18,4),
			wOutStandingAmt NUMERIC(18,4),
			wOutStandingAmtHKD NUMERIC(18,4),
			wCurrCode VARCHAR(3),
			wRefNo VARCHAR(20),
			wStatus CHAR(1),
			wOutStandingComm NUMERIC(18,4),
			wCheckOutDateTime DATETIME2(7),
			wLatestReturnDateTime DATETIME2(7),
			wIsCurMthIOU char(1),
			wIsCurMthRTN char(1)
		)

		INSERT INTO #sAgentAPIMarkerLst
		(
		    wAgentCodeIn,wAgentCode_Display,wAgentCName,wAgentNickName,
		    wAmount, wAmountHKD, wOutStandingAmt, wOutStandingAmtHKD, wCurrCode,wRefNo,wStatus,wOutStandingComm,wCheckOutDateTime,wLatestReturnDateTime,wIsCurMthIOU,wIsCurMthRTN
		)
		SELECT sal.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wNickName,
			mai.wAmount, mai.wAmount * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END), 
			mai.wOutstanding,mai.wOutstanding * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END),
			mai.wCurrCode, mai.wRefNo, 'O', 0, mai.wCheckOutDateTime, mai.wLastSettleDt, (CASE WHEN mai.wCurDateTime BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime THEN 'Y' ELSE 'N' END), 'N'
		FROM #sAgentList AS sal
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
		INNER JOIN dbo.mAgentIOU AS mai ON mai.wAgentCodeIn = sal.wAgentCodeIn
		LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
		
		PRINT '1.1'
		PRINT dbo.fnUTC8Now();

		;WITH cteIOUTran AS (
			SELECT stit.wAgentCodeIn, stit.wRefNo, MAX(stit.wLastSettleDate) AS wLastSettleDate, stit.wCurrCode, MAX(stit.wOrgCommAmt) AS wOrgCommAmt, MAX(stit.wIsCurMthSettle) AS wIsCurMthSettle, MAX(stit.wIsCurMthIOU) AS wIsCurMthIOU
			FROM #sTmpIOUTran AS stit
			LEFT JOIN #sAgentAPIMarkerLst AS saaml ON stit.wAgentCodeIn = saaml.wAgentCodeIn AND saaml.wRefNo = stit.wRefNo
			WHERE stit.wIsCurMthSettle = 'Y' AND saaml.wRefNo IS NULL
			GROUP BY stit.wAgentCodeIn, stit.wRefNo , stit.wCurrCode
		)
		INSERT INTO #sAgentAPIMarkerLst
		(
		    wAgentCodeIn,wAgentCode_Display,wAgentCName,wAgentNickName,
		    wAmount, wAmountHKD, wOutStandingAmt, wOutStandingAmtHKD, wCurrCode,wRefNo,wStatus,wOutStandingComm,wCheckOutDateTime,wLatestReturnDateTime,wIsCurMthIOU,wIsCurMthRTN
		)
		SELECT sal.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wNickName,
			ISNULL(eit.wAmount, esit.wAmount),ISNULL(eit.wAmount, esit.wAmount) * (CASE WHEN ISNULL(eit.wRateType,esit.wRateType) = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(eit.wFxRate,esit.wFxRate) END), 0,0, cit.wCurrCode, cit.wRefNo, 'C', 
			cit.wOrgCommAmt, ISNULL(eit.wCheckOutDateTime, esit.wCheckOutDateTime), cit.wLastSettleDate,
			cit.wIsCurMthIOU,cit.wIsCurMthSettle
		FROM #sAgentList AS sal
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sal.wAgentCodeIn 
		INNER JOIN cteIOUTran cit ON cit.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN #sCurrRate scr ON cit.wCurrCode = scr.wToCurrCode
		LEFT JOIN dbo.eIOUTran AS eit ON eit.wRefNo = cit.wRefNo AND RIGHT(eit.wTranType, 1) = 'O'
		LEFT JOIN dbo.eSpecialIOUTran AS esit ON esit.wRefNo = cit.wRefNo AND RIGHT(esit.wTranType, 1) = 'O'

		PRINT '1.2'
		PRINT dbo.fnUTC8Now();

		;WITH cteUsrTeam AS (
				SELECT staf.wUsrRiD, MIN(staf.wTeamRID) AS wTeamRID FROM #sTmpAgentFollow AS staf
				GROUP BY staf.wUsrRiD
		),
		cteTmpIOUComm AS (
			SELECT stit.wRefNo, MAX(stit.wOrgCommAmt) AS wOrgCommAmt
			FROM #sTmpIOUTran AS stit
			GROUP BY stit.wRefNo
		)
		UPDATE saaml SET 
			saaml.wOutStandingComm = ISNULL(cioc.wOrgCommAmt, ISNULL(emca.wOrgCommAmt,0) * (CASE WHEN emca.wYear + emca.wMonth < '201901' AND @pYearMth > '201812' THEN ISNULL(stmca.wRate,1) ELSE 1 END))
		FROM #sAgentAPIMarkerLst AS saaml
		INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wAgentCodeIn = saaml.wAgentCodeIn
		LEFT JOIN cteTmpIOUComm cioc ON cioc.wRefNo = saaml.wRefNo
		LEFT JOIN dbo.eMDIOUCommAmt AS emca ON emca.wRefNo = saaml.wRefNo AND emca.wIsCurMthIOU = 'Y'
		LEFT JOIN cteUsrTeam cut ON cut.wUsrRiD = stgll.wUsrRiD
		LEFT JOIN dbo.mTeam AS mt ON mt.RowId = cut.wTeamRID
		LEFT JOIN #sTmpMCommAdj AS stmca ON stmca.wTeamName = mt.wName;

		PRINT '1.3'
		PRINT dbo.fnUTC8Now();

		DECLARE @sOutStandingAmtHKD NUMERIC(22,4), @sOutStandingComm NUMERIC(22,4)
		SELECT @sOutStandingAmtHKD = SUM(saaml.wOutStandingAmtHKD), @sOutStandingComm = SUM(saaml.wOutStandingComm)
			FROM #sAgentAPIMarkerLst AS saaml
			WHERE saaml.wStatus = 'O'
		--End marker list

		--SELECT stmrtbt.wUsrRID, stmrtbt.wTeamRID, stmrtbt.wActiveCommRate
		--	FROM #sTmpMDCommRateTranByTeam stmrtbt
		--	WHERE  stmrtbt.wUsrRID = @pUsrRid
		--	ORDER BY stmrtbt.wActiveCommRate

		;WITH cteTeam AS (
			SELECT TOP 1 stmrtbt.wUsrRID, stmrtbt.wTeamRID, stmrtbt.wActiveCommRate, stmrtbt.wActiveCommAmt
			FROM #sTmpMDCommRateTranByTeam stmrtbt
			WHERE  stmrtbt.wUsrRID = @pUsrRid
			ORDER BY stmrtbt.wActiveCommRate, stmrtbt.wActiveCommAmt
		), cteTarget AS (
			SELECT ct.wUsrRID, MIN(ett.wTarget) AS wNextTarget, MIN(ett.wPoint) AS wNextActiveCommRate, MIN(ett.wAmount) AS wNextActiveCommAmt, ct.wActiveCommRate, ct.wActiveCommAmt
			FROM cteTeam ct 
			INNER JOIN #sTmpMDCommRateTran AS stmcrt ON ct.wUsrRID = stmcrt.wUsrRID
			LEFT JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmcrt.wActiveRate < 0, 0, stmcrt.wActiveRate) < ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND ct.wTeamRID = ett.wTeamRid
				   AND ett.wYearMth = @pYearMth
			WHERE stmcrt.wUsrRID = @pUsrRid
			GROUP BY ct.wUsrRID, ct.wTeamRID, ct.wActiveCommRate, ct.wActiveCommAmt
		), cteNextActive AS (
			SELECT ctg.wUsrRID, CEILING(IIF(stmcrt.wAgentCount <> 0 ,(IIF(mt.wKPIDevelopmentRateType = 'DEVELOP', 
					(((CAST(ctg.wNextTarget AS NUMERIC(12, 6))/CAST(100 AS NUMERIC(12, 6))) * CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))) + CAST(stmcrt.wLoseCount AS NUMERIC(12, 6)) + CAST(stmcrt.wCreditRatioTargetCount AS NUMERIC(12, 6))),
					((CAST(ctg.wNextTarget AS NUMERIC(12, 6))/CAST(100 AS NUMERIC(12, 6))) * CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))) + CAST(stmcrt.wCreditRatioTargetCount AS NUMERIC(12, 6))
				))-stmcrt.wActiveCount,0))AS wNextActiveCount,
				CEILING(IIF(stmcrt.wAgentCount <> 0 ,
					IIF(mt.wKPIDevelopmentRateType = 'DEVELOP', CAST(stmcrt.wLoseCount AS NUMERIC(12, 6)) - (
					((((CAST(ctg.wNextTarget AS NUMERIC(12, 6))/CAST(100 AS NUMERIC(12, 6))) * CAST(stmcrt.wAgentCount AS NUMERIC(12, 6))) + CAST(stmcrt.wCreditRatioTargetCount AS NUMERIC(12, 6)) - CAST(stmcrt.wActiveCount AS NUMERIC(12, 6))) * (-1))),0),0)) AS wNextLossCount, 
				ctg.wNextActiveCommRate, ctg.wNextActiveCommAmt, ctg.wNextTarget, ctg.wActiveCommRate, ctg.wActiveCommAmt
			FROM cteTarget ctg
			INNER JOIN cteTeam ctm ON ctm.wUsrRID = ctg.wUsrRID
			INNER JOIN dbo.mTeam AS mt ON ctm.wTeamRID = mt.RowId
			INNER JOIN  #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = ctg.wUsrRID
		), cteRollTranHKD AS (
			SELECT stmctr.wUsrRID,
                   SUM(stmctr.wRollCashAmtHKD) AS wRollCashAmtHKD,
                   SUM(stmctr.wRollIOUAmtHKD) AS wRollIOUAmtHKD
			FROM #sTmpMDCommTranRoll AS stmctr
			GROUP BY stmctr.wUsrRID
		), cteTmpMDCommTranSum AS (
			SELECT stmt.wUsrRID, SUM(stmt.wOrgCashRoleCommAmt) AS wOrgCashRoleCommAmt, SUM(stmt.wOrgIOURoleCommAmt) AS wOrgIOURoleCommAmt, 
				SUM(stmt.wFinalIOUCommAmt) AS wFinalIOUCommAmt, SUM(stmt.wFinalCashCommAmt) AS wFinalCashCommAmt, SUM(stmt.wFinalRoleCommAmt) AS wFinalRoleCommAmt
			FROM #sTmpMDCommTran stmt
			INNER JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = stmt.wUsrRID
			INNER JOIN cteNextActive AS cna ON cna.wUsrRID = stmt.wUsrRID
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		), cteTmpIOUTranSum AS (
			SELECT sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType, ISNULL(stit.wIsCurMthIOU,'N') AS wIsCurMthIOU
			FROM #sTmpIOUTran sti
			LEFT JOIN #sTmpIOUTran AS stit ON sti.wRefNo = stit.wRefNo AND stit.wIsCurMthIOU = 'Y'
			WHERE sti.wIsCurMthSettle = 'Y' OR sti.wTranType = 'CWO'
			GROUP BY sti.wUsrRid, sti.wRefNo, sti.wOrgCommAmt, sti.wType, ISNULL(stit.wIsCurMthIOU,'N')
		),cteTmpIOUTran AS (
			SELECT @pUsrRid AS wUsrRid, SUM(CASE WHEN ISNULL(tiout.wIsCurMthIOU,'') = 'Y' THEN tiout.wOrgCommAmt ELSE 0 END) AS wCommM_Amt_Cur,  SUM(CASE WHEN ISNULL(tiout.wIsCurMthIOU,'N') <> 'Y' THEN tiout.wOrgCommAmt ELSE 0 END) AS wCommM_Amt_Old
			FROM cteTmpIOUTranSum tiout
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, wUsrID, wUsrCName, wTeamName, wTeamRid,
			wTotalCommAmt, wTotalCommAmtRate, 
			wCommM_Rate, wCommM_RateColor, wCommM_Amt, wCommM_Win_Amt, wCommM_Loss_Amt,
			wCommC_Rate, wCommC_RateColor, wCommC_Amt, wCommC_Win_Amt, wCommC_Loss_Amt, 
			wTotalSettleMRate, wMarkerAmt, wSettleMarkerAmt, 
			wTotalActiveRate, wActiveRate, wActiveRateColor, wActiveCount, wLossRate, wLossRateColor, wLossCount, wAgentCount, 
			wCreditRatioTargetCount, wCreditRatioTargetRateColor, wCreditRatioTargetRate,
			wOutStandingAmt, wOutStandingComm,
			wMissAgentCount, wMissAgentRate, wMissAgentRollHKD, wMissAgentRateColor,
			wNonMissAgentCount, wNonMissAgentRate, wNonMissAgentRollHKD, wNonMissAgentRateColor,
			wFinalRoleCommAmt,
			wNextTotalActiveRate, wNextActiveCount, wNextLossCount, wNextFinalRoleCommAmt,wNextActiveCommRate, wOrgCashRoleCommAmt, wCommM_Amt_Cur, wCommM_Amt_Old,
			wPreLost1Count, wPreLost2Count, 
			wYTAAgentCnt, wNonYTAAgentCnt, wCNYAgentCnt, wNonCNYAgentCnt
		)
		SELECT 'H',
			   stmt.wUsrRID,
			   mu.wUsrId,
			   mu.wCName,
			   '',
			   0,
			   ROUND(ISNULL(stmt.wOrgCashRoleCommAmt,0), 0,1)+ ROUND(ISNULL(ctit.wCommM_Amt_Cur,0), 0,1)+ ROUND(ISNULL(ctit.wCommM_Amt_Old,0), 0,1), --現金佣 + 新舊回M佣 --ROUND((stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt), 0, 1) AS wTotalCommAmt,  --<<<#20921 乘職級佣金率
			   ROUND(IIF(sttcar.wMaxCommAmt <> 0,
				   CASE
					   WHEN (((stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt) / sttcar.wMaxCommAmt) * 100) > 100 THEN
						   100
					   ELSE
				   ((stmt.wOrgCashRoleCommAmt + stmt.wOrgIOURoleCommAmt) / sttcar.wMaxCommAmt) * 100
				   END,
				   0), 0, 1),
			   ROUND(IIF((crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD) <> 0, crt.wRollIOUAmtHKD / (crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD), 0) * 100, 0, 1) AS wCommM_Rate,
			   '7266BA',--'rgb(114, 102, 186)',
			   ROUND(crt.wRollIOUAmtHKD/ 10000, 0, 1),
			   0,
			   0,
			   100 - (ROUND(IIF((crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD) <> 0, crt.wRollIOUAmtHKD / (crt.wRollCashAmtHKD + crt.wRollIOUAmtHKD), 0) * 100, 0, 1)) AS wCommC_Rate,
			   '17B498',--'rgb(23, 180, 152)',
			   ROUND(crt.wRollCashAmtHKD / 10000, 0, 1),
			   0,
			   0,
			   ROUND(stmrt.wReturnMRate, 0, 1),
			   ROUND(stmrt.wIOUAmtHKD / 10000, 0, 1),
			   ROUND(stmrt.wSettleIOUAmtHKD / 10000, 0, 1),
			   ROUND(stmrt.wActiveRate, 0, 1),
			   ROUND(IIF(stmrt.wAgentCount<>0,(CAST(stmrt.wActiveCount AS NUMERIC(12, 6)) / CAST(stmrt.wAgentCount AS NUMERIC(12, 6))),0) * 100, 0, 1),
			   '7266BA',--'rgb(114, 102, 186)',
			   stmrt.wActiveCount,
			   ROUND(IIF(stmrt.wAgentCount<>0,(CAST(stmrt.wLoseCount AS NUMERIC(12, 6)) / CAST(stmrt.wAgentCount AS NUMERIC(12, 6))),0) * 100, 0, 1),
			   'D05968',--'rgb(208, 89, 104)',
			   stmrt.wLoseCount,
			   stmrt.wAgentCount,
			   stmrt.wCreditRatioTargetCount,
			   '53B398',--'rgb(83, 179, 152)',
			   ROUND(IIF(stmrt.wActiveCount<>0,(CAST(stmrt.wCreditRatioTargetCount AS NUMERIC(12, 6)) / CAST(stmrt.wActiveCount AS NUMERIC(12, 6))),0) * 100, 0, 1),
			   ROUND(@sOutStandingAmtHKD/ 10000, 0, 1),ROUND(@sOutStandingComm,0, 1),
			   stmrt.wMissAgentCount, ROUND(stmrt.wMissAgentRate * 100, 0, 1), ROUND(stmrt.wMissAgentRollHKD/ 10000, 0, 1), '7266BA',--'rgb(114, 102, 186)',
			   stmrt.wNonMissAgentCount, ROUND(stmrt.wNonMissAgentRate * 100, 0, 1), ROUND(stmrt.wNonMissAgentRollHKD/ 10000, 0, 1),'17B498',--'rgb(23, 180, 152)',
			   ROUND(stmt.wFinalRoleCommAmt,0,1),
			   cna.wNextTarget,
			   CEILING(cna.wNextActiveCount),
			   CEILING(cna.wNextLossCount/2), 
			   ROUND(IIF(cna.wActiveCommRate <> 0,((stmt.wFinalRoleCommAmt - cna.wActiveCommAmt) / cna.wActiveCommRate * cna.wNextActiveCommRate) + cna.wNextActiveCommAmt,0),0,1),cna.wActiveCommRate,
			   ROUND(stmt.wOrgCashRoleCommAmt,0,1), ROUND(ctit.wCommM_Amt_Cur,0,1), ROUND(ctit.wCommM_Amt_Old,0,1),
			   stmrt.wPreLost1Count, stmrt.wPreLost2Count,
			   socac.wYTAAgentCnt,
               (stmrt.wAgentCount - socac.wYTAAgentCnt),
               socac.wCNYAgentCnt,
               (stmrt.wAgentCount - socac.wCNYAgentCnt)
			   --,stmt.wFinalRoleCommAmt,cna.wActiveCommRate,cna.wNextActiveCommRate
		--FROM #sTmpMDCommTran AS stmt
		FROM cteTmpMDCommTranSum stmt 
		INNER JOIN dbo.mUsr AS mu
			ON mu.RowID = stmt.wUsrRID
		--INNER JOIN dbo.mTeam mt ON mt.RowID = stmt.wTeamRID
		INNER JOIN #sTmpTotalCommAmtRate AS sttcar
			ON sttcar.wRole = @sRole
		INNER JOIN #sTmpMDCommRateTran AS stmrt
			ON stmt.wUsrRID = stmrt.wUsrRID
		LEFT JOIN cteNextActive AS cna ON cna.wUsrRID = stmt.wUsrRID
		LEFT JOIN cteRollTranHKD AS crt
			ON crt.wUsrRID = stmt.wUsrRID
		LEFT JOIN cteTmpIOUTran ctit ON ctit.wUsrRid = stmt.wUsrRID
		LEFT JOIN #sYTACNYAgentCnt AS socac ON 1 = 1
		WHERE stmt.wUsrRID = @pUsrRid

		;WITH cteSumCommByWinLossType AS (
			SELECT 
				sr.wUsrRid,
				SUM(CASE WHEN stmtr.wWinLossType = 'W' THEN stmtr.wRollIOUAmtHKD ELSE 0 END) AS wCommM_Win_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'L' THEN stmtr.wRollIOUAmtHKD ELSE 0 END) AS wCommM_Loss_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'W' THEN stmtr.wRollCashAmtHKD ELSE 0 END) AS wCommC_Win_Amt,
				SUM(CASE WHEN stmtr.wWinLossType = 'L' THEN stmtr.wRollCashAmtHKD ELSE 0 END) AS wCommC_Loss_Amt
			FROM #sRtn sr
			INNER JOIN #sTmpMDCommTranRoll stmtr ON sr.wUsrRid = stmtr.wUsrRID
			GROUP BY sr.wUsrRid
		)
		UPDATE rtn SET 
			 rtn.wCommM_Win_Amt = ROUND(csc.wCommM_Win_Amt / 10000, 0, 1),
			 rtn.wCommM_Loss_Amt = ROUND(csc.wCommM_Loss_Amt / 10000, 0, 1),
			 rtn.wCommC_Win_Amt = ROUND(csc.wCommC_Win_Amt / 10000, 0, 1),
			 rtn.wCommC_Loss_Amt = ROUND(csc.wCommC_Loss_Amt / 10000, 0, 1)
		FROM #sRtn rtn
		INNER JOIN cteSumCommByWinLossType csc ON rtn.wUsrRid = csc.wUsrRid


		;with cteTmpMDCommTran AS (
			SELECT stmt.wUsrRID
			FROM #sTmpMDCommTran stmt
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, 
			wApiDetailType, wDetailTitle,
			wColor, wDetailRate, wRollCashComm, wRollIOUComm, 
			wRollCashWinComm, wRollCashLossComm, 
			wRollIOUWinComm, wRollIOULossComm,
			wRollHKDComm, wRollCNYComm,
			wType
		)
		SELECT 'D', stmt.wUsrRID, 'RollType', sttc.wTitle,
				sttc.wColor, 0, ROUND(SUM(stmtr.wRollCashAmtHKD) / 10000, 0, 1), ROUND(SUM(stmtr.wRollIOUAmtHKD) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM((stmtr.wRollCashAmtHKD + stmtr.wRollIOUAmtHKD) * (CASE WHEN stmtr.wCurrCode <> 'CNY' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM((stmtr.wRollCashAmtHKD + stmtr.wRollIOUAmtHKD) * (CASE WHEN stmtr.wCurrCode = 'CNY' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				CAST(sttc.wSorting AS varchar(5))
		FROM cteTmpMDCommTran stmt
		INNER JOIN #sTmpMDCommTranRoll stmtr ON stmt.wUsrRID = stmtr.wUsrRID
		INNER JOIN #sTmpTypeColor sttc ON stmtr.wType = sttc.wType
		WHERE stmt.wUsrRID = @pUsrRid
		GROUP BY stmt.wUsrRID, stmtr.wType, sttc.wTitle, sttc.wColor, sttc.wSorting
		ORDER BY stmt.wUsrRID, sttc.wSorting


		;with cteTmpMDCommTran AS (
			SELECT stmt.wUsrRID
			FROM #sTmpMDCommTran stmt
			WHERE stmt.wUsrRID = @pUsrRid
			GROUP BY stmt.wUsrRID
		)
		INSERT INTO #sRtn
		(
		    wRecordType, wUsrRid, 
			wApiDetailType, wDetailTitle,
			wColor, wDetailRate, wRollCashComm, wRollIOUComm, 
			wRollCashWinComm, wRollCashLossComm, 
			wRollIOUWinComm, wRollIOULossComm, 
			wRollHKDComm, wRollCNYComm,
			wLocation
		)
		SELECT 'D', stmt.wUsrRID, 'Location', sttc.wTitle,
				sttc.wColor, 0, ROUND(SUM(stmtr.wRollCashAmtHKD) / 10000, 0, 1), ROUND(SUM(stmtr.wRollIOUAmtHKD) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollCashAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'W' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM(stmtr.wRollIOUAmtHKD * (CASE WHEN stmtr.wWinLossType = 'L' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				ROUND(SUM((stmtr.wRollCashAmtHKD + stmtr.wRollIOUAmtHKD) * (CASE WHEN stmtr.wCurrCode <> 'CNY' THEN 1 ELSE 0 END)) / 10000, 0, 1), 
				ROUND(SUM((stmtr.wRollCashAmtHKD + stmtr.wRollIOUAmtHKD) * (CASE WHEN stmtr.wCurrCode = 'CNY' THEN 1 ELSE 0 END)) / 10000, 0, 1),
				CAST(sttc.wSorting AS varchar(5))
		FROM cteTmpMDCommTran stmt
		INNER JOIN #sTmpMDCommTranRoll stmtr ON stmt.wUsrRID = stmtr.wUsrRID
		INNER JOIN #sTmpLocationColor sttc ON stmtr.wLocation = sttc.wLocation
		WHERE stmt.wUsrRID = @pUsrRid
		GROUP BY stmt.wUsrRID, stmtr.wLocation, sttc.wTitle, sttc.wColor, sttc.wSorting
		ORDER BY stmt.wUsrRID, sttc.wSorting
		
		;WITH cteRollTypeSUM AS (
			SELECT rtn.wUsrRid, rtn.wApiDetailType, SUM(rtn.wRollCashComm + rtn.wRollIOUComm) AS wRollComm
			FROM #sRtn rtn
			WHERE rtn.wRecordType = 'D'
			GROUP BY rtn.wUsrRid, rtn.wApiDetailType,rtn.wRecordType
		), cteRollRollTypeRate AS (
			SELECT rtn.wUsrRid, rtn.wApiDetailType, rtn.wDetailTitle, ROUND(IIF(crts.wRollComm<>0,(rtn.wRollCashComm + rtn.wRollIOUComm) / crts.wRollComm,0) * 100,0,1) AS wDetailRate
			FROM cteRollTypeSUM crts
			INNER JOIN #sRtn rtn ON rtn.wUsrRid = crts.wUsrRid AND rtn.wApiDetailType = crts.wApiDetailType
			WHERE crts.wRollComm > 0 AND rtn.wRecordType = 'D'
		)
		UPDATE rtn SET 
			rtn.wDetailRate = crt.wDetailRate
		FROM #sRtn rtn
		INNER JOIN cteRollRollTypeRate crt ON rtn.wUsrRid = crt.wUsrRid AND rtn.wDetailTitle = crt.wDetailTitle AND rtn.wApiDetailType = crt.wApiDetailType
		WHERE rtn.wRecordType = 'D'

		--Miss Data Agent List
		INSERT INTO #sRtn
		(
		    wRecordType, wApiDetailType, wUsrRid, wAgentCodeIn, wAgentCode_Display, wAgentCName, wAgentNickName, wMDBossCName, wMDBossNickName, wAccountType,
			wDetailRemark, wTeamName, wTeamRid, wSalesUsrRid, wSalesUsrCName, wMissAgentRollHKD
		)
		SELECT 'D', 'DataMiss', stam.wUsrRID, stam.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName, ma.wNickName, ma2.wCName, ma2.wNickName, mlu.wTitle,
			--CASE WHEN stam.wIsNickName = 'Y' AND stam.wIsNationality = 'Y' THEN N'暱稱 地區' ELSE 
			--	CASE WHEN stam.wIsNickName = 'Y' THEN N'暱稱' ELSE N'地區' END 
			--END
			TRIM(IIF(stam.wIsNickName = 'Y', N'暱稱 ', '') + IIF(stam.wIsNationality = 'Y', N'地區 ', '') + IIF(stam.wIsMDCompInfo = 'Y', N'業務背景 ', '') + IIF(stam.wIsMDLoyaltyRating = 'Y', N'評級定義 ', ''))
			,
			mt.wName, stam.wTeamRID, stam.wUsrRID, mu.wCName, ROUND(stam.wRollAmtHKD/ 10000, 0, 1)
		FROM #sTmpAgentMiss AS stam 
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = stam.wAgentCodeIn
		INNER JOIN dbo.mTeam AS mt ON stam.wTeamRID = mt.RowId
		INNER JOIN dbo.mUsr AS mu ON stam.wUsrRID = mu.RowID
		LEFT JOIN dbo.mAgent AS ma2
        ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
			AND ma2.wAuthIdentity = 'MDBOSS'
			AND ma2.wType = 'AUTH'
			AND ma2.wStatus = 'A'
		LEFT JOIN dbo.mLookUp AS mlu
        ON mlu.wCode = ma.wAccountType
            AND mlu.wType = 'AGENT_ACCT_TYPE'

		INSERT INTO #sRtn
		(
			 wRecordType, wApiDetailType, wAgentCodeIn, wAgentCode_Display, wAgentCName, wAgentNickName,
			 wMarkerAmt,wMarkerAmtHKD, wOutStandingAmt, wOutStandingAmtHKD, wOutStandingComm,wRefNo, wStatus, wCurrCode, wCurDateTime, wUpdDt, wIsCurMthIOU, wIsCurMthRTN
		)
		SELECT 'D', 'Marker', saaml.wAgentCodeIn, saaml.wAgentCode_Display, saaml.wAgentCName, saaml.wAgentNickName,
			ROUND(saaml.wAmount/ 10000, 0, 1),ROUND(saaml.wAmountHKD/ 10000, 0, 1), 
			ROUND(saaml.wOutStandingAmt/ 10000, 0, 1),ROUND(saaml.wOutStandingAmtHKD/ 10000, 0, 1), saaml.wOutStandingComm, saaml.wRefNo, saaml.wStatus, saaml.wCurrCode, saaml.wCheckOutDateTime, saaml.wLatestReturnDateTime,
			saaml.wIsCurMthIOU, saaml.wIsCurMthRTN
		FROM #sAgentAPIMarkerLst AS saaml

		--DECLARE @sHistStartDate DATETIME2(7), @sHistEndDate DATETIME2(7), @sHistSettleMarkerAmt NUMERIC(22,4), @sHistOutStandingAmt NUMERIC(22,4), @sHistMarkerAmtHKD NUMERIC(22,4)
		;WITH cteIOUSum AS (
			SELECT eit.wAgentCodeIn, MIN(eit.wCurDateTime) AS wStartDate, MAX(eit.wCurDateTime) AS wEndDate, 
			SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD, SUM(eit.wTotSetAmt * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wSettleMarkerAmt
			FROM #sAgentList AS sal
			INNER JOIN dbo.eIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			GROUP BY eit.wAgentCodeIn
			UNION
			SELECT eit.wAgentCodeIn, MIN(eit.wCurDateTime) AS wStartDate, MAX(eit.wCurDateTime) AS wEndDate, 
			SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD, 
			SUM(eit.wTotSetAmt * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wSettleMarkerAmt
			FROM #sAgentList AS sal
			INNER JOIN dbo.eSpecialIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			WHERE eit.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY')
			GROUP BY eit.wAgentCodeIn
		)
		INSERT INTO #sRtn
		(
			 wRecordType, wApiDetailType, wStartDate, wEndDate, wSettleMarkerAmt, wOutStandingAmt, wMarkerAmtHKD
		)
		SELECT 'D', 'MRatio', MIN(cis.wStartDate), MAX(cis.wEndDate), SUM(cis.wSettleMarkerAmt) / 10000, SUM(cis.wMarkerAmtHKD -cis.wSettleMarkerAmt) / 10000, SUM(cis.wMarkerAmtHKD) / 10000
		FROM cteIOUSum cis;

		PRINT '2.1'
		PRINT dbo.fnUTC8Now()

		;WITH cteIOUSum AS (
			SELECT eit.wAgentCodeIn,
			SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD,
			msp.wYear
			FROM #sAgentList AS sal
			INNER JOIN dbo.eIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
			LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			GROUP BY eit.wAgentCodeIn, msp.wYear
			UNION
			SELECT eit.wAgentCodeIn,
			SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD,
			msp.wYear
			FROM #sAgentList AS sal
			INNER JOIN dbo.eSpecialIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
			LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			WHERE eit.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY')
			GROUP BY eit.wAgentCodeIn, msp.wYear
		)
		SELECT * INTO #sIOUSum FROM cteIOUSum;

		;WITH cteTotalIOUSum AS (
			SELECT cis.wYear,
				   SUM(cis.wMarkerAmtHKD)    AS wMarkerAmtHKD
			FROM #sTmpGrpLevelList AS stgll
			INNER JOIN #sIOUSum AS cis ON cis.wAgentCodeIn = stgll.wAgentCodeIn
			GROUP BY cis.wYear
		)
		INSERT INTO #sRtn
		(
			wRecordType, wApiDetailType, wDetailTitle, wOutStandingComm, wOutStandingAmtHKD, wMarkerAmtHKD
		)
		SELECT 'D', 'IOUSumYear', msp.wYear, ROUND(SUM(saaml.wOutStandingComm), 0, 1), ROUND(SUM(saaml.wOutStandingAmtHKD) / 10000, 0, 1), ROUND(MAX(tis.wMarkerAmtHKD) / 10000, 0, 1)
		FROM #sAgentAPIMarkerLst AS saaml
		INNER JOIN dbo.mSettlePeriod AS msp ON saaml.wCheckOutDateTime >= msp.wStartDateTime AND saaml.wCheckOutDateTime <= msp.wEndDateTime AND msp.wCompNo = 95
		LEFT JOIN cteTotalIOUSum AS tis ON tis.wYear = msp.wYear
		GROUP BY msp.wYear;

		PRINT '2.2'
		PRINT dbo.fnUTC8Now()

		;WITH cteIOUSum AS (
			--SELECT eit.wAgentCodeIn,
			--SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD
			--FROM #sAgentList AS sal
			--INNER JOIN dbo.eIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			--LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
			--LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			--WHERE msp.wYear = LEFT(@pYearMth, 4)
			--GROUP BY eit.wAgentCodeIn
			--UNION
			--SELECT eit.wAgentCodeIn,
			--SUM(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1/scr.wFxRate) ELSE eit.wFxRate END)) AS wMarkerAmtHKD
			--FROM #sAgentList AS sal
			--INNER JOIN dbo.eSpecialIOUTran AS eit ON sal.wAgentCodeIn = eit.wAgentCodeIn AND RIGHT(eit.wTranType, 1) = 'O'
			--LEFT JOIN dbo.mSettlePeriod AS msp ON ISNULL(eit.wCheckOutDateTime, eit.wCurDateTime) BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
			--LEFT JOIN #sCurrRate scr ON eit.wCurrCode = scr.wToCurrCode
			--WHERE eit.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY')
			--AND msp.wYear = LEFT(@pYearMth, 4)
			--GROUP BY eit.wAgentCodeIn
			SELECT sis.wAgentCodeIn,
                   sis.wMarkerAmtHKD,
                   sis.wYear 
			FROM #sIOUSum AS sis
			WHERE sis.wYear = LEFT(@pYearMth, 4)
		),
		cteTotalIOUSum AS (
			SELECT stgll.wLvlAgentCodeIn,
				   SUM(cis.wMarkerAmtHKD)    AS wMarkerAmtHKD
			FROM #sTmpGrpLevelList AS stgll
			INNER JOIN cteIOUSum AS cis ON cis.wAgentCodeIn = stgll.wAgentCodeIn
			GROUP BY stgll.wLvlAgentCodeIn
		),
		cteOutstandingIOU AS (
			SELECT * FROM #sAgentAPIMarkerLst AS saaml
			LEFT JOIN dbo.mSettlePeriod AS msp ON saaml.wCheckOutDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
			WHERE msp.wYear = LEFT(@pYearMth, 4)
		)
		INSERT INTO #sRtn
		(
			wRecordType, wApiDetailType, wAgentCodeIn, wAgentCode_Display, wAgentCName, wAgentNickName, wOutStandingAmtHKD, wOutStandingComm, wMarkerAmtHKD
		)
		SELECT 'D', 'IOUByAgent',
			   stgll.wLvlAgentCodeIn,
			   ma.wAgentCode_Display,
			   ma.wCName,
			   ma.wNickName,
			   ROUND(ISNULL(SUM(saaml.wOutStandingAmtHKD), 0) / 10000, 0, 1) AS wOutStandingAmtHKD,
			   ROUND(ISNULL(SUM(saaml.wOutStandingComm), 0), 0, 1)           AS wOutStandingComm,
			   ROUND(ISNULL(MAX(cis.wMarkerAmtHKD), 0) / 10000, 0, 1)        AS wMarkerAmtHKD
		FROM #sTmpGrpLevelList        AS stgll
		INNER JOIN dbo.mAgent AS ma 
			ON ma.wAgentCodeIn = stgll.wLvlAgentCodeIn
		LEFT JOIN cteOutstandingIOU AS saaml
			ON stgll.wAgentCodeIn = saaml.wAgentCodeIn
		LEFT JOIN cteTotalIOUSum      AS cis
			ON cis.wLvlAgentCodeIn = stgll.wLvlAgentCodeIn
		GROUP BY stgll.wLvlAgentCodeIn,
                 ma.wAgentCode_Display,
                 ma.wCName,
                 ma.wNickName;

		DROP TABLE #sIOUSum;
		PRINT '2.3'
		PRINT dbo.fnUTC8Now()

		SELECT tart.wLvlAgentCodeIn,
           SUM(IIF(tart.wCurrCode = 'CNY', tart.wRollCashAmtHKD + tart.wRollIOUAmtHKD, 0))  AS wCNYRollingAmt,
           SUM(IIF(tart.wCurrCode <> 'CNY', tart.wRollCashAmtHKD + tart.wRollIOUAmtHKD, 0)) AS wNonCNYRollingAmt,
           SUM(IIF(tart.wType = 'Y', tart.wRollCashAmtHKD + tart.wRollIOUAmtHKD, 0))        AS wYTARollingAmt,
           SUM(IIF(tart.wType <> 'Y', tart.wRollCashAmtHKD + tart.wRollIOUAmtHKD, 0))       AS wNonYTARollingAmt
		INTO #sTmpOptCNYRolling
		FROM #sTmpAgentRollTran AS tart
		GROUP BY tart.wLvlAgentCodeIn;

		WITH cteAgentInOutPeriod AS
		(
			SELECT maiop.wAgentCodeIn,
				   ISNULL(SUM(maiop.wInDateCount), 0)  AS wInDays,
				   ISNULL(SUM(maiop.wInCount), 0)      AS wInCount,
				   ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
				   ISNULL(SUM(maiop.wOutCount), 0)     AS wOutCount
			FROM dbo.mAgentInOutPeriod AS maiop
			WHERE maiop.wType = 'A'
			GROUP BY maiop.wAgentCodeIn
		),
			 cteAgentFollow AS
		(
			SELECT ROW_NUMBER() OVER (PARTITION BY stafl.wAgentCodeIn ORDER BY mu.wUsrId) AS RN,
				   stafl.wTeamRID,
				   stafl.wUsrRiD,
				   mt.wName,
				   mu.wCName,
				   stafl.wAgentCodeIn
			FROM #sTmpAgentFollow AS stafl
			INNER JOIN dbo.mTeam  AS mt
				ON mt.RowId = stafl.wTeamRID
			INNER JOIN dbo.mUsr   AS mu
				ON mu.RowID = stafl.wUsrRiD
			WHERE stafl.wIsFollow = 'Y'
		)
		INSERT INTO #sRtn
		(
			wRecordType,
			wApiDetailType,
			wAgentCodeIn,
			wAgentCode_Display,
			wAgentCName,
			wAgentNickName,
			wMDBossCName,
			wMDBossNickName,
			wAccountType,
			wStayArea,
			wLanguage,
			wFollowTeam,
			wFollowMember,
			wActivePeriodInDays,
			wLatestCompCName,
			wLatestInDateTime,
			wIsBossSpecial,
			wCNYRollingAmt,
			wNonCNYRollingAmt,
			wCNYRollingRatio,
			wIsCNYRolling,
			wYTARollingAmt,
			wNonYTARollingAmt,
			wYTARollingRatio,
			wIsYTARolling
		)
		SELECT 'D',
			   'YTACNYLst',
			   stal.wAgentCodeIn,
			   ma.wAgentCode_Display,
			   ma.wCName,
			   ma.wNickName,
			   ISNULL(ma2.wCName, ''),
			   ISNULL(ma2.wNickName, ''),
			   mlu.wTitle,
			   ISNULL(mc.wCName, '') + ISNULL(mcd.wCName, '') + ISNULL(mcd.wCSuffix, '') + ISNULL(mcd2.wCName, '') + ISNULL(mcd2.wCSuffix, '') + ISNULL(mcd3.wCName, '') + ISNULL(mcd3.wCSuffix, ''),
			   ISNULL(mal.wCName, ''),
			   ISNULL(caf.wName, ''),
			   ISNULL(caf.wCName, ''),
			   (CASE WHEN iop.wOutCount <> 0 THEN iop.wOutDays / iop.wOutCount ELSE 0 END),
			   IIF(crt.wIsForeign = 'Y', N'海外', ISNULL(mc2.wCName, '')),
			   crt.wDate,
			   ISNULL(mai.wValue, 'N'),
			   ROUND(ISNULL(stocr.wCNYRollingAmt, 0) / 10000, 0, 1),
			   ROUND(ISNULL(stocr.wNonCNYRollingAmt, 0) / 10000, 0, 1),
			   ROUND(IIF(ISNULL(stocr.wCNYRollingAmt, 0) + ISNULL(stocr.wNonCNYRollingAmt, 0) = 0, 0, ISNULL(stocr.wCNYRollingAmt, 0) / (ISNULL(stocr.wCNYRollingAmt, 0) + ISNULL(stocr.wNonCNYRollingAmt, 0))) * 100, 0, 1),
			   IIF(ISNULL(stocr.wCNYRollingAmt, 0) <> 0, 'Y', 'N'),
			   ROUND(ISNULL(stocr.wYTARollingAmt, 0) / 10000, 0, 1),
			   ROUND(ISNULL(stocr.wNonYTARollingAmt, 0) / 10000, 0, 1),
			   ROUND(IIF(ISNULL(stocr.wYTARollingAmt, 0) + ISNULL(stocr.wNonYTARollingAmt, 0) = 0, 0, ISNULL(stocr.wYTARollingAmt, 0) / (ISNULL(stocr.wYTARollingAmt, 0) + ISNULL(stocr.wNonYTARollingAmt, 0))) * 100, 0, 1),
			   IIF(ISNULL(stocr.wYTARollingAmt, 0) <> 0, 'Y', 'N')
		FROM #sTmpAgentList           AS stal
		INNER JOIN dbo.mAgent         AS ma
			ON ma.wAgentCodeIn = stal.wAgentCodeIn
		INNER JOIN dbo.mAgentExt      AS mae
			ON mae.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mAgentIdentity  AS mai
			ON mai.wAgentCodeIn = ma.wAgentCodeIn
			   AND mai.wType = 'BOSS_SPECIAL'
			   AND mai.wValue = 'Y'
		LEFT JOIN #sLastRolling       AS crt
			ON crt.wLvlAgentCodeIn = ma.wAgentCodeIn
			   AND crt.RN = 1
		LEFT JOIN dbo.mAgent          AS ma2
			ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
			   AND ma2.wAuthIdentity = 'MDBOSS'
			   AND ma2.wType = 'AUTH'
			   AND ma2.wStatus = 'A'
		LEFT JOIN cteAgentFollow      AS caf
			ON caf.wAgentCodeIn = ma.wAgentCodeIn
			   AND caf.RN = 1
		LEFT JOIN cteAgentInOutPeriod AS iop
			ON iop.wAgentCodeIn = ma.wAgentCodeIn
		LEFT JOIN dbo.mLookUp         AS mlu
			ON mlu.wCode = ma.wAccountType
			   AND mlu.wType = 'AGENT_ACCT_TYPE'
		LEFT JOIN dbo.mCountry        AS mc
			ON mc.wCountryCode = ma.wNationality
		LEFT JOIN dbo.mCountryDtl     AS mcd
			ON mcd.wCountryDtlCode = mae.wProvinceCode
		LEFT JOIN dbo.mCountryDtl     AS mcd2
			ON mcd2.wCountryDtlCode = mae.wCityCode
		LEFT JOIN dbo.mCountryDtl     AS mcd3
			ON mcd3.wCountryDtlCode = mae.wCountyCode
		LEFT JOIN dbo.mAgentLang      AS mal
			ON mal.wLangCode = ma.wLang1
		LEFT JOIN dbo.mCompany        AS mc2
			ON mc2.wCompNo = crt.wCompNo
		LEFT JOIN #sTmpOptCNYRolling  AS stocr
			ON stocr.wLvlAgentCodeIn = stal.wAgentCodeIn;
	END
	ELSE IF @pOutputType = 'KPIMDCOMMISSIONDTLRPT' OR @pOutputType = 'KPIMDCOMMISSIONDTLRPT_OP' OR @pOutputType = 'KPIMDCOMMISSIONSUMMARYRPT' BEGIN

		;WITH cteMemberUsrLst AS (
			SELECT staf.wUsrRiD, staf.wTeamRID
			FROM #sTmpAgentFollow staf
			GROUP BY staf.wUsrRiD, staf.wTeamRID
		)
		INSERT INTO #sRtn
	    (
	        wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
	    	wRollCashComm, wRollIOUComm, 
	    	wTotalSettleMCommRate, wReturnIOUCommAmt, 
			wActiveCommRate, wFinalCashCommAmt, 
			wFinalIOUCommAmt, 
			wFinalRoleCommAmt,
			wActiveCommAmt,
			wActiveRate
	    )
		SELECT cmul.wUsrRiD, mu.wUsrId, mu.wCName,cmul.wUsrRiD, mu.wUsrId, mu.wCName, mt.wName, cmul.wTeamRID, 'MEMBER', erms.wCommRate,
			IIF(@pOutputType  IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),stmt.wOrgCashCommAmt,0), IIF(@pOutputType  IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),stmt.wOrgIOUCommAmt,stmt.wOp_OrgIOUCommAmt),
			ISNULL(stmrt.wReturnMCommRate,0), IIF(@pOutputType  IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),stmt.wReturnIOUCommAmt,stmt.wOp_ReturnIOUCommAmt), 
			stmrtbt.wActiveCommRate, IIF(@pOutputType  IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),stmt.wFinalCashCommAmt,0), IIF(@pOutputType  IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),stmt.wFinalIOUCommAmt,stmt.wOp_FinalIOUCommAmt), 
			IIF(@pOutputType IN ('KPIMDCOMMISSIONDTLRPT','KPIMDCOMMISSIONSUMMARYRPT'),ROUND((stmt.wFinalCashCommAmt + stmt.wFinalIOUCommAmt + stmrtbt.wActiveCommAmt) * erms.wCommRate, 4 ,1),ROUND(stmt.wOp_FinalIOUCommAmt * erms.wCommRate, 4 ,1)),
			stmrtbt.wActiveCommAmt, stmrt.wActiveRate
		FROM cteMemberUsrLst cmul
		INNER JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = cmul.wUsrRiD
		INNER JOIN #sTmpMDCommRateTran stmrt ON stmt.wUsrRID = stmrt.wUsrRID
		INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = stmt.wUsrRID AND stmrtbt.wTeamRID = stmt.wTeamRID
		INNER JOIN dbo.mUsr mu ON mu.RowID = cmul.wUsrRiD
		INNER JOIN dbo.mTeam mt ON mt.RowId = cmul.wTeamRID
		INNER JOIN dbo.eReturnMCommSet erms ON /*erms.wGroupID = mt.wGroupID AND*/ erms.wYearMth = @pYearMth AND erms.wKPIType = 'RollComm_MD' AND erms.wRole = 'MEMBER' AND erms.wStatus = 'A' AND erms.wTeamRid = cmul.wTeamRID

		IF @pOutputType = 'KPIMDCOMMISSIONDTLRPT' OR @pOutputType = 'KPIMDCOMMISSIONDTLRPT_OP' BEGIN
			INSERT INTO #sRtn
			(
			    wUsrRid, wUsrID, wUsrCName, wSalesUsrRid, wSalesUsrID, wSalesUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
				wRollCashComm, wRollIOUComm, 
				wTotalSettleMCommRate, wReturnIOUCommAmt, 
				wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, 
				wFinalRoleCommAmt,
				wActiveCommAmt,
				wActiveRate
			)
			SELECT mu.RowID, mu.wUsrId, mu.wCName,mu2.RowID, mu2.wUsrId, mu2.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate,
				IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',SUM(stmt.wOrgCashCommAmt),0), IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',SUM(stmt.wOrgIOUCommAmt),SUM(stmt.wOp_OrgIOUCommAmt)),
				100, IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',SUM(stmt.wReturnIOUCommAmt),SUM(stmt.wOp_ReturnIOUCommAmt)), 
				stmrtbt.wActiveCommRate, IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',SUM(stmt.wFinalCashCommAmt),0), IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',SUM(stmt.wFinalIOUCommAmt),SUM(stmt.wOp_FinalIOUCommAmt)), 
				IIF(@pOutputType = 'KPIMDCOMMISSIONDTLRPT',ROUND((SUM(stmt.wOrgCashCommAmt + stmt.wReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100) + stmrtbt.wActiveCommAmt) * strcr.wCommRate,4,1),
				ROUND((SUM(stmt.wOp_ReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100)) * strcr.wCommRate,4,1)),
				stmrtbt.wActiveCommAmt, stmrt.wActiveRate
			FROM #sTeamStructure sts
			INNER JOIN dbo.mUsr mu ON mu.RowID = sts.wLeaderUsrRID
			INNER JOIN dbo.mUsr mu2 ON mu2.RowID = sts.wMemberUsrRID
			INNER JOIN dbo.mTeam mt ON mt.RowId = sts.wTeamRID
			INNER JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sts.wLeaderUsrRID
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			INNER JOIN #sTeamRoleCommRate strcr ON sts.wTeamRID = strcr.wTeamRID AND strcr.wRole = sts.wLeaderRole
			LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sts.wMemberUsrRID AND sts.wTeamRID = stmt.wTeamRID
			GROUP BY mu.RowID, mu.wUsrId, mu.wCName,mu2.RowID, mu2.wUsrId, mu2.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate, stmrtbt.wActiveCommRate, stmrtbt.wActiveCommAmt, stmrt.wActiveRate
		END
		ELSE BEGIN
			INSERT INTO #sRtn
			(
			    wUsrRid, wUsrID, wUsrCName, wTeamName, wTeamRid, wRole, wRoleCommRate,
				wRollCashComm, wRollIOUComm, 
				wTotalSettleMCommRate, wReturnIOUCommAmt, wActiveCommRate, wFinalCashCommAmt, wFinalIOUCommAmt, wFinalRoleCommAmt
			)
			SELECT mu.RowID, mu.wUsrId, mu.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate,
				SUM(stmt.wOrgCashCommAmt), SUM(stmt.wOrgIOUCommAmt),
				0, SUM(stmt.wReturnIOUCommAmt), 0, SUM(stmt.wFinalCashCommAmt), SUM(stmt.wFinalIOUCommAmt), 
				ROUND((SUM(stmt.wOrgCashCommAmt + stmt.wReturnIOUCommAmt) * (stmrtbt.wActiveCommRate / 100) + stmrtbt.wActiveCommAmt) * strcr.wCommRate,4,1)
			FROM #sTeamStructure sts
			INNER JOIN dbo.mUsr mu ON mu.RowID = sts.wLeaderUsrRID
			INNER JOIN dbo.mTeam mt ON mt.RowId = sts.wTeamRID
			INNER JOIN #sTmpMDCommRateTran stmrt ON stmrt.wUsrRID = sts.wMemberUsrRID
			INNER JOIN #sTeamRoleCommRate strcr ON sts.wTeamRID = strcr.wTeamRID AND strcr.wRole = sts.wLeaderRole
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			LEFT JOIN #sTmpMDCommTran stmt ON stmt.wUsrRID = sts.wMemberUsrRID
			GROUP BY mu.RowID, mu.wUsrId, mu.wCName, mt.wName, sts.wTeamRID, sts.wLeaderRole, strcr.wCommRate, stmrtbt.wActiveCommRate, stmrtbt.wActiveCommAmt
		END

	END
	ELSE IF @pOutputType = 'KPIMDMARKERDTLRPT' OR @pOutputType = 'KPIMDMARKERDTLRPT_OP' BEGIN

			

		;WITH tmpIouTran AS(
			SELECT ci.wRefNo
				FROM #sTmpIOUTran ci 
				GROUP BY ci.wRefNo	 	  
		),cteIOUTran AS ( 	
			SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'IOU' AS wMType, ei.wRefNo, 
	    			--(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.RowID ELSE 0 END) AS wRefRID,
					ei.RowID,
	    			ei.wCurrCode, 
	    			(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    			(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    			(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    			(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    			0 wOrgCommAmt,
	    	        'N'  wIsCurMthIOU,
					'N' wIsCurMthSettle,
					ei.wLastSettleDate,
					'' wType,
					ei.wTranType,
					'' wOperateRefNo,
					0 wOpRollAmtHKD, --wOpRollAmtHKD
					CASE WHEN stam.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END  wIsMiss
	    		FROM #sAgentList AS sal
				INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn
	    		INNER JOIN dbo.eIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
				INNER JOIN Rollsmary.dbo.mAgentIOU maiou ON maiou.wRefNo=ei.wRefNo
				LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
				left JOIN tmpIouTran tmpiout ON tmpiout.wRefNo=maiou.wRefNo	 
	    		LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode				 				
				LEFT  JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = stgll.wLvlAgentCodeIn	 
	    		WHERE ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY') 
				AND ei.wCurDateTime < @sCurMonthEndDateTime	   			  			 
				AND sei.wRefNo IS NULL AND maiou.wOutstanding>0 AND tmpiout.wRefNo IS NULL
				AND RIGHT(ei.wTranType, 1) ='O'
			UNION ALL
			SELECT sal.wAgentCodeIn, stgll.wUsrRiD, 'SIOU' AS wMType, ei.wRefNo, 
	    		ei.RowID,
	    		ei.wCurrCode, 
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN ei.wAmount ELSE 0 END) AS wAmount,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'O' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wAmountHKD,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN ei.wAmount ELSE 0 END) AS wTotSetAmt,
	    		(CASE WHEN RIGHT(ei.wTranType, 1) = 'R' THEN (ei.wAmount * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ei.wFxRate END)) ELSE 0 END) AS wTotSetAmtHKD,
	    		0 wOrgCommAmt,
	    		'N' wIsCurMthIOU,
				'N' wIsCurMthSettle,
				ei.wLastSettleDate,
				ei.wType,
				ei.wTranType,
				ei.wOperateRefNo,
				0 wOpRollAmtHKD,
			    CASE WHEN stam.wAgentCodeIn IS NULL THEN 'N' ELSE 'Y' END  wIsMiss 
	    	FROM #sAgentList AS sal
	    	INNER JOIN #sTmpGrpLevelList stgll ON stgll.wAgentCodeIn = sal.wAgentCodeIn		
	    	INNER JOIN dbo.eSpecialIOUTran ei ON ei.wAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN Rollsmary.dbo.mAgentIOU maiou ON maiou.wRefNo=ei.wRefNo
			LEFT JOIN #sExcludedIOU AS sei ON sei.wRefNo = ei.wRefNo
			left JOIN tmpIouTran tmpiout ON tmpiout.wRefNo=maiou.wRefNo	 
	    	LEFT JOIN #sCurrRate scr ON ei.wCurrCode = scr.wToCurrCode	   			
			LEFT  JOIN #sTmpAgentMiss AS stam ON stam.wAgentCodeIn = stgll.wLvlAgentCodeIn	 
	    	WHERE ei.wCurDateTime < @sCurMonthEndDateTime	
	    	AND ei.wTranType NOT IN ('CWR','TSO','TSR')  --CWO 營運公司下數 客人未取 當已經還單
			AND (ei.wRollSource NOT IN ('CAPITAL','CAPITAL_M','CREDIT','HOLD_COMM','MTHINT_M','HOLD_STORE','MTHINT','TIMELY') OR ei.wType = 'Y')  --營運
			AND sei.wRefNo IS NULL	 
			AND maiou.wOutstanding>0	
			AND tmpiout.wRefNo IS NULL											 
			AND RIGHT(ei.wTranType, 1) ='O'
		),cteUsrTeam AS (
				SELECT staf.wUsrRiD, MIN(staf.wTeamRID) AS wTeamRID FROM #sTmpAgentFollow AS staf
				GROUP BY staf.wUsrRiD
		),cteIOUTranGetComm AS(
			--舊單 找出舊單的價值
			SELECT sti.wAgentCodeIn,
				   sti.wUsrRiD,
				   sti.wMType,
				   sti.wRefNo,
				   sti.RowID wRefRID,
				   sti.wCurrCode,
				   ISNULL(ei.wAmount, esi.wAmount) wAmount,
				   ISNULL(ei.wAmount, esi.wAmount) * (CASE WHEN ei.wRateType = 'D' THEN (1/scr.wFxRate) ELSE ISNULL(ei.wFxRate,esi.wFxRate) END) wAmountHKD,
				   sti.wTotSetAmt,
				   sti.wTotSetAmtHKD,
				   (ISNULL(ema.wOrgCommAmt,0) * stmcrt.wReturnMCommRate / 100) * (CASE WHEN ema.wYear + ema.wMonth < '201901' AND @pYearMth > '201812' THEN ISNULL(stmca.wRate,1) ELSE 1 END) wOrgCommAmt,
				   sti.wIsCurMthIOU,
				   sti.wIsCurMthSettle,
				   sti.wLastSettleDate,
				   sti.wType,
				   sti.wTranType,
				   sti.wOperateRefNo,
				   sti.wOpRollAmtHKD,
				   sti.wIsMiss
			FROM cteIOUTran sti
			LEFT JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = sti.wUsrRid
	   		LEFT JOIN dbo.eMDIOUCommAmt ema ON ema.wRefNo = sti.wRefNo AND ema.wMType = sti.wMType AND ema.wIsCurMthIOU = 'Y'
	   		LEFT JOIN dbo.eIOUTran ei ON RIGHT(ei.wTranType, 1) = 'O' AND ei.wRefNo = sti.wRefNo
	   		LEFT JOIN dbo.eSpecialIOUTran esi ON RIGHT(esi.wTranType, 1) = 'O' AND esi.wRefNo = sti.wRefNo
	   		LEFT JOIN #sCurrRate scr ON sti.wCurrCode = scr.wToCurrCode
			LEFT JOIN cteUsrTeam cut ON cut.wUsrRiD = sti.wUsrRid
			LEFT JOIN dbo.mTeam AS mt ON mt.RowId = cut.wTeamRID
			LEFT JOIN #sTmpMCommAdj AS stmca ON stmca.wTeamName = mt.wName
			WHERE  sti.wIsMiss <> 'Y'	
			UNION ALL 
			SELECT sti.wAgentCodeIn,
				   sti.wUsrRiD,
				   sti.wMType,
				   sti.wRefNo,
				   sti.RowID wRefRID,
				   sti.wCurrCode,
				   sti.wAmount,
				   sti.wAmountHKD,
				   sti.wTotSetAmt,
				   sti.wTotSetAmtHKD,
				   sti.wOrgCommAmt,
				   sti.wIsCurMthIOU,
				   sti.wIsCurMthSettle,
				   sti.wLastSettleDate,
				   sti.wType,
				   sti.wTranType,
				   sti.wOperateRefNo,
				   sti.wOpRollAmtHKD,
				   sti.wIsMiss
			FROM cteIOUTran sti
			WHERE  sti.wIsMiss='Y'
			UNION ALL
            	 SELECT ci.wAgentCodeIn,
                         ci.wUsrRid,
                         ci.wMType,
                         ci.wRefNo,
                         ci.wRefRID,
                         ci.wCurrCode,
                         ci.wAmount,
                         ci.wAmountHKD,
                         ci.wTotSetAmt,
                         ci.wTotSetAmtHKD,
                         ci.wOrgCommAmt,
                         ci.wIsCurMthIOU,
                         ci.wIsCurMthSettle,
                         ci.wLastSettleDate,
                         ci.wType,
                         ci.wTranType,
                         ci.wOperateRefNo,
                         ci.wOpRollAmtHKD,
                         ci.wIsMiss	FROM  #sTmpIOUTran ci 		   
		)
		INSERT INTO #sTmpOutstandingIOUTran
		(
		    wAgentCodeIn,
		    wUsrRid,
		    wMType,
		    wRefNo,
		    wRefRID,
		    wCurrCode,
		    wAmount,
		    wAmountHKD,
		    wTotSetAmt,
		    wTotSetAmtHKD,
		    wOrgCommAmt,
		    wIsCurMthIOU,
		    wIsCurMthSettle,
		    wLastSettleDate,
		    wType,
		    wTranType,
		    wOperateRefNo,
		    wOpRollAmtHKD,
		    wIsMiss
		)
		  SELECT cte.wAgentCodeIn,
                 cte.wUsrRiD,
                 cte.wMType,
                 cte.wRefNo,
                 cte.wRefRID,
                 cte.wCurrCode,
                 cte.wAmount,
                 cte.wAmountHKD,
                 cte.wTotSetAmt,
                 cte.wTotSetAmtHKD,
                 cte.wOrgCommAmt,
                 cte.wIsCurMthIOU,
                 cte.wIsCurMthSettle,
                 cte.wLastSettleDate,
                 cte.wType,
                 cte.wTranType,
                 cte.wOperateRefNo,
                 cte.wOpRollAmtHKD,
                 cte.wIsMiss FROM cteIOUTranGetComm	cte

		;WITH cteIOURefNo AS (
			SELECT ci.wRefNo
			FROM #sTmpOutstandingIOUTran ci 
			GROUP BY ci.wRefNo
		),cteIOUReturnSum AS (
				SELECT ci.wRefNo, SUM(ISNULL(ei.wAmount,esi.wAmount)) AS wTotSetAmt
				FROM cteIOURefNo ci
				LEFT JOIN dbo.eIOUTran ei ON ei.wRefNo = ci.wRefNo AND RIGHT(ei.wTranType, 1) = 'R' AND ei.wCurDateTime <= @sCurMonthEndDateTime
	    		LEFT JOIN dbo.eSpecialIOUTran esi ON esi.wRefNo = ci.wRefNo AND RIGHT(esi.wTranType, 1) = 'R' AND esi.wCurDateTime <= @sCurMonthEndDateTime
				GROUP BY ci.wRefNo
			),cteOrgIOU AS (
				SELECT ci.wRefNo, MAX(ISNULL(ci.wAmount,0)) - MAX(ISNULL(ei.wTotSetAmt, 0)) AS wOutStandingAmt
				FROM #sTmpOutstandingIOUTran ci
				LEFT JOIN cteIOUReturnSum ei ON ei.wRefNo = ci.wRefNo
				GROUP BY ci.wRefNo
			), cteData AS
			(
				SELECT stit.wAgentCodeIn,
					   stit.wUsrRid,
					   stit.wMType,
					   stit.wRefNo,
					   stit.wRefRID,
					   stit.wCurrCode,
					   stit.wAmount,
					   stit.wAmountHKD,
					   stit.wTotSetAmt,
					   stit.wTotSetAmtHKD,
					   stit.wOrgCommAmt,
					   IIF(stit.wIsCurMthSettle = 'Y', stit.wOrgCommAmt, 0) AS wReturnIOUCommAmt,
					   --stit.wOrgCommAmt AS wReturnIOUCommAmt,
					   stit.wIsCurMthIOU,
					   stmcrt.wReturnMCommRate,
					   stit.wType,
					   stit.wOpRollAmtHKD,
					   stit.wIsMiss,
					   coi.wOutStandingAmt
				FROM #sTmpOutstandingIOUTran AS stit
				INNER JOIN #sTmpMDCommRateTran AS stmcrt ON stmcrt.wUsrRID = stit.wUsrRid
				LEFT JOIN cteOrgIOU coi ON coi.wRefNo = stit.wRefNo 
			),
			cteTmpResult AS
			(
				SELECT d.wUsrRid,
					   --sts.wTeamRID,
					   d.wAgentCodeIn,
					   MAX(eit.wCurDateTime) AS wCheckOutDateTime,
					   msp.wYear + msp.wMonth AS wYearMth,
					   eit.wRefNo,
					   CAST(MAX(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)) AS NUMERIC(22, 4)) AS wAmountHKD,
					   --CAST(MAX((eit.wAmount - eit.wTotSetAmt) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD,
					   MAX(ISNULL(d.wOrgCommAmt, 0)) AS wOrgCommAmt,
					   SUM(IIF(d.wIsCurMthIOU = 'N', d.wTotSetAmtHKD, 0)) AS wCurMthSetAmtHKD,
					   MAX(d.wReturnMCommRate) AS wReturnMCommRate,
					   MAX(d.wReturnIOUCommAmt) AS wReturnIOUCommAmt,
					   d.wType,
					   MAX(d.wOpRollAmtHKD) AS wOpRollAmtHKD,
					   MAX(d.wIsMiss) AS wIsMiss,
					   CAST(MAX(ISNULL(d.wOutStandingAmt,(eit.wAmount - eit.wTotSetAmt)) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					        						  ) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD
				FROM cteData AS d
				INNER JOIN dbo.eIOUTran AS eit
					ON d.wRefNo = eit.wRefNo
				INNER JOIN dbo.mSettlePeriod AS msp
					ON eit.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
				--LEFT JOIN #sTeamStructure AS sts
				--	ON sts.wMemberUsrRID = d.wUsrRid
				LEFT JOIN #sCurrRate AS scr
					ON eit.wCurrCode = scr.wToCurrCode
				WHERE eit.wTranType IN ( 'IO', 'SO', 'CIO' )
				GROUP BY msp.wYear + msp.wMonth,
						 d.wUsrRid,
						 --sts.wTeamRID,
						 d.wAgentCodeIn,
						 eit.wRefNo,
						 d.wType
				UNION
				SELECT d.wUsrRid,
					   --sts.wTeamRID,
					   d.wAgentCodeIn,
					   MAX(eit.wCurDateTime) AS wCheckOutDateTime,
					   msp.wYear + msp.wMonth AS wYearMth,
					   eit.wRefNo,
					   CAST(MAX(eit.wAmount * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					        						  ) AS NUMERIC(22, 4)) AS wAmountHKD,
					   --CAST(MAX((eit.wAmount - eit.wTotSetAmt) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					   --     						  ) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD,
					   MAX(ISNULL(d.wOrgCommAmt, 0)) AS wOrgCommAmt,
					   SUM(IIF(d.wIsCurMthIOU = 'N', d.wTotSetAmtHKD, 0)) AS wCurMthSetAmtHKD,
					   MAX(d.wReturnMCommRate) AS wReturnMCommRate,
					   MAX(d.wReturnIOUCommAmt) AS wReturnIOUCommAmt,
					   d.wType,
					   MAX(d.wOpRollAmtHKD) AS wOpRollAmtHKD,
					   MAX(d.wIsMiss) AS wIsMiss,
					   CAST(MAX(ISNULL(d.wOutStandingAmt,(eit.wAmount - eit.wTotSetAmt)) * (CASE WHEN eit.wRateType = 'D' THEN (1 / scr.wFxRate) ELSE eit.wFxRate END)
					        						  ) AS NUMERIC(22, 4)) AS wOutStandingAmtHKD
				FROM cteData AS d
				INNER JOIN dbo.eSpecialIOUTran AS eit
					ON d.wRefNo = eit.wRefNo
				INNER JOIN dbo.mSettlePeriod AS msp
					ON eit.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
				--LEFT JOIN #sTeamStructure AS sts
				--	ON sts.wMemberUsrRID = d.wUsrRid
				LEFT JOIN #sCurrRate AS scr
					ON eit.wCurrCode = scr.wToCurrCode
				WHERE eit.wTranType IN ( 'IO', 'SO', 'CIO', 'CWO' )
				GROUP BY msp.wYear + msp.wMonth,
						 d.wUsrRid,
						 --sts.wTeamRID,
						 d.wAgentCodeIn,
						 eit.wRefNo,
						 d.wType
			)
			INSERT INTO #sRtn(
				wUsrRid, 
				wUsrCName, 
				wTeamRid, 
				wTeamName, 
				wAgentCodeIn, 
				wAgentCode_Display, 
				wAgentCName, 
				wCurDateTime, 
				wYearMth,
				wRefNo, 
				wMarkerAmtHKD, 
				wOutStandingAmtHKD, 
				wCommM_Amt, 
				wSettleMarkerAmt, 
				wTotalSettleMCommRate, 
				wReturnIOUCommAmt, 
				wIOUType,
				wRollIOUComm /*rollingAmt*/,
				wFinalRoleCommAmt, 
				wIsMiss	  ,
				wDetailRemark,
				wAgentLevelIsStopM
			)  			 
			SELECT DISTINCT
				   r.wUsrRid,
				   mu.wCName AS wUsrCName,
				   sts.wTeamRID,
				   ISNULL(mt.wName, '') AS wTeamName, 
				   r.wAgentCodeIn,
				   ma.wAgentCode_Display,
				   ma.wCName AS wAgentCName,
				   r.wCheckOutDateTime,
				   r.wYearMth,
				   r.wRefNo,
				   r.wAmountHKD,
				   r.wOutStandingAmtHKD,
				   r.wOrgCommAmt,
				   r.wCurMthSetAmtHKD,
				   r.wReturnMCommRate,
				   r.wReturnIOUCommAmt,
				   r.wType,
				   r.wOpRollAmtHKD,
				   CAST(0 AS NUMERIC(22, 4)) AS wFinalTotalCommAmt,
				   r.wIsMiss,
				   TRIM(IIF(stam.wIsNickName = 'Y', N'暱稱 ', '') + IIF(stam.wIsNationality = 'Y', N'地區 ', '') + IIF(stam.wIsMDCompInfo = 'Y', N'業務背景 ', '') + IIF(stam.wIsMDLoyaltyRating = 'Y', N'評級定義 ', '')) wDetailRemark,
				   ISNULL(tmpaf.wAgentLevelIsStopM,'N') wAgentLevelIsStopM		
			FROM cteTmpResult AS r
			INNER JOIN dbo.mAgent AS ma
				ON ma.wAgentCodeIn = r.wAgentCodeIn
			INNER JOIN dbo.mUsr AS mu
				ON mu.RowID = r.wUsrRid
			LEFT JOIN #sTeamStructure AS sts
				ON sts.wMemberUsrRID = r.wUsrRid
			LEFT JOIN dbo.mTeam AS mt
				ON mt.RowId = sts.wTeamRID
		    LEFT JOIN #sTmpAgentMiss stam ON stam.wAgentCodeIn=r.wAgentCodeIn	
			LEFT JOIN 	  #sTmpAgentFollow tmpaf ON tmpaf.wAgentCodeIn = r.wAgentCodeIn	
			ORDER BY sts.wTeamRID,
					 r.wUsrRid,
					 r.wAgentCodeIn,
					 r.wYearMth DESC;

			 ;WITH cteOpIOURollAmt AS (
				SELECT sr.wRefNo,
					esit.wOperateRefNo,
					esit.wRollSource,
					SUM(eotds.wCapital * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wCapitalAmtHKD					
				FROM #sRtn AS sr
				INNER JOIN dbo.eSpecialIOUTran AS esit ON esit.wRefNo = sr.wRefNo 
				INNER JOIN opt.eOPTranDtlSection AS eotds ON eotds.wRefNo = esit.wOperateRefNo
				LEFT JOIN #tmpCurrRateOpRoll curr ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
				WHERE sr.wIOUType = 'Y' 
				GROUP BY sr.wRefNo,esit.wOperateRefNo,esit.wRollSource
			)		 
			UPDATE sr SET
				sr.wOperateRefNo = coir.wOperateRefNo,
				sr.wRollSource=coir.wRollSource,
				sr.wCapitalAmtHKD=coir.wCapitalAmtHKD
			FROM #sRtn AS sr
			INNER JOIN cteOpIOURollAmt AS coir ON coir.wRefNo = sr.wRefNo


		--==============OP Marker Report==========================================================================================================
		IF @pOutputType = 'KPIMDMARKERDTLRPT_OP'
		BEGIN

					


		    ;WITH cteOpIOURollAmt AS (
				SELECT sr.wRefNo,
					SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))) AS wOpRollAmtHKD
				FROM #sRtn AS sr
				INNER JOIN dbo.eSpecialIOUTran AS esit ON esit.wRefNo = sr.wRefNo AND RIGHT(esit.wTranType, 1) = 'O'
				INNER JOIN opt.eOPTranDtlSection AS eotds ON eotds.wRefNo = esit.wOperateRefNo
				LEFT JOIN #tmpCurrRateOpRoll curr
					ON eotds.wCustCurrCode = curr.wCurrCode AND curr.wYearMth = @pYearMth
				WHERE sr.wIOUType = 'Y' AND sr.wRollIOUComm = 0
				GROUP BY sr.wRefNo
			)
			UPDATE sr SET
				sr.wRollIOUComm = coir.wOpRollAmtHKD
			FROM #sRtn AS sr
			INNER JOIN cteOpIOURollAmt AS coir ON coir.wRefNo = sr.wRefNo
			WHERE sr.wIOUType = 'Y' AND sr.wRollIOUComm = 0

			;WITH cteGroupID AS (
	    		SELECT 
	    			DISTINCT
					sts.wTeamRID,
                       sts.wLeaderRole,
                       sts.wLeaderUsrRID AS wUsrRiD
	    		FROM #sTeamStructure AS sts
	    	)
			INSERT INTO #sTmpMDCommRateTranByTeam
	    	(
	    	    wUsrRID,
	    	    wTeamRID,
	    	    wActiveCommRate,
				wActiveCommAmt
	    	)
			SELECT stmrt.wUsrRID, sts.wTeamRID, ISNULL(MAX(ett.wPoint), 0) AS wActiveCommRate, ISNULL(MAX(ett.wAmount), 0) AS wActiveCommAmt
			FROM #sTmpMDCommRateTran AS stmrt
	  		INNER JOIN cteGroupID AS sts ON sts.wUsrRiD = stmrt.wUsrRID
			INNER JOIN dbo.eTeamTarget AS ett
	    		ON IIF(stmrt.wActiveRate < 0, 0, stmrt.wActiveRate) >= ett.wTarget
	    		   AND ett.wKPIType = 'RollComm_MD'
	    		   AND ett.wStatus = 'A'
	    		   AND ett.wType = 'KPI_DEVELOP'
	    		   AND ett.wTeamRid = sts.wTeamRID
				   AND ett.wYearMth = @pYearMth
			GROUP BY stmrt.wUsrRID, sts.wTeamRID

			CREATE TABLE #sTmpOpCommUser(
				wRefNo VARCHAR(15),
				wUsrRid BIGINT,
				wIOURoleCommAmt NUMERIC(18,4)
			)

			--SELECT * FROM #sTmpMDCommRateTranByTeam

			;WITH cteMemberUsrLst AS (
				SELECT staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
				FROM #sTmpAgentFollow staf
				GROUP BY staf.wUsrRiD, staf.wTeamRID, staf.wGroupID
			)
			INSERT INTO #sTmpOpCommUser
			(
			    wRefNo,
			    wUsrRid,
			    wIOURoleCommAmt
			)
			SELECT sr.wRefNo, sr.wUsrRid, (sr.wReturnIOUCommAmt * (stmcrtbt.wActiveCommRate / 100)) * erms.wCommRate AS wIOURoleCommAmt
            FROM #sRtn AS sr
			INNER JOIN cteMemberUsrLst AS staf ON staf.wUsrRiD = sr.wUsrRid AND staf.wTeamRID = sr.wTeamRid
			INNER JOIN #sTmpMDCommRateTranByTeam AS stmcrtbt ON stmcrtbt.wUsrRID = sr.wUsrRid
			INNER JOIN dbo.eReturnMCommSet erms 
				ON erms.wRole = 'MEMBER' 
				AND erms.wYearMth = @pYearMth 
				--AND erms.wGroupID = staf.wGroupID 
				AND erms.wStatus = 'A' 
				AND erms.wKPIType = 'RollComm_MD'
				AND erms.wTeamRid = staf.wTeamRID
			WHERE sr.wIOUType = 'Y'

			--SELECT wIOUType,* FROM #sRtn WHERE wIOUType = 'Y'

			--RETURN

			--SELECT * FROM #sTmpOpCommUser

			INSERT INTO #sTmpOpCommUser
			(
			    wRefNo,
			    wUsrRid,
			    wIOURoleCommAmt
			)
			SELECT sr.wRefNo, sts.wLeaderUsrRID, (sr.wReturnIOUCommAmt * (stmrtbt.wActiveCommRate / 100)) * strcr.wCommRate AS wIOURoleCommAmt
			FROM #sRtn AS sr
			INNER JOIN #sTeamStructure AS sts
	    		ON sts.wMemberUsrRID = sr.wUsrRid AND sr.wTeamRid = sts.wTeamRID
			INNER JOIN #sTeamRoleCommRate strcr ON strcr.wTeamRID = sts.wTeamRID AND strcr.wRole = sts.wLeaderRole
			INNER JOIN #sTmpMDCommRateTranByTeam stmrtbt ON stmrtbt.wUsrRID = sts.wLeaderUsrRID AND stmrtbt.wTeamRID = sts.wTeamRID
			WHERE sr.wIOUType = 'Y'

			;WITH cteOpCommSum AS (
				SELECT sr.wRefNo, SUM(stocu.wIOURoleCommAmt) AS wTot_IOURoleCommAmt
				FROM #sRtn AS sr
				INNER JOIN #sTmpOpCommUser AS stocu ON sr.wRefNo = stocu.wRefNo
				WHERE sr.wIOUType = 'Y'
				GROUP BY sr.wRefNo
			)
			UPDATE sr SET
				sr.wFinalRoleCommAmt = cocs.wTot_IOURoleCommAmt
			FROM #sRtn AS sr
			INNER JOIN cteOpCommSum AS cocs ON sr.wRefNo = cocs.wRefNo
			WHERE sr.wIOUType = 'Y'

			DELETE r
			FROM #sRtn r WHERE r.wIOUType <> 'Y'
		END
	END

	IF (@pTryRun = 'Y')
	BEGIN
		SELECT 
		ISNULL(wRecordType,'') AS wRecordType,
		ISNULL(wUsrRid,0) AS wUsrRid,
		ISNULL(wUsrID,'') AS wUsrID,
		ISNULL(wUsrCName,'') AS wUsrCName,
		ISNULL(wSalesUsrRid,0) AS wSalesUsrRid,
		ISNULL(wSalesUsrID,'') AS wSalesUsrID,
		ISNULL(wSalesUsrCName,'') AS wSalesUsrCName,
		ISNULL(wTeamName,'') AS wTeamName,
		ISNULL(wTeamRid,0) AS wTeamRid,
		ISNULL(wRole,'') AS wRole,
		ISNULL(wRoleCommRate,0) AS wRoleCommRate,
		ISNULL(wTotalCommAmt,0) AS wTotalCommAmt,
		ISNULL(wTotalCommAmtRate,0) AS wTotalCommAmtRate,
		ISNULL(wCommM_Rate,0) AS wCommM_Rate,
		ISNULL(wCommM_RateColor,'') AS wCommM_RateColor,
		ISNULL(wCommM_Amt,0) AS wCommM_Amt,
		ISNULL(wCommM_Win_Amt,0) AS wCommM_Win_Amt,
		ISNULL(wCommM_Loss_Amt,0) AS wCommM_Loss_Amt,
		ISNULL(wCommC_Rate,0) AS wCommC_Rate,
		ISNULL(wCommC_RateColor,'') AS wCommC_RateColor,
		ISNULL(wCommC_Amt,0) AS wCommC_Amt,
		ISNULL(wCommC_Win_Amt,0) AS wCommC_Win_Amt,
		ISNULL(wCommC_Loss_Amt,0) AS wCommC_Loss_Amt,
		ISNULL(wTotalSettleMRate,0) AS wTotalSettleMRate,
		ISNULL(wMarkerAmt,0) AS wMarkerAmt,
		ISNULL(wSettleMarkerAmt,0) AS wSettleMarkerAmt,
		ISNULL(wTotalActiveRate,0) AS wTotalActiveRate,
		ISNULL(wActiveRate,0) AS wActiveRate,
		ISNULL(wActiveRateColor,'') AS wActiveRateColor,
		ISNULL(wActiveCount,0) AS wActiveCount,
		ISNULL(wLossRate,0) AS wLossRate,
		ISNULL(wLossRateColor,'') AS wLossRateColor,
		ISNULL(wLossCount,0) AS wLossCount,
		ISNULL(wAgentCount,0) AS wAgentCount,
		ISNULL(wApiDetailType,'') AS wApiDetailType,
		ISNULL(wDetailTitle,'') AS wDetailTitle,
		ISNULL(wCurrCode,'') AS wCurrCode,
		ISNULL(wLocation,'') AS wLocation,
		ISNULL(wType,'') AS wType,
		ISNULL(wWinLossType,'') AS wWinLossType,
		ISNULL(wColor,'') AS wColor,
		ISNULL(wDetailRate,0) AS wDetailRate,
		ISNULL(wRollCashComm,0) AS wRollCashComm,
		ISNULL(wRollIOUComm,0) AS wRollIOUComm,
		ISNULL(wRollCashWinComm,0) AS wRollCashWinComm,
		ISNULL(wRollCashLossComm,0) AS wRollCashLossComm,
		ISNULL(wRollIOUWinComm,0) AS wRollIOUWinComm,
		ISNULL(wRollIOULossComm,0) AS wRollIOULossComm,
		ISNULL(wRollHKDComm,0) AS wRollHKDComm,
		ISNULL(wRollCNYComm,0) AS wRollCNYComm,
		ISNULL(wTotalSettleMCommRate,0) AS wTotalSettleMCommRate,
		ISNULL(wReturnIOUCommAmt,0) AS wReturnIOUCommAmt,
		ISNULL(wActiveCommRate,0) AS wActiveCommRate,
		ISNULL(wFinalCashCommAmt,0) AS wFinalCashCommAmt,
		ISNULL(wFinalIOUCommAmt,0) AS wFinalIOUCommAmt,
		ISNULL(wFinalRoleCommAmt,0) AS wFinalRoleCommAmt,
		ISNULL(wCreditRatioTargetCount,0) AS wCreditRatioTargetCount,
		ISNULL(wCreditRatioTargetRateColor,'') AS wCreditRatioTargetRateColor,
		ISNULL(wCreditRatioTargetRate,0) AS wCreditRatioTargetRate,
		ISNULL(wNextTotalActiveRate,0) AS wNextTotalActiveRate,
		ISNULL(wNextActiveCommRate,0) AS wNextActiveCommRate,
		ISNULL(wNextActiveCount,0) AS wNextActiveCount,
		ISNULL(wNextLossCount,0) AS wNextLossCount,
		ISNULL(wNextFinalRoleCommAmt,0) AS wNextFinalRoleCommAmt,
		ISNULL(wMarkerAmtHKD,0) AS wMarkerAmtHKD,
		ISNULL(wOutStandingAmt,0) AS wOutStandingAmt,
		ISNULL(wOutStandingAmtHKD,0) AS wOutStandingAmtHKD,
		ISNULL(wOutStandingComm,0) AS wOutStandingComm,
		ISNULL(wMissAgentCount,0) AS wMissAgentCount,
		ISNULL(wMissAgentRate,0) AS wMissAgentRate,
		ISNULL(wMissAgentRollHKD,0) AS wMissAgentRollHKD,
		ISNULL(wMissAgentRateColor,'') AS wMissAgentRateColor,
		ISNULL(wNonMissAgentCount,0) AS wNonMissAgentCount,
		ISNULL(wNonMissAgentRate,0) AS wNonMissAgentRate,
		ISNULL(wNonMissAgentRollHKD,0) AS wNonMissAgentRollHKD,
		ISNULL(wNonMissAgentRateColor,'') AS wNonMissAgentRateColor,
		ISNULL(wAgentCodeIn,'') AS wAgentCodeIn,
		ISNULL(wAgentCode_Display,'') AS wAgentCode_Display,
		ISNULL(wAgentCName,'') AS wAgentCName,
		ISNULL(wAgentNickName,'') AS wAgentNickName,
		ISNULL(wMDBossCName,'') AS wMDBossCName,
		ISNULL(wMDBossNickName,'') AS wMDBossNickName,
		ISNULL(wAccountType,'') AS wAccountType,
		ISNULL(wStayArea,'') AS wStayArea,
		ISNULL(wLanguage,'') AS wLanguage,
		ISNULL(wFollowTeam,'') AS wFollowTeam,
		ISNULL(wFollowMember,'') AS wFollowMember,
		ISNULL(wActivePeriodInDays,0) AS wActivePeriodInDays,
		ISNULL(wLatestCompCName,'') AS wLatestCompCName,
		wLatestInDateTime,         
		ISNULL(wIsBossSpecial,'') AS wIsBossSpecial,
		ISNULL(wCNYRollingAmt,0) AS wCNYRollingAmt,
		ISNULL(wNonCNYRollingAmt,0) AS wNonCNYRollingAmt,
		ISNULL(wCNYRollingRatio,0) AS wCNYRollingRatio,
		ISNULL(wIsCNYRolling,'') AS wIsCNYRolling,
		ISNULL(wYTARollingAmt,0) AS wYTARollingAmt,
		ISNULL(wNonYTARollingAmt,0) AS wNonYTARollingAmt,
		ISNULL(wYTARollingRatio,0) AS wYTARollingRatio,
		ISNULL(wIsYTARolling,'') AS wIsYTARolling,
		ISNULL(wDetailRemark,'') AS wDetailRemark,
		ISNULL(wCurDateTime,@sNow) AS wCurDateTime,
		wUpdDt, 
		ISNULL(wStatus,'') AS wStatus,
		ISNULL(wRefNo,'') AS wRefNo,
		ISNULL(wYearMth,'') AS wYearMth,
		ISNULL(wIOUType,'') AS wIOUType,
		ISNULL(wIsMiss,'') AS wIsMiss,
		ISNULL(wIsCurMthIOU,'') AS wIsCurMthIOU,
		ISNULL(wIsCurMthRTN,'') AS wIsCurMthRTN,
		ISNULL(wStartDate,@sNow) AS wStartDate,                  
		ISNULL(wEndDate,@sNow) AS wEndDate,                    
		ISNULL(wOrgCashRoleCommAmt,0) AS wOrgCashRoleCommAmt,
		ISNULL(wCommM_Amt_Cur,0) AS wCommM_Amt_Cur,
		ISNULL(wCommM_Amt_Old,0) AS wCommM_Amt_Old,
		ISNULL(wPreLost1Count,0) AS wPreLost1Count,
		ISNULL(wPreLost2Count,0) AS wPreLost2Count,
		ISNULL(wYTAAgentCnt,0) AS wYTAAgentCnt,
		ISNULL(wNonYTAAgentCnt,0) AS wNonYTAAgentCnt,
		ISNULL(wCNYAgentCnt,0) AS wCNYAgentCnt,
		ISNULL(wNonCNYAgentCnt,0) AS wNonCNYAgentCnt,
		ISNULL(wActiveCommAmt,0) AS wActiveCommAmt,
		ISNULL(wOperateRefNo,'') 	AS wOperateRefNo,		
		ISNULL(wRollSource,'') 	AS wRollSource,
		ISNULL(wCapitalAmtHKD,0) 	AS wCapitalAmtHKD,
		ISNULL(wAgentLevelIsStopM,'') AS wAgentLevelIsStopM
		FROM #sRtn AS sr;
	END;
	ELSE IF(@sHaveHistory = 'N')
    BEGIN
		--SELECT * FROM #sTmpIOUTran AS stit
		--SELECT * FROM #sTmpMDCommRateTran AS stmcrt		
		--SELECT * FROM #sTmpMDCommTranRoll AS stmctr
		--SELECT * FROM #sTmpMDCommTran AS emct

		BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		--DECLARE @sReturnRowID TABLE (
		--	RowID BIGINT
		--);
		CREATE TABLE #sReturnRowID (
			RowID BIGINT
		);

		DECLARE @pErrCode INT = 0,
		        @pErrMsg NVARCHAR(200) = '',
				@sXML XML;
				--@sNow DATETIME2 = dbo.fnUTC8Now();

		-- SetMDIOUCommAmt
		--SET @sXML =
		--(
		--	SELECT 0 AS RowID,
		--		   LEFT(@pYearMth, 4) AS wYear,
		--		   RIGHT(@pYearMth, 2) AS wMonth,
		--		   stit.wUsrRid AS wFollowUsrRid,
		--		   stit.wMType AS wMType,
		--		   stit.wRefNo AS wRefNo,
		--		   stit.wRefRID AS wRefRID,
		--		   ISNULL(stit.wOrgCommAmt, 0) AS wOrgCommAmt,
		--		   ISNULL(stit.wAmount, 0) AS wAmount,
		--		   ISNULL(stit.wAmountHKD, 0) AS wAmountHKD,
		--		   ISNULL(stit.wTotSetAmt, 0) AS wTotSetAmt,
		--		   ISNULL(stit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD,
		--		   ISNULL(stit.wIsCurMthIOU, 0) AS wIsCurMthIOU,
		--		   'I' AS RecordState
		--	FROM #sTmpIOUTran AS stit
		--	FOR XML RAW('Record'), ROOT('DataSet')
		--);

		--INSERT INTO #sReturnRowID
		--EXEC spa.SetMDIOUCommAmt @pXML = @sXML,
		--                         @pMainCompNo = 95,
		--                         @pNonceToken = '',
		--                         @pErrCode = @pErrCode OUTPUT,
		--                         @pErrMsg = @pErrMsg OUTPUT;

		--IF (@pErrCode <> 0)
		--	RAISERROR(@pErrMsg, 16, 1)
		declare @sRecCount int = 0, @sStartRID bigint, @sRowID bigint;

		SELECT @sRecCount = COUNT(*)FROM #sTmpIOUTran AS ssq;

		EXEC spa.GetRowID_Mut
		   @pCompNo = 99,			-- int
		   @pTableName = 'eMDIOUCommAmt', -- varchar(50)
		   @pRecNum = @sRecCount,	-- bigint
		   @pReturnRID = @sRowID OUTPUT; -- bigint

		SET @sStartRID = @sRowID - (@sRecCount);

		WITH cteData AS (
			SELECT ROW_NUMBER() over(order by stit.wRefNo) as RN,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   stit.wUsrRid AS wFollowUsrRid,
				   stit.wMType AS wMType,
				   stit.wRefNo AS wRefNo,
				   stit.wRefRID AS wRefRID,
				   ISNULL(stit.wOrgCommAmt, 0) AS wOrgCommAmt,
				   ISNULL(stit.wAmount, 0) AS wAmount,
				   ISNULL(stit.wAmountHKD, 0) AS wAmountHKD,
				   ISNULL(stit.wTotSetAmt, 0) AS wTotSetAmt,
				   ISNULL(stit.wTotSetAmtHKD, 0) AS wTotSetAmtHKD,
				   ISNULL(stit.wIsCurMthIOU, 'N') AS wIsCurMthIOU,
				   ISNULL(stit.wIsCurMthSettle, 'N') AS wIsCurMthSettle,
				   stit.wLastSettleDate AS wLastSettleDate,
				   ISNULL(stit.wType,'') AS wType,
				   ISNULL(stit.wTranType, '') AS wTranType,
				   ISNULL(stit.wOperateRefNo,'') AS wOperateRefNo,
				   ISNULL(stit.wIsMiss, 'N') AS wIsMiss
			FROM #sTmpIOUTran AS stit
		)
		insert into dbo.eMDIOUCommAmt
		(
			RowID,
			wYear,
			wMonth,
			wFollowUsrRid,
			wRefRID,
			wRefNo,
			wMType,
			wOrgCommAmt,
			wAmount,
			wAmountHKD,
			wTotSetAmt,
			wTotSetAmtHKD,
			wIsCurMthIOU
		)
		select @sStartRID + d.RN,
               d.wYear,
			   d.wMonth,
			   d.wFollowUsrRid,
			   d.wRefRID,
			   d.wRefNo,
			   d.wMType,
			   d.wOrgCommAmt,
			   d.wAmount,
			   d.wAmountHKD,
			   d.wTotSetAmt,
			   d.wTotSetAmtHKD,
			   d.wIsCurMthIOU
		from cteData as d;


		-- SetMDCommRateTran
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   stmcrt.wUsrRID AS wUsrRID,
				   ISNULL(stmcrt.wIOUAmtHKD, 0) AS wIOUAmtHKD,
				   ISNULL(stmcrt.wOp_IOUAmtHKD, 0) AS wOp_IOUAmtHKD,
				   ISNULL(stmcrt.wSettleIOUAmtHKD, 0) AS wSettleIOUAmtHKD,
				   ISNULL(stmcrt.wReturnMRate, 0) AS wReturnMRate,
				   ISNULL(stmcrt.wAgentCount, 0) AS wAgentCount,
				   ISNULL(stmcrt.wActiveCount, 0) AS wActiveCount,
				   ISNULL(stmcrt.wCreditRatioTargetCount, 0) AS wCreditRatioTargetCount,
				   ISNULL(stmcrt.wLoseCount, 0) AS wLoseCount,
				   ISNULL(stmcrt.wActiveRate, 0) AS wActiveRate,
				   ISNULL(stmcrt.wMissAgentCount, 0) AS wMissAgentCount,
				   ISNULL(stmcrt.wMissAgentRate, 0) AS wMissAgentRate,
				   ISNULL(stmcrt.wMissAgentRollHKD, 0) AS wMissAgentRollHKD,
				   ISNULL(stmcrt.wNonMissAgentCount, 0) AS wNonMissAgentCount,
				   ISNULL(stmcrt.wNonMissAgentRate, 0) AS wNonMissAgentRate,
				   ISNULL(stmcrt.wNonMissAgentRollHKD, 0) AS wNonMissAgentRollHKD,
				   @sNow AS wCurDateTime,
				   @sNow AS wUpdDt,
				   @pUsrRid AS wUpdBy,
				   ISNULL(stmcrt.wPreLost1Count, 0) AS wPreLost1Count,
				   ISNULL(stmcrt.wPreLost2Count, 0) AS wPreLost2Count,
				   'I' AS RecordState
			FROM #sTmpMDCommRateTran AS stmcrt
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommRateTran @pXML = @sXML,
		                           @pMainCompNo = 95,
		                           @pNonceToken = '',
		                           @pErrCode = @pErrCode OUTPUT,
								   @pErrMsg = @pErrMsg OUTPUT;

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		
		-- SetMDCommTranRoll
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   emctr.wUsrRID AS wUsrRID,
				   emctr.wCurrCode AS wCurrCode,
				   emctr.wLocation AS wLocation,
				   emctr.wType AS wType,
				   emctr.wWinLossType AS wWinLossType,
				   ISNULL(emctr.wRollCashAmt, 0) AS wRollCashAmt,
				   ISNULL(emctr.wRollIOUAmt, 0) AS wRollIOUAmt,
				   ISNULL(emctr.wRollCashComm, 0) AS wRollCashCommAmt,
				   ISNULL(emctr.wRollIOUComm, 0) AS wRollIOUCommAmt,
				   ISNULL(emctr.wRollCashAmtHKD, 0) AS wRollCashAmtHKD,
				   ISNULL(emctr.wRollIOUAmtHKD, 0) AS wRollIOUAmtHKD,
				   ISNULL(emctr.wMiss_RollCashAmtHKD,0) AS wMiss_RollCashAmtHKD,
				   ISNULL(emctr.wMiss_RollIOUAmtHKD,0) AS wMiss_RollIOUAmtHKD,
				   'I' AS RecordState
			FROM #sTmpMDCommTranRoll AS emctr
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommTranRoll @pXML = @sXML,
		                           @pMainCompNo = 95,
		                           @pNonceToken = '',
		                           @pErrCode = @pErrCode OUTPUT,
		                           @pErrMsg = @pErrMsg OUTPUT;

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		
		-- SetMDCommTran
		SET @sXML =
		(
			SELECT 0 AS RowID,
				   LEFT(@pYearMth, 4) AS wYear,
				   RIGHT(@pYearMth, 2) AS wMonth,
				   emct.wUsrRID AS wUsrRID,
				   emct.wTeamRID AS wTeamRID,
				   ISNULL(emct.wOrgCashCommAmt, 0) AS wOrgCashCommAmt,
				   ISNULL(emct.wOrgIOUCommAmt, 0) AS wOrgIOUCommAmt,
				   ISNULL(emct.wOrgCashRoleCommAmt, 0) AS wOrgCashRoleCommAmt,
				   ISNULL(emct.wOrgIOURoleCommAmt, 0) AS wOrgIOURoleCommAmt,
				   ISNULL(emct.wMRateIOUCommAmt, 0) AS wMRateIOUCommAmt,
				   ISNULL(emct.wReturnIOUCommAmt, 0) AS wReturnIOUCommAmt,
				   ISNULL(emct.wFinalCashCommAmt, 0) AS wFinalCashCommAmt,
				   ISNULL(emct.wFinalIOUCommAmt, 0) AS wFinalIOUCommAmt,
				   ISNULL(emct.wFinalRoleCommAmt, 0) AS wFinalRoleCommAmt,
				   ISNULL(emct.wOp_OrgIOUCommAmt, 0) AS wOp_OrgIOUCommAmt,
				   ISNULL(emct.wOp_ReturnIOUCommAmt, 0) AS wOp_ReturnIOUCommAmt,
				   ISNULL(emct.wOp_FinalIOUCommAmt, 0) AS wOp_FinalIOUCommAmt,
				   ISNULL(emct.wOp_FinalRoleCommAmt, 0) AS wOp_FinalRoleCommAmt,
				   @sNow AS wCurDateTime,
				   @sNow AS wUpdDt,
				   @pUsrRid AS wUpdBy,
				   'I' AS RecordState
			FROM #sTmpMDCommTran AS emct
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		INSERT INTO #sReturnRowID
		EXEC spa.SetMDCommTran @pXML = @sXML,
		                       @pMainCompNo = 95,
		                       @pNonceToken = '',
		                       @pErrCode = @pErrCode OUTPUT,
		                       @pErrMsg = @pErrMsg OUTPUT

		IF (@pErrCode <> 0)
			RAISERROR(@pErrMsg, 16, 1)
		

		 IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	      END
		END TRY
		BEGIN CATCH
		DECLARE 
				@sErrorNum INT, 
				@sCatchErrorMessage NVARCHAR(4000), 
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
				@sErrorNum = ERROR_NUMBER(), 
				@sCatchErrorMessage = ERROR_MESSAGE(), 
				@xstate = XACT_STATE(), 
				@sProcedureName = OBJECT_NAME(@@PROCID)
			
			IF ISNULL(@pErrCode, 0) = 0 BEGIN
				SET @pErrCode = 999;
			END
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			PRINT @pErrMsg;
			
			IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END
	        
			-- Write Log
	  		--EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		END CATCH
    END


	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;
    IF OBJECT_ID('tempdb..#sTeamRoleCommRate') IS NOT NULL
        DROP TABLE #sTeamRoleCommRate;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
        DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
        DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpAgentRollTran') IS NOT NULL
        DROP TABLE #sTmpAgentRollTran;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpMDCommTran') IS NOT NULL
        DROP TABLE #sTmpMDCommTran;
	IF OBJECT_ID('tempdb..#sTmpIOUTran') IS NOT NULL
        DROP TABLE #sTmpIOUTran;
    IF OBJECT_ID('tempdb..#sTmpOutstandingIOUTran') IS NOT NULL
        DROP TABLE #sTmpOutstandingIOUTran		
	IF OBJECT_ID('tempdb..#sTmpMDCommTranRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommTranRoll;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateTran') IS NOT NULL
        DROP TABLE #sTmpMDCommRateTran;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateRoll') IS NOT NULL
        DROP TABLE #sTmpMDCommRateRoll;
	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sTmpTotalCommAmtRate') IS NOT NULL
		DROP TABLE #sTmpTotalCommAmtRate;
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn;
	IF OBJECT_ID('tempdb..#sTmpLocationColor') IS NOT NULL
		DROP TABLE #sTmpLocationColor;
	IF OBJECT_ID('tempdb..#sTmpTypeColor') IS NOT NULL
		DROP TABLE #sTmpTypeColor;
	IF OBJECT_ID('tempdb..#sAllTeamLeader') IS NOT NULL
		DROP TABLE #sAllTeamLeader;
	IF OBJECT_ID('tempdb..#sTeamStructure') IS NOT NULL
		DROP TABLE #sTeamStructure;
	IF OBJECT_ID('tempdb..#sTeamMember') IS NOT NULL
		DROP TABLE #sTeamMember;
	IF OBJECT_ID('tempdb..#sReturnRowID') IS NOT NULL
		DROP TABLE #sReturnRowID;
	IF OBJECT_ID('tempdb..#sExcludedIOU') IS NOT NULL
		DROP TABLE #sExcludedIOU;
	IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
		DROP TABLE #tmpCurrRateOpRoll;
	IF OBJECT_ID('tempdb..#sTmpMDCommRateTranByTeam') IS NOT NULL
		DROP TABLE #sTmpMDCommRateTranByTeam;
	IF OBJECT_ID('tempdb..#sRecentThreeYearMth') IS NOT NULL
		DROP TABLE #sRecentThreeYearMth;
	IF OBJECT_ID('tempdb..#sAllThreeMthRolling') IS NOT NULL
		DROP TABLE #sAllThreeMthRolling;
	IF OBJECT_ID('tempdb..#sAllThreeMthCreditTran') IS NOT NULL
		DROP TABLE #sAllThreeMthCreditTran;
	IF OBJECT_ID('tempdb..#sRollingIn90Days') IS NOT NULL
		DROP TABLE #sRollingIn90Days;
	IF OBJECT_ID('tempdb..#sLostAgent') IS NOT NULL
		DROP TABLE #sLostAgent;
	IF OBJECT_ID('tempdb..#sCreditRollingRatio') IS NOT NULL
		DROP TABLE #sCreditRollingRatio;
	IF OBJECT_ID('tempdb..#sTmpOpRollTran') IS NOT NULL
		DROP TABLE #sTmpOpRollTran;
	IF OBJECT_ID('tempdb..#sTmpCreditTranResult') IS NOT NULL
		DROP TABLE #sTmpCreditTranResult;
	IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
		DROP TABLE #sToDoLst;
	IF OBJECT_ID('tempdb..#sTmpCurrRateMth') IS NOT NULL
		DROP TABLE #sTmpCurrRateMth;
	IF OBJECT_ID('tempdb..#sTempAllCreditTran') IS NOT NULL
		DROP TABLE #sTempAllCreditTran;
	IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
		DROP TABLE #sCurrLst;
	IF OBJECT_ID('tempdb..#tmpCreditTran') IS NOT NULL
		DROP TABLE #tmpCreditTran
	IF OBJECT_ID('tempdb..#tmpCreditTranPreset') IS NOT NULL
		DROP TABLE #tmpCreditTranPreset
	IF OBJECT_ID('tempdb..#sTmpAgentMiss')IS NOT NULL
		DROP TABLE #sTmpAgentMiss
	IF OBJECT_ID('tempdb..#sCreditTran')IS NOT NULL
		DROP TABLE #sCreditTran
	IF OBJECT_ID('tempdb..#sAgentAPIMarkerLst')IS NOT NULL
		DROP TABLE #sAgentAPIMarkerLst
	IF OBJECT_ID('tempdb..#sTeamRoleCommRate')IS NOT NULL
		DROP TABLE #sTeamRoleCommRate
	IF OBJECT_ID('tempdb..#sTmpOpCommUser')IS NOT NULL
		DROP TABLE #sTmpOpCommUser
	IF OBJECT_ID('tempdb..#sTmpMCommAdj')IS NOT NULL
		DROP TABLE #sTmpMCommAdj;
	IF OBJECT_ID('tempdb..#sYTACNYAgentCnt') IS NOT NULL
		DROP TABLE #sYTACNYAgentCnt;
	IF OBJECT_ID('tempdb..#sLastRolling') IS NOT NULL
		DROP TABLE #sLastRolling;
	IF OBJECT_ID('tempdb..#sTmpOptCNYRolling') IS NOT NULL
		DROP TABLE #sTmpOptCNYRolling;
	IF OBJECT_ID('tempdb..#sLastRollDate') IS NOT NULL
		DROP TABLE #sLastRollDate;
	IF OBJECT_ID('tempdb..#sTmpAllRollTranDtl') IS NOT NULL
		DROP TABLE #sTmpAllRollTranDtl;
	IF OBJECT_ID('tempdb..#sTmpAllRollTran') IS NOT NULL
		DROP TABLE #sTmpAllRollTran;
	
	IF OBJECT_ID('tempdb..#tmpAgentListFinal') IS NOT NULL
		DROP TABLE #tmpAgentListFinal;
	IF OBJECT_ID('tempdb..#tmpFnAgentList') IS NOT NULL
		DROP TABLE #tmpFnAgentList;
	IF OBJECT_ID('tempdb..#tmpFnAllTeamMembers') IS NOT NULL
		DROP TABLE #tmpFnAllTeamMembers;
	IF OBJECT_ID('tempdb..#tmpFnAgentFollow') IS NOT NULL
		DROP TABLE #tmpFnAgentFollow;
	IF OBJECT_ID('tempdb..#tmpFnTeam') IS NOT NULL
		DROP TABLE #tmpFnTeam;
	IF OBJECT_ID('tempdb..#tmpFnAgentLabelIdentity') IS NOT NULL
		DROP TABLE #tmpFnAgentLabelIdentity;
	IF OBJECT_ID('tempdb..#tmpfnTeamFilter') IS NOT NULL
		DROP TABLE #tmpfnTeamFilter;

END





















GO
