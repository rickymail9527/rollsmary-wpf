SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentProfileOverdueMarkerSet]
(
/*
	版面: OP#30231 個人化Phase2 下線過期出碼通知相關的Set,有處理Check的Logic
	2019-06-19 OP#30231 Create SP
	2019-07-03 16:30 更改OverIOUAmt字段定義，應該是OverIOUAmt(18,4)  
	2019-07-08 加上UpdDataSource , UpdDataAction , UpdUUID  
	2019-07-09 寫入log
	2019-07-09  RecKey處理
	2019-08-06 14:19:11 IsOverdueMarkerNotify = 'Y'時才需要Check IOUOverdueDay,OverIOUAmt > 0
*/
	  @pBaseJson NVARCHAR(MAX),
      @pJson NVARCHAR(MAX) , --AgentProfileOverdueMarkerSet Table相關Field的Json 
	  @pMainCompNo      INT,  ---API 就用 10 	  
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) = NULL,
	  @pReturnResultSet CHAR(1) = 'N',--Y/N  Y有Return RowID, N沒有Return 
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
/*


	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
				 @pErrMsg NVARCHAR(200);
		exec  [spa].[SetProcessAgentProfileOverdueMarkerSet]
		   N'{ "RowID":  0,
			   "AgentCodeIn": "1000010180",
				"IsOverdueMarkerNotify": "Y",
				"IOUOverdueDay": 12,
				"OverIOUAmt": 123,
				"IsChipBNotify": "Y",
				"IsReturnIOUNotify": "Y",
				"IsCashInRolling": "Y",
				"RecStatus": "A",
				"UpdBy":"10",
				"RecordState":"I"}',
			0,0,'','Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
		SELECT * FROM dbo.AgentProfileOverdueMarkerSet WHERE UpdDT > @sNow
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
		INTO #sBaseDataSet_ProcessAgentProfileOverdueMarkerSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_ProcessAgentProfileOverdueMarkerSet sbdssrt)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, ''),
				@sLastUpdDT = ISNULL(bds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource=ISNULL(bds.UpdDataSource,'')
			FROM #sBaseDataSet_ProcessAgentProfileOverdueMarkerSet bds
		END
		---------- END Base Param------------------------------------

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileOverdueMarkerSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
		CREATE  TABLE #sDataSet_SetProcessAgentProfileOverdueMarkerSet( RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1),
		            RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)); 
        --UI/API直接更新的列表 2019-07-09
		CREATE  TABLE #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update( RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1),
		            RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)); 

		INSERT INTO #sDataSet_SetProcessAgentProfileOverdueMarkerSet
		     (RowNum,
			 RowID,
			 CrtTimestamp,
			 AgentCodeIn,
			 IsOverdueMarkerNotify,
			 IOUOverdueDay,
			 OverIOUAmt,
			 IsChipBNotify,
			 IsReturnIOUNotify,
			 IsCashInRolling,
			 RecStatus,
			 UpdBy,
			 UpdDT,
			 RecordState)
		     SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
			 RowID,
			 CrtTimestamp,
			 AgentCodeIn,
			 IsOverdueMarkerNotify,
			 IOUOverdueDay,
			 OverIOUAmt,
			 IsChipBNotify,
			 IsReturnIOUNotify,
			 IsCashInRolling,
			 RecStatus,
			 UpdBy,
			 UpdDT,
			 RecordState
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));  
		       
        BEGIN TRY	  

			IF ISNULL(@pErrMsg,'') = '' AND  NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.RecordState IN('I','U','D'))
			BEGIN
				SET @pErrMsg = N'RecordState Must be I/U/D';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.IsOverdueMarkerNotify NOT  IN('Y','N'))
			BEGIN	
                SET @pErrMsg = N'IsOverdueMarkerNotify must be ''Y'' or ''N''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE  ds.IsChipBNotify NOT  IN('Y','N'))
			BEGIN	
                SET @pErrMsg = N'IsChipBNotify must be ''Y'' or ''N''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.IsReturnIOUNotify NOT  IN('Y','N'))
			BEGIN	
                SET @pErrMsg = N'IsReturnIOUNotify must be ''Y'' or ''N''';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.IsCashInRolling NOT  IN('Y','N'))
			BEGIN	
                SET @pErrMsg = N'IsCashInRolling must be ''Y'' or ''N''';
			END
			--2019-08-06 14:19:11 IsOverdueMarkerNotify = 'Y'時才需要Check IOUOverdueDay,OverIOUAmt > 0
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.IsOverdueMarkerNotify = 'Y' AND  ISNULL(ds.IOUOverdueDay,0) <= 0)
			BEGIN	
                SET @pErrMsg = N'IOUOverdueDay must be greater than zero';
			END

			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds WHERE ds.IsOverdueMarkerNotify = 'Y' AND  ISNULL(ds.OverIOUAmt,0) <= 0)
			BEGIN	
                SET @pErrMsg = N'OverIOUAmt must be greater than zero';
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
			--沒有記錄更改, 就更新一條, 以知道有更新過
			 IF NOT  EXISTS(SELECT 1 FROM 
			  	    #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds
							   LEFT JOIN dbo.AgentProfileOverdueMarkerSet apoms ON ds.RowID = apoms.RowID AND ds.AgentCodeIn = apoms.AgentCodeIn AND ds.IsOverdueMarkerNotify = apoms.IsOverdueMarkerNotify AND
							   ds.IOUOverdueDay = apoms.IOUOverdueDay AND ds.OverIOUAmt = apoms.OverIOUAmt AND ds.IsChipBNotify = apoms.IsChipBNotify AND
							   ds.IsReturnIOUNotify = apoms.IsReturnIOUNotify AND ds.IsCashInRolling = apoms.IsCashInRolling 
							 WHERE ds.RecordState IN('I','D') OR apoms.RowID IS  NULL )--沒有新增, 並且要更新的完成一致
				BEGIN
					INSERT INTO #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update(
							RowNum,RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay,OverIOUAmt, IsChipBNotify, IsReturnIOUNotify, 
							IsCashInRolling, RecStatus, RecKey, 
							UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
					SELECT TOP 1 ds.RowNum,
						 ds.RowID,
						 apoms.CrtTimestamp,
						 ds.AgentCodeIn,
						 ds.IsOverdueMarkerNotify,
						 ds.IOUOverdueDay,
						 ds.OverIOUAmt,
						 ds.IsChipBNotify,
						 ds.IsReturnIOUNotify,
						 ds.IsCashInRolling,
						 ds.RecStatus,
						 ds.RecKey,
						 UpdDataSource = @sUpdDataSource,
						 UpdDataAction = 0,--直接更新
						 UpdUUID = @sUUID,
						 ds.UpdBy,
						 apoms.UpdDT,
						 ds.RecordState
					FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds
					LEFT JOIN  dbo.AgentProfileOverdueMarkerSet apoms ON apoms.RowID = ds.RowID 
						
				END 
				ELSE
				BEGIN
				    INSERT INTO #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update(
							RowNum,RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify,IOUOverdueDay, OverIOUAmt, IsChipBNotify, IsReturnIOUNotify, 
							IsCashInRolling, RecStatus, RecKey, 
							UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
					SELECT TOP 1 ds.RowNum,
					     ds.RowID,
						 apoms.CrtTimestamp,
						 ds.AgentCodeIn,
						 ds.IsOverdueMarkerNotify,
						 ds.IOUOverdueDay,
						 ds.OverIOUAmt,
						 ds.IsChipBNotify,
						 ds.IsReturnIOUNotify,
						 ds.IsCashInRolling,
						 ds.RecStatus,
						 RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE ds.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
						 UpdDataSource = @sUpdDataSource,
						 UpdDataAction = 1,--直接更新
						 UpdUUID = @sUUID,
						 ds.UpdBy,
						 apoms.UpdDT,
						 ds.RecordState
					FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet ds
					LEFT JOIN  dbo.AgentProfileOverdueMarkerSet apoms ON apoms.RowID = ds.RowID 
					
				END
				
				SELECT @pJson  = (
					SELECT  ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn,ds.IsOverdueMarkerNotify,ds.IOUOverdueDay ,ds.OverIOUAmt,
					 ds.IsChipBNotify, ds.IsReturnIOUNotify, ds.IsCashInRolling, ds.RecStatus, ds.RecKey,
						ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT, ds.RecordState  
					  FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update ds 
					  FOR JSON PATH
				);

				--2019-07-09 寫入log
				----------***Log Param***--------------------------------------
				DECLARE @sRecBaseJson NVARCHAR(max), --Log Header: SpName,UpdUUID,UpdDataSource,LogGroup,UpdPlatform,RecTable
				        @sOldJson NVARCHAR(MAX),
						@sNewJson NVARCHAR(MAX),
						@sRecSpName VARCHAR(100) = OBJECT_NAME(@@PROCID);
                SELECT @sRecBaseJson = (
					SELECT SpName = @sRecSpName, UpdUUID = @sUUID, UpdDataSource = @sUpdDataSource
						FOR JSON PATH							
				);
				SELECT @sOldJson = (
					SELECT apoms.RowID, apoms.CrtTimestamp, apoms.AgentCodeIn,apoms.IsOverdueMarkerNotify,apoms.IOUOverdueDay,
						 apoms.OverIOUAmt,apoms.IsChipBNotify,apoms.IsReturnIOUNotify,apoms.IsCashInRolling,apoms.RecStatus,apoms.RecKey,
						 apoms.UpdDataSource, apoms.UpdDataAction, apoms.UpdUUID, apoms.UpdBy, apoms.UpdDT 
						FROM dbo.AgentProfileOverdueMarkerSet apoms
						INNER JOIN #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update ds ON apoms.RowID = ds.RowID
						WHERE ds.RecordState = 'U'
						FOR JSON PATH
				);
				
				----------***End Log Param***--------------------------------------
					      
				EXEC spa.SetAgentProfileOverdueMarkerSet @pBaseJson = @pBaseJson,             -- nvarchar(max)
				                                         @pJson = @pJson,                 -- nvarchar(max)
				                                         @pMainCompNo = @pMainCompNo,             -- int
				                                         @pReturnResultSet = @pReturnResultSet,       -- char(1)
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
				
				----------***Log WriteLog***--------------------------------------
				--Update RowID When RecordState = 'I'
			   UPDATE ds
				  SET ds.RowID = apoms.RowID
				  FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update ds
				  INNER JOIN  dbo.AgentProfileOverdueMarkerSet apoms ON ds.RecKey = apoms.RecKey
				  WHERE ds.RecordState = 'I'

               SELECT @sNewJson = (SELECT  ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn,ds.IsOverdueMarkerNotify,ds.IOUOverdueDay , ds.OverIOUAmt,
					   ds.IsChipBNotify, ds.IsReturnIOUNotify, ds.IsCashInRolling, ds.RecStatus, ds.RecKey,
					   ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT, ds.RecordState 
					  FROM #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update ds 
					  FOR JSON PATH
				);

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
        
        IF OBJECT_ID('tempdb..#sBaseDataSet_ProcessAgentProfileOverdueMarkerSet') IS NOT NULL
            DROP TABLE #sBaseDataSet_ProcessAgentProfileOverdueMarkerSet;
        IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileOverdueMarkerSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileOverdueMarkerSet;
		 IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileOverdueMarkerSet_update') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileOverdueMarkerSet_update;
    END;

GO
