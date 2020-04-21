SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spa].[SetProcessUpdateCommissionSettingToAgentProfileCommSet]
(
/*
	版面:月結 --> 佣金設定 ->修改股東佣金 Sync to AgentProfileCommSet(Call by RollsMary.[spa].[SetSettleItemSet])
    OP#31524  Two way update commission setting 
	2019-07-30 12:28:15 Create SP 更新的是本月的
	2019-08-06 18:45:07  進階即UseAdvanced = 'Y'時 CommRate改爲0
	2019-08-29 15:37:10  [spa].[SetSettleItemSet]傳過來的CommRate可能會爲NULL, 加上ISNULL = 0 ***s***
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	  /*
	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	  DECLARE @pErrCode int, @pErrMsg nvarchar(100);
	  exec [spa].[SetProcessUpdateCommissionSettingToAgentProfileCommSet]
	  N'{
	  "TestMode":999,
	  "NonceToken":""	  
	  }',
	  N'[{"AgentCodeIn":"1000040392","LocationGrp":"mac01","CompNo":10,"CageCodeIn":"1000000001","CurrCode":"HKD","RollTypeGroup":"CASH","CommRate":200.0000,"HavePoint":"Y"},
		 {"AgentCodeIn":"1000040392","LocationGrp":"mac01","CompNo":10,"CageCodeIn":"1000000001","CurrCode":"HKD","RollTypeGroup":"CAPTITAL","CommRate":100.0000,"HavePoint":"Y"}]',
	  10,'N',@pErrCode OUTPUT, @pErrMsg output
	 SELECT 'Updated Result' AS Updated,* FROM dbo.AgentProfileCommSet WHERE UpdDT >= @sNow
	 SELECT 'Updated Result' AS Updated,* FROM dbo.AgentProfileCommSetHist WHERE UpdDT >= @sNow
se
	  
	  */
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	/*
	主要Logic
	1.取得Mary傳過來的佣金設定(第4層)
	2.相應取得第3,2,1層
	3.Check 是否存在Record, 有就Update, 沒有就Insert(RecordState = 'U'/'I')
	
	*/

	DECLARE @sBeginTranCount INT,
			@sUpdateJson NVARCHAR(MAX),
			@sNow	DATETIME2 = dbo.fnUTC8Now();

	----------CageYear, & CageMonth Mary 修改的是本月, 所以寫入CommSet也是用本月 -----------------------------------
	DECLARE @sCageYear VARCHAR(4) = DATEPART(YEAR, @sNow),
			@sCageMonth VARCHAR(2) = RIGHT('0' + CONVERT(VARCHAR,DATEPART(MONTH, @sNow)), 2);

    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0,
			@pErrMsg = '';

	--Create Table
	CREATE TABLE #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet(
					RowNum BIGINT IDENTITY(1, 1),
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
					CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
					HavePoint VARCHAR(1), RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)); 


	BEGIN TRY
		-- Log Json SP Param  ***s***
		DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog   @sSpName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT

		-- 修改的是本月, 所以寫入CommSet也是用本月
		SELECT  @sCageYear = msp.wYear, @sCageMonth = msp.wMonth
			FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
			WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
		
		
    	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			 
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource  VARCHAR(50)

		SELECT * 
		INTO #sBaseDataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50)
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource = ISNULL(ds.UpdDataSource,'')
			FROM #sBaseDataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds
		END
		---------- END Base Param------------------------------------

		IF @sTestMode = 999
		BEGIN
			SELECT @sTestMode AS TestModel, @sCageYear AS CageYear, @sCageMonth AS CageMonth

		END

		--讀取@pJson
		--Level 4
		--2019-08-29 15:37:10  [spa].[SetSettleItemSet]的CommRate可能會爲NULL, 加上ISNULL = 0 ***s***
		INSERT INTO #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, 
					LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus, RecKey,  UpdBy, UpdDT, RecordState)
			SELECT  RowID, CrtTimestamp, AgentCodeIn, ProfileTranType = 'I', BaseLevel = 4, UseAdvanced = 'N', 
				 LocationGrp, CompNo, CageCodeIn, CageYear = @sCageYear, CageMonth = @sCageMonth, CurrCode, RollTypeGroup, CommRate = ISNULL(CommRate,0), HavePoint, RecStatus = 'A', RecKey, UpdBy, UpdDT, RecordState
				FROM    
					OPENJSON(@pJson) 		
				WITH (
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
						CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
						HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)); 
		--2019-08-06 18:45:07  進階即UseAdvanced = 'Y'時 CommRate改爲0
       --Level 3要設置UseAdvanced = Y
	   	INSERT INTO #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, 
					LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus, RecKey,  UpdBy, UpdDT, RecordState)
			SELECT  RowID = 0, CrtTimestamp = NULL, AgentCodeIn, ProfileTranType = 'I', BaseLevel = 3, UseAdvanced = 'Y', 
				 LocationGrp, CompNo, CageCodeIn, CageYear = @sCageYear, CageMonth = @sCageMonth, CurrCode = '', RollTypeGroup, 
				 CommRate = 0, HavePoint = MAX(ds.HavePoint), RecStatus = 'A', RecKey = NULL, UpdBy = NULL, UpdDT=NULL, RecordState = NULL
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds
				WHERE ds.BaseLevel = 4
			GROUP BY ds.AgentCodeIn, ds.RollTypeGroup, ds.LocationGrp, ds.CompNo, ds.CageCodeIn

      --Level 2 要設置UseAdvanced = Y
	  INSERT INTO #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, 
					LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus, RecKey,  UpdBy, UpdDT, RecordState)
			SELECT  RowID = 0, CrtTimestamp = NULL, AgentCodeIn, ProfileTranType = 'I', BaseLevel = 2, UseAdvanced = 'Y', 
				 LocationGrp, CompNo = 0, CageCodeIn = '', CageYear = @sCageYear, CageMonth = @sCageMonth, CurrCode = '', RollTypeGroup, 
				 CommRate = 0, HavePoint = MAX(ds.HavePoint), RecStatus = 'A', RecKey = NULL, UpdBy = NULL, UpdDT=NULL, RecordState = NULL
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds
				WHERE ds.BaseLevel = 3
			GROUP BY ds.AgentCodeIn, ds.RollTypeGroup, ds.LocationGrp

	 --Level 1 要設置UseAdvanced = Y
	  INSERT INTO #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet( RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, 
					LocationGrp, CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus, RecKey,  UpdBy, UpdDT, RecordState)
			SELECT  RowID = 0, CrtTimestamp = NULL, AgentCodeIn, ProfileTranType = 'I', BaseLevel = 1, UseAdvanced = 'Y', 
				 LocationGrp = 'all', CompNo = 0, CageCodeIn = '', CageYear = @sCageYear, CageMonth = @sCageMonth, CurrCode = '', RollTypeGroup, 
				 CommRate = 0, HavePoint = MAX(ds.HavePoint), RecStatus = 'A', RecKey = NULL, UpdBy = NULL, UpdDT=NULL, RecordState = NULL
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds
				WHERE ds.BaseLevel = 3
			GROUP BY ds.AgentCodeIn, ds.RollTypeGroup

		--Level 4 Update的
		UPDATE ds
			SET RecordState = 'U', 
				CrtTimestamp = apcs.CrtTimestamp,
				RowID = apcs.RowID, 
				UpdBy = 0,
				RecStatus = apcs.RecStatus
		FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn AND apcs.CurrCode = ds.CurrCode
		WHERE ds.BaseLevel = 4 
		
		-- Level 4 Insert的
		UPDATE ds
			SET RecordState = 'I', 
				CrtTimestamp = @sNow,
				RowID = 0,
				UpdBy = 0,
				RecStatus = 'A'
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn AND apcs.CurrCode = ds.CurrCode
		WHERE ds.BaseLevel = 4 AND  apcs.RowID IS NULL;			   
		
		--Level 3  Update的
		UPDATE ds
			SET RecordState = 'U', 
				CrtTimestamp = apcs.CrtTimestamp,
				RowID = apcs.RowID, 
				UpdBy = 0,
				RecStatus = apcs.RecStatus
		FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn
		WHERE ds.BaseLevel = 3 
		
		--Level 3   Insert的
		UPDATE ds
			SET RecordState = 'I', 
				CrtTimestamp = @sNow,
				RowID = 0,
				UpdBy = 0,
				RecStatus = 'A'
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn
		WHERE ds.BaseLevel = 3 AND  apcs.RowID IS NULL;


		--Level 2 Update的
		UPDATE ds
			SET RecordState = 'U', 
				CrtTimestamp = apcs.CrtTimestamp,
				RowID = apcs.RowID, 
				UpdBy = 0,
				RecStatus = apcs.RecStatus
		FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
		WHERE ds.BaseLevel = 2
		
		--Level 2 Insert的
		UPDATE ds
			SET RecordState = 'I', 
				CrtTimestamp = @sNow,
				RowID = 0,
				UpdBy = 0,
				RecStatus = 'A'
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
		WHERE ds.BaseLevel = 2 AND apcs.RowID IS NULL;

		--Level 1 Update的
		UPDATE ds
			SET RecordState = 'U', 
				CrtTimestamp = apcs.CrtTimestamp,
				RowID = apcs.RowID, 
				UpdBy = 0,
				RecStatus = apcs.RecStatus
		FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
		WHERE ds.BaseLevel = 1

		--Level 1 Insert的
		UPDATE ds
			SET RecordState = 'I', 
				CrtTimestamp = @sNow,
				RowID = 0,
				UpdBy = 0,
				RecStatus = 'A'
			FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet  ds
		LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
				ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
				ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
		WHERE ds.BaseLevel = 1 AND apcs.RowID IS NULL;

	   IF @sTestMode = 999
	   BEGIN
			SELECT *  FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet;
	   END

	   --BaseJson
	    SELECT @pBaseJson = (
			SELECT TestMode =  @sTestMode,
					NonceToken = @sNonceToken,
					LastUpdDT = @sLastUpdDT,
					UpdDataSource = 'MARY_UPDATE_COMMISSION_SETTING'
				FOR JSON PATH);

		SELECT @sUpdateJson = (
				SELECT *
					FROM #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet ds
					WHERE ds.RecordState IN('I','U')
					ORDER BY ds.BaseLevel
					FOR JSON PATH
				);

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;	


		EXEC [spa].[SetProcessAgentProfileCommSet] @pBaseJson = @pBaseJson ,             -- nvarchar(max)
                                       @pJson = @sUpdateJson,                 -- nvarchar(max)
                                       @pMainCompNo = @pMainCompNo,             -- int
                                       @pReturnResultSet = @pReturnResultSet,       -- char(1)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		IF ISNULL(@pErrMsg,'') <> ''
		BEGIN
			RAISERROR(@pErrMsg,16,1);
		END	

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

				--Log Json SP Param  ***s***
				EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
            END;
        ELSE
            THROW;             			
                              
    END CATCH;


	IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet') IS NOT NULL
		DROP TABLE #sBaseDataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet;
	IF OBJECT_ID('tempdb..#DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet') IS NOT NULL
		DROP TABLE #DataSet_SetProcessUpdateCommissionSettingToAgentProfileCommSet;


END;
GO
