SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [spq].[GetAgentAcctTypeGamblerOneGameRollingV4]
 (
	/*
		OP#35026, OP#36675  取得玩家單場轉碼	
	*/
	@pGamblersList NVARCHAR(MAX),
	@pDate  	DATETIME2(7) = null,	    
	@pTestMode  INT = 0,--0 r
	@pIsRtnDtl  CHAR(1) = 'Y',-- Y/N
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
/*
2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加wUpdCompNo,wUpdCageCodeIn
2020-02-05_14:54:56 OP#36675 會籍計算eRollTran, mAgentBalRollingDay, mAgentBalRollingMonth, Exclude Program Rolling(Rolling/本金/輸嬴數)
2020-01-04_07:39:42 更新


exec  [spq].[GetAgentAcctTypeGamblerOneGameRollingV4] 
		N'[{"AgentCodeIn":"2100043860","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"10000000010002"},
			{"AgentCodeIn":"10000000010090"}]'
	    , null,0,'','Y',''

exec  [spq].[GetAgentAcctTypeGamblerOneGameRollingV4] 
		N'[{"AgentCodeIn":"2100043860","RollDateTimeStartGreaterThan":"2019-11-20 10:30:29","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G03", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"10000000010002"},
			{"AgentCodeIn":"10000000010090"}]'
	    ,null ,0,'','Y'


exec  [spq].[GetAgentAcctTypeGamblerOneGameRollingV4] 
		N'[{"AgentCodeIn":"2100043860","RollDateTimeStartGreaterThan":"2019-02-10 00:31:01.6606020","RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G02", "AccountTypeMax":"G06"},
		{"AgentCodeIn":"10000000010090"},
		{"AgentCodeIn":"9500031227"}]',
	    null,0,'','Y'

exec  [spq].[GetAgentAcctTypeGamblerOneGameRollingV4] 
	N'[{"AgentCodeIn":"3600020017","RollDateTimeStartGreaterThan":"2016-01-01 00:31:01.6606020",
		"RollDateTimeEnd":"2019-12-17 10:30","AccountTypeMin":"G02", "AccountTypeMax":"G06"}]',
	    '2016-01-30',10,'','Y'

	
*/
 )
AS
BEGIN

   -----Declare Table----------------
	BEGIN

		DECLARE @sNow                   DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
				@sLongTermDateTime      DATETIME2(7) = '2099-12-31 23:59:59', --永久用2099
				@sNullDateUseMinCompare DATE         = '1900-01-01', --爲了方便處理包括null值的Data的對比是否相等, 加上了Min date
				@sLoopMth				INT			= 10,
				@sLastUpdNow			DATETIME2(7) = dbo.fnUTC8Now(), 
				@s10K					NUMERIC(18,4) = 10000,--萬
				@sIsCalDateInLastDayOfMonth     VARCHAR(1),--Y/N 如果@pDate是一個月最後一日,則到期日爲今天的不算, 並且有效期改爲按日對比
				@sMinRollingOneGame NUMERIC(18,4) = 2000000.0000 --單場最小, 用於查詢單場時縮小範圍

		 SET @pDate  = ISNULL(@pDate, @sNow);
		 SET @sIsCalDateInLastDayOfMonth =  IIF(DATEDIFF(DAY,EOMONTH(@pDate), @pDate) = 0, 'Y','N'); --Check是否是一個月最後一天
		--玩家AgentList
		CREATE TABLE #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4
			(
				ParamInSeq                   INT         IDENTITY(1, 1),
				AgentCodeIn                  VARCHAR(14),
				ParamInRank                  INT,
				RollDateTimeStartGreaterThan DATETIME2(7),
				RollDateTimeEnd              DATETIME2(7),
				AccountTypeMin               VARCHAR(10)
					DEFAULT ('G02'), ---G02, 用於計算升級
				AccountTypeMax               VARCHAR(10)
					DEFAULT ('G06') --G06
			);
		CREATE  INDEX IDX_GamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 ON #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn);
		
		
		CREATE TABLE #sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4 (
			wAgentCodeIn VARCHAR(14),
			wTranNo VARCHAR(14),
			wYearMth VARCHAR(6),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18,4)
		);
		
		CREATE TABLE #sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4 (
			wAgentCodeIn VARCHAR(14),
			wTranNo VARCHAR(14),
			wYearMth VARCHAR(6),
			wOutDateTime DATETIME2(7),
			wRollingAmtHKD_OneGame NUMERIC(18,4)
		);

		CREATE TABLE #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4
		(
			RowIndex					 BIGINT IDENTITY(1, 1), --用於查回自己方便一些
			AgentCodeIn                  VARCHAR(14),
			RsIsMain					 CHAR(1) DEFAULT('N'),
			RecIsUpLevel                 CHAR(1), --Y/N
			RecIsUpMaxLevel             CHAR(1), --Y/N
			RankByAgent                  BIGINT,
			RollTranDtlRid               BIGINT,
			TranNo                       VARCHAR(14),
			WDate                        DATE,
			CompNo                       INT,
			CageCodeIn                   VARCHAR(14),
			YearMth                      VARCHAR(6),
			RollDateTime                 DATETIME2(7),
			OutDateTime					 DATETIME2(7),
			RollingAmtHKD                NUMERIC(38, 6)  DEFAULT(0),
			RollingAmtHKD_OneGame		 NUMERIC(38, 6),
			TotRollingAmtHKD              NUMERIC(38, 6)  DEFAULT(0),
			Rule_RollingUpAmt				NUMERIC(38, 6),
			UpToAccountType              VARCHAR(10),
			TotRollingAmtHKDDesc		 NVARCHAR(50),
			Rule_RollingUpAmtDesc		 NVARCHAR(50) ,			
			TotRollingAmtHKD_Month        NUMERIC(38, 6)  DEFAULT(0),
			TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6) DEFAULT(0),
			ParamRollDateTimeStartGreaterThan DATETIME2(7),
			ParamRollDateTimeEnd              DATETIME2(7),
			ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
			ParamAccountTypeMax               VARCHAR(10) --G06
		);
		CREATE  INDEX IDX_RtnList_GetAgentAcctTypeGamblerOneGameRollingV4 ON #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn);
		CREATE  INDEX IDX_RtnList_GetAgentAcctTypeGamblerOneGameRollingV4_Rank ON #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn,RankByAgent); 
		CREATE  INDEX IDX_RtnList_GetAgentAcctTypeGamblerOneGameRollingV4_RankByAgent ON #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(RankByAgent); 
		CREATE  INDEX IDX_RtnList_GetAgentAcctTypeGamblerOneGameRollingV4_RowIndex ON #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(RowIndex); 

		
		--用於查最近多少個月
		CREATE TABLE #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4 (
			wYearMth	VARCHAR(6),
			wMthCount	INT
		);

		--轉碼層級Rule
		CREATE TABLE #sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4  (
			RuleGroup VARCHAR(14),
			AccountType VARCHAR(10),
			AccountTypeRuleGade INT,
			RuleCheckType VARCHAR(50),
			RollingUpAmt NUMERIC(18,4),
			RollingUpAmtDesc NVARCHAR(50)
		);
		

		-----取得開數 Agent wRatio =0, 有B數單爲偷食
		CREATE TABLE #sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4 
		(
			AdmissionID BIGINT
		);
	
		 
		----B數要算的公司（只計菲律賓+西港再除以2）
		CREATE TABLE #sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);


	END;
	-----End Declare Table----------------


   -------Param In Handle-----------------
   BEGIN
    
		--取得Json Data
		INSERT INTO #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax)
			 SELECT AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeMin, AccountTypeMax
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeStartGreaterThan DATETIME2(7),
					RollDateTimeEnd DATETIME2(7),
					AccountTypeMin  VARCHAR(10),---G02, 用於計算升級
					AccountTypeMax  VARCHAR(10) --G06
					);


		UPDATE sg
				SET sg.AccountTypeMin = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMin) = 'Y',sg.AccountTypeMin,'G02'),
					sg.AccountTypeMax = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMax) = 'Y',sg.AccountTypeMax,'G06'),
					sg.RollDateTimeEnd = IIF(sg.RollDateTimeEnd IS NULL, @sNow,sg.RollDateTimeEnd)
			FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 sg	
		

		--去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.AccountTypeMin DESC,sg.RollDateTimeStartGreaterThan DESC)
				FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4  WHERE ParamInRank > 1;

		
		--End Json Data

	END

   -------End  Param In Handle-----------------

   --------取得原始Data-----------
   BEGIN

   		-- Get Loop Period, 用於查本月 + 前幾個月
		WHILE @sLoopMth >= 0 BEGIN
			INSERT INTO #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4 (wYearMth, wMthCount)
			SELECT
				CONVERT(VARCHAR(6), CAST(DATEADD(MONTH, @sLoopMth * -1, @pDate) AS DATETIME2), 112), 
				@sLoopMth

			SET @sLoopMth = @sLoopMth -1
		END

		--B數（只計菲律賓+西港再除以2）
		INSERT INTO #sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4(wCompNo, wCageCodeIn)
			SELECT mc.wCompNo,mc.wCageCodeIn		
				FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
				Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
				WHERE (c.wLocationGrp = 'philip02' OR c.wCompNo = 54) AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		DELETE yh
			FROM #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4 AS yh WHERE yh.wMthCount > (IIF(@sIsCalDateInLastDayOfMonth = 'Y', 1,2))
		
		IF @pTestMode = 10
		BEGIN
			SELECT * FROM #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4
		END

		--轉碼Rule
		INSERT INTO #sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4(RuleGroup, AccountType, AccountTypeRuleGade, RuleCheckType, RollingUpAmt, RollingUpAmtDesc)	
		 SELECT RuleGroup, aatudr.AccountType,SUNERP.dbo.fnGetAccountTypeRuleGadeV4(aatudr.AccountType),aatudr.RuleCheckType, aatudr.RollingUpAmt10K * @s10K, SUNERP.dbo.fnFormatAmtMinV4(aatudr.RollingUpAmt10K * @s10K)
			FROM SUNERP.dbo.AgentAccTypeUpDownRule AS aatudr
			WHERE aatudr.RuleGroup = 'GAMBLER' AND aatudr.RuleCheckType = 'ONE_GAME_ROLLING';



   		INSERT INTO #sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4(AdmissionID )
				SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
				FROM SUNERP.dbo.TelebetTran tt
				INNER JOIN #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 AS  sgl ON   tt.AgentCodeIn = sgl.AgentCodeIn
				INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
				INNER JOIN Rollsmary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
				INNER JOIN Rollsmary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
				WHERE ebpta.wRatio = 0;

		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1004';
			SET @sLastUpdNow = GETDATE();
			SELECT * from #sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4;
		END

		--單場原始Data
		;WITH cteAllRollTran AS
			(
				SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, 
				wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime, wProgramCentreRID
				FROM Rollsmary.dbo.eRollTran AS ert WITH (NOLOCK)
				LEFT JOIN #sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4 ttapb
					ON wTelbSessionID = ttapb.AdmissionID
				UNION ALL
				SELECT CASE WHEN vrt.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE vrt.wShowType END AS wShowType, 
					wTranNo, wStatus, wTelbSessionID, wAgentCodeIn, wCurrCode, wOutDateTime, wProgramCentreRID
				FROM Rollsmary.arch.vwRollTran AS vrt WITH (NOLOCK)
					LEFT JOIN #sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4 ttapb
					ON wTelbSessionID = ttapb.AdmissionID
			), cteTranNoOneGame AS (
				SELECT ertd.wTranNo, ertd.wAgentCodeIn
					FROM Rollsmary.dbo.eRollTranDtl AS ertd
					INNER JOIN Rollsmary.dbo.eRollTran AS ert ON ertd.wTranNo = ert.wTranNo
					INNER JOIN  #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4  AS sgl ON sgl.AgentCodeIn = ertd.wAgentCodeIn
					INNER JOIN #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4 AS  syml ON ertd.wYear + ertd.wMonth = syml.wYearMth
					WHERE ert.wStatus = 'C'--已經離場的
						 AND ert.wProgramCentreRID IS NULL ---OP#36675 Exclude Program Rolling(/本金/輸嬴數)
					GROUP BY ertd.wTranNo, ertd.wAgentCodeIn
			)
			,cteRollingOneGame AS(SELECT srtd.wAgentCodeIn, srtd.wTranNo,srtd.wCageCodeIn,MAX(srtd.wYear + srtd.wMonth) AS wYearMth,wOutDateTime = MAX(rt.wOutDateTime),
	    			wRollingAPlayHKD_WithoutInstant = SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END)),
						wRollingBPlayHKD_WithoutInstant =SUM((CASE WHEN ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(srtd.wSettleInstantTranNo, '') <> '', 0, srtd.wRolling * srtd.wFxRate * srtd.wFxRateChip) ELSE 0 END))
				FROM Rollsmary.dbo.eRollTranDtl AS srtd 
				INNER JOIN cteTranNoOneGame ctog ON ctog.wAgentCodeIn = srtd.wAgentCodeIn AND ctog.wTranNo = srtd.wTranNo
				INNER JOIN cteAllRollTran rt ON rt.wTranNo = srtd.wTranNo 
				WHERE rt.wProgramCentreRID IS NULL --OP#36675 Exclude Program Rolling(/本金/輸嬴數)
				GROUP BY srtd.wAgentCodeIn, srtd.wTranNo,srtd.wCageCodeIn
			),
			cteRollingOneGameCal AS (
				SELECT crog.wAgentCodeIn, crog.wTranNo, wYearMth =  MAX(crog.wYearMth), wOutDateTime = MAX(crog.wOutDateTime), 
						wRollingAmtHKD_OneGame = SUM(ISNULL(crog.wRollingAPlayHKD_WithoutInstant,0) + 
														ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,crog.wRollingBPlayHKD_WithoutInstant / 2, 0), 0))
					FROM cteRollingOneGame crog
					LEFT JOIN  #sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4 AS sbpcl ON sbpcl.wCageCodeIn = crog.wCageCodeIn --B數（只計菲律賓+西港再除以2）
					GROUP BY crog.wAgentCodeIn, crog.wTranNo
			)
			INSERT INTO #sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4(wAgentCodeIn, wTranNo, wYearMth, wOutDateTime, wRollingAmtHKD_OneGame)
				SELECT crog.wAgentCodeIn, crog.wTranNo, crog.wYearMth, crog.wOutDateTime, 
						wRollingAmtHKD_OneGame 
					FROM cteRollingOneGameCal crog
					INNER JOIN  #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4 AS syml ON syml.wYearMth = crog.wYearMth 
					WHERE wRollingAmtHKD_OneGame >= @sMinRollingOneGame;


		INSERT INTO #sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4(wAgentCodeIn,  wTranNo, wYearMth, wOutDateTime, wRollingAmtHKD_OneGame)
			SELECT crtd.wAgentCodeIn, crtd.wTranNo, crtd.wYearMth, crtd.wOutDateTime, crtd.wRollingAmtHKD_OneGame  
				FROM #sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4  crtd
			 	INNER JOIN #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 AS sg ON crtd.wAgentCodeIn = sg.AgentCodeIn 
						AND (sg.RollDateTimeStartGreaterThan IS NULL OR crtd.wOutDateTime > sg.RollDateTimeStartGreaterThan )
						AND (crtd.wOutDateTime <= sg.RollDateTimeEnd);


		INSERT INTO #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, 
			ParamAccountTypeMin, ParamAccountTypeMax, RankByAgent,  TranNo, WDate, CompNo, CageCodeIn, YearMth,  RollDateTime, OutDateTime,  
			RollingAmtHKD_OneGame,  Rule_RollingUpAmt, UpToAccountType,  Rule_RollingUpAmtDesc
		 )
			 SELECT	
				 srt.wAgentCodeIn, -- AgentCodeIn - varchar(14)
				'N'  , -- RsIsMain - char(1)
				'N'  , -- RecIsUpLevel - char(1)
				'N'  , -- RecIsUpMaxLevel - char(1)
				sg.RollDateTimeStartGreaterThan, -- RollDateTimeStartGreaterThan - datetime2(7)
				sg.RollDateTimeEnd, -- RollDateTimeEnd - datetime2(7)
				sg.AccountTypeMin  , -- AccountTypeMin - varchar(10)
				sg.AccountTypeMax  , -- AccountTypeMax - varchar(10)
				0   , -- RankByAgent - bigint
				srt.wTranNo  , -- TranNo - varchar(14)
				null, -- WDate - date
				ert.wCompNo   , -- CompNo - int OP#35598.P1 升級時記錄計算用到最新的場館
				ert.wCageCodeIn  , -- CageCodeIn - varchar(14)
				srt.wYearMth  , -- YearMth - varchar(6)
				srt.wOutDateTime, -- OutDateTime - datetime2(7)
				srt.wOutDateTime, 
				srt.wRollingAmtHKD_OneGame, -- RollingAmtHKD_OneGame - numeric(38, 6)
				NULL, -- Rule_RollingUpAmt - numeric(38, 6)
				''  , -- UpToAccountType - varchar(10)
				N''  -- Rule_RollingUpAmtDesc - nvarchar(50)
			FROM #sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4 AS srt
				INNER JOIN #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4  AS sg ON srt.wAgentCodeIn = sg.AgentCodeIn 
				INNER JOIN Rollsmary.dbo.eRollTran AS ert ON srt.wTranNo = ert.wTranNo --OP#35598.P1 升級時記錄計算用到最新的場館
    
		  ;WITH cteAgentRank  AS (
			SELECT sg.RowIndex, RankByAgent = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.OutDateTime, sg.TranNo )
				FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 sg
		)
		UPDATE r
			 SET r.RankByAgent = cpr.RankByAgent
			FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r
			INNER JOIN cteAgentRank cpr ON r.RowIndex = cpr.RowIndex;


		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1007';
			SET @sLastUpdNow = GETDATE();
			SELECT '#sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4',* FROM #sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4 ORDER BY wOutDateTime;
			SELECT g.* FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 g INNER JOIN
			#sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4 e ON g.AgentCodeIn = e.wAgentCodeIn;
			SELECT '##sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4',*  FROM #sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4
		END
	
		
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before cal 1003';
			SET @sLastUpdNow = GETDATE();
		END
	


   END
   --------END 取得原始Data-----------

   ---------單場計算-----------------
   BEGIN
		PRINT(N'單場計算')
	
		IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'before rolling 1';
			SET @sLastUpdNow = GETDATE();
		END
		
	
   	IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'ed rolling 2';
			SET @sLastUpdNow = GETDATE();
		END
	DECLARE @sLoop INT = 2, 
			@sLoopEnd INT = 6;

	WHILE(@sLoop <= @sLoopEnd)
	BEGIN
		PRINT(@sLoop)
		     --G02
		UPDATE r
		SET r.UpToAccountType = rul.AccountType,
			r.Rule_RollingUpAmt = rul.RollingUpAmt,
			r.Rule_RollingUpAmtDesc =  CONCAT(rul.RollingUpAmtDesc, ' - ', rul.AccountType, ''),
			r.RecIsUpLevel = 'Y'
		FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS  r
		INNER JOIN #sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4 rul ON rul.AccountTypeRuleGade BETWEEN SUNERP.dbo.fnGetAccountTypeRuleGadeV4(r.ParamAccountTypeMin) AND SUNERP.dbo.fnGetAccountTypeRuleGadeV4(r.ParamAccountTypeMax)
		WHERE rul.AccountTypeRuleGade = @sLoop AND r.RollingAmtHKD_OneGame >= rul.RollingUpAmt;

		SET @sLoop = @sLoop + 1;
	END

   	IF @pTestMode = 10
		BEGIN
			SELECT DATEDIFF(SECOND,@sLastUpdNow, GETDATE()) ,'ed loop 3';
			SET @sLastUpdNow = GETDATE();
		END

	;WITH cteRtnMax AS (
		SELECT r.RowIndex, r.RankByAgent, r.AgentCodeIn, r.UpToAccountType,UpToAccountRank =  RANK() OVER (PARTITION BY r.AgentCodeIn ORDER BY r.UpToAccountType DESC,r.RankByAgent)
		  FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4  AS r
		  WHERE r.RecIsUpLevel = 'Y'
	)
	UPDATE  r
		 SET r.RecIsUpMaxLevel = 'Y',
			 r.RsIsMain = 'Y',
			 r.Rule_RollingUpAmtDesc = CONCAT(r.Rule_RollingUpAmtDesc,'(MinRoll)')
		FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r	
		   INNER JOIN cteRtnMax rm ON r.RowIndex = rm.RowIndex
		   WHERE rm.UpToAccountRank = 1

	UPDATE  r
		 SET r.UpToAccountType = ''
		FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r
		 WHERE r.RecIsUpLevel = 'Y'	 AND r.RecIsUpMaxLevel = 'N'

	 ;WITH cteAgentHasUp AS (
		 SELECT r.AgentCodeIn 
			FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r
			WHERE r.RsIsMain = 'Y'
    )
	,cteNotUpMain AS (		  
		SELECT NotUp.RowIndex, NotUp.AgentCodeIn FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 AS gl
		OUTER APPLY(SELECT TOP 1 rs.RowIndex, rs.AgentCodeIn FROM  #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 rs WHERE rs.AgentCodeIn = gl.AgentCodeIn ORDER BY rs.RankByAgent desc) AS NotUp
		LEFT JOIN cteAgentHasUp up ON gl.AgentCodeIn = up.AgentCodeIn
		WHERE up.AgentCodeIn IS NULL
	)
	UPDATE r
			SET r.RsIsMain = 'Y'
		FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r
		INNER JOIN cteNotUpMain m ON r.RowIndex = m.RowIndex



	;WITH cteRollingNotRec AS (
		SELECT gl.ParamInSeq, gl.AgentCodeIn, gl.ParamInRank, gl.RollDateTimeStartGreaterThan, gl.RollDateTimeEnd, gl.AccountTypeMin, gl.AccountTypeMax
			FROM #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4 AS gl
			LEFT JOIN #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r ON r.RsIsMain = 'Y' AND gl.AgentCodeIn = r.AgentCodeIn
			WHERE r.RowIndex IS NULL
	)
	INSERT INTO #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4(AgentCodeIn, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, RollingAmtHKD, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed)
		SELECT cr.AgentCodeIn, -- AgentCodeIn - varchar(14)
		'Y'  , -- RsIsMain - char(1)
		'N'  , -- RecIsUpLevel - char(1)
		'N'  , -- RecIsUpMaxLevel - char(1)
		cr.RollDateTimeStartGreaterThan, -- RollDateTimeStartGreaterThan - datetime2(7)
		cr.RollDateTimeEnd, -- RollDateTimeEnd - datetime2(7)
		cr.AccountTypeMin  , -- AccountTypeMin - varchar(10)
		cr.AccountTypeMax , -- AccountTypeMax - varchar(10)
		0   , -- RankByAgent - bigint
		0   , -- RollTranDtlRid - bigint
		''  , -- TranNo - varchar(14)
		@pDate, -- WDate - date
		0   , -- CompNo - int
		''  , -- CageCodeIn - varchar(14)
		''  , -- YearMth - varchar(6)
		null, -- RollDateTime - datetime2(7)
		0, -- RollingAmtHKD - numeric(38, 6)
		0, -- TotRollingAmtHKD - numeric(38, 6)
		0, -- Rule_RollingUpAmt - numeric(38, 6)
		''  , -- UpToAccountType - varchar(10)
		N'' , -- TotRollingAmtHKDDesc - nvarchar(50)
		N'' , -- Rule_RollingUpAmtDesc - nvarchar(50)
		0, -- TotRollingAmtHKD_Month - numeric(38, 6)
		0 -- TotRollingAmtHKD_Month_ExcludeUsed - numeric(38, 6)
			 FROM cteRollingNotRec cr
            



   END
   ---------用月轉碼計算-----------------
   IF @pTestMode = 5
   BEGIN
	  SELECT * FROM  #sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4 AS satrgaatgrv
   END

   	IF @pTestMode = 22
	BEGIN
		SELECT 'UpdComp #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4',* FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4;
	END


   IF @pTestMode = 10
   BEGIN
   SELECT COUNT(1) AS Countr FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4
   END 

   IF @pRtnResult = 'Y'
   BEGIN
		SELECT r.*
			FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 r
			WHERE @pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y'
			ORDER BY AgentCodeIn,RankByAgent
	END
	ELSE 
	BEGIN
		SELECT @pResultJson = (
			SELECT *
				FROM #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4 AS r
				WHERE @pIsRtnDtl = 'Y' OR r.RsIsMain = 'Y'
				FOR JSON PATH
		);

	END

	IF OBJECT_ID('tempdb..#sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sGamblersList_GetAgentAcctTypeGamblerOneGameRollingV4;
	IF OBJECT_ID('tempdb..#sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
	   DROP TABLE #sCalRollingUp_GetAgentAcctTypeGamblerOneGameRollingV4;
	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX_GetAgentAcctTypeGamblerOneGameRollingV4;
	IF OBJECT_ID('tempdb..#sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sYearMthList_GetAgentAcctTypeGamblerOneGameRollingV4;
	IF OBJECT_ID('tempdb..#sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sBPlayCompList_GetAgentAcctTypeGamblerOneGameRollingV4;
    IF OBJECT_ID('tempdb..#sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sAccTypeRule_GetAgentAcctTypeGamblerOneGameRollingV4;
	IF OBJECT_ID('tempdb..#sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sRollTranOneGame_GetAgentAcctTypeGamblerOneGameRollingV4;
    IF OBJECT_ID('tempdb..#sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4') IS NOT NULL
		DROP TABLE #sRollTranOneGame_ExcludeUsed_GetAgentAcctTypeGamblerOneGameRollingV4;

END
GO
