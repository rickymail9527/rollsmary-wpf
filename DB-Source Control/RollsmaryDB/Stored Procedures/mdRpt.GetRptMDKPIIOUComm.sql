SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [mdRpt].[GetRptMDKPIIOUComm](
	@pUsrRid BIGINT = 0,
	@pYearMth varchar(6),
	@pShowOutstanding CHAR(1) = 'Y'
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--	@pYearMth varchar(6) = '201901',
--	@pShowOutstanding CHAR(1) = 'Y'

--EXEC [mdRpt].[GetRptMDKPIIOUComm] 0, '201901','Y'
BEGIN

	SET NOCOUNT ON;

	CREATE TABLE #sProcessRtn_IOU(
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

	CREATE TABLE #sRtn_IOU
	(
		wUsrRid            BIGINT,
		wUsrCName          NVARCHAR(30),
		wTeamRID           BIGINT,
		wTeamName          NVARCHAR(40),
		wAgentCodeIn       VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName        NVARCHAR(50),
		wCheckOutDateTime  DATETIME2(7),
		wYearMth           VARCHAR(6),
		wRefNo             VARCHAR(50),
		wAmountHKD         NUMERIC(22, 4),
		wOutStandingAmtHKD NUMERIC(22, 4),
		wOrgCommAmt        NUMERIC(18, 4)--,
		--wCurMthSetAmtHKD   NUMERIC(38, 4),
		--wReturnIOUCommAmt  NUMERIC(38, 6),
		--wIOUType		   VARCHAR(50),
		--wRollIOUComm	   NUMERIC(22,4),
		--wFinalRoleCommAmt  NUMERIC(22,4), 
		--wIsMiss			   CHAR(1)
	);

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
		wIsBossSpecial			  VARCHAR(1)
	);

	CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

	INSERT INTO #sProcessRtn_IOU
	EXEC spa.SetProcessMDKPIComm @pUsrRid = @pUsrRid,     -- bigint
	                             @pYearMth = @pYearMth,   -- varchar(6)
	                             @pTryRun = 'Y',    -- char(1)
	                             @pOutputType = 'KPIMDMARKERDTLRPT' -- varchar(50)

	IF @pShowOutstanding = 'N' BEGIN
	
		INSERT INTO #sRtn_IOU
		(
		    wUsrRid,
		    wUsrCName,
		    wTeamRID,
		    wTeamName,
		    wAgentCodeIn,
		    wAgentCode_Display,
		    wAgentCName,
		    wCheckOutDateTime,
		    wYearMth,
		    wRefNo,
		    wAmountHKD,
		    wOutStandingAmtHKD,
		    wOrgCommAmt--,
		    --wCurMthSetAmtHKD,
		    --wReturnIOUCommAmt,
		    --wIOUType,
		    --wRollIOUComm,
		    --wFinalRoleCommAmt,
		    --wIsMiss
		)
		SELECT 
			spr.wUsrRid, 
			spr.wUsrCName, 
			spr.wTeamRid, 
			spr.wTeamName,
			spr.wAgentCodeIn,
		    spr.wAgentCode_Display,
		    spr.wAgentCName,
		    spr.wCurDateTime,
		    spr.wYearMth,
		    spr.wRefNo,
		    spr.wMarkerAmtHKD,
		    spr.wOutStandingAmtHKD,
		    spr.wCommM_Amt--,
		    --spr.wSettleMarkerAmt,
		    --spr.wReturnIOUCommAmt,
		    --spr.wIOUType,
		    --spr.wRollIOUComm,
		    --spr.wFinalRoleCommAmt,
		    --spr.wIsMiss
		FROM #sProcessRtn_IOU AS spr
	END
    ELSE BEGIN
		DECLARE @pLineGrp		NVARCHAR(10) = '',
			@pRole			VARCHAR(10)			--身份 MEMBER | LEADER

		IF (ISNULL(@pUsrRid, 0) = 0)
		BEGIN
		    SET @pRole = 'LEADER';
		END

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
			wIsBossSpecial	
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
			   faf.wIsBossSpecial
		FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') as faf
		WHERE faf.wRole = 'MEMBER'
		;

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

		SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('HKD','', dbo.fnUTC8Now())
		
		INSERT INTO #sRtn_IOU
		(
		    wUsrRid,
		    wUsrCName,
		    wTeamRID,
		    wTeamName,
		    wAgentCodeIn,
		    wAgentCode_Display,
		    wAgentCName,
		    wCheckOutDateTime,
		    wYearMth,
		    wRefNo,
		    wAmountHKD,
		    wOutStandingAmtHKD,
		    wOrgCommAmt--,
		    --wCurMthSetAmtHKD,
		    --wReturnIOUCommAmt,
		    --wIOUType,
		    --wRollIOUComm,
		    --wFinalRoleCommAmt,
		    --wIsMiss
		)
		SELECT al.wUsrRiD, 
			mu.wCName,
			al.wTeamRID,
			mt.wName,
			al.wAgentCodeIn,
			ma.wAgentCode_Display,
			ma.wCName,
			mai.wCheckOutDateTime,
			msp.wYear + msp.wMonth,
			mai.wRefNo,
			(mai.wAmount * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END)),
			(mai.wOutstanding * (CASE WHEN mai.wRateType = 'D' THEN (1/scr.wFxRate) ELSE mai.wFxRate END)),
			ISNULL(ema.wOrgCommAmt,ISNULL(spri.wCommM_Amt,0))--,
		FROM #sTmpAgentFollow al 
		INNER JOIN dbo.mAgentIOU AS mai ON mai.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN dbo.mUsr AS mu ON al.wUsrRiD = mu.RowID
		INNER JOIN dbo.mTeam AS mt ON al.wTeamRID = mt.RowId
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN dbo.mSettlePeriod AS msp
					ON mai.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime AND msp.wCompNo = 95
		LEFT JOIN #sCurrRate scr ON mai.wCurrCode = scr.wToCurrCode
		LEFT JOIN dbo.eMDIOUCommAmt ema ON ema.wRefNo = mai.wRefNo AND ema.wMType = mai.wMType AND ema.wIsCurMthIOU = 'Y'
		LEFT JOIN #sProcessRtn_IOU AS spri ON spri.wRefNo = mai.wRefNo

	END

	SELECT * FROM #sRtn_IOU

	IF OBJECT_ID('tempdb..#sProcessRtn_IOU')IS NOT NULL
	DROP TABLE #sProcessRtn_IOU

	IF OBJECT_ID('tempdb..#sRtn_IOU')IS NOT NULL
	DROP TABLE #sRtn_IOU

	IF OBJECT_ID('tempdb..#sTmpAgentFollow')IS NOT NULL
	DROP TABLE #sTmpAgentFollow

	IF OBJECT_ID('tempdb..#sTmpGrpLevelList')IS NOT NULL
	DROP TABLE #sTmpGrpLevelList

	IF OBJECT_ID('tempdb..#sCurrRate')IS NOT NULL
	DROP TABLE #sCurrRate

END
GO
