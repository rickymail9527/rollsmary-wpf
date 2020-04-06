SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_Action_SetDownLvlAgentProfileConditionSetCredit_Simon]
(
   /*
	  股東下線設定 --> 貸款批額 --> 貸款處理(批准/不批准)popup Save
	  2019-07-04 17:00 创建
	  2019-07-11 Credit批額統一處理, 這個SP加上CreditAction: APPROVED/NOT_APPROVED  & 移除CreditHist的處理, 全部移到SetProcess
	  2019-07-11 17:30加上Remark
	  2019-07-18 Check參數RowID是否存在表AgentProfileConditionSet中
	  2019-07-25 09:39:02 批額新建Table AgentProfileCreditSet & AgentProfileCreditSetHist,從AgentProfileConditionSet中獨立出來
	  2019-07-29 14:54:58 批額Check AgentProfileCreditSet Status 過濾貨幣  ***s***
	  2019-08-02 14:05 加上UpdDataSource

	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,   
	  @pReturnResultSet CHAR(1) = 'N',  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

 /*
      --CreditStatus： C批准/R不批准

	  DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC [test].[test_Action_SetDownLvlAgentProfileConditionSetCredit_simon]
		N'{
	    "TestMode": "0",
		"NonceToken": "",
	 	"LastUpdDT": "2019-07-29 11:33:23.46"
	    }',
		N'{
			"RowID": 99000000010064,  
			"Remark": "test",
			"CreditStatus":"R",
			"UpdBy": 1000000000}'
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

		 DECLARE  @sBeginTranCount	INT = 0 ,
			@sRowID				BIGINT,
			@sAgentProfileCreditSetRID BIGINT,
			@sRemark			NVARCHAR(500),
			@sCreditStatus		VARCHAR(1),
			@sUpdBy				BIGINT,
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
		INTO #sBaseDataSet_Action_SetDownLvlAgentProfileConditionSetCredit
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_Action_SetDownLvlAgentProfileConditionSetCredit ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_Action_SetDownLvlAgentProfileConditionSetCredit ds
		END
		---------- END Base Param------------------------------------

		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, Remark NVARCHAR(500), CreditStatus VARCHAR(1), UpdBy BIGINT);    
		        
        BEGIN TRY	 
					               
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
            


            IF NOT EXISTS(SELECT 1 FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit)
			BEGIN
				SET  @pErrCode = 5001;
				SET  @pErrMsg = 'Data is empty';
				RAISERROR(@pErrMsg,16,1);
			END

			IF (SELECT COUNT(1) FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit) > 1
			BEGIN
				SET  @pErrCode = 5002;
				SET  @pErrMsg = 'Input multiple data records';
				RAISERROR(@pErrMsg,16,1);
			END
			
			IF EXISTS(SELECT 1 FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit WHERE ISNULL(RowID,0) = 0)
			BEGIN
			    SET @pErrCode = 5003;
				SET @pErrMsg = N'RowID Not Exist'
				RAISERROR(@pErrMsg,16,1);
			END

			--减少join table
			SELECT @sRowID = apcsch.RowID, @sRemark = ds.Remark, @sCreditStatus = ds.CreditStatus, @sUpdBy = ds.UpdBy, @sAgentProfileCreditSetRID = apcsch.AgentProfileCreditSetRID
			FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit ds
			INNER JOIN dbo.AgentProfileCreditSetHist apcsch ON apcsch.RowID = ds.RowID
			
			IF @sRowID IS NULL
			BEGIN
				SET @pErrCode = 5005;
				SET @pErrMsg = N'RowID Not Exist'
				RAISERROR(@pErrMsg,16,1);
			END  

			IF NOT EXISTS(SELECT 1 FROM dbo.AgentProfileCreditSet apcs WHERE apcs.RowID = @sAgentProfileCreditSetRID)
			BEGIN
				SET  @pErrCode = 5001;
				SET  @pErrMsg = N'AgentProfileCreditSet  數據不存在';
				RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit WHERE  ISNULL(CreditStatus,'')  NOT IN ('C','R'))
			BEGIN
			    SET @pErrCode = 5004;
				SET @pErrMsg = N'CreditStatus Must be C/R'
				RAISERROR(@pErrMsg,16,1);
			END



			IF EXISTS(SELECT 1 
					  FROM dbo.AgentProfileCreditSetHist apcsch
					  WHERE apcsch.RowID = @sRowID AND
							(apcsch.CreditStatus <> 'O' OR
							 apcsch.RecStatus <> 'A'))
			BEGIN
				SET @pErrCode = 5006;
				SET @pErrMsg = N'狀態已改變,請刷新'
				RAISERROR(@pErrMsg,16,1);
			END  

			IF EXISTS(SELECT 1 
					  FROM dbo.AgentProfileCreditSet apcs
					  WHERE apcs.RowID = @sAgentProfileCreditSetRID AND 
							apcs.RecStatus = 'A' AND
						    apcs.CreditStatus <> 'O')
			BEGIN
				SET @pErrCode = 5007;
				SET @pErrMsg = N'AgentProfileCreditSet狀態已改變,請刷新'
				RAISERROR(@pErrMsg,16,1);
			END  


        	DECLARE @sProcessJson  NVARCHAR(MAX);
			
			---2019-07-11 移除CreditHist的處理, 全部移到SetProcess
			/*	
            SELECT @sProcessJson =  (SELECT apcsch.RowID, apcsch.CrtTimestamp, apcsch.AgentCodeIn, apcsch.CageYear, apcsch.CageMonth, 
											apcsch.OrgCreditAmt, apcsch.CreditAmt, ds.CreditStatus, apcsch.CurrCode, ds.Remark, apcsch.RecStatus, ds.UpdBy, 
											UpdDT = @sNow, RecordState='U' 
			FROM #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit ds
			INNER JOIN dbo.AgentProfileConditionSetCreditHist apcsch ON apcsch.RowID = ds.RowID
		    FOR JSON PATH);

			EXEC [spa].[SetProcessAgentProfileConditionSetCreditHist] @pBaseJson, @sProcessJson, 0 , @pReturnResultSet, @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			*/

			SELECT @sProcessJson =  (SELECT apcs.RowID, apcs.CrtTimestamp, apcs.AgentCodeIn, 
											apcs.CurrCode,
											CreditAction = CASE WHEN @sCreditStatus = 'C' THEN 'APPROVED' ELSE 'NOT_APPROVED' END, 
											CreditActionAmt = 0,				
											CreditSetHistRemark = @sRemark,
											CreditAmt = apcs.CreditAmt, 
											CreditAmtTemp = apcs.CreditAmtTemp, 
											CreditStatus = apcs.CreditStatus, 
											apcs.RecStatus, UpdBy = @sUpdBy, UpdDT = @sNow,
											RecordState='U'
			FROM dbo.AgentProfileCreditSet apcs 
			WHERE apcs.RowID = @sAgentProfileCreditSetRID
		    FOR JSON PATH);


			--2019-08-02 14:05 加上UpdDataSource 
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='MARY_ACTION_SETDOWNLVLAGCONDITIONSETCREDIT'
						FOR JSON PATH
				) ; 


			EXEC [test].[test_SetProcessAgentProfileCreditSet_Simon] @pBaseJson, @sProcessJson, 0, @pReturnResultSet, @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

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

		IF OBJECT_ID('tempdb..#sBaseDataSet_Action_SetDownLvlAgentProfileConditionSetCredit') IS NOT NULL
			DROP TABLE #sBaseDataSet_Action_SetDownLvlAgentProfileConditionSetCredit;

		IF OBJECT_ID('tempdb..#sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit') IS NOT NULL
            DROP TABLE #sDataSet_Action_SetDownLvlAgentProfileConditionSetCredit;
END

GO
