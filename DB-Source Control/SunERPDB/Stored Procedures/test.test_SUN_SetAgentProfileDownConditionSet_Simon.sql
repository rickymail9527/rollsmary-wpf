SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [test].[test_SUN_SetAgentProfileDownConditionSet_Simon]
(
   /*
	 API>SUNV2 18.6.3 SetAgentProfileDownConditionSet   下線獨立戶口設置 （下線戶口設定 儲存）
	 2019-06-27  加check,股東才可以進行APP設定
	 2019-06-30  IsReceivePromoSMS  null value = 'N'
	 2019-06-30 22:00 加上Log到SpLog  ***s***
	 2019-07-01 10:30 更改寫Log的方式  ***s***
	 2019-07-07 11:23 修改借貸批額的logic
	 2019-07-08 17:30 修改推廣信息設定同步到RollsMary  ***s***
	 2019-07-10 13:00 移除借貸批額的logic，移到SetProcessAgentProfileConditionSet  ***s***
	 2019-07-10 加上UpdDataSource
	 2019-07-11 Credit批額統一處理, 這個SP加上CreditAction: UPDATE_CREDITAMT  ***s***
	 2019-07-11 同步信息設定到RollsMary，移到SetProcessAgentProfileConditionSet
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,   
	  @pReturnResultSet CHAR(1) = 'N',   
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/*	  
	 DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC  [test].[test_SUN_SetAgentProfileDownConditionSet_Simon]
		N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	    }',
		N' [{
		  "AgentCodeIn": "1000010180",
		  "IsDefaultSetting": "N",
		  "IsBeforeMarkerNotify": "Y",
		  "IsMappingAssistantContact": "Y",
		  "IsChipIOrCashNotify": "Y",
		  "IsReceiveCashCheckInSMS": "Y",
		  "IsReceivePromoSMS": null,
		  "CreditAmt": "100",
		  "IsHoldCredit": "Y",
		  "MarkerReturnDay": "12"
		 }]'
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

		DECLARE
			@sCageYear					VARCHAR(4) = DATEPART(YEAR,@sNow),
			@sCageMonth					VARCHAR(2) = RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
			@sIsCanIncreaseCreditAmt	VARCHAR(1) = 'Y' --本月是否還可以調高金額

		SELECT @sCageYear =  msp.wYear, @sCageMonth= msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND 
			  @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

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
        INTO    #sDataSet_SUN_SetAgentProfileIndeAgentDownSet 
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, AgentCodeIn VARCHAR(14), IsDefaultSetting VARCHAR(1), IsBeforeMarkerNotify VARCHAR(1), CreditAmt DECIMAL(18,4), IsHoldCredit VARCHAR(1), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7));    
		     
		        
        BEGIN TRY
					                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			IF(SELECT COUNT(*) FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet) = 0
			BEGIN
				SET  @pErrCode = 1000;
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
				RAISERROR(@pErrMsg,16,1);
			END  

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END
			
			IF [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet]((SELECT AgentCodeIn FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet),'Y') ='N' BEGIN
			    SET  @pErrCode = 1000;
				SET  @pErrMsg = N'該戶口上線沒有開啟APP設定';
				RAISERROR(@pErrMsg,16,1);
			END

			DECLARE @sProcessJson  NVARCHAR(MAX);
			SELECT @sProcessJson =  (
			        SELECT  RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, ProfileTranType = 'I', tem.IsDefaultSetting , 
						tem.IsBeforeMarkerNotify,
						 CreditAction = 'UPDATE_CREDITAMT',--2019-07-11 改批額
						 CreditActionAmt = tem.CreditAmt,
						 CreditAmt = ISNULL(ap.CreditAmt,0), 
						 CreditAmtTemp = ISNULL(ap.CreditAmtTemp,0), 
						 CreditStatus = ISNULL(ap.CreditStatus,'O'), 
						CurrCode = ISNULL(ap.CurrCode,'HKD'), tem.IsHoldCredit, tem.MarkerReturnDay, tem.IsMappingAssistantContact, tem.IsChipIOrCashNotify, tem.IsReceiveCashCheckInSMS, 
						IsReceivePromoSMS = ISNULL(tem.IsReceivePromoSMS,'N'), RecStatus = 'A',UpdBy = 0, tem.UpdDT, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
					FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet tem
					LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType='I' AND ap.RecStatus = 'A' 
					FOR JSON PATH)
            --2019-07-10 加上UpdDataSource 
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_DOWN_CONDITIONSET'
						FOR JSON PATH
				) ; 
				PRINT(@pBaseJson)
            EXEC [test].[test_SetProcessAgentProfileConditionSet_Simon] @pBaseJson, @sProcessJson, 0 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			PRINT(@pErrMsg)
			----存在调高过的情况一定是：本月有调高过金额，并且调高后的金额大于一开始本月的金额，  如果本次要调高的金额大于曾经调高过的金额，不给过
			--;WITH cteCurMonthStartCreditAmt AS(
			--	SELECT TOP 1 apcsch.OrgCreditAmt AS StartCreditAmt
			--	FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet ds
			--	INNER JOIN dbo.AgentProfileConditionSetCreditHist apcsch ON apcsch.AgentCodeIn = ds.AgentCodeIn
			--	WHERE apcsch.CreditStatus = 'C' AND
			--		  apcsch.RecStatus = 'A' AND
			--		  apcsch.CageYear = @sCageYear AND
			--		  apcsch.CageMonth = @sCageMonth
			--	ORDER BY apcsch.CrtTimestamp
			--)

			--SELECT @sIsCanIncreaseCreditAmt =  'N'
			--FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet ds
			--INNER JOIN dbo.AgentProfileConditionSetCreditHist apcsch ON apcsch.AgentCodeIn = ds.AgentCodeIn
			--INNER JOIN cteCurMonthStartCreditAmt ccmsca ON 1 = 1
			--WHERE apcsch.CreditStatus = 'C' AND
			--	apcsch.RecStatus = 'A' AND
			--	apcsch.CageYear = @sCageYear AND
			--	apcsch.CageMonth = @sCageMonth AND
			--	apcsch.OrgCreditAmt < apcsch.CreditAmt AND
			--	apcsch.CreditAmt > ccmsca.StartCreditAmt AND
			--	ds.CreditAmt > apcsch.CreditAmt

			----一個月只可以調高一次
			--IF @sIsCanIncreaseCreditAmt = 'N'
			--BEGIN
			--	SET  @pErrCode = 1001;
			--	SET  @pErrMsg = N'調高批額設定只限每月一次';
			--	RAISERROR(@pErrMsg,16,1);
			--END
				
   --         SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, ProfileTranType = ISNULL(ap.ProfileTranType, 'I'), tem.IsDefaultSetting , 
			--		tem.IsBeforeMarkerNotify, tem.CreditAmt = ISNULL(ap.CreditAmt, 0), OrgCreditAmt = ISNULL(ap.CreditAmt, 0), CreditAmtTemp = tem.CreditAmt, OrgCreditAmtTemp = ISNULL(ap.CreditAmtTemp, 0), CreditStatus = ISNULL(ap.CreditStatus, 'O'), 
			--		CurrCode = ISNULL(ap.CurrCode,'HKD'), tem.IsHoldCredit, tem.MarkerReturnDay, tem.IsMappingAssistantContact, tem.IsChipIOrCashNotify, IsReceiveCashCheckInSMS = ISNULL(tem.IsReceiveCashCheckInSMS,''), 
			--		IsReceivePromoSMS = ISNULL(tem.IsReceivePromoSMS,'N'), RecStatus = 'A',UpdBy = 0, tem.UpdDT, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
   --         INTO #temDataForSet
			--FROM #sDataSet_SUN_SetAgentProfileIndeAgentDownSet tem
			--LEFT JOIN [dbo].[AgentProfileConditionSet] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType='I' AND ap.RecStatus = 'A' 

			----批額沒變化不需要保存到CreditAmtTemp
			--UPDATE #temDataForSet 
			--SET CreditAmt = IIF(CreditAmt >= CreditAmtTemp,CreditAmtTemp,CreditAmt),
			--    CreditAmtTemp = IIF(CreditAmt >= CreditAmtTemp,0,CreditAmtTemp),  --調低金額或者不變，CreditAmtTemp = 0
			--	CreditStatus = IIF(CreditAmt >= CreditAmtTemp,'C','O') --調低金額或者不變，CreditStatus = 'C', 否則為O
			--WHERE RecordState = 'U'

			--DECLARE @sProcessJson  NVARCHAR(MAX);
   --         SELECT @sProcessJson =  (SELECT * FROM #temDataForSet FOR JSON PATH);
			--EXEC [spa].[SetProcessAgentProfileConditionSet] @pBaseJson, @sProcessJson, 0 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			--IF @pErrCode > 0 BEGIN
			--	RAISERROR (@pErrMsg, 16, 1);
			--END

			--IF EXISTS (SELECT 1 FROM #temDataForSet WHERE CreditAmtTemp <> OrgCreditAmtTemp OR CreditAmt <> OrgCreditAmt)
			--BEGIN
			--	--批額變化的时候，update原先RecStatus为A-->T，并新增一条RecStatus为A的到Hist
			--	SELECT @sProcessJson =  (
			--						    SELECT *
			--							FROM (
			--									SELECT apcsch.RowID,
			--										   apcsch.AgentCodeIn,
			--										   apcsch.CageYear,
			--										   apcsch.CageMonth,
			--										   apcsch.OrgCreditAmt,
			--										   apcsch.CreditAmt,
			--										   apcsch.CreditStatus,
			--										   apcsch.CurrCode,
			--										   apcsch.Remark,
			--										   'T' AS RecStatus,
			--										   apcsch.UpdBy,
			--										   'U' AS RecordState
			--									FROM #temDataForSet tdfs
			--									INNER JOIN dbo.AgentProfileConditionSetCreditHist apcsch ON apcsch.AgentCodeIn = tdfs.AgentCodeIn
			--									WHERE apcsch.CreditStatus = 'O' AND
			--										  apcsch.RecStatus = 'A'

			--									UNION

			--									SELECT RowID=0,
			--										   AgentCodeIn,
			--										   CageYear= @sCageYear,
			--										   CageMonth= @sCageMonth,
			--										   OrgCreditAmt,
			--										   CreditAmt = IIF(CreditStatus = 'C',CreditAmt,CreditAmtTemp), 
			--										   CreditStatus, 
			--										   CurrCode, 
			--										   Remark = N'',
			--										   RecStatus='A',
			--										   UpdBy = 0, 
			--										   RecordState='I' 
			--									FROM #temDataForSet 
			--									WHERE CreditAmtTemp <> OrgCreditAmtTemp OR
			--										  CreditAmt <> OrgCreditAmt
			--								) apcschnew 
			--							FOR JSON PATH);
			--	EXEC [spa].[SetProcessAgentProfileConditionSetCreditHist] @pBaseJson, @sProcessJson, 0,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			--	IF @pErrCode > 0 BEGIN
			--		RAISERROR (@pErrMsg, 16, 1);
			--	END

			--	--2019-07-08 R#59991, OP#30680, 有新的批額要處理會發SunPeople訊息到信貸部的群組中
			--	DECLARE @vSMSXML XML
			--	SELECT @vSMSXML= (SELECT TOP 1 apcsch.RowID,apcsch.CreditStatus
			--					  FROM #temDataForSet tdfs
			--					  INNER JOIN dbo.AgentProfileConditionSetCreditHist apcsch ON apcsch.AgentCodeIn = tdfs.AgentCodeIn AND apcsch.OrgCreditAmt = tdfs.OrgCreditAmt AND apcsch.CreditAmt = IIF(tdfs.CreditStatus = 'C',tdfs.CreditAmt,tdfs.CreditAmtTemp) AND apcsch.CreditStatus = tdfs.CreditStatus
			--					  WHERE (tdfs.CreditAmtTemp <> tdfs.OrgCreditAmtTemp OR
			--							tdfs.CreditAmt <> tdfs.OrgCreditAmt) AND
			--							apcsch.RecStatus = 'A'
			--					  ORDER BY apcsch.CrtTimestamp DESC
			--					  FOR XML RAW('Record'), ROOT('DataSet'))

			--	--select @vXML
			--	EXEC [RollsMary].[spa].[SetQueProcs] 'AGENTPROFILECONDITIONSET_CREDIT_SMS', @vSMSXML, @pErrCode OUTPUT, @pErrMsg OUTPUT

			--	IF @pErrCode <> 0 
			--	BEGIN
			--		RAISERROR (@pErrMsg, 16, 1);
			--	END 
			--END

			----2019-07-08 接收公司推廣信息設定同步到RollsMary相應設定
			--IF EXISTS(SELECT 1 FROM  #sDataSet_SUN_SetAgentProfileIndeAgentDownSet ap
			--	  	  INNER JOIN [RollsMary].dbo.eUsrSMSGroupSet  us ON ap.AgentCodeIn = us.wAgentCodeIn AND wSMSGrp = 'SMS_GRP_PROMO' AND wOutputType IN ('APP_UO','SMS_UO')
			--		  WHERE ISNULL(ap.IsReceivePromoSMS,'N') <> (CASE WHEN us.wStatus = 'A' THEN 'Y' ELSE 'N' END)) BEGIN
   --             DECLARE @sProcessXML XML;
			--	SET @sProcessXml  = (
			--	     SELECT us.RowID, us.wSMSGrp, us.wAgentCodeIn, us.wCustomerRid, us.wOutputType, wStatus = CASE WHEN us.wStatus = 'A' THEN 'T' ELSE 'A' END,RecordState = 'U'  
			--		 FROM [RollsMary].dbo.eUsrSMSGroupSet us 
			--		 INNER JOIN #sDataSet_SUN_SetAgentProfileIndeAgentDownSet ap ON ap.AgentCodeIn = us.wAgentCodeIn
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

		IF OBJECT_ID('tempdb..#temDataForSet') IS NOT NULL
		    DROP TABLE  #temDataForSet;
		IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileIndeAgentDownSet') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileIndeAgentDownSet;
END


GO
