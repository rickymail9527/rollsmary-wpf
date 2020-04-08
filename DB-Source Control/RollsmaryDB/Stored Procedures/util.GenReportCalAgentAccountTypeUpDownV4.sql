SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [util].[GenReportCalAgentAccountTypeUpDownV4]
(
	@pIsReadOnly VARCHAR(1) = 'Y' --Y/N  Y時不會Log下面,  N時會Log到RollsMary_Sync.dbo.eCalAgentAccountTypeUpDownLog
	/*
	OP#34719 FEATURE [新會籍] gen 一份報表給各大部門對比會籍
	2019-10-29_19:11:24 加上wYearMth_CheckIn
	exec  [util].[GenReportCalAgentAccountTypeUpDownV4] 'Y'  --ReadOnly
	exec  [util].[GenReportCalAgentAccountTypeUpDownV4] 'N'  --會寫Log

	SELECT COUNT(1)  FROM  RollsMary_Sync.dbo.eCalAgentAccountTypeUpDownLog

*/
)


AS
BEGIN
	DECLARE  	@pAgentList AS NVARCHAR(max),
				@pDate DATE = EOMONTH(dbo.fnUTC8Now()), -- null就Get今日
				@pFilterJson  NVARCHAR(MAX)  = N'{"IsFirstRun":"Y"}';

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBatchNo int;

	CREATE TABLE #sCalAgentAccountTypeUpDownV4RtnList (
			wRowIndex	INT, --用於查回自己方便一些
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
			wYearMth_CheckIn VARCHAR(6) --CheckIn的月份,CheckIn後會籍日期跟着CheckIn的月份更新,  本月+6個月
		);

	CREATE TABLE #sLookUp (
		wCode VARCHAR(30),
		wTitle NVARCHAR(50),
		wSeqNo  int
	);
      
	CREATE TABLE #sWrittenLang  (
		wLangCode varchar(50),
		wTitle   nvarchar(50)
	);

	INSERT INTO #sWrittenLang(wLangCode, wTitle)
	VALUES('HKG', -- wLangCode - varchar(50)
	N'中文' -- wTitle - nvarchar(50)
	    ),('CHN',N'中文'),('ENG',N'英文'),('KOR',N'韓文'),('TH',N'泰文'),('JPN',N'日文')

   DECLARE	@sLongTermDateTime	DATETIME2(7) = '2099-12-31 23:59:59';


	INSERT INTO #sLookUp(wCode, wTitle, wSeqNo)
	VALUES
	( '1', N'太陽客戶', 1 ), 
	( '2', N'金太陽', 2 ), 
	( '3', N'卓越', 3 ), 
	( '4', N'非凡', 4 ), 
	( '5', N'奇蹟', 5 ), 
	( '6', N'傳奇', 6 ), 
	( '7', N'至尊', 7 ), 
	( 'A01', N'尊盈-太陽', 1 ), 
	( 'A02', N'尊盈-金太陽', 2 ), 
	( 'A03', N'尊盈-卓越', 3 ), 
	( 'A04', N'尊盈-至尊', 4 ), 
	( 'G01', N'尊悅-新星', 1 ), 
	( 'G02', N'尊悅-明星', 2 ), 
	( 'G03', N'尊悅-明星+', 3 ), 
	( 'G04', N'尊悅-星級', 4 ), 
	( 'G05', N'尊悅-星級+', 5 ), 
	( 'G06', N'尊悅-王者', 6 ), 
	( 'GOLDEN', N'金咭戶', 4 ), 
	( 'N01', N'尊華-尊華會', 1 ), 
	( 'NORMAL', N'基本戶', 1 ), 
	( 'S01', N'尊皇-股東', 1 ), 
	( 'S02', N'尊皇-非凡股東', 2 ), 
	( 'VIP', N'VIP', 2 ), 
	( 'VVIP', N'VVIP', 3 )

	IF ISNULL(@pIsReadOnly,'N') <> 'Y'
	BEGIN
		EXEC Rollsmary.dbo.spaNextSeq @pCompNo = 10, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;
	END
		INSERT INTO #sCalAgentAccountTypeUpDownV4RtnList(wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
			wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal,
			wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, 
			wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
		--EXEC  [spa].[CalAgentAccountTypeUpDownV4] '',NULL,N'{"IsFirstRun":"Y"}'
		EXEC  Rollsmary.[spa].[CalAgentAccountTypeUpDownV4] @pAgentList,@pDate,@pFilterJson

		IF ISNULL(@pIsReadOnly,'N') <> 'Y'
		BEGIN
			--寫Log
		   ;WITH cteUpdateAgentList AS (
						SELECT @sNow AS wCurDateTime, @sBatchNo AS wBatchNo, @pAgentList AS wFilterAgentCodeIn, @pFilterJson AS wFilterJson,@pDate AS wFilterDate,
						 'Y' AS wIsFirstRun,
						 sualg.wAgentCodeIn,sualg.wNewRuleRid, sualg.wDate, sualg.wAgentType, sualg.wRuleGroup, sualg.wYearMth,
						sualg.wHasUpdate,  sualg.wYearMth_Cal, sualg.wYearMth_CheckIn, sualg.wAccountType_Org, sualg.wAccountType_New, sualg.wMemberDate_Org,sualg.wMemberDate_New,sualg.wLevelDate_Org,sualg.wLevelDate_New,
						sualg.wRollingAmtHKD_Month, sualg.wRollingAmtHKD_OneGame, sualg.wRollingDay, sualg.wIOUOverDay,	 
			
						sualg.wIsNeedUpDown, sualg.wIsNeedRefreshDate, 
						sualg.wRuleCheckType_Cal, sualg.wAccountType_Cal,sualg.wRollingAmtHKD_Month_In_Cal, sualg.wRollingAmtHKD_OneGame_In_Cal, sualg.wRollingDay_In_Cal, sualg.wIOUOverDay_In_Cal, sualg.wMemberDate_Cal, 
						 sualg.wLevelDate_Cal,  sualg.wAccountTypeGroup_Org, sualg.wAccountTypeGroup_AgentType, sualg.wAccountTypeGroup_Cal, 
						sualg.wAccountTypeGroup_New, sualg.wRuleGade_Org, sualg.wRuleGade_Cal, sualg.wRuleGade_New, sualg.wComingDegradeDay, sualg.wNeedRollingAmtHKD_OneGame_ToNextGade, 
						sualg.wMoreRollingAmtHKD_ToNextGade, sualg.wThisGameMoreRollingAmtHKD_ToNextGade, sualg.wNeedRollingAmtHKD_OneGame_ToKeepGade,
						sualg.wMoreRollingAmtHKD_ToKeepGade
					FROM #sCalAgentAccountTypeUpDownV4RtnList sualg
					)
	 				INSERT INTO RollsMary_Sync.dbo.eCalAgentAccountTypeUpDownLog(wCurDateTime, LogDataSource, wBatchNo, wFilterAgentCodeIn, wFilterJson, wFilterDate, wIsFirstRun, wAgentCodeIn, wNewRuleRid, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wYearMth_Cal, wYearMth_CheckIn, wAccountType_Org, wAccountType_New, wMemberDate_Org, wMemberDate_New, wLevelDate_Org, wLevelDate_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, 
						wAccountType_Cal, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Cal, wLevelDate_Cal, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade)

					 SELECT  u.wCurDateTime, 'GenReport' ,u.wBatchNo, u.wFilterAgentCodeIn, u.wFilterJson, u.wFilterDate, u.wIsFirstRun, u.wAgentCodeIn, u.wNewRuleRid, u.wDate, u.wAgentType, u.wRuleGroup, u.wYearMth, u.wHasUpdate, u.wYearMth_Cal,u.wYearMth_CheckIn, u.wAccountType_Org, u.wAccountType_New, u.wMemberDate_Org, u.wMemberDate_New, u.wLevelDate_Org, u.wLevelDate_New, u.wRollingAmtHKD_Month, u.wRollingAmtHKD_OneGame, u.wRollingDay, u.wIOUOverDay, u.wIsNeedUpDown, u.wIsNeedRefreshDate, u.wRuleCheckType_Cal, 
					 u.wAccountType_Cal, u.wRollingAmtHKD_Month_In_Cal, u.wRollingAmtHKD_OneGame_In_Cal, u.wRollingDay_In_Cal, u.wIOUOverDay_In_Cal, u.wMemberDate_Cal, u.wLevelDate_Cal, u.wAccountTypeGroup_Org, u.wAccountTypeGroup_AgentType, u.wAccountTypeGroup_Cal, u.wAccountTypeGroup_New, u.wRuleGade_Org, u.wRuleGade_Cal, u.wRuleGade_New, u.wComingDegradeDay, u.wNeedRollingAmtHKD_OneGame_ToNextGade, u.wMoreRollingAmtHKD_ToNextGade, 
					 u.wThisGameMoreRollingAmtHKD_ToNextGade, u.wNeedRollingAmtHKD_OneGame_ToKeepGade, u.wMoreRollingAmtHKD_ToKeepGade 
			
						FROM cteUpdateAgentList u	;	
		END


	;WITH cteRtnList AS (
		SELECT r.wDate AS N'計算日期',r.wAgentCodeIn,ma.wAgentCode,ma.wCName, ma.wAgentLevel,ma.wWrittenLang,ma.wAgentType, ma.wStatus,
			   r.wAccountType_Org AS wAccountTypeFm, sluOrg.wTitle AS wAccountTypeFmName,
			   r.wAccountType_New AS wAccountTypeTo, sluNew.wTitle AS wAccountTypeToName,
			   upLvl.wAgentCode AS wLvlAgentCode, upLvl.wCName AS wLvlCName, upLvl.wAgentType AS  wLvlAgentType, swl.wTitle AS smsWLang,
			  CAST(IIF(r.wMemberDate_New = @sLongTermDateTime,NULL, r.wMemberDate_New) AS DATE) N'會籍日期',CAST(IIF(r.wLevelDate_New = @sLongTermDateTime,NULL,r.wLevelDate_New) AS DATE) N'級別日期',
			  r.wYearMth_CheckIn AS N'最近CheckIn的月份', r.wYearMth_Cal AS N'符合的月份', r.wRuleCheckType_Cal AS N'中的Rule', r.wRollingAmtHKD_Month AS N'201910RollingMonth', r.wRollingAmtHKD_OneGame AS N'201910OneGame', r.wRollingDay, r.wIOUOverDay AS Max_IOUOverDay_Downline  
			   
			FROM #sCalAgentAccountTypeUpDownV4RtnList r
			LEFT JOIN Rollsmary.dbo.mAgent AS ma ON r.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN #sLookUp AS sluOrg  ON r.wAccountType_Org = sluOrg.wCode
			LEFT JOIN #sLookUp AS sluNew ON r.wAccountType_New = sluNew.wCode
			LEFT JOIN dbo.mAgent AS upLvl ON  ma.wUpLvlAgentCodeIn = upLvl.wAgentCodeIn
			LEFT JOIN  #sWrittenLang AS swl ON ma.wWrittenLang = swl.wLangCode

	)
	SELECT *  
		FROM cteRtnList r
		ORDER BY r.wAgentCode;


	IF OBJECT_ID('tempdb..#sCalAgentAccountTypeUpDownV4RtnList')  IS NOT NULL
		DROP TABLE #sCalAgentAccountTypeUpDownV4RtnList;
	IF OBJECT_ID('tempdb..#sLookUp') IS NOT NULL
		DROP TABLE #sLookUp;
	IF OBJECT_ID('tempdb..#sWrittenLang') IS NOT NULL
		DROP TABLE #sWrittenLang;
END
GO
