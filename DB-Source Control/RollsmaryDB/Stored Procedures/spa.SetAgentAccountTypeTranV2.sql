SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentAccountTypeTranV2]
(
	/*
		----------------------------------------------------------
		-- RollsMary 代理, 玩家及股東級別
			
		級別升降記錄
		--------------------------------------------------------
		Sample:
		DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
		SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wDate="2018-01-16" wAgentCodeIn="1000010180" wAccountTypeFm="G04" wAccountTypeTo="G03" 
		wStatus="O" wUpdBy="1000000000" wUpdDt="2018-01-16 09:54:59.453" wKeyAmt="100000.11" wCapitalAmt="10000000000.12" wCheckInCount="13" wRollingAmt="10000000000.13" 
		wIsManual="Y" /></DataSet>')
		EXEC [spa].[SetAgentAccountTypeTranV2] @xml,'I',10,'',@pErrCode output,@pErrMsg output

		SELECT @pErrCode, @pErrMsg

		OP#28928,2019-05-15 (新會籍)手動編輯會籍,增加wRemark,wMemberDate,wLevelDate字段 
		OP#28928,2019-05-30 ,會籍日期計算,尊悅星級:本月+90天+6個月,其他:本月+6個月 , VaildDate還原
		OP#25379,2019-08-20,增加wAgentLabelElite字段，保存尊華會類別標籤
		2019-09-10 11:15, 升級到尊悅王者會籍時間級別時間應該要永久的,尊華也是永久
		2019-09-27,OP#32175,新增字段wNewStarCount，wPopStarCount，刪除字段wNormalCount
		2019-09-29,OP#32175,更新wMemberDate,wLevelDate計算規則 
		2019-10-11,OP#32175,更新wMemberDate,wLevelDate計算規則, 新增字段wPrePopStarCount, wPreStarCount
		2019-10-11,R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS
		2019-10-15 R#63634,OP#34381 會籍部需要發送SMS, SUNERP會籍已升級
	*/
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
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
			@sCurrDateTime			DATETIME2(7) = dbo.fnUTC8Now();

        SET @sMothEndDateTime = DATEADD(DAY,-DAY(DATEADD(MONTH,1,@sNowEndDateTime)) + 1,DATEADD(MONTH,1,@sNowEndDateTime));
        	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID
		--RETURN;

		DECLARE @sAgentLabel_ResultData TABLE
		(
			wAgentCodeIn VARCHAR(14)
			,wLabel VARCHAR(30)
			,wSeq INT
			,wColorA VARCHAR(20)
			,wColorB VARCHAR(20)
			,wTitle NVARCHAR(100)
			,wTextColor VARCHAR(20)
		)
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
		EXEC dbo.spaNextSeq @pCompNo = @pMainCompNo, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	        wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSetLst
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wDate DATE, wAgentCodeIn VARCHAR(14), wAccountTypeFm VARCHAR(10), wAccountTypeTo VARCHAR(10), wStatus CHAR(1), 
			wUpdBy BIGINT, wUpdDt DATETIME2, wNewStarCount INT, wPrePopStarCount INT,wPopStarCount INT, wPreStarCount INT, wStarCount INT, wKingCount INT, wRollingAmt NUMERIC(22, 4), wIsManual CHAR(1),
			wRemark NVARCHAR(500),wAgentLabelElite NVARCHAR(200)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
	        
			IF @pActionType = 'I' BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSetLst
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSetLst SET RowID = @sRowID WHERE wRowNum = @sRuningIndex

					SELECT @sAgentCodeIn = wAgentCodeIn, 
					       @sAccountTypeFm = wAccountTypeFm,
						   @sAccountTypeTo = wAccountTypeTo,
						   @sIsManual = wIsManual
					FROM #sDataSetLst 
					WHERE wRowNum = @sRuningIndex

					INSERT INTO @sAgentLabel_ResultData
					EXEC [spq].[GetAgentTypeLabelElite] @sAgentCodeIn

					SET @sAgentLabel = CONVERT(NVARCHAR(200),(SELECT CONVERT(VARCHAR, wSeq) + '.' + wTitle + ' ' FROM @sAgentLabel_ResultData FOR XML PATH('')));
					UPDATE #sDataSetLst SET wAgentLabelElite = RTRIM(@sAgentLabel) WHERE wRowNum = @sRuningIndex
					DELETE FROM @sAgentLabel_ResultData;
	                

					--2019-10-11 R#63450,OP#31167,[新會籍] 尊悅客戶升級/降級時需發SMS, 注意：手動改變層級是不需要發的
					IF LEFT(@sAccountTypeFm,1) = 'G' AND LEFT(@sAccountTypeTo,1) = 'G' AND @sAccountTypeFm <> @sAccountTypeTo AND ISNULL(@sIsManual,'N') <> 'Y' 
					BEGIN
						SET @sSpParam ='@pRowID=''' + CONVERT(VARCHAR(20),@sRowID) + ''''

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

					--2019-10-15 R#63634,OP#34381 會籍部需要發送SMS, SUNERP會籍已升級
					IF (
							(LEFT(@sAccountTypeFm,1) = LEFT(@sAccountTypeTo,1) AND @sAccountTypeFm < @sAccountTypeTo) OR --同卡升級別
							(@sAccountTypeFm = 'N01' AND @sAccountTypeTo <> 'N01') OR 
							(LEFT(@sAccountTypeFm,1) IN ('G','A') AND LEFT(@sAccountTypeTo,1) = 'S') --跳卡暫定尊悅-->尊皇，尊盈-->尊皇 為升級
						) AND
					   ISNULL(@sIsManual,'N') <> 'Y'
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
											@sCurrDateTime				 AS ActionDT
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
						[wAgentLabelElite]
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
					wUpdBy, wUpdDt, 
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
					--CASE WHEN ds.wAccountTypeTo IN ('N01','G03','S01','S02') THEN CAST('2099-12-31 23:59:59' AS DATETIME2) 
					--     WHEN ds.wAccountTypeTo = 'G02' THEN  DATEADD(MONTH,6,DATEADD(DAY,90,DATEADD(DAY,-1,@sMothEndDateTime)))  
					--	 ELSE DATEADD(DAY,-1,DATEADD(MONTH,6,@sMothEndDateTime)) END AS wMemberDate,     --會籍時間：尊悅星級:本月+90天+6個月,其他:本月+6個月
					--CASE WHEN ds.wAccountTypeTo IN ('N01','G01','G03','S01','S02') THEN CAST('2099-12-31 23:59:59' AS DATETIME2) ELSE DATEADD(DAY,90,@sNowEndDateTime) END AS wLevelDate, --級別時間:當天+90天, 2019-09-10 11:15, 升級到尊悅王者級別時間應該要永久的,尊華也是永久
					wMemberDate = CASE WHEN ds.wAccountTypeTo IN ('N01','S01') THEN '2099-12-31 23:59:59' 
			                          ELSE DATEADD(DAY,-1,DATEADD(MONTH,6,@sMothEndDateTime)) END,  --會籍時間：本月+6個月
                    wLevelDate  = CASE WHEN ds.wAccountTypeTo IN ('N01','A01','G01','S01') THEN '2099-12-31 23:59:59' 
				                          WHEN ds.wAccountTypeTo IN ('G02','G03','G04','G05','G06') THEN DATEADD(DAY,-1,DATEADD(MONTH,2,@sMothEndDateTime))  --級別時間（尊悅）:當月+2個月
										  ELSE DATEADD(DAY,-1,DATEADD(MONTH,1,@sMothEndDateTime)) END,  --級別時間（尊盈，尊皇）:當月+1個月
				    wAgentLabelElite  --2019-08-19 增加字段wAgentLabelElite
				FROM
					#sDataSetLst ds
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

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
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
	
	    EXEC sp_xml_removedocument @sDocHandle

		IF OBJECT_ID('tempdb..#sDataSetLst') IS NOT NULL
			DROP TABLE #sDataSetLst
	END



GO
