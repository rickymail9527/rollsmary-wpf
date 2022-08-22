SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [apiSet].[SUN_SetAgentProfileBPlayRatioComp]
(
   /*
	 API>SC 1.1.14 Set Agent Profile BPlayRatioComp B仔佔成-地區   保存
	 2019-06-27 加check,股東才可以進行APP設定
	 2019-06-30 22:00 加上Log到SpLog  ***s***
	 2019-07-01 10:30 更改寫Log的方式  ***s***
	 2019-07-01 18:00 如果Update時，有T的記錄，改T為A，而不新增
	 2019-07-10 16:10 加上UpdDataSource
	 2019-08-04 11:18:09 Rename Temp Table Name
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,  
	  @pReturnResultSet CHAR(1) = 'N',    
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

	/*	--Example Call SP  
	  	 DECLARE   @pErrCode INT = 0 ,
	     @pErrMsg NVARCHAR(200);
		EXEC [apiSet].[SUN_SetAgentProfileBPlayRatioComp]
		N'{
			"TestMode": "0",
			"NonceToken": "",
			"LastUpdDT": "2019-06-20 11:33:23.46"
			}',
		N'[{"AgentCodeIn":"1000010180",
			"ProfileTranType":"D",
			"LocationGrp":"mac01",
			"UseAdvanced":"Y",
			"CommList":[{ 
				"CompNo":10,
				"CageCodeIn":"1000000001",
				"CanBPlayMaxRatio":"Y"},
				{ 
				"CompNo":23,
				"CageCodeIn":"2300000001",
				"CanBPlayMaxRatio":"Y" }]
			}]',
			'N',@pErrCode OUTPUT, @pErrMsg OUTPUT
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
		INTO #sBaseDataSet_SUN_SetAgentProfileBPlayRatio
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SUN_SetAgentProfileBPlayRatio ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_SUN_SetAgentProfileBPlayRatio ds
		END
		---------- END Base Param------------------------------------
    
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SUN_SetAgentProfileBPlayRatioComp
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        

		UPDATE #sDataSet_SUN_SetAgentProfileBPlayRatioComp SET BaseLevel = 2,CompNo = 0,CageCodeIn ='',RecStatus = 'A'

		IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp WHERE UseAdvanced = 'Y') BEGIN
			SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
					*
			INTO    #sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList
			FROM    
				OPENJSON(@pJson,'$[0].CommList')		
			WITH (
			 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, 
			 UseAdvanced VARCHAR(1) N'$.UseAdvancedComp', 
			 LocationGrp VARCHAR(15),
			 CompNo INT N'$.CompNo', 
			 CageCodeIn VARCHAR(14) N'$.CageCodeIn', 
			 CanBPlayMaxRatio VARCHAR(1) N'$.CanBPlayMaxRatio', 
			 RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));  

			 INSERT INTO #sDataSet_SUN_SetAgentProfileBPlayRatioComp(AgentCodeIn,ProfileTranType,BaseLevel,UseAdvanced,LocationGrp,CanBPlayMaxRatio,CompNo,CageCodeIn,RecStatus)
			 SELECT d.AgentCodeIn,d.ProfileTranType,BaseLevel = 3,dc.UseAdvanced,d.LocationGrp,dc.CanBPlayMaxRatio, dc.CompNo, dc.CageCodeIn,RecStatus = 'A'--CASE WHEN d.UseAdvanced = 'N' THEN 'T' ELSE 'A' END
			 FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList dc
			 LEFT JOIN #sDataSet_SUN_SetAgentProfileBPlayRatioComp d ON 1=1     
        END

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

			--股東才可以進行APP設定
			IF EXISTS(SELECT 1 FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,(CASE WHEN ds.ProfileTranType = 'D' THEN 'N' ELSE 'Y' END)) = 'N')
			BEGIN
			    SET @pErrCode = 1000;
				SET @pErrMsg = N'不是股東,或上線不是股東,不能APP進行修改'
				RAISERROR(@pErrMsg,16,1);
			END

			IF [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet]((SELECT AgentCodeIn FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp WHERE BaseLevel = 2),(SELECT CASE WHEN ProfileTranType = 'I' THEN 'Y' ELSE 'N' END FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp WHERE BaseLevel = 2)) ='N' BEGIN
			    SET  @pErrCode = 1000;
				SET  @pErrMsg = N'該戶口或上線沒有開啟APP設定';
				RAISERROR(@pErrMsg,16,1);
			END

        	DECLARE @sProcessJson  NVARCHAR(MAX);
            SELECT @sProcessJson =  (SELECT * FROM (
				SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, tem.ProfileTranType, tem.BaseLevel,
					   CASE tem.BaseLevel WHEN 2 THEN tem.UseAdvanced ELSE ISNULL(ap.UseAdvanced,'N') END AS UseAdvanced, 
					   tem.LocationGrp, tem.CompNo, tem.CageCodeIn, CASE tem.BaseLevel WHEN 2 THEN ISNULL(ap.CanBPlayMaxRatio,'N') ELSE tem.CanBPlayMaxRatio END AS CanBPlayMaxRatio,
					   tem.RecStatus, UpdBy = 0, tem.UpdDT, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
				FROM #sDataSet_SUN_SetAgentProfileBPlayRatioComp tem
				LEFT JOIN [dbo].[AgentProfileBPlayRatio] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType AND ap.LocationGrp = tem.LocationGrp 
														   AND ap.BaseLevel=tem.BaseLevel AND ap.CompNo=tem.CompNo  AND ap.CageCodeIn=tem.CageCodeIn  --AND ap.RecStatus = 'A' 
            UNION ALL 
			   --如果最頂層沒有啟用進階設定，把下層設置為T
			   SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.BaseLevel, ap.UseAdvanced, ap.LocationGrp, ap.CompNo, ap.CageCodeIn, 
			          ap.CanBPlayMaxRatio, RecStatus = 'T', ap.UpdBy, ap.UpdDT,RecordState ='U' 
			   FROM [dbo].[AgentProfileBPlayRatio] ap 
			   INNER JOIN #sDataSet_SUN_SetAgentProfileBPlayRatioComp tem ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType  AND ap.LocationGrp = tem.LocationGrp AND tem.BaseLevel = '2' AND tem.UseAdvanced = 'N'
			   WHERE ap.BaseLevel = 3 AND ap.RecStatus = 'A'
			) AS data
			FOR JSON PATH);

			--2019-07-10 16:10 加上UpdDataSource
			SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource ='APPS_SC_SET_AG_BPLAYRATIO_COMP'
						FOR JSON PATH
				) ;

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

		--------Log Json SP Param  ***s***---------
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @pSpName = @sSpName,    -- varchar(100)
		                        @pBaseJson = @pBaseJson, -- nvarchar(max)
		                        @pJson = @pJson,     -- nvarchar(max)
		                        @pLogErrCode = @pErrCode, -- Only Log,不會OUTPUT
		                        @pLogErrMsg = @pErrMsg    -- Only Log,不會 OUTPUT
        ---------END Log Json Sp Param-------------------------------

		IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileBPlayRatioComp') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileBPlayRatioComp;
        IF OBJECT_ID('tempdb..#sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList') IS NOT NULL
            DROP TABLE #sDataSet_SUN_SetAgentProfileBPlayRatioComp_CommList;
END

GO
