SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcs_AccountTypeKeep] (
	/*
		版面：每日12点需要用job去call，insert data 到SUNERP.dbo.SMSQueProcs
		Remark: R#63633,OP#34381 會籍部需要發送SMS, 會籍保持身份
		2019-10-29, [CalAgentAccountTypeUpDownV4] 加字段
		2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送,保持身份SMS
		2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle

		DECLARE @sErrCode INT, 
			    @sErrMsg NVARCHAR(200);

		EXEC [spa].[SetSMSQueProcs_AccountTypeKeep] '', 'N', @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode,@sErrMsg

		--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pIsManual		VARCHAR(1), --手動發送
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount						INT = 0,
			@sCurrDateTime							DATETIME2(7) = dbo.fnUTC8Now(),
			@sCurDate								DATE = GETDATE(),
			@sRecCount								INT = 0,
			@sRuningIndex							INT = 1,
			@sJsonSMSQueRequest						NVARCHAR(MAX),
			@sXMLSMSQueProcs						NVARCHAR(MAX),
			@sAgentCodeIn							VARCHAR(14),
			@sAccountType							VARCHAR(10),
			@sNeedRollingAmtHKD_OneGame_ToKeepGade  NUMERIC(18,4),
			@sMoreRollingAmtHKD_ToKeepGade			NUMERIC(18,4),
			@sIOUOverDay							INT

	CREATE TABLE #sAgentAccountTypeUpDownList (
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

	CREATE TABLE #sAccountTypeKeepList (
		RowNum BIGINT PRIMARY KEY,
		AgentCodeIn VARCHAR(14),
		AccountType VARCHAR(10),
		NeedRollingAmtHKD_OneGame_ToKeepGade NUMERIC(18,4),
		MoreRollingAmtHKD_ToKeepGade NUMERIC(18,4),
		IOUOverDay INT
	)

	--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
	DECLARE @sOtherLineGrp TABLE(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO @sOtherLineGrp
	(
		wLineGrp
	)
	SELECT wLineGrp
	FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		--因為曾經出現過Set job為每日,導致每日都發的問題，所以加上是不是15號的判斷，只是15號那日才發
		IF DATEPART(DAY,@sCurDate) = 15 OR @pIsManual = 'Y'
		BEGIN

			INSERT INTO #sAgentAccountTypeUpDownList (wRowIndex, wAgentCodeIn, wDate, wAgentType, wRuleGroup, wYearMth, wHasUpdate, wIsNeedUpDown, wIsNeedRefreshDate, wRuleCheckType_Cal, wYearMth_Cal, wAccountType_Org, wAccountType_Cal, 
				wAccountType_New, wRollingAmtHKD_Month, wRollingAmtHKD_OneGame, wRollingDay, wIOUOverDay, wRollingAmtHKD_Month_In_Cal, wRollingAmtHKD_OneGame_In_Cal, wRollingDay_In_Cal, wIOUOverDay_In_Cal, wMemberDate_Org, 
				wMemberDate_Cal, wMemberDate_New, wLevelDate_Org, wLevelDate_Cal, wLevelDate_New, wAccountTypeGroup_Org, wAccountTypeGroup_AgentType, wAccountTypeGroup_Cal, wAccountTypeGroup_New, wRuleGade_Org, wRuleGade_Cal, 
				wRuleGade_New, wComingDegradeDay, wNeedRollingAmtHKD_OneGame_ToNextGade, wMoreRollingAmtHKD_ToNextGade, wThisGameMoreRollingAmtHKD_ToNextGade, wNeedRollingAmtHKD_OneGame_ToKeepGade, wMoreRollingAmtHKD_ToKeepGade, wNewRuleRid,wYearMth_CheckIn)
			EXEC [RollsMary].[spa].[CalAgentAccountTypeUpDownV4] @pAgentCodeIn, NULL, N'{"IsLimitThisMonthNearlyDown":"Y","IsLimitThisMonthNoRolling":"Y"}' 

			INSERT INTO #sAccountTypeKeepList
			(
				RowNum,
				AgentCodeIn,
				AccountType,
				NeedRollingAmtHKD_OneGame_ToKeepGade,
				MoreRollingAmtHKD_ToKeepGade,
				IOUOverDay
			)
			SELECT ROW_NUMBER() OVER(ORDER BY upl.wAgentCodeIn),
				   upl.wAgentCodeIn,
				   upl.wAccountType_Org,
				   upl.wNeedRollingAmtHKD_OneGame_ToKeepGade,
				   upl.wMoreRollingAmtHKD_ToKeepGade,
				   upl.wIOUOverDay
			FROM #sAgentAccountTypeUpDownList upl
			INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = upl.wAgentCodeIn
			LEFT JOIN @sOtherLineGrp solg ON (solg.wLineGrp = ma.wLineGrp OR solg.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
			WHERE upl.wAccountType_Org NOT IN('N01','S01') AND --因為這兩個級別是不需要發保持身份的SMS的，sp:[RollsMary].[spq].[GetAgentAccountTypeUpDown]也有Filter了
				  upl.wAgentCodeIn IS NOT NULL AND
				  upl.wAgentCodeIn <> '' AND
				  solg.wLineGrp IS NULL AND--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
				  ma.wAgentCodeIn NOT IN('5000013343','9500026158') AND--特別Handle，不是人來的，算外線
				  ma.wStatus IN ('A','I')
				  AND NOT (PATINDEX('%[^ A-z]%',ma.wAgentCode) = 0 OR ma.wAgentCode LIKE N'%組') --2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送

			SELECT @sRecCount = COUNT(1)
			FROM #sAccountTypeKeepList

			--方便到時check是否有run到job
			INSERT INTO SUNERP_Log.dbo.SpLog
			(
				NounceToken,
				SpName,
				SpParam,
				TestMode
			)
			VALUES
			(
				'',            -- NounceToken - varchar(50)
				OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
				CONCAT('@pDate=', @sCurDate,',','@pIsManual=',@pIsManual,',','@pRecCount=',@sRecCount),           -- SpParam - nvarchar(max)
				0              -- TestMode - int
			)

			WHILE @sRuningIndex <= @sRecCount 
			BEGIN
				SELECT @sAgentCodeIn = AgentCodeIn, 
					   @sAccountType = AccountType,
					   @sNeedRollingAmtHKD_OneGame_ToKeepGade = NeedRollingAmtHKD_OneGame_ToKeepGade,
					   @sMoreRollingAmtHKD_ToKeepGade = MoreRollingAmtHKD_ToKeepGade,
					   @sIOUOverDay = IOUOverDay
				FROM #sAccountTypeKeepList 
				WHERE RowNum = @sRuningIndex

				SET @sJsonSMSQueRequest = (
					SELECT  'ACCOUNTTYPE_KEEP' AS pSMSType,
							@sAgentCodeIn AS pAgentCodeIn,
							ISNULL(@sAccountType,'') AS pAccountType,
							ISNULL(@sNeedRollingAmtHKD_OneGame_ToKeepGade,0) AS pNeedRollingAmtHKD_OneGame_ToKeepGade,
							ISNULL(@sMoreRollingAmtHKD_ToKeepGade,0) AS pMoreRollingAmtHKD_ToKeepGade,
							ISNULL(@sIOUOverDay,0) AS pIOUOverDay
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				)


				SET @sXMLSMSQueProcs = (
					SELECT			0								AS RowID,
									95								AS CompNo, --因為CompNo為10會卡到Pit的SMS，所以改為95先
									'ACCOUNTTYPE_KEEP'				AS SMSType,
									CONVERT(BIGINT,@sAgentCodeIn)   AS ReferRID,
									''								AS UUID,
									@sJsonSMSQueRequest				AS JsonRequest,
									''								AS JsonContent,
									'O'								AS RecStatus,
									@sCurrDateTime					AS CrtDT,
									1000000000						AS CrtBy,
									@sCurrDateTime					AS UpdDT,
									1000000000						AS UpdBy,
									''								AS Response,
									5								AS Priority,
									@sCurrDateTime					AS ActionDT,
									0								AS FailCount
					FOR XML RAW('Record'), ROOT('DataSet')
				)

				EXEC SUNERP.spa.SetSMSQueProcs  @pXML = @sXMLSMSQueProcs,                 -- xml
												@pActionType = 'I',            -- char(1)
												@pMainCompNo = 10,             -- int
												@pTestMode = 0,               -- int
												@pIsReturnRID = 'N',           -- char(1)
												@pNonceToken = '',            -- varchar(64)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode <> 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);	
				END	

				SET @sRuningIndex = @sRuningIndex + 1;
			END

		END
		ELSE
		BEGIN
			--方便到時check是否有run到job
			INSERT INTO SUNERP_Log.dbo.SpLog
			(
				NounceToken,
				SpName,
				SpParam,
				TestMode
			)
			VALUES
			(
				'',            -- NounceToken - varchar(50)
				OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
				CONCAT('@pDate=', @sCurDate,',','@pIsManual=',@pIsManual,',','@pRecCount=',0,',@pErrorMessage:Not 15th of the month'),           -- SpParam - nvarchar(max)
				0              -- TestMode - int
			)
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
        
			SET @sErrorNum = ERROR_NUMBER(); 
			SET @sCatchErrorMessage = ERROR_MESSAGE(); 
			SET @xstate = XACT_STATE(); 
			SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
		       ROLLBACK;
		END
		
		-- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH

	IF OBJECT_ID('tempdb..#sAgentAccountTypeUpDownList') IS NOT NULL
		DROP TABLE #sAgentAccountTypeUpDownList;

	IF OBJECT_ID('tempdb..#sAccountTypeKeepList') IS NOT NULL
		DROP TABLE #sAccountTypeKeepList;
END

GO
