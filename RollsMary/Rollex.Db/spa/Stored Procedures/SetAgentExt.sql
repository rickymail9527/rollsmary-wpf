/****1- mAgentBal(
        RowID bigint IDENTITY(1,1) NOT NULL, ****/
CREATE PROCEDURE [spa].[SetAgentExt]
	(
	  @pXML XML,
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
			@sThisTableName VARCHAR(50) = 'mAgentExt', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT,
			@sAgentExtNewXML XML,  --TranLog
			@sAgentExtOrgXML XML;
	        
		DECLARE	@sReturnRowID TABLE
			(
			  wAgentCodeIn VARCHAR(14)
			);
	        
		--For VS DBML/EDMX
		--SELECT * FROM @sReturnRowID; RETURN;

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  mAgentExt
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ),
			*
		INTO
			#sDataSet_SetAgentExt
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wAgentCodeIn VARCHAR(14), wOutsideCreditRemark NVARCHAR(100), wIntroducerCredit NVARCHAR(20), wUpdBy BIGINT, wUpdDt DATETIME2, 
            wStopM CHAR(1), wStopSettleTran CHAR(1),wCreditBlackList CHAR(1), wExpCreditAmt NUMERIC(18, 4), wStopExp CHAR(1), wExpAutoPay CHAR(1), wMarketLevelType VARCHAR(20), wSmallAmount CHAR(1),
			wRollSMSUnderAgent CHAR(1), wDownloadSunCityApp CHAR(1), wSubscribeSunCity CHAR(1), wIntroSunChat CHAR(1), wDoNotDistrubList CHAR(1), wCardValidFrom DATETIME2, 
			wFirstChoiceMessage VARCHAR(36), wMembershipClubRemark NVARCHAR(300), wInternalUse CHAR(1), wPlaceOfIssue VARCHAR(3), wBindingSunAppTel NVARCHAR(300), wIsSupremacy CHAR(1),
            wStoreOutPeriodLimit CHAR(1), wStoreOutPeriodLimitAmt NUMERIC(18, 4), wStoreOutOneTimeLimit CHAR(1), wStoreOutOneTimeLimitAmt NUMERIC(18, 4), wIsManualAgentType CHAR(1), wIsPatron CHAR(1),
			wIsMDCount CHAR(1), wMDAdjust NUMERIC(12,6), wIsNewsSubscripted char(1), wIsIntroSunChat char(1), wIsOnDontDisturbList char(1), wAgentTypeRemark nvarchar(500),
			wExtGrpProfitRate NUMERIC(12,6), wIsExtGrp CHAR(1), wLabelCashSecretPlay CHAR(1), wLabelCreditSecretPlay CHAR(1),wLabelIsFreeMargin CHAR(1)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		DECLARE @sUpdToManualAgentType char(1), @sUpdAgentTypeRemark char(1)

		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
  		 
	        
			IF @pActionType = 'I'
				BEGIN        
				
				-- MAIN Logic here, example here is inserting dataset to mAgentExt
					INSERT	INTO [dbo].[mAgentExt]
							( wAgentCodeIn,
							  wOutsideCreditRemark,
							  wIntroducerCredit,
							  wUpdBy,
							  wUpdDt,
							  wStopM,
							  wStopSettleTran,
							  wCreditBlackList,
							  wExpCreditAmt,
							  wStopExp,
							  wExpAutoPay,
							  wMarketLevelType,
							  wSmallAmount,
							  wRollSMSUnderAgent,
							  wDownloadSunCityApp,
							  wSubscribeSunCity,
							  wIntroSunChat,
							  wDoNotDistrubList,
							  wCardValidFrom,
							  wFirstChoiceMessage,
							  wMembershipClubRemark,
							  wInternalUse,
							  wPlaceOfIssue,
							  wBindingSunAppTel,
							  wIsSupremacy,
                              wStoreOutPeriodLimit,
							  wStoreOutPeriodLimitAmt,
                              wStoreOutOneTimeLimit,
							  wStoreOutOneTimeLimitAmt,
							  wIsManualAgentType,
							  wIsPatron,
							  wIsMDCount,
							  wMDAdjust,
							  wIsNewsSubscripted,
							  wIsIntroSunChat,
							  wIsOnDontDisturbList,
							  wAgentTypeRemark,
							  wExtGrpProfitRate,
							  wIsExtGrp,
							  wLabelCashSecretPlay,
							  wLabelCreditSecretPlay,
							  wLabelIsFreeMargin)
							SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','N','') to get below string
								wAgentCodeIn,
								wOutsideCreditRemark,
								wIntroducerCredit,
								wUpdBy,
								wUpdDt,
								ISNULL(wStopM, 'N'),
								ISNULL(wStopSettleTran, 'N'),
								ISNULL(wCreditBlackList, 'N'),
								ISNULL(wExpCreditAmt, 0),
								ISNULL(wStopExp, 'N'),
								ISNULL(wExpAutoPay, 'N'),
								ISNULL(wMarketLevelType, 'EMPTY'),
								ISNULL(wSmallAmount, 'N'),
								ISNULL(wRollSMSUnderAgent, 'N'),
								ISNULL(wDownloadSunCityApp, 'N'),
								ISNULL(wSubscribeSunCity, 'N'),
								ISNULL(wIntroSunChat, 'N'),
								ISNULL(wDoNotDistrubList, 'N'),
								wCardValidFrom,
								ISNULL(wFirstChoiceMessage, ''),
								ISNULL(wMembershipClubRemark, ''),
								ISNULL(wInternalUse, 'N'),
								ISNULL(wPlaceOfIssue, ''),
								ISNULL(wBindingSunAppTel, ''),
								ISNULL(wIsSupremacy, 'N'),
                                ISNULL(wStoreOutPeriodLimit, 'N'),
								ISNULL(wStoreOutPeriodLimitAmt, 0),
                                ISNULL(wStoreOutOneTimeLimit, 'N'),
								ISNULL(wStoreOutOneTimeLimitAmt, 0),
								ISNULL(wIsManualAgentType,''),
								ISNULL(wIsPatron,''),
								ISNULL(wIsMDCount, 'N'),
								ISNULL(wMDAdjust, 100),
								ISNULL(wIsNewsSubscripted,'N'),
								ISNULL(wIsIntroSunChat, 'N'),
								ISNULL(wIsOnDontDisturbList, 'N'),
								ISNULL(wAgentTypeRemark, ''),
								ISNULL(wExtGrpProfitRate, 0),
								ISNULL(wIsExtGrp, 'N'),
								ISNULL(wLabelCashSecretPlay, 'N'),
								ISNULL(wLabelCreditSecretPlay, 'N'),
								ISNULL(wLabelIsFreeMargin, 'N')
							FROM
								#sDataSet_SetAgentExt;
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
						SELECT
							@sAgentExtOrgXML = (
												 SELECT
													a.*
												 FROM
													[dbo].[mAgentExt] a
													INNER JOIN #sDataSet_SetAgentExt tmp
													ON a.wAgentCodeIn = tmp.wAgentCodeIn
											   FOR
												 XML RAW('Record'),
													 ROOT('DataSet')
											   );
						--write log when update
							DECLARE @sTranLogXml XML

							SELECT @sTranLogXml = (SELECT 0 AS RowID, tmp.wUpdDt AS wCurDateTime, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCodeIn, ma.RowID AS wRecRid, 'mAgent_wAgentType' as wDataCode, 
							(CASE WHEN tmp.wIsManualAgentType = 'Y' THEN N'手動修改 ' ELSE N'系統修改 ' END) + 
							N'戶口類型: ' + (CASE WHEN ma.wAgentType = 'GAMBLERS' THEN N'玩家' ELSE N'代理' END) + ISNULL(tmp.wAgentTypeRemark,'') AS wLogDesc, 
							3 as wOperation, '' as wStatus, '' as wRemark, 
							tmp.wUpdBy as wUpdBy, tmp.wUpdDt as wUpdDt, tmp.wUpdBy as wAuthBy
							FROM #sDataSet_SetAgentExt tmp
							INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = tmp.wAgentCodeIn
							INNER JOIN dbo.mAgent ma ON mae.wAgentCodeIn = ma.wAgentCodeIn
							WHERE ISNULL(tmp.wIsManualAgentType,'N') <> isnull(mae.wIsManualAgentType,'N') OR ISNULL(tmp.wAgentTypeRemark,'') <> ISNULL(mae.wAgentTypeRemark,'')
							FOR XML RAW('Record'), ROOT('DataSet'));

							EXEC spa.SetTranLog @sTranLogXml,'I',@pMainCompNo,'',@pErrCode output,@pErrMsg OUTPUT

				--Update wStopMRecoverCount
						UPDATE
							a
						SET	
							wStopMRecoverCount = wStopMRecoverCount + 1
						FROM
							[dbo].[mAgentExt] a
							INNER JOIN #sDataSet_SetAgentExt tmp
							ON a.wAgentCodeIn = tmp.wAgentCodeIn
						WHERE
							tmp.wStopM != a.wStopM
							AND tmp.wStopM = 'N';

	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE
							t
						SET	-- Can use dbo.fnGetAllFieldNameInTable('mAgentBal','','N','N','Y','tmp') to get below string
					-- No need update wAccAppFormData, wAccAppFormSignRID, wQuestionnaireData
							wOutsideCreditRemark = tmp.wOutsideCreditRemark,
							wIntroducerCredit = tmp.wIntroducerCredit,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = tmp.wUpdDt,
							wStopM = tmp.wStopM,
							wStopSettleTran = tmp.wStopSettleTran,
							wCreditBlackList = tmp.wCreditBlackList,
							wExpCreditAmt = ISNULL(tmp.wExpCreditAmt, t.wExpCreditAmt),
							wStopExp = ISNULL(tmp.wStopExp, t.wStopExp),
							wExpAutoPay = ISNULL(tmp.wExpAutoPay, t.wExpAutoPay),
							wMarketLevelType = ISNULL(tmp.wMarketLevelType, t.wMarketLevelType),
							wSmallAmount = ISNULL(tmp.wSmallAmount, 'N'),
							wRollSMSUnderAgent = ISNULL(tmp.wRollSMSUnderAgent, 'N'),
							wDownloadSunCityApp = ISNULL(tmp.wDownloadSunCityApp, 'N'),
							wSubscribeSunCity = ISNULL(tmp.wSubscribeSunCity, 'N'),
							wIntroSunChat = ISNULL(tmp.wIntroSunChat, 'N'),
							wDoNotDistrubList = ISNULL(tmp.wDoNotDistrubList, 'N'),
							wCardValidFrom = tmp.wCardValidFrom,
							wFirstChoiceMessage = ISNULL(tmp.wFirstChoiceMessage, ''),
							wMembershipClubRemark = ISNULL(tmp.wMembershipClubRemark, ''),
							wInternalUse = ISNULL(tmp.wInternalUse, ''),
							wPlaceOfIssue = ISNULL(tmp.wPlaceOfIssue, ''),
							wBindingSunAppTel = ISNULL(tmp.wBindingSunAppTel, ''),
							wIsSupremacy = ISNULL(tmp.wIsSupremacy, 'N'),
                            wStoreOutPeriodLimit = ISNULL(tmp.wStoreOutPeriodLimit, 'N'),
                            wStoreOutPeriodLimitAmt = ISNULL(tmp.wStoreOutPeriodLimitAmt, 0),
                            wStoreOutOneTimeLimit = ISNULL(tmp.wStoreOutOneTimeLimit, 'N'),
							wStoreOutOneTimeLimitAmt = ISNULL(tmp.wStoreOutOneTimeLimitAmt, 0),
							wIsManualAgentType = ISNULL(tmp.wIsManualAgentType,''),
							wIsPatron = ISNULL(tmp.wIsPatron,''),
							wIsMDCount = ISNULL(tmp.wIsMDCount, 'N'),
							wMDAdjust = ISNULL(tmp.wMDAdjust, 100),
							wIsNewsSubscripted = ISNULL(tmp.wIsNewsSubscripted,'N'),
							wIsIntroSunChat = ISNULL(tmp.wIsIntroSunChat, 'N'),
							wIsOnDontDisturbList = ISNULL(tmp.wIsOnDontDisturbList, 'N'),
							wAgentTypeRemark = ISNULL(tmp.wAgentTypeRemark, ''),
							wExtGrpProfitRate = ISNULL(tmp.wExtGrpProfitRate, 0),
							wIsExtGrp = ISNULL(tmp.wIsExtGrp, 'N'),
							wLabelCashSecretPlay = ISNULL(tmp.wLabelCashSecretPlay, 'N'),
							wLabelCreditSecretPlay = ISNULL(tmp.wLabelCreditSecretPlay, 'N'),
							wLabelIsFreeMargin = ISNULL(tmp.wLabelIsFreeMargin, 'N')
						FROM
							[dbo].[mAgentExt] t
							INNER JOIN #sDataSet_SetAgentExt tmp
							ON t.wAgentCodeIn = tmp.wAgentCodeIn;
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN
	        	--DELETE [dbo].[mAgentBal] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetAgentExt);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
							SET @pErrCode = 1;
							RAISERROR ('Deleted operation is not allowed', 16, 1);
						END;

			IF ( @pActionType IN ( 'I', 'U' ) )
				BEGIN
				--TranLog
					SELECT
						@sAgentExtNewXML = (
											 SELECT
												*
											 FROM
												#sDataSet_SetAgentExt
										   FOR
											 XML RAW('Record'),
												 ROOT('DataSet')
										   );

					EXEC [spa].[ProcessTranLog] 'mAgentExt', NULL, @pActionType, @sAgentExtNewXML, @sAgentExtOrgXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				END;
	
			-- Return RowID affected
			SELECT
				wAgentCodeIn = wAgentCodeIn
			FROM
				#sDataSet_SetAgentExt;
	
			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;
			
		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);
	        
			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;
	        
	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
	
		EXEC sp_xml_removedocument @sDocHandle;
	END;