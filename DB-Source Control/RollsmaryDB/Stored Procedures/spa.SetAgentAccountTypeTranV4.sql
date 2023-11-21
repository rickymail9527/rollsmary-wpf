SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentAccountTypeTranV4]
(
	/*
	    版面：保存級別升降記錄
		--------------------------------------------------------
		2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
		2019-11-14 R#64959,OP#34369,[新會籍] 尊華升降級SMS
		2019-11-25 wAgentLabelElite可以由參數傳
		2019-12-01_08:24:17  OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新,
		2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送,已升級SMS
		2020-03-02_16:22:57 OP#35598.P1 升級時記錄計算用到最新的場館： 加wUpdCompNo,wUpdCageCodeIn
		2020-05-20_15:44:34 OP#35292  [新會籍] 手動編輯會籍功能優化 加wSpecApprovalType
		2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle

	*/
	@pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
	@pJson		    NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pReturnResultSet CHAR(1) = 'N',
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
/*		Sample:

	BEGIN TRAN
	DECLARE   @pErrCode INT = 0 ,
			@pErrMsg NVARCHAR(200);
			EXEC Rollsmary.[spa].[SetAgentAccountTypeTranV4] 
			N'{
				"TestMode": "0",
				"NonceToken": "",
				"BatchNo": 300020,
				"LastUpdDT": "2019-06-20 11:33:23.46"
			  }',
			N'[{"RowID":0,"wBatchNo":0,"wDate":"2020-02-27","wAgentCodeIn":"8000011393","wAccountTypeFm":"G01","wAccountTypeTo":"G01",
			"wStatus":"E","wUpdBy":1000000000,"wUpdDt":"2020-02-27T09:47:34.7821133","wValidDate":"2020-05-27","wNewStarCount":0,"wRollingAmt":0.0000,"wIsManual":"Y","wStarCount":0,"wKingCount":0,
			"wRemark":"demo remark","wMemberDate":"2020-03-31T23:59:59","wLevelDate":"2099-12-31T23:59:59",
			"wAgentLabelElite":"6.未曾開通戶口 7.轉賬戶口 8.消費戶口","wPopStarCount":0,"wPrePopStarCount":0,"wPreStarCount":0,"wRecStatus":"A",
			"wLastTranV2Rid":10000000514777,"wRollingMaxDate":"2019-08-01T00:00:00","wIsFmManualChangeAcctType":"Y","wIsFmManualChangeData":"N","wIsFmManualRecal":" ",
			"wIsFmChangeRuleGroup":"N","wIsFmFirstCal":" ","wIsFmExpired":" ","wRsIsUp":" ","wRsIsDown":" ","wRsIsUpdAccTypeLevel":"N","wRsIsExtendMemberDt":" ","wRsIsExtendLevelDt":" ",
			"wRsIsUpdUsedRollingDt":"N","wRsIsThisMonthNearlyDown":" ","wRuleGroupFm":"GAMBLER","wRuleGroupTo":"GAMBLER","wSnapshotAccountTypeFm":"","wSnapshotAccountTypeTo":"","wRuleCheckType":"","wRuleYearMth":"",
			"wRollingAmtHKD_Month":0.0000,"wRollingAmtHKD_Month_ExcludeUsed":0.0000,"wRollingAmtHKD_OneGame":0.0000,"wOneGameRolling_RollTranNo":"","wLevelUsedLastRollTranNo":"","wRollingDay":0,"wIOUOverDay":0,
			"wSysRemark":"demo",
			"wRecKey":"DB1E69BE-4136-45BE-B6C0-AC204D0620EE","wMemberDateOrg":"2020-02-29T23:59:59","wLevelDateOrg":"2099-12-31T23:59:59","wUpdDataSource":"OP#36926_Upd_PointEp_And_LevelData_2020-02-26.sql",
			"wUpdDataAction":"MANUAL_CHG_ACCT_TYPE","wUpdDataTableName":"","wUpdDataTableRid":0,"wUpdCompNo":10,"wUpdCageCodeIn":"100000001"}]'
				,'I',10,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
			SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
		SELECT TOP 10 'eAgentAccountTypeTranV2 Insert',eaattv.wUpdCompNo, eaattv.wUpdCageCodeIn, * FROM Rollsmary.dbo.eAgentAccountTypeTranV2 AS eaattv WHERE eaattv.wBatchNo = '300020'
	ROLLBACK

*/
BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT OFF;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sThisTableName			VARCHAR(50) = 'eAgentAccountTypeTranV2', -- For RowID
			@sRuningIndex			INT = 1,
	    	@sBeginTranCount		INT = 0,
			@sRecCount				INT,
			@sActionType			CHAR(1),
			@sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sBatchNo				INT,
			@sVaildDate				DATE = CAST(dbo.fnUTC8Now() As date ),
			@sNowEndDateTime        DATETIME2 = DATEADD(SECOND,-1,DATEADD(DAY,1,CONVERT(DATETIME2,CONVERT(DATE,dbo.fnUTC8Now())))), --當天截止時間
			@sMothEndDateTime       DATETIME2 ,  --下月的開始時間
			@sAgentCodeIn           VARCHAR(14),
			@sAgentLabel            NVARCHAR(200),
			@sSpParam				NVARCHAR(MAX),
			@sQueProcsRowID			BIGINT,
			@sAccountTypeFm         VARCHAR(10),
			@sAccountTypeTo         VARCHAR(10),
			@sIsManual				VARCHAR(1),
			@sJsonSMSQueRequest		NVARCHAR(MAX),
			@sXMLSMSQueProcs		NVARCHAR(MAX),
			@sCurrDateTime			DATETIME2(7) = dbo.fnUTC8Now(),
			@sTranV2UpdDt			DATETIME2(7) = dbo.fnUTC8Now(),--爲了讓eAgentAccountTypeTranV4.wUpdDt 跟AgentAccType.UpdDT &  mAgent.wUpdDt 保持一致, 並且又不至於直接Call這個SP時, 跟實際時間相差太遠. 
			@sRollTranNo			VARCHAR(14),
			@sCompNo				INT,
			@sIsGetAgentLabelElite  VARCHAR(1) = 'N';

        SET @sMothEndDateTime = DATEADD(DAY,-DAY(DATEADD(MONTH,1,@sNowEndDateTime)) + 1,DATEADD(MONTH,1,@sNowEndDateTime));
        	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID
		--RETURN;

		DECLARE @sAgentLabel_ResultData TABLE
		(
			wAgentCodeIn VARCHAR(14)
			,wLabelCode VARCHAR(30)
			,wSeqNo INT
			,wLabelTitle NVARCHAR(100)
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

		 ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SetAgentAccountTypeTranV4
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),	
			BatchNo	    INT,
			LastUpdDT datetime2(7) 
		);
        
		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetAgentAccountTypeTranV4 ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sBatchNo = ISNULL(ds.BatchNo,0),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SetAgentAccountTypeTranV4 ds
		END

		--爲了讓eAgentAccountTypeTranV4.wUpdDt 跟AgentAccType.UpdDT &  mAgent.wUpdDt 保持一致, 並且又不至於直接Call這個SP時, 跟實際時間相差太遠. 
		SET @sTranV2UpdDt = IIF(DATEDIFF(MINUTE,@sLastUpdDT,@sTranV2UpdDt) < 10,@sLastUpdDT, @sTranV2UpdDt);

		---------- END Base Param------------------------------------   
		
		SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wDate ) ,
                *
        INTO    #sDataSet_SetAgentAccountTypeTranV4
        FROM    
			OPENJSON(@pJson)		
		WITH (RowID BIGINT, wBatchNo INT, wDate DATE, wAgentCodeIn VARCHAR(14), wAccountTypeFm VARCHAR(10), wAccountTypeTo VARCHAR(10), wStatus CHAR(1), 
			wUpdBy BIGINT, wUpdDt DATETIME2, wValidDate DATE, wNewStarCount INT, wRollingAmt NUMERIC, wIsManual CHAR(1), wStarCount INT, wKingCount INT, wRemark NVARCHAR(500), 
			wMemberDate DATETIME2, wLevelDate DATETIME2, wAgentLabelElite NVARCHAR(200), wPopStarCount INT, wPrePopStarCount INT, wPreStarCount INT, 
			wRecStatus CHAR(1), wLastTranV2Rid BIGINT, wRollingMaxDate DATETIME2(7), wUsedRollingStartDt DATETIME2(7), wUsedRollingEndDt DATETIME2(7), 
			wIsFmManualChangeAcctType CHAR(1), wIsFmManualChangeData CHAR(1),wIsFmManualRecal CHAR(1), wIsFmChangeRuleGroup CHAR(1), wIsFmFirstCal CHAR(1), wIsFmExpired CHAR(1), 
			wRsIsUp CHAR(1), wRsIsDown CHAR(1), wRsIsUpdAccTypeLevel CHAR(1), wRsIsExtendMemberDt CHAR(1), wRsIsExtendLevelDt CHAR(1), wRsIsUpdUsedRollingDt CHAR(1), wRsIsThisMonthNearlyDown CHAR(1), wRuleGroupFm VARCHAR(50), wRuleGroupTo VARCHAR(50), 
			wSnapshotAccountTypeFm VARCHAR(10), wSnapshotAccountTypeTo VARCHAR(10), wRuleCheckType VARCHAR(50), wRuleYearMth VARCHAR(6), wRollingAmtHKD_Month NUMERIC, 
			wRollingAmtHKD_Month_ExcludeUsed NUMERIC, wRollingAmtHKD_OneGame NUMERIC, wOneGameRolling_RollTranNo VARCHAR(14), wLevelUsedLastRollTranNo VARCHAR(14), 
			wRollingDay INT, wIOUOverDay INT, wSysRemark NVARCHAR(1500), wRecKey VARCHAR(36),wMemberDateOrg DATETIME2(7), wLevelDateOrg DATETIME2(7),  wUpdDataSource VARCHAR(50), wUpdDataAction VARCHAR(20), wUpdDataTableName VARCHAR(50), 
			wUpdDataTableRid BIGINT,
			wUpdCompNo INT,--OP#35598.P1 升級時記錄計算用到最新的場館
			wUpdCageCodeIn VARCHAR(14),
			wSpecApprovalType VARCHAR(30)
		);  

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
		--PRINT(@pBaseJson)
        --PRINT(@sBatchNo)

		--有傳wAgentLabelElite，不再重新取	
		IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetAgentAccountTypeTranV4 WHERE wAgentLabelElite IS NOT NULL) BEGIN
		   SET @sIsGetAgentLabelElite = 'Y'
		END

		IF ISNULL(@sBatchNo, 0) = 0
        BEGIN
			EXEC dbo.spaNextSeq @pCompNo = @pMainCompNo, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;
		END
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			IF @pActionType = 'I' BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentAccountTypeTranV4
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetAgentAccountTypeTranV4 SET RowID = @sRowID WHERE wRowNum = @sRuningIndex

					SELECT @sAgentCodeIn = wAgentCodeIn, 
					       @sAccountTypeFm = wAccountTypeFm,
						   @sAccountTypeTo = wAccountTypeTo,
						   @sIsManual = wIsManual
					FROM #sDataSet_SetAgentAccountTypeTranV4 
					WHERE wRowNum = @sRuningIndex

					IF @sIsGetAgentLabelElite = 'Y' BEGIN
						INSERT INTO @sAgentLabel_ResultData
						EXEC [spq].[GetAgentTypeLabelElite] @sAgentCodeIn

						SET @sAgentLabel = CONVERT(NVARCHAR(200),(SELECT CONVERT(VARCHAR(2), wSeqNo) + '.' + wLabelTitle + ' ' FROM @sAgentLabel_ResultData WHERE wAgentCodeIn = @sAgentCodeIn FOR XML PATH('')));
						UPDATE #sDataSet_SetAgentAccountTypeTranV4 SET wAgentLabelElite = RTRIM(@sAgentLabel) WHERE wRowNum = @sRuningIndex
						DELETE FROM @sAgentLabel_ResultData;
	                END
					IF ISNULL(@sIsManual,'N') <> 'Y' AND
					   (	--OP#34905,Exclude外團線
							NOT EXISTS(SELECT 1 
								       FROM RollsMary.dbo.mAgent ma 
									   INNER JOIN @sOtherLineGrp solg ON (solg.wLineGrp = ma.wLineGrp OR solg.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
									   WHERE ma.wAgentCodeIn = @sAgentCodeIn OR
										     ma.wAgentCodeIn IN('5000013343','9500026158') --特別Handle，不是人來的，算外線
									   )
					   )
					BEGIN
						--2019-10-11 R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS, 注意：手動改變層級是不需要發的
						--2019-11-14 R#64959,OP#34369,[新會籍] 尊華升降級SMS
						IF (	(@sAccountTypeFm <> @sAccountTypeTo) AND
								(
									LEFT(@sAccountTypeFm,1) = LEFT(@sAccountTypeTo,1) OR --尊盈-->尊盈,尊悦-->尊悦,尊皇-->尊皇
									@sAccountTypeFm = 'N01' OR --尊華會-->尊盈,尊悦,尊皇 
								    @sAccountTypeTo = 'N01' --尊盈,尊悦,尊皇-->尊華會
								)
							)
						BEGIN
							SET @sSpParam ='@pRowID=''' + CONVERT(VARCHAR(20),@sRowID) + '''' +
										   ',@pIsSendVIPFollow=''' + 'N' + ''''

			   				EXEC RollsMary.spa.GetRowId @pMainCompNo, 'eQueProcs', @sQueProcsRowID OUTPUT
							INSERT INTO RollsMary.dbo.eQueProcs
							(
								RowID,
								wCompNo,
								wProcsType,
								wSpName,
								wSpParam,
								wStatus,
								wCrtDt,
								wCrtBy,
								wUpdDt,
								wUpdBy,
								wResponse,
								wPriority
							)
							VALUES
							( 
								@sQueProcsRowID,	--RowId bigint
								ISNULL(@pMainCompNo,0),	-- wCompNo - int
								'AGENTACCOUNTTYPE_G_SMS',		-- wProcsType - varchar(50)
								'',		-- wSpName - varchar(50)
								@sSpParam,		--wSpParam - nvarchar(max)
								'O',			-- wStatus - varchar(1)
								@sCurrDateTime, -- wCrtDt - datetime2(7)
								1000000000,             -- wCrtBy - bigint
								@sCurrDateTime, -- wUpdDt - datetime2(7)
								1000000000,             -- wUpdBy - bigint
								NULL,           -- wResponse - nvarchar(max)
								5              -- wPriority - int
							)

							--2019-11-14 R#64959,OP#34369,[新會籍] 尊華升降級SMS,單獨發給VIP主跟進人
							SET @sSpParam ='@pRowID=''' + CONVERT(VARCHAR(20),@sRowID) + '''' +
										   ',@pIsSendVIPFollow=''' + 'Y' + ''''

			   				EXEC RollsMary.spa.GetRowId @pMainCompNo, 'eQueProcs', @sQueProcsRowID OUTPUT
							INSERT INTO RollsMary.dbo.eQueProcs
							(
								RowID,
								wCompNo,
								wProcsType,
								wSpName,
								wSpParam,
								wStatus,
								wCrtDt,
								wCrtBy,
								wUpdDt,
								wUpdBy,
								wResponse,
								wPriority
							)
							VALUES
							( 
								@sQueProcsRowID,	--RowId bigint
								ISNULL(@pMainCompNo,0),	-- wCompNo - int
								'AGENTACCOUNTTYPE_G_SMS',		-- wProcsType - varchar(50)
								'',		-- wSpName - varchar(50)
								@sSpParam,		--wSpParam - nvarchar(max)
								'O',			-- wStatus - varchar(1)
								@sCurrDateTime, -- wCrtDt - datetime2(7)
								1000000000,             -- wCrtBy - bigint
								@sCurrDateTime, -- wUpdDt - datetime2(7)
								1000000000,             -- wUpdBy - bigint
								NULL,           -- wResponse - nvarchar(max)
								5              -- wPriority - int
							)
						END

						--2019-11-26 R#65941,OP#35317,[新會籍]Sunpeople會籍部升降級推送，新會籍客人升级提醒(場館)
						/*
						IF (
								(LEFT(@sAccountTypeFm,1) = LEFT(@sAccountTypeTo,1) AND @sAccountTypeFm < @sAccountTypeTo) OR --同卡升級別
								(@sAccountTypeFm = 'N01' AND @sAccountTypeTo <> 'N01')
							)
						BEGIN
							SET @sRollTranNo = ''
							SET @sCompNo = 0

							SELECT TOP 1 @sRollTranNo = ertd.wTranNo, @sCompNo = ertd.wCompNo
							FROM RollsMary.dbo.eRollTranDtl ertd
							WHERE ertd.wAgentCodeIn = @sAgentCodeIn
							ORDER BY ertd.wRollDateTime DESC

							SET @sJsonSMSQueRequest = (
								SELECT 'ACCOUNTTYPE_UP_COMP' AS pSMSType,
									   @sRowID AS pRowID,
									   @sAgentCodeIn AS pAgentCodeIn,
									   @sRollTranNo AS pRollTranNo, --記錄下升級時用的是哪張轉碼卡
									   @sCompNo AS pCompNo --記錄下升級時在哪個場館
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
							)


							SET @sXMLSMSQueProcs = (
								SELECT			0					 AS RowID,
												@pMainCompNo         AS CompNo,
												'ACCOUNTTYPE_UP_COMP'	 AS SMSType,
												@sRowID              AS ReferRID,
												''					 AS UUID,
												@sJsonSMSQueRequest  AS JsonRequest,
												''                   AS JsonContent,
												'O'                  AS RecStatus,
												@sCurrDateTime		 AS CrtDT,
												1000000000			 AS CrtBy,
												@sCurrDateTime		 AS UpdDT,
												1000000000			 AS UpdBy,
												''                   AS Response,
												5                    AS Priority,
												@sCurrDateTime		 AS ActionDT
								FOR XML RAW('Record'), ROOT('DataSet')
							)

							EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXMLSMSQueProcs,                 -- xml
														   @pActionType = 'I',            -- char(1)
														   @pMainCompNo = @pMainCompNo,             -- int
														   @pTestMode = 0,               -- int
														   @pIsReturnRID = 'N',           -- char(1)
														   @pNonceToken = '',            -- varchar(64)
														   @pErrCode = @pErrCode OUTPUT, -- int
														   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							IF @pErrCode <> 0
							BEGIN
								RAISERROR(@pErrMsg, 16, 1);	
							END	
						END
						*/
						--2019-10-15 R#63634,OP#34381 會籍部需要發送SMS, SUNERP會籍已升級
						/*
						IF (
								(LEFT(@sAccountTypeFm,1) = LEFT(@sAccountTypeTo,1) AND @sAccountTypeFm < @sAccountTypeTo) OR --同卡升級別
								(@sAccountTypeFm = 'N01' AND @sAccountTypeTo <> 'N01') OR 
								(LEFT(@sAccountTypeFm,1) IN ('G','A') AND LEFT(@sAccountTypeTo,1) = 'S') --跳卡暫定尊悅-->尊皇，尊盈-->尊皇 為升級
								AND NOT EXISTS(SELECT 1 FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn AND (PATINDEX('%[^ A-z]%',wAgentCode) = 0 OR wAgentCode LIKE N'%組')) --2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送
							)
						BEGIN
							SET @sJsonSMSQueRequest = (
								SELECT 'ACCOUNTTYPE_UP' AS pSMSType,
									   @sRowID AS pRowID,
									   @sAgentCodeIn AS pAgentCodeIn
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
							)


							SET @sXMLSMSQueProcs = (
								SELECT			0					 AS RowID,
												@pMainCompNo         AS CompNo,
												'ACCOUNTTYPE_UP'	 AS SMSType,
												@sRowID              AS ReferRID,
												''					 AS UUID,
												@sJsonSMSQueRequest  AS JsonRequest,
												''                   AS JsonContent,
												'O'                  AS RecStatus,
												@sCurrDateTime		 AS CrtDT,
												1000000000			 AS CrtBy,
												@sCurrDateTime		 AS UpdDT,
												1000000000			 AS UpdBy,
												''                   AS Response,
												5                    AS Priority,
												@sCurrDateTime		 AS ActionDT
								FOR XML RAW('Record'), ROOT('DataSet')
							)

							EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXMLSMSQueProcs,                 -- xml
														   @pActionType = 'I',            -- char(1)
														   @pMainCompNo = @pMainCompNo,             -- int
														   @pTestMode = 0,               -- int
														   @pIsReturnRID = 'N',           -- char(1)
														   @pNonceToken = '',            -- varchar(64)
														   @pErrCode = @pErrCode OUTPUT, -- int
														   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							IF @pErrCode <> 0
							BEGIN
								RAISERROR(@pErrMsg, 16, 1);	
							END	
						END
						*/
					END
					
					-- Gift Trigger 
					DECLARE @sJson NVARCHAR(max)
					SET @sJson = (
									SELECT 
										ds.RowID, 
										ds.wDate, 
										ds.wAgentCodeIn, 
										ds.wAccountTypeFm, 
										ds.wAccountTypeTo, 
										CASE WHEN LEFT(ds.wAccountTypeFm, 1) <> LEFT(ds.wAccountTypeTo, 1) THEN
											'-'
										ELSE
											CASE WHEN RIGHT(ds.wAccountTypeFm, 2) > RIGHT(ds.wAccountTypeTo, 2) THEN
												'D'
											ELSE 
												CASE WHEN RIGHT(ds.wAccountTypeFm, 2) < RIGHT(ds.wAccountTypeTo, 2) THEN
													'U'
												ELSE
													'E'
												END
											END
										END AS wStatus, 
										ds.wUpdBy, 
										@sTranV2UpdDt AS wUpdDt
									FROM #sDataSet_SetAgentAccountTypeTranV4 ds
									WHERE wRowNum = @sRuningIndex
									FOR JSON PATH, WITHOUT_ARRAY_WRAPPER 
								  )

					EXEC [SUNERP].[spa].[Action_GiftAccountTypeUpgradeIssuance] @pBaseJson = NULL,                 -- nvarchar(max)
													   @pAgentAccountTypeTranJson = @sJson, -- nvarchar(max)
													   @pReturnResultSet = 'N',           -- char(1)
													   @pErrCode = @pErrCode OUTPUT,     -- int
													   @pErrMsg = @pErrMsg OUTPUT        -- nvarchar(200)
							
					IF @pErrCode <> 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);	
					END	

					SET @sRuningIndex = @sRuningIndex + 1;
				END

				INSERT INTO 
					[dbo].[eAgentAccountTypeTranV2]
					(
					    [RowID],
					    [wBatchNo],
					    [wDate],
					    [wAgentCodeIn],
					    [wAccountTypeFm],
					    [wAccountTypeTo],
					    [wStatus],
					    [wUpdBy],
					    [wUpdDt],
					    [wValidDate],
					    [wNewStarCount],
						[wPrePopStarCount],
                        [wPopStarCount],
						[wPreStarCount],
					    [wStarCount],
					    [wKingCount],
					    [wRollingAmt],
					    [wIsManual],
						[wRemark] ,   --OP#28928,2019-05-15 (新會籍)手動編輯會籍,增加wRemark,wMemberDate,wLevelDate字段 
						[wMemberDate],
						[wLevelDate],
						[wAgentLabelElite],
						wRecStatus, wLastTranV2Rid, wRollingMaxDate, wUsedRollingStartDt, wUsedRollingEndDt, 
						wIsFmManualChangeAcctType, wIsFmManualChangeData,
						wIsFmManualRecal, wIsFmChangeRuleGroup, wIsFmFirstCal, wIsFmExpired, 
						wRsIsUp, wRsIsDown, wRsIsUpdAccTypeLevel, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, 
						wRuleGroupFm, wRuleGroupTo, wSnapshotAccountTypeFm, wSnapshotAccountTypeTo, wRuleCheckType, wRuleYearMth, wRollingAmtHKD_Month, wRollingAmtHKD_Month_ExcludeUsed, wRollingAmtHKD_OneGame, wOneGameRolling_RollTranNo, 
						wLevelUsedLastRollTranNo, wRollingDay, wIOUOverDay, wSysRemark, wRecKey,wMemberDateOrg, wLevelDateOrg, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid,
						wUpdCompNo,--OP#35598.P1 升級時記錄計算用到最新的場館
						wUpdCageCodeIn,
						wSpecApprovalType
					)					
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eAgentAccountTypeTranV2','','N','N','N','') to get below string
					RowID, @sBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo, 
					CASE WHEN LEFT(wAccountTypeFm, 1) <> LEFT(wAccountTypeTo, 1) THEN
						'-'
					ELSE
						CASE WHEN RIGHT(wAccountTypeFm, 2) > RIGHT(wAccountTypeTo, 2) THEN
							'D'
						ELSE 
							CASE WHEN RIGHT(wAccountTypeFm, 2) < RIGHT(wAccountTypeTo, 2) THEN
								'U'
							ELSE
								'E'
							END
						END
					END AS wStatus, 
					wUpdBy, wUpdDt = @sTranV2UpdDt, 
					CASE WHEN ds.wAccountTypeTo in ('G01','G02') THEN 
						DATEADD(DAY,90,@sVaildDate) 
					ELSE
						CASE WHEN ds.wAccountTypeTo in ('N01','G03') THEN 
							cast('12/31/9999' as date)
						ELSE
							EOMONTH(DATEADD(MONTH, 1, @sVaildDate)) 
						END
					END AS wValidDate,  --2019-10-21,OP#32175,舊過期字段已經不用，用wMemberDate & wLevelDate 判斷過期
					wNewStarCount,
					wPrePopStarCount,
                    wPopStarCount,
				    wPreStarCount, 
					wStarCount,
					wKingCount,
					wRollingAmt, 
					wIsManual,
					wRemark,
					wMemberDate = CASE WHEN ds.wMemberDate IS NOT NULL THEN ds.wMemberDate
					                  WHEN ds.wAccountTypeTo IN ('N01','S01') THEN '2099-12-31 23:59:59' 
			                          ELSE DATEADD(DAY,-1,DATEADD(MONTH,6,@sMothEndDateTime)) END,  --會籍時間：本月+6個月
                    wLevelDate  = CASE  WHEN ds.wLevelDate IS NOT NULL THEN ds.wLevelDate
					                    WHEN ds.wAccountTypeTo IN ('N01','A01','G01','S01') THEN '2099-12-31 23:59:59' 
				                        WHEN ds.wAccountTypeTo IN ('G02','G03','G04','G05','G06') THEN DATEADD(DAY,-1,DATEADD(MONTH,2,@sMothEndDateTime))  --級別時間（尊悅）:當月+2個月
										  ELSE DATEADD(DAY,-1,DATEADD(MONTH,1,@sMothEndDateTime)) END,  --級別時間（尊盈，尊皇）:當月+1個月
				    wAgentLabelElite,  --2019-08-19 增加字段wAgentLabelElite
					wRecStatus, wLastTranV2Rid, wRollingMaxDate, wUsedRollingStartDt, wUsedRollingEndDt, 
					wIsFmManualChangeAcctType, wIsFmManualChangeData,
					wIsFmManualRecal, wIsFmChangeRuleGroup, wIsFmFirstCal, wIsFmExpired, 
					wRsIsUp, wRsIsDown, wRsIsUpdAccTypeLevel, wRsIsExtendMemberDt, wRsIsExtendLevelDt, wRsIsUpdUsedRollingDt, wRsIsThisMonthNearlyDown, 
					wRuleGroupFm, wRuleGroupTo, wSnapshotAccountTypeFm, wSnapshotAccountTypeTo, wRuleCheckType, wRuleYearMth, wRollingAmtHKD_Month, wRollingAmtHKD_Month_ExcludeUsed, wRollingAmtHKD_OneGame, wOneGameRolling_RollTranNo, 
					wLevelUsedLastRollTranNo, wRollingDay, wIOUOverDay, wSysRemark, wRecKey, wMemberDateOrg, wLevelDateOrg, wUpdDataSource, wUpdDataAction, wUpdDataTableName, wUpdDataTableRid,
					wUpdCompNo,
					wUpdCageCodeIn,
					ds.wSpecApprovalType
				FROM #sDataSet_SetAgentAccountTypeTranV4 ds


			END
			ELSE IF @pActionType = 'U' BEGIN
				-- Update is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR ('Update operation is not allowed', 16, 1);
			END
			ELSE IF @pActionType = 'D' BEGIN
				-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
				SET @pErrCode = 1;
				RAISERROR ('Delete operation is not allowed', 16, 1);
			END

			IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT RowID FROM #sDataSet_SetAgentAccountTypeTranV4;
			END;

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
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH

		IF OBJECT_ID('tempdb..#sBaseDataSet_SetAgentAccountTypeTranV4') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetAgentAccountTypeTranV4;
		IF OBJECT_ID('tempdb..#sDataSet_SetAgentAccountTypeTranV4') IS NOT NULL
			DROP TABLE  #sDataSet_SetAgentAccountTypeTranV4;
	END





GO
