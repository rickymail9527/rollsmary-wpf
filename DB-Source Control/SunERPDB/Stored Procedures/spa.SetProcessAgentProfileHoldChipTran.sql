SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentProfileHoldChipTran]
(
/*
	版面: OP#30231 個人化Phase2 凍結下線存款相關的Set,有處理Check的Logic

	2019-06-20 OP#30231 Create SP
	2019-06-24  修改ExpiryDate from varchar to Data 加上Example Data  ***S***
	2019-06-28 加上自動生成凍結編號 #000001 格式
	2019-07-08 加上字段FreezeUUID,UnFreezeUUID
	2019-07-09 HoldType只有CHIPB   ***s***
	2019-07-10 加上UpdDataSource , UpdDataAction , UpdUUID ,RecKey 
	2019-07-11 call log
	2019-07-25 修改臨時表名，不能和外層一樣，fix log bug

	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[SetProcessAgentProfileHoldChipTran]
	N'{
		"TestMode": 0,
		"NonceToken":"",
		"LastUpdDT": "",
		"UpdDataSource":"APPS_SC_SET_AG_HOLD_CHIP_TRAN"
	}',
	N'{
		"RowID": 0,
		"CrtTimestamp": "2019-06-24 17:02:38.750",
		"AgentCodeIn": "1000010180",
		"RequestRefNo": "",
		"HoldType": "CHIPB",
		"ExpiryType": "ONETIME",
		"ExpiryDate": "2019-09-30",
		"CurrCode": "HKD",
		"HoldChipAmt": 100,
		"ConfirmBy": 1,
		"ConfirmCompNo": 0,
		"HoldStatus": "O",
		"RecStatus": "A",
		"UpdDT": "2019-06-24 17:02:38.750",
	   "RecordState":"I"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT * FROM dbo.AgentProfileHoldChipTran WHERE UpdDT > @sNow

*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileHoldChipTran' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sUpdateJson NVARCHAR(MAX),
			@sRowID				BIGINT = 0,
			@sRequestRefNo		VARCHAR(15), --Function return的長度只有15
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
           
		    	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource  VARCHAR(50),
			@sUUID VARCHAR(30),
			@sUpdDataAction INT=1 ;
        
		SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'APC')

		SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileHoldChipTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50)  
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource=ISNULL(ds.UpdDataSource,'')
			FROM #sBaseDataSet_SetProcessAgentProfileHoldChipTran ds
		END
		---------- END Base Param------------------------------------

		CREATE  TABLE #sDataSet_SetProcessAgentProfileHoldChipTran( RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14),RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		            ExpiryDate DATE, CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT,FreezeUUID VARCHAR(30),UnFreezeUUID VARCHAR(30), 
					HoldStatus CHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdDT DATETIME2(7), RecordState VARCHAR(1));
        --2019-07-10 UI/API直接更新的列表
		CREATE  TABLE #sDataSet_SetProcessAgentProfileHoldChipTran_Update( RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14),RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		            ExpiryDate DATE, CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT,FreezeUUID VARCHAR(30),UnFreezeUUID VARCHAR(30), 
					HoldStatus CHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30),UpdDT DATETIME2(7), RecordState VARCHAR(1));
        INSERT INTO #sDataSet_SetProcessAgentProfileHoldChipTran
			   (RowNum,
				RowID,
				CrtTimestamp,
				AgentCodeIn,
				RequestRefNo,
				HoldType,
				ExpiryType,
				ExpiryDate,
				CurrCode,
				HoldChipAmt,
				ConfirmBy,
				ConfirmCompNo,
				FreezeUUID,
				UnFreezeUUID,
				HoldStatus,
				RecStatus,
				UpdDT,
				RecordState)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                RowID,
				CrtTimestamp,
				AgentCodeIn,
				RequestRefNo,
				HoldType,
				ExpiryType,
				ExpiryDate,
				CurrCode,
				HoldChipAmt,
				ConfirmBy,
				ConfirmCompNo,
				FreezeUUID,
				UnFreezeUUID,
				HoldStatus,
				RecStatus,
				UpdDT,
				RecordState
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RequestRefNo VARCHAR(20), HoldType VARCHAR(20), ExpiryType VARCHAR(14), 
		 ExpiryDate DATE, CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), ConfirmBy BIGINT, ConfirmCompNo INT,FreezeUUID VARCHAR(30),UnFreezeUUID VARCHAR(30), HoldStatus CHAR(1), RecStatus CHAR(1),UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	  

			IF ISNULL(@pErrMsg,'') = '' AND  NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ds.RecordState IN('I','U','D'))
			BEGIN
				SET @pErrMsg = N'RecordState Must be I/U/D';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 
												   FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds
												   LEFT JOIN dbo.AgentProfileHoldChipTran aphc WITH(NOLOCK) ON aphc.RowID = ds.RowID
												   WHERE ds.RecordState IN('U','D') AND
														 aphc.RowID IS NULL)
			BEGIN
				SET @pErrMsg = N'Record not exists';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ds.HoldType NOT IN ('CHIPB'))
			BEGIN	
                SET @pErrMsg = N'HoldType must be ''CHIPB''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ds.ExpiryType NOT  IN('ONETIME','LONGTERM'))
			BEGIN	
                SET @pErrMsg = N'ExpiryType must be ''ONETIME'' or ''LONGTERM''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ds.HoldStatus NOT  IN('O','C','T'))
			BEGIN	
                SET @pErrMsg = N'HoldStatus must be ''O'' or ''C'' or ''T''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ISNULL(ds.HoldChipAmt,0) <= 0)
			BEGIN	
                SET @pErrMsg = N'HoldChipAmt must be greater than zero';
			END

			--Check Field  CurrCode
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds WHERE ISNULL(ds.CurrCode,'') NOT IN(SELECT item FROM dbo.fnSplit((SELECT ',' + wCurrCodeAvailable FROM RollsMary.dbo.mCompany mc WITH(NoLock) 
                                                              GROUP BY wCurrCodeAvailable   FOR XML PATH('') 	), ',')
							                                  WHERE item != '' GROUP BY item))
			 BEGIN
					SET @pErrMsg = N'CurrCode Not Exist';
				END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 
												   FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds 
												   INNER JOIN dbo.AgentProfileHoldChipTran aphc WITH(NOLOCK) ON aphc.RowID = ds.RowID
												   WHERE ds.HoldStatus = 'T' AND
													     aphc.HoldStatus <> 'O')
			BEGIN
				SET @pErrMsg = N'HoldStatus is completed or canceled,cannot be canceled';
            END

			IF ISNULL(@pErrMsg,'') <> '' 
			BEGIN
				SET @pErrCode = 100002
			END
			ELSE
            BEGIN			              
				IF @sBeginTranCount = 0
					BEGIN
						BEGIN TRAN;
					END;
				
				--自動生成凍結編號
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetProcessAgentProfileHoldChipTran;

				WHILE @sCurrIndex <= @sRecCount
				BEGIN
					IF EXISTS (   SELECT 1
									FROM   #sDataSet_SetProcessAgentProfileHoldChipTran
									WHERE  RecordState = 'I'
											AND RowNum = @sCurrIndex )
					BEGIN
						SET @sRequestRefNo = ''

						EXEC spa.GetAutoGenRefNo 0,'','','AHC',@sRequestRefNo OUTPUT

						UPDATE #sDataSet_SetProcessAgentProfileHoldChipTran
						SET    RequestRefNo = @sRequestRefNo
						WHERE  RowNum = @sCurrIndex;
					END;
					SET @sCurrIndex = @sCurrIndex + 1;
				END;

                --沒有記錄更改, 就更新一條, 以知道有更新過
				 IF NOT  EXISTS(SELECT 1 FROM 
			  			#sDataSet_SetProcessAgentProfileHoldChipTran ds
								   LEFT JOIN dbo.AgentProfileHoldChipTran aphct ON ds.RowID = aphct.RowID AND ds.AgentCodeIn = aphct.AgentCodeIn 
								   AND ds.RequestRefNo = aphct.RequestRefNo AND ds.HoldType = aphct.HoldType 
								   AND ds.ExpiryType = aphct.ExpiryType AND ds.ExpiryDate = aphct.ExpiryDate 
								   AND ds.CurrCode = aphct.CurrCode AND ds.HoldChipAmt = aphct.HoldChipAmt
								   AND ds.ConfirmBy = aphct.ConfirmBy AND ds.ConfirmCompNo = aphct.ConfirmCompNo  
								   AND ds.FreezeUUID = aphct.FreezeUUID AND ds.UnFreezeUUID = aphct.UnFreezeUUID  
								   AND ds.HoldStatus = aphct.HoldStatus 
								 WHERE ds.RecordState IN('I','D') OR aphct.RowID IS  NULL )--沒有新增, 並且要更新的完成一致
                    BEGIN
					    INSERT INTO #sDataSet_SetProcessAgentProfileHoldChipTran_Update
					    ( RowNum,RowID,CrtTimestamp,AgentCodeIn,RequestRefNo, HoldType,ExpiryType,ExpiryDate,
					        CurrCode,HoldChipAmt, ConfirmBy, ConfirmCompNo,FreezeUUID, UnFreezeUUID,
					        HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction,UpdUUID, UpdDT,RecordState )
					   SELECT TOP  1 ds.RowNum,
					            ds.RowID,
								ds.CrtTimestamp,
								ds.AgentCodeIn,
								ds.RequestRefNo,
								ds.HoldType,
								ds.ExpiryType,
								ds.ExpiryDate,
								ds.CurrCode,
								ds.HoldChipAmt,
								ds.ConfirmBy,
								ds.ConfirmCompNo,
								ds.FreezeUUID,
								ds.UnFreezeUUID,
								ds.HoldStatus,
								ds.RecStatus,
								ds.RecKey,
								UpdDataSource = @sUpdDataSource,
								UpdDataAction = 0,--直接更新
								UpdUUID = @sUUID,
								ds.UpdDT,
								ds.RecordState
					   FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds
					END 
					ELSE
                    BEGIN
					INSERT INTO #sDataSet_SetProcessAgentProfileHoldChipTran_Update
					    ( RowNum,RowID,CrtTimestamp,AgentCodeIn,RequestRefNo, HoldType,ExpiryType,ExpiryDate,
					        CurrCode,HoldChipAmt, ConfirmBy, ConfirmCompNo,FreezeUUID, UnFreezeUUID,
					        HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction,UpdUUID, UpdDT,RecordState )
					   SELECT   ds.RowNum,
					            ds.RowID,
								ds.CrtTimestamp,
								ds.AgentCodeIn,
								ds.RequestRefNo,
								ds.HoldType,
								ds.ExpiryType,
								ds.ExpiryDate,
								ds.CurrCode,
								ds.HoldChipAmt,
								ds.ConfirmBy,
								ds.ConfirmCompNo,
								ds.FreezeUUID,
								ds.UnFreezeUUID,
								ds.HoldStatus,
								ds.RecStatus,
								RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE ds.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
                                UpdDataSource = @sUpdDataSource,
								UpdDataAction = 1,--直接更新
								UpdUUID = @sUUID,
								ds.UpdDT,
								ds.RecordState
					   FROM #sDataSet_SetProcessAgentProfileHoldChipTran ds
					END
                    
					SELECT @sUpdateJson = (
						SELECT *  FROM #sDataSet_SetProcessAgentProfileHoldChipTran_Update FOR JSON PATH
					);

					--2019-07-11 call log
				----------***Log Param***--------------------------------------
					DECLARE @sRecBaseJson NVARCHAR(max), --Log Header: SpName,UpdUUID,UpdDataSource,LogGroup,UpdPlatform,RecTable
								@sOldJson NVARCHAR(MAX),
								@sNewJson NVARCHAR(MAX),
								@sRecSpName VARCHAR(100) = OBJECT_NAME(@@PROCID);
					SELECT @sRecBaseJson = (
							SELECT SpName = @sRecSpName, UpdUUID = @sUUID, UpdDataSource = @sUpdDataSource
								FOR JSON PATH							
					);
					SELECT @sOldJson = (SELECT aphct.RowID,aphct.CrtTimestamp,aphct.AgentCodeIn,aphct.RequestRefNo,
								 aphct.HoldType,aphct.ExpiryType,aphct.ExpiryDate,aphct.CurrCode,aphct.HoldChipAmt,
								 aphct.ConfirmBy,aphct.ConfirmCompNo,aphct.FreezeUUID,aphct.UnFreezeUUID,aphct.HoldStatus,
					             aphct.RecStatus,aphct.RecKey,aphct.UpdDataSource, aphct.UpdDataAction,
                                 aphct.UpdUUID,aphct.UpdBy,aphct.UpdDT  FROM dbo.AgentProfileHoldChipTran aphct 
			                     INNER JOIN #sDataSet_SetProcessAgentProfileHoldChipTran_Update ds ON ds.RowID=aphct.RowID
								 WHERE ds.RecordState = 'U'
						         FOR JSON PATH);

				EXEC spa.SetAgentProfileHoldChipTran	 @pBaseJson = @pBaseJson,
														 @pJson = @sUpdateJson,                 -- nvarchar(max)
				                                         @pMainCompNo = @pMainCompNo,             -- int
				                                         @pReturnResultSet = @pReturnResultSet,       -- char(1)
				                                         @pErrCode = @pErrCode OUTPUT, -- int
				                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					
            
			----------***Log WriteLog***--------------------------------------
				--Update RowID When RecordState = 'I'
			   UPDATE ds
				  SET ds.RowID = aphct.RowID
				  FROM #sDataSet_SetProcessAgentProfileHoldChipTran_Update ds
				  INNER JOIN  dbo.AgentProfileHoldChipTran aphct ON ds.RecKey = aphct.RecKey
				  WHERE ds.RecordState = 'I'

               SELECT @sNewJson = (SELECT  ds.RowNum,ds.RowID,ds.CrtTimestamp,ds.AgentCodeIn,
			                     ds.RequestRefNo,ds.HoldType,ds.ExpiryType,ds.ExpiryDate,ds.CurrCode,ds.HoldChipAmt,
								 ds.ConfirmBy,ds.ConfirmCompNo,ds.FreezeUUID,ds.UnFreezeUUID,ds.HoldStatus,
			                     ds.RecStatus,ds.RecKey,ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID,ds.UpdDT,ds.RecordState  
					  FROM #sDataSet_SetProcessAgentProfileHoldChipTran_Update ds 
					  FOR JSON PATH);

			   EXEC spa.WriteAgentProfileLog @pBaseJson =@pBaseJson, -- nvarchar(max)
										   @pRecBaseJson = @sRecBaseJson, -- nvarchar(max)
										   @pOldJson = @sOldJson, -- nvarchar(max)
										   @pNewJson = @sNewJson, -- nvarchar(max)
										   @pMainCompNo = @pMainCompNo, -- int
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
			 	IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END				   
				----------***END Log WriteLog***-----------------------------------	
				
				IF @sBeginTranCount = 0
					AND @@trancount > 0
					BEGIN
						IF @sTestMode = 1
							ROLLBACK;
						ELSE
							COMMIT;
					END;				
			END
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
        IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sBaseDataSet_SetProcessAgentProfileHoldChipTran;
        IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileHoldChipTran') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileHoldChipTran;
	    IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileHoldChipTran_Update') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileHoldChipTran_Update;
			
    END;
GO
