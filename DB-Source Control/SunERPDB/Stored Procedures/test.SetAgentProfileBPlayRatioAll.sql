SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROC [test].[SetAgentProfileBPlayRatioAll]
(
   /*
	 B仔佔成 保存

	 DECLARE   @pErrCode INT = 0 ,
	     @pErrMsg NVARCHAR(200);
	EXEC [test].[SetAgentProfileBPlayRatioAll]
	N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'[{"AgentCodeIn":"1000010180",
		"ProfileTranType":"D",
		"BaseLevel":1,
		"LocationGrp":"mac01",
		"UseAdvanced":"Y",
		"CompNo":10,
		"CageCodeIn":"1000000001",
		"CanBPlayMaxRatio":"Y"
		}]',
		'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
	  SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,  
	  @pReturnResultSet CHAR(1) = 'N',    
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileBPlayRatio', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sRuningIndex       INT = 1,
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
    
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SUN_SetAgentProfileBPlayRatioComp
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF(SELECT COUNT(*) FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp) = 0
			BEGIN
				SET  @pErrCode = 1000;
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
				RAISERROR(@pErrMsg,16,1);
			END  

			IF [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet]((SELECT TOP 1 AgentCodeIn FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp),(SELECT TOP 1 CASE WHEN ProfileTranType = 'I' THEN 'Y' ELSE 'N' END FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp)) ='N' BEGIN
			    SET  @pErrCode = 1000;
				SET  @pErrMsg = N'該戶口或上線沒有開啟APP設定';
				RAISERROR(@pErrMsg,16,1);
			END

        	DECLARE @sProcessJson  NVARCHAR(MAX);
            SELECT @sProcessJson =  (SELECT * FROM (
				SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, tem.ProfileTranType, tem.BaseLevel,
					   tem.UseAdvanced , 
					   tem.LocationGrp, tem.CompNo, tem.CageCodeIn, tem.CanBPlayMaxRatio,
					   RecStatus = 'A', UpdBy = 0, UpdDT = @sNow, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
				FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp tem
				LEFT JOIN [dbo].[AgentProfileBPlayRatio] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType AND ap.LocationGrp = tem.LocationGrp 
														   AND ap.BaseLevel=tem.BaseLevel AND ap.CompNo=tem.CompNo  AND ap.CageCodeIn=tem.CageCodeIn  AND ap.RecStatus = 'A' 
            UNION ALL
              --如果最頂層沒有啟用進階設定，把下層設置為T
			   SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.BaseLevel, ap.UseAdvanced, ap.LocationGrp, ap.CompNo, ap.CageCodeIn, 
			          ap.CanBPlayMaxRatio, RecStatus = 'T', ap.UpdBy, ap.UpdDT,RecordState ='U' 
			   FROM [dbo].[AgentProfileBPlayRatio] ap 
			   INNER JOIN  #sDataSet_SUN_SetAgentProfileBPlayRatioComp tem ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType AND tem.LocationGrp = 'all' AND tem.UseAdvanced = 'N'
			   WHERE ap.RecStatus = 'A' AND ap.BaseLevel = 2
            UNION ALL 
			   --如果最頂層沒有啟用進階設定，把下層設置為T
			   SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.BaseLevel, ap.UseAdvanced, ap.LocationGrp, ap.CompNo, ap.CageCodeIn, 
			          ap.CanBPlayMaxRatio, RecStatus = 'T', ap.UpdBy, ap.UpdDT,RecordState ='U' 
			   FROM [dbo].[AgentProfileBPlayRatio] ap 
			   INNER JOIN #sDataSet_SUN_SetAgentProfileBPlayRatioComp tem ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType  AND ap.LocationGrp = tem.LocationGrp AND tem.BaseLevel = '2' AND tem.UseAdvanced = 'N'
			   WHERE ap.BaseLevel = 3 AND ap.RecStatus = 'A'
			) AS data
			FOR JSON PATH);

			EXEC [spa].[SetProcessAgentProfileBPlayRatio] @pBaseJson, @sProcessJson,0,@pReturnResultSet ,@pErrCode OUTPUT,@pErrMsg OUTPUT;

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

		IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileBPlayRatioComp') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileBPlayRatioComp;
        IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList;
END

GO
