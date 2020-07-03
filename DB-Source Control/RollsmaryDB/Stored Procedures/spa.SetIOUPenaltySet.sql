SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****84- eIOUPenaltySet ****/ 
CREATE PROCEDURE [spa].[SetIOUPenaltySet]
	(
	/*
	  版面：MARY - 月結-罰息設定管理-保存
	  2019-08-09 更改時同步回M數期到APPS設定
	  2019-09-30_10:53:57 wStatus='C'時, 更新wUpdDt ***s***

	  DECLARE   @pErrCode INT = 0,@pErrMsg NVARCHAR(200);
	  EXEC [spa].[SetIOUPenaltySet] 
	       N'<DataSet>
				<Record RowID="10000000038090" wCompNo="10" wCageCodeIn="1000000001" wCurDateTime="2019-08-07 16:15:43.002618" wAgentCodeIn_Group="1000010053" wAgentCodeIn_Share="1000049270" wCreditDay_Share="20" wPenaltyRate_Share="1.0000" wAgentCodeIn="" wCreditDay="25" wPenaltyRate="1" wType="D" wStatus="O" wRemark="由股東下線APPS設定" wUpdBy="1000001432" wUpdDt="2019-08-09 12:04:50.885437" wCurrCode="CNY" wRollSource="HOLD_STORE"  />
			</DataSet>','U',10,'',@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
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
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eIOUPenaltySet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow DATETIME2 = dbo.fnUTC8Now();
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eIOUPenaltySet
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetIOUPenaltySet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCurDateTime datetime2(7),wAgentCodeIn_Group varchar(14),
	                    wAgentCodeIn_Share varchar(14),wCreditDay_Share int,wPenaltyRate_Share numeric(18, 4),wAgentCodeIn varchar(14),wCreditDay int,
	                    wPenaltyRate numeric(18, 4),wType char(1),wStatus char(1),wRemark nvarchar(200),wUpdBy bigint,
	                    wUpdDt datetime2(7), wCurrCode varchar(3), wRollSource varchar(15),wUpdateType VARCHAR(10)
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
				-- Update old record status to 'C' when record already exist.
				UPDATE eips
				SET eips.wStatus = 'C',
				    eips.wUpdDt = @sNow  --2019-09-30_10:53:57 wStatus='C'時, 更新wUpdDt ***s***
				--SELECT * 
				FROM dbo.eIOUPenaltySet eips
				INNER JOIN #sDataSet_SetIOUPenaltySet ds
					ON ds.wAgentCodeIn = eips.wAgentCodeIn
						AND ds.wAgentCodeIn_Group = eips.wAgentCodeIn_Group
						AND ds.wAgentCodeIn_Share = eips.wAgentCodeIn_Share
						AND ds.wCompNo = eips.wCompNo
						AND ds.wCurrCode = eips.wCurrCode
						AND ds.wRollSource = eips.wRollSource
				WHERE eips.wStatus = 'O'

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetIOUPenaltySet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetIOUPenaltySet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet_SetIOUPenaltySet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenaltySet
				INSERT INTO [dbo].[eIOUPenaltySet] (
					RowID,
					wCompNo,
					wCageCodeIn,
					wCurDateTime,
					wAgentCodeIn_Group,
					wAgentCodeIn_Share,
					wCreditDay_Share,
					wPenaltyRate_Share,
					wAgentCodeIn,
					wCreditDay,
					wPenaltyRate,
					wType,
					wStatus,
					wRemark,
					wUpdBy,
					wUpdDt,
					wCurrCode,
					wRollSource
					)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySet','','N','N','N','') to get below string
					RowID,
					wCompNo,
					wCageCodeIn,
					wCurDateTime = @sNow, --2019-09-30_10:53:57 更新wUpdDt ***s***
					wAgentCodeIn_Group,
					wAgentCodeIn_Share,
					wCreditDay_Share,
					wPenaltyRate_Share,
					wAgentCodeIn,
					wCreditDay,
					wPenaltyRate,
					wType,
					wStatus,
					wRemark,
					wUpdBy,
					wUpdDt = @sNow, --2019-09-30_10:53:57 更新wUpdDt ***s***
					wCurrCode,
					wRollSource
				FROM #sDataSet_SetIOUPenaltySet

	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE ct
				SET
					-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenaltySet','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,
					wCageCodeIn = tmp.wCageCodeIn,
					wCurDateTime = tmp.wCurDateTime,
					wAgentCodeIn_Group = tmp.wAgentCodeIn_Group,
					wAgentCodeIn_Share = tmp.wAgentCodeIn_Share,
					wCreditDay_Share = tmp.wCreditDay_Share,
					wPenaltyRate_Share = tmp.wPenaltyRate_Share,
					wAgentCodeIn = tmp.wAgentCodeIn,
					wCreditDay = tmp.wCreditDay,
					wPenaltyRate = tmp.wPenaltyRate,
					wType = tmp.wType,
					wStatus = tmp.wStatus,
					wRemark = tmp.wRemark,
					wUpdBy = tmp.wUpdBy,
					wUpdDt = @sNow,--tmp.wUpdDt,  --2019-09-30_10:53:57 更新wUpdDt ***s***
					wCurrCode = tmp.wCurrCode,
					wRollSource = tmp.wRollSource
				FROM [dbo].[eIOUPenaltySet] ct
				INNER JOIN #sDataSet_SetIOUPenaltySet tmp
					ON ct.RowID = tmp.RowID

	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[eIOUPenaltySet] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetIOUPenaltySet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	           -- SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			--2019-08-09 同步回M數期到APPS設定
			;WITH cteAgentMinCreditDay AS (
			  SELECT wAgentCodeIn_Share AS wAgentCodeIn,MIN(wCreditDay) AS wCreditDay ,wType = 'D'
			  FROM [dbo].[eIOUPenaltySet]  WHERE wStatus = 'O' AND wType = 'D'
			  GROUP BY wAgentCodeIn_Share
			  UNION ALL 
			  SELECT wAgentCodeIn,MIN(wCreditDay) AS wCreditDay ,wType = 'I'
			  FROM [dbo].[eIOUPenaltySet]  WHERE wStatus = 'O' AND wType = 'I'
			  GROUP BY wAgentCodeIn
			),cteUpdateAgent AS (
			  SELECT wAgentCodeIn, wType ,MAX(wUpdBy) AS wUpdBy FROM (
				  SELECT  wAgentCodeIn_Share AS wAgentCodeIn, wType ,wUpdBy
				  FROM #sDataSet_SetIOUPenaltySet WHERE wType = 'D' AND ISNULL(wUpdateType,'') <> 'SYNC'
				 UNION ALL 
				  SELECT  wAgentCodeIn, wType ,wUpdBy
				  FROM #sDataSet_SetIOUPenaltySet WHERE wType = 'I' AND ISNULL(wUpdateType,'') <> 'SYNC'
			  ) AS d GROUP BY wAgentCodeIn,wType
			)
			SELECT RowID = ISNULL(ap.RowID,0) ,
			       AgentCodeIn = ds.wAgentCodeIn,
				   ProfileTranType = ds.wType,
				   IsDefaultSetting = 'N',
				   IsBeforeMarkerNotify = ISNULL(ap.IsBeforeMarkerNotify,'N'),
				   IsHoldCredit = ISNULL(ap.IsHoldCredit,'N'),
				   MarkerReturnDay = ISNULL(md.wCreditDay,20),  --取同Agent所有地區最小值      
				   IsMappingAssistantContact = CASE WHEN ds.wType = 'D' THEN ISNULL(ap.IsMappingAssistantContact,'N') ELSE IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'), ISNULL(ap.IsMappingAssistantContact,'N')) END,   --
				   IsChipIOrCashNotify = ISNULL(ap.IsChipIOrCashNotify,'N'),
				   IsReceiveCashCheckInSMS  = CASE WHEN ds.wType = 'D' THEN ISNULL(ap.IsReceiveCashCheckInSMS,'N') ELSE IIF(ISNULL(ap.IsDefaultSetting,'Y')  = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'), ISNULL(ap.IsReceiveCashCheckInSMS,'N')) END,
				   IsReceivePromoSMS  = CASE WHEN ds.wType = 'D' THEN ISNULL(ap.IsReceivePromoSMS,'N') ELSE IIF(ISNULL(ap.IsDefaultSetting,'Y')  = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'), ISNULL(ap.IsReceivePromoSMS,'N')) END,
				   RecStatus = 'A',
				   UpdBy = ds.wUpdBy,
				   RecordState = IIF(ap.RowID IS NULL,'I','U') 
            INTO #sDataSet_ForConditionSet
			FROM cteUpdateAgent ds
			LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ds.wAgentCodeIn
			LEFT JOIN cteAgentMinCreditDay md ON md.wAgentCodeIn = ds.wAgentCodeIn AND ds.wType = md.wType
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap ON ap.AgentCodeIn = ds.wAgentCodeIn AND ap.ProfileTranType = ds.wType AND ap.RecStatus = 'A'
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl ON ap.AgentCodeIn = ma.wUpLvlAgentCodeIn AND ap.ProfileTranType = 'D' AND aplvl.RecStatus = 'A'
			WHERE ISNULL(md.wCreditDay,20)
			     <> (CASE WHEN ds.wType = 'D' THEN ISNULL(ap.MarkerReturnDay,20) ELSE IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,20), ISNULL(ap.MarkerReturnDay,20)) END)
			--SELECT * FROM #sDataSet_ForConditionSet  --test  
			IF EXISTS(SELECT 1 FROM #sDataSet_ForConditionSet) 
			BEGIN
			    DECLARE @sProcessJSON NVARCHAR(MAX) = (SELECT *FROM #sDataSet_ForConditionSet FOR JSON PATH);
				--print  @sProcessJSON
				EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] 
				        @pBaseJson = N'{"TestMode": "0",
										"NonceToken": "",
										"LastUpdDT": "",
										"UpdDataSource":"MARY_SETIOUPENALTYSET"}',
                      @pJson = @sProcessJSON,
						@pMainCompNo = @pMainCompNo,
						@pReturnResultSet = 'N',
						@pErrCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT
               IF @pErrCode > 0 BEGIN
				    RAISERROR(@pErrMsg,16,1);
				 END
			END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetIOUPenaltySet
	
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
		IF OBJECT_ID('tempdb..#sDataSet_SetIOUPenaltySet') IS NOT NULL
            DROP TABLE #sDataSet_SetIOUPenaltySet;
	    IF OBJECT_ID('tempdb..#sDataSet_ForConditionSet') IS NOT NULL
            DROP TABLE #sDataSet_ForConditionSet;
	END
GO
