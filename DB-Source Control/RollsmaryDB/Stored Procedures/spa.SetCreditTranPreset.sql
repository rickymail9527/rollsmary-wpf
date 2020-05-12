SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetCreditTranPreset]
	(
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
		DECLARE
	        @sThisTableName				VARCHAR(50) = 'eCreditTranPreset', -- For RowID
	    	@sBeginTranCount			INT = 0,
	        @sRecCount					INT = 0,
	        @sRuningIndex				INT = 1,
	        @sRowID						BIGINT = 0,
			@sCompNo					BIGINT,
			@sCreditAppRid				BIGINT,
			@sUpdBy						BIGINT,
	        @sDocHandle					INT,
			@sCreditTranPresetXMLNew    XML,  --TranLog
			@sCreditTranPresetXMLOrg    XML,  --TranLog
			@sNow						DATE,
			@sLoopStart					INT,
			@sTotalCAUpdatedRecords		INT
			
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID	BIGINT
	    )
	        
		--For VS DBML/EDMX
		--SELECT * FROM @sReturnRowID; RETURN;

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
		SET @sNow = dbo.fnUTC8Now();
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eCreditTranPreset
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	        *
	    INTO
	    	#sDataSet_SetCreditTranPreset
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wAgentCodeIn VARCHAR(14), wCurrCode VARCHAR(3), wStatus CHAR(1), wCreditStartDate DATE, wCreditEndDate DATE, 
			wCreditCapitalAmt NUMERIC(18,4), wURemark VARCHAR(20), wCreditCapitalAmt_Org NUMERIC(18,4), wURemark_Org VARCHAR(20), wRemark NVARCHAR(1000), wUpdBy BIGINT, wUpdDt DATETIME2,
			wAuthBy BIGINT,
			wCreditAppRid BIGINT -- For update CreditApplication
	    )
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			-- Check Start Date & End Date 重覆
			IF (SELECT COUNT(1) FROM dbo.eCreditTranPreset ectt
				INNER JOIN #sDataSet_SetCreditTranPreset sdssctt
					ON sdssctt.wAgentCodeIn = ectt.wAgentCodeIn
					AND sdssctt.wCurrCode = ectt.wCurrCode
					AND ectt.RowID <> sdssctt.RowID
				WHERE 			
					(sdssctt.wCreditStartDate BETWEEN ectt.wCreditStartDate AND ectt.wCreditEndDate
					or (sdssctt.wCreditEndDate >= ectt.wCreditStartDate AND ectt.wCreditStartDate > sdssctt.wCreditStartDate))
					AND ectt.wStatus NOT IN ('C', 'D')) > 0
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'實行時間重覆, 請重新選擇'
				RAISERROR (@pErrMsg, 11, 1)
			END
	        
	        IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetCreditTranPreset SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCreditTranPreset
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetCreditTranPreset SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END 

				-- MAIN Logic here, example here is inserting dataset to eCreditTranPreset
				INSERT INTO 
					[dbo].[eCreditTranPreset](RowID, wCompNo, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark, wCreditCapitalAmt_Org, wURemark_Org, wRemark, wUpdBy, wUpdDt,wAuthBy)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTranPreset','','N','N','N','') to get below string
					RowID, wCompNo, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark, ISNULL(wCreditCapitalAmt_Org, 0), ISNULL(wURemark_Org, ''), ISNULL(wRemark, ''), wUpdBy, wUpdDt, wAuthBy
				FROM
					#sDataSet_SetCreditTranPreset
	        END
	        ELSE IF @pActionType = 'U' BEGIN
			    --Get Orig Data for TranLog
				SELECT @sCreditTranPresetXMLOrg = 
				(SELECT c.RowID, c.wCompNo, c.wAgentCodeIn, c.wCurrCode, c.wStatus, c.wCreditStartDate,
                        c.wCreditEndDate, c.wCreditCapitalAmt, c.wURemark, c.wCreditCapitalAmt_Org, c.wURemark_Org, c.wRemark, c.wUpdBy, c.wUpdDt 
				FROM [dbo].[eCreditTranPreset] c
				INNER JOIN #sDataSet_SetCreditTranPreset tmp ON c.RowID = tmp.RowID
				FOR XML RAW('Record'), ROOT('DataSet'));
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					t
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTranPreset','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo, 
					wAgentCodeIn = tmp.wAgentCodeIn, 
					wCurrCode = tmp.wCurrCode, 
					wStatus = tmp.wStatus, 
					wCreditStartDate = tmp.wCreditStartDate, 
					wCreditEndDate = tmp.wCreditEndDate, 
					wCreditCapitalAmt = tmp.wCreditCapitalAmt, 
					wURemark = tmp.wURemark, 
					wCreditCapitalAmt_Org = t.wCreditCapitalAmt_Org, 
					wURemark_Org = t.wURemark_Org,
					wRemark = tmp.wRemark, 
					wUpdBy = tmp.wUpdBy, 
					wUpdDt = tmp.wUpdDt,
					wAuthBy = tmp.wAuthBy
	            FROM
	            	[dbo].[eCreditTranPreset] t 
	            INNER JOIN
	            	#sDataSet_SetCreditTranPreset tmp ON t.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
				DECLARE @sDelXml XML, @pRtnRowID BIGINT = 0;
				-- Credit Preset End
				SET @sDelXml = (
				SELECT ect.RowID ,
					   ect.wCompNo ,
					   ect.wCageCodeIn ,
					   GETDATE() AS wCurDateTime ,
					   ect.wAgentCodeIn ,
					   ect.wType ,
					   ect.wCreditDay ,
					   ect.wCreditAmt ,
					   ect.wCapitalAmt ,
					   ect.wMthInterestAmt ,
					   ect.wPercent ,
					   ect.wGuarantorCodeIn ,
					   ect.wCreateDate ,
					   ect.wRemark,
					   1000000000 AS wUpdBy,
					   GETDATE() AS wUpdDt,
					   (ect.wCreditCapitalAmt - sctul.wCreditCapitalAmt) AS wCreditCapitalAmt,
					   ect.wStatus ,
					   sctul.wURemark_Org AS wURemark,
					   ect.wMasterCasinoCreditAmt ,
					   ect.wCashLoanAmt ,
					   ect.wCreditAmtYellow ,
					   ect.wCreditAmtForeign ,
					   ect.wCreditYellow_Type ,
					   ect.wCreditForeign_Type ,
					   0 AS wCreditAmtDiff ,
					   0 AS wCapitalAmtDiff ,
					   0 AS wMthInterestAmtDiff ,
					   - sctul.wCreditCapitalAmt AS wCreditCapitalAmtDiff,
					   0 AS wMasterCasinoCreditAmtDiff ,
					   0 AS wCashLoanAmtDiff ,
					   0 AS wCreditAmtYellowDiff ,
					   0 AS wCreditAmtForeignDiff ,
					   NULL AS wURemarkDiff ,
					   0 AS wCreditYellow_TypeDiff ,
					   0 AS wCreditForeign_TypeDiff ,
					   ect.wIOUContractNo ,
					   ect.wAuthBy ,
					   ect.wLocationGrp ,
					   ect.wCurrCode ,
					   ect.wExpiryDateTime ,
					   ect.wForeignCapitalAmt ,
					   ect.wForeignCapitalAmtDiff ,
					   ect.wFxRate ,
					   ect.wShareDate ,
					   ect.wCreditExpiryDate ,

					   NULL AS wPresetRID,
					   sctul.RowID AS wPresetEndRID
				FROM dbo.eCreditTran ect
				INNER JOIN #sDataSet_SetCreditTranPreset sctul
					ON sctul.wAgentCodeIn = ect.wAgentCodeIn
					AND sctul.wCurrCode = ect.wCurrCode
				WHERE 
					ect.wStatus = 'O'
					AND sctul.wStatus = 'A'
				FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC [spa].[SetCreditTran] @sDelXml, 'I', 10, '', 'N', @pRtnRowID, @pErrCode, @pErrMsg
				IF (@pErrCode != 0)
				begin
					RAISERROR (@pErrMsg, 11, 1)
				END

				UPDATE 
					t
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCreditTranPreset','','N','N','Y','tmp') to get below string
					wStatus = 'C',
					wUpdBy = tmp.wUpdBy, 
					wUpdDt = tmp.wUpdDt,
					wAuthBy = tmp.wAuthBy
	            FROM
	            	[dbo].[eCreditTranPreset] t 
	            INNER JOIN
	            	#sDataSet_SetCreditTranPreset tmp ON t.RowID = tmp.RowID
	        END

			IF(@pActionType IN ('I','U'))
			BEGIN
				SELECT 
					ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS RowID,
					wAgentCodeIn,
					wCurrCode
				INTO #updateProcess
				FROM #sDataSet_SetCreditTranPreset sdssctp
				WHERE 
					@sNow BETWEEN sdssctp.wCreditStartDate AND sdssctp.wCreditEndDate
					AND sdssctp.wStatus = 'P'
				GROUP BY wAgentCodeIn, wCurrCode

				DECLARE @sUpdateCount		INT = 0,
						@sUpdateIndex		INT = 1,
						@sAgentCodeIn		VARCHAR(14),
						@sCurrCode			VARCHAR(3);

				SELECT @sUpdateCount = COUNT(*) FROM #updateProcess
				WHILE @sUpdateIndex <= @sUpdateCount BEGIN
					SELECT 
						@sAgentCodeIn = up.wAgentCodeIn, 
						@sCurrCode = up.wCurrCode 
					FROM #updateProcess up WHERE up.RowID = @sUpdateIndex
					
					EXEC [spa].[SetCreditTranPresetProcess] 
						@pDate = null, -- date
					    @pIsUpdate = 'Y', -- char(1)
					    @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
					    @pCurrCode = @sCurrCode, -- varchar(3)
					    @pErrCode = @pErrCode, -- int
					    @pErrMsg = @pErrMsg -- nvarchar(200)					
					
	                SET @sUpdateIndex = @sUpdateIndex + 1;
				END 
			END


			IF(@pActionType IN ('I','U','D'))
			BEGIN
				--TranLog
				SELECT @sCreditTranPresetXMLNew = 
					(SELECT RowID, wCompNo, wAgentCodeIn, wCurrCode, wStatus, wCreditStartDate, wCreditEndDate, wCreditCapitalAmt, wURemark, wCreditCapitalAmt_Org, wURemark_Org, wRemark, wUpdBy, wUpdDt,wAuthBy FROM #sDataSet_SetCreditTranPreset
						FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[ProcessTranLog] 'eCreditTranPreset', NULL, @pActionType, @sCreditTranPresetXMLNew, @sCreditTranPresetXMLOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			END
			SELECT @sTotalCAUpdatedRecords = COUNT(1) FROM #sDataSet_SetCreditTranPreset sdssctp
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= @sTotalCAUpdatedRecords)
			BEGIN
				SELECT
					@sRowID = RowID,
					@sCompNo = wCompNo,
					@sCreditAppRid = wCreditAppRid,
					@sUpdBy = wUpdBy
				FROM
					#sDataSet_SetCreditTranPreset 
				WHERE 
					wCreditAppRid IS NOT NULL
				AND
					wCreditAppRid > 0
				AND 
					wRowNum = @sLoopStart

				IF @sCreditAppRid > 0
				BEGIN
					EXEC [SUNERP].[apiSet].[SUN_SetCreditApplication] @pCARowID = @sCreditAppRid,                       -- bigint
					                                                  @pCAExecutedBy = @sUpdBy,                  -- bigint
					                                                  @pCAAgentCodeIn = NULL,                -- varchar(14)
					                                                  @pCARecStatus = 'M',                  -- char(1)
					                                                  @pCACreditType = NULL,                 -- varchar(10)
					                                                  @pCAEffectiveDate = NULL,    -- date
					                                                  @pCACreditExpiryDate = NULL, -- date
					                                                  @pCAAppliedAmt = NULL,               -- numeric(18, 4)
					                                                  @pCACurrCode = NULL,                   -- varchar(20)
					                                                  @pCAAppliedReason = NULL,             -- nvarchar(max)
					                                                  @pCAExaminedReason = NULL,            -- nvarchar(max)
					                                                  @pActionType = 'U',                   -- char(1)
					                                                  @pIsExamined = 0,                 -- bit
					                                                  @pMainCompNo = @sCompNo,                    -- int
																	  @pCreditTranRID = @sRowID,			-- bigint
					                                                  @pTestMode = 0,                      -- int
					                                                  @pErrCode = @pErrCode OUTPUT,        -- int
					                                                  @pErrMsg = @pErrMsg OUTPUT           -- nvarchar(200)
					
				END
				SET @sCreditAppRid = 0
				SET @sLoopStart = @sLoopStart + 1
			END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetCreditTranPreset
	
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
	END
GO
