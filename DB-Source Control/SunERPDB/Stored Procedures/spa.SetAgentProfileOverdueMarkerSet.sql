SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentProfileOverdueMarkerSet](
	 @pBaseJson NVARCHAR(MAX),
	 @pJson NVARCHAR(MAX), --AgentProfileOverdueMarkerSet Table相關Field的Json 
	 @pMainCompNo INT, ---API 就用 10 	  
	 --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	 --@pNonceToken VARCHAR(64) = NULL,
	 @pReturnResultSet CHAR(1) = 'N', --Y/N  Y有Return RowID, N沒有Return 
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT

	 /*
		用於Table AgentProfileOverdueMarkerSet的通用SET, 不處理任何的Logic, Check的Logic的放到spa.SetProcessAgentProfileOverdueMarkerSet
		版面: OP#30231 個人化Phase2 下線過期出碼通知相關的Set 
		2019-06-19 XML修改爲Json
		2019-07-03 16:30 更改OverIOUAmt字段定義，應該是OverIOUAmt(18,4)  
		2019-07-09 加上UpdDataSource , UpdDataAction , UpdUUID 
		2019-07-09  RecKey處理
		 
		DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
		         @pErrMsg NVARCHAR(200);
			exec  [spa].[SetAgentProfileOverdueMarkerSet]
			N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-20 11:33:23.46"
				  }',
		     N'{
					"RowID": 99000000010036,
					"AgentCodeIn": "1000010180",
					"IsOverdueMarkerNotify": "Y",
					"IOUOverdueDay": 12,
					"OverIOUAmt": 123,
					"IsChipBNotify": "Y",
					"IsReturnIOUNotify": "Y",
					"IsCashInRolling": "Y",
					"RecStatus": "A",
					"RecKey": "4A97D113-0B36-44DD-9BFB-75A0DB9EC7EC",
					"UpdDataSource":"Demo",
		            "UpdDataAction":1,
		            "UpdUUID":"30003",
					"UpdBy":"0",
					"RecordState":"U"}',
		      0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileOverdueMarkerSet' ,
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
		INTO #sBaseDataSet_AgentProfileOverdueMarkerSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_AgentProfileOverdueMarkerSet sbdssrt)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(bds.TestMode, 0),
				@sNonceToken = ISNULL(bds.NonceToken, ''),
				@sLastUpdDT = ISNULL(bds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_AgentProfileOverdueMarkerSet bds
		END
		---------- END Base Param------------------------------------
        --2019-07-09 加上UpdDataSource , UpdDataAction , UpdUUID 

        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetAgentProfileOverdueMarkerSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileOverdueMarkerSet
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetAgentProfileOverdueMarkerSet
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetAgentProfileOverdueMarkerSet

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetAgentProfileOverdueMarkerSet
									 WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowID @pMainCompNo,@sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetAgentProfileOverdueMarkerSet
								SET RowID = @sRowID WHERE RowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[AgentProfileOverdueMarkerSet]
                            ( RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID,UpdBy, UpdDT)
                            SELECT RowID, dbo.fnUTC8Now() As CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus,  ISNULL(RecKey,''),ISNULL(UpdDataSource,''), ISNULL(UpdDataAction,1), ISNULL(UpdUUID,''), UpdBy, dbo.fnUTC8Now() AS UpdDT FROM #sDataSet_SetAgentProfileOverdueMarkerSet
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetAgentProfileOverdueMarkerSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE apoms_t  
					SET   
					   AgentCodeIn = tmp.AgentCodeIn,
					   IsOverdueMarkerNotify = tmp.IsOverdueMarkerNotify, 
					   IOUOverdueDay = tmp.IOUOverdueDay, 
					   OverIOUAmt = tmp.OverIOUAmt, 
					   IsChipBNotify = tmp.IsChipBNotify, 
					   IsReturnIOUNotify = tmp.IsReturnIOUNotify,
					   IsCashInRolling=tmp.IsCashInRolling,
					   RecStatus = tmp.RecStatus,
					   UpdDataSource = ISNULL(tmp.UpdDataSource,''),
					   UpdDataAction = ISNULL(tmp.UpdDataAction,1),
					   UpdUUID = ISNULL(tmp.UpdUUID,''),
					   UpdBy = tmp.UpdBy,
					   UpdDT = @sNow		
				   FROM [dbo].[AgentProfileOverdueMarkerSet] apoms_t INNER JOIN #sDataSet_SetAgentProfileOverdueMarkerSet tmp ON apoms_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetAgentProfileOverdueMarkerSet
						WHERE RecordState = 'D' )
                BEGIN			
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					UPDATE  apoms_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[AgentProfileOverdueMarkerSet] apoms_t
                            INNER JOIN #sDataSet_SetAgentProfileOverdueMarkerSet tmp ON apoms_t.RowID = tmp.RowID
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
				FROM #sDataSet_SetAgentProfileOverdueMarkerSet;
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
        
        IF OBJECT_ID('tempdb..#sDataSet_SetAgentProfileOverdueMarkerSet') IS NOT NULL
            DROP TABLE #sDataSet_SetAgentProfileOverdueMarkerSet;
    END;

GO
