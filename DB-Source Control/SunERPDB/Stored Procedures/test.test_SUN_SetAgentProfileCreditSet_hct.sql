SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE  [test].[test_SUN_SetAgentProfileCreditSet_hct]
(
   /*
	 API>SC SC1.1.20 SetAgentProfileCreditSet 下線獨立戶口設置 （批額設定）
	 2019-07-29 11:47:50 Fix Bug 去掉 Join CreditStatus ***s***
	 2019-08-02 11:00    修改錯誤提示
	 2019-08-05 23:39:11 批額不變時, 不用重新生成  ***s***
	 2019-08-06 19:50:00 修改批额和当前最高批额一样的时候，当取消，並且要發SMS
	 2019-08-07 11:25 狀態CreditStatus = 'C'可能是Mary同步更新的情況,當App修改批額與當前最高批額一樣時，需要新增一條AgentProfileCreditSetHist記錄（IsUpdFromAPPS='Y'）
	 2019-08-07 16:36:30 CreditStatus=O的才處理  ***s***
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,   
	  @pReturnResultSet CHAR(1) = 'N',   
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/*	  
	 DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[SUN_SetAgentProfileCreditSet]
		N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	    }',
		N' [{
			"AgentCodeIn": "1000010181",
			"List":[{
				"CurrCode": "HKD",   
				"CreditAmtTemp": 500,
				"CreditStatus":"O" },
			   {
				"CurrCode": "USD",   
				"CreditAmtTemp": 322,
				"CreditStatus":"O"
				}]
        }]'
		,'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
	   SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	   select * from AgentProfileCreditSet where AgentCodeIn = '1000010181'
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
	
		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileCreditSet', -- For RowID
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
		INTO #sBaseDataSet_SUNAgentProfileCreditSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUNAgentProfileCreditSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUNAgentProfileCreditSet ds
		END
		---------- END Base Param------------------------------------

		------------- CREATE TABLE  -----------------
		--Insert db from Agent &  commList--
		CREATE TABLE #sDataSet_SUNAgentProfileCreditSetList
		(
		           RowNum INT,
				   RowID BIGINT, 
				   CrtTimestamp DATETIME2(7), 
				   AgentCodeIn VARCHAR(14) , 
				   CreditAmtTemp DECIMAL(18,4), 
				   CurrCode VARCHAR(3), 
				   CreditStatus  VARCHAR(1), 
				   UpdBy BIGINT, 
				   UpdDT DATETIME2(7)
		)
		-----Agent -----------
		CREATE TABLE #sDataSet_SUNAgentProfileCreditSet_Agent
				(
					RowNum INT,
					AgentCodeIn  VARCHAR(14),
				)
        -----CommList -----------
		 CREATE TABLE #sDataSet_SUNAgentProfileCreditSet_CommList
		(
		           RowNum INT,
				   RowID BIGINT, 
				   CrtTimestamp DATETIME2(7), 
				   AgentCodeIn VARCHAR(14) , 
				   CreditAmtTemp DECIMAL(18,4), 
				   CurrCode VARCHAR(3), 
				   CreditStatus  VARCHAR(1), 
				   UpdBy BIGINT, 
				   UpdDT DATETIME2(7)
		)
		-------------CREATE TABLE END-------------------

		INSERT INTO #sDataSet_SUNAgentProfileCreditSet_Agent
				(
					RowNum,
					AgentCodeIn  
					)
		SELECT 
		      RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ) ,
			  AgentCodeIn
		FROM    
							OPENJSON(@pJson)		
						WITH (
				 			AgentCodeIn varchar(14));



        INSERT INTO  #sDataSet_SUNAgentProfileCreditSet_CommList
		(
		           RowNum ,
				   RowID , 
				   CrtTimestamp , 
				   AgentCodeIn  , 
				   CreditAmtTemp , 
				   CurrCode , 
				   CreditStatus  , 
				   UpdBy , 
				   UpdDT
		)
		SELECT 
		           RowNum = ROW_NUMBER() OVER ( ORDER BY CurrCode ) ,
				   RowID , 
				   CrtTimestamp, 
				   AgentCodeIn  , 
				   CreditAmtTemp , 
				   CurrCode, 
				   CreditStatus , 
				   UpdBy , 
				   UpdDT 
		FROM    
				OPENJSON(@pJson,'$[0].List')		
			WITH(
				   RowID BIGINT, 
				   CrtTimestamp DATETIME2(7), 
				   AgentCodeIn VARCHAR(14) , 
				   CreditAmtTemp DECIMAL(18,4), 
				   CurrCode VARCHAR(3), 
				   CreditStatus  VARCHAR(1), 
				   UpdBy BIGINT, 
				   UpdDT DATETIME2(7)  )
 
		INSERT INTO #sDataSet_SUNAgentProfileCreditSetList(
		           RowNum ,
				   RowID , 
				   CrtTimestamp , 
				   AgentCodeIn  , 
				   CreditAmtTemp , 
				   CurrCode , 
				   CreditStatus  , 
				   UpdBy , 
				   UpdDT )
			SELECT 
			    dtl.RowNum,
				dtl.RowID,
				dtl.CrtTimestamp,
				ds.AgentCodeIn, 
				dtl.CreditAmtTemp,
				dtl.CurrCode,
				dtl.CreditStatus,
				dtl.UpdBy ,
				dtl.UpdDT
		        FROM #sDataSet_SUNAgentProfileCreditSet_CommList dtl, #sDataSet_SUNAgentProfileCreditSet_Agent ds  



        BEGIN TRY
					                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			IF(SELECT COUNT(*) FROM #sDataSet_SUNAgentProfileCreditSetList) = 0
			BEGIN
				SET  @pErrCode = 1000;
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
				RAISERROR(@pErrMsg,16,1);
			END  
			
			--2019-08-02 11:00    修改錯誤提示

			--上線開設APP設定,才可以進行APP設定
		    IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1  FROM #sDataSet_SUNAgentProfileCreditSetList ds WHERE [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,'Y') = 'N')
		    BEGIN
			    SET  @pErrCode = 1000;
				SET @pErrMsg = N'該戶口上線沒有開啟APP設定'
				RAISERROR(@pErrMsg,16,1)
			END

			--上線不是股東,不能修改
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1  FROM #sDataSet_SUNAgentProfileCreditSetList ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'N')
		    BEGIN
			    SET  @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1)
			END

			DECLARE @sProcessJson  NVARCHAR(MAX);
			SELECT @sProcessJson =  (
			        SELECT   RowID = ISNULL(ap.RowID,0), 
					         CrtTimestamp = @sNow, 
							 AgentCodeIn = tem.AgentCodeIn,
							 CurrCode = tem.CurrCode, 
							 CreditAction = IIF(ap.RowID IS NOT NULL AND ap.CreditStatus = 'O' AND ISNULL(tem.CreditAmtTemp,0) = ISNULL(ap.CreditAmt,0),'NOT_APPROVED','UPDATE_CREDITAMT'),--2019-07-26 改批額,2019-08-06,修改批额和当前最高批额一样的时候，当取消，並且要發SMS
							 CreditActionAmt = tem.CreditAmtTemp,
							 CreditSetHistRemark = N'',
							 CreditStatus=ISNULL(tem.CreditStatus,'O'),
							 RecStatus = 'A',UpdBy = 0, UpdDT = @sNow, 
							 RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
					FROM #sDataSet_SUNAgentProfileCreditSetList tem
					LEFT JOIN [dbo].[AgentProfileCreditSet]  ap WITH(NOLOCK)  ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.CurrCode = tem.CurrCode 							 
							--AND ap.CreditStatus = tem.CreditStatus --2019-07-29 11:47:50 不用Join CreditStatus   
							AND ap.RecStatus = 'A' 
					-- 2019-08-07 11:25 狀態CreditStatus='C'可能是Mary同步更新的情況,當App修改批額與當前最高批額一樣時，需要新增一條AgentProfileCreditSetHist記錄（IsUpdFromAPPS='Y'）
					--2019-08-07 16:36:30 CreditStatus=O的才處理  ***S***
					WHERE tem.CreditStatus = 'O' AND  (ISNULL(tem.CreditAmtTemp,0) <> ISNULL(ap.CreditAmt,0) OR
					  	   (ap.RowID IS NOT NULL AND ap.CreditStatus = 'O' AND ISNULL(tem.CreditAmtTemp,0) = ISNULL(ap.CreditAmt,0)) OR
						   (ap.RowID IS NOT NULL AND ap.CreditStatus = 'C' AND ISNULL(tem.CreditAmtTemp,0) = ISNULL(ap.CreditAmt,0) AND 
									EXISTS(SELECT 1 FROM dbo.AgentProfileCreditSetHist apcsh WHERE apcsh.AgentCodeIn = tem.AgentCodeIn AND apcsh.CurrCode = tem.CurrCode AND apcsh.RecStatus = 'A' AND apcsh.CreditStatus='O'))
						   )
					FOR JSON PATH)
            --2019-07-10 加上UpdDataSource 
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_CREDIT_SET',
							IsUpdFromAPPS= 'Y'
						FOR JSON PATH
				) ; 
				PRINT(@pBaseJson)
            EXEC [spa].[SetProcessAgentProfileCreditSet] @pBaseJson, @sProcessJson, 0 ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;

			PRINT(@pErrMsg)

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
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
		IF OBJECT_ID('tempdb..#sDataSet_SUNAgentProfileCreditSetList') IS NOT NULL
            DROP TABLE #sDataSet_SUNAgentProfileCreditSetList;
		IF OBJECT_ID('tempdb..#sDataSet_SUNAgentProfileCreditSet_Agent') IS NOT NULL
            DROP TABLE #sDataSet_SUNAgentProfileCreditSet_Agent;
		IF OBJECT_ID('tempdb..#sDataSet_SUNAgentProfileCreditSet_CommList') IS NOT NULL
            DROP TABLE #sDataSet_SUNAgentProfileCreditSet_CommList;
END

GO
