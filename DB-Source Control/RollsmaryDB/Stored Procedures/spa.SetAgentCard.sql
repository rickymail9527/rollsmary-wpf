SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****82- mAgentCard ****/
	 CREATE PROCEDURE [spa].[SetAgentCard]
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
	        @sThisTableName			VARCHAR(50) = 'mAgentCard', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--select * from @sReturnRowID return
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mAgentCard
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wAgentCodeIn varchar(14),wMainCardCodeIn varchar(14),wCardCodeIn varchar(14),
	                    wCardNo varchar(50),wCName_First nvarchar(20),wCName_Last nvarchar(20),wEName_First nvarchar(20),wEName_Last nvarchar(20),
	                    wBirthDay date,wIdNo varchar(20),wTelCountryCode varchar(10),wTelNo varchar(20),wShowIOU char(1),
	                    wShowIOU_DnLv char(1),wShowDeposit char(1),wShowDepositCard char(1),wShowRoll char(1),wShowRoll_DnLv char(1),
	                    wShowExp char(1),wShowComm char(1),wShowDrink char(1),wCardPass varchar(30),wCreditType varchar(10),
	                    wCreditAmt numeric(18, 4),wRemark nvarchar(100),wType varchar(5),wStatus char(1),wExpireDate date,
	                    wUpdBy bigint,wUpdDt datetime2(7),wIsReceive char(1), wCardGroup varchar(10), wCardIdentity VARCHAR(20)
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
					
					UPDATE #sDataSet SET 
						RowID = @sRowID, 
						wCardCodeIn=CASE WHEN ISNULL(wCardGroup,'UO') = 'UO' THEN  CAST(@sRowID as varchar) ELSE wCardCodeIn END
					WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mAgentCard
				INSERT INTO 
					[dbo].[mAgentCard](RowID,wCompNo,wAgentCodeIn,wMainCardCodeIn,wCardCodeIn,
	                    wCardNo,wCName_First,wCName_Last,wEName_First,wEName_Last,
	                    wBirthDay,wIdNo,wTelCountryCode,wTelNo,wShowIOU,
	                    wShowIOU_DnLv,wShowDeposit,wShowDepositCard,wShowRoll,wShowRoll_DnLv,
	                    wShowExp,wShowComm,wShowDrink,wCardPass,wCreditType,
	                    wCreditAmt,wRemark,wType,wStatus,wExpireDate,
	                    wUpdBy,wUpdDt,wIsReceive, wCardGroup, wCardIdentity)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentCard','','N','N','N','') to get below string
					RowID,wCompNo,wAgentCodeIn,wMainCardCodeIn,wCardCodeIn,
	                    wCardNo,wCName_First,wCName_Last,wEName_First,wEName_Last,
	                    wBirthDay,wIdNo,wTelCountryCode,wTelNo,wShowIOU,
	                    wShowIOU_DnLv,wShowDeposit,wShowDepositCard,wShowRoll,wShowRoll_DnLv,
	                    wShowExp,wShowComm,wShowDrink,wCardPass,wCreditType,
	                    wCreditAmt,wRemark,wType,wStatus,wExpireDate,
	                    wUpdBy,wUpdDt,wIsReceive,ISNULL(wCardGroup,'UO'), wCardIdentity
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentCard','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,wAgentCodeIn = tmp.wAgentCodeIn,wMainCardCodeIn = tmp.wMainCardCodeIn,wCardCodeIn = tmp.wCardCodeIn,wCardNo = tmp.wCardNo,
	                    wCName_First = tmp.wCName_First,wCName_Last = tmp.wCName_Last,wEName_First = tmp.wEName_First,wEName_Last = tmp.wEName_Last,wBirthDay = tmp.wBirthDay,
	                    wIdNo = tmp.wIdNo,wTelCountryCode = tmp.wTelCountryCode,wTelNo = tmp.wTelNo,wShowIOU = tmp.wShowIOU,wShowIOU_DnLv = tmp.wShowIOU_DnLv,
	                    wShowDeposit = tmp.wShowDeposit,wShowDepositCard = tmp.wShowDepositCard,wShowRoll = tmp.wShowRoll,wShowRoll_DnLv = tmp.wShowRoll_DnLv,wShowExp = tmp.wShowExp,
	                    wShowComm = tmp.wShowComm,wShowDrink = tmp.wShowDrink,wCardPass = tmp.wCardPass,wCreditType = tmp.wCreditType,wCreditAmt = tmp.wCreditAmt,
	                    wRemark = tmp.wRemark,wType = tmp.wType,wStatus = tmp.wStatus,wExpireDate = tmp.wExpireDate,wUpdBy = tmp.wUpdBy,
	                    wUpdDt = tmp.wUpdDt,wIsReceive = tmp.wIsReceive, wCardGroup = ISNULL(tmp.wCardGroup,'UO'), wCardIdentity = tmp.wCardIdentity
	            FROM
	            	[dbo].[mAgentCard] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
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
			--declare @dAgentCodeIn varchar(14), @dCardGroup varchar(10)
			--declare @dSyncCRMUrl nvarchar(3000)
			--declare @dSyncUrl nvarchar(3000)		
			--declare @dXmlRowId bigint
			--declare @dErrCode int
			--declare @dErrMsg  nvarchar(200)						
			--declare @dCRMLicKey				AS varchar(40) = '',
			--		@dApiName				AS varchar(50) = 'CRM_API_',
			--		@dDataXml				AS xml,								
			--		@dDataStr				AS nvarchar(max) = ''
					
			--set @dXmlRowId=null
			--set @dSyncCRMUrl =null
			--set @dErrCode =0
			--set @dErrMsg =''			
			--set @dSyncCRMUrl =null
			--set @dCRMLicKey  =null			

			--SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
			--SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
			--SET @dApiName = @dApiName + 'Agent'

			--IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
			--BEGIN					
			--	-- 要是主卡, 才Sync
			--	Select Top 1 
			--		@dAgentCodeIn=m.wAgentCodeIn, @dXmlRowId=m.RowID ,@dCardGroup= c.wCardGroup
			--	from 
			--		mAgent m with (nolock)
			--	inner join 
			--		#sDataSet c on c.wAgentCodeIn=m.wAgentCodeIn
			--	where 
			--		m.wType='AGENT'
			--		and isnull(c.wMainCardCodeIn,'')=''
			  
			--   if isnull(@dAgentCodeIn,'')<>'' AND ISNULL(@dCardGroup,'UO') = 'UO'
			--   BEGIN
			--		SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
					
			--		--SET @dDataStr = 'AgentId='+@dAgentCodeIn
			--		SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'

			--		EXEC [spa].[WriteApiLog] 
			--			@pCompNo = @pMainCompNo,
			--			@pApiName = @dApiName,
			--			@pQueryStr = @dSyncUrl,
			--			@pPostData = @dDataStr,
			--			@pTranType = 'O',
			--			@pSrc = 'MARY',
			--			@pResponse = '',
			--			@pFailCnt = 0,
			--			@pReferRID = @dXmlRowId,
			--			@pStatus = 'O',
			--			@pActionDt = NULL,
			--			@pType = 'SYNC',
			--			@pRtnCode = @dErrCode OUTPUT,
			--			@pErrMsg = @dErrMsg OUTPUT
			--	end
			--END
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
