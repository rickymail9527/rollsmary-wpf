SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[TG_SetExpTransfer] (
	@pLicense_Key VARCHAR(100),
	@pXML XML,
	@pRequestID bigint=0,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetExpTransfer
	*/
	SET NOCOUNT ON;
	----dbml
	/*
	DECLARE @RtnResult TABLE (
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wAmount INT NOT NULL,
		wCurrCode CHAR(3) NOT NULL,
		wCompNo INT NOT NULL,
		wDesc NVARCHAR(200),
		wGUID VARCHAR(30) NOT NULL
		);

	SELECT *
	FROM @RtnResult;
	RETURN;
	*/

	-- Sync back Status to TG API
	DECLARE @dSyncTGUrl nvarchar(3000)
	declare @dSyncUrl nvarchar(3000)		
	declare @dXmlRowId bigint
	declare @dErrCode int
	declare @dErrMsg  nvarchar(200)			
	declare @dTG_Prefix				AS varchar(300) = '',
			@dTG_Token				AS varchar(300) = '',
			@dApiName				AS varchar(50) = 'TG_API_',					
			@dDataStr				AS nvarchar(max) = '',
			@dReferGUID				AS varchar(30),
			@dSignature				AS varchar(128)
	DECLARE @sTranAgentCodeIn		AS VARCHAR(14)
	
	SELECT @sTranAgentCodeIn = wAgentCodeIn FROM dbo.eApiAuthTran eaat WHERE eaat.RowID = @pRequestID

	DECLARE 
		@sMainCompNo INT = 10,
		@sBeginTranCount INT = 0,
		@sDocHandle INT,
		@sXMLStr XML,
		@sUpdBy BIGINT,
		@sAuthBy BIGINT,
		@sTG_AgentCodeIn VARCHAR(14)
	DECLARE
		@sGuid VARCHAR(30) = dbo.fnGetGuid(@sMainCompNo, 'TGT')

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wGUID
			),
		*
	INTO #sDataSet_TG_SetExpTransfer
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			referenceNo VARCHAR(50),
			wAgentCodeIn VARCHAR(14),
			wAmount INT,
			wCurrCode CHAR(3),
			wCompNo INT,			
			wDesc NVARCHAR(200),
			wGUID VARCHAR(30)
			);

	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)

	INSERT INTO #tmpCurrRate        
	SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')
	
	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			--Checking------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SELECT @pLicense_Key
				SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key
				SET @pErrCode = '101';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			IF (SELECT COUNT(*) FROM #sDataSet_TG_SetExpTransfer sdstset) > 1
			BEGIN
				SET @pErrCode = '102';
				SET @pErrMsg = N'記錄不能多於一條';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			
			SET @sXMLStr = (
				SELECT
				RowID = 0,
				wCurDateTime = dbo.fnUTC8Now(), 
				wApiName = 'V1/SetExpTransfer', 
				wCheckKey = ds.wGUID, 
				wGuid = @sGuid
				FROM
				#sDataSet_TG_SetExpTransfer AS ds
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiReceiveTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
			
			------------------------------------------------------------------------------

			IF	(SELECT COUNT(1) FROM #sDataSet_TG_SetExpTransfer ds WHERE ISNULL(ds.referenceNo,'') != '') > 0
			BEGIN

				SET @sXMLStr = ''
				SET @sXMLStr = (
					SELECT
					RowID = 0,
					wCurDateTime = dbo.fnUTC8Now(), 
					wApiName = 'V1/SetExpTransfer', 
					wCheckKey = ds.referenceNo, 
					wGuid = @sGuid
					FROM
					#sDataSet_TG_SetExpTransfer AS ds
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiReceiveTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
			
			END

			SET @sXMLStr = ''

			SELECT @sUpdBy = wValue, @sAuthBy = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SYSTEM_USER_RID'

			--------------------------------------------------------
			--OP#25757
			--入數為消1 卡
			--V線澳門為 V881V86
			--RR線為 RR127
			--F 線為 FF444
			------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			SELECT @sTG_AgentCodeIn = wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'TG_AGENTCODEIN'

			DECLARE @sLineGrp NVARCHAR(20)

			SELECT @sLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @sTranAgentCodeIn

			IF	@sLineGrp = 'R'
			BEGIN
				SELECT @sTG_AgentCodeIn = ag.wAgentCodeIn FROM dbo.mAgent ag WHERE ag.wAgentCode = 'RR127' AND ag.wType = 'AGENT'
			END

			IF	@sLineGrp = 'F'
			BEGIN
				SELECT @sTG_AgentCodeIn = ag.wAgentCodeIn FROM dbo.mAgent ag WHERE ag.wAgentCode = 'FF444' AND ag.wType = 'AGENT'
			END

			--OP#28592 改回消1
			--IF	@sLineGrp = 'V'
			--BEGIN
			--	SELECT @sTG_AgentCodeIn = ag.wAgentCodeIn FROM dbo.mAgent ag WHERE ag.wAgentCode = 'V881V86' AND ag.wType = 'AGENT'
			--END

			------------------------------------------------------------------------------------------------------------------------------------------------------------------------

			SET @sXMLStr = (
			SELECT
				(
				SELECT
				wMainCompNo = @sMainCompNo,
				wMainCageCodeIn =mc.wCageCodeIn,
				wMainCounter ='1',
				ds.wCompNo,
				c.wCageCodeIn,
				wCounter='1',
				wUpdBy = @sUpdBy,
				wAuthBy = @sAuthBy,
				wDepositor = '',
				wCustomerRid = 0,
				wIDNo = '',
				wFuncCd = 'spa.TG_SetExpTransfer',
				wAgentCodeIn = @sTranAgentCodeIn,
				wWithStore = 'Y',
				wSearchOverSea = 'Y'
				FROM
				#sDataSet_TG_SetExpTransfer ds
				left join 
					dbo.mCage c with (nolock) on c.wCompNo =ds.wCompNo and c.wCageCode='001'
				left join 
					dbo.mCage mc with (nolock) on mc.wCompNo =@sMainCompNo and mc.wCageCode='001'
				FOR
				XML RAW('TransferModel'),TYPE),

				(
				SELECT
				RunData = 'Y',
				TranID = 1,
				DtlID = 1,
				wTranSeq = '1',
				RowID = 0,
				wAgentCodeIn = CASE WHEN ds.wAmount > 0 THEN @sTranAgentCodeIn ELSE @sTG_AgentCodeIn END ,
				wTransferTranType = 'FROM',
				wTransferType = 'CHIP',
				wType = 'B',
				wCompNo = 0,
				wCageCodeIn = '',
				wCounter= '',
				wAmount = ABS(ds.wAmount),
				wPenalty = 0,
				wCurrCode = ds.wCurrCode,
				wFxRate = curr.wFxRate,
				wRemark = ds.wDesc,
				wSysRemark = ds.wDesc,
				wRefNo = ''
				FROM
				#sDataSet_TG_SetExpTransfer ds
				INNER JOIN #tmpCurrRate curr
				ON ds.wCurrCode = curr.wCurrCode
				INNER join 
					dbo.mCage c with (nolock) on c.wCompNo =ds.wCompNo and c.wCageCode='001'
				FOR
				XML RAW('TransferModelDtl'),TYPE),
				
				(SELECT 
				DtlID = '1'
				,wStoreType = 'STORE_C'
				FOR XML RAW('ChipTranDtl'), TYPE), 
				
				(
				SELECT
				RunData = 'Y',
				TranID = 1,
				DtlID = 2,
				wTranSeq = '2',
				RowID = 0,
				wAgentCodeIn = CASE WHEN ds.wAmount > 0 THEN @sTG_AgentCodeIn ELSE @sTranAgentCodeIn END,
				wTransferTranType = 'TO',
				wTransferType = 'CHIP',
				wType = 'B',
				wCompNo = ds.wCompNo,
				wCageCodeIn = c.wCageCodeIn,
				wCounter='1',
				wAmount = ABS(ds.wAmount),
				wPenalty = 0,
				wCurrCode = ds.wCurrCode,
				wFxRate = curr.wFxRate,
				wRemark = ds.wDesc,
				wSysRemark = ds.wDesc + N' 從[' + ma.wAgentCode_Display + ' ' + ma.wCName + N']轉入',
				wRefNo = ''
				FROM
				#sDataSet_TG_SetExpTransfer ds
				INNER JOIN #tmpCurrRate curr
				ON ds.wCurrCode = curr.wCurrCode
				INNER join 
					dbo.mCage c with (nolock) on c.wCompNo =ds.wCompNo and c.wCageCode='001'
				INNER JOIN dbo.mAgent ma 
					ON ma.wAgentCodeIn = CASE WHEN ds.wAmount > 0 THEN @sTranAgentCodeIn ELSE @sTG_AgentCodeIn END
				FOR
				XML RAW('TransferModelDtl'),TYPE),

				(SELECT 
				DtlID = '2'
				,wStoreType = 'STORE_C'
				FOR XML RAW('ChipTranDtl'), TYPE)

			FOR
			XML PATH('DataSet')
			);
			
			--SELECT @sXMLStr
			--INSERT  INTO #sResult
			EXEC [spa].[SetTransferCentre] @sXMLStr, 'N', '', 'N', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
			declare @sCurDateTime datetime2(7)
			SET @sCurDateTime=dbo.fnUTC8Now()
			IF (@pErrCode != 0)
			BEGIN	
				RAISERROR (@pErrMsg, 16, 1);     
			END
			
			if isnull(@pRequestID,0)>0
			begin
				SET @sXMLStr = (
					SELECT
						RowID = 0
						,wRefRowID =@pRequestID
						,wProcessID='RESPONSE_SUCCESS'
						,wStartDateTime = @sCurDateTime									
						,wQueryStr=''						
					FOR
						XML RAW('Record'),
							ROOT('DataSet')
				);

				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END		
		
				-- Update Header
				SET @sXMLStr = (
					SELECT
						RowID 
						,wType
						,wProcessType
						,wAgentCodeIn
						,wAgentCodeIn_Auth
						,wCurDateTime
						,wReferGuid
						,wGuid=@sGuid
						,wStatus='C'
						,wOneTimePassword						
						,wFailCnt
						,wIVRFailCnt
						,wSysFailCnt
						,wResetOTPCnt
					from 
						dbo.eApiAuthTran h
					where 
						h.RowID =@pRequestID				
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
				);
				
				INSERT INTO #Api_ReturnRowID
				EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
				IF (@pErrCode != 0)
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);     
				END
			end

			/***************************************************************/
			/******* Sync Success Status to TG API (One Time Password)     */
			/***************************************************************/			

			--LIVE PATH 指左去DEV...先封
			--set @dXmlRowId=null
			--set @dSyncTGUrl =null
			--set @pErrCode =0
			--set @pErrMsg =''			
			--set @dSyncTGUrl =null
			--set @dTG_Prefix =null
			--set @dTG_Token  =null			

			--SELECT TOP 1 @dSyncTGUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_URL';
			--SELECT TOP 1 @dTG_Prefix = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_PREFIX';
			--SELECT TOP 1 @dTG_Token = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_TOKEN';
			
			--IF @dTG_Prefix IS NOT NULL	and @dTG_Token  is not null
			--BEGIN									
			--	--SET @dSyncUrl = @dSyncTGUrl + '/wallet/setStorageCardRecharge.htm'
			--	SET @dSyncUrl = @dSyncTGUrl + '/setStorageCardRecharge.htm'
			--	SET @dApiName = @dApiName + 'SetExpTransfer'
				
			--	Select @dReferGUID=wReferGuid from dbo.eApiAuthTran with (nolock) where RowID=@pRequestID
				
			--	-- encrypt Signature by this format
			--	set @dSignature = @dTG_Prefix +'-' +'success' + '-' + @dReferGUID +'-' + @dTG_Token
				
			--	set @dSignature=SUBSTRING(master.dbo.fn_varbintohexstr(HashBytes('SHA1', @dSignature)), 3, 128)

			--	SET @dDataStr = 'sta=success&guid='+@dReferGUID+'&signature=' +@dSignature



			--	EXEC [spa].[WriteApiLog] 
			--		@pCompNo = 99,
			--		@pApiName = @dApiName,
			--		@pQueryStr = @dSyncUrl,
			--		@pPostData = @dDataStr,
			--		@pTranType = 'O',
			--		@pSrc = 'MARY',
			--		@pResponse = '',
			--		@pFailCnt = 0,
			--		@pReferRID = @pRequestID,
			--		@pStatus = 'O',
			--		@pActionDt = NULL,
			--		@pType = '',					
			--		@pRtnCode = @pErrCode OUTPUT,
			--		@pErrMsg = @pErrMsg OUTPUT
			--END
		





			SELECT * FROM #sDataSet_TG_SetExpTransfer
		

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END
		if @pErrMsg<>@sCatchErrorMessage
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
		if isnull(@pRequestID,0)>0 
		begin
			Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)			
			SET @sCurDateTime=dbo.fnUTC8Now()
			SET @sXMLStr = (
				SELECT
					RowID = 0
					,wRefRowID =@pRequestID
					,wProcessID='RESPONSE_FAIL'
					,wStartDateTime = @sCurDateTime									
					,wQueryStr='ErrCode' + cast( @pErrCode as nvarchar) + ': ' +cast(@pErrMsg as nvarchar)
				FOR
					XML RAW('Record'),
						ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTranDtl] @sXMLStr, 'I', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END	
		
		-- Update Header
			-- Update Header
			SET @sXMLStr = (
				SELECT
					RowID 
					,wType
					,wProcessType
					,wAgentCodeIn
					,wAgentCodeIn_Auth
					,wCurDateTime
					,wReferGuid
					,wGuid
					,wOneTimePassword
					,wStatus='F'						
					,wFailCnt
					,wSysFailCnt=wSysFailCnt+1
					,wResetOTPCnt
					,wIVRFailCnt
				from 
					dbo.eApiAuthTran h with (nolock)
				where 
					h.RowID =@pRequestID				
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);
		
			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiAuthTran] @sXMLStr, 'U', 99, '', @pErrCodeLog OUTPUT, @pErrMsgLog OUTPUT;
			
			IF (@pErrCodeLog != 0)
			BEGIN
				RAISERROR (@pErrMsgLog, 16, 1);     
			END
		end

		/************************************************************/
		/******* Sync Fail Status to TG API (One Time Password)     */
		/************************************************************/
			
		set @dXmlRowId=null
		set @dSyncTGUrl =null
		set @dSyncTGUrl =null
		set @dTG_Prefix =null
		set @dTG_Token  =null			

		SELECT TOP 1 @dSyncTGUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_URL';
		SELECT TOP 1 @dTG_Prefix = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_PREFIX';
		SELECT TOP 1 @dTG_Token = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_TG_TOKEN';
			
		IF @dTG_Prefix IS NOT NULL	and @dTG_Token  is not null
		BEGIN									
			--SET @dSyncUrl = @dSyncTGUrl + '/wallet/setStorageCardRecharge.htm'
			SET @dSyncUrl = @dSyncTGUrl + '/setStorageCardRecharge.htm'
			SET @dApiName = @dApiName + 'SetExpTransfer'
				
			Select @dReferGUID=wReferGuid from dbo.eApiAuthTran with (nolock) where RowID=@pRequestID
				
			-- encrypt Signature by this format
			set @dSignature = @dTG_Prefix +'-' +'fail' + '-' + @dReferGUID +'-' + @dTG_Token
				
			set @dSignature=SUBSTRING(master.dbo.fn_varbintohexstr(HashBytes('SHA1', @dSignature)), 3, 128)

			SET @dDataStr = 'sta=fail&guid='+@dReferGUID+'&signature=' +@dSignature

			EXEC [spa].[WriteApiLog] 
				@pCompNo = 99,
				@pApiName = @dApiName,
				@pQueryStr = @dSyncUrl,
				@pPostData = @dDataStr,
				@pTranType = 'O',
				@pSrc = 'MARY',
				@pResponse = '',
				@pFailCnt = 0,
				@pReferRID = @pRequestID,
				@pStatus = 'O',
				@pActionDt = NULL,
				@pType = '',					
				@pRtnCode = @sRtnCodeLog OUTPUT,
				@pErrMsg = @sErrMessageLog OUTPUT
		END
		

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF object_id('tempdb..#sDataSet_TG_SetExpTransfer') IS NOT NULL
		DROP TABLE #sDataSet_TG_SetExpTransfer		

	IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate		

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

END









GO
