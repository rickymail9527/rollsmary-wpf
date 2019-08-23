SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[CounterRollOutSide]
	@pCompNo				INT,
	@pRollTranTranNo 		varchar(14),
	@pAgentCodeIn 			varchar(14),
	@pLocation				varchar(50),
	@pUpdBy					BIGINT,
	@pOutDateTime			datetime2(7),
	@pData					XML,
    @pProcessName			VARCHAR(255),
	@pRtnCode 				INT = 0 OUTPUT,
	@pErrMessage			NVARCHAR(MAX) = '' OUTPUT
As
BEGIN
	SET NOCOUNT ON;
    SET @pRtnCode = 0;
	SET @pErrMessage = '';

	--SELECT  @pErrMessage
	--RETURN

	/*
	UPDATE dbo.eRollTran
	SET
		wStatus = 'C',
        -- 因為戶口離場訊息想出番場面經手人, 可以呢度唔Update
		--wUpdBy = @pUpdBy,
		wOutDateTime = @pOutDateTime
	WHERE wTranNo = @pRollTranTranNo
    */
	DECLARE @vDocHandle INT
	EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pData

    SELECT
    	*
    INTO
    	#sDataSet_CounterRollOutSide
	FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
	WITH (
		wCompNo INT, wRollTranNo VARCHAR(14), wAgentCodeIn VARCHAR(14), wUpdBy BIGINT, wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4)
	)


	-- USING SetRollTran ------------------------------------------------------------------------------
	DECLARE 
		@sRollTranXML			XML,
		@sRollTranRID			BIGINT,
		@sRollTranErrorCode		INT,
		@sRollTranErrorMsg		NVARCHAR(100)
		
	SELECT @sRollTranXML = (
    	SELECT 
			ert.RowID,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wTranNo,
			ert.wDate,
			ert.wShift,
			ert.wInDateTime,
			wOutDateTime = @pOutDateTime,
			ert.wCounter,
			ert.wRollCount,
			ert.wChipCode,
			ert.wAgentCodeIn,
			ert.wCurrCode,
			ert.wCardCode,
			ert.wRolling,
			ert.wRollingKey,
			ert.wCustWinLoss,
			wStatus = 'C',
			ert.wStatus_Place,
			ert.wStatus_SMS,
			ert.wPeriodCodeIn,
			ert.wUpdBy,
			ert.wUpdDt,
			ert.wAgentStaffName,
			ert.wSettleInstantTranNo,
			ert.wIsOperateTran,
			ert.wIsGrpFirst,
			ert.wIsCageFirst,
			ert.wFxRate,
			ert.wIsPotentialAgent,
			ert.wPotentialFollowUpBy,
			ert.wPotentialFollowUpDt,
			ert.wTableType,
			ert.wRefNoOperate,
			ert.wRefNoForeign,
			ert.wRefNoBPlay,
			ert.wShowType,
			ert.wTelbSessionID,
			ert.wCustType,
			ert.wPlayType,
			wTableCheckOutAmt = ds.wTableCheckOutAmt,
			wTips = ds.wTips,
			wWinLoss = ds.wWinLoss,
			ert.wGuid,
			ert.wIsSkipNation,
			ert.wSettleCurrCode
        FROM 
        	dbo.eRollTran ert LEFT JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wTranNo = @pRollTranTranNo FOR XML RAW('Record'), ROOT('DataSet'))
	
	EXEC [spa].[SetRollTran]
		@pXML = @sRollTranXML,
		@pActionType = 'U',
		@pMainCompNo = @pCompNo,
		@pNonceToken = '', 
		@pRtnTable = 'N',
		@pRtnRowID = @sRollTranRID OUTPUT,
		@pErrCode = @sRollTranErrorCode OUTPUT,	
		@pErrMsg = @sRollTranErrorMsg OUTPUT
	---------------------------------------------------------------------------------------------------
    
	/* Cancel CRM2011 Old API 20160323
	DECLARE @sAccountType varchar(10)
	DECLARE @sAccountTypeInt int
	DECLARE @sCapitalAmt numeric(18,4)

	EXEC spq.GetAgentAccountTypeByAgentCode'','',@pAgentCodeIn,@pCompNo,@pUpdBy,'',@pLocation,@sAccountType OUTPUT, @sCapitalAmt OUTPUT
	set @sAccountTypeInt = CONVERT(INT, @sAccountType)
	IF @sAccountTypeInt >= 3 OR @sCapitalAmt > 0 BEGIN 
		EXEC spa.WriteApiLog
		@pCompNo = @pCompNo,
		@pApiName = 'RollTranInOut',
		@pQueryStr = '0',
		@pPostData = '',
		@pTranType = 'O',
		@pSrc = 'DBJOB',
		@pResponse = '',
		@pFailCnt = 0,
		@pReferRID = @pRollTranTranNo,
		@pStatus = 'O',
		@pActionDt = NULL,
		@pType = '',
		@pRtnCode = 0,
		@pErrMsg = ''
	END
	ELSE BEGIN
		DECLARE @sCount int

		Select 
			@sCount = count(*)
		FROM mAgentLevel v
		LEFT JOIN 
			eCreditTran ct ON v.wLvlAgentCodeIn=ct.wAgentCodeIn AND ct.wStatus='O'
		WHERE 
			v.wExpireYearMth='' And v.wAgentCodeIn<>v.wLvlAgentCodeIn 
		And 
			ISNULL(ct.wCapitalAmt,0) > 0
		And 
			v.wLvlAgentCodeIn In (Select wAgentCodeIn from mAgentAssistance)	
		And 
			v.wAgentCodeIn=@pAgentCodeIn

		IF @sCount > 0 BEGIN
			EXEC spa.WriteApiLog
			@pCompNo = @pCompNo,
			@pApiName = 'RollTranInOut_Assist',
			@pQueryStr = '0',
			@pPostData = '',
			@pTranType = 'O',
			@pSrc = 'DBJOB',
			@pResponse = '',
			@pFailCnt = 0,
			@pReferRID = @pRollTranTranNo,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = '',
			@pRtnCode = 0,
			@pErrMsg = ''
		END
	END
	*/

	--EXEC spa.SubmitJob @pData,@pProcessName,0,''
	--eQueProcs begin
	--DECLARE  @vXML XML,
	--         @vSpName VARCHAR(50),
	--		 @vSpParam NVARCHAR(MAX)

	--SET @vSpName = 'spa.SubmitJob'; 
	--SET @vSpParam = '@pData=' + 'N''' + Convert(NVARCHAR(MAX),@pData) + '''' +  
	--					', @pProcessName=''' + @pProcessName + '''' + 
	--					', @pRtnCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
	--					', @pErrMessage=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

	--SELECT @vXML = (
	--		SELECT @pCompNo AS wCompNo,
	--			'DEFAULT' AS wProcsType,
	--			@vSpName AS wSpName,
	--			@vSpParam AS wSpParam,
	--			@pUpdBy AS wUpdBy
	--		FOR XML RAW('Record'),
	--			ROOT('DataSet')
	--		)

	--EXEC [spa].[SetQueProcs] 'DEFAULT',
	--	@vXML,
	--	@pRtnCode OUTPUT,
	--	@pErrMessage OUTPUT

	--SELECT  @pErrMessage

	--eQueProcs begin
	IF(@pProcessName = 'DailyAgentAccountTypeUpDown') BEGIN
	    DECLARE @vCompNo INT,
			    @vRollTranNo NVARCHAR(20),
			    @vAgentCodeIn varchar(18),
			    @vUpdBy BIGINT,
				@vStepCode VARCHAR(8000), --Script for running the step

				@vXML XML,
				@vSpName VARCHAR(50),
				@vSpParam NVARCHAR(MAX)


	    DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
		SELECT wCompNo , wRollTranNo , wAgentCodeIn , wUpdBy  FROM #sDataSet_CounterRollOutSide

		OPEN vRecCursor
		FETCH NEXT FROM vRecCursor
		INTO @vCompNo, @vRollTranNo, @vAgentCodeIn, @vUpdBy
		CLOSE vRecCursor
		DEALLOCATE vRecCursor

		SET @vStepCode = CONCAT('@pAgentCodeIn=''''', REPLACE(@vAgentCodeIn, '''', ''''''), '''''',
            				', @pCompNo = ', @vCompNo);

		SET @vSpName = 'spa.DailyAgentAccountTypeUpDown'; 
		SET @vSpParam = '@pAgentCodeIn=''' + @vAgentCodeIn + '''' + 
						', @pCompNo=' + CONVERT(VARCHAR(4),@vCompNo) +
						', @pRtnCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
						', @pErrMessage=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

		SELECT @vXML = (
				SELECT @pCompNo AS wCompNo,
					'DEFAULT' AS wProcsType,
					@vSpName AS wSpName,
					@vSpParam AS wSpParam,
					@pUpdBy AS wUpdBy
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)

		EXEC [spa].[SetQueProcs] 'DEFAULT',
			@vXML,
			@pRtnCode OUTPUT,
			@pErrMessage OUTPUT

		SELECT  @pErrMessage
	END


	---Sync data to CRM API----------------------------------------------------------------------------------
	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/				
	--declare @dSyncCRMUrl nvarchar(3000)
	--declare @dSync_Url nvarchar(3000)		
	--declare @dSyncRefRowID bigint
	--declare @dErrCode int
	--declare @dErrMsg  nvarchar(200)
	--declare	@dCRMLicKey				AS varchar(40) = '',
	--		@dApiName				AS varchar(50) = 'CRM_API_',
	--		@dDataXml				AS xml,								
	--		@dDataStr				AS nvarchar(max) = '',
	--		@dSyncAgentCodeIn		AS varchar(14),
	--		@dOldStatus				AS CHAR(1),
	--		@dNewStatus				AS CHAR(1),
	--		@dShareHolderId			AS varchar(14)
					
	--set @dSyncCRMUrl =null
	--set @dErrCode =0
	--set @dErrMsg =''				
	--set @dCRMLicKey  =null
	--SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
	--SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
	--IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
	--BEGIN					
	--	SET @dSync_Url = @dSyncCRMUrl + '/api/updateCheckinCheckout'+'?key='+@dCRMLicKey	
	--	SET @dApiName = @dApiName + 'Rolling'

	--	-- Get Share Holder ID
	--	select  
	--		@dShareHolderId=al.wLvlAgentCodeIn
	--	from 
	--		mAgentLevel al with (nolock)
	--	inner join
	--		eCreditTran ct with (nolock) on ct.wAgentCodeIn=al.wLvlAgentCodeIn
	--	where 
	--		(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
	--		and ct.wStatus='O'		
	--		and al.wAgentLevel=3
	--		and al.wExpireYearMth=''
	--		and al.wAgentCodeIn=@pAgentCodeIn

	--	SET @dDataXml = (Select Top 1
	--					cast(e.RowID as varchar(14)) as RollexId,
	--					'out' as 'Action',												
	--					e.wAgentCodeIn as AgentId,
	--					@dShareHolderId as ShareholderId,
	--					convert(varchar(19), e.wOutDateTime, 120) as ActionDatetime,
	--					e.wCompNo as CompNo,												
	--					d.wRolling as CheckinAmount,
	--					e.wCurrCode as Currency
	--				FROM dbo.eRollTran e  
	--				inner join dbo.eRollTranDtl d on d.wTranNo=e.wTranNo
	--					where d.wSeqNo=1 and e.wTranNo=@pRollTranTranNo
	--								FOR XML PATH ('erolltran')
	--				)					
	--	if (@dDataXml is not null)
	--	begin
	--		SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
	--		EXEC [spa].[WriteApiLog] 
	--			@pCompNo = @pCompNo,
	--			@pApiName = @dApiName,
	--			@pQueryStr = @dSync_Url,
	--			@pPostData = @dDataStr,
	--			@pTranType = 'O',
	--			@pSrc = 'MARY',
	--			@pResponse = '',
	--			@pFailCnt = 0,
	--			@pReferRID = @pRollTranTranNo,
	--			@pStatus = 'O',
	--			@pActionDt = NULL,
	--			@pType = 'SYNC',
	--			@pRtnCode = @dErrCode OUTPUT,
	--			@pErrMsg = @dErrMsg OUTPUT					
	--	end
	--END

	IF object_id('tempdb..#sDataSet_CounterRollOutSide') IS NOT NULL
	DROP TABLE #sDataSet_CounterRollOutSide	
		

END
GO
