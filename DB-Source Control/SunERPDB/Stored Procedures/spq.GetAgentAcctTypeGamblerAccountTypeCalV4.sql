SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentAcctTypeGamblerAccountTypeCalV4]
(
/*OP#35026, OP#35474  計算玩家(尊悅)的升級(調用玩家月轉碼, 單場轉碼等SP)算出現時的等級


*/
	@pGamblersList NVARCHAR(MAX),
	@pDate  	DATETIME2(7) = NULL,
	@pTestMode  INT = 0,--0 r
	@pIsRtnDtl  CHAR(1) = 'N', -- Y/N
	@pRtnResult CHAR(1) = 'Y',
	@pResultJson NVARCHAR(max)  = '' OUTPUT
/*
2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加wCompNo,wCageCodeIn
2020-01-14_09:49:05  OP#35474  [新會籍] 尊悅更新條件 (明星 G02)連續兩個月, 在每個月內, 有一場場本金30萬 (包加彩)
2019-12-31_18:31:23  G01 Member Date
2019-12-30_22:56:51 還要進一步處理 GetAgentAcctTypeGamblerUsedRollingDtV4
2019-12-30_15:41:25 原始層級是G06時, 不能用升級的Logic,但後面還是需要用到一些Record, 所以保留Call 

exec  SUNERP.spq.GetAgentAcctTypeGamblerAccountTypeCalV4 N'[{"AgentCodeIn":"2100043860","RollDateTimeStartGreaterThan":"2019-10-01 10:30:29","RollDateTimeEnd":"2019-12-24 10:30","AccountTypeOrg":"G05", "AccountTypeMax":"G05" },
			{"AgentCodeIn":"10000000010002"},
			{"AgentCodeIn":"10000000010090"},
			{"AgentCodeIn":"1000024029"}]',
			null,0, 'N', 'Y',''

exec  SUNERP.spq.GetAgentAcctTypeGamblerAccountTypeCalV4 N'[{"AgentCodeIn":"3700023152","RollDateTimeStartGreaterThan":"2019-10-01 10:30:29","RollDateTimeEnd":"2019-12-24 10:30","AccountTypeOrg":"N01", "AccountTypeMax":"G05" }]',
			null,0, 'N', 'Y',''
*/
)
AS
BEGIN

	------------Declare Table----------------------
	BEGIN
		 DECLARE @sNow     DATETIME2(7) = dbo.fnUTC8Now(), --當前時間
				@sLongTermDateTime	DATETIME2(7) = '2099-12-31 23:59:59'; --永久用2099

		 DECLARE @sResultJson NVARCHAR(max), 
				 @sAgentListJson NVARCHAR(MAX);

		--玩家AgentList
		CREATE TABLE #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4
			(
				ParamInSeq                   INT         IDENTITY(1, 1),
				AgentCodeIn                  VARCHAR(14),
				ParamInRank                  INT,
				RollDateTimeStartGreaterThan DATETIME2(7),
				RollDateTimeEnd              DATETIME2(7),
				AccountTypeOrg				 VARCHAR(10),
				AccountTypeMin               VARCHAR(10)
					DEFAULT ('G02'), ---G02, 用於計算升級
				AccountTypeMax               VARCHAR(10)
					DEFAULT ('G06') --G06
			);

		 CREATE TABLE #sAgentUpList_Cal (
			wAgentCodeIn VARCHAR(14) PRIMARY KEY
		 );

	     CREATE TABLE #sG01AgentList_Cal  (
			AgentCodeIn	 VARCHAR(14)
		 );

		 CREATE TABLE #sN01AgentList_Cal (
			AgentCodeIn	 VARCHAR(14)
		 );

		 CREATE TABLE #sUsedRollingDt_Cal (
			AgentCodeIn VARCHAR(14),
			AccountType  varchar(10),
			UsedRollingEndDt DATETIME2(7)
		);

		 CREATE TABLE #sCalRollingUp_Cal
			(
				RowIndex					 BIGINT IDENTITY(1, 1), --用於查回自己方便一些
				AgentCodeIn                  VARCHAR(14),
				UpType					     VARCHAR(10),--UP/KEEP  
				RuleCheckType				 VARCHAR(50),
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
				CheckInRollingMaxDateTime	DATETIME2(7),
				RollDateTime                 DATETIME2(7),
				OutDateTime					 DATETIME2(7),
				RollingAmtHKD                NUMERIC(38, 6),
				RollingAmtHKD_OneGame		 NUMERIC(38, 6),
				TotRollingAmtHKD              NUMERIC(38, 6),
				Rule_RollingUpAmt				NUMERIC(38, 6),
				UpToAccountType              VARCHAR(10),
				UpToLevelDate               DATETIME2(7),
				UpToMemberDate               DATETIME2(7),
				TotRollingAmtHKDDesc		 NVARCHAR(50),
				Rule_RollingUpAmtDesc		 NVARCHAR(50),			
				TotRollingAmtHKD_Month        NUMERIC(38, 6),
				TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
				ParamRollDateTimeStartGreaterThan DATETIME2(7),
				ParamRollDateTimeEnd              DATETIME2(7),
				ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
				ParamAccountTypeMax               VARCHAR(10), --G06
				CalUpKeepJson					  NVARCHAR(MAX)
			);

	
		--Check In
		CREATE TABLE  #sCheckInList_Cal
		(
				AgentCodeIn				VARCHAR(14),
				UpToAccountType         VARCHAR(10),
				YearMth                 VARCHAR(6),
				RollingMaxDateTime		DATETIME2(7),
				CompNo					INT,--OP#35598.P1 升級時記錄計算用到最新的場館
				CageCodeIn				VARCHAR(14)
		);



	END
	------------END Declare Table----------------------


	-------Param In-----------
	BEGIN
		--取得Json Data
		INSERT INTO #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4(AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeOrg, AccountTypeMax)
			 SELECT AgentCodeIn, RollDateTimeStartGreaterThan, RollDateTimeEnd, AccountTypeOrg, AccountTypeMax
				FROM OPENJSON(@pGamblersList) 
				WITH(AgentCodeIn	VARCHAR(14),
					RollDateTimeStartGreaterThan DATETIME2(7),
					RollDateTimeEnd DATETIME2(7),
					AccountTypeOrg  VARCHAR(10),---G02, 用於計算升級
					AccountTypeMax  VARCHAR(10) --G06
					);
	
	  UPDATE sg
				SET sg.AccountTypeOrg = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeOrg) = 'Y',sg.AccountTypeOrg,'N01'),
					sg.RollDateTimeEnd = IIF(sg.RollDateTimeEnd IS NULL, @sNow,sg.RollDateTimeEnd)
			FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 sg;

		UPDATE sg
				SET sg.AccountTypeMin =  IIF(sg.AccountTypeOrg = 'G06',sg.AccountTypeOrg, CONCAT('G0',sunerp.dbo.fnGetAccountTypeRuleGadeV4(sg.AccountTypeOrg) + 1)),
					sg.AccountTypeMax = IIF(sunerp.[dbo].[fnGetIsAccountTypeInRuleGroupV4]('GAMBLER',sg.AccountTypeMax) = 'Y',sg.AccountTypeMax,'G06'),
					sg.RollDateTimeEnd = IIF(sg.RollDateTimeEnd IS NULL, @sNow,sg.RollDateTimeEnd)
			FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 sg;
		

		--去掉重複
		;WITH cteParamInRank  AS (
			SELECT sg.ParamInSeq, ParamInRank = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY sg.AccountTypeMin DESC,sg.RollDateTimeStartGreaterThan DESC)
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 sg
		)
		UPDATE sg
			 SET sg.ParamInRank = cpr.ParamInRank
			FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sg
			INNER JOIN cteParamInRank cpr ON sg.ParamInSeq = cpr.ParamInSeq;

		DELETE  #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4  WHERE ParamInRank > 1;

		IF @pTestMode = 10 OR @pTestMode = 21
		BEGIN
			SELECT '##sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4' AS '##sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4',* FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 
			
		END

	END
	-------END  Param In-------------------


	-------Up UsedRollingDt------------
	BEGIN
		SET @sResultJson = '';
		SET @sAgentListJson = '';
		SELECT @sAgentListJson =  (
			SELECT  sglc.AgentCodeIn, sglc.AccountTypeOrg
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc
				FOR JSON PATH
		);

		EXEC SUNERP.spq.GetAgentAcctTypeGamblerUsedRollingDtV4 @pGamblersList=@sAgentListJson, -- nvarchar(max)
		    @pDate=@pDate, -- datetime2(7)
		    @pTestMode=@pTestMode, -- int
		    @pRtnResult='N', -- char(1)
		    @pResultJson=@sResultJson OUTPUT; -- nvarchar(max)
		
		IF ISNULL(@sResultJson,'') <> ''
		BEGIN
			INSERT INTO #sUsedRollingDt_Cal(AgentCodeIn, AccountType, UsedRollingEndDt)
				SELECT AgentCodeIn, AccountType, UsedRollingEndDt
					FROM OPENJSON(@sResultJson)
					WITH(
						AgentCodeIn VARCHAR(14),
						AccountType  varchar(10),
						UsedRollingEndDt DATETIME2(7)
					);

		END
		
	END
	-------End Up UsedRollingDt-------------------


	--------Cal Up-----------
	BEGIN
		SET @sResultJson = '';
		SET @sAgentListJson = '';

		IF @pTestMode = 10 OR @pTestMode = 21
		BEGIN
			SELECT '##sUsedRollingDt_Cal' AS '##sUsedRollingDt_Cal',* FROM #sUsedRollingDt_Cal

		END

		--升級
		SELECT @sAgentListJson =  (
			SELECT  sglc.AgentCodeIn,  RollDateTimeStartGreaterThan = udt.UsedRollingEndDt, sglc.RollDateTimeEnd, sglc.AccountTypeMin, sglc.AccountTypeMax
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc
				LEFT JOIN #sUsedRollingDt_Cal udt ON udt.AgentCodeIn = sglc.AgentCodeIn  --2019-12-30_22:56:51 還要進一步處理
				--WHERE sglc.AccountTypeMin <> 'G06'
				FOR JSON PATH
		);
		----OP#35598.P1 升級時記錄計算用到最新的場館(原本已經返回了)
		EXEC SUNERP.spq.GetAgentAcctTypeGamblerMonthRollingV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pDate = @pDate, -- datetime2(7)
		    @pTestMode = @pTestMode , -- int
		    @pIsRtnDtl ='N', -- char(1)
		    @pRtnResult = 'N', -- char(1)
		    @pResultJson= @sResultJson OUTPUT; -- nvarchar(max)
							    
			IF ISNULL(@sResultJson, '') <> ''
			BEGIN
			INSERT INTO #sCalRollingUp_Cal(AgentCodeIn,RuleCheckType,UpType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, 
							RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
					SELECT AgentCodeIn, RuleCheckType = 'MONTH_ROLLING', UpType = 'UP',RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent = 0, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, 
							OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax
						FROM OPENJSON(@sResultJson) 
						WITH(
							AgentCodeIn                  VARCHAR(14),
							--RuleCheckType				 VARCHAR(50),
							RsIsMain					 CHAR(1),
							RecIsUpLevel                 CHAR(1), --Y/N
							RecIsUpMaxLevel             CHAR(1), --Y/N
							RankByAgent                  BIGINT,
							RollTranDtlRid               BIGINT,
							TranNo                       VARCHAR(14),
							WDate                        DATE,
							CompNo                       INT,-- OP#35598.P1 升級時記錄計算用到最新的場館(不用改)
							CageCodeIn                   VARCHAR(14),
							YearMth                      VARCHAR(6),
							RollDateTime                 DATETIME2(7),
							OutDateTime					 DATETIME2(7),
							RollingAmtHKD                NUMERIC(38, 6),
							RollingAmtHKD_OneGame		 NUMERIC(38, 6),
							TotRollingAmtHKD              NUMERIC(38, 6),
							Rule_RollingUpAmt				NUMERIC(38, 6),
							UpToAccountType              VARCHAR(10),
							TotRollingAmtHKDDesc		 NVARCHAR(50),
							Rule_RollingUpAmtDesc		 NVARCHAR(50),			
							TotRollingAmtHKD_Month        NUMERIC(38, 6),
							TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
							ParamRollDateTimeStartGreaterThan DATETIME2(7),
							ParamRollDateTimeEnd              DATETIME2(7),
							ParamAccountTypeOrg				  VARCHAR(10),
							ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
							ParamAccountTypeMax               VARCHAR(10) --G06
						);
		  END

		  SET @sResultJson = '';
		 --單場計算
		  EXEC SUNERP.spq.GetAgentAcctTypeGamblerOneGameRollingV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pDate = @pDate, -- datetime2(7)
		    @pTestMode = @pTestMode, -- int
		    @pIsRtnDtl ='N', -- char(1)
		    @pRtnResult = 'N', -- char(1)
		    @pResultJson= @sResultJson OUTPUT; -- nvarchar(max)
							    
			IF ISNULL(@sResultJson, '') <> ''
			BEGIN
			INSERT INTO #sCalRollingUp_Cal(AgentCodeIn, RuleCheckType,UpType,RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, 
							RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
					SELECT AgentCodeIn, RuleCheckType = 'ONE_GAME_ROLLING', UpType = 'UP', RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent = 0, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, 
							OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax
						FROM OPENJSON(@sResultJson) 
						WITH(
							AgentCodeIn                  VARCHAR(14),
							RsIsMain					 CHAR(1),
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
							RollingAmtHKD                NUMERIC(38, 6),
							RollingAmtHKD_OneGame		 NUMERIC(38, 6),
							TotRollingAmtHKD              NUMERIC(38, 6),
							Rule_RollingUpAmt				NUMERIC(38, 6),
							UpToAccountType              VARCHAR(10),
							TotRollingAmtHKDDesc		 NVARCHAR(50),
							Rule_RollingUpAmtDesc		 NVARCHAR(50),			
							TotRollingAmtHKD_Month        NUMERIC(38, 6),
							TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
							ParamRollDateTimeStartGreaterThan DATETIME2(7),
							ParamRollDateTimeEnd              DATETIME2(7),
							ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
							ParamAccountTypeMax               VARCHAR(10) --G06
						);
		  END

		
		--RankByAgent
		---原始層級是G06時, 不能用升級的Logic,但後面還是需要用到一些Record, 所以保留Call 2019-12-30_11:06:55
		UPDATE  cal
			  SET cal.RecIsUpLevel = 'N',
				  cal.RecIsUpMaxLevel = 'N'	,
				  cal.UpToAccountType = ''
			FROM #sCalRollingUp_Cal AS cal
			INNER JOIN  #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 sgl ON cal.AgentCodeIn = sgl.AgentCodeIn
			WHERE sgl.AccountTypeOrg = 'G06';
		    
	  ;WITH cteAgentRank  AS (
			SELECT sg.RowIndex, RankByAgent = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY ISNULL(sg.UpToAccountType,'') desc, IIF(RuleCheckType = 'ONE_GAME_ROLLING',OutDateTime,sg.RollDateTime),sg.RuleCheckType)
				FROM #sCalRollingUp_Cal AS  sg
				
		)
		UPDATE r
			 SET r.RankByAgent = cpr.RankByAgent
			FROM #sCalRollingUp_Cal AS r
			INNER JOIN cteAgentRank cpr ON r.RowIndex = cpr.RowIndex;



	  ;WITH cteAgentUp AS (
		  SELECT scruc.AgentCodeIn
			FROM #sCalRollingUp_Cal AS scruc
			WHERE scruc.RsIsMain = 'Y' AND scruc.RecIsUpMaxLevel = 'Y'
			GROUP BY scruc.AgentCodeIn
	  )
	  INSERT INTO #sAgentUpList_Cal(wAgentCodeIn)
			SELECT up.AgentCodeIn
				FROM cteAgentUp up;
							   				 			  
		 

	END
	
	--------END  Cal Up-----------


	--------Cal Keep-----------
	BEGIN
		SET @sResultJson = '';
		SET @sAgentListJson = '';

		--Keep(排除了升級的)
		SELECT @sAgentListJson =  (
			SELECT  sglc.AgentCodeIn,  RollDateTimeStartGreaterThan = sglc.RollDateTimeStartGreaterThan, sglc.RollDateTimeEnd, AccountTypeMin = 'G02', sglc.AccountTypeMax
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc
				LEFT JOIN  #sAgentUpList_Cal upl ON sglc.AgentCodeIn = upl.wAgentCodeIn
				WHERE upl.wAgentCodeIn IS NULL
				FOR JSON PATH
			);


		
		EXEC SUNERP.spq.GetAgentAcctTypeGamblerMonthRollingV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pDate = @pDate, -- datetime2(7)
		    @pTestMode = 0, -- int
		    @pIsRtnDtl ='N', -- char(1)
		    @pRtnResult = 'N', -- char(1)
		    @pResultJson= @sResultJson OUTPUT; -- nvarchar(max)
							    
			IF ISNULL(@sResultJson, '') <> ''
			BEGIN
			INSERT INTO #sCalRollingUp_Cal(AgentCodeIn,RuleCheckType,UpType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, 
							RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
					SELECT AgentCodeIn, RuleCheckType = 'MONTH_ROLLING', UpType = 'KEEP',RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent = 0, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, 
							OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax
						FROM OPENJSON(@sResultJson) 
						WITH(
							AgentCodeIn                  VARCHAR(14),
							--RuleCheckType				 VARCHAR(50),
							RsIsMain					 CHAR(1),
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
							RollingAmtHKD                NUMERIC(38, 6),
							RollingAmtHKD_OneGame		 NUMERIC(38, 6),
							TotRollingAmtHKD              NUMERIC(38, 6),
							Rule_RollingUpAmt				NUMERIC(38, 6),
							UpToAccountType              VARCHAR(10),
							TotRollingAmtHKDDesc		 NVARCHAR(50),
							Rule_RollingUpAmtDesc		 NVARCHAR(50),			
							TotRollingAmtHKD_Month        NUMERIC(38, 6),
							TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
							ParamRollDateTimeStartGreaterThan DATETIME2(7),
							ParamRollDateTimeEnd              DATETIME2(7),
							ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
							ParamAccountTypeMax               VARCHAR(10) --G06
						);
		  END

		  SET @sResultJson = '';
	
		  EXEC SUNERP.spq.GetAgentAcctTypeGamblerOneGameRollingV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pDate = @pDate, -- datetime2(7)
		    @pTestMode = 0, -- int
		    @pIsRtnDtl ='N', -- char(1)
		    @pRtnResult = 'N', -- char(1)
		    @pResultJson= @sResultJson OUTPUT; -- nvarchar(max)
							    
			IF ISNULL(@sResultJson, '') <> ''
			BEGIN
			INSERT INTO #sCalRollingUp_Cal(AgentCodeIn, RuleCheckType,UpType,RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, 
							RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
					SELECT AgentCodeIn, RuleCheckType = 'ONE_GAME_ROLLING', UpType = 'KEEP', RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent = 0, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, 
							OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
							TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax
						FROM OPENJSON(@sResultJson) 
						WITH(
							AgentCodeIn                  VARCHAR(14),
							RsIsMain					 CHAR(1),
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
							RollingAmtHKD                NUMERIC(38, 6),
							RollingAmtHKD_OneGame		 NUMERIC(38, 6),
							TotRollingAmtHKD              NUMERIC(38, 6),
							Rule_RollingUpAmt				NUMERIC(38, 6),
							UpToAccountType              VARCHAR(10),
							TotRollingAmtHKDDesc		 NVARCHAR(50),
							Rule_RollingUpAmtDesc		 NVARCHAR(50),			
							TotRollingAmtHKD_Month        NUMERIC(38, 6),
							TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
							ParamRollDateTimeStartGreaterThan DATETIME2(7),
							ParamRollDateTimeEnd              DATETIME2(7),
							ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
							ParamAccountTypeMax               VARCHAR(10) --G06
						);
		  END

		
		--RankByAgent		    
	  ;WITH cteAgentRank  AS (
			SELECT sg.RowIndex, RankByAgent = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY ISNULL(sg.UpToAccountType,'') desc, IIF(RuleCheckType = 'ONE_GAME_ROLLING',OutDateTime,sg.RollDateTime),sg.RuleCheckType)
				FROM #sCalRollingUp_Cal AS  sg
				WHERE UpType = 'KEEP' AND RecIsUpMaxLevel = 'Y'				
		)
		UPDATE r
			 SET r.RankByAgent = cpr.RankByAgent
			FROM #sCalRollingUp_Cal AS r
			INNER JOIN cteAgentRank cpr ON r.RowIndex = cpr.RowIndex;



	END
	--------END  Cal Keep-----------

	--------Cal Capital G02-----------
	BEGIN
		SET @sResultJson = '';
		SET @sAgentListJson = '';

		;WITH cteUpList AS (
			SELECT sg.AgentCodeIn
				FROM #sCalRollingUp_Cal AS sg
				WHERE sg.RecIsUpMaxLevel = 'Y'
				GROUP BY sg.AgentCodeIn
		)
		SELECT @sAgentListJson = 
			(SELECT  sglc.AgentCodeIn, RollDateTimeStartGreaterThan = sglc.RollDateTimeStartGreaterThan, sglc.RollDateTimeEnd, sglc.AccountTypeOrg, AccountTypeMin = 'G02', sglc.AccountTypeMax
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc
				LEFT JOIN cteUpList u ON sglc.AgentCodeIn = u.AgentCodeIn
				WHERE u.AgentCodeIn IS NULL
				FOR JSON PATH
			);
		
		IF @pTestMode = 20
		BEGIN
			SELECT @sAgentListJson AS '##@sAgentListJson'
		END


		EXEC SUNERP.spq.GetAgentAcctTypeGamblerCapitalV4 @pGamblersList = @sAgentListJson, -- nvarchar(max)
		    @pDate = @pDate, -- datetime2(7)
		    @pTestMode= @pTestMode, -- int
		    @pIsRtnDtl='N', -- char(1)
		    @pRtnResult='N', -- char(1)
		    @pResultJson=@sResultJson OUTPUT; -- nvarchar(max)
		
		IF ISNULL(@sResultJson, '') <> ''
		BEGIN
			;WITH cteResult AS (
				SELECT AgentCodeIn, RuleCheckType = 'TWO_MONTH_CAPITAL', UpType = 'KEEP',RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent = 0, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, RollDateTime, 
						OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
						TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax
					FROM OPENJSON(@sResultJson) 
					WITH(
						AgentCodeIn                  VARCHAR(14),
						--RuleCheckType				 VARCHAR(50),
						RsIsMain					 CHAR(1),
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
						RollingAmtHKD                NUMERIC(38, 6),
						RollingAmtHKD_OneGame		 NUMERIC(38, 6),
						TotRollingAmtHKD              NUMERIC(38, 6),
						Rule_RollingUpAmt				NUMERIC(38, 6),
						UpToAccountType              VARCHAR(10),
						TotRollingAmtHKDDesc		 NVARCHAR(50),
						Rule_RollingUpAmtDesc		 NVARCHAR(50),			
						TotRollingAmtHKD_Month        NUMERIC(38, 6),
						TotRollingAmtHKD_Month_ExcludeUsed NUMERIC(38, 6),
						ParamRollDateTimeStartGreaterThan DATETIME2(7),
						ParamRollDateTimeEnd              DATETIME2(7),
						ParamAccountTypeMin               VARCHAR(10), ---G02, 用於計算升級
						ParamAccountTypeMax               VARCHAR(10) --G06
					)
			)
			INSERT INTO #sCalRollingUp_Cal(AgentCodeIn,RuleCheckType,UpType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, CompNo, CageCodeIn, YearMth, 
						RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType, TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, 
						TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
			SELECT r.AgentCodeIn, r.RuleCheckType,IIF(ISNULL(sgl.AccountTypeOrg,'N01') IN('N01','G01'), 'UP', 'KEEP') AS UpType, r.RsIsMain, r.RecIsUpLevel, r.RecIsUpMaxLevel, r.RankByAgent, r.RollTranDtlRid, r.TranNo, r.WDate, r.CompNo, r.CageCodeIn, r.YearMth,
					r.RollDateTime, r.OutDateTime, r.RollingAmtHKD, r.RollingAmtHKD_OneGame, r.TotRollingAmtHKD, r.Rule_RollingUpAmt, r.UpToAccountType, r.TotRollingAmtHKDDesc, r.Rule_RollingUpAmtDesc, 
					r.TotRollingAmtHKD_Month, r.TotRollingAmtHKD_Month_ExcludeUsed, r.ParamRollDateTimeStartGreaterThan, r.ParamRollDateTimeEnd, r.ParamAccountTypeMin, r.ParamAccountTypeMax
				FROM cteResult r
				INNER JOIN  #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sgl ON r.AgentCodeIn = sgl.AgentCodeIn;
			
		END

	END

	--------END Cal Capital G02-----------

	IF @pTestMode = 22
	BEGIN
		SELECT 'RollingDate #sCalRollingUp_Cal',* FROM #sCalRollingUp_Cal;
	END

	---------Check In---------------
	BEGIN
		SET @sResultJson = '';
		SET @sAgentListJson = '';

		SELECT @sAgentListJson = (
		    SELECT sglc.AgentCodeIn,sglc.RollDateTimeEnd
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc				
				FOR JSON PATH
		);
		EXEC sunerp.spq.GetAgentAcctTypeRollingCheckInV4 @pGamblersList= @sAgentListJson, -- nvarchar(max)
		    @pIsWithDownLine='N', -- char(1)
		    @pDate= @pDate, -- datetime2(7)
		    @pTestMode = @pTestMode, -- int
		    @pIsRtnDtl ='N', -- char(1)
		    @pRtnResult ='N', -- char(1)
		    @pResultJson = @sResultJson OUTPUT; -- nvarchar(max)

		INSERT INTO #sCheckInList_Cal(AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CompNo, CageCodeIn)
			  SELECT AgentCodeIn, UpToAccountType, YearMth, RollingMaxDateTime, CompNo, CageCodeIn
				FROM OPENJSON(@sResultJson)
				WITH (
					AgentCodeIn				VARCHAR(14),
					UpToAccountType         VARCHAR(10),
					YearMth                 VARCHAR(6),
					RollingMaxDateTime		DATETIME2(7),
					CompNo					INT,
					CageCodeIn				VARCHAR(14)
				);

		IF @pTestMode = 21
		BEGIN
			SELECT '#sCheckInList_Cal',* FROM #sCheckInList_Cal;
			SELECT @sAgentListJson
			SELECT '#sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4',* FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4
		END
	
	     ;WITH cteAgentUpKeep AS (
			SELECT scruc.AgentCodeIn
				FROM #sCalRollingUp_Cal AS scruc
				WHERE scruc.RecIsUpMaxLevel = 'Y'
				GROUP BY scruc.AgentCodeIn
		 ),cteG01 AS(
			SELECT schk.AgentCodeIn
				FROM #sCheckInList_Cal AS schk
				LEFT JOIN cteAgentUpKeep cuk ON schk.AgentCodeIn = cuk.AgentCodeIn
				WHERE cuk.AgentCodeIn IS null
		 )
		 INSERT INTO #sG01AgentList_Cal(AgentCodeIn)
			SELECT g.AgentCodeIn
				FROM cteG01 g;

		
		INSERT INTO #sCalRollingUp_Cal(AgentCodeIn, UpType, RuleCheckType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, 
			CompNo, CageCodeIn, YearMth, RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType,UpToLevelDate, 
			TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
		  SELECT  c.AgentCodeIn, UpType = IIF(sglc.AccountTypeOrg = 'N01','UP','KEEP'), RuleCheckType = 'CHECKIN', RsIsMain = 'Y', c.RecIsUpLevel, RecIsUpMaxLevel = 'Y', RankByAgent = 0, c.RollTranDtlRid, c.TranNo, c.WDate,
			  c.CompNo, c.CageCodeIn, c.YearMth, c.RollDateTime, c.OutDateTime, c.RollingAmtHKD, c.RollingAmtHKD_OneGame, c.TotRollingAmtHKD, c.Rule_RollingUpAmt, UpToAccountType = 'G01', UpToLevelDate = @sLongTermDateTime,
			  c.TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc = 'CheckIn', c.TotRollingAmtHKD_Month, c.TotRollingAmtHKD_Month_ExcludeUsed, c.ParamRollDateTimeStartGreaterThan, c.ParamRollDateTimeEnd, c.ParamAccountTypeMin, c.ParamAccountTypeMax
			FROM #sG01AgentList_Cal AS g
			INNER JOIN #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc ON g.AgentCodeIn = sglc.AgentCodeIn
			INNER JOIN #sCalRollingUp_Cal AS c ON g.AgentCodeIn = c.AgentCodeIn AND c.UpType = 'UP' AND c.RuleCheckType = 'MONTH_ROLLING' AND c.RsIsMain = 'Y';-- AND c.RecIsUpMaxLevel = 'N'

		UPDATE c
				SET c.CheckInRollingMaxDateTime = IIF(schk.YearMth = c.YearMth, c.CheckInRollingMaxDateTime,schk.RollingMaxDateTime),
				    c.YearMth = IIF(c.RuleCheckType = 'CHECKIN', schk.YearMth,c.YearMth),
					c.UpToMemberDate = Rollsmary.dbo.fnGetAcctLevelMemberDateTime(NULL, schk.YearMth, 6, DEFAULT),
					c.CompNo = IIF(ISNULL(c.CompNo,0) <> 0, c.CompNo, schk.CompNo), 
					c.CageCodeIn = IIF(ISNULL(c.CompNo,0) <> 0, c.CageCodeIn,schk.CageCodeIn)
			FROM #sCalRollingUp_Cal AS c
			INNER JOIN #sCheckInList_Cal AS schk ON c.AgentCodeIn = schk.AgentCodeIn;


		 ;WITH cteAgentUpKeep AS (
			SELECT scruc.AgentCodeIn
				FROM #sCalRollingUp_Cal AS scruc
				WHERE scruc.RecIsUpMaxLevel = 'Y'
				GROUP BY scruc.AgentCodeIn
		 ),cteN01 AS(
			SELECT sg.AgentCodeIn
				FROM #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sg
				LEFT JOIN cteAgentUpKeep cuk ON sg.AgentCodeIn = cuk.AgentCodeIn
				WHERE cuk.AgentCodeIn IS null
		 )
		 INSERT INTO #sN01AgentList_Cal(AgentCodeIn)
			SELECT g.AgentCodeIn
				FROM cteN01 g;
		
		INSERT INTO #sCalRollingUp_Cal(AgentCodeIn, UpType, RuleCheckType, RsIsMain, RecIsUpLevel, RecIsUpMaxLevel, RankByAgent, RollTranDtlRid, TranNo, WDate, 
			CompNo, CageCodeIn, YearMth, RollDateTime, OutDateTime, RollingAmtHKD, RollingAmtHKD_OneGame, TotRollingAmtHKD, Rule_RollingUpAmt, UpToAccountType,UpToLevelDate, UpToMemberDate,
			TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc, TotRollingAmtHKD_Month, TotRollingAmtHKD_Month_ExcludeUsed, ParamRollDateTimeStartGreaterThan, ParamRollDateTimeEnd, ParamAccountTypeMin, ParamAccountTypeMax)
		  SELECT  c.AgentCodeIn, UpType = 'KEEP', RuleCheckType = 'CHECKIN', RsIsMain = 'Y', c.RecIsUpLevel, RecIsUpMaxLevel = 'Y', RankByAgent = 0, c.RollTranDtlRid, c.TranNo, c.WDate,
			  c.CompNo, c.CageCodeIn, c.YearMth, c.RollDateTime, c.OutDateTime, c.RollingAmtHKD, c.RollingAmtHKD_OneGame, c.TotRollingAmtHKD, c.Rule_RollingUpAmt, UpToAccountType = 'N01', UpToLevelDate = @sLongTermDateTime,
			  UpToMemberDate = @sLongTermDateTime,
			  c.TotRollingAmtHKDDesc, Rule_RollingUpAmtDesc = 'CheckIn', c.TotRollingAmtHKD_Month, c.TotRollingAmtHKD_Month_ExcludeUsed, c.ParamRollDateTimeStartGreaterThan, c.ParamRollDateTimeEnd, c.ParamAccountTypeMin, c.ParamAccountTypeMax
			FROM #sN01AgentList_Cal AS g
			INNER JOIN #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4 AS sglc ON g.AgentCodeIn = sglc.AgentCodeIn
			INNER JOIN #sCalRollingUp_Cal AS c ON g.AgentCodeIn = c.AgentCodeIn AND c.UpType = 'UP' AND c.RuleCheckType = 'MONTH_ROLLING' AND c.RsIsMain = 'Y' AND c.RecIsUpMaxLevel = 'N';

		UPDATE c
				SET c.CheckInRollingMaxDateTime = IIF(schk.YearMth = c.YearMth, c.CheckInRollingMaxDateTime,schk.RollingMaxDateTime),
				    c.YearMth = IIF(c.RuleCheckType = 'CHECKIN', schk.YearMth,c.YearMth),
					c.UpToMemberDate = IIF(c.UpToAccountType = 'N01', c.UpToMemberDate,Rollsmary.dbo.fnGetAcctLevelMemberDateTime(NULL, schk.YearMth, 6, DEFAULT)),
					c.CompNo = IIF(ISNULL(c.CompNo,0) <> 0, c.CompNo, schk.CompNo), 
					c.CageCodeIn = IIF(ISNULL(c.CompNo,0) <> 0, c.CageCodeIn,schk.CageCodeIn)
			FROM #sCalRollingUp_Cal AS c
			INNER JOIN #sCheckInList_Cal AS schk ON c.AgentCodeIn = schk.AgentCodeIn;
	END
	---------END  CheckIn-----------


  ;WITH cteAgentRank  AS (
			SELECT sg.RowIndex, RankByAgent = RANK() OVER (PARTITION BY sg.AgentCodeIn ORDER BY RecIsUpMaxLevel DESC,ISNULL(sg.UpToAccountType,'') desc, sg.RollDateTime, sg.RuleCheckType, sg.RowIndex)
				FROM #sCalRollingUp_Cal AS  sg
				
		)
		UPDATE r
			 SET r.RankByAgent = cpr.RankByAgent,
				 r.UpToLevelDate =  IIF(r.YearMth IS NOT NULL AND r.RuleCheckType <> 'CHECKIN', Rollsmary.dbo.fnGetAcctLevelMemberDateTime(null,r.YearMth, 2, DEFAULT), r.UpToLevelDate)
			FROM #sCalRollingUp_Cal AS r
			INNER JOIN cteAgentRank cpr ON r.RowIndex = cpr.RowIndex;


     --Update TotRollingAmtHKD_Month

	 ;WITH cteTotRolling AS (
		SELECT r.RowIndex,r.AgentCodeIn,r.TotRollingAmtHKD_Month--, r.TotRollingAmtHKD_Month_ExcludeUsed
			FROM #sCalRollingUp_Cal AS r
			WHERE r.UpType = 'UP' AND  r.RuleCheckType = 'MONTH_ROLLING'  AND r.RsIsMain = 'Y'
	 )
	 UPDATE sr
			SET sr.TotRollingAmtHKD_Month = ctr.TotRollingAmtHKD_Month--,
				--sr.TotRollingAmtHKD_Month_ExcludeUsed = ctr.TotRollingAmtHKD_Month_ExcludeUsed		
		FROM #sCalRollingUp_Cal sr
		INNER JOIN cteTotRolling ctr ON sr.AgentCodeIn = ctr.AgentCodeIn AND sr.RowIndex <> ctr.RowIndex;


		
	 ;WITH cteTotRolling AS (
		SELECT r.RowIndex,r.AgentCodeIn,--r.TotRollingAmtHKD_Month, 
		r.TotRollingAmtHKD_Month_ExcludeUsed
			FROM #sCalRollingUp_Cal AS r
			WHERE r.UpType = 'KEEP' AND  r.RuleCheckType = 'MONTH_ROLLING'  AND r.RsIsMain = 'Y'
	 )
	 UPDATE sr
			SET --sr.TotRollingAmtHKD_Month = ctr.TotRollingAmtHKD_Month,
				sr.TotRollingAmtHKD_Month_ExcludeUsed = ctr.TotRollingAmtHKD_Month_ExcludeUsed		
		FROM #sCalRollingUp_Cal sr
		INNER JOIN cteTotRolling ctr ON sr.AgentCodeIn = ctr.AgentCodeIn AND sr.RowIndex <> ctr.RowIndex;

	IF @pTestMode = 10
	BEGIN
		SELECT @sResultJson;
		SELECT '##sCalRollingUp_Month',* FROM #sCalRollingUp_Cal AS scrkm ORDER BY scrkm.AgentCodeIn, ISNULL(scrkm.UpToAccountType,'') DESC
		SELECT '##sCheckInList_Cal',* FROM #sCheckInList_Cal AS scilc 
		SELECT '##sG01AgentList_Cal',* FROM #sG01AgentList_Cal AS sgalc
        
	END

	IF @pRtnResult = 'Y'
	BEGIN
		PRINT(@pRtnResult);
		SELECT c.RowIndex,c.UpToAccountType, c.AgentCodeIn, c.UpType, c.RuleCheckType, c.RsIsMain, c.RecIsUpLevel, c.RecIsUpMaxLevel, c.RankByAgent, c.RollTranDtlRid, c.TranNo, c.WDate, 
			c.CompNo, c.CageCodeIn, c.YearMth, c.CheckInRollingMaxDateTime, c.RollDateTime, c.OutDateTime, c.RollingAmtHKD, c.RollingAmtHKD_OneGame, c.TotRollingAmtHKD, 
			c.Rule_RollingUpAmt,  c.UpToLevelDate, c.UpToMemberDate,c.TotRollingAmtHKDDesc, c.Rule_RollingUpAmtDesc, c.TotRollingAmtHKD_Month, c.TotRollingAmtHKD_Month_ExcludeUsed, 
			c.ParamRollDateTimeStartGreaterThan, c.ParamRollDateTimeEnd, c.ParamAccountTypeMin, c.ParamAccountTypeMax, sca.CalUpKeepJson
		  FROM #sCalRollingUp_Cal AS c
		  OUTER APPLY( SELECT CalUpKeepJson = (SELECT *  FROM  #sCalRollingUp_Cal sca WHERE sca.AgentCodeIn = c.AgentCodeIn FOR JSON PATH)) AS sca
		  WHERE c.RankByAgent = 1;
	END
	ELSE 
	BEGIN
		 SELECT @pResultJson 	= (
			SELECT c.RowIndex, c.AgentCodeIn, c.UpType, c.RuleCheckType, c.RsIsMain, c.RecIsUpLevel, c.RecIsUpMaxLevel, c.RankByAgent, c.RollTranDtlRid, c.TranNo, c.WDate, 
				c.CompNo, c.CageCodeIn, c.YearMth, c.CheckInRollingMaxDateTime, c.RollDateTime, c.OutDateTime, c.RollingAmtHKD, c.RollingAmtHKD_OneGame, c.TotRollingAmtHKD, 
				c.Rule_RollingUpAmt, c.UpToAccountType, c.UpToLevelDate, c.UpToMemberDate,c.TotRollingAmtHKDDesc, c.Rule_RollingUpAmtDesc, c.TotRollingAmtHKD_Month, c.TotRollingAmtHKD_Month_ExcludeUsed, 
				c.ParamRollDateTimeStartGreaterThan, c.ParamRollDateTimeEnd, c.ParamAccountTypeMin, c.ParamAccountTypeMax , CalUpKeepJson = sca.CalUpKeepJson
			  FROM #sCalRollingUp_Cal AS c
			  OUTER APPLY( SELECT CalUpKeepJson = (SELECT *  FROM  #sCalRollingUp_Cal sca WHERE sca.AgentCodeIn = c.AgentCodeIn FOR JSON PATH)) AS sca
			 WHERE c.RankByAgent = 1
			  FOR JSON PATH
			);


	END


	IF OBJECT_ID('tempdb..#sCalRollingUp_Cal') IS NOT NULL
		DROP TABLE #sCalRollingUp_Cal;

	IF OBJECT_ID('tempdb..#sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4') IS NOT NULL
		DROP TABLE #sGamblersList_GetAgentAcctTypeGamblerAccountTypeCalV4;
	IF OBJECT_ID('tempdb..#sAgentUpList_Cal') IS NOT NULL
		DROP TABLE #sAgentUpList_Cal;
	IF OBJECT_ID('tempdb..#sCheckInList_Cal') IS NOT NULL
		DROP TABLE #sCheckInList_Cal;
	IF OBJECT_ID('tempdb..#sG01AgentList_Cal') IS NOT NULL
		DROP TABLE #sG01AgentList_Cal;
	IF OBJECT_ID('tempdb..#sN01AgentList_Cal') IS NOT NULL
		DROP TABLE #sN01AgentList_Cal;
	 IF OBJECT_ID('tempdb..#sUsedRollingDt_Cal') IS NOT NULL
		DROP TABLE #sUsedRollingDt_Cal;

END
GO
