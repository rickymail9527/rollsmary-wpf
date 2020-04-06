SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [test].[SUN_SetAgentProfileOverdueMarkerSet]
(
	/*
	 版面: SC1.1e2 SetAgentProfileOverdueMarkerSet 儲存下線過期出碼通知 
	 OP#30231 SunFinance 股東下線管理 API(個人化修改Phase2) 

	 2019-06-19 修改XML爲JSON, 加上SetProcessAgentProfileOverdueMarkerSet處理Logic

	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	  DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
		exec  [test].[SUN_SetAgentProfileOverdueMarkerSet]
	       N'{"AgentCodeIn": "1000010180",
				"IsOverdueMarkerNotify": "Y",
				"IOUOverdueDay": 12,
				"OverIOUAmout": 123,
				"IsChipBNotify": "Y",
				"IsReturnIOUNotify": "Y",
				"IsCashInRolling": "Y"}',
	        0,@pErrCode OUTPUT, @pErrMsg OUTPUT
      SELECT @pErrCode AS pErrCode, @pErrMsg AS pErrMsg 
	  SELECT * FROM dbo.AgentProfileOverdueMarkerSet WHERE UpdDT > @sNow

	*/
     @pJson NVARCHAR(MAX) , --AgentProfileOverdueMarkerSet Table相關Field的Json 
	 @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
     @pErrCode INT = 0 OUTPUT ,
     @pErrMsg NVARCHAR(200) OUTPUT
)
AS
  BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
		DECLARE @sBeginTranCount	INT = 0 ,
				@sUpdateJson NVARCHAR(MAX);

		SET @sBeginTranCount = @@trancount;
		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SunSetAgentProfileOverdueMarkerSet
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmout NUMERIC, IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
      
		BEGIN TRY	
		    ---2019-06-19看需要再修改相應的@pJson Value處理 &  API特別的Check
			--- 通用的Check已經加在SetProcess, 以方便其他地方(React頁面/其他頁面/API)用

			UPDATE ds
				SET RecordState = 'U', 
					RowID = apom.RowID, 
					UpdBy = 0,
					RecStatus = apom.RecStatus
			FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet  ds
			INNER JOIN dbo.AgentProfileOverdueMarkerSet apom ON ds.AgentCodeIn = apom.AgentCodeIn AND apom.RecStatus = 'A'

			UPDATE ds
				SET RecordState = 'I', 
					RowID = 0,
					UpdBy = 0,
					RecStatus = 'A'
			FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet  ds
			WHERE ds.RecordState IS NULL;


			SELECT @sUpdateJson = (
				SELECT *  FROM #sDataSet_SunSetAgentProfileOverdueMarkerSet ds FOR JSON PATH  
			);

			EXEC spa.SetProcessAgentProfileOverdueMarkerSet @pJson = @sUpdateJson,                 -- nvarchar(max)
		                                                  @pMainCompNo = 10,    -- API 設置10
		                                                  @pTestMode = @pTestMode,               -- int
		                                                  @pNonceToken = '',            -- varchar(64)
		                                                  @pReturnResultSet = 'N',       -- char(1)
		                                                  @pErrCode = @pErrCode OUTPUT, -- int
		                                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		  
 	     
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
		
		 IF OBJECT_ID('tempdb..#sDataSet_SunSetAgentProfileOverdueMarkerSet') IS NOT NULL
            DROP TABLE #sDataSet_SunSetAgentProfileOverdueMarkerSet;      
     
    END;
GO
