SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetCounterRollingCheckOut_Offline]

	/*
		版面:帳房轉碼-離場 

		離場按需要作存回
	*/

	@pMainCompNo			INT,
	@pRollingXML			XML,
	@pTransferXML			XML,
	@pNonceToken			VARCHAR(64), 
	@pTryRun				CHAR(1),
	@pGUID					VARCHAR(30) OUTPUT,
	@pIsTransfer			CHAR(1) = 'N',
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

As
BEGIN
	SET NOCOUNT ON;

	DECLARE @Result AS TABLE(

	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wPrtPage				INT					-- 1 = Print & SMS | 0 = No action

	)
	--SELECT * FROM  @Result	RETURN

	DECLARE 
		@sBeginTranCount		INT = 0,
        @sDocHandle				INT,
		@sCompNo				INT,
		@sAgentCodeIn			VARCHAR(14),
		@sRollTranTranNo		VARCHAR(14),
		@sTripRid               BIGINT,
		@sUpdBy                 BIGINT,
		@sCageCodeIn			VARCHAR(14),
		@sDate				 DATE;

	SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';
	

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pRollingXML

    SELECT
    	*
    INTO
    	#sDataSet_CounterRollOutSide
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCompNo INT, wRollTranNo VARCHAR(14), wAgentCodeIn VARCHAR(14), wUpdBy BIGINT, wOutDateTime DATETIME2, wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4)
	)

	SELECT @sCompNo = wCompNo, @sAgentCodeIn = wAgentCodeIn, @sRollTranTranNo = wRollTranNo, @sUpdBy = wUpdBy FROM #sDataSet_CounterRollOutSide
	
	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
			DECLARE @sOutSideCnt INT = 0;

			WITH cteRollTran AS (
				SELECT ert.wTranNo
				FROM dbo.eRollTran ert
				WHERE ert.wStatus = 'C'
				UNION ALL
				SELECT ert.wTranNo
				FROM dbo.eRollTran ert
				WHERE ert.wStatus = 'C'
				AND 1 = 0 --RollsMary 3.5 offline db
			)
			SELECT @sOutSideCnt = COUNT(1) 
			FROM cteRollTran ert 
			INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo 
			WHERE ert.wStatus = 'C'

			--Checking
			IF @sOutSideCnt > 0
			BEGIN
				SET @pErrCode = 888
				SET @pErrMsg = N'客人已離場,請檢查記錄'
				RAISERROR ('', 16, 1);
			END

			IF @pIsTransfer = 'Y'
			BEGIN -- SetTransferCentre

				EXEC spa.SetTransferCentre
					@pXML = @pTransferXML, -- xml
					@pTryRun = @pTryRun, -- char(1)
					@pNonceToken = @pNonceToken, -- varchar(64)
					@pRtnTable = 'Y', -- char(1)
					@pGUID = @pGUID, -- varchar(30)
					@pErrCode = @pErrCode out, -- int
					@pErrMsg = @pErrMsg out-- nvarchar(200)			

					IF @pErrCode > 0 BEGIN
						RAISERROR ('', 16, 1);
					END	
			END

			IF @pTryRun = 'N' OR @pIsTransfer = 'N'
			BEGIN
				BEGIN -- USING SetRollTran 
		
					DECLARE 
						@sRollTranXML			XML,
						@sRollTranRID			BIGINT,
						@sRollTranErrorCode		INT,
						@sRollTranErrorMsg		NVARCHAR(100)
		
				    WITH cteRollTran AS (
					SELECT *
					FROM dbo.eRollTran ert
					UNION ALL
					SELECT *
					FROM dbo.eRollTran ert
					WHERE  1 = 0 --RollsMary 3.5 offline db
					)
    					SELECT 
							ert.RowID,
							ert.wCompNo,
							ert.wCageCodeIn,
							ert.wTranNo,
							ert.wDate,
							ert.wShift,
							ert.wInDateTime,
							wOutDateTime = ds.wOutDateTime,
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
							wGuid = CASE WHEN @pIsTransfer = 'Y' THEN @pGUID ELSE '' END,
							ert.wIsSkipNation,
							ert.wSettleCurrCode
							INTO #sDataSet_RollTranXML
						FROM 
        					cteRollTran ert INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo;

						SET @sRollTranXML = (SELECT *
						FROM #sDataSet_RollTranXML
						FOR XML RAW('Record'), ROOT('DataSet'));
	
					EXEC [spa].[SetRollTran]
						@pXML = @sRollTranXML,
						@pActionType = 'U',
						@pMainCompNo = @pMainCompNo,
						@pNonceToken = '', 
						@pRtnTable = 'N',
						@pRtnRowID = @sRollTranRID OUTPUT,
						@pErrCode = @sRollTranErrorCode OUTPUT,	
						@pErrMsg = @sRollTranErrorMsg OUTPUT
					---------------------------------------------------------------------------------------------------

						IF @sRollTranErrorCode > 0 BEGIN
							RAISERROR (@sRollTranErrorMsg, 16, 1);
						END	
				END
		
				BEGIN --eQueProcs begin Agent 升降級
					/* OP#12731 唔上住, 先封
					DECLARE @vCompNo INT,
							@vRollTranNo NVARCHAR(20),
							@vAgentCodeIn varchar(14),
							@vUpdBy BIGINT,

							@vXML XML,
							@vSpName VARCHAR(50),
							@vSpParam NVARCHAR(MAX),
							@vDate DATE;


					SELECT 
						TOP 1
						@vCompNo = wCompNo, 
						@vRollTranNo = wRollTranNo, 
						@vAgentCodeIn = wAgentCodeIn, 
						@vUpdBy = wUpdBy  
					FROM #sDataSet_CounterRollOutSide

					SET @vDate = dbo.fnUTC8Now();
					SET @vSpName = 'spa.DailyAgentAccountTypeUpDownV3'; 
					SET @vSpParam = '@pAgentCodeIn=''' + @vAgentCodeIn + '''' + 
									', @pDate=''' + CONVERt(VARCHAR(10), @vDate) + '''' +
									', @pReGen=''Y'', @pIsDaily=''N'', @pIsUpdate=''Y'', @pIsKeepLog=''Y'''
					*/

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
							SELECT @vCompNo AS wCompNo,
								'DEFAULT' AS wProcsType,
								@vSpName AS wSpName,
								@vSpParam AS wSpParam,
								@vUpdBy AS wUpdBy
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetQueProcs] 'DEFAULT',
						@vXML,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					IF @pErrCode > 0 BEGIN
						RAISERROR ('', 16, 1);
					END	
				END
		
				BEGIN ---Sync data to CRM API

					declare @dSyncCRMUrl nvarchar(3000)
					declare @dSync_Url nvarchar(3000)		
					declare @dSyncRefRowID bigint
					declare @dErrCode int
					declare @dErrMsg  nvarchar(200)
					declare	@dCRMLicKey				AS varchar(40) = '',
							@dApiName				AS varchar(50) = 'CRM_API_',
							@dDataXml				AS xml,								
							@dDataStr				AS nvarchar(max) = '',
							@dSyncAgentCodeIn		AS varchar(14),
							@dOldStatus				AS CHAR(1),
							@dNewStatus				AS CHAR(1),
							@dShareHolderId			AS varchar(14)
					
					set @dSyncCRMUrl =null
					set @dErrCode =0
					set @dErrMsg =''				
					set @dCRMLicKey  =null
					SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
					IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
					BEGIN					
						SET @dSync_Url = @dSyncCRMUrl + '/api/updateCheckinCheckout'+'?key='+@dCRMLicKey	
						SET @dApiName = @dApiName + 'Rolling'

						-- Get Share Holder ID
						select  
							@dShareHolderId=al.wLvlAgentCodeIn
						from 
							mAgentLevel al with (nolock)
						inner join
							eCreditTran ct with (nolock) on ct.wAgentCodeIn=al.wLvlAgentCodeIn
						where 
							(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
							and ct.wStatus='O'		
							and al.wAgentLevel=3
							and al.wExpireYearMth=''
							and al.wAgentCodeIn=@sAgentCodeIn

						SET @dDataXml = (Select Top 1
										cast(e.RowID as varchar(14)) as RollexId,
										'out' as 'Action',												
										e.wAgentCodeIn as AgentId,
										@dShareHolderId as ShareholderId,
										convert(varchar(19), e.wOutDateTime, 120) as ActionDatetime,
										e.wCompNo as CompNo,												
										d.wRolling as CheckinAmount,
										e.wCurrCode as Currency
									FROM dbo.eRollTran e  
									inner join dbo.eRollTranDtl d on d.wTranNo=e.wTranNo
										where d.wSeqNo=1 and e.wTranNo=@sRollTranTranNo
													FOR XML PATH ('erolltran')
									)					
						IF (@dDataXml is not null)
						BEGIN
							SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
							EXEC [spa].[WriteApiLog] 
								@pCompNo = @sCompNo,
								@pApiName = @dApiName,
								@pQueryStr = @dSync_Url,
								@pPostData = @dDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @sRollTranTranNo,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @dErrCode OUTPUT,
								@pErrMsg = @dErrMsg OUTPUT					


							IF @pErrCode > 0 BEGIN
								RAISERROR ('', 16, 1);
							END	
						END
					END
				END

				BEGIN -- Recal Day staging table
				    SELECT
					   @sDate = ert.wDate, @sCageCodeIn = ert.wCageCodeIn
				    FROM dbo.eRollTran ert
				    INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo;

				    EXEC spa.SetQueProcsRecalRollDay
					   @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
					   @pFmDate = @sDate,			-- date
					   @pToDate = @sDate,			-- date
					   @pCompNo = @sCompNo,			-- int
					   @pCageCodeIn = @sCageCodeIn; -- varchar(14)
				END;

			
			END

			 CREATE TABLE #sMDAgentLst (
				wAgentCodeIn VARCHAR(14),
				wUpdDt	  DATETIME2(7)
			 );

			 INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC spq.GetMDAgentLst;

			-- begin update eTripSMSTrace
			-- 市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
			IF(SELECT COUNT(1) FROM #sMDAgentLst WHERE wAgentCodeIn = @sAgentCodeIn) > 0
			BEGIN
				DECLARE @sTripXMLStr NVARCHAR(MAX)

				SELECT @sCompNo = wCompNo
				FROM dbo.eRollTran
				WHERE wTranNo = @sRollTranTranNo

				SELECT @sTripXMLStr =
				(SELECT @sAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,rt.wInDateTime AS wStartDateTime,rt.wOutDateTime AS wEndDateTime, rt.wCompNo AS wCompNo,'' AS wExtSMSType,
					'PlaceInfoEnd' AS wExtInfoType, rt.wUpdBy AS wUpdBy, rt.wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction
				FROM dbo.eRollTran rt
				WHERE rt.wTranNo = @sRollTranTranNo
				FOR XML RAW('Record'),ROOT('DataSet'));

				EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @sCompNo, 0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg, 11, 1);
				END
			END
			--end update eTripSMSTrace
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END

		------------------------
		-- set sqlDependency Notice
		Declare @sRollTranRID_Notice bigint
		SET @sRollTranRID_Notice = ISNULL((SELECT TOP 1 RowID FROM eRollTran WITH (NOLOCK) WHERE wTranNo = @sRollTranTranNo), 0)
		EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
		------------------------

		--Run After Commit
		IF @pTryRun = 'N' OR @pIsTransfer = 'N'
		BEGIN --util.CalAgentInOutPeriod
				    
			--DECLARE @sUpdBy BIGINT;

			--SELECT @sUpdBy = wUpdBy FROM #sDataSet_CounterRollOutSide;

			EXEC util.CalAgentInOutPeriod
				@pAgentCodeIn = @sAgentCodeIn,
				@pUpdBy = @sUpdBy,
				@pToDate = NULL,
				@pRtnTable = 'N',
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT;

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
  		EXEC spa.WriteErrorLog @pMainCompNo, @sCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH


	IF object_id('tempdb..#sDataSet_CounterRollOutSide') IS NOT NULL
	DROP TABLE #sDataSet_CounterRollOutSide	
	IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	DROP TABLE #sMDAgentLst;
	IF OBJECT_ID('tempdb..#sDataSet_RollTranXML') IS NOT NULL
	DROP TABLE #sDataSet_RollTranXML;

END
GO
