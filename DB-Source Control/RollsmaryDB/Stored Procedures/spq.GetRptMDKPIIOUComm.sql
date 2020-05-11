SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPIIOUComm](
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
		wRecordType char(1), --API H / D
		wUsrRid bigint,
		wUsrID varchar(15),
		wUsrCName nvarchar(30),
		wSalesUsrRid bigint,
		wSalesUsrID varchar(15),
		wSalesUsrCName nvarchar(30),
		wTeamName nvarchar(40),
		wTeamRid bigint,
		wRole varchar(30),
		wRoleCommRate numeric(12,6),
		wTotalCommAmt numeric(22,4),--業績(1)
		wTotalCommAmtRate numeric(12,6),--業績%(1)
		wCommM_Rate numeric(12,6), --M數%(2)
		wCommM_RateColor varchar(20),
		wCommM_Amt  numeric(22,4), --M業績(2)
		wCommM_Win_Amt  numeric(22,4), --M業績上(4)
		wCommM_Loss_Amt numeric(22,4), --M業績下(4)
		wCommC_Rate numeric(12,6), --現金%(2)
		wCommC_RateColor varchar(20),
		wCommC_Amt numeric(22,4), --現金業績(2)
		wCommC_Win_Amt numeric(22,4), --現金業績上(4)
		wCommC_Loss_Amt numeric(22,4), --現金業績下(4)
		wTotalSettleMRate numeric(22,6), --回M% (1)
		wMarkerAmt numeric(22,4), --本月出 (2)
		wSettleMarkerAmt numeric(22,4), --本月回 (2) 
		wTotalActiveRate numeric(12,6), --開發比例 (1) 
		wActiveRate numeric(12,6), --開工率% (3)
		wActiveRateColor varchar(20),
		wActiveCount int, --開工戶 (X)
		wLossRate numeric(12,6), --流失率% (3)
		wLossRateColor varchar(20),
		wLossCount int, --流失戶 (X)
		wAgentCount int, --總戶口 (X) 
		wApiDetailType varchar(10), --API Detail(RollType / Location)
		wDetailTitle nvarchar(10),
		wCurrCode varchar(3),
		wLocation varchar(50),
		wType char(1), 
		wWinLossType char(1), 
		wColor varchar(20), --API Detail
		wDetailRate numeric(12,6), --API Detail
		wRollCashComm numeric(22,4), --API Detail
		wRollIOUComm numeric(22,4), --API Detail
		wRollCashWinComm numeric(22,4), --API Detail
		wRollCashLossComm numeric(22,4), --API Detail
		wRollIOUWinComm numeric(22,4), --API Detail
		wRollIOULossComm numeric(22,4), --API Detail
		wTotalSettleMCommRate numeric(12,6), --回M佣% MD佣金明細報表
		wReturnIOUCommAmt numeric(22,4), --回M佣
		wActiveCommRate numeric(12,6), -- 開發佣%
		wFinalCashCommAmt numeric(22,4),
		wFinalIOUCommAmt numeric(22,4),
		wFinalRoleCommAmt numeric(22,4),
		wCreditRatioTargetCount NUMERIC(22,4),
		wCreditRatioTargetRateColor VARCHAR(20),
		wCreditRatioTargetRate NUMERIC(12,6),
		wNextTotalActiveRate numeric(12,6),-- 下級開發%
		wNextActiveCommRate numeric(12,6), -- 下級開發佣%
		wNextActiveCount INT, -- 下級開工戶
		wNextLossCount INT, -- 下級流失戶
		wNextFinalRoleCommAmt NUMERIC(22,4), -- 下級RoleComm
		wMarkerAmtHKD NUMERIC(22,4),
		wOutStandingAmt NUMERIC(22,4), --未回M (回M)
		wOutStandingAmtHKD NUMERIC(22,4), --未回M (回M)
		wOutStandingComm NUMERIC(22,4), --未回M佣 (回M)
		wMissAgentCount INT, --(業績 客戶資料)
		wMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wMissAgentRateColor varchar(20), --(業績 客戶資料)
		wNonMissAgentCount INT, --(業績 客戶資料)
		wNonMissAgentRate NUMERIC(12,6), --(業績 客戶資料)
		wNonMissAgentRollHKD NUMERIC(22,4), --(業績 客戶資料)
		wNonMissAgentRateColor varchar(20), --(業績 客戶資料)
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wAgentNickName     NVARCHAR(40),
		wMDBossCName	   NVARCHAR(50),
		wMDBossNickName	   NVARCHAR(40),
		wAccountType       NVARCHAR(50),
		wDetailRemark      NVARCHAR(100),
		wCurDateTime	   DATETIME2(7),  --API Detail
		wUpdDt			   DATETIME2(7),   --API Detail
		wStatus            CHAR(1),
		wRefNo             VARCHAR(20),
		wYearMth           VARCHAR(6),
		wIOUType           VARCHAR(50),
		wIsMiss            CHAR(1)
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
