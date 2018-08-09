SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****82- mAgentCard ****/
	CREATE PROCEDURE [spa].[SetAgentCardApplication]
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
	        @sThisTableName			VARCHAR(50) = 'eAgentCardApplication', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sNow					datetime2(7)
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID return
	        
	    SET @sBeginTranCount = @@trancount;
		SET @sNow = dbo.fnUTC8Now()
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eAgentCardApplication
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int, wFormNo varchar(14), wAgentCodeIn varchar(14), wAgentCode nvarchar(20), wAgentCode_Old nvarchar(20),
			wMainCardCodeIn varchar(14),wCardCodeIn varchar(14), wCardNo varchar(50),wCName_First nvarchar(20),wCName_Last nvarchar(20),
			wEName_First nvarchar(20),wEName_Last nvarchar(20), wNameOnCard varchar(30), wGender char(1), wBirthDay date,
			wTelCountryCode varchar(10),wTelNo varchar(20),wCreditAmt numeric(18, 4),wCardCollection int, wIdNo varchar(20),
			wRemark nvarchar(100),wStatus char(1),wApplicationType char(1), wCurDateTime datetime2(7),wUpdBy bigint,wUpdDt datetime2(7)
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
				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mAgentCard
				INSERT INTO 
					[dbo].[eAgentCardApplication](RowID, wCompNo, wFormNo, wAgentCodeIn, wAgentCode, wAgentCode_Old,
									wMainCardCodeIn,wCardCodeIn, wCardNo,wCName_First,wCName_Last,
									wEName_First,wEName_Last, wNameOnCard, wGender, wBirthDay,
									wTelCountryCode,wTelNo,wCreditAmt,wCardCollection, wIdNo,
									wRemark,wStatus,wApplicationType, wCurDateTime,wUpdBy,wUpdDt)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentCard','','N','N','N','') to get below string
					RowID, wCompNo, wFormNo = CAST(RowID AS VARCHAR), wAgentCodeIn, wAgentCode, wAgentCode_Old,
									ISNULL(wMainCardCodeIn,''), ISNULL(wCardCodeIn,''), ISNULL(wCardNo,''),wCName_First,wCName_Last,
									wEName_First,wEName_Last, ISNULL(wNameOnCard,''), wGender, wBirthDay,
									wTelCountryCode,wTelNo,wCreditAmt,wCardCollection, wIdNo,
									ISNULL(wRemark,''),wStatus,wApplicationType, @sNow,wUpdBy,wUpdDt
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					aca
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentCard','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo, wFormNo = tmp.wFormNo, wAgentCodeIn = tmp.wAgentCodeIn, wAgentCode = tmp.wAgentCode, 
					wAgentCode_Old = tmp.wAgentCode_Old, wMainCardCodeIn = tmp.wMainCardCodeIn, wCardCodeIn =tmp.wCardCodeIn, wCardNo = tmp.wCardNo,
					wCName_First = tmp.wCName_First, wCName_Last = tmp.wCName_Last, wEName_First = tmp.wEName_First, wEName_Last = tmp.wEName_Last, 
					wNameOnCard = tmp.wNameOnCard, wGender = tmp.wGender, wBirthDay = tmp.wBirthDay, wTelCountryCode = tmp.wTelCountryCode,
					wTelNo = tmp.wTelNo, wCreditAmt = tmp.wCreditAmt, wCardCollection = tmp.wCardCollection, wIdNo = tmp.wIdNo,
					wRemark = tmp.wRemark,wStatus = tmp.wStatus, wApplicationType = tmp.wApplicationType, wCurDateTime = tmp.wCurDateTime, 
					wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt
	            FROM
	            	[dbo].[eAgentCardApplication] aca 
	            INNER JOIN
	            	#sDataSet tmp ON aca.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgentCard] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID    --= RowID
	        FROM
	        	#sDataSet
	
	
			/*************************************************/
			/******* Sync to CRM API                         */
			/************************************************/
			-------------------------------------------------------------------------------------------------------------------------------------
			
			declare @dSyncBNUToken nvarchar(100)
			declare @dSyncUrl nvarchar(3000)		
			declare @dXmlRowId bigint
			declare @dErrCode int
			declare @dErrMsg  nvarchar(200)						
			declare @dApiName				AS varchar(50) = 'BNU_API_VISA',
					@dDataXml				AS xml,								
					@dDataStr				AS nvarchar(max) = N''
					
			set @dXmlRowId=null
			set @dErrCode =0
			set @dErrMsg =''			
			SET @dSyncBNUToken = null

			SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_BNU_URL';
			SELECT TOP 1 @dSyncBNUToken = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_BNU_TOKEN';
			--SET @dApiName = @dApiName + 'Agent'

			DECLARE @dform_id bigint,
					@dform_no varchar(14), 
					@dAgentCodeIn varchar(14), 
					@dAgentCode nvarchar(20), 
					@dAgentCode_Old nvarchar(20),
					@dEName_First nvarchar(20),
					@dEName_Last nvarchar(20), 
					@dNameOnCard varchar(30), 
					@dGender char(1), 
					@dBirthDay date,
					@dTelCountryCode varchar(10),
					@dTelNo varchar(20),
					@dCreditAmt numeric(18, 4),
					@dCardCollection int, 
					@dIdNo varchar(20),
					@dApplictionType char(1),
					@dCardCodeIn varchar(14)

			IF @dSyncUrl IS NOT NULL
			BEGIN					
				Select Top 1 
					@dform_id = ISNULL(c.RowID,0),
					@dform_no = ISNULL(CAST(RowID AS VARCHAR),''), 
					@dAgentCodeIn = ISNULL(c.wAgentCodeIn,''), 
					@dAgentCode = ISNULL(c.wAgentCode,''), 
					@dAgentCode_Old = ISNULL(c.wAgentCode_Old,''),
					@dEName_First = ISNULL(c.wEName_First,''),
					@dEName_Last = ISNULL(c.wEName_Last,''), 
					@dNameOnCard = ISNULL(c.wNameOnCard,''), 
					@dGender = ISNULL(c.wGender,''), 
					@dBirthDay = ISNULL(c.wBirthDay,''),
					@dTelCountryCode = ISNULL(c.wTelCountryCode,''),
					@dTelNo = ISNULL(c.wTelNo,''),
					@dCreditAmt = ISNULL(c.wCreditAmt,0),
					@dCardCollection = ISNULL(c.wCardCollection,0), 
					@dIdNo = ISNULL(c.wIdNo,''),
					@dApplictionType = ISNULL(c.wApplicationType,''),
					@dCardCodeIn = ISNULL(c.wCardCodeIn,'')
					FROM
					#sDataSet c
			 	
				--SET @dDataStr = 'AgentId='+@dAgentCodeIn
				IF @dApplictionType = 'A' BEGIN
					--SET @dSyncUrl = @dSyncCRMUrl + '/api/request_new_application'
					SET @dDataStr = 'bundle=visa_management_system&api=request_new_application'
					SET @dDataStr = @dDataStr + N'&form_id='+ CAST(@dform_id AS VARCHAR(14)) +'&form_no='+ @dform_no +'&agent_code_in=' +@dAgentCodeIn+'&agent_code=' + @dAgentCode
						+'&old_agent_code='+@dAgentCode_Old+'&last_name='+@dEName_Last+'&first_name='+@dEName_First +'&name_on_card=' + @dNameOnCard
						+'&gender='+@dGender+'&birthday='+CAST(@dBirthDay AS VARCHAR(20)) +'&tel_country_code='+@dTelCountryCode+'&tel_num='+@dTelNo+'&credit='+CAST(@dCreditAmt AS VARCHAR(30))
						+'&card_collection='+CAST(@dCardCollection AS VARCHAR(10))+'&id_no='+@dIdNo +'&system_id=suncity_it&license_key='+@dSyncBNUToken;
				END
				ELSE IF @dApplictionType = 'C' BEGIN
					--SET @dSyncUrl = @dSyncCRMUrl + '/api/request_credit_limit_adjustment'
					SET @dDataStr = 'bundle=visa_management_system&api=request_credit_limit_adjustment'
					SET @dDataStr = @dDataStr + N'&form_id='+ CAST(@dform_id AS VARCHAR(14)) +'&form_no='+ @dform_no +'&member_code=' +@dCardCodeIn+'&credit='+CAST(@dCreditAmt AS VARCHAR(30))
					+'&system_id=suncity_it&license_key='+@dSyncBNUToken;
				END

				EXEC [spa].[WriteApiLog] 
					@pCompNo = @pMainCompNo,
					@pApiName = @dApiName,
					@pQueryStr = @dSyncUrl,
					@pPostData = @dDataStr,
					@pTranType = 'O',
					@pSrc = 'BNU_VISA',
					@pResponse = '',
					@pFailCnt = 0,
					@pReferRID = @dXmlRowId,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = 'SYNC',
					@pRtnCode = @dErrCode OUTPUT,
					@pErrMsg = @dErrMsg OUTPUT
			END
			
			--------------------------------------------------------------------------------------------------------------
			
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
						---------------------------------------------------------------------------------------------------------------------
		
			-- Trace Log
			DECLARE 	        		        	            
	            @sSPName VARCHAR(100),
	            @sRtnCode INT,
	            @sLogData NVARCHAR(4000),
				@sErrMsgLog NVARCHAR(4000)
	        
			SELECT 
	        	@sSPName = OBJECT_NAME(@@PROCID)
			
	        --IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        --	SET @pErrCode = 999;
				
	        --END
	        SET @sLogData = convert(nvarchar(max), @pXML)  
							+',pActionType='+ cast(@pActionType as varchar)
							+',pMainCompNo='+ cast(@pMainCompNo as varchar)
							+',pNonceToken='+cast(@pNonceToken as varchar)
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sSPName, @sLogData, @sRtnCode OUTPUT, @sErrMsgLog OUTPUT
			-------------------------------------------------------------------------------------------------------------------------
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
