SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptAccTypeWillUpDn]
(
	/*
		版面：2019-12-25,OP#35293,會員報表-尊華會將升級&維持身份報表 
		2020-05-06_15:29:30 由於出所有戶口的Report要RUN很久， 所以改每天8:00 預先RUN一次， 查所有戶口時， Get 預先Gen的([util].[GenRptAccTypeWillUpDnDataV4])
		2020-05-15_11:01:52 Fix跟進人字符少一位
		2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
		EXEC [spq].[GetRptAccTypeWillUpDn] '1000010180','2019-12-25','','N'
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pDate DATE = null,       --null 表示當天
	@pSearchType VARCHAR(10) = '', -- U 將升級 ，D 將降級，UD 將升級&將降級 ， 空 所有
	@pIncludeInactiveAgent VARCHAR(1) = 'N' --Y 包含不活躍戶口
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	/*  --for xml
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wAgentCode_Old nvarchar(20) ,
		wAgentCName Nvarchar(50),
		wAgentType varchar(10),
		wAccountType varchar(10),
		wWillUp varchar(1),
		wWillUpAccountType  varchar(10),
		wWillUpRollingAmtHKD  NUMERIC(18,4),
		wWillUpMoreRollingAmtHKD NUMERIC(18,4),
		wToNextGadePercent  NUMERIC(18,4),
		wWillDown varchar(1),
		wWillDownAccountType varchar(10),
		wWillDownRollingAmtHKD NUMERIC(18,4),
		wWillDownMoreRollingAmtHKD NUMERIC(18,4),
		wToKeepGadePercent NUMERIC(18,4),
		wMDFollowTeamName nvarchar(200),
		wMDFollowUserName  nvarchar(200),
		wVIPFollowTeamName  nvarchar(200),
		wVIPFollowUserName nvarchar(200)
	)
	select * from @sRtn;return; 
	--*/

	DECLARE @sYearMth VARCHAR(6) = CONVERT(VARCHAR(6),ISNULL(@pDate,dbo.fnUTC8Now()),112);

	CREATE TABLE #sAgentAccountTypeCall(
		wRowIndex INT , --用於查回自己方便一些
		wAgentCodeIn VARCHAR(14),
		wDate	   DATE, --當前的日期
		wAgentType  VARCHAR(15),
		wRuleGroup VARCHAR(14),--GAMBLER/AGENT/SHARE
		wYearMth  VARCHAR(6),--當前的年月, wAccountType_Snapshot會用這個Check			
		wHasUpdate VARCHAR(1),--Y/N  需要升降級或更新
		wIsNeedUpDown VARCHAR(1),--Y/N 需要升降級
		wIsNeedRefreshDate VARCHAR(1),----Y/N 需要更新日期
		wRuleCheckType_Cal VARCHAR(50),--中的Rule
		wYearMth_Cal  VARCHAR(6),--中Rule的年月
		wAccountType_Org VARCHAR(10),--AccountType, 當前的
		wAccountType_Cal VARCHAR(10),--AccountType,實時算的, 不考慮過期問題, 未過期的, 降級的, 同時會顯示爲階級的.
		wAccountType_New VARCHAR(10), --AccountType,新的, 加上過期處理, 未過期的, 不變.
		wRollingAmtHKD_Month  NUMERIC(18,4), --月結的轉碼
		wRollingAmtHKD_OneGame NUMERIC(18,4), --單場的轉碼
		wRollingDay  INT,--轉碼天數(用於代理)
		wIOUOverDay	 INT, --欠M天數(用於股東)			
		wRollingAmtHKD_Month_In_Cal  NUMERIC(18,4), --中的Rule層級需要的--月結的轉碼
		wRollingAmtHKD_OneGame_In_Cal NUMERIC(18,4), --中的Rule層級需要的--單場的轉碼
		wRollingDay_In_Cal  INT,--中的Rule層級需要的--轉碼天數(用於代理)
		wIOUOverDay_In_Cal	 INT, --中的Rule層級需要的--欠M天數(用於股東)
		wMemberDate_Org DATETIME2(7),--會籍日期, 當前的
		wMemberDate_Cal DATETIME2(7),--會籍日期, 實時算的
		wMemberDate_New DATETIME2(7),----會籍日期, 新的
		wLevelDate_Org DATETIME2(7),---層級日期,當前的
		wLevelDate_Cal DATETIME2(7),---層級日期,實時算的
		wLevelDate_New DATETIME2(7), --層級日期,新的
		wAccountTypeGroup_Org VARCHAR(1), ---舊的AccountType的第一個字母  N/A/S
		wAccountTypeGroup_AgentType VARCHAR(1),--現在的身份 G/A/S
		wAccountTypeGroup_Cal VARCHAR(1), ---計算的AccountType的第一個字母  N/A/S
		wAccountTypeGroup_New VARCHAR(1), ---新的AccountType的第一個字母  N/A/S
		wRuleGade_Org INT,--舊的級別Gade
		wRuleGade_Cal INT,--計算的級別Gade
		wRuleGade_New INT,--新的級別Gade(加上過期)
		wComingDegradeDay  INT,--多少天後會降級(未達到維持層級,計算還有多少天會過期)
		wNeedRollingAmtHKD_OneGame_ToNextGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，即晉升 200萬
		wMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --月結前多轉碼達等值港幣[XXX萬]，即晉升  3000萬
		wThisGameMoreRollingAmtHKD_ToNextGade NUMERIC(18,4), --本場轉碼達等值港幣[XXX萬]，即晉升(wNeedRollingAmtHKD_OneGame_ToNextGade &  wThisGameMoreRollingAmtHKD_ToNextGade取最小)
		wNeedRollingAmtHKD_OneGame_ToKeepGade NUMERIC(18,4), --單場轉碼達等值港幣[XXX萬]，便能保持
		wMoreRollingAmtHKD_ToKeepGade NUMERIC(18,4), --月結前需多轉碼等值港幣[XXX萬]， 便能保持
		wNewRuleRid BIGINT, --中的Rule
		wYearMth_CheckIn VARCHAR(6) --CheckIn的月份,CheckIn後會籍日
	);
	CREATE INDEX idx_AgentAccountTypeCall_wAgentCodeIn ON #sAgentAccountTypeCall(wAgentCodeIn);

	CREATE TABLE #sAgentLstTemp(
		wAgentCodeIn VARCHAR(14)	
	);
	CREATE INDEX idx_AgentLstTemp_wAgentCodeIn ON #sAgentLstTemp(wAgentCodeIn);
	
	--外線Line
	CREATE TABLE #sOtherLine_rpt(
		wLineGrp	NVARCHAR(10)
	)

	--先取得外線戶口
	INSERT INTO  #sOtherLine_rpt(wLineGrp)
		SELECT wLineGrp FROM Rollsmary.[dbo].[fnAgentAccountTypeUpDownV4OtherLine]();


	--get agent
	INSERT INTO #sAgentLstTemp(wAgentCodeIn)
	SELECT wAgentCodeIn
		FROM mAgent ma
		LEFT JOIN #sOtherLine_rpt sol ON (ma.wLineGrp = sol.wLineGrp OR ma.wShareGrp = sol.wLineGrp) AND ma.wShareGrp NOT IN('OJ')
		WHERE ma.wAgentLevel >= 3 AND wType = 'AGENT'
			AND (ma.wStatus = 'A' OR (ma.wStatus = 'I' AND ISNULL(@pIncludeInactiveAgent,'') = 'Y'))
			AND sol.wLineGrp IS NULL
			--2020-06-04_14:30:04以下寫法不正確， 更改爲Join #sOtherLine
			--AND ISNULL(ma.wLineGrp,'') NOT IN (SELECT wLineGrp FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()) 
			--AND ISNULL(ma.wViewGrp,'') NOT IN (SELECT wLineGrp FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine())
			AND ma.wAgentCodeIn NOT IN ('5000013343','9500026158')
			AND ma.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM mAgentIdentity WHERE wType = 'COMPANY_ACCT' AND wValue = 'Y')
			AND (ma.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

	IF @pAgentCodeIn = ''
	BEGIN
		 --	2020-05-06_15:29:30 由於出所有戶口的Report要RUN很久， 所以改每天8:00 預先RUN一次， 查所有戶口時， Get 預先Gen的([util].[GenRptAccTypeWillUpDnDataV4])

		 --因爲是預先 Gen的, 所以取當月(後面會用這個Data來對比)
		 SET  @sYearMth  = CONVERT(VARCHAR(6),dbo.fnUTC8Now(),112);
		 

		INSERT INTO #sAgentAccountTypeCall(wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, 
			wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
			SELECT rtpd.wRowIndex, rtpd.wAgentCodeIn, rtpd.wDate, rtpd.wAgentType, rtpd.wRuleGroup, rtpd.wYearMth, rtpd.wHasUpdate, rtpd.wIsNeedUpDown, rtpd.wIsNeedRefreshDate, rtpd.wRuleCheckType_Cal, 
			rtpd.wYearMth_Cal, rtpd.wAccountType_Org, rtpd.wAccountType_Cal, rtpd.wAccountType_New, rtpd.wRollingAmtHKD_Month, rtpd.wRollingAmtHKD_OneGame, rtpd.wRollingDay, rtpd.wIOUOverDay, 
			rtpd.wRollingAmtHKD_Month_In_Cal, rtpd.wRollingAmtHKD_OneGame_In_Cal, rtpd.wRollingDay_In_Cal, rtpd.wIOUOverDay_In_Cal, rtpd.wMemberDate_Org, rtpd.wMemberDate_Cal, 
			rtpd.wMemberDate_New, rtpd.wLevelDate_Org, rtpd.wLevelDate_Cal, rtpd.wLevelDate_New, rtpd.wAccountTypeGroup_Org, rtpd.wAccountTypeGroup_AgentType, rtpd.wAccountTypeGroup_Cal, 
			rtpd.wAccountTypeGroup_New, rtpd.wRuleGade_Org, rtpd.wRuleGade_Cal, rtpd.wRuleGade_New, rtpd.wComingDegradeDay, rtpd.wNeedRollingAmtHKD_OneGame_ToNextGade,
			 rtpd.wMoreRollingAmtHKD_ToNextGade, rtpd.wThisGameMoreRollingAmtHKD_ToNextGade, rtpd.wNeedRollingAmtHKD_OneGame_ToKeepGade, rtpd.wMoreRollingAmtHKD_ToKeepGade, 
			 rtpd.wNewRuleRid, rtpd.wYearMth_CheckIn
			FROM Rollsmary_Sync.dbo.eRptAccTypeWillUpDnDataV4 AS rtpd;

	END
	ELSE
    BEGIN
		INSERT INTO #sAgentAccountTypeCall (wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, 
				wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
		EXEC RollsMary.spa.CalAgentAccountTypeUpDownV4 @pAgentCodeIn, @pDate; 
	END
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT maf.wAgentCodeIn,md.wCode AS wDeptCode,mt.wName AS wTeamName,mu.wCName AS wUserCName,wLocation = CASE WHEN mt.wLocation = 'macau' THEN N'澳門(主)' ELSE N'海外(主)' END
		FROM RollsMary.dbo.mAgentFollow maf WITH(NOLOCK)
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
		--INNER JOIN #sAgentAccountTypeCall ac ON ac.wAgentCodeIn = maf.wAgentCodeIn
		INNER JOIN #sAgentLstTemp alt ON alt.wAgentCodeIn = maf.wAgentCodeIn
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept IN ('DEVELOP','HOUSEKEEPER') AND
			  mafd.wIsMainInCharge = 'Y' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = '' 
	)
	SELECT * INTO #sAgentFollowTemp FROM cteAgentFollow caf

	;WITH cteAccTypeWillUpDn AS ( 
		SELECT ma.wAgentCodeIn,ma.wAgentCode_Old,ma.wCName AS wAgentCName,ac.wAgentType,ma.wAccountType,
			  wWillUp = CASE WHEN ma.wAccountType IN ('N01','G06','A04','S02') THEN  'N' WHEN (wRollingAmtHKD_Month / (aaru.RollingUpAmt10K * 10000)) >= 0.8 THEN 'Y' ELSE 'N' END,
			  wWillUpAccountType = LEFT(ma.wAccountType,1)+ '0' + CONVERT(VARCHAR,RIGHT(ma.wAccountType,1) + 1),
			  wWillUpRollingAmtHKD = ISNULL(ac.wRollingAmtHKD_Month,0),
			  wWillUpMoreRollingAmtHKD = ISNULL(ac.wMoreRollingAmtHKD_ToNextGade,0),
			  wToNextGadePercent = (ac.wRollingAmtHKD_Month / (aaru.RollingUpAmt10K * 10000)),
			  wWillDown = CASE WHEN ma.wAccountType IN ('N01','G01','A01','S01') THEN  'N' WHEN ISNULL(ac.wMoreRollingAmtHKD_ToKeepGade,0) > 0 AND @sYearMth = CONVERT(VARCHAR(6),ac.wLevelDate_Org,112) THEN 'Y' ELSE 'N' END,
			  wWillDownAccountType = ac.wAccountType_Cal,
			  wWillDownRollingAmtHKD = aard.RollingUpAmt10K * 10000 - ISNULL(ac.wMoreRollingAmtHKD_ToKeepGade,0),
              wWillDownMoreRollingAmtHKD =  ISNULL(ac.wMoreRollingAmtHKD_ToKeepGade,0),
			  wToKeepGadePercent = ((aard.RollingUpAmt10K * 10000 - ISNULL(ac.wMoreRollingAmtHKD_ToKeepGade,0)) / aard.RollingUpAmt10K * 10000),
			  wMDFollowTeamName = ISNULL((SELECT wTeamName + ',' FROM #sAgentFollowTemp WHERE wAgentCodeIn = ac.wAgentCodeIn AND wDeptCode = 'DEVELOP' GROUP BY wTeamName,wLocation ORDER BY wLocation FOR XML PATH('')),''),
			  wMDFollowUserName = ISNULL((SELECT wLocation + wUserCName + ',' FROM #sAgentFollowTemp WHERE wAgentCodeIn = ac.wAgentCodeIn AND wDeptCode = 'DEVELOP'  ORDER BY wLocation  FOR XML PATH('')),''),
			  wVIPFollowTeamName = ISNULL((SELECT wTeamName + ',' FROM #sAgentFollowTemp WHERE wAgentCodeIn = ac.wAgentCodeIn AND wDeptCode = 'HOUSEKEEPER' GROUP BY wTeamName,wLocation  ORDER BY wLocation  FOR XML PATH('')),''),
			  wVIPFollowUserName = ISNULL((SELECT wLocation + wUserCName + ',' FROM #sAgentFollowTemp WHERE wAgentCodeIn = ac.wAgentCodeIn AND wDeptCode = 'HOUSEKEEPER'  ORDER BY wLocation FOR XML PATH('')),'')
		FROM #sAgentAccountTypeCall ac
		INNER JOIN dbo.mAgent ma ON ac.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN #sAgentLstTemp alt ON alt.wAgentCodeIn = ac.wAgentCodeIn
		LEFT JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aaru ON aaru.AccountType = (LEFT(ma.wAccountType,1) + '0' + CONVERT(VARCHAR,RIGHT(ma.wAccountType,1) + 1)) AND aaru.RuleCheckType IN ('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU')
		LEFT JOIN SUNERP.dbo.AgentAccTypeUpDownRule AS aard ON aard.AccountType = ma.wAccountType AND aard.RuleCheckType IN ('MONTH_ROLLING','MONTH_ROLLING_WITH_DOWNLINE','ROLLING_WITH_DOWNLINE_IOU')
	)
	SELECT wAgentCodeIn,wAgentCode_Old,wAgentCName,wAgentType,wAccountType,wWillUp,
	       wWillUpAccountType = IIF(wWillUp = 'Y',wWillUpAccountType, null),
		   wWillUpRollingAmtHKD = IIF(wWillUp = 'Y',wWillUpRollingAmtHKD, null),
		   wWillUpMoreRollingAmtHKD = IIF(wWillUp = 'Y',wWillUpMoreRollingAmtHKD, null),
		   wToNextGadePercent = IIF(wWillUp = 'Y',wToNextGadePercent, null),
		   wWillDown,
		   wWillDownAccountType = IIF(wWillDown = 'Y',wWillDownAccountType, null),
		   wWillDownRollingAmtHKD = IIF(wWillDown = 'Y',wWillDownRollingAmtHKD, null),
		   wWillDownMoreRollingAmtHKD = IIF(wWillDown = 'Y',wWillDownMoreRollingAmtHKD, null),
		   wToKeepGadePercent = IIF(wWillDown = 'Y',wToKeepGadePercent, null),
		   wMDFollowTeamName = IIF(wMDFollowTeamName = '','',SUBSTRING(wMDFollowTeamName,1,LEN(wMDFollowTeamName)-1)),
		   wMDFollowUserName = IIF(wMDFollowUserName = '','',SUBSTRING(wMDFollowUserName,1,LEN(wMDFollowUserName)-1)),
		   wVIPFollowTeamName = IIF(wVIPFollowTeamName = '','',SUBSTRING(wVIPFollowTeamName,1,LEN(wVIPFollowTeamName)-1)),
		   wVIPFollowUserName = IIF(wVIPFollowUserName = '','',SUBSTRING(wVIPFollowUserName,1,LEN(wVIPFollowUserName)-1))
	FROM cteAccTypeWillUpDn
	WHERE ISNULL(@pSearchType,'') = ''
	  OR (wWillUp = 'Y' AND ISNULL(@pSearchType,'') IN ('U','UD')) 
	  OR (wWillDown = 'Y' AND ISNULL(@pSearchType,'') IN ('D','UD')) 
    ORDER BY wWillUp DESC,wWillDown DESC
	  

    IF OBJECT_ID('tempdb..#sAgentLstTemp') IS NOT NULL
		DROP TABLE #sAgentLstTemp
    IF OBJECT_ID('tempdb..#sAgentAccountTypeCall') IS NOT NULL
		DROP TABLE #sAgentAccountTypeCall
	IF OBJECT_ID('tempdb..#sAgentFollowTemp') IS NOT NULL
		DROP TABLE #sAgentFollowTemp
	IF OBJECT_ID('tempdb..#sOtherLine_rpt') IS NOT NULL
		DROP TABLE #sOtherLine_rpt;
END
  
GO
