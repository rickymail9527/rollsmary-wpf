SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentProfileCreditSet]
    (
	/*
	2019-07-24 15:35:20 Create SP For 批額
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	  /*  
	  
	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
		@pErrMsg NVARCHAR(200);
		EXEC  [spa].[SetAgentProfileCreditSet] 
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"RowID": 0,
			"CrtTimestamp": "2019-07-24 15:34:29.933",
			"AgentCodeIn": "1000010180",
			"CurrCode": "HKD",
			"CreditAmt": 20.23,
			"CreditAmtTemp": 10.33,
			"CreditSetHistRID": 0,
			"CreditStatus": "O",
			"RecStatus": "A",
			"RecKey": "",
			"UpdBy": 0,
			"UpdDT": "2019-07-24 15:34:29.933",
		   "RecordState":"I"}'
			,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
		SELECT * FROM dbo.AgentProfileCreditSet WHERE UpdDT > @sNow

	  */
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileCreditSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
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
		INTO #sBaseDataSet_AgentProfileCreditSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_AgentProfileCreditSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_AgentProfileCreditSet ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetAgentProfileCreditSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), CurrCode VARCHAR(3), CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4), CreditSetHistRID BIGINT, CreditStatus VARCHAR(1), RecStatus CHAR(1), RecKey VARCHAR(36), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileCreditSet
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetAgentProfileCreditSet
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentProfileCreditSet

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileCreditSet
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetAgentProfileCreditSet
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[AgentProfileCreditSet]
                            ( RowID, CrtTimestamp, AgentCodeIn, CurrCode, CreditAmt, CreditAmtTemp, CreditSetHistRID, CreditStatus, RecStatus, RecKey, UpdBy, UpdDT)
                            SELECT RowID, @sNow, AgentCodeIn, CurrCode, CreditAmt, CreditAmtTemp, CreditSetHistRID, CreditStatus, RecStatus, RecKey, UpdBy, @sNow FROM #sDataSet_SetAgentProfileCreditSet
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileCreditSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE apcs_t SET UpdDT = @sNow, AgentCodeIn = tmp.AgentCodeIn, CurrCode = tmp.CurrCode, CreditAmt = tmp.CreditAmt, CreditAmtTemp = tmp.CreditAmtTemp, CreditSetHistRID = tmp.CreditSetHistRID, CreditStatus = tmp.CreditStatus, RecStatus = tmp.RecStatus, RecKey = tmp.RecKey, UpdBy = tmp.UpdBy FROM [dbo].[AgentProfileCreditSet] apcs_t INNER JOIN #sDataSet_SetAgentProfileCreditSet tmp ON apcs_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetAgentProfileCreditSet
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  apcs_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileCreditSet] apcs_t
                            INNER JOIN #sDataSet_SetAgentProfileCreditSet tmp ON apcs_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetAgentProfileCreditSet;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET @sErrorNum = ERROR_NUMBER();
			SET @pErrCode = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;
        
        IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileCreditSet') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileCreditSet;
    END;
GO
