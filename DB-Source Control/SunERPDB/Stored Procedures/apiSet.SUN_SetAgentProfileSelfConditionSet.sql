SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [apiSet].[SUN_SetAgentProfileSelfConditionSet]
(
   /*
	 API>SC 1.1.15  Set AgentProfileSelfConditionSet    下線獨立戶口設置 （本戶口設定 儲存）
	 2019-06-27  加check,股東才可以進行APP設定
	 2019-06-30 22:00 加上Log到SpLog  ***s***
	 2019-07-01 10:30 更改寫Log的方式  ***s***
	 2019-07-08 16:30 修改推廣信息設定同步到RollsMary  ***s***
	 2019-07-10 加上UpdDataSource
	 2019-07-11 Credit批額統一處理, 這個SP加上CreditAction: NONE  ***s***
	 2019-07-11 同步信息設定到RollsMary，移到SetProcessAgentProfileConditionSet
	 2019-07-29 12:13 去掉Credit批額統一處理
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,   
	  @pReturnResultSet CHAR(1) = 'N',  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/* --Example Call SP

	  DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[SUN_SetAgentProfileSelfConditionSet]
		N'{
	    "TestMode": "0",
		"NonceToken": "",
	 	"LastUpdDT": "2019-06-20 11:33:23.46"
	    }',
		N'{
			"RowID": 0,
			"AgentCodeIn": "1000010180",
			"IsDefaultSetting":"N",
			"IsBeforeMarkerNotify": "Y",
			"IsMappingAssistantContact": "Y",
            "IsChipIOrCashNotify": "Y",
			"IsReceiveCashCheckInSMS": "Y",
			"IsReceivePromoSMS": "Y"}'
			,'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileConditionSet', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

     	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_SUNAgentProfileCommSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileCommSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileCommSet ds
		END
		---------- END Base Param------------------------------------

		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY UpdDT ) ,
                *
        INTO    #sDataSet_SetAgentProfileIndeAgentSelfSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, AgentCodeIn VARCHAR(14), IsDefaultSetting  VARCHAR(1),IsBeforeMarkerNotify VARCHAR(1), IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7));    
		        
        BEGIN TRY
			                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF(SELECT COUNT(*) FROM #sDataSet_SetAgentProfileIndeAgentSelfSet) = 0
			BEGIN
				SET  @pErrCode = 1000;
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
				RAISERROR(@pErrMsg,16,1);
			END  

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1  FROM #sDataSet_SetAgentProfileIndeAgentSelfSet ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END

			IF [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet]((SELECT AgentCodeIn FROM #sDataSet_SetAgentProfileIndeAgentSelfSet),'N') ='N' BEGIN
			    SET  @pErrCode = 1000;
				SET  @pErrMsg = N'該戶口沒有開啟APP設定';
				RAISERROR(@pErrMsg,16,1);
			END

        	DECLARE @sProcessJson  NVARCHAR(MAX);
				
            SELECT @sProcessJson =  (SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, ProfileTranType = ISNULL(ap.ProfileTranType, 'I'), tem.IsDefaultSetting , 
					tem.IsBeforeMarkerNotify, IsHoldCredit=ISNULL(ap.IsHoldCredit, 'Y'), MarkerReturnDay = ISNULL(ap.MarkerReturnDay, 0), tem.IsMappingAssistantContact, tem.IsChipIOrCashNotify, 
					tem.IsReceiveCashCheckInSMS, tem.IsReceivePromoSMS, RecStatus = 'A',UpdBy = 0, tem.UpdDT, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
			FROM #sDataSet_SetAgentProfileIndeAgentSelfSet tem
			LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType='I' AND ap.RecStatus = 'A' 
		    FOR JSON PATH);

			--2019-07-10 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_SELF_CONDITIONSET'
						FOR JSON PATH
				) ; 

			EXEC [spa].[SetProcessAgentProfileConditionSet] @pBaseJson,@sProcessJson, 10 , @pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			----如果SMS設定和查數易不同，同時更新查數易
			--DECLARE @sProcessXML XML
			--IF EXISTS(SELECT 1 FROM #sDataSet_SetAgentProfileIndeAgentSelfSet ds LEFT JOIN RollsMary.dbo.mAgentExt ae ON ds.AgentCodeIn = ae.wAgentCodeIn WHERE ds.IsReceiveCashCheckInSMS <> ae.wRollSMSUnderAgent) BEGIN
			--   SELECT @sProcessXML = (SELECT wAgentCodeIn, wOutsideCreditRemark, wIntroducerCredit, wStopM, wStopMRecoverCount, wStopSettleTran, wCreditBlackList, wLastSettleDt, wLastOverdueSettleDt, wExpCreditAmt, wStopExp, 
			--          wExpAutoPay, wMarketLevelType, wAccAppFormData, wAccAppFormSignRID, wSmallAmount, wRollSMSUnderAgent = ds.IsReceiveCashCheckInSMS, wDownloadSunCityApp, wSubscribeSunCity, wIntroSunChat, wDoNotDistrubList, wCardValidFrom, wFirstChoiceMessage, 
			--		  wMembershipClubRemark, wInternalUse, wPlaceOfIssue, wBindingSunAppTel, wUpdBy, wUpdDt, wIsSupremacy, wStoreOutPeriodLimit, wStoreOutPeriodLimitAmt, wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt, wIsManualAgentType, 
			--		  wIsPatron, wIsMDCount, wMDAdjust, wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList, wAgentTypeRemark, wExtGrpProfitRate, wIsExtGrp, wLabelCashSecretPlay, wLabelCreditSecretPlay, wLabelIsFreeMargin, wIsFamous, 
			--		  wSunAppTransferLimit, wIsSpecApprovedCredit, wProvinceCode, wCityCode, wCountyCode, wStreetCode, wIsCompRelate, wAgentCodeIn_CompRelate, wStatusRecoverCount, wFollowByUsrID, wAuRemark, wAuRemarkValue, wIsSpecialCreateAcct, 
			--		  wSpecialCreateDept, wSpecialCreateContent, wIsSpecialCreateQualified, wOtherLineGrpStoreNegative, wOtherLineGrpStoreNegativeAmt, wPokerNickName, wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic, wExcludePokerComm
			--		  FROM RollsMary.dbo.mAgentExt ae 
			--		  LEFT JOIN #sDataSet_SetAgentProfileIndeAgentSelfSet ds ON ds.AgentCodeIn = ae.wAgentCodeIn 
			--		  WHERE ds.IsReceiveCashCheckInSMS <> ae.wRollSMSUnderAgent
			--		  FOR XML RAW('Record'),ROOT('DataSet'))
   --             EXEC RollsMary.[spa].[SetAgentExt] @sProcessXML,'U',0, @pReturnResultSet,'',@pErrCode OUTPUT, @pErrMsg OUTPUT

			--	IF @pErrCode > 0 BEGIN
			--		RAISERROR (@pErrMsg, 16, 1);
			--	END
			--END

			----2019-07-08 接收公司推廣信息設定同步到RollsMary相應設定
			--IF EXISTS(SELECT 1 FROM  #sDataSet_SetAgentProfileIndeAgentSelfSet ap
			--	  	  INNER JOIN [RollsMary].dbo.eUsrSMSGroupSet  us ON ap.AgentCodeIn = us.wAgentCodeIn AND wSMSGrp = 'SMS_GRP_PROMO' AND wOutputType IN ('APP_UO','SMS_UO')
			--		  WHERE ISNULL(ap.IsReceivePromoSMS,'N') <> (CASE WHEN us.wStatus = 'A' THEN 'Y' ELSE 'N' END)) BEGIN
			--	SET @sProcessXml  = (
			--	     SELECT us.RowID, us.wSMSGrp, us.wAgentCodeIn, us.wCustomerRid, us.wOutputType, wStatus = CASE WHEN us.wStatus = 'A' THEN 'T' ELSE 'A' END,RecordState = 'U'  
			--		 FROM [RollsMary].dbo.eUsrSMSGroupSet us 
			--		 INNER JOIN #sDataSet_SetAgentProfileIndeAgentSelfSet ap ON ap.AgentCodeIn = us.wAgentCodeIn
			--		 WHERE  us.wSMSGrp = 'SMS_GRP_PROMO' AND us.wOutputType IN ('APP_UO','SMS_UO')
			--		        AND ISNULL(ap.IsReceivePromoSMS,'N') <> (CASE WHEN us.wStatus = 'A' THEN 'Y' ELSE 'N' END)
			--		 FOR XML RAW('Record'),ROOT('DataSet')
			--	)
			--	EXEC [RollsMary].spa.SetUsrSMSGroupSet @sProcessXml,0,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT, 'N'
			--	IF @pErrCode > 0 BEGIN
			--	    RAISERROR (@pErrMsg, 16, 1);
			--	END
			--END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH

		--------Log Json SP Param  ***s***---------
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------

		IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileIndeAgentSelfSet') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileIndeAgentSelfSet;
END

GO
