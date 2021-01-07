SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[Other2Agent_GenAgentAccountTypeUpDownV4]
(
/*
exec [util].[Other2Agent_GenAgentAccountTypeUpDownV4] 'Y'


exec [util].[Other2Agent_GenAgentAccountTypeUpDownV4] 'N'
*/
	@pIsPreview VARCHAR(1) = 'Y' --N/Y  
)
/*
	Case1.原本是外線, 現在是不是外線的Agent, 要Cal升級
	Case2.所有所線變爲 N01
	*/
AS
BEGIN

	DECLARE  @pDate DATE = '2019-10-31', -- 用一個月最後一天
			 @pFilterJson  NVARCHAR(MAX)  = N'{"IsFirstRun":"Y","ReturnAgentLimitParamIn":"N"}';

    DECLARE	@sBeginTranCount INT = 0,
			@sNextYearMonth VARCHAR(6) = '',--下個月,用於GEN AgentAccTypeSnapshot
			@sLongTermDateTime	DATETIME2(7) = '2099-12-31 23:59:59';

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now(),
		    @sBatchNo int;

	SET @sNextYearMonth = FORMAT(DATEADD(MONTH,1,@pDate),'yyyyMM');
	
	PRINT(@sNextYearMonth)
	DECLARE @sAgentList NVARCHAR(max)--
	--外線Line Old
		CREATE TABLE #sOtherLine_Old (
			wLineGrp	NVARCHAR(10)
		)
		CREATE TABLE #sCalAgentAccountTypeUpDownV4RtnList (
			wRowIndex	INT , --用於查回自己方便一些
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
		--外線Line New
		CREATE TABLE #sOtherLine_New (
			wLineGrp	NVARCHAR(10)
		)

		--外線戶口, 玩家/Agent都不看外線  Old
		CREATE TABLE #sOtherLineGrpList_Old (		
			wAgentCodeIn	VARCHAR(14)
		)

		--外線戶口, 玩家/Agent都不看外線 New
		CREATE TABLE #sOtherLineGrpList_New (		
			wAgentCodeIn	VARCHAR(14)
		)
		
		
		--Case1.原本是外線, 現在是不是外線的, 要升級
		CREATE TABLE  #sAgentList_OldIsOther(		
			wAgentCodeIn	VARCHAR(14)
		)

		INSERT INTO #sOtherLine_Old(wLineGrp)
	     	SELECT wLineGrp FROM [dbo].[fnAgentAccountTypeUpDownV4OtherLine] ();

		INSERT INTO #sOtherLine_New(wLineGrp)
			SELECT wLineGrp FROM [dbo].[fnAgentAccountTypeUpDownV4OtherLine] ();
			
		--舊外線AgentList
		INSERT INTO #sOtherLineGrpList_Old ( wAgentCodeIn )		
		SELECT DISTINCT ma.wAgentCodeIn 
		FROM dbo.mAgent ma
		INNER JOIN #sOtherLine_Old col
			ON (col.wLineGrp = ma.wLineGrp 
				OR col.wLineGrp = ma.wShareGrp)
		WHERE
			ma.wType = 'AGENT' AND ma.wStatus IN('A','I');	
			
		INSERT INTO #sOtherLineGrpList_Old
		(
			wAgentCodeIn
		)VALUES
			('5000013343'), 
			('9500026158')

		--新外線AgentList
		INSERT INTO #sOtherLineGrpList_New ( wAgentCodeIn )		
		SELECT DISTINCT ma.wAgentCodeIn 
		FROM dbo.mAgent ma
		INNER JOIN #sOtherLine_New AS soln 
			ON (soln.wLineGrp = ma.wLineGrp OR soln.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
		WHERE
			ma.wType = 'AGENT' AND ma.wStatus IN('A','I');;	
			
		INSERT INTO #sOtherLineGrpList_New
		(
			wAgentCodeIn
		)VALUES
			('5000013343'), 
			('9500026158')

			
		--Case1.原本是外線, 現在是不是外線的, 要升級
		;WITH cteOldIsOter AS (
			SELECT solglo.wAgentCodeIn
				FROM #sOtherLineGrpList_Old AS solglo
				LEFT JOIN #sOtherLineGrpList_New AS solgln ON solgln.wAgentCodeIn = solglo.wAgentCodeIn
				WHERE solgln.wAgentCodeIn IS NULL
		)
		INSERT INTO #sAgentList_OldIsOther(wAgentCodeIn)
		   SELECT coio.wAgentCodeIn FROM cteOldIsOter coio;



	SET @sAgentList = (SELECT wAgentCodeIn FROM #sAgentList_OldIsOther FOR JSON PATH);

	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
		IF ISNULL(@pIsPreview,'N') <> 'Y'
		BEGIN
			SELECT N'RUN'
		END
		ELSE
		BEGIN
			SELECT N'Only Preview'
		END

		IF ISNULL(@pIsPreview,'N') <> 'Y'
		BEGIN
			EXEC Rollsmary.dbo.spaNextSeq @pCompNo = 10, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;
		END

	INSERT INTO #sCalAgentAccountTypeUpDownV4RtnList(wRowIndex,wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid, wYearMth_CheckIn)
	EXEC Rollsmary.spa.CalAgentAccountTypeUpDownV4 @pAgentList=@sAgentList, -- nvarchar(max)
	    @pDate='2020-06-04', -- date
	    @pFilterJson=N'{"IsFirstRun":"Y","ReturnAgentLimitParamIn":"Y"}' -- nvarchar(max)

		DELETE #sCalAgentAccountTypeUpDownV4RtnList WHERE ISNULL(wAccountType_New,'') = ''
	  IF ISNULL(@pIsPreview,'N') <> 'Y'
			BEGIN
				IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
				END

				-- Skip all trigger, test Use
				DECLARE @sContext_info VARBINARY(128);
				SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
				SET CONTEXT_INFO @sContext_info;

				--1.Update mAgent.AccountType
				UPDATE ma
						SET ma.wAccountType = scaatudvrl.wAccountType_New,
							ma.wUpdDt = @sNow
					FROM RollsMary.dbo.mAgent AS ma
					INNER JOIN #sCalAgentAccountTypeUpDownV4RtnList AS scaatudvrl ON ma.wAgentCodeIn = scaatudvrl.wAgentCodeIn AND scaatudvrl.wHasUpdate = 'Y'
					WHERE ISNULL(ma.wAccountType,'') <> ISNULL(scaatudvrl.wAccountType_New,'')

	
				--2.GEN 一條平級的記錄
				DECLARE @sRecCount AS INT , @sRID BIGINT, @sStartRID BIGINT ;
				SELECT @sRecCount = COUNT(1) FROM #sCalAgentAccountTypeUpDownV4RtnList AS scaatudvrl WHERE scaatudvrl.wHasUpdate = 'Y'

				EXEC RollsMary.spa.GetRowID_MutV2 10, 'eAgentAccountTypeTranV2', @sRecCount, @pReturnRID = @sRID output;

				SET @sStartRID = @sRID - (@sRecCount)
				INSERT INTO dbo.eAgentAccountTypeTranV2(RowID, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, wStatus, wUpdBy, wUpdDt, 
					wValidDate, wNewStarCount, wPopStarCount, wStarCount, wKingCount, wRollingAmt, wIsManual, wRemark, wMemberDate, wLevelDate, wAgentLabelElite, wPrePopStarCount, wPreStarCount)
				SELECT RowID =  @sStartRID + (ROW_NUMBER() OVER (ORDER BY scaatudvrl.wRowIndex)) , 
						@sBatchNo, wDate = scaatudvrl.wDate, 
						wAgentCodeIn, 
						wAccountTypeFm = scaatudvrl.wAccountType_New, --第一次上Live,加一個平級
						wAccountTypeTo = scaatudvrl.wAccountType_New, 
						wStatus = 'E',--加一個平級
						 wUpdBy = 0, 
						 wUpdDt = @sNow, 
						wValidDate = scaatudvrl.wMemberDate_New, -- --2019-10-21,OP#32175,舊過期字段已經不用，用wMemberDate & wLevelDate 判斷過期
						wNewStarCount = 0, 
						wPopStarCount = 0, 
						wStarCount = 0, 
						wKingCount = 0, 
						wRollingAmt = ISNULL(scaatudvrl.wRollingAmtHKD_Month,0), 
						wIsManual = 'N', 
						wRemark = N'2020-06-04 新會籍更新', 
						wMemberDate = scaatudvrl.wMemberDate_New, 
						wLevelDate = scaatudvrl.wLevelDate_New, 
						wAgentLabelElite = '', 
						wPrePopStarCount = 0, 
						wPreStarCount = 0
					FROM #sCalAgentAccountTypeUpDownV4RtnList AS scaatudvrl
					WHERE scaatudvrl.wHasUpdate = 'Y'

				--3.AgentAccTypeSnapshot要加入個月的 201911(所有都要Insert, 不管有沒Update)
				--有Record的Update
				UPDATE aats	
					SET aats.AccountType = scaatudvrl.wAccountType_New,
						aats.UpdDT = @sNow
					FROM SUNERP.dbo.AgentAccTypeSnapshot AS aats 
					INNER JOIN #sCalAgentAccountTypeUpDownV4RtnList AS scaatudvrl ON scaatudvrl.wAgentCodeIn = aats.AgentCodeIn 
					WHERE aats.YearMth = @sNextYearMonth AND ISNULL(aats.AccountType,'') <> ISNULL(scaatudvrl.wAccountType_New,'');
				--沒有的Insert
				;WITH cteSnapShot AS (
					SELECT scaatudvrl.wAgentCodeIn, scaatudvrl.wAccountType_New
						FROM #sCalAgentAccountTypeUpDownV4RtnList AS scaatudvrl
						LEFT JOIN SUNERP.dbo.AgentAccTypeSnapshot AS aats ON scaatudvrl.wAgentCodeIn = aats.AgentCodeIn AND aats.YearMth = @sNextYearMonth
						WHERE aats.YearMth IS NULL
				)
				INSERT INTO SUNERP.dbo.AgentAccTypeSnapshot(AgentCodeIn, YearMth, AccountType, UpdDT)
					SELECT css.wAgentCodeIn, @sNextYearMonth, css.wAccountType_New, @sNow
						FROM cteSnapShot css
		
		
				--寫Log
			   ;WITH cteUpdateAgentList AS (
							SELECT @sNow AS wCurDateTime, @sBatchNo AS wBatchNo, '' AS wFilterAgentCodeIn, @pFilterJson AS wFilterJson,@pDate AS wFilterDate,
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

						 SELECT  u.wCurDateTime, 'FirstRun' ,u.wBatchNo, u.wFilterAgentCodeIn, u.wFilterJson, u.wFilterDate, u.wIsFirstRun, u.wAgentCodeIn, u.wNewRuleRid, u.wDate, u.wAgentType, u.wRuleGroup, u.wYearMth, u.wHasUpdate, u.wYearMth_Cal,u.wYearMth_CheckIn, u.wAccountType_Org, u.wAccountType_New, u.wMemberDate_Org, u.wMemberDate_New, u.wLevelDate_Org, u.wLevelDate_New, u.wRollingAmtHKD_Month, u.wRollingAmtHKD_OneGame, u.wRollingDay, u.wIOUOverDay, u.wIsNeedUpDown, u.wIsNeedRefreshDate, u.wRuleCheckType_Cal, 
							 u.wAccountType_Cal, u.wRollingAmtHKD_Month_In_Cal, u.wRollingAmtHKD_OneGame_In_Cal, u.wRollingDay_In_Cal, u.wIOUOverDay_In_Cal, u.wMemberDate_Cal, u.wLevelDate_Cal, u.wAccountTypeGroup_Org, u.wAccountTypeGroup_AgentType, u.wAccountTypeGroup_Cal, u.wAccountTypeGroup_New, u.wRuleGade_Org, u.wRuleGade_Cal, u.wRuleGade_New, u.wComingDegradeDay, u.wNeedRollingAmtHKD_OneGame_ToNextGade, u.wMoreRollingAmtHKD_ToNextGade, 
							 u.wThisGameMoreRollingAmtHKD_ToNextGade, u.wNeedRollingAmtHKD_OneGame_ToKeepGade, u.wMoreRollingAmtHKD_ToKeepGade 			
							FROM cteUpdateAgentList u;	



				IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
					COMMIT
				END

			END---END RUN


		;WITH cteRtnList AS (
			SELECT r.wDate AS N'計算日期',r.wAgentCodeIn,ma.wAgentCode,ma.wCName, ma.wAgentLevel,ma.wWrittenLang,ma.wAgentType, ma.wStatus,
				   r.wAccountType_Org AS wAccountTypeFm, 
				   r.wAccountType_New AS wAccountTypeTo, 
				   upLvl.wAgentCode AS wLvlAgentCode, upLvl.wCName AS wLvlCName, upLvl.wAgentType AS  wLvlAgentType,
				  CAST(IIF(r.wMemberDate_New = @sLongTermDateTime,NULL, r.wMemberDate_New) AS DATE) N'會籍日期',CAST(IIF(r.wLevelDate_New = @sLongTermDateTime,NULL,r.wLevelDate_New) AS DATE) N'級別日期',
				  r.wYearMth_CheckIn AS N'最近CheckIn的月份', r.wYearMth_Cal AS N'符合的月份', r.wRuleCheckType_Cal AS N'中的Rule', r.wRollingAmtHKD_Month AS N'201910RollingMonth', r.wRollingAmtHKD_OneGame AS N'201910OneGame', r.wRollingDay, r.wIOUOverDay AS Max_IOUOverDay_Downline  
			   
				FROM #sCalAgentAccountTypeUpDownV4RtnList r
				LEFT JOIN Rollsmary.dbo.mAgent AS ma ON r.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN dbo.mAgent AS upLvl ON  ma.wUpLvlAgentCodeIn = upLvl.wAgentCodeIn
				--WHERE ISNULL(r.wAccountType_Org,'') <> ISNULL(r.wAccountType_New,'')

		)
		SELECT *  
			FROM cteRtnList r
			ORDER BY r.wAgentCode;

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


        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
		PRINT('CATCH')
		PRINT(ERROR_MESSAGE());
		SELECT N'運行有Error' AS wTitle, ERROR_MESSAGE() AS wError
	END CATCH

	IF OBJECT_ID('tempdb..#sCalAgentAccountTypeUpDownV4RtnList')  IS NOT NULL
		DROP TABLE #sCalAgentAccountTypeUpDownV4RtnList;
	IF OBJECT_ID('tempdb..#sLookUp') IS NOT NULL
		DROP TABLE #sLookUp;
	IF OBJECT_ID('tempdb..#sWrittenLang') IS NOT NULL
		DROP TABLE #sWrittenLang;

	IF OBJECT_ID('tempdb..#sOtherLine_Old') IS NOT NULL
		DROP TABLE #sOtherLine_Old;
	IF OBJECT_ID('tempdb..#sOtherLine_New') IS NOT NULL
		DROP TABLE #sOtherLine_New;
	IF OBJECT_ID('tempdb..#sOtherLineGrpList_Old') IS NOT NULL
		DROP TABLE #sOtherLineGrpList_Old;
	IF OBJECT_ID('tempdb..#sOtherLineGrpList_New') IS NOT NULL
		DROP TABLE #sOtherLineGrpList_New;
	IF OBJECT_ID('tempdb..#sOtherLineGrpList_OldIsAgent') IS NOT NULL
		DROP TABLE #sOtherLineGrpList_OldIsAgent;
	IF OBJECT_ID('tempdb..#sAgentList_OldIsOther') IS NOT NULL
		DROP TABLE #sAgentList_OldIsOther;
    IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList;
END

		




GO
