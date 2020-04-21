SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetCounterRollingCheckOut]

	/*
		版面:帳房轉碼-離場 

		離場按需要作存回

		2019-10-28,離場調用DailyAgentAccountTypeUpDownV4計算升降級
		2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
		2019-12-04_18:14:44 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format
		2019-12-11 OP#34846, Call 會籍升降級移到 [util].[RecalAgentBalRollingDay]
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
		@sDate					DATE,
		@sRolling				NUMERIC(18,4),
		@sXML_Roll				XML;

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

			--Checking
			IF (SELECT COUNT(1) FROM dbo.eRollTran ert INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo WHERE ert.wStatus = 'C') > 0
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
		
					SELECT @sRollTranXML = (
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
						FROM 
        					dbo.eRollTran ert INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo FOR XML RAW('Record'), ROOT('DataSet'))
	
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
						---HOLD SMS OP#23826
						--CREATE TABLE #tmpApiLog
						--(
						--    wTableRowID BIGINT
						--);
						
						--INSERT INTO #tmpApiLog
						--(
						--    wTableRowID
						--)
						--SELECT ert.RowID
						--FROM #sDataSet_CounterRollOutSide AS sdscros
						--    INNER JOIN dbo.eRollTran AS ert
						--        ON sdscros.wRollTranNo = ert.wTranNo
						--    INNER JOIN dbo.eSMSHoldLog AS esl
						--        ON esl.wTableName = 'eRollTran'
						--           AND esl.wTableRowID = ert.RowID
						--           AND esl.wStatus = 'O'
						--GROUP BY ert.RowID;

						DECLARE @wRowID BIGINT,
								@sNow	DATETIME2	  = dbo.fnUTC8Now();

						CREATE TABLE #tmpSMSQueProcs
						(
						    RowNum INT,
							RowID BIGINT,
							RollTranNo VARCHAR(14)
						);
						
						INSERT INTO #tmpSMSQueProcs
						(
						    RowNum,
						    RowID,
						    RollTranNo
						)
						SELECT ROW_NUMBER() OVER (ORDER BY qp.CrtDT) AS RowNum, qp.RowID, sdscros.wRollTranNo
						FROM #sDataSet_CounterRollOutSide sdscros
						INNER JOIN SUNERP.dbo.PitTran AS pt ON sdscros.wRollTranNo = pt.RollTranNo
						INNER JOIN SUNERP.dbo.SMSQueProcs qp ON qp.ReferRID = pt.RowID AND qp.RecStatus IN ('H') AND qp.SMSType IN ('PITTRAN', 'PITTRAN_TRIP')  
						
						UPDATE qp SET
							RecStatus = 'E', 
							UpdDT = DATEADD(SECOND,RowNum * 20, (DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow))),
							ActionDT = DATEADD(SECOND,RowNum * 20, (DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow)))
						FROM #tmpSMSQueProcs cqp 
						INNER JOIN SUNERP.dbo.SMSQueProcs qp ON cqp.RowID = qp.RowID
						
						--SELECT * FROM #tmpApiLog;
						
						--new send sms logic
						DECLARE cusorMDCNApiLog CURSOR FORWARD_ONLY FOR
						SELECT RollTranNo
						FROM #tmpSMSQueProcs AS tal
						GROUP BY RollTranNo
						
						OPEN cusorMDCNApiLog;
						
						FETCH NEXT FROM cusorMDCNApiLog
						INTO @wRowID;
						
						
						WHILE (@@FETCH_STATUS = 0)
						BEGIN
						    DECLARE @vXMLQue XML;
						    SELECT @vXMLQue
						        =
						    (
						        SELECT ISNULL(@pMainCompNo, 99) AS wCompNo,
						               'HOLDSMS' AS wProcsType,
						               'spa.SetHoldSMSToAPILog' AS wSpName,
						               DATEADD(MINUTE,IIF(DATEPART(HOUR, @sNow) BETWEEN 0 AND 7, 240, 120),@sNow) AS wUpdDt,
						               @sNow AS wCrtDt,
						               '@pTableRowID=' + CONVERT(VARCHAR(255), @wRowID) + ',@pCompNo='
						               + CONVERT(VARCHAR(255), ISNULL(@pMainCompNo, 99))+ ',@pIsExpired=''Y'''
						               + ', @pErrCode=@pErrCode OUTPUT, @pErrMsg=@pErrMsg OUTPUT' AS wSpParam,
						               NULL AS wUpdBy
						        FOR XML RAW('Record'), ROOT('DataSet')
						    );
						
						    EXEC [spa].[SetQueProcs] 'HOLDSMS',
						                             @vXMLQue,
						                             @pErrCode OUTPUT,
						                             @pErrMsg OUTPUT;
						
						    FETCH NEXT FROM cusorMDCNApiLog
						    INTO @wRowID;
						
						END;
						
						CLOSE cusorMDCNApiLog;
						DEALLOCATE cusorMDCNApiLog;
						---
				END
		
				--BEGIN --eQueProcs begin Agent 升降級

				--2019-10-28,調用DailyAgentAccountTypeUpDownV4計算升降級
				--2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
				DECLARE @vCompNo INT,
							@vRollTranNo NVARCHAR(20),
							@vAgentCodeIn varchar(14),
							@vUpdBy BIGINT,
							@vXML XML,
							@vSpName VARCHAR(50),
							@vSpParam NVARCHAR(MAX),
							@vDate DATE,
							@vSpJson NVARCHAR(max),
							@vRid BIGINT;
				SELECT 
					TOP 1
					@vCompNo = wCompNo, 
					@vRollTranNo = wRollTranNo, 
					@vAgentCodeIn = wAgentCodeIn, 
					@vUpdBy = wUpdBy  
				FROM #sDataSet_CounterRollOutSide
				--2019-12-02_09:28:07 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format  &  Fix 中文 & UpdDataTableRid
		        SELECT 
					TOP 1
					   @vRid = ert.RowID
						FROM dbo.eRollTran ert 
						INNER JOIN #sDataSet_CounterRollOutSide ds ON ert.wTranNo = ds.wRollTranNo;

				SET @vDate = dbo.fnUTC8Now();
				SET @vSpName = 'spa.ImmediatelyAgentAccountTypeUpDownV4'; 

				SELECT @vSpJson = (
					SELECT pDate = @vDate, TestModel = 0, UpdDataSource = 'spa.SetCounterRollingCheckOut',
							UpdDataAction = 'CHECKOUT', UpdDataTableName = 'eRollTran', UpdDataTableRid = @vRid,
							Remark = N'離場升級',SysRemark = CONCAT(N'#RF102 轉碼離場 REF#', @vRollTranNo) ,UpdBy = @vUpdBy,
							ReturnResultSet = 'Y'
							FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
				);

				SET @vSpParam = CONCAT('@pAgentList=''''', @vAgentCodeIn,'''''', ', @pJson=N''''',@vSpJson,  '''''');
				/*SET @vSpParam = '@pAgentList=''' + @vAgentCodeIn + '''' + 
								', @pJson=' +'''{"Data":"'+CONVERt(VARCHAR(10), @vDate)+'",
								"TestModel":0,
								"UpdDataSource":"spa.SetCounterRollingCheckOut",
								"UpdDataAction": "CHECKOUT",
								"UpdDataTableName":"eRollTran",
								"UpdDataTableRid":'+ @vRollTranNo+N',
								"Remark":"離場升級",
								"SysRemark":"離場升級Ref#'+@vRollTranNo+'",
								"UpdBy":'+CONVERT(VARCHAR(20), @vUpdBy)+',
								"ReturnResultSet":"Y"}''' */

				/* --2019-12-11 移到 [util].[RecalAgentBalRollingDay] 處理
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
					RAISERROR (@pErrMsg, 16, 1);
				END	 */

					/* OP#12731 唔上住, 先封
					-- OP#25340 尊華會會藉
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
					--*/

					--DECLARE @vCompNo INT,
					--		@vRollTranNo NVARCHAR(20),
					--		@vAgentCodeIn varchar(18),
					--		@vUpdBy BIGINT,
					--		@vStepCode VARCHAR(8000), --Script for running the step

					--		@vXML XML,
					--		@vSpName VARCHAR(50),
					--		@vSpParam NVARCHAR(MAX)


					--DECLARE vRecCursor CURSOR LOCAL FAST_FORWARD FOR
					--SELECT wCompNo , wRollTranNo , wAgentCodeIn , wUpdBy  FROM #sDataSet_CounterRollOutSide

					--OPEN vRecCursor
					--FETCH NEXT FROM vRecCursor
					--INTO @vCompNo, @vRollTranNo, @vAgentCodeIn, @vUpdBy
					--CLOSE vRecCursor
					--DEALLOCATE vRecCursor

					--SET @vStepCode = CONCAT('@pAgentCodeIn=''''', REPLACE(@vAgentCodeIn, '''', ''''''), '''''',
     --       							', @pCompNo = ', @vCompNo);

					--SET @vSpName = 'spa.DailyAgentAccountTypeUpDown'; 
					--SET @vSpParam = '@pAgentCodeIn=''' + @vAgentCodeIn + '''' + 
					--				', @pCompNo=' + CONVERT(VARCHAR(4),@vCompNo) +
					--				', @pRtnCode=@pErrCode OUTPUT' + --@pErrCode same with [spa].[ExecuteQueProcs]
					--				', @pErrMessage=@pErrMsg OUTPUT'	--@pErrMsg same with [spa].[ExecuteQueProcs]

					--SELECT @vXML = (
					--		SELECT @vCompNo AS wCompNo,
					--			'DEFAULT' AS wProcsType,
					--			@vSpName AS wSpName,
					--			@vSpParam AS wSpParam,
					--			@vUpdBy AS wUpdBy
					--		FOR XML RAW('Record'),
					--			ROOT('DataSet')
					--		)

					--EXEC [spa].[SetQueProcs] 'DEFAULT',
					--	@vXML,
					--	@pErrCode OUTPUT,
					--	@pErrMsg OUTPUT

					--IF @pErrCode > 0 BEGIN
					--	RAISERROR ('', 16, 1);
					--END	
				--END
		
				--BEGIN ---Sync data to CRM API

				--	declare @dSyncCRMUrl nvarchar(3000)
				--	declare @dSync_Url nvarchar(3000)		
				--	declare @dSyncRefRowID bigint
				--	declare @dErrCode int
				--	declare @dErrMsg  nvarchar(200)
				--	declare	@dCRMLicKey				AS varchar(40) = '',
				--			@dApiName				AS varchar(50) = 'CRM_API_',
				--			@dDataXml				AS xml,								
				--			@dDataStr				AS nvarchar(max) = '',
				--			@dSyncAgentCodeIn		AS varchar(14),
				--			@dOldStatus				AS CHAR(1),
				--			@dNewStatus				AS CHAR(1),
				--			@dShareHolderId			AS varchar(14)
					
				--	set @dSyncCRMUrl =null
				--	set @dErrCode =0
				--	set @dErrMsg =''				
				--	set @dCRMLicKey  =null
				--	SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
				--	SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
				--	IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
				--	BEGIN					
				--		SET @dSync_Url = @dSyncCRMUrl + '/api/updateCheckinCheckout'+'?key='+@dCRMLicKey	
				--		SET @dApiName = @dApiName + 'Rolling'

				--		-- Get Share Holder ID
				--		select  
				--			@dShareHolderId=al.wLvlAgentCodeIn
				--		from 
				--			mAgentLevel al with (nolock)
				--		inner join
				--			eCreditTran ct with (nolock) on ct.wAgentCodeIn=al.wLvlAgentCodeIn
				--		where 
				--			(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
				--			and ct.wStatus='O'		
				--			and al.wAgentLevel=3
				--			and al.wExpireYearMth=''
				--			and al.wAgentCodeIn=@sAgentCodeIn

				--		SET @dDataXml = (Select Top 1
				--						cast(e.RowID as varchar(14)) as RollexId,
				--						'out' as 'Action',												
				--						e.wAgentCodeIn as AgentId,
				--						@dShareHolderId as ShareholderId,
				--						convert(varchar(19), e.wOutDateTime, 120) as ActionDatetime,
				--						e.wCompNo as CompNo,												
				--						d.wRolling as CheckinAmount,
				--						e.wCurrCode as Currency
				--					FROM dbo.eRollTran e  
				--					inner join dbo.eRollTranDtl d on d.wTranNo=e.wTranNo
				--						where d.wSeqNo=1 and e.wTranNo=@sRollTranTranNo
				--									FOR XML PATH ('erolltran')
				--					)					
				--		IF (@dDataXml is not null)
				--		BEGIN
				--			SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
				--			EXEC [spa].[WriteApiLog] 
				--				@pCompNo = @sCompNo,
				--				@pApiName = @dApiName,
				--				@pQueryStr = @dSync_Url,
				--				@pPostData = @dDataStr,
				--				@pTranType = 'O',
				--				@pSrc = 'MARY',
				--				@pResponse = '',
				--				@pFailCnt = 0,
				--				@pReferRID = @sRollTranTranNo,
				--				@pStatus = 'O',
				--				@pActionDt = NULL,
				--				@pType = 'SYNC',
				--				@pRtnCode = @dErrCode OUTPUT,
				--				@pErrMsg = @dErrMsg OUTPUT					


				--			IF @pErrCode > 0 BEGIN
				--				RAISERROR ('', 16, 1);
				--			END	
				--		END
				--	END
				--END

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
					   @pCageCodeIn = @sCageCodeIn, -- varchar(14)
					   @pCallAccountTypeJson = @vSpParam;    --2019-12-11 OP#34846, Call 會籍升降級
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

			--begin check 在場時間少於30MINS, 有效接觸 = N
			BEGIN
				DECLARE @sValidInPlaceMins int = 30;
				SELECT @sValidInPlaceMins = cast(mst.wValue AS int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'VALID_MD_INPLACE'

				IF(SELECT DATEDIFF(minute, ert.wInDateTime,ert.wOutDateTime) FROM dbo.eRollTran ert WHERE ert.wTranNo = @sRollTranTranNo) < @sValidInPlaceMins
				BEGIN
					UPDATE emn
					SET emn.wIsValid = 'N'
					FROM dbo.eMDContactNotes emn
					WHERE emn.wRollTranNo = @sRollTranTranNo
				END
			END
			--end check 在場時間少於30MINS, 有效接觸 = N
			BEGIN
			DECLARE @sRowID				BIGINT,
					@sSpParam			VARCHAR(2000),
					@sRollTranSection	INT;

			SELECT @sRolling = wRolling
			FROM dbo.eRollTran
			WHERE wTranNo = @sRollTranTranNo

			SELECT @sRollTranSection = MAX(wSection) 
			FROM dbo.eRollTranDtlSection
			WHERE wTranNo = @sRollTranTranNo
			GROUP BY wTranNo

			SET @sSpParam = '@pRolling='''+ CONVERT(VARCHAR(50), @sRolling) + '''' +
							',@pRollTranTranNo=''' +  @sRollTranTranNo + '''' +
							',@pRollTranSection=''' + CONVERT(VARCHAR(3), @sRollTranSection) + '''' +				
							',@pUpdBy=''' + CONVERT(VARCHAR(20), @sUpdBy) + '''' +
							',@pMainCompNo=''' + CONVERT(VARCHAR(5), ISNULL(@pMainCompNo,'')) + '''' +
							',@pTestMode=''' + CONVERT(VARCHAR(1), 0) + '''' +
							',@pNonceToken=''' + ISNULL(@pNonceToken, '') + '''' +
							', @pErrCode=@pErrCode OUTPUT' + 
							', @pErrMsg=@pErrMsg OUTPUT' 

			EXEC spa.GetRowId @pMainCompNo, 'eQueProcs', @sRowID OUTPUT

	

			INSERT INTO dbo.eQueProcs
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
			(   @sRowID,             -- RowID - bigint
			    @pMainCompNo,             -- wCompNo - int
			    'UPDATEPITTRANROLLACTION',            -- wProcsType - varchar(50)
			    'SUNERP.spa.UpdatePitTranRollAction',            -- wSpName - varchar(50)
			    @sSpParam,           -- wSpParam - nvarchar(max)
			    'O',            -- wStatus - varchar(1)
			    SYSDATETIME(), -- wCrtDt - datetime2(7)
			    @sUpdBy,             -- wCrtBy - bigint
			    SYSDATETIME(), -- wUpdDt - datetime2(7)
			    @sUpdBy,             -- wUpdBy - bigint
			    N'',           -- wResponse - nvarchar(max)
			    5              -- wPriority - int
			    )
		
			END
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN			
        	COMMIT
		END

		------------------------
		-- set sqlDependency Notice
		IF (@sRollTranTranNo IS NOT NULL)
		BEGIN
			DECLARE @sRollTranRID_Notice BIGINT
            SET @sRollTranRID_Notice = CAST(@sRollTranTranNo AS BIGINT)
			EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
		END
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
		--SELECT @pErrMsg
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
	IF OBJECT_ID('tempdb..#tmpSMSQueProcs') IS NOT NULL
	DROP TABLE #tmpSMSQueProcs;
	

	
END









GO
