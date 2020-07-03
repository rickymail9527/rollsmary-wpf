SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentProfileCommSetVersion]
    (
	/*
	版面: OP#30231 個人化Phase2 佣金設定Version QueProcs call的SP
	2019-07-10 Create
	2019-07-12 14:30 將參數改為json格式
	2019-07-15 整理&修改佣金設定Version SP ***s***
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

	  /*   
		DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
		DECLARE   @pErrCode INT = 0 ,
					 @pErrMsg NVARCHAR(200);
			exec  [spa].[SetProcessAgentProfileCommSetVersion]
				N'{
						"TestMode": "0",
						"NonceToken": "",
						"LastUpdDT": "2019-06-20 11:33:23.46"
					}',
				N'{
						"AgentCodeIn": "1000010183",
						"EnableAppsSetting": "Y",
						"UpdBy":"0"
						}',
				10,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
			SELECT @pErrCode AS ErrCode, @pErrMsg AS ErrMsg
			SELECT * FROM dbo.AgentProfileSet WHERE UpdDT > @sNow
	  */
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


	DECLARE @sBeginTranCount INT = 0,
	        @sThisTableName VARCHAR(50) = 'AgentProfileCommSetVersion' ,
            @sRecCount		INT = 0,
			@sRID			BIGINT  ,
			@sStartRID      BIGINT,
			@sRowID			BIGINT = 0,
			@sNow			DATETIME2 = dbo.fnUTC8Now();

	DECLARE @sUpdUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'APC')

	CREATE TABLE  #sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion(
		AgentCodeIn VARCHAR(14),
		EnableAppsSetting VARCHAR(1),
		UpdBy VARCHAR(20)
	 )	
	CREATE TABLE #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion (
				RowNum INT IDENTITY(1,1),
				RowID BIGINT, --Auto Gen
				AgentCodeIn VARCHAR(14),
				UpLvlAgentCodeIn VARCHAR(14),
				ProfileTranType VARCHAR(5),
				CommSetVersion INT,
				EnableAppsSetting VARCHAR(1),
				UpdBy BIGINT
			);
	
	----------CageYearNext, & CageMonthNext -----------------------------------
	DECLARE @sCageYearTemp VARCHAR(4) = DATEPART(YEAR ,@sNow),
				@sCageMonthTemp VARCHAR(2) =RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
				@sCageYearNext VARCHAR(4), ---下個月(年)
				@sCageMonthNext  VARCHAR(2);---下個月(月)
			--用mSettlePeriod的中央賬房拿Year, Month
	SELECT  @sCageYearTemp =  msp.wYear, @sCageMonthTemp= msp.wMonth
	FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
	WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

	IF CONVERT(int,@sCageMonthTemp) = 12
	BEGIN 
		SELECT @sCageYearNext = CONVERT(VARCHAR(4), CONVERT(int,@sCageYearTemp) + 1);
		SELECT @sCageMonthNext =  '01'
	END
	ELSE
	BEGIN
		SELECT @sCageYearNext = @sCageYearTemp;
    	SELECT @sCageMonthNext = RIGHT('0'+CONVERT(VARCHAR, CONVERT(int,@sCageMonthTemp) + 1),2) ;
	END
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
	----------END CageYearNext, & CageMonthNext -----------------------------------
        
	SET @sBeginTranCount = @@trancount;

	----------Base Param------------------------------------
	DECLARE 
		@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sNonceToken VARCHAR(64) = '',			
		@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

	SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileCommSetVersion
	FROM 
			OPENJSON(@pBaseJson) 
	WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileCommSetVersion ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_SetProcessAgentProfileCommSetVersion ds
	END
	---------- END Base Param------------------------------------



	BEGIN TRY
		IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;

		  --from Json
		  INSERT INTO #sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion(AgentCodeIn, EnableAppsSetting, UpdBy)
			SELECT AgentCodeIn, EnableAppsSetting, UpdBy
			 FROM 
				OPENJSON(@pJson) 
			 WITH(
				AgentCodeIn VARCHAR(14),
				EnableAppsSetting VARCHAR(1),
				UpdBy VARCHAR(20)
			 );


			--股東預設/本戶
			INSERT INTO #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion(AgentCodeIn, UpLvlAgentCodeIn, ProfileTranType, CommSetVersion, EnableAppsSetting,UpdBy) 
				SELECT apcs.AgentCodeIn,apcs.AgentCodeIn,apcs.ProfileTranType,NULL,ds.EnableAppsSetting,MAX(ds.UpdBy)
				FROM #sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion ds
				INNER JOIN  dbo.AgentProfileCommSet apcs WITH(NOLOCK) ON ds.AgentCodeIn = apcs.AgentCodeIn AND apcs.ProfileTranType IN('D','I')
				WHERE apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.RecStatus = 'A'
				GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,ds.EnableAppsSetting


			--下線
			INSERT INTO #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion(AgentCodeIn, UpLvlAgentCodeIn, ProfileTranType, CommSetVersion, EnableAppsSetting,UpdBy) 
				SELECT apcs.AgentCodeIn,ma.wUpLvlAgentCodeIn,apcs.ProfileTranType,NULL,ds.EnableAppsSetting,MAX(ds.UpdBy)
				FROM dbo.AgentProfileCommSet apcs 
				INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON apcs.AgentCodeIn = ma.wAgentCodeIn 
				INNER JOIN #sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion ds WITH(NOLOCK) ON ds.AgentCodeIn = ma.wUpLvlAgentCodeIn				
				WHERE apcs.RecStatus = 'A' --AND apcs.ProfileTranType = 'I' 
				   AND 	ma.wType = 'AGENT' AND ma.wStatus IN ('A','I') 
				   AND apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext  
				   AND apcs.AgentCodeIn <> ma.wUpLvlAgentCodeIn	

				GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,ma.wUpLvlAgentCodeIn,ds.EnableAppsSetting

           --CommSetVersion
		   ;WITH cteCommSetVersion AS (
		   	SELECT apcsv.AgentCodeIn,apcsv.UpLvlAgentCodeIn, apcsv.ProfileTranType,MAX(apcsv.CommSetVersion) AS MaxCommSetVersion
			FROM dbo.AgentProfileCommSetVersion apcsv 
			  INNER JOIN #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion ds ON ds.AgentCodeIn = apcsv.AgentCodeIn AND ds.UpLvlAgentCodeIn = apcsv.UpLvlAgentCodeIn 
					AND apcsv.CageYear = @sCageYearNext AND apcsv.CageMonth = @sCageMonthNext 
			GROUP BY apcsv.AgentCodeIn,apcsv.UpLvlAgentCodeIn, apcsv.ProfileTranType
		   )
           UPDATE ds
				SET ds.CommSetVersion  = ISNULL(csv.MaxCommSetVersion,0) + 1
				FROM #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion ds
				LEFT JOIN  cteCommSetVersion csv ON ds.AgentCodeIn = csv.AgentCodeIn AND ds.UpLvlAgentCodeIn = csv.UpLvlAgentCodeIn AND ds.ProfileTranType = csv.ProfileTranType
		
		   SET  @sRecCount = 0;
		   SELECT  @sRecCount = COUNT(1) FROM #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion;

		   EXEC spa.GetRowID_Mut @pCompNo = @pMainCompNo, -- int
		      @pTableName ='AgentProfileCommSetVersion', -- varchar(50)
		      @pRecNum = @sRecCount, -- bigint
		      @pReturnRID = @sRID  OUTPUT -- bigint

			SELECT @sStartRID = @sRID - @sRecCount;
			
			;WITH cteRowIDList AS (
					SELECT RowID = @sStartRID + (ROW_NUMBER() OVER(ORDER BY ds.RowNum)),ds.RowNum
					  FROM #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion ds 
			)
			UPDATE ds
				 SET ds.RowID = r.RowID
			  	FROM #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion ds 
				INNER  JOIN  cteRowIDList r ON ds.RowNum = r.RowNum

           --Insert AgentProfileCommSetVersion
			INSERT INTO dbo.AgentProfileCommSetVersion(RowID, CrtTimestamp, AgentCodeIn, UpLvlAgentCodeIn, ProfileTranType, 
				CageYear, CageMonth, CommSetVersion, EnableAppsSetting, UpdUUID, UpdBy, UpdDT)
		       SELECT ds.RowID, @sNow,ds.AgentCodeIn, ds.UpLvlAgentCodeIn, ds.ProfileTranType, 
			        @sCageYearNext,@sCageMonthNext,
					ds.CommSetVersion, ds.EnableAppsSetting,@sUpdUUID, ds.UpdBy, @sNow
			      FROM #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion	ds
		  
		  -- Insert Dtl
		  ;WITH cteCommSetDtl AS (
			 SELECT  acsv.RowID AS AgentProfileCommSetVersionRID,apcs.CrtTimestamp, apcs.AgentCodeIn, apcs.ProfileTranType, apcs.CageYear, apcs.CageMonth, apcs.BaseLevel, apcs.RollTypeGroup,
			 apcs.LocationGrp, apcs.CompNo, apcs.CageCodeIn, apcs.CurrCode, apcs.UseAdvanced, apcs.CommRate, apcs.HavePoint, 
			 apcs.RecStatus, apcs.RecKey, apcs.UpdDataSource, apcs.UpdDataAction, apcs.UpdUUID, apcs.UpdBy, apcs.UpdDT
				FROM dbo.AgentProfileCommSet apcs
				INNER JOIN  #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion acsv ON acsv.AgentCodeIn = apcs.AgentCodeIn AND acsv.ProfileTranType = apcs.ProfileTranType
			    WHERE apcs.CageYear  = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.RecStatus = 'A'
		  )
		  INSERT INTO dbo.AgentProfileCommSetVersionDtl(CrtTimestamp,OrgCrtTimestamp, AgentProfileCommSetVersionRID, AgentCodeIn, ProfileTranType, CageYear, CageMonth, 
		    BaseLevel, RollTypeGroup, LocationGrp, CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, RecKey, UpdDataSource, UpdDataAction,OrgUpdUUID, UpdUUID, UpdBy,OrgUpdDT ,UpdDT)
		   SELECT @sNow,CrtTimestamp, AgentProfileCommSetVersionRID, AgentCodeIn, ProfileTranType, CageYear, CageMonth, BaseLevel, RollTypeGroup, LocationGrp, CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID,@sUpdUUID, UpdBy, UpdDT,@sNow
			  FROM cteCommSetDtl dtl;	     
		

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
					--EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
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

		IF OBJECT_ID('tempdb..#sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion') IS NOT NULL
            DROP TABLE #sAgentProfileSetEnableAppsSetting_SetProcessAgentProfileCommSetVersion;
		IF OBJECT_ID('tempdb..#sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion') IS NOT NULL
			DROP TABLE  #sAgentProfileCommSetVersion_SetProcessAgentProfileCommSetVersion;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileCommSetVersion') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetProcessAgentProfileCommSetVersion;

    END;
GO
