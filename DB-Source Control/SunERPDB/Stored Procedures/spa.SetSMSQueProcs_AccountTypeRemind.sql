SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSMSQueProcs_AccountTypeRemind] (
	/*
		版面：每个月15號12点需要用job去call，insert data 到SUNERP.dbo.SMSQueProcs
		Remark: R#65399,OP#35135 尊華會新提醒SMS
		2019-11-28 OP#34846,OP#32175, 表dbo.eAgentAccountTypeTranV2加了wRecStatus字段,加上过滤wRecStatus = 'A'
		2020-02-06 OP#36675,program 會籍計算級別方式,玩program 既都唔計會籍級別 
		2020-02-10 OP#36096 [新會籍] 澳洲場館的負轉碼數不計算在會籍
		2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送,尊華會新提醒SMS
		2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle

		DECLARE @sErrCode INT, 
			    @sErrMsg NVARCHAR(200);

		EXEC [spa].[SetSMSQueProcs_AccountTypeRemind] '', 'N', @sErrCode OUTPUT, @sErrMsg OUTPUT

		SELECT @sErrCode,@sErrMsg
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
			@sAgentAccountTypeTranV2RID				BIGINT,
			@sAgentCodeIn							VARCHAR(14),
			@sMainCompNo							INT = 95,
			@sStartDateTime_LastMonth				DATETIME2(7), --上個月的開始時間
			@sEndDateTime_LastMonth					DATETIME2(7) --上個月的結束時間


	--B數要算的公司（只計菲律賓+西港再除以2）
	CREATE TABLE #sBPlayCompList(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);

	--最后一次層級變動是在上個月，並且是升級，而且這個月沒任何的層級改變（注意：如果這個月有平級的暫時不需要）
	CREATE TABLE #sAgentListAccountTypeUpLastMonth(
		AgentCodeIn VARCHAR(14),
		AgentAccountTypeTranV2RID BIGINT,
		AccountTypeTo VARCHAR(10),
		UpdDt DATETIME2(7)
	)
	CREATE INDEX index_AgentCodeIn ON #sAgentListAccountTypeUpLastMonth(AgentCodeIn)

	CREATE TABLE #sAccountTypeRemindList (
		RowNum BIGINT PRIMARY KEY,
		AgentAccountTypeTranV2RID BIGINT,
		AgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sTelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

	--2019-11-18 OP#34905 exclude 外團線
	DECLARE @sOtherLineGrp TABLE(
		wLineGrp NVARCHAR(10)
	)

	INSERT INTO #sTelebetTranAPlayBEX(AdmissionID)
	SELECT tt.AdmissionID --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN RollsMary.dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN RollsMary.dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0

	INSERT INTO @sOtherLineGrp
	(
		wLineGrp
	)
	SELECT wLineGrp
	FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()

	 --澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	CREATE TABLE #sAustCompList_Cal(
		wCompNo INT,
		wCageCodeIn VARCHAR(14)
	);
	-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
	SELECT mc.wCompNo,mc.wCageCodeIn		
	FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
	Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
	WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

	SELECT @sStartDateTime_LastMonth = msp.wStartDateTime, @sEndDateTime_LastMonth = msp.wEndDateTime
	FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
	WHERE msp.wCompNo = @sMainCompNo AND
		  (DATEADD(MONTH,-1,@sCurrDateTime)) BETWEEN msp.wStartDateTime AND msp.wEndDateTime

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
		--因為曾經出現過Set job為每日,導致每日都發的問題，所以加上是不是15號的判斷，只是15號那日才發
		IF DATEPART(DAY,@sCurDate) = 15 OR @pIsManual = 'Y'
		BEGIN

			;WITH cteAgentAccountTypeTranV2 AS(
				SELECT eaatt.RowID,eaatt.wAgentCodeIn,eaatt.wAccountTypeFm,eaatt.wAccountTypeTo,eaatt.wUpdDt,ROW_NUMBER() OVER(PARTITION BY eaatt.wAgentCodeIn ORDER BY eaatt.wUpdDt DESC) AS wRowNum
				FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaatt 
				WHERE eaatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
			)
			INSERT INTO #sAgentListAccountTypeUpLastMonth
			(
				AgentCodeIn,
				AgentAccountTypeTranV2RID,
				AccountTypeTo,
				UpdDt
			)
			SELECT caattv.wAgentCodeIn,caattv.RowID,caattv.wAccountTypeTo,caattv.wUpdDt
			FROM cteAgentAccountTypeTranV2 caattv
			INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = caattv.wAgentCodeIn
			LEFT JOIN @sOtherLineGrp solg ON (solg.wLineGrp = ma.wLineGrp OR solg.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
			WHERE caattv.wRowNum = 1 AND
				  (
					(LEFT(caattv.wAccountTypeFm,1) = LEFT(caattv.wAccountTypeTo,1) AND caattv.wAccountTypeFm < caattv.wAccountTypeTo) OR
					(caattv.wAccountTypeFm = 'N01')
				  ) AND
				  (LEFT(caattv.wAccountTypeTo,1) = 'G' OR caattv.wAccountTypeTo = 'A01') AND --暂时只有這些需要發送
				  solg.wLineGrp IS NULL AND--2019-11-18 OP#34905 exclude 外團線
				  ma.wAgentCodeIn NOT IN('5000013343','9500026158') AND 
				  ma.wStatus IN ('A','I') AND--特別Handle，不是人來的，算外線
				  caattv.wUpdDt BETWEEN @sStartDateTime_LastMonth AND @sEndDateTime_LastMonth AND --最後一次動作是在上個月，並且是升級
				  (caattv.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
				  AND NOT (PATINDEX('%[^ A-z]%',ma.wAgentCode) = 0 OR ma.wAgentCode LIKE N'%組') --2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送

			--參考sp:[RollsMary].[util].[RecalAgentBalRollingDay]
			;WITH cteAllRollTranDtl AS(
				SELECT ertd.RowID, ertd.wCompNo, ertd.wCageCodeIn, ertd.wTranNo, ertd.wRollDateTime, ertd.wRolling, ertd.wSettleInstantTranNo, ertd.wAgentCodeIn, ertd.wFxRate, ertd.wFxRateChip, ertd.wSetType
				FROM RollsMary.dbo.eRollTranDtl AS ertd WITH (NOLOCK)

				UNION ALL

				SELECT vrtd.RowID, vrtd.wCompNo, vrtd.wCageCodeIn, vrtd.wTranNo, vrtd.wRollDateTime,vrtd.wRolling, vrtd.wSettleInstantTranNo, vrtd.wAgentCodeIn, vrtd.wFxRate, vrtd.wFxRateChip, vrtd.wSetType
				FROM RollsMary.arch.vwRollTranDtl AS vrtd WITH (NOLOCK)
			),cteAllRollTran AS(
			   SELECT CASE WHEN ert.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE ert.wShowType END AS wShowType, ert.wTranNo, ert.wProgramCentreRID
			   FROM RollsMary.dbo.eRollTran AS ert WITH (NOLOCK)
			   LEFT JOIN #sTelebetTranAPlayBEX ttapb ON ert.wTelbSessionID = ttapb.AdmissionID

			   UNION ALL

			   SELECT CASE WHEN vrt.wShowType = 'BE' AND ttapb.AdmissionID IS NOT NULL THEN 'BEX' ELSE vrt.wShowType END AS wShowType, vrt.wTranNo, vrt.wProgramCentreRID
			   FROM RollsMary.arch.vwRollTran AS vrt WITH (NOLOCK)
			   LEFT JOIN #sTelebetTranAPlayBEX ttapb ON vrt.wTelbSessionID = ttapb.AdmissionID
			),cteRolling AS(
				SELECT sal.AgentCodeIn,
					   cartd.wCageCodeIn AS CageCodeIn,
					   RollingAPlay_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(cart.wShowType, '') IN ('', 'BX', 'BEX', 'E') THEN IIF(ISNULL(cartd.wSettleInstantTranNo, '') <> '', 0, cartd.wRolling * cartd.wFxRate * cartd.wFxRateChip) ELSE 0 END), 0),
					   RollingBPlay_WithoutInstant = ISNULL(SUM(CASE WHEN ISNULL(cart.wShowType, '') IN ('B', 'BG', 'BE') THEN IIF(ISNULL(cartd.wSettleInstantTranNo, '') <> '', 0, cartd.wRolling * cartd.wFxRate * cartd.wFxRateChip) ELSE 0 END), 0)
				FROM #sAgentListAccountTypeUpLastMonth sal
				INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = sal.AgentCodeIn  AND mal.wExpireYearMth = ''
				INNER JOIN cteAllRollTranDtl cartd ON cartd.wAgentCodeIn = mal.wAgentCodeIn AND cartd.wRollDateTime > sal.UpdDt
				INNER JOIN cteAllRollTran cart ON cart.wTranNo = cartd.wTranNo
				LEFT JOIN  #sAustCompList_Cal AS sacl ON sacl.wCageCodeIn = cartd.wCageCodeIn
				WHERE (LEFT(sal.AccountTypeTo,'1') <> 'G' OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn) AND --玩家只需要計算本戶的
					  cart.wProgramCentreRID IS NULL --2020-02-06 OP#36675,program 會籍計算級別方式,玩program 既都唔計會籍級別 
					  AND (sacl.wCompNo IS NULL OR NOT(sacl.wCompNo IS NOT NULL AND ISNULL(cartd.wSetType,'') = 'KEY' AND cartd.wRolling < 0)) --2020-02-10，澳洲場館的負Rolling不計
				GROUP BY sal.AgentCodeIn, cartd.wCageCodeIn
			),cteTotalRolling AS(
				SELECT cr.AgentCodeIn,SUM(ISNULL(cr.RollingAPlay_WithoutInstant, 0) + ISNULL(IIF(sbpcl.wCageCodeIn IS NOT NULL,cr.RollingBPlay_WithoutInstant / 2, 0), 0)) AS Rolling
				FROM cteRolling cr
				LEFT JOIN #sBPlayCompList AS sbpcl ON sbpcl.wCageCodeIn = cr.CageCodeIn --B數（只計菲律賓+西港再除以2）
				GROUP BY cr.AgentCodeIn
			)
			INSERT INTO #sAccountTypeRemindList
			(
				RowNum,
				AgentAccountTypeTranV2RID,
				AgentCodeIn
			)
			SELECT ROW_NUMBER() OVER(ORDER BY sal.AgentCodeIn),
				   sal.AgentAccountTypeTranV2RID,
				   sal.AgentCodeIn
			FROM #sAgentListAccountTypeUpLastMonth sal
			LEFT JOIN cteTotalRolling ctr ON ctr.AgentCodeIn = sal.AgentCodeIn
			WHERE ISNULL(ctr.Rolling,0) = 0

			SELECT @sRecCount = COUNT(1)
			FROM #sAccountTypeRemindList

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
				SELECT @sAgentAccountTypeTranV2RID = AgentAccountTypeTranV2RID, @sAgentCodeIn = AgentCodeIn
				FROM #sAccountTypeRemindList 
				WHERE RowNum = @sRuningIndex

				SET @sJsonSMSQueRequest = (
					SELECT  'ACCOUNTTYPE_REMIND' AS pSMSType,
							@sAgentAccountTypeTranV2RID AS pRowID,
							@sAgentCodeIn AS pAgentCodeIn 
					FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				)


				SET @sXMLSMSQueProcs = (
					SELECT			0								AS RowID,
									95								AS CompNo, --因為CompNo為10會卡到Pit的SMS，所以改為95先
									'ACCOUNTTYPE_REMIND'				AS SMSType,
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

	 --  IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
		--       ROLLBACK;
		--END
		
		-- Write Log
  		EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH

	IF OBJECT_ID('tempdb..#sBPlayCompList') IS NOT NULL
		DROP TABLE #sBPlayCompList;

	IF OBJECT_ID('tempdb..#sAgentListAccountTypeUpLastMonth') IS NOT NULL
		DROP TABLE #sAgentListAccountTypeUpLastMonth;

	IF OBJECT_ID('tempdb..#sAccountTypeKeepList') IS NOT NULL
		DROP TABLE #sAccountTypeKeepList;

	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX;

	IF OBJECT_ID('tempdb..#sAccountTypeRemindList') IS NOT NULL
		DROP TABLE #sAccountTypeRemindList;

	IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal	

END



GO
