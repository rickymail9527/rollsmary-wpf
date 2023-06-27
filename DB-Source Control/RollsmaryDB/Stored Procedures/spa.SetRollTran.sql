SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****152- eRollTran ****/
	CREATE PROCEDURE [spa].[SetRollTran]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eRollTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

			@dXmlRowId BIGINT,
			@dAgentLineGrp AS nvarchar(10),
			@dAgentCodeIn AS varchar(14),
			@vXML					XML,
			
			@sAgentCodeIn VARCHAR(14),
			@sTranNo VARCHAR(14);

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		
		DECLARE @sPrevRollStatus TABLE (
	    	RowID		BIGINT,
			wOldStatus	CHAR(1),
			wNewStatus	CHAR(1),
			wRowNum		BIGINT,
			wTranNo		VARCHAR(14),
			wAgentCodeIn VARCHAR(14),
			wIsCheckOutSettle CHAR(1)
	    )

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  eRollTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetRollTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wTranNo varchar(14),wDate date,
	                    wShift char(1),wInDateTime datetime2(7),wOutDateTime datetime2(7),wCounter varchar(2),wRollCount varchar(2),
	                    wChipCode varchar(10),wAgentCodeIn varchar(14),wCurrCode varchar(3),wCardCode nvarchar(5),wRolling numeric(22, 4),
	                    wRollingKey numeric(22, 4),wCustWinLoss numeric(22, 4),wStatus char(1),wStatus_Place char(1),wStatus_SMS char(1),
	                    wPeriodCodeIn varchar(14),wUpdBy bigint,wUpdDt datetime2(7),wAgentStaffName nvarchar(50),wSettleInstantTranNo varchar(14),
	                    wIsOperateTran char(1),wIsGrpFirst char(1),wIsCageFirst char(1),wFxRate numeric(12, 6),wIsPotentialAgent char(1),
	                    wPotentialFollowUpBy bigint,wPotentialFollowUpDt datetime2(7),wTableType varchar(10),wRefNoOperate varchar(200),wRefNoForeign varchar(200),
	                    wRefNoBPlay varchar(200),wShowType varchar(3),wTelbSessionID BIGINT,wCustType char(1),wPlayType varchar(10),
						wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4), wGuid VARCHAR(30), wIsSkipNation CHAR(1), wSettleCurrCode VARCHAR(3),
						wProgramCentreRID BIGINT, wIsCheckOutSettle CHAR(1), wIsHiddenPlay CHAR(1)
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
				UPDATE #sDataSet_SetRollTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetRollTran SET RowID = @sRowID,wTranNo = CAST(@sRowID AS VARCHAR(14)) WHERE wRowNum = @sRuningIndex

					--改為場面入場
					---- OP#44245, [Mary] 加入連續3場現金下水Marker - 發送提示SMS給MD/VIP跟進助理 & 跟進組別
					--IF EXISTS (SELECT 1 FROM #sDataSet_SetRollTran AS sdssrt WHERE sdssrt.wRowNum = @sRuningIndex AND ISNULL(sdssrt.wSettleInstantTranNo, '') = '')
					--BEGIN
					--	SELECT @sAgentCodeIn = sdssrt.wAgentCodeIn, @sTranNo = sdssrt.wTranNo
					--	FROM #sDataSet_SetRollTran AS sdssrt 
					--	WHERE sdssrt.wRowNum = @sRuningIndex;

					--    EXEC spa.SetQueProcsSMSQuickIOUNotice @pAgentCodeIn = @sAgentCodeIn,
					--                                          @pRollTranNo = @sTranNo
					--END;

	                SET @sRuningIndex = @sRuningIndex + 1;					
				END

				-- MAIN Logic here, example here is inserting dataset to eRollTran
				INSERT INTO 
					[dbo].[eRollTran] WITH (ROWLOCK)(RowID,wCompNo,wCageCodeIn,wTranNo,wDate,
	                    wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,
	                    wChipCode,wAgentCodeIn,wCurrCode,wCardCode,wRolling,
	                    wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,
	                    wPeriodCodeIn,wUpdBy,wUpdDt,wAgentStaffName,wSettleInstantTranNo,
	                    wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,
	                    wPotentialFollowUpBy,wPotentialFollowUpDt,wTableType,wRefNoOperate,wRefNoForeign,
	                    wRefNoBPlay,wShowType,wTelbSessionID,wCustType,wPlayType,
						wTableCheckOutAmt,wTips,wWinLoss, wGuid, wIsSkipNation, wSettleCurrCode,
						wProgramCentreRID,wIsCheckOutSettle,wIsHiddenPlay
						) 
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eRollTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wTranNo,wDate,
	                    wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,
	                    wChipCode,wAgentCodeIn,wCurrCode,wCardCode,wRolling,
	                    wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,
	                    wPeriodCodeIn,wUpdBy,wUpdDt,wAgentStaffName,wSettleInstantTranNo,
	                    wIsOperateTran,wIsGrpFirst,wIsCageFirst,wFxRate,wIsPotentialAgent,
	                    wPotentialFollowUpBy,wPotentialFollowUpDt,wTableType,ISNULL(wRefNoOperate, ''), ISNULL(wRefNoForeign, ''),
	                    ISNULL(wRefNoBPlay,''),wShowType,wTelbSessionID,wCustType,wPlayType,ISNULL(wTableCheckOutAmt,0),ISNULL(wTips,0),ISNULL(wWinLoss,0), ISNULL(wGuid, ''), wIsSkipNation, ISNULL(wSettleCurrCode,wCurrCode),
						wProgramCentreRID,ISNULL(wIsCheckOutSettle,'N'), ISNULL(wIsHiddenPlay,'N')
				FROM
					#sDataSet_SetRollTran
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
				-- Checking change Status for Leaving
				insert into @sPrevRollStatus (RowID, wOldStatus, wRowNum, wNewStatus, wTranNo, wAgentCodeIn, wIsCheckOutSettle)
				Select 
					ct.RowID, ct.wStatus, tmp.wRowNum, tmp.wStatus, ct.wTranNo, ct.wAgentCodeIn, ct.wIsCheckOutSettle
				FROM
	            	[dbo].[eRollTran] ct 
				INNER JOIN
	            	#sDataSet_SetRollTran tmp ON ct.RowID = tmp.RowID
				-------------------------------------------------------------------
				--OP#44565 及時碼借貸單 提醒訊息 離場提示
				IF EXISTS (SELECT 1 FROM @sPrevRollStatus ps 
				INNER JOIN sunerp.dbo.SMSPending sp 
				ON sp.SMSType = 'QUICK_IOU_NOTICE'
				AND sp.DisplayType = 'QUICK_IOU_NOTICE_CHECKOUT'
				AND sp.TableName = 'eRollTran'
				AND ps.wTranNo = sp.RefNo
				WHERE ps.wOldStatus != ps.wNewStatus 
				AND sp.RecStatus = 'O'
				AND ps.wNewStatus = 'C'
				AND ps.wIsCheckOutSettle = 'N')
				BEGIN
					;WITH cteRoll AS (
						SELECT DISTINCT ps.wTranNo, ps.wAgentCodeIn 
						FROM @sPrevRollStatus ps 
						INNER JOIN sunerp.dbo.SMSPending sp 
						ON sp.SMSType = 'QUICK_IOU_NOTICE'
						AND sp.DisplayType = 'QUICK_IOU_NOTICE_CHECKOUT'
						AND sp.TableName = 'eRollTran'
						AND ps.wTranNo = sp.RefNo
						WHERE ps.wOldStatus != ps.wNewStatus 
						AND sp.RecStatus = 'O'
						AND ps.wNewStatus = 'C'
						AND ps.wIsCheckOutSettle = 'N'
					)

					SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY wTranNo),
						   cr.wTranNo,
                           cr.wAgentCodeIn 
					INTO #sQUICK_IOU_NOTICE                           
					FROM cteRoll cr

					DECLARE @sQuickIdx INT = 1, @sQuickCnt INT = 0,
					@sQuickAgentCodeIn VARCHAR(14), @sQuickTranNo VARCHAR(14)

					SELECT @sQuickCnt = COUNT(1) FROM #sQUICK_IOU_NOTICE
					WHILE @sQuickIdx <= @sQuickCnt
					BEGIN
						SELECT @sQuickTranNo = wTranNo ,@sQuickAgentCodeIn = wAgentCodeIn 
						FROM #sQUICK_IOU_NOTICE WHERE wRowNum = @sQuickIdx
						
						EXEC spa.SetQueProcsSMSQuickIOUNotice @pAgentCodeIn = @sQuickAgentCodeIn,
					                    @pRollTranNo = @sQuickTranNo,
										@pPitTranRID = 0
										

						-- Set Status
						DECLARE @sJsonSMSPendingRequest NVARCHAR(MAX)
						SET @sJsonSMSPendingRequest =
						(
							SELECT sp.RowID,
                                   sp.SMSType,
                                   sp.DisplayType,
                                   sp.DBName,
                                   sp.TableName,
                                   sp.ColName,
                                   sp.RefRID,
                                   sp.RefNo,
                                   'C' AS RecStatus,
                                   sp.CrtTimestamp,
                                   dbo.fnUTC8Now() AS SendDateTime,
                                   dbo.fnUTC8Now() AS UpdDT,
								   'U' AS RecordState 
								   FROM SUNERP.dbo.SMSPending sp
								   WHERE sp.SMSType = 'QUICK_IOU_NOTICE'
									AND sp.DisplayType = 'QUICK_IOU_NOTICE_CHECKOUT'
									AND sp.TableName = 'eRollTran'
									AND sp.RefNo = @sQuickTranNo
									AND sp.RecStatus = 'O'

							FOR JSON PATH
						);

						EXEC SUNERP.spa.SetSMSPending @pBaseJson = null,             -- nvarchar(max)
											   @pJson = @sJsonSMSPendingRequest,                 -- nvarchar(max)
											   @pMainCompNo = 0,             -- int
											   @pReturnResultSet = 'N',       -- char(1)
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
									  
						IF (@pErrCode > 0)
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;

						SET @sQuickIdx = @sQuickIdx + 1
					END
				END

				-------------------------------------------------------------------

				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eRollTran','','N','N','Y','tmp') to get below string
					wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wTranNo = tmp.wTranNo,wDate = tmp.wDate,wShift = tmp.wShift,
					wInDateTime = tmp.wInDateTime,wOutDateTime = tmp.wOutDateTime,wCounter = tmp.wCounter,wRollCount = tmp.wRollCount,wChipCode = tmp.wChipCode,
					wAgentCodeIn = tmp.wAgentCodeIn,wCurrCode = tmp.wCurrCode,wCardCode = tmp.wCardCode,wRolling = tmp.wRolling,wRollingKey = tmp.wRollingKey,
					wCustWinLoss = tmp.wCustWinLoss,wStatus = tmp.wStatus,wStatus_Place = tmp.wStatus_Place,wStatus_SMS = tmp.wStatus_SMS,wPeriodCodeIn = tmp.wPeriodCodeIn,
					wUpdBy = tmp.wUpdBy,wUpdDt = dbo.fnUTC8Now(),wAgentStaffName = tmp.wAgentStaffName,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wIsOperateTran = tmp.wIsOperateTran,
					wIsGrpFirst = tmp.wIsGrpFirst,wIsCageFirst = tmp.wIsCageFirst,wFxRate = tmp.wFxRate,wIsPotentialAgent = tmp.wIsPotentialAgent,wPotentialFollowUpBy = tmp.wPotentialFollowUpBy,
					wPotentialFollowUpDt = tmp.wPotentialFollowUpDt,wTableType = tmp.wTableType,wRefNoOperate = tmp.wRefNoOperate,wRefNoForeign = tmp.wRefNoForeign,wRefNoBPlay = tmp.wRefNoBPlay,
					wShowType = tmp.wShowType,wTelbSessionID = tmp.wTelbSessionID,wCustType = tmp.wCustType,wPlayType = tmp.wPlayType, 
					wTableCheckOutAmt = tmp.wTableCheckOutAmt,wTips = tmp.wTips,wWinLoss = tmp.wWinLoss, wGuid = ISNULL(tmp.wGuid,ct.wGuid), wIsSkipNation = tmp.wIsSkipNation,
					wSettleCurrCode = ISNULL(tmp.wSettleCurrCode, ct.wSettleCurrCode), wIsHiddenPlay = ISNULL(tmp.wIsHiddenPlay, ct.wIsHiddenPlay)
					--,wProgramCentreRID = tmp.wProgramCentreRID
	            FROM
	            	[dbo].[eRollTran] ct WITH (ROWLOCK, INDEX(PK_eRollTran))
	            INNER JOIN
	            	#sDataSet_SetRollTran tmp ON ct.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eRollTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetRollTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);

	        END

			-- SYNC data for other line group ---------------------------------------------------------------------------------------
            IF @pActionType IN('I','U') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollTran
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				WHILE @sRuningIndex <= @sRecCount BEGIN
				    SET @dSyncUrl = NULL;
					SELECT @dAgentCodeIn = wAgentCodeIn, @dXmlRowId=RowID FROM #sDataSet_SetRollTran WHERE wRowNum=@sRuningIndex;
					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					IF ISNULL(@dAgentLineGrp, '') = '' 
					BEGIN
	        			SET @dAgentLineGrp = '';
					END

					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
					IF @dSyncUrl IS NOT NULL
						BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'eRollTran'			AS pTableName,
									@dXmlRowId			AS pRowId,
									@pActionType		AS pActionType,
									@dAgentLineGrp		AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))
						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
					END
					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END
			-- END SYNC data for other line group -----------------------------------------------------------------------------------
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
				--set @pErrCode =0
				--set @pErrMsg =''				
				--set @dCRMLicKey  =null
				--SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
				--SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
				
				--IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
				--BEGIN					
				--	SET @dSync_Url = @dSyncCRMUrl + '/api/updateCheckinCheckout'+'?key='+@dCRMLicKey	
				--	SET @dApiName = @dApiName + 'Rolling'
				--	SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetRollTran
				--	SET @sRuningIndex=1;					
				--	WHILE @sRuningIndex <= @sRecCount BEGIN
				--			SET @dDataXml=NULL
				--			if @pActionType='I' 
				--			begin
				--				SELECT @dSyncAgentCodeIn = wAgentCodeIn, @dXmlRowId=RowID FROM #sDataSet_SetRollTran WHERE wRowNum=@sRuningIndex;
								
				--				-- Get Share Holder ID
				--				select  
				--					@dShareHolderId=al.wLvlAgentCodeIn
				--				from 
				--					mAgentLevel al with (nolock)
				--				inner join
				--					eCreditTran ct with (nolock) on ct.wAgentCodeIn=al.wLvlAgentCodeIn
				--				where 
				--					(ct.wCapitalAmt > 0 OR ct.wForeignCapitalAmt > 0)
				--					and ct.wStatus='O'		
				--					and al.wAgentLevel=3
				--					and al.wExpireYearMth=''
				--					and al.wAgentCodeIn=@dSyncAgentCodeIn

				--				SET @dDataXml = (Select Top 1
				--									cast(e.RowID as varchar(14)) as RollexId,
				--									'in' as 'Action',												
				--									e.wAgentCodeIn as AgentId,
				--									@dShareHolderId as ShareholderId,
				--									convert(varchar(19), e.wInDateTime, 120) as ActionDatetime,
				--									e.wCompNo as CompNo,												
				--									e.wRolling as CheckinAmount,
				--									e.wCurrCode as Currency
				--								FROM #sDataSet_SetRollTran e
				--									where RowID=@dXmlRowId FOR XML PATH ('erolltran')
				--								)
				--			end							
				--			if (@dDataXml is not null)
				--			begin
				--				SET @dDataStr= dbo.fn_XmlToJson(@dDataXml)						
				--				EXEC [spa].[WriteApiLog] 
				--					@pCompNo = @pMainCompNo,
				--					@pApiName = @dApiName,
				--					@pQueryStr = @dSync_Url,
				--					@pPostData = @dDataStr,
				--					@pTranType = 'O',
				--					@pSrc = 'MARY',
				--					@pResponse = '',
				--					@pFailCnt = 0,
				--					@pReferRID = @dXmlRowId,
				--					@pStatus = 'O',
				--					@pActionDt = NULL,
				--					@pType = 'SYNC',
				--					@pRtnCode = @pErrCode OUTPUT,
				--					@pErrMsg = @pErrMsg OUTPUT					
				--			end
				--		SET @sRuningIndex = @sRuningIndex + 1;
				--	END					
				--END
			---------------
			
			-- Agent 入面LABEL - CF_HADROLLING -- 用於免審批限額
			IF @pActionType = 'I'
			BEGIN
				IF (SELECT COUNT(1)
				FROM #sDataSet_SetRollTran ds
				LEFT JOIN dbo.mAgentIdentity mai 
				ON mai.wAgentCodeIn = ds.wAgentCodeIn
				AND mai.wType = 'CF_HADROLLING'
				WHERE mai.RowID IS NULL) > 0
				BEGIN

					DECLARE @sAgentIdentityXML NVARCHAR(max)
					SET @sAgentIdentityXML = 
					(SELECT ds.wAgentCodeIn,
						0 AS wDeptRid,
						'CF_HADROLLING' AS wType,
						'Y' AS wValue,
						GETDATE() AS wCurDateTime,
						1000000000 AS wUpdBy,
						GETDATE() AS wUpdDt,
						'' AS wRemark,
						NULL AS wAithBy,
						'I' AS RecordState
						FROM #sDataSet_SetRollTran ds 
						LEFT JOIN dbo.mAgentIdentity mai
						ON mai.wAgentCodeIn = ds.wAgentCodeIn
						AND mai.wType = 'CF_HADROLLING'
						WHERE mai.RowID IS NULL
					FOR XML RAW('Record'), ROOT('DataSet'))

					DECLARE @pmiErrCode INT,
					        @pmiErrMsg NVARCHAR(200);
					EXEC spa.SetAgentIdentity @pXML = @sAgentIdentityXML,                 -- xml
					                          @pMainCompNo = @pMainCompNo,             -- int
					                          @pIsReturnRowID = 'N',         -- char(1)
					                          @pNonceToken = '',            -- varchar(64)
					                          @pErrCode = @pmiErrCode OUTPUT, -- int
					                          @pErrMsg = @pmiErrMsg OUTPUT;    -- nvarchar(200)
				END; 
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END

			SELECT
				@pRtnRowID = RowID
			FROM
        		#sDataSet_SetRollTran
			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetRollTran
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


		IF OBJECT_ID('tempdb..#sQUICK_IOU_NOTICE') IS NOT NULL
            DROP TABLE #sQUICK_IOU_NOTICE;
	END

GO
