SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROC [apiSet].[SUN_SetAgentProfileConditionSet]
(
   /*
	 API>SC 1.1.8 Set Agent Profile Condition Set  下線戶口條件設定
	 2019-06-20 Fix bug ,不成功拋異常
	 2019-06-27 加Check,股東才可以進行APP設定
	 2019-07-01 10:30 更改寫Log的方式  ***s***
	 2019-07-09 10:00 同步下線推廣信息設定到RollsMary
	 2019-07-10 加上UpdDataSource
	 2019-07-11 Credit批額統一處理, 這個SP加上CreditAction: NONE  ***s***
	 2019-07-11 同步信息設定到RollsMary，移到SetProcessAgentProfileConditionSet
	 2019-08-16 18:55:00 R#61423,OP#32467，股東下線設定 - 個人設天期 SMS
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX),     
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/*
	 DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[SUN_SetAgentProfileConditionSet]
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-21 11:33:23.46"
	    }',
		N'{
			"AgentCodeIn": "1000010180",
			"MarkerReturnDay": 0,
			"IsMappingAssistantContact": "Y",
			"IsReceiveCashCheckInSMS": "N",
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
        INTO    #sDataSet_SUN_SetAgentProfileConditionSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, AgentCodeIn VARCHAR(14), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7));    
		             
        BEGIN TRY
			                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF(SELECT COUNT(*) FROM #sDataSet_SUN_SetAgentProfileConditionSet) = 0
			BEGIN
				SET  @pErrCode = 1000;
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
				RAISERROR(@pErrMsg,16,1);
			END  

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1  FROM #sDataSet_SUN_SetAgentProfileConditionSet ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END

			IF [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet]((SELECT AgentCodeIn FROM #sDataSet_SUN_SetAgentProfileConditionSet),'N') ='N' BEGIN
			    SET  @pErrCode = 1000;
				SET  @pErrMsg = N'該戶口沒有開啟APP設定';
				RAISERROR(@pErrMsg,16,1);
			END

        	DECLARE @sProcessJson NVARCHAR(MAX);
				
            SELECT @sProcessJson =  (SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, ProfileTranType = ISNULL(ap.ProfileTranType, 'D'), IsDefaultSetting = ISNULL(ap.IsDefaultSetting, 'N'), 
					IsBeforeMarkerNotify=ISNULL(ap.IsBeforeMarkerNotify, 'N'), 
					IsHoldCredit=ISNULL(ap.IsHoldCredit, 'N'), tem.MarkerReturnDay, tem.IsMappingAssistantContact, IsChipIOrCashNotify=ISNULL(ap.IsChipIOrCashNotify, 'N'), tem.IsReceiveCashCheckInSMS, 
					tem.IsReceivePromoSMS, RecStatus = 'A', UpdBy = 0, tem.UpdDT, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
			FROM #sDataSet_SUN_SetAgentProfileConditionSet tem
			LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType='D' AND ap.RecStatus = 'A' 
		    FOR JSON PATH);

			--2019-07-10 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_CONDITION_SET',
							IsUpdFromAPPS = 'Y'
						FOR JSON PATH
				) ; 

			EXEC [spa].[SetProcessAgentProfileConditionSet] @pBaseJson,@sProcessJson, 10 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			IF @pErrCode <> 0 BEGIN
				RAISERROR(@pErrMsg,16,1);
			END


			----如果SMS設定和查數易不同，同時更新查數易
			--DECLARE @sProcessXML XML;
			--IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SetAgentProfileConditionSet ds LEFT JOIN RollsMary.dbo.mAgentExt ae ON ds.AgentCodeIn = ae.wAgentCodeIn WHERE ds.IsReceiveCashCheckInSMS <> ae.wRollSMSUnderAgent) BEGIN
			--   SELECT @sProcessXML = (SELECT wAgentCodeIn, wOutsideCreditRemark, wIntroducerCredit, wStopM, wStopMRecoverCount, wStopSettleTran, wCreditBlackList, wLastSettleDt, wLastOverdueSettleDt, wExpCreditAmt, wStopExp, 
			--          wExpAutoPay, wMarketLevelType, wAccAppFormData, wAccAppFormSignRID, wSmallAmount, wRollSMSUnderAgent = ds.IsReceiveCashCheckInSMS, wDownloadSunCityApp, wSubscribeSunCity, wIntroSunChat, wDoNotDistrubList, wCardValidFrom, wFirstChoiceMessage, 
			--		  wMembershipClubRemark, wInternalUse, wPlaceOfIssue, wBindingSunAppTel, wUpdBy, wUpdDt, wIsSupremacy, wStoreOutPeriodLimit, wStoreOutPeriodLimitAmt, wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt, wIsManualAgentType, 
			--		  wIsPatron, wIsMDCount, wMDAdjust, wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList, wAgentTypeRemark, wExtGrpProfitRate, wIsExtGrp, wLabelCashSecretPlay, wLabelCreditSecretPlay, wLabelIsFreeMargin, wIsFamous, 
			--		  wSunAppTransferLimit, wIsSpecApprovedCredit, wProvinceCode, wCityCode, wCountyCode, wStreetCode, wIsCompRelate, wAgentCodeIn_CompRelate, wStatusRecoverCount, wFollowByUsrID, wAuRemark, wAuRemarkValue, wIsSpecialCreateAcct, 
			--		  wSpecialCreateDept, wSpecialCreateContent, wIsSpecialCreateQualified, wOtherLineGrpStoreNegative, wOtherLineGrpStoreNegativeAmt, wPokerNickName, wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic, wExcludePokerComm
			--		  FROM RollsMary.dbo.mAgentExt ae 
			--		  LEFT JOIN #sDataSet_SUN_SetAgentProfileConditionSet ds ON ds.AgentCodeIn = ae.wAgentCodeIn 
			--		  WHERE ds.IsReceiveCashCheckInSMS <> ae.wRollSMSUnderAgent
			--		  FOR XML RAW('Record'),ROOT('DataSet'))
   --             EXEC RollsMary.[spa].[SetAgentExt] @sProcessXML,'U',0,@pReturnResultSet,'',@pErrCode OUTPUT, @pErrMsg OUTPUT

			--	IF @pErrCode <> 0 BEGIN
			--	   RAISERROR(@pErrMsg,16,1);
			--	END
			--END

			----2019-07-09 同步下線推廣信息設定到RollsMary
			--DECLARE @sAgentCodeIn VARCHAR(14) = (SELECT AgentCodeIn FROM #sDataSet_SUN_SetAgentProfileConditionSet);
			--;WITH cteDownSet AS (
			--	SELECT ma.wAgentCodeIn, ISNULL(aplvl.IsReceivePromoSMS,'N') AS IsReceivePromoSMS
			--	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			--	LEFT JOIN dbo.AgentProfileConditionSet ap WITH(NOLOCK)
			--				ON ap.AgentCodeIn = ma.wAgentCodeIn
			--				AND ap.RecStatus = 'A'
			--				AND ap.ProfileTranType = 'I'
			--				AND ap.IsDefaultSetting = 'N'
			--	LEFT JOIN dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
			--				ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
			--				AND aplvl.RecStatus = 'A'
			--				AND aplvl.ProfileTranType = 'D'
			--	WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn
			--		AND ma.wType = 'AGENT'
			--		AND ma.wStatus IN ('A','I')
			--		AND ma.wIsShareGrp = ''
			--		AND ap.RowID IS NULL
			--),cteSMSGroupSet AS (
			--   SELECT us.RowID, us.wSMSGrp, us.wAgentCodeIn, us.wCustomerRid, us.wOutputType , us.wStatus 
			--   FROM [RollsMary].dbo.eUsrSMSGroupSet us 
			--   WHERE us.wSMSGrp = 'SMS_GRP_PROMO' AND us.wOutputType IN ('APP_UO','SMS_UO') 
			--)
			--SELECT ss.RowID, ss.wSMSGrp, ss.wAgentCodeIn, ss.wCustomerRid, ss.wOutputType , wStatus = CASE WHEN ds.IsReceivePromoSMS = 'Y' THEN 'A' ELSE 'T' END
			--INTO #temSMSGroupSet
			--FROM cteDownSet ds 
			--INNER JOIN cteSMSGroupSet ss ON ds.wAgentCodeIn = ss.wAgentCodeIn
			--WHERE ds.IsReceivePromoSMS <> (CASE WHEN ss.wStatus = 'A' THEN 'Y' ELSE 'N' END)

			--IF EXISTS(SELECT 1 FROM #temSMSGroupSet) BEGIN
			--	   SET @sProcessXml  = (
			--	     SELECT ts.*,RecordState = 'U'  
			--		 FROM #temSMSGroupSet ts 
			--		 FOR XML RAW('Record'),ROOT('DataSet')
			--	)
			--	EXEC [RollsMary].spa.SetUsrSMSGroupSet @sProcessXml,0,NULL,@pErrCode OUTPUT,@pErrMsg OUTPUT, 'N'
			--	IF @pErrCode > 0 BEGIN
			--		RAISERROR (@pErrMsg, 16, 1);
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

		IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileConditionSet') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileConditionSet;
		IF OBJECT_ID('tempdb..#temSMSGroupSet') IS NOT NULL
            DROP TABLE #temSMSGroupSet;
END

GO
