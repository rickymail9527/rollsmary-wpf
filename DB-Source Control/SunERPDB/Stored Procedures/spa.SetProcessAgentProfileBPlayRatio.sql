SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetProcessAgentProfileBPlayRatio]
(   
   /*
	 B仔佔成 保存 
	 2019-07-10 加上UpdDataSource , UpdDataAction , UpdUUID ,RecKey
	 2019-07-11 call log

	 DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC [spa].[SetProcessAgentProfileBPlayRatio]
	N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46",
		"UpdDataSource":"APPS_SC_SET_AG_BPLAYRATIO"
	  }',
	N'{
		"RowID": 0,
		"CrtTimestamp": "2019-06-20 15:10:01.393",
		"AgentCodeIn": "10000101831",
		"ProfileTranType": "D",
		"BaseLevel": 1,
		"UseAdvanced": "Y",
		"LocationGrp": "mac01",
		"CompNo": 0,
		"CageCodeIn": "",
		"CanBPlayMaxRatio": "Y",
		"RecStatus": "A",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 15:10:01.393",
		"RecordState":"I"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	  SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,      
	  @pMainCompNo INT ,
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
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
			@sErrorInfo     NVARCHAR(150),--Error Info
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
		INTO #sBaseDataSet_SetProcessAgentProfileBPlayRatio
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50)  
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileBPlayRatio ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource=ISNULL(ds.UpdDataSource,'')
			FROM #sBaseDataSet_SetProcessAgentProfileBPlayRatio ds
		END
		---------- END Base Param------------------------------------

		CREATE  TABLE #sDataSet_SetProcessAgentProfileBPlayRatio(RowNum BIGINT,
			 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT,
			 UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1),
			 RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));
        
		--2019-07-10 UI/API直接更新的列表
		CREATE  TABLE #sDataSet_SetProcessAgentProfileBPlayRatio_Update(RowNum BIGINT,
			 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT,
			 UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1),
			 RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));
        
		 CREATE TABLE  #sCageList_SetProcessAgentProfileBPlayRatio
		   (
			  CompNo INT,
			  CageCodeIn VARCHAR(14),
			  LocationGrp VARCHAR(15)
		   );

		INSERT INTO #sDataSet_SetProcessAgentProfileBPlayRatio
        (
            RowNum,
            RowID,
            CrtTimestamp,
            AgentCodeIn,
            ProfileTranType,
            BaseLevel,
            UseAdvanced,
            LocationGrp,
            CompNo,
            CageCodeIn,
            CanBPlayMaxRatio,
            RecStatus,
            UpdBy,
            UpdDT,
            RecordState
        )
        SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
		    RowID,
            CrtTimestamp,
            AgentCodeIn,
            ProfileTranType,
            BaseLevel,
            UseAdvanced,
            LocationGrp,
            CompNo,
            CageCodeIn,
            ISNULL(CanBPlayMaxRatio,'N'),
            RecStatus,
            UpdBy,
            UpdDT,
            RecordState
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        
        -- Cage List 晨麗/COD/卡卡灣等所有地區公司
		;WITH cteCageList AS (	
			SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,mc.wLocationGrp AS LocationGrp
						FROM RollsMary.dbo.mCage  cg with(NoLock)
						INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
						WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0
				 )
				 INSERT INTO #sCageList_SetProcessAgentProfileBPlayRatio(CompNo, CageCodeIn, LocationGrp)
				  SELECT c.CompNo, c.CageCodeIn, c.LocationGrp  FROM cteCageList c

		BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

			--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio WHERE ISNULL(AgentCodeIn,'') = '' OR ISNULL(ProfileTranType,'') = '' OR BaseLevel IS NULL OR ISNULL(UseAdvanced,'') = '' OR ISNULL(LocationGrp,'') = '' OR ISNULL(RecStatus,'') = '')
			--    OR EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio WHERE BaseLevel = 2 AND ISNULL(CanBPlayMaxRatio,'') = '' )
			--	OR EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio WHERE BaseLevel = 3 AND ISNULL(CanBPlayMaxRatio,'') = '' AND ISNULL(CompNo,0) = 0 AND  ISNULL(CageCodeIn,'') = '' )
			--BEGIN
			--    SET @pErrCode = 1000;
			--	SET @pErrMsg = N'ERR_REQUIRED_ATTR_MISSING'
			--	RAISERROR(@pErrMsg,16,1);
			--END

			--Check Field RowID 
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio d
						  LEFT JOIN dbo.AgentProfileBPlayRatio ap ON d.AgentCodeIn = ap.AgentCodeIn AND d.ProfileTranType = ap.ProfileTranType AND d.BaseLevel = ap.BaseLevel AND d.LocationGrp = ap.LocationGrp AND ap.RecStatus = 'A'
						  WHERE (d.BaseLevel = 1 OR d.BaseLevel = 2 ) AND d.RecordState = 'I' AND ap.RowID IS NOT NULL)
				   OR EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio d
						  LEFT JOIN dbo.AgentProfileBPlayRatio ap ON d.AgentCodeIn = ap.AgentCodeIn AND d.ProfileTranType = ap.ProfileTranType AND d.BaseLevel = ap.BaseLevel AND d.LocationGrp = ap.LocationGrp AND d.CompNo = ap.CompNo AND d.CageCodeIn = ap.CageCodeIn  AND ap.RecStatus = 'A'
						  WHERE d.BaseLevel = 3 AND d.RecordState = 'I' AND ap.RowID IS NOT NULL)
			BEGIN
					SET @pErrCode = 1002;
					SET @pErrMsg = N'AgentProfileBPlayRatio  已經有數據存在,不能重複插入'
					RAISERROR(@pErrMsg,16,1);
			END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio WHERE RecordState = 'U' AND RowID NOT IN (SELECT RowID FROM dbo.AgentProfileBPlayRatio))
				BEGIN
					SET @pErrCode = 1002;
					SET @pErrMsg = N'RowID Not Exist in db'
					RAISERROR(@pErrMsg,16,1);
				END
			--Check Field AgentCodeIn  IN  dbo.mAgent
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
																LEFT JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I')
															 WHERE ma.wAgentCodeIn IS NULL)
				  BEGIN
					IF EXISTS(SELECT 1
					   FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T')
					BEGIN
						SELECT TOP 1 @sErrorInfo  = CONCAT('wAgentCodeIn=',ma.wAgentCodeIn)
							FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T'
						SET @pErrMsg = CONCAT(N'不能修改, Agent Status=T, ',@sErrorInfo) ;
					END
					ELSE
					BEGIN
						SET @pErrMsg = N'AgentCodeIn Not Exist';
					END
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
			END

	
		   --Check RecStatus   A/T 
		   IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds WHERE ISNULL(ds.RecStatus,'') NOT IN('A','T'))
				BEGIN
					SET @pErrMsg = N'RecStatus Must be A/T';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
				END
          --Check Field  ProfileTranType IN  I/D
		   IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds WHERE ISNULL(ds.ProfileTranType,'') NOT IN('I','D'))
				BEGIN
					SET @pErrMsg = N'ProfileTranType Must be I/D';
					SET @pErrCode = 201160316;
					RAISERROR(@pErrMsg,16,1);
				END
           --Check Field UseAdvanced IN Y/N
		   IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds WHERE ISNULL(ds.UseAdvanced,'') NOT IN('Y','N'))
				BEGIN
					SET @pErrMsg = N'UseAdvanced Must be Y/N';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
				END
		  --Check Field UseAdvanced IN Y/N
		   IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds WHERE ISNULL(ds.CanBPlayMaxRatio,'') NOT IN('Y','N'))
				BEGIN
					SET @pErrMsg = N'CanBPlayMaxRatio Must be Y/N';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
				END

			--Check Field LocationGrp
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio WHERE LocationGrp <> 'all' AND LocationGrp NOT IN (SELECT wLocationGrp FROM [RollsMary].dbo.mCompany  WHERE wStatus = 'A'))
			BEGIN
			    SET @pErrCode = 1001;
				SET @pErrMsg = N'LocationGrp Not Exist'
				RAISERROR(@pErrMsg,16,1);
			END

            --Check Field CompNo IN mCompany
			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
																LEFT JOIN RollsMary.dbo.mCompany c  ON ds.CompNo = c.wCompNo
															 WHERE c.wCompNo IS NULL AND ds.BaseLevel=3)
			BEGIN
					SET @pErrMsg = N'CompNo Not Exist';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
			END

			--Check Field  CageCodeIn
				--3/4層時, CageCodeIn IN dbo.mCage
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
																LEFT JOIN RollsMary.dbo.mCage c  ON ds.CageCodeIn = c.wCageCodeIn
															 WHERE c.wCageCodeIn IS NULL AND ds.BaseLevel=3)
				BEGIN
					SET @pErrMsg = N'CageCodeIn Not Exist';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);
				END

			IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
									LEFT JOIN  #sCageList_SetProcessAgentProfileBPlayRatio c ON ds.CageCodeIn = c.CageCodeIn  
									WHERE ds.BaseLevel IN(3,4) AND (ds.CompNo <> c.CompNo OR ds.LocationGrp <> c.LocationGrp))
				BEGIN
					SET @pErrMsg = N'CageCodeIn & LocationGrp  &  CompNo Not Match';
					SET @pErrCode = 1001;
					RAISERROR(@pErrMsg,16,1);	

				END

			--2019-07-10 沒有記錄更改, 就更新一條, 以知道有更新過
			 IF NOT  EXISTS(SELECT 1 FROM 
			  	    #sDataSet_SetProcessAgentProfileBPlayRatio ds
							   LEFT JOIN dbo.AgentProfileBPlayRatio apbr ON ds.RowID = apbr.RowID AND ds.AgentCodeIn = apbr.AgentCodeIn AND ds.ProfileTranType = apbr.ProfileTranType 
							   AND ds.BaseLevel = apbr.BaseLevel AND ds.UseAdvanced = apbr.UseAdvanced 
							   AND ds.LocationGrp = apbr.LocationGrp AND ds.CompNo = apbr.CompNo
							   AND ds.CageCodeIn = apbr.CageCodeIn AND ds.CanBPlayMaxRatio = apbr.CanBPlayMaxRatio AND  ds.RecStatus = apbr.RecStatus
                              WHERE ds.RecordState IN('I','D') OR apbr.RowID IS  NULL )--沒有新增, 並且要更新的完成一致
                 BEGIN
                   --沒有記錄更改, 就更新一條, 以知道有更新過
				   INSERT INTO #sDataSet_SetProcessAgentProfileBPlayRatio_Update(RowNum,
				       RowID,CrtTimestamp,AgentCodeIn,ProfileTranType,BaseLevel, UseAdvanced,
				       LocationGrp,CompNo,CageCodeIn,CanBPlayMaxRatio,RecStatus,RecKey,
				       UpdDataSource,UpdDataAction, UpdUUID,UpdBy,UpdDT,RecordState )
				    SELECT TOP 1 ds.RowNum,
                               ds.RowID,
                               ds.CrtTimestamp,
                               ds.AgentCodeIn,
                               ds.ProfileTranType,
                               ds.BaseLevel,
                               ds.UseAdvanced,
                               ds.LocationGrp,
                               ds.CompNo,
							   ds.CageCodeIn,
							   ds.CanBPlayMaxRatio,
							   ds.RecStatus,
							   ds.RecKey,
                               UpdDataSource = @sUpdDataSource,
                               UpdDataAction = 0,--直接更新
                               UpdUUID = @sUUID,
                               ds.UpdBy,
                               ds.UpdDT,
                               ds.RecordState  
						FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
						ORDER BY  ds.BaseLevel;
				 END
				 ELSE
                 BEGIN
				   INSERT INTO #sDataSet_SetProcessAgentProfileBPlayRatio_Update(RowNum,
				       RowID,CrtTimestamp,AgentCodeIn,ProfileTranType,BaseLevel, UseAdvanced,
				       LocationGrp,CompNo,CageCodeIn,CanBPlayMaxRatio,RecStatus,RecKey,
				       UpdDataSource,UpdDataAction, UpdUUID,UpdBy,UpdDT,RecordState )
				    SELECT     ds.RowNum,
                               ds.RowID,
                               ds.CrtTimestamp,
                               ds.AgentCodeIn,
                               ds.ProfileTranType,
                               ds.BaseLevel,
                               ds.UseAdvanced,
                               ds.LocationGrp,
                               ds.CompNo,
							   ds.CageCodeIn,
							   ds.CanBPlayMaxRatio,
							   ds.RecStatus,
							   RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE ds.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
                               UpdDataSource = @sUpdDataSource,
                               UpdDataAction = 1,--直接更新
                               UpdUUID = @sUUID,
                               ds.UpdBy,
                               ds.UpdDT,
                               ds.RecordState  
						FROM #sDataSet_SetProcessAgentProfileBPlayRatio ds
						ORDER BY  ds.BaseLevel;
				 END
                 
                

            DECLARE @sProcessJson  NVARCHAR(MAX);
            SELECT @sProcessJson =  (SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn, ProfileTranType, BaseLevel,UseAdvanced, 
			       LocationGrp, CompNo, CageCodeIn, ISNULL(CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio,RecKey,
				   UpdDataSource,UpdDataAction,UpdUUID, RecStatus, UpdBy, UpdDT, RecordState
			FROM #sDataSet_SetProcessAgentProfileBPlayRatio_Update  
			FOR JSON PATH);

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
            SELECT @sOldJson = (SELECT apbr.RowID,apbr.CrtTimestamp,apbr.AgentCodeIn,apbr.ProfileTranType,
                               apbr.BaseLevel, apbr.UseAdvanced, apbr.LocationGrp,apbr.CompNo,apbr.CageCodeIn,
							   apbr.CanBPlayMaxRatio, apbr.RecStatus,apbr.RecKey,apbr.UpdDataSource, apbr.UpdDataAction,
                               apbr.UpdUUID,apbr.UpdBy,apbr.UpdDT  FROM dbo.AgentProfileBPlayRatio apbr 
			                     INNER JOIN #sDataSet_SetProcessAgentProfileBPlayRatio_Update ds ON ds.RowID=apbr.RowID
								 WHERE ds.RecordState = 'U'
						         FOR JSON PATH);

			EXEC [spa].[SetAgentProfileBPlayRatio] @pBaseJson, @sProcessJson, @pMainCompNo ,@pReturnResultSet,@pErrCode OUTPUT,@pErrMsg OUTPUT;


	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
		----------***Log WriteLog***--------------------------------------
				--Update RowID When RecordState = 'I'
			   UPDATE ds
				  SET ds.RowID = apbr.RowID
				  FROM #sDataSet_SetProcessAgentProfileBPlayRatio_Update ds
				  INNER JOIN  dbo.AgentProfileBPlayRatio apbr ON ds.RecKey = apbr.RecKey
				  WHERE ds.RecordState = 'I'

               SELECT @sNewJson = (SELECT  ds.RowNum,ds.RowID,ds.CrtTimestamp,ds.AgentCodeIn,ds.ProfileTranType,
                               ds.BaseLevel, ds.UseAdvanced, ds.LocationGrp,ds.CompNo,ds.CageCodeIn,
							   ds.CanBPlayMaxRatio, ds.RecStatus,ds.RecKey,ds.UpdDataSource, ds.UpdDataAction,
                               ds.UpdUUID,ds.UpdBy,ds.UpdDT,ds.RecordState  
					  FROM #sDataSet_SetProcessAgentProfileBPlayRatio_Update ds 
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
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH
		--#sBaseDataSet_SetProcessAgentProfileBPlayRatio
		IF OBJECT_ID('tempdb..#sBaseDataSet_SetProcessAgentProfileBPlayRatio') IS NOT NULL
			DROP TABLE #sBaseDataSet_SetProcessAgentProfileBPlayRatio;
		IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileBPlayRatio') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileBPlayRatio;
	    IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileBPlayRatio_Update') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileBPlayRatio_Update;
		IF OBJECT_ID('tempdb..#sCageList_SetProcessAgentProfileBPlayRatio') IS NOT NULL
			DROP TABLE #sCageList_SetProcessAgentProfileBPlayRatio;
END
GO
