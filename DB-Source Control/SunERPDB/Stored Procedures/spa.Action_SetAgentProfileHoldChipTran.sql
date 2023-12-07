SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[Action_SetAgentProfileHoldChipTran]
(
	/*
		版面: 股東下線設定 --> 凍結下線存款 --> 新增股東凍結下線存款 (只給新增)
		OP#30672 股東下線設定 RollsMary版
		2019-07-10 加上UpdDataSource
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  --@pMainCompNo INT,  	  
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) = NULL,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

/* --Example Call

	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
		exec  [spa].[Action_SetAgentProfileHoldChipTran]
			N'{"TestMode":"0","NonceToken":"","LastUpdDT":""}',
			N'{
				"AgentCodeIn":"1000010182",
				"HoldType":"CHIPB",
				"CurrCode":"HKD",
				"HoldChipAmt":40000.0,
				"ExpiryType":"LONGTERM",
				"ExpiryDate":"2099-12-31",
				"UpdBy":1000000000
			   }',
				'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg 
	  SELECT * FROM dbo.AgentProfileHoldChipTran WHERE UpdDT > @sNow
 */
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	DECLARE @sBeginTranCount INT = 0,	
			@sUpdateJson NVARCHAR(MAX),
			@sNow  DATETIME2 = dbo.fnUTC8Now();

	SET @sBeginTranCount = @@trancount;
			----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_Action_SetAgentProfileHoldChipTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_Action_SetAgentProfileHoldChipTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_Action_SetAgentProfileHoldChipTran ds
		END
		---------- END Base Param------------------------------------

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_Action_SetAgentProfileHoldChipTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		 ExpiryDate DATE, CurrCode VARCHAR(3),HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), RecStatus CHAR(1),UpdDT DATETIME2(7), RecordState VARCHAR(1));        

		BEGIN TRY

		---2019-06-20看需要再修改相應的@pJson Value處理 &  API特別的Check
		--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用															              
		IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;
				
			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_Action_SetAgentProfileHoldChipTran ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'Y') = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'上線不是股東,不能進行修改'
				RAISERROR(@pErrMsg,16,1);
			END		

			SELECT @sUpdateJson = (
				SELECT RowID = 0 , CrtTimestamp = @sNow, AgentCodeIn, RequestRefNo, HoldType, ExpiryType, 
					   ExpiryDate, CurrCode, HoldChipAmt, ConfirmBy = 0, ConfirmCompNo= 0, FreezeUUID = '',
					   UnFreezeUUID = '', HoldStatus = 'O', RecStatus= 'A', UpdDT = @sNow, RecordState  = 'I'
		        FROM #sDataSet_Action_SetAgentProfileHoldChipTran FOR JSON PATH  
			);
			--2019-07-10 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='MARY_ACTION_HOLD_CHIP_TRAN'
						FOR JSON PATH
				) ; 

			EXEC spa.SetProcessAgentProfileHoldChipTran   @pBaseJson = @pBaseJson,
														  @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pReturnResultSet = 'N',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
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
				    EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
					
                END;
            ELSE
                THROW;             			
                              
        END CATCH;  

		--------Log Json SP Param  ***s***---------
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------

		IF @sTestMode = 999
		BEGIN
			SELECT '#sBaseDataSet_Action_SetAgentProfileHoldChipTran',*  FROM #sBaseDataSet_Action_SetAgentProfileHoldChipTran
			SELECT '#sDataSet_Action_SetAgentProfileHoldChipTran',*  FROM #sDataSet_Action_SetAgentProfileHoldChipTran
		END

		 IF OBJECT_ID('tempdb..#sBaseDataSet_Action_SetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_Action_SetAgentProfileHoldChipTran;
		 IF OBJECT_ID('tempdb..#sDataSet_Action_SetAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sDataSet_Action_SetAgentProfileHoldChipTran;   
END
GO
