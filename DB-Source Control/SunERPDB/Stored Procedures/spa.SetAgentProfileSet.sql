SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentProfileSet](
	 @pBaseJson NVARCHAR(MAX),
	 @pJson NVARCHAR(MAX), --SetAgentProfileSet Table相關Field的Json 
	 @pMainCompNo INT, ---API 就用 10 	  
	 @pReturnResultSet CHAR(1) = 'N', --Y/N  Y有Return RowID, N沒有Return 
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT

	 /*
		用於Table AgentProfileSet的通用SET, 不處理任何的Logic, Check的Logic的放到spa.SetProcessAgentProfileSet
		 
		DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
		         @pErrMsg NVARCHAR(200);
			exec  [spa].[SetAgentProfileSet]
			N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				  }',
		     N'{
					"AgentCodeIn": "1000010180",
					"EnableAppsSetting": "Y",
					"UpdBy":"0",
					"RecordState":"U"}',
		      0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
		SELECT * FROM dbo.AgentProfileSet WHERE UpdDT > @sNow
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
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
		INTO #sBaseDataSet_AgentProfileSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_AgentProfileSet sbdsaps)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, ''),
				@sLastUpdDT = ISNULL(bds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_AgentProfileSet bds
		END
		---------- END Base Param------------------------------------
        --2019-07-09 加上UpdDataSource , UpdDataAction , UpdUUID 

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY UpdDT ) ,
                *
        INTO    #sDataSet_SetAgentProfileSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
			AgentCodeIn VARCHAR(14), EnableAppsSetting VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1));
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileSet
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					INSERT  INTO [dbo].[AgentProfileSet]
                        ( AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT)
                        SELECT AgentCodeIn, EnableAppsSetting, UpdBy, @sNow FROM #sDataSet_SetAgentProfileSet
						WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE	apoms_t 
					SET 
							EnableAppsSetting = tmp.EnableAppsSetting, 
							UpdBy = tmp.UpdBy,
							UpdDT = @sNow 
					FROM    [dbo].[AgentProfileSet] apoms_t 
							INNER JOIN #sDataSet_SetAgentProfileSet tmp ON apoms_t.AgentCodeIn = tmp.AgentCodeIn			
					WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetAgentProfileSet
						WHERE RecordState = 'D' )
                BEGIN			
                    --DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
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
				SELECT AgentCodeIn
				FROM #sDataSet_SetAgentProfileSet;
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

		IF OBJECT_ID('tempdb..#sBaseDataSet_AgentProfileSet') IS NOT NULL
            DROP TABLE #sBaseDataSet_AgentProfileSet;
        IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileSet') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileSet;
    END;

GO
