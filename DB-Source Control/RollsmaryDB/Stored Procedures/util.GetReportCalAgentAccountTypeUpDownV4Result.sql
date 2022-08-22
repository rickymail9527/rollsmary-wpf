SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [util].[GetReportCalAgentAccountTypeUpDownV4Result]
(
/*
 exec  [util].[GetReportCalAgentAccountTypeUpDownV4Result] 4146
*/
   @pBatchNo INT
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

	  ;WITH cteCurrentAgentAccountTypeUpdDt AS (
			SELECT
					eaattv.wAgentCodeIn,
					MAX(eaattv.wUpdDt) AS wUpdDt
			FROM dbo.eAgentAccountTypeTranV2 eaattv
			INNER JOIN  Rollsmary_Sync.dbo.eCalAgentAccountTypeUpDownLog srl ON srl.wAgentCodeIn = eaattv.wAgentCodeIn
			WHERE srl.wBatchNo = @pBatchNo
			GROUP BY
					eaattv.wAgentCodeIn
		)
		,cteCurrentAgentAccountTypeList AS (
			SELECT caad.wAgentCodeIn,eaattv.wAccountTypeTo,eaattv.wMemberDate,eaattv.wLevelDate
				FROM cteCurrentAgentAccountTypeUpdDt caad
				INNER JOIN dbo.eAgentAccountTypeTranV2 eaattv
						ON eaattv.wAgentCodeIn = caad.wAgentCodeIn
						AND eaattv.wUpdDt = caad.wUpdDt
		),cteResult AS (
		 SELECT ecaatudl.RowID, ecaatudl.wCurDateTime, ecaatudl.LogDataSource, ecaatudl.wBatchNo, ecaatudl.wFilterAgentCodeIn, ecaatudl.wFilterJson, ecaatudl.wFilterDate, ecaatudl.wIsFirstRun, ecaatudl.wAgentCodeIn, ecaatudl.wNewRuleRid,
		 ecaatudl.wDate, ecaatudl.wAgentType, ecaatudl.wRuleGroup, ecaatudl.wYearMth, ecaatudl.wHasUpdate, ecaatudl.wYearMth_Cal, ecaatudl.wYearMth_CheckIn, ecaatudl.wAccountType_Org, 
		 wAccountType_New = ma.wAccountType,
		 ecaatudl.wMemberDate_Org, 
		 wMemberDate_New =  ca.wMemberDate, ecaatudl.wLevelDate_Org, 
		 wLevelDate_New =ca.wLevelDate, ecaatudl.wRollingAmtHKD_Month, ecaatudl.wRollingAmtHKD_OneGame, ecaatudl.wRollingDay, ecaatudl.wIOUOverDay, ecaatudl.wIsNeedUpDown, ecaatudl.wIsNeedRefreshDate, ecaatudl.wRuleCheckType_Cal, ecaatudl.wAccountType_Cal, ecaatudl.wRollingAmtHKD_Month_In_Cal, ecaatudl.wRollingAmtHKD_OneGame_In_Cal, ecaatudl.wRollingDay_In_Cal, ecaatudl.wIOUOverDay_In_Cal, ecaatudl.wMemberDate_Cal, ecaatudl.wLevelDate_Cal, ecaatudl.wAccountTypeGroup_Org, ecaatudl.wAccountTypeGroup_AgentType, ecaatudl.wAccountTypeGroup_Cal, ecaatudl.wAccountTypeGroup_New, ecaatudl.wRuleGade_Org, ecaatudl.wRuleGade_Cal, ecaatudl.wRuleGade_New, ecaatudl.wComingDegradeDay, ecaatudl.wNeedRollingAmtHKD_OneGame_ToNextGade, ecaatudl.wMoreRollingAmtHKD_ToNextGade, ecaatudl.wThisGameMoreRollingAmtHKD_ToNextGade, ecaatudl.wNeedRollingAmtHKD_OneGame_ToKeepGade, ecaatudl.wMoreRollingAmtHKD_ToKeepGade
			FROM Rollsmary_Sync.dbo.eCalAgentAccountTypeUpDownLog AS ecaatudl
			LEFT JOIN  cteCurrentAgentAccountTypeList ca ON ecaatudl.wAgentCodeIn = ca.wAgentCodeIn
			LEFT JOIN  Rollsmary.dbo.mAgent AS ma ON ecaatudl.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ecaatudl.wBatchNo = @pBatchNo
		) 
		INSERT INTO #sCalAgentAccountTypeUpDownV4RtnList(wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
			wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal,
			wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, 
			wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
		--EXEC  [spa].[CalAgentAccountTypeUpDownV4] '',NULL,N'{"IsFirstRun":"Y"}'
		SELECT  r.RowID AS wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
			wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal,
			wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, 
			wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn
			FROM cteResult r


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
