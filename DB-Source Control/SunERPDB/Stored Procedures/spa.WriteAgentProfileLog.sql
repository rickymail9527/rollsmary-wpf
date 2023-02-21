SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE  [spa].[WriteAgentProfileLog]
(
	/*
	版面: OP#31598 股東下線設定 操作日誌報表->用於記錄個人化Log History
	2019-07-07 Create 
	2019-07-08 處理通用處理& 佣金設定Log的Logic
	2019-07-10 加上AgentProfileOverdueMarkerSet 下線過期出碼通知 
	2019-07-11 加上AgentProfileBPlayRatio &  AgentProfileHoldChipTran
	2019-07-15  處理股東 & 下線
	2019-07-17 上層關閉時,要去掉下面所有層的記錄
	2019-07-25 加上AgentProfileCreditSet 批額設定
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
	  @pRecBaseJson NVARCHAR(max), --個人化Log Header: SpName,UpdUUID,UpdDataSource,LogGroup,UpdPlatform,RecTable
      @pOldJson NVARCHAR(MAX) ,   --原來記錄Json會有多條 
	  @pNewJson NVARCHAR(MAX) ,  --修改的記錄Json會有多條 
	  @pMainCompNo INT,  	  
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
	  /*
	  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[WriteAgentProfileLog]
	   N'{
	    "TestMode": "999",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	  N'{
		  "SpName": "SetProcessAgentProfileCommSet",
	      "UpdUUID": "20190705165213647_1000_APC",
	  	  "UpdDataSource": "APPS_SC_SET_AG_COMMSET",
		  "SpLogRID":1002,
		  "LogGroup":"AgentProfile",
		  "LogType": "CondSet",
		  "RecTable": "AgentProfileCommSet"
	  }',
	  	N'{
		"RowID": 99000000010188,
		"CrtTimestamp": "2019-06-20 11:33:23.467",
		"AgentCodeIn": "1000010856",
		 "ProfileTranType": "I",
		"CageYear": "2019",
		"CageMonth": "06",
		"BaseLevel": 1,
		"RollTypeGroup": "CAPTITAL",
		"LocationGrp": "all",
		"CompNo": 0,
		"CageCodeIn": "",
		"CurrCode": "",
		"UseAdvanced": "Y",
		"CommRate": 30,
		"HavePoint": "Y",
		"RecStatus": "A",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 11:33:23.467",
	   "RecordState":"U"}',
	    N'{
		"RowID": 99000000010188,
		"CrtTimestamp": "2019-06-20 11:33:23.467",
		"AgentCodeIn": "1000010856",
		 "ProfileTranType": "I",
		"CageYear": "2019",
		"CageMonth": "06",
		"BaseLevel": 1,
		"RollTypeGroup": "CAPTITAL",
		"LocationGrp": "all",
		"CompNo": 0,
		"CageCodeIn": "",
		"CurrCode": "",
		"UseAdvanced": "N",
		"CommRate": 60,
		"HavePoint": "N",
		"RecStatus": "A",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 11:33:23.467",
	   "RecordState":"U"}',
	   10,@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT *  FROM SUNERP_Log.dbo.AgentProfileLog WHERE UpdDT > @sNow
	SELECT *  FROM SUNERP_Log.dbo.AgentProfileLogDtl  WHERE UpdDT > @sNow

	  */
)
AS
BEGIN
	/*
	AgentProfileCommSet  佣金設定
	AgentProfileOverdueMarkerSet 下線過期出碼通知
	AgentProfileConditionSet 下線戶口條件設定
	AgentProfileBPlayRatio B仔佔成
	AgentProfileHoldChipTran 凍結下線存款
	AgentProfileCreditSet批額設定
	*/
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	DECLARE  @sBeginTranCount	INT = 0 ,   
			@sNow	DATETIME2 = dbo.fnUTC8Now(),
			@sCutOffDate DATETIME = GETDATE(),--用於取記錄月份
			@sRecYear VARCHAR(4),
			@sRecMonth VARCHAR(2),
			@sAgentProfileLogRID BIGINT,
			@sAgentCodeIn VARCHAR(14),
			@sUpdSpLogRID BIGINT = 0,
			@sDownAgentCodeIn VARCHAR(14) = '';
					   

	SET @sBeginTranCount = @@trancount;
	SELECT  @pErrCode = 0 ,
        @pErrMsg = '';

	-----------Create Table-------------------------------	 
	BEGIN
		--SELECT @pErrMsg;
		PRINT(@pErrMsg)

	END
		   
    BEGIN TRY
		SELECT @sRecYear = DATEPART(YEAR ,@sCutOffDate);
		SELECT @sRecMonth = DATEPART(MONTH ,@sCutOffDate);
		--用mSettlePeriod的中央賬房拿Year, Month
		SELECT  @sRecYear =  msp.wYear, @sRecMonth= msp.wMonth
				FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
				WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
		--SELECT @sRecYear, @sRecMonth

	     CREATE TABLE #sDataSet_AgentProfileLogDtl(
					AgentCodeIn VARCHAR(14), DownAgentCodeIn VARCHAR(14),  LogGroup VARCHAR(50), LogType VARCHAR(50),RecTable VARCHAR(50), RecTableRID BIGINT,
		            RecOldJson NVARCHAR(MAX), RecOldDesc NVARCHAR(500), RecNewJson NVARCHAR(MAX), RecNewDesc NVARCHAR(500));    

	    ----------Base Param------------------------------------
		DECLARE 
				@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
				@sNonceToken VARCHAR(64) = '',	
				@sUpdBy BIGINT = 0,
				@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

			SELECT * 
			INTO #sBaseDataSet_WriteAgentProfileLog
			FROM 
				OPENJSON(@pBaseJson) 
			WITH (			 	  
				TestMode INT, 
				NonceToken VARCHAR(64),			
				LastUpdDT datetime2(7)
			);

			IF EXISTS(SELECT 1 FROM #sBaseDataSet_WriteAgentProfileLog ds)
			BEGIN
				SELECT TOP 1 
					@sTestMode = ISNULL(ds.TestMode, 0),
					@sNonceToken = ISNULL(ds.NonceToken, ''),
					@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
				FROM #sBaseDataSet_WriteAgentProfileLog ds
			END
			---------- END Base Param------------------------------------


		----------RecBaseJson Param----------------------------
		--SetProcessAgentProfileCommSet, UpdUUID,UpdDataSource, LogType,UpdPlatform,RecTable
		DECLARE 
			@sSpName VARCHAR(100),--SetProcessAgentProfileCommSet 根據這個SPName來處理後面的Logic
			@sUpdUUID VARCHAR(30),
			@sSpLogRID  BIGINT,
			@sUpdDataSource VARCHAR(50),
			@sUpdPlatform  VARCHAR(10),--這個要根據UpdDataSource來定
			@sLogGroup VARCHAR(50), -- 要根據@sUpdDataSource來決定
			@sLogType  VARCHAR(50), --要根據@sUpdDataSource來決定
			@sRecTable  VARCHAR(50); --要根據@sUpdDataSource來決定

		SELECT *
		INTO #sRecBaseDataSet_WriteAgentProfileLog  
		FROM 
			OPENJSON(@pRecBaseJson)
		WITH(
		    SpName   VARCHAR(100),
			UpdUUID VARCHAR(30),
			SpLogRID  BIGINT,
			UpdDataSource VARCHAR(50),
			RecTable VARCHAR(50)
		);
	    IF NOT EXISTS(SELECT 1 FROM #sRecBaseDataSet_WriteAgentProfileLog)
		BEGIN
			SELECT @pErrMsg = N'Log要傳參數@pRecBaseJson';
			SELECT @pErrCode = 1001002; 
			RAISERROR(16,1,@pErrMsg);
		END
		IF (SELECT COUNT(1) FROM #sRecBaseDataSet_WriteAgentProfileLog) > 1
		BEGIN
			SELECT @pErrMsg = N'Log要傳的參數@pRecBaseJson只需要一個Record';
			SELECT @pErrCode = 1001002; 
			RAISERROR(16,1,@pErrMsg);	
		END

		SELECT TOP 1  @sSpName =SpName, @sUpdUUID  = UpdUUID, @sSpLogRID = SpLogRID, @sUpdDataSource = UpdDataSource, @sRecTable = RecTable
			FROM #sRecBaseDataSet_WriteAgentProfileLog ds

        SELECT @sUpdPlatform  = SUBSTRING(@sUpdDataSource,0,CHARINDEX ('_',@sUpdDataSource));
   
		----------End  RecBaseJson Param----------------------------


		-----------AgentProfileCommSet  佣金設定------------------------------------
		IF @sSpName ='SetProcessAgentProfileCommSet'
		BEGIN
			CREATE TABLE #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog
			(
                  RowNum BIGINT, RowID BIGINT, CrtTimestamp DATETIME2(7), 
				  AgentCodeIn VARCHAR(14), 
				  DownAgentCodeIn VARCHAR(15),--要根據ProfileTranType='I'/'D'找出來  ('I'自己, 目前本戶沒有設置佣金, 所以一定是下線, 要找股東)
				  ProfileTranType VARCHAR(5), CageYear VARCHAR(4), CageMonth VARCHAR(2), BaseLevel INT, 
				  RollTypeGroup VARCHAR(10), RollTypeGroup_Desc NVARCHAR(50) DEFAULT(''), --_Desc可以直接拼出Log的Desc, 以方便後面的處理
				  LocationGrp VARCHAR(15),  LocationGrp_Desc NVARCHAR(50) DEFAULT(''),
				  CompNo INT, CageCodeIn VARCHAR(14), CageCodeIn_Desc NVARCHAR(50) DEFAULT(''),
				  CurrCode VARCHAR(3),  CurrCode_Desc NVARCHAR(50) DEFAULT(''), 
				  UseAdvanced VARCHAR(1), UseAdvanced_Desc NVARCHAR(50) DEFAULT(''),
				  CommRate NUMERIC, CommRate_Desc NVARCHAR(50) DEFAULT(''),
				  HavePoint VARCHAR(1), HavePoint_Desc NVARCHAR(50) DEFAULT(''),
				  RecStatus CHAR(1), 
			      UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
		    );  

			CREATE TABLE #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog
			(
                  RowNum BIGINT, RowID BIGINT, CrtTimestamp DATETIME2(7), 
				  AgentCodeIn VARCHAR(14), 
				  DownAgentCodeIn VARCHAR(15),--要根據ProfileTranType='I'/'D'找出來  ('I'自己, 目前本戶沒有設置佣金, 所以一定是下線, 要找股東)
				  ProfileTranType VARCHAR(5), CageYear VARCHAR(4), CageMonth VARCHAR(2), BaseLevel INT, 
				  RollTypeGroup VARCHAR(10), RollTypeGroup_Desc NVARCHAR(50) DEFAULT(''), --_Desc可以直接拼出Log的Desc, 以方便後面的處理
				  LocationGrp VARCHAR(15),  LocationGrp_Desc NVARCHAR(50) DEFAULT(''),
				  CompNo INT, CageCodeIn VARCHAR(14), CageCodeIn_Desc NVARCHAR(50) DEFAULT(''),
				  CurrCode VARCHAR(3),  CurrCode_Desc NVARCHAR(50) DEFAULT(''), 
				  UseAdvanced VARCHAR(1), UseAdvanced_Desc NVARCHAR(50) DEFAULT(''),
				  CommRate NUMERIC, CommRate_Desc NVARCHAR(50) DEFAULT(''),
				  HavePoint VARCHAR(1), HavePoint_Desc NVARCHAR(50) DEFAULT(''),
				  RecStatus CHAR(1), 
			      UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
		    );  

			CREATE TABLE #sLocationGrpList_WriteAgentProfileLog
		   (
			 wLocation NVARCHAR(50),
			 LocationGrp VARCHAR(15),
			 LocationGrp_Desc NVARCHAR(50),
			 SeqNo SMALLINT
		   );

		   CREATE TABLE  #sRollTypeGroupList_WriteAgentProfileLog
		   (
		     RollTypeGroup VARCHAR(10),
			 RollTypeGroup_Desc  NVARCHAR(100)
		   );

		   CREATE TABLE #sCageList_WriteAgentProfileLog
		   (
		      LocationGrp VARCHAR(15),
		      CompNo INT,
			  CageCodeIn VARCHAR(14),
			  CageCodeIn_Desc NVARCHAR(50)
		   );

		   	--Get LocationGrpList
			INSERT INTO #sLocationGrpList_WriteAgentProfileLog
			(
				LocationGrp,
				LocationGrp_Desc,
				SeqNo
			)
			SELECT 
				 LocationGrp = ISNULL(mc.wLocationGrp, ''),
				 LocationGrp_Desc = ISNULL(ml.wTitle, mc.wLocation),
				 SeqNo = ml.wSeqNo	
			FROM [RollsMary].dbo.mCompany mc
			LEFT JOIN [RollsMary].dbo.mLookUp ml
				ON mc.wLocation = ml.wCode
			WHERE ml.wType = 'COUNTRY'
				AND ml.wActive = 'Y'
				AND mc.wStatus = 'A'
			GROUP BY ml.wSeqNo
				,ml.wTitle
				,mc.wLocation
				,mc.wLocationGrp;

		 ---股本CAPTITAL/現金CASH/簽碼IOU的Data
		 ;WITH cteRollTypeGroup AS
			(
				SELECT 'CAPTITAL' AS RollTypeGroup,N'股本抽取佣金' AS RollTypeGroup_Desc
				UNION ALL
				SELECT 'CASH' AS RollTypeGroup, N'現金抽取佣金' AS RollTypeGroup_Desc
				UNION ALL
				SELECT 'IOU' AS RollTypeGroup, N'簽碼抽取佣金' AS RollTypeGroup_Desc
			)
		  INSERT INTO #sRollTypeGroupList_WriteAgentProfileLog(RollTypeGroup, RollTypeGroup_Desc)
			SELECT rg.RollTypeGroup, rg.RollTypeGroup_Desc  FROM cteRollTypeGroup rg;


		-- Cage List 晨麗/COD/卡卡灣等所有地區公司
			;WITH cteCageList AS (	
				SELECT mc.wLocationGrp AS LocationGrp,cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,cg.wCName AS CageCName
					FROM RollsMary.dbo.mCage  cg with(NoLock)
					INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
					WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0
			 )
		    INSERT INTO #sCageList_WriteAgentProfileLog(LocationGrp, CompNo, CageCodeIn, CageCodeIn_Desc)
		      SELECT c.LocationGrp,c.CompNo,c.CageCodeIn,
					CageCodeIn_Desc = CONCAT('>',c.CageCName)  
				FROM cteCageList c;
		   

			INSERT INTO #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog(
				RowNum, RowID, CrtTimestamp, 
				AgentCodeIn, 
				ProfileTranType, CageYear, CageMonth, BaseLevel, RollTypeGroup, LocationGrp, 
			 CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			 SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ),RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, CageYear, CageMonth, BaseLevel, RollTypeGroup, LocationGrp,
			  CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
			    FROM 
					OPENJSON(@pOldJson)
				WITH (
                    RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), CageYear VARCHAR(4), CageMonth VARCHAR(2), BaseLevel INT, RollTypeGroup VARCHAR(10), 
				   LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CurrCode VARCHAR(3), UseAdvanced VARCHAR(1), CommRate NUMERIC, HavePoint VARCHAR(1), RecStatus CHAR(1), 
			      UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
		    );  

		  INSERT INTO #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog(
				RowNum, RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, CageYear, CageMonth, BaseLevel, RollTypeGroup, LocationGrp, 
			 CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			 SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ),RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, CageYear, CageMonth, BaseLevel, RollTypeGroup, LocationGrp,
			  CompNo, CageCodeIn, CurrCode, UseAdvanced, CommRate, HavePoint, RecStatus, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
			    FROM 
					OPENJSON(@pNewJson)
				WITH (
                    RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), CageYear VARCHAR(4), CageMonth VARCHAR(2), BaseLevel INT, RollTypeGroup VARCHAR(10), 
				   LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CurrCode VARCHAR(3), UseAdvanced VARCHAR(1), CommRate NUMERIC, HavePoint VARCHAR(1), RecStatus CHAR(1), 
			      UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
		    );  
		  
		  ----------2019-07-17 上層關閉時,要去掉下面所有層的記錄
		  
		      --BaseLevel = 1 , 設置爲N時, 刪除下面幾層(2,3,4) 
			  IF EXISTS(SELECT 1 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_new WHERE ds_new.BaseLevel = 1  AND ds_new.RecStatus = 'A' AND ds_new.UseAdvanced = 'N' ) 
			  BEGIN 
			     DELETE    ds_update 
						   FROM  #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_update 
						     INNER JOIN #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds  ON ds.AgentCodeIn=ds_update.AgentCodeIn  AND ds.ProfileTranType = ds_update.ProfileTranType
								   AND ds.CageYear = ds_update.CageYear AND ds.CageMonth = ds_update.CageMonth  
								   AND ds.RollTypeGroup = ds_update.RollTypeGroup
								   AND ds_update.BaseLevel > ds.BaseLevel   AND ds.BaseLevel = 1 AND   ds.UseAdvanced = 'N' 
			 
			  END

			  --BaseLevel = 2 , 設置爲N時, 刪除下面幾層(3,4) 
			  IF EXISTS(SELECT 1 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_new WHERE ds_new.BaseLevel = 2  AND ds_new.RecStatus = 'A' AND ds_new.UseAdvanced = 'N' ) 
			  BEGIN
			      DELETE    ds_update 
						   FROM  #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_update 
						     INNER JOIN #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds  ON ds.AgentCodeIn=ds_update.AgentCodeIn  AND ds.ProfileTranType = ds_update.ProfileTranType
								   AND ds.CageYear = ds_update.CageYear AND ds.CageMonth = ds_update.CageMonth  
								   AND ds.RollTypeGroup = ds_update.RollTypeGroup  AND ds.LocationGrp = ds_update.LocationGrp
								   AND ds_update.BaseLevel > ds.BaseLevel   AND ds.BaseLevel = 2 AND   ds.UseAdvanced = 'N' 
												
			  END	
			  				
              --BaseLevel = 3 , 設置爲N時, 刪除下面幾層(4) 
			  IF EXISTS(SELECT 1 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_new WHERE ds_new.BaseLevel = 3  AND ds_new.RecStatus = 'A' AND ds_new.UseAdvanced = 'N' ) 
			  BEGIN
				  DELETE    ds_update 
						   FROM  #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds_update 
						     INNER JOIN #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds  ON ds.AgentCodeIn=ds_update.AgentCodeIn  AND ds.ProfileTranType = ds_update.ProfileTranType
								   AND ds.CageYear = ds_update.CageYear AND ds.CageMonth = ds_update.CageMonth  
								   AND ds.RollTypeGroup = ds_update.RollTypeGroup  AND ds.LocationGrp = ds_update.LocationGrp AND ds.CageCodeIn = ds_update.CageCodeIn
								   AND ds_update.BaseLevel > ds.BaseLevel   AND ds.BaseLevel = 3 AND   ds.UseAdvanced = 'N'
										
			  END	
			  				
			  --BaseLevel = 4 , 設置爲N時,不用處理 因為已經是最後一層
		  
		  ----------End  上層關閉時,要去掉下面所有層的記錄----------------------

		  ---處理FieldName對應的Desc
		  ----RollTypeGroup_Desc, LocationGrp_Desc, CageCodeIn_Desc,CurrCode_Desc,UseAdvanced_Desc,CommRate_Desc,HavePoint_Desc
		  --RollTypeGroup_Desc
		  UPDATE ds
				SET ds.RollTypeGroup_Desc = rg.RollTypeGroup_Desc
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
			INNER JOIN  #sRollTypeGroupList_WriteAgentProfileLog rg ON ds.RollTypeGroup = rg.RollTypeGroup

		  UPDATE ds
				SET ds.RollTypeGroup_Desc = rg.RollTypeGroup_Desc
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds
			INNER JOIN  #sRollTypeGroupList_WriteAgentProfileLog rg ON ds.RollTypeGroup = rg.RollTypeGroup

		 --LocationGrp_Desc
		 UPDATE ds
			SET ds.LocationGrp_Desc = loc.LocationGrp_Desc
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
			INNER JOIN #sLocationGrpList_WriteAgentProfileLog loc ON ds.LocationGrp = loc.LocationGrp

		 UPDATE ds
			SET ds.LocationGrp_Desc = loc.LocationGrp_Desc
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds
			INNER JOIN #sLocationGrpList_WriteAgentProfileLog loc ON ds.LocationGrp = loc.LocationGrp

         --CageCodeIn_Desc
		 UPDATE ds
			SET ds.CageCodeIn_Desc = cg.CageCodeIn_Desc
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
			INNER JOIN #sCageList_WriteAgentProfileLog cg ON ds.CageCodeIn = cg.CageCodeIn
		  
		  UPDATE ds
			SET ds.CageCodeIn_Desc = cg.CageCodeIn_Desc
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds
			INNER JOIN #sCageList_WriteAgentProfileLog cg ON ds.CageCodeIn = cg.CageCodeIn


		 --CurrCode_Desc
		 UPDATE  ds
			  SET ds.CurrCode_Desc = ds.CurrCode
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
		
		UPDATE  ds
			  SET ds.CurrCode_Desc = ds.CurrCode
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds
			

		 --UseAdvanced_Desc
		 UPDATE  ds
			  SET ds.UseAdvanced_Desc = CONCAT(' ',(CASE ds.UseAdvanced  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.UseAdvanced END),N' 特別設定')
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
		
		UPDATE  ds
			  SET ds.UseAdvanced_Desc = CONCAT(' ',(CASE ds.UseAdvanced  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.UseAdvanced END),N' 特別設定')
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds

		 --CommRate_Desc
		 UPDATE  ds
			  SET ds.CommRate_Desc = CONCAT(' ',N'下月佣金 ',ds.CommRate,N'元')
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
		
		UPDATE  ds
			  SET ds.CommRate_Desc = CONCAT(' ',N'下月佣金 ',ds.CommRate,N'元')
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds

		 --HavePoint_Desc
		 UPDATE  ds
			  SET ds.HavePoint_Desc = CONCAT(' ',(CASE ds.HavePoint  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.HavePoint END),N' 積分')
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
		
		 UPDATE  ds
			  SET ds.HavePoint_Desc = CONCAT(' ',(CASE ds.HavePoint  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.HavePoint END),N' 積分')
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds

		----要根據ProfileTranType='I'/'D'找出來  ('I'自己, 目前本戶沒有設置佣金, 所以一定是下線, 要找股東) 2019-07-15
		UPDATE  ds
			SET ds.DownAgentCodeIn = ds.AgentCodeIn,
				ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
			FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds
			LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
			WHERE ds.ProfileTranType = 'I'

		UPDATE  ds
			SET ds.DownAgentCodeIn = ds.AgentCodeIn,
				ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
			FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds
			LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
			WHERE ds.ProfileTranType = 'I'			



         ;WITH cteUpdateList AS(
		    --UseAdvanced_Desc
			SELECT new.AgentCodeIn, RecTableRID = new.RowID,
			        DownAgentCodeIn=new.DownAgentCodeIn,
					RecOldJson = (SELECT * FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecOldDesc = CONCAT(old.RollTypeGroup_Desc,old.LocationGrp_Desc,old.CageCodeIn_Desc, old.CurrCode_Desc, old.UseAdvanced_Desc),
					RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecNewDesc = CONCAT(new.RollTypeGroup_Desc,new.LocationGrp_Desc,new.CageCodeIn_Desc, new.CurrCode_Desc, new.UseAdvanced_Desc)
				 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog new
				 INNER JOIN #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				 WHERE new.RecordState = 'U' AND new.UseAdvanced <> old.UseAdvanced
		     UNION ALL
			 SELECT new.AgentCodeIn, RecTableRID = new.RowID,DownAgentCodeIn=new.DownAgentCodeIn,
					RecOldJson = '',
					RecOldDesc = '',
					RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new .RowID FOR JSON PATH),
					RecNewDesc = CONCAT(new.RollTypeGroup_Desc,new.LocationGrp_Desc,new.CageCodeIn_Desc, new.CurrCode_Desc, new.UseAdvanced_Desc)
				 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog new
				 WHERE new.RecordState = 'I' 
			--CommRate_Desc
			 UNION ALL
			 SELECT new.AgentCodeIn, RecTableRID = new.RowID,DownAgentCodeIn=new.DownAgentCodeIn,
					RecOldJson = (SELECT * FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecOldDesc = CONCAT(old.RollTypeGroup_Desc,old.LocationGrp_Desc,old.CageCodeIn_Desc, old.CurrCode_Desc, old.CommRate_Desc),
					RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecNewDesc = CONCAT(new.RollTypeGroup_Desc,new.LocationGrp_Desc,new.CageCodeIn_Desc, new.CurrCode_Desc, new.CommRate_Desc)
				 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog new
				 INNER JOIN #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				 WHERE new.RecordState = 'U' AND new.CommRate <> old.CommRate
		     UNION ALL
			 SELECT new.AgentCodeIn, RecTableRID = new.RowID,DownAgentCodeIn=new.DownAgentCodeIn,
					RecOldJson = '',
					RecOldDesc = '',
					RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecNewDesc = CONCAT(new.RollTypeGroup_Desc,new.LocationGrp_Desc,new.CageCodeIn_Desc, new.CurrCode_Desc, new.CommRate_Desc)
				 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog new
				 WHERE new.RecordState = 'I' 
		     UNION ALL
			 --HavePoint_Desc
			 SELECT new.AgentCodeIn, RecTableRID = new.RowID,DownAgentCodeIn=new.DownAgentCodeIn,
					RecOldJson = (SELECT * FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecOldDesc = CONCAT(old.RollTypeGroup_Desc,old.LocationGrp_Desc,old.CageCodeIn_Desc, old.CurrCode_Desc, old.HavePoint_Desc),
					RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH),
					RecNewDesc = CONCAT(new.RollTypeGroup_Desc,new.LocationGrp_Desc,new.CageCodeIn_Desc, new.CurrCode_Desc ,new.HavePoint_Desc)
				 FROM #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog new
				 INNER JOIN #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				 WHERE new.RecordState = 'U' AND new.HavePoint <> old.HavePoint
		 )
		 INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
		  SELECT upd.AgentCodeIn,upd.DownAgentCodeIn, LogGroup = 'COND_SET',LogType = 'COMM_SET', RecTable = 'AgentProfileCommSet', upd.RecTableRID ,
				upd.RecOldJson,
				upd.RecOldDesc,
				upd.RecNewJson,
				upd.RecNewDesc 
			 FROM cteUpdateList upd

	

		SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl;
		
		END
		-----------END  AgentProfileCommSet  佣金設定------------------------------------
		
		----------AgentProfileOverdueMarkerSet 下線過期出碼通知 -------------------------
		IF @sSpName = 'SetProcessAgentProfileOverdueMarkerSet'
		BEGIN
			PRINT(N'下線過期出碼通知')
			 CREATE TABLE   #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog(
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
					IsOverdueMarkerNotify VARCHAR(1), IsOverdueMarkerNotify_Desc NVARCHAR(50), 
					IOUOverdueDay INT, IOUOverdueDay_Desc NVARCHAR(50), 
					OverIOUAmt NUMERIC(18,4), OverIOUAmt_Desc NVARCHAR(50), 
					IsChipBNotify VARCHAR(1), IsChipBNotify_Desc NVARCHAR(50), 
					IsReturnIOUNotify VARCHAR(1), IsReturnIOUNotify_Desc NVARCHAR(50), 
					IsCashInRolling VARCHAR(1), IsCashInRolling_Desc NVARCHAR(50), 
					RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				);  	
			 CREATE TABLE   #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog(
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
					IsOverdueMarkerNotify VARCHAR(1), IsOverdueMarkerNotify_Desc NVARCHAR(50), 
					IOUOverdueDay INT, IOUOverdueDay_Desc NVARCHAR(50), 
					OverIOUAmt NUMERIC(18,4), OverIOUAmt_Desc NVARCHAR(50), 
					IsChipBNotify VARCHAR(1), IsChipBNotify_Desc NVARCHAR(50), 
					IsReturnIOUNotify VARCHAR(1), IsReturnIOUNotify_Desc NVARCHAR(50), 
					IsCashInRolling VARCHAR(1), IsCashInRolling_Desc NVARCHAR(50), 
					RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				); 
				
			INSERT INTO #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog(
					RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, 
					IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus, UpdBy, UpdDT, RecordState)
			SELECT RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, 
					IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus, UpdBy, UpdDT, RecordState
			  FROM 
			    OPENJSON(@pNewJson)
				WITH (
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), 
					IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				);

			INSERT INTO #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog(
					RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, 
					IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus, UpdBy, UpdDT, RecordState)
			SELECT RowID, CrtTimestamp, AgentCodeIn, IsOverdueMarkerNotify, IOUOverdueDay, OverIOUAmt, 
					IsChipBNotify, IsReturnIOUNotify, IsCashInRolling, RecStatus, UpdBy, UpdDT, RecordState
			  FROM 
			    OPENJSON(@pOldJson)
				WITH (
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IsOverdueMarkerNotify VARCHAR(1), IOUOverdueDay INT, OverIOUAmt NUMERIC(18,4), 
					IsChipBNotify VARCHAR(1), IsReturnIOUNotify VARCHAR(1), IsCashInRolling VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				);
				--IsOverdueMarkerNotify
				UPDATE ds
					SET ds.IsOverdueMarkerNotify_Desc = (CASE ds.IsOverdueMarkerNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsOverdueMarkerNotify END)
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds
				
				UPDATE ds
					SET ds.IsOverdueMarkerNotify_Desc = (CASE ds.IsOverdueMarkerNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsOverdueMarkerNotify END)
				  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds

				--IOUOverdueDay
				 UPDATE  ds
					  SET ds.IOUOverdueDay_Desc = CONCAT(ds.IOUOverdueDay,N' 天')
					FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds

				UPDATE  ds
					  SET ds.IOUOverdueDay_Desc = CONCAT(ds.IOUOverdueDay,N' 天')
					FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds

				--OverIOUAmt
				 UPDATE  ds
					  SET ds.OverIOUAmt_Desc = CONCAT(CASE WHEN CEILING(ds.OverIOUAmt/10000)=ds.OverIOUAmt/10000 THEN  LTRIM(CEILING(ds.OverIOUAmt/10000)) ELSE LTRIM(CONVERT(FLOAT,ds.OverIOUAmt/10000)) END ,N' 萬')
					FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds

				UPDATE  ds
					  SET ds.OverIOUAmt_Desc = CONCAT(CASE WHEN CEILING(ds.OverIOUAmt/10000)=ds.OverIOUAmt/10000 THEN  LTRIM(CEILING(ds.OverIOUAmt/10000)) ELSE LTRIM(CONVERT(FLOAT,ds.OverIOUAmt/10000)) END ,N' 萬')
					FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds

				--IsChipBNotify
				UPDATE  ds
					  SET ds.IsChipBNotify_Desc = (CASE ds.IsChipBNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsChipBNotify END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds

				UPDATE  ds
					  SET ds.IsChipBNotify_Desc = (CASE ds.IsChipBNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsChipBNotify END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds


				--IsReturnIOUNotify
				UPDATE  ds
					  SET ds.IsReturnIOUNotify_Desc = (CASE ds.IsReturnIOUNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsReturnIOUNotify END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds

				UPDATE  ds
					  SET ds.IsReturnIOUNotify_Desc = (CASE ds.IsReturnIOUNotify WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsReturnIOUNotify END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds

				--IsCashInRolling
				UPDATE  ds
					  SET ds.IsCashInRolling_Desc = (CASE ds.IsCashInRolling WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsCashInRolling END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds

				UPDATE  ds
					  SET ds.IsCashInRolling_Desc = (CASE ds.IsCashInRolling WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE  ds.IsCashInRolling END)
					FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds


				/*下線過期出碼通知 OVERDUE_MARKER_SET
				--下線過期出碼通知 IS_OVERDUE_MARKER_NOTIFY
				--貸款過期天數多於 IOU_OVERDUEDAY
				--貸款金額多於 OVER_IOUAMT
				--存取款通知 IS_CHIPB_NOTIFY
				--出回M通知 IS_RETURN_IOU_NOTIFY
				--現金入場通知 IS_CASHIN_ROLLING
				*/
			   ;WITH cteUpdateList AS (
			    --IsOverdueMarkerNotify
				  SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_OVERDUE_MARKER_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.IsOverdueMarkerNotify_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsOverdueMarkerNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.IsOverdueMarkerNotify <> old.IsOverdueMarkerNotify
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_OVERDUE_MARKER_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsOverdueMarkerNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
			UNION ALL
			--IOUOverdueDay
			SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IOU_OVERDUEDAY', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.IOUOverdueDay_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IOUOverdueDay_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.IOUOverdueDay <> old.IOUOverdueDay
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IOU_OVERDUEDAY', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IOUOverdueDay_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
		   	UNION ALL
			--OverIOUAmt
			SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'OVER_IOUAMT', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.OverIOUAmt_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.OverIOUAmt_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.OverIOUAmt <> old.OverIOUAmt
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'OVER_IOUAMT', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.OverIOUAmt_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
			UNION ALL
			--IsChipBNotify
			SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_CHIPB_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.IsChipBNotify_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsChipBNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.IsChipBNotify <> old.IsChipBNotify
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_CHIPB_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsChipBNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
			UNION ALL
			--IsReturnIOUNotify
			SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_RETURN_IOU_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.IsReturnIOUNotify_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsReturnIOUNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.IsReturnIOUNotify <> old.IsReturnIOUNotify
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_RETURN_IOU_NOTIFY', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsReturnIOUNotify_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
		  UNION ALL
			--IsCashInRolling
			  SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_CASHIN_ROLLING', 
						RecTableRID = new.RowID, 
						RecOldJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
						RecOldDesc = old.IsCashInRolling_Desc, 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsCashInRolling_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState= 'U' AND new.IsCashInRolling <> old.IsCashInRolling
				UNION ALL
                 SELECT AgentCodeIn = new.AgentCodeIn, 
						DownAgentCodeIn = '', 
						LogType = 'IS_CASHIN_ROLLING', 
						RecTableRID = new.RowID, 
						RecOldJson = '', 
						RecOldDesc = '', 
						RecNewJson = (SELECT *  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
						RecNewDesc = new.IsCashInRolling_Desc
				  FROM #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog new
				  WHERE new.RecordState= 'I' 
			   )
			   INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
			     SELECT upd.AgentCodeIn, upd.DownAgentCodeIn, 
				        LogGroup = 'OVERDUE_MARKER_SET',
						upd.LogType, 
						RecTable = 'AgentProfileOverdueMarkerSet',
						upd.RecTableRID, upd.RecOldJson, upd.RecOldDesc, upd.RecNewJson, upd.RecNewDesc 
						FROM cteUpdateList upd

             SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl
		END
		----------END  AgentProfileOverdueMarkerSet 下線過期出碼通知 -------------------------	


		-------------AgentProfileConditionSet 下線戶口條件設定 -------------------------------
		IF @sSpName = 'SetProcessAgentProfileConditionSet'
		BEGIN
			CREATE TABLE #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog
			(
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), DownAgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
				 IsBeforeMarkerNotify VARCHAR(1), IsBeforeMarkerNotify_Desc NVARCHAR(50),
				 IsHoldCredit VARCHAR(1), IsHoldCredit_Desc NVARCHAR(50),
				 MarkerReturnDay INT, MarkerReturnDay_Desc NVARCHAR(50),
				 IsMappingAssistantContact VARCHAR(1), IsMappingAssistantContact_Desc NVARCHAR(50),
				 IsChipIOrCashNotify VARCHAR(1), IsChipIOrCashNotify_Desc NVARCHAR(50),
				 IsReceiveCashCheckInSMS VARCHAR(1), IsReceiveCashCheckInSMS_Desc NVARCHAR(50),
				 IsReceivePromoSMS VARCHAR(1), IsReceivePromoSMS_Desc NVARCHAR(50),
				 RecStatus CHAR(1), RecKey VARCHAR(36), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)  
			);

			CREATE TABLE #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog
			(
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14),  DownAgentCodeIn VARCHAR(14),ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
				 IsBeforeMarkerNotify VARCHAR(1),IsBeforeMarkerNotify_Desc NVARCHAR(50), 
				 IsHoldCredit VARCHAR(1), IsHoldCredit_Desc NVARCHAR(50),
				 MarkerReturnDay INT, MarkerReturnDay_Desc NVARCHAR(50),
				 IsMappingAssistantContact VARCHAR(1), IsMappingAssistantContact_Desc NVARCHAR(50),
				 IsChipIOrCashNotify VARCHAR(1), IsChipIOrCashNotify_Desc NVARCHAR(50),
				 IsReceiveCashCheckInSMS VARCHAR(1), IsReceiveCashCheckInSMS_Desc NVARCHAR(50),
				 IsReceivePromoSMS VARCHAR(1), IsReceivePromoSMS_Desc NVARCHAR(50),
				 RecStatus CHAR(1), RecKey VARCHAR(36), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)  
			);

			--New Jsoon
			INSERT INTO #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog(RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, IsDefaultSetting, 
				IsBeforeMarkerNotify,  
				IsHoldCredit, 
				MarkerReturnDay, 
				IsMappingAssistantContact, 
				IsChipIOrCashNotify, 
				IsReceiveCashCheckInSMS, 
				IsReceivePromoSMS, 
				RecStatus, RecKey, UpdBy, UpdDT, RecordState)
			SELECT RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, IsDefaultSetting, IsBeforeMarkerNotify,
				IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, 
				IsReceiveCashCheckInSMS, IsReceivePromoSMS, RecStatus, RecKey, UpdBy, UpdDT, RecordState
				FROM 
				   OPENJSON(@pNewJson)
                WITH (
					 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
					 IsBeforeMarkerNotify VARCHAR(1),IsHoldCredit VARCHAR(1), 
					 MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), 
					 RecStatus CHAR(1), RecKey VARCHAR(36), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)  
					);
           
		     --Old Json
			INSERT INTO #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog(
				RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, IsDefaultSetting, IsBeforeMarkerNotify,  IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, 
				IsReceiveCashCheckInSMS, IsReceivePromoSMS, RecStatus, RecKey, UpdBy, UpdDT, RecordState)
			  SELECT RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, IsDefaultSetting, IsBeforeMarkerNotify,
				IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify, 
				IsReceiveCashCheckInSMS, IsReceivePromoSMS, RecStatus, RecKey, UpdBy, UpdDT, RecordState
				FROM 
				  OPENJSON(@pOldJson)
				   WITH (
					 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), 
					 IsBeforeMarkerNotify VARCHAR(1), IsHoldCredit VARCHAR(1), 
					 MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), 
					 RecStatus CHAR(1), RecKey VARCHAR(36), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)  
					);
			
			--IsBeforeMarkerNotify, Credit_Summary,IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify,IsReceiveCashCheckInSMS, IsReceivePromoSMS
			-- IS_BEFORE_MARKER_NOTIFY,IS_HOLD_CREDIT, MARKER_RETURNDAY, IS_MAPPING_ASSISTANT_CONTACT, IS_CHIPIORCASH_NOTIFY,IS_RECEIVE_CASH_CHECKIN_SMS, IS_RECEIVE_PROMO_SMS
			--IsBeforeMarkerNotify
			UPDATE  ds
			     SET ds.IsBeforeMarkerNotify_Desc = (CASE ds.IsBeforeMarkerNotify WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsBeforeMarkerNotify END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		    UPDATE  ds
			     SET ds.IsBeforeMarkerNotify_Desc = (CASE ds.IsBeforeMarkerNotify WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsBeforeMarkerNotify END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds

		  --IsHoldCredit
		  UPDATE  ds
			     SET ds.IsHoldCredit_Desc = (CASE ds.IsHoldCredit WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsHoldCredit END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		  UPDATE  ds
			     SET ds.IsHoldCredit_Desc = (CASE ds.IsHoldCredit WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsHoldCredit END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds

		 --MarkerReturnDay
		 UPDATE  ds
				SET ds.MarkerReturnDay_Desc = CONCAT(ds.MarkerReturnDay,N' 天')
			FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		 UPDATE  ds
				SET ds.MarkerReturnDay_Desc = CONCAT(ds.MarkerReturnDay,N' 天')
			FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds	 

		--IsMappingAssistantContact
		  UPDATE  ds
			     SET ds.IsMappingAssistantContact_Desc = (CASE ds.IsMappingAssistantContact WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsMappingAssistantContact END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		  UPDATE  ds
			     SET ds.IsMappingAssistantContact_Desc = (CASE ds.IsMappingAssistantContact WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsMappingAssistantContact END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds

        --IsChipIOrCashNotify
		  UPDATE  ds
			     SET ds.IsChipIOrCashNotify_Desc = (CASE ds.IsChipIOrCashNotify WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsChipIOrCashNotify END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		  UPDATE  ds
			     SET ds.IsChipIOrCashNotify_Desc = (CASE ds.IsChipIOrCashNotify WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsChipIOrCashNotify END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds

		 --IsReceiveCashCheckInSMS
		  UPDATE  ds
			     SET ds.IsReceiveCashCheckInSMS_Desc = (CASE ds.IsReceiveCashCheckInSMS WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsReceiveCashCheckInSMS END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		  UPDATE  ds
			     SET ds.IsReceiveCashCheckInSMS_Desc = (CASE ds.IsReceiveCashCheckInSMS WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsReceiveCashCheckInSMS END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds

		 --IsReceivePromoSMS
		 UPDATE  ds
			     SET ds.IsReceivePromoSMS_Desc = (CASE ds.IsReceivePromoSMS WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsReceivePromoSMS END) 
			  FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog ds

		  UPDATE  ds
			     SET ds.IsReceivePromoSMS_Desc = (CASE ds.IsReceivePromoSMS WHEN 'Y' THEN N'開啓' WHEN  'N' THEN N'關閉' ELSE ds.IsReceivePromoSMS END) 
			  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds
	
		 --2019-07-15  處理股東 & 下線  （ProfileTranType = 'I' and IsDefaultSetting= 'N' :某戶口-->自己）
         UPDATE  ds
			SET ds.DownAgentCodeIn = ds.AgentCodeIn,
				ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
			FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds
			LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
			WHERE ds.ProfileTranType = 'I' AND ds.IsDefaultSetting= 'N'

		 UPDATE  ds
			SET ds.DownAgentCodeIn = ds.AgentCodeIn,
				ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
			FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds
			LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
			WHERE ds.ProfileTranType = 'I'	AND ds.IsDefaultSetting= 'N'

		 --IsBeforeMarkerNotify Credit_Summary,IsHoldCredit, MarkerReturnDay, IsMappingAssistantContact, IsChipIOrCashNotify,IsReceiveCashCheckInSMS, IsReceivePromoSMS
		 -- IS_BEFORE_MARKER_NOTIFY CREDIT_SUMMARY,IS_HOLD_CREDIT, MARKER_RETURN_DAY, IS_MAPPING_ASSISTANT_CONTACT, IS_CHIPI_OR_CASH_NOTIFY,IS_RECEIVE_CASH_CHECKIN_SMS, IS_RECEIVE_PROMO_SMS
		  ;WITH cteUpdateList AS (
		  --IsBeforeMarkerNotify Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_BEFORE_MARKER_NOTIFY', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsBeforeMarkerNotify_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsBeforeMarkerNotify_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsBeforeMarkerNotify <> old.IsBeforeMarkerNotify
			UNION ALL
			--IsBeforeMarkerNotify Insert
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_BEFORE_MARKER_NOTIFY', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsBeforeMarkerNotify_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 
			UNION ALL
			--IsHoldCredit Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_HOLD_CREDIT', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsHoldCredit_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsHoldCredit_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsHoldCredit <> old.IsHoldCredit
			UNION ALL
			--IsHoldCredit Insert
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_HOLD_CREDIT', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsHoldCredit_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 
			UNION ALL
			--MarkerReturnDay Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'MARKER_RETURN_DAY', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.MarkerReturnDay_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.MarkerReturnDay_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.MarkerReturnDay <> old.MarkerReturnDay
		   	UNION ALL
			--MarkerReturnDay Insert
			SELECT AgentCodeIn = new.AgentCodeIn,
					DownAgentCodeIn=new.DownAgentCodeIn,  
					LogType = 'MARKER_RETURN_DAY', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.MarkerReturnDay_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 
			UNION ALL
			--IsMappingAssistantContact Update  
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_MAPPING_ASSISTANT_CONTACT', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsMappingAssistantContact_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsMappingAssistantContact_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsMappingAssistantContact <> old.IsMappingAssistantContact
			UNION ALL
			--IsMappingAssistantContact Insert
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_MAPPING_ASSISTANT_CONTACT', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsMappingAssistantContact_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 

			UNION ALL
			--IsChipIOrCashNotify Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_CHIPI_OR_CASH_NOTIFY', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsChipIOrCashNotify_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsChipIOrCashNotify_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsChipIOrCashNotify <> old.IsChipIOrCashNotify
			UNION ALL
			--IsChipIOrCashNotify Insert
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_CHIPI_OR_CASH_NOTIFY', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsChipIOrCashNotify_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 
			UNION ALL
			--IsReceiveCashCheckInSMS Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_RECEIVE_CASH_CHECKIN_SMS', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsReceiveCashCheckInSMS_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsReceiveCashCheckInSMS_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsReceiveCashCheckInSMS <> old.IsReceiveCashCheckInSMS
			UNION ALL
			--IsReceiveCashCheckInSMS Insert
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_RECEIVE_CASH_CHECKIN_SMS', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsReceiveCashCheckInSMS_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				WHERE new.RecordState = 'I' 
		   UNION ALL
			--IsReceivePromoSMS Update
			SELECT AgentCodeIn = new.AgentCodeIn, 
					DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_RECEIVE_PROMO_SMS', 
					RecTableRID = new.RowID, 
					RecOldJson = (SELECT *  FROM #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					RecOldDesc = old.IsReceivePromoSMS_Desc, 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsReceivePromoSMS_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
				INNER JOIN  #sDataSet_Old_AgentProfileConditionSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				WHERE new.RecordState = 'U' AND new.IsReceivePromoSMS <> old.IsReceivePromoSMS
			UNION ALL
			--IsReceivePromoSMS Insert
			SELECT AgentCodeIn = new.AgentCodeIn,
			        DownAgentCodeIn=new.DownAgentCodeIn, 
					LogType = 'IS_RECEIVE_PROMO_SMS', 
					RecTableRID = new.RowID, 
					RecOldJson = '', 
					RecOldDesc = '', 
					RecNewJson = (SELECT *  FROM #sDataSet_new_AgentProfileConditionSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					RecNewDesc  = new.IsReceivePromoSMS_Desc
				FROM #sDataSet_New_AgentProfileConditionSet_WriteAgentProfileLog new
					WHERE new.RecordState = 'I' 

		  )
		  INSERT INTO #sDataSet_AgentProfileLogDtl(
				AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, 
				RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
			SELECT upd.AgentCodeIn, upd.DownAgentCodeIn, 
					LogGroup = 'COND_SET',
					upd.LogType,
					RecTable = 'AgentProfileConditionSet',
					upd.RecTableRID, upd.RecOldJson, upd.RecOldDesc, upd.RecNewJson, upd.RecNewDesc  
				FROM cteUpdateList upd

			SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl

		END
		-------------END AgentProfileConditionSet 下線戶口條件設定 -------------------------------

		------------AgentProfileBPlayRatio B仔佔成------------------------------------------
		IF @sSpName = 'SetProcessAgentProfileBPlayRatio'
		BEGIN
			CREATE TABLE #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog
			( RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), DownAgentCodeIn VARCHAR(14),ProfileTranType VARCHAR(5), BaseLevel INT, 
			  UseAdvanced VARCHAR(1), UseAdvanced_Desc NVARCHAR(50),--UseAdvanced 
			  LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), 
			  CanBPlayMaxRatio VARCHAR(1), CanBPlayMaxRatio_Desc NVARCHAR(50),--CanBPlayMaxRatio
			  RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), 
			  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 
			
			CREATE TABLE #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog
			( RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), DownAgentCodeIn VARCHAR(14),ProfileTranType VARCHAR(5), BaseLevel INT, 
			  UseAdvanced VARCHAR(1), UseAdvanced_Desc NVARCHAR(50),--UseAdvanced 
			  LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), 
			  CanBPlayMaxRatio VARCHAR(1), CanBPlayMaxRatio_Desc NVARCHAR(50),--CanBPlayMaxRatio
			  RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), 
			  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			);  
			
			INSERT INTO #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog(
				RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, 
				UseAdvanced,  LocationGrp, CompNo, CageCodeIn, 
				CanBPlayMaxRatio,  RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			SELECT RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, 
				UseAdvanced,  LocationGrp, CompNo, CageCodeIn, 
				CanBPlayMaxRatio,  RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
				FROM 
				  OPENJSON(@pNewJson)
				 WITH (
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, 
					  UseAdvanced VARCHAR(1), 
					  LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), 
					  CanBPlayMaxRatio VARCHAR(1), 
					  RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), 
					  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				 );
			
		    INSERT INTO #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog(
				RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, 
				UseAdvanced,  LocationGrp, CompNo, CageCodeIn, 
				CanBPlayMaxRatio,  RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			SELECT RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, 
				UseAdvanced,  LocationGrp, CompNo, CageCodeIn, 
				CanBPlayMaxRatio,  RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
				FROM 
				  OPENJSON(@pOldJson)
				 WITH (
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, 
					  UseAdvanced VARCHAR(1), 
					  LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), 
					  CanBPlayMaxRatio VARCHAR(1), 
					  RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), 
					  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
				 );

			 --UseAdvanced_Desc
			 UPDATE  ds
				  SET ds.UseAdvanced_Desc = CONCAT(' ',(CASE ds.UseAdvanced  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.UseAdvanced END),N' 特別設定')
				FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds
		
			 UPDATE  ds
				  SET ds.UseAdvanced_Desc = CONCAT(' ',(CASE ds.UseAdvanced  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.UseAdvanced END),N' 特別設定')
				FROM #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog ds

			--CanBPlayMaxRatio
			UPDATE  ds
				  SET ds.CanBPlayMaxRatio_Desc = CONCAT(' ',(CASE ds.CanBPlayMaxRatio  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.CanBPlayMaxRatio END),N' 最高佔成')
				FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds
		
			 UPDATE  ds
				  SET ds.CanBPlayMaxRatio_Desc = CONCAT(' ',(CASE ds.CanBPlayMaxRatio  WHEN 'Y' THEN N'開啓' WHEN 'N' THEN N'關閉' ELSE ds.CanBPlayMaxRatio END),N' 最高佔成')
				FROM #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog ds;
            --2019-07-15  處理股東 & 下線  （本戶口設定 'I' 自己,ProfileTranType = 'I'）
			 UPDATE  ds
				SET ds.DownAgentCodeIn = ds.AgentCodeIn,
					ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
				FROM #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog ds
				LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
				WHERE ds.ProfileTranType = 'I'

			UPDATE  ds
				SET ds.DownAgentCodeIn = ds.AgentCodeIn,
					ds.AgentCodeIn = ma.wUpLvlAgentCodeIn			
				FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds
				LEFT JOIN  RollsMary.dbo.mAgent ma on ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT'
				WHERE ds.ProfileTranType = 'I'	



		   --LogGroup='BPLAY_RATIO_SET'
			;WITH cteUpdateList AS (
			  --UseAdvanced Update
			   SELECT AgentCodeIn = new.AgentCodeIn, 
			   		  DownAgentCodeIn=new.DownAgentCodeIn, 
					  LogType = 'BPLAY_RATIO_SET', 
					  RecTableRID = new.RowID, 
					  RecOldJson = (SELECT * FROM #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					  RecOldDesc = old.UseAdvanced_Desc, 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.UseAdvanced_Desc
				  FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState = 'U' AND new.UseAdvanced <> old.UseAdvanced
			   UNION ALL
			   --UseAdvanced Insert
			      SELECT AgentCodeIn = new.AgentCodeIn, 
				  	  DownAgentCodeIn=new.DownAgentCodeIn,
					  LogType = 'BPLAY_RATIO_SET', 
					  RecTableRID = new.RowID, 
					  RecOldJson = '', 
					  RecOldDesc = '', 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.UseAdvanced_Desc
				  FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog new
				  WHERE new.RecordState = 'I'
				UNION ALL
				--CanBPlayMaxRatio Update
				   SELECT AgentCodeIn = new.AgentCodeIn, 
				   	  DownAgentCodeIn=new.DownAgentCodeIn,
					  LogType = 'BPLAY_RATIO_SET', 
					  RecTableRID = new.RowID, 
					  RecOldJson = (SELECT * FROM #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					  RecOldDesc = old.CanBPlayMaxRatio_Desc, 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.CanBPlayMaxRatio_Desc
				  FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState = 'U' AND new.CanBPlayMaxRatio <> old.CanBPlayMaxRatio
				 UNION ALL
				 --CanBPlayMaxRatio Insert
				 SELECT AgentCodeIn = new.AgentCodeIn, 
				 	  DownAgentCodeIn=new.DownAgentCodeIn,
					  LogType = 'BPLAY_RATIO_SET', 
					  RecTableRID = new.RowID, 
					  RecOldJson = '', 
					  RecOldDesc = '', 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.CanBPlayMaxRatio_Desc
				  FROM #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog new
				  WHERE new.RecordState = 'I'		     

			)
			INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
		      SELECT upd.AgentCodeIn,upd.DownAgentCodeIn, LogGroup = 'BPLAY_RATIO_SET',LogType, RecTable = 'AgentProfileBPlayRatio', upd.RecTableRID ,
					upd.RecOldJson,
					upd.RecOldDesc,
					upd.RecNewJson,
					upd.RecNewDesc 
				 FROM cteUpdateList upd

            
			SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl

		END
		------------END  AgentProfileBPlayRatio B仔佔成------------------------------------------

		------------AgentProfileHoldChipTran 凍結下線存款------------------------------
		IF @sSpName = 'SetProcessAgentProfileHoldChipTran'
		BEGIN
			PRINT(@sSpName)
			--#sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog
			CREATE TABLE #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog (
				RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
				Summary_Desc NVARCHAR(500),--總描述
				ExpiryType_Desc NVARCHAR(50),--期限: ONETIME 一次性/ LONGTERM 長期
				CurrCode_Desc NVARCHAR(50),--貨幣
				HoldChipAmt_Desc NVARCHAR(50),--凍結金額  
				RequestRefNo VARCHAR(20), HoldType VARCHAR(10), ExpiryType VARCHAR(14), ExpiryDate DATE, 
				CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), FreezeUUID VARCHAR(30), UnFreezeUUID VARCHAR(30), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), 
				RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 
			--#sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog
			CREATE TABLE #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog (
				RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
			    Summary_Desc NVARCHAR(500),--總描述
				ExpiryType_Desc NVARCHAR(50),--期限: ONETIME 一次性/ LONGTERM 長期
				CurrCode_Desc NVARCHAR(50),--貨幣
				HoldChipAmt_Desc NVARCHAR(50),--凍結金額  
				RequestRefNo VARCHAR(20), HoldType VARCHAR(10), ExpiryType VARCHAR(14), ExpiryDate DATE, 
				CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), FreezeUUID VARCHAR(30), UnFreezeUUID VARCHAR(30), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), 
				RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 

			INSERT INTO #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog(RowID, CrtTimestamp, AgentCodeIn,  RequestRefNo, HoldType, ExpiryType, ExpiryDate,
			CurrCode, HoldChipAmt, FreezeUUID, UnFreezeUUID, ConfirmBy, ConfirmCompNo, HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			 SELECT RowID, CrtTimestamp, AgentCodeIn,  RequestRefNo, HoldType, ExpiryType, ExpiryDate, 
			 CurrCode, HoldChipAmt, FreezeUUID, UnFreezeUUID, ConfirmBy, ConfirmCompNo, HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
				FROM 
				  OPENJSON(@pNewJson)
				WITH (
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
				RequestRefNo VARCHAR(20), HoldType VARCHAR(10), ExpiryType VARCHAR(14), ExpiryDate DATE, 
				CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), FreezeUUID VARCHAR(30), UnFreezeUUID VARCHAR(30), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), 
				RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 

		   INSERT INTO #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog(RowID, CrtTimestamp, AgentCodeIn,  RequestRefNo, HoldType, ExpiryType, ExpiryDate,
			CurrCode, HoldChipAmt, FreezeUUID, UnFreezeUUID, ConfirmBy, ConfirmCompNo, HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
			 SELECT RowID, CrtTimestamp, AgentCodeIn,  RequestRefNo, HoldType, ExpiryType, ExpiryDate, 
			 CurrCode, HoldChipAmt, FreezeUUID, UnFreezeUUID, ConfirmBy, ConfirmCompNo, HoldStatus, RecStatus, RecKey, UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState
				FROM 
				  OPENJSON(@pOldJson)
				WITH (
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
				RequestRefNo VARCHAR(20), HoldType VARCHAR(10), ExpiryType VARCHAR(14), ExpiryDate DATE, 
				CurrCode VARCHAR(3), HoldChipAmt NUMERIC(18,4), FreezeUUID VARCHAR(30), UnFreezeUUID VARCHAR(30), ConfirmBy BIGINT, ConfirmCompNo INT, HoldStatus CHAR(1), 
				RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 

			/*			Summary_Desc NVARCHAR(500),--總描述
				ExpiryType_Desc NVARCHAR(50),--期限: ONETIME 一次性/ LONGTERM 長期
				CurrCode_Desc NVARCHAR(50),--貨幣
				HoldChipAmt_Desc NVARCHAR(50),--凍結金額  
				*/
		    --new
			UPDATE ds
			     SET  ds.ExpiryType_Desc = N'期限 '+ CASE ds.ExpiryType  WHEN 'ONETIME'  THEN CONCAT(N'一次性的',N' 到期日期 ',ds.ExpiryDate)
																	 WHEN 'LONGTERM' THEN N'長期'
																	 ELSE  ds.ExpiryType END
			   FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds

            UPDATE  ds
				  SET ds.CurrCode_Desc = CONCAT(N' 貨幣',ds.CurrCode)
				FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds

            UPDATE  ds
				  SET ds.HoldChipAmt_Desc = CONCAT(N' 凍結金額:',CASE WHEN CEILING(ds.HoldChipAmt)=ds.HoldChipAmt THEN  LTRIM(CEILING(ds.HoldChipAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.HoldChipAmt)) END)
				FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds

			UPDATE ds
				  SET ds.Summary_Desc = CONCAT(ExpiryType_Desc, CurrCode_Desc, HoldChipAmt_Desc)
				FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds 

			--Old
			UPDATE ds
			     SET  ds.ExpiryType_Desc = N'期限 '+  CASE ds.ExpiryType  WHEN 'ONETIME'  THEN CONCAT(N'一次性的',N' 到期日期 ',ds.ExpiryDate)
																	 WHEN 'LONGTERM' THEN N'長期'
																	 ELSE  ds.ExpiryType END
			   FROM #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog ds

            UPDATE  ds
				  SET ds.CurrCode_Desc = CONCAT(N' 貨幣',ds.CurrCode)
				FROM #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog ds

            UPDATE  ds
				  SET ds.HoldChipAmt_Desc = CONCAT(N' 凍結金額:',CASE WHEN CEILING(ds.HoldChipAmt)=ds.HoldChipAmt THEN  LTRIM(CEILING(ds.HoldChipAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.HoldChipAmt)) END)
				FROM #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog ds

			UPDATE ds
				  SET ds.Summary_Desc = CONCAT(ExpiryType_Desc, CurrCode_Desc, HoldChipAmt_Desc)
				FROM #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog ds 


			;WITH cteUpdateList AS (
			  --UseAdvanced Update
			   SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = 'HOLD_CHIPTRAN_SUMMARY', 
					  RecTableRID = new.RowID, 
					  RecOldJson = (SELECT * FROM #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					  RecOldDesc = old.Summary_Desc, 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.Summary_Desc
				  FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState = 'U' AND (new.CurrCode <> old.CurrCode OR new.ExpiryType <> old.ExpiryType OR new.HoldChipAmt <> old.HoldChipAmt OR new.ExpiryDate <> old.ExpiryDate)
			   UNION ALL
			   --UseAdvanced Insert
			      SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = 'HOLD_CHIPTRAN_SUMMARY', 
					  RecTableRID = new.RowID, 
					  RecOldJson = '', 
					  RecOldDesc = '', 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.Summary_Desc
				  FROM #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog new
				  WHERE new.RecordState = 'I'
			)
			INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
		      SELECT upd.AgentCodeIn,'', LogGroup = 'HOLD_CHIPTRAN',LogType, RecTable = 'AgentProfileHoldChipTran', upd.RecTableRID ,
					upd.RecOldJson,
					upd.RecOldDesc,
					upd.RecNewJson,
					upd.RecNewDesc 
				 FROM cteUpdateList upd
		 
		 SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl

		END
		------------END AgentProfileHoldChipTran 凍結下線存款------------------------------
		PRINT(@sSpName)

		-------------AgentProfileSet->EnableAppsSetting-------------------------------------
		IF @sSpName = 'SetProcessAgentProfileSetEnableAppsSetting'
		BEGIN
	
			CREATE TABLE  #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog
			(
			  AgentCodeIn VARCHAR(14), 
			  EnableAppsSetting VARCHAR(1),
			  EnableAppsSetting_Desc NVARCHAR(50), 
			  UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1)   
			);

			CREATE TABLE  #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog
			(
			  AgentCodeIn VARCHAR(14), 
			  EnableAppsSetting VARCHAR(1),
			  EnableAppsSetting_Desc NVARCHAR(50), 
			  UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1)   
			);

			INSERT INTO #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog(
				AgentCodeIn, 
				EnableAppsSetting,
				UpdBy, UpdDT, RecordState)
			SELECT AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT, RecordState
			  FROM OPENJSON(@pOldJson)
			 WITH (
				 AgentCodeIn VARCHAR(14), EnableAppsSetting VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1)   
				);

				
			INSERT INTO #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog(
				AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT, RecordState)
			SELECT AgentCodeIn, EnableAppsSetting, UpdBy, UpdDT, RecordState
			  FROM OPENJSON(@pNewJson)
			 WITH (
				 AgentCodeIn VARCHAR(14), EnableAppsSetting VARCHAR(1), UpdBy BIGINT, UpdDT DATETIME, RecordState VARCHAR(1)   
				);
				 
            
			UPDATE  ds
				  SET ds.EnableAppsSetting_Desc = (CASE  ds.EnableAppsSetting WHEN 'Y' THEN N'開啓' 
																			 WHEN 'N' THEN N'關閉' ELSE ds.EnableAppsSetting END)
				FROM #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog ds

		   UPDATE  ds
				  SET ds.EnableAppsSetting_Desc = (CASE  ds.EnableAppsSetting WHEN 'Y' THEN N'開啓' 
																			 WHEN 'N' THEN N'關閉' ELSE ds.EnableAppsSetting END)
				FROM #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog ds          

		   ;WITH cteUpdateList AS (
			  --UseAdvanced Update
			   SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = '', 
					  RecTableRID = 0, 
					  RecOldJson = (SELECT * FROM #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog ds WHERE ds.AgentCodeIn = old.AgentCodeIn FOR JSON PATH), 
					  RecOldDesc = old.EnableAppsSetting_Desc, 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog ds WHERE ds.AgentCodeIn = new.AgentCodeIn FOR JSON PATH), 
					  RecNewDesc = new.EnableAppsSetting_Desc
				  FROM #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog old ON new.AgentCodeIn = old.AgentCodeIn
				  WHERE new.RecordState = 'U' AND new.EnableAppsSetting <> old.EnableAppsSetting
			   UNION ALL
			   --UseAdvanced Insert
			      SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = '', 
					  RecTableRID = 0, 
					  RecOldJson = '', 
					  RecOldDesc = '', 
					  RecNewJson = (SELECT * FROM #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog ds WHERE ds.AgentCodeIn = new.AgentCodeIn FOR JSON PATH), 
					  RecNewDesc = new.EnableAppsSetting_Desc
				  FROM #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog new
				  WHERE new.RecordState = 'I'
			)
			INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
		      SELECT upd.AgentCodeIn,'', LogGroup = 'SET_ENABLE_APPS_SETTING',LogType, RecTable = 'AgentProfileSet', upd.RecTableRID ,
					upd.RecOldJson,
					upd.RecOldDesc,
					upd.RecNewJson,
					upd.RecNewDesc 
				 FROM cteUpdateList upd
		 
			 SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl




		END
		-------------END AgentProfileSet->EnableAppsSetting-------------------------------------
		
		--2019-07-25 加上AgentProfileCreditSet 批額設定
		-------------AgentProfileCreditSet  批額設定----------------------------------------
		IF @sSpName = 'SetProcessAgentProfileCreditSet'
		BEGIN
			PRINT(@sSpName)
			--#sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog
			CREATE TABLE #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog (
				RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
				CreditAction NVARCHAR(30),CreditActionAmt DECIMAL,Remark NVARCHAR(500),CreditHistRecordState  VARCHAR(1),
				CurrCode VARCHAR(3), CreditAmt NUMERIC(18,4),OrgCreditAmt DECIMAL, CreditAmtTemp NUMERIC(18,4),OrgCreditAmtTemp  DECIMAL, CreditStatus VARCHAR(1), 
				Summary_Desc NVARCHAR(500),--總描述
				Credit_Summary_Desc NVARCHAR(500),--包括CreditAmt,CreditAmtTemp,CreditStatus
				CurrCode_Desc NVARCHAR(50),--貨幣
				CreditSetHistRID BIGINT,
				RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 
			--#sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog
			CREATE TABLE #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog (
				RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
			    CurrCode VARCHAR(3), CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4), CreditStatus VARCHAR(1), 
				Summary_Desc NVARCHAR(500),--總描述
				Credit_Summary_Desc NVARCHAR(500),--包括CreditAmt,CreditAmtTemp,CreditStatus
				CurrCode_Desc NVARCHAR(50),--貨幣
				CreditSetHistRID BIGINT,
				RecStatus CHAR(1), RecKey VARCHAR(36),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			); 
			--New Json
			INSERT INTO #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog
			(
			    RowID, CrtTimestamp, AgentCodeIn, CreditAction, CreditActionAmt,
			    Remark,  CreditHistRecordState,   CurrCode, CreditAmt,   OrgCreditAmt,  CreditAmtTemp,
			    OrgCreditAmtTemp, CreditStatus,  CreditSetHistRID, RecStatus,
			    RecKey, UpdDataSource, UpdDataAction, UpdUUID,  UpdBy,  UpdDT,  RecordState
			)
			SELECT RowID, CrtTimestamp, AgentCodeIn, CreditAction, CreditActionAmt,
			    Remark,  CreditHistRecordState,   CurrCode, CreditAmt,   OrgCreditAmt,  CreditAmtTemp,
			    OrgCreditAmtTemp, CreditStatus,  CreditSetHistRID, RecStatus,
			    RecKey, UpdDataSource, UpdDataAction, UpdUUID,  UpdBy,  UpdDT,  RecordState
		    FROM  
			    OPENJSON(@pNewJson)
				  WITH (
						RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
						CreditAction NVARCHAR(30),CreditActionAmt DECIMAL,Remark NVARCHAR(500),CreditHistRecordState  VARCHAR(1),
						CurrCode VARCHAR(3), CreditAmt NUMERIC(18,4),OrgCreditAmt DECIMAL, CreditAmtTemp NUMERIC(18,4),OrgCreditAmtTemp  DECIMAL, CreditStatus VARCHAR(1), 
						CreditSetHistRID BIGINT,
						RecStatus CHAR(1), RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));

			--Old Json
			INSERT INTO #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog
			(
			    RowID, CrtTimestamp, AgentCodeIn,  CurrCode, CreditAmt,  CreditAmtTemp,
			    CreditStatus, CreditSetHistRID,  RecStatus,
			    RecKey,  UpdBy, UpdDT, RecordState
			)
			SELECT RowID, CrtTimestamp, AgentCodeIn,  CurrCode, CreditAmt,  CreditAmtTemp,
			    CreditStatus, CreditSetHistRID,  RecStatus,
			    RecKey,  UpdBy, UpdDT, RecordState
			FROM 
			    OPENJSON(@pOldJson)
				  WITH(
				    RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), 
					CurrCode VARCHAR(3), CreditAmt NUMERIC(18,4), CreditAmtTemp NUMERIC(18,4), CreditStatus VARCHAR(1), 
					CreditSetHistRID BIGINT,
					RecStatus CHAR(1), RecKey VARCHAR(36),UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1))

               /* Summary_Desc        總描述
				 Credit_Summary_Desc  包括CreditAmt,CreditAmtTemp,CreditStatus
				 CurrCode_Desc        貨幣 
				*/
			--New
			UPDATE ds
			     SET  ds.Credit_Summary_Desc = CASE ds.CreditStatus  WHEN 'O'  THEN CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmttemp)=ds.CreditAmttemp THEN  LTRIM(CEILING(ds.CreditAmttemp)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmttemp)) END ,N' 萬',N' 待審批') 
																	 WHEN 'C' THEN CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmt)=ds.CreditAmt THEN  LTRIM(CEILING(ds.CreditAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmt)) END,N' 萬',N' 已完成') 
																	 ELSE  CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmt)=ds.CreditAmt THEN  LTRIM(CEILING(ds.CreditAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmt)) END,N' 萬 ',ds.CreditStatus) END
			   FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog ds
			UPDATE  ds
				  SET ds.CurrCode_Desc = CONCAT(N'貨幣',ds.CurrCode)
				FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog ds

		    UPDATE ds
				  SET ds.Summary_Desc = CONCAT(CurrCode_Desc, Credit_Summary_Desc)
				FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog ds 

            --Old
			UPDATE ds
				 SET  ds.Credit_Summary_Desc = CASE ds.CreditStatus  WHEN 'O'  THEN CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmttemp)=ds.CreditAmttemp THEN  LTRIM(CEILING(ds.CreditAmttemp)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmttemp)) END ,N' 萬',N' 待審批') 
																	 WHEN 'C' THEN CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmt)=ds.CreditAmt THEN  LTRIM(CEILING(ds.CreditAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmt)) END,N' 萬',N' 已完成') 
																	 ELSE  CONCAT(N' 修改批額:',CASE WHEN CEILING(ds.CreditAmt)=ds.CreditAmt THEN  LTRIM(CEILING(ds.CreditAmt)) ELSE LTRIM(CONVERT(FLOAT,ds.CreditAmt)) END,N' 萬 ',ds.CreditStatus) END
				FROM #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog ds 

		    UPDATE  ds
				  SET ds.CurrCode_Desc = CONCAT(N'貨幣',ds.CurrCode)
				FROM #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog ds

		    UPDATE ds
				  SET ds.Summary_Desc = CONCAT(CurrCode_Desc, Credit_Summary_Desc)
				FROM #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog ds 
			
			;WITH cteUpdateList AS (
			      SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = 'CREDIT_SET_SUMMARY', 
					  RecTableRID = new.RowID, 
					  RecOldJson = (SELECT * FROM #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog ds WHERE ds.RowID = old.RowID FOR JSON PATH), 
					  RecOldDesc = old.Summary_Desc, 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.Summary_Desc
				  FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog new
				  INNER JOIN  #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog old ON new.RowID = old.RowID
				  WHERE new.RecordState = 'U' AND (new.CurrCode <> old.CurrCode OR new.CreditAmt <> old.CreditAmt OR new.CreditAmtTemp <> old.CreditAmtTemp OR new.CreditStatus <> old.CreditStatus)
			   UNION ALL
			   --UseAdvanced Insert
			      SELECT AgentCodeIn = new.AgentCodeIn, 
					  DownAgentCodeIn = '', 
					  LogType = 'CREDIT_SET_SUMMARY', 
					  RecTableRID = new.RowID, 
					  RecOldJson = '', 
					  RecOldDesc = '', 
					  RecNewJson = (SELECT * FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog ds WHERE ds.RowID = new.RowID FOR JSON PATH), 
					  RecNewDesc = new.Summary_Desc
				  FROM #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog new
				  WHERE new.RecordState = 'I'
			)
			INSERT INTO #sDataSet_AgentProfileLogDtl(AgentCodeIn, DownAgentCodeIn, LogGroup, LogType, RecTable, RecTableRID, RecOldJson, RecOldDesc, RecNewJson, RecNewDesc)
		      SELECT upd.AgentCodeIn,'', LogGroup = 'CREDIT_SET',LogType, RecTable = 'AgentProfileCreditSet', upd.RecTableRID ,
					upd.RecOldJson,
					upd.RecOldDesc,
					upd.RecNewJson,
					upd.RecNewDesc 
				 FROM cteUpdateList upd	 
				            
           SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_AgentProfileLogDtl

		   END 
		-------------END AgentProfileCreditSet  批額設定-------------------------------------

		SELECT TOP 1 @sDownAgentCodeIn = DownAgentCodeIn FROM #sDataSet_AgentProfileLogDtl

		--Insert into AgentProfileLog
		INSERT INTO SUNERP_Log.dbo.AgentProfileLog(CrtTimestamp, RecYear, RecMonth, SpName, UpdUUID, AgentCodeIn, DownAgentCodeIn,
			OldJson, OldDesc, NewJson, NewDesc, UpdPlatform, UpdDataSource, UpdSpLogRID, UpdBy, UpdDT)
		VALUES(@sNow,@sRecYear,@sRecMonth,ISNULL(@sSpName,''),ISNULL(@sUpdUUID,''),ISNULL(@sAgentCodeIn,''),ISNULL(@sDownAgentCodeIn,''),
		   ISNULL(@pOldJson,''),'', ISNULL(@pNewJson,''), '',ISNULL(@sUpdPlatform,'') ,ISNULL(@sUpdDataSource,'') ,@sUpdSpLogRID,@sUpdBy,@sNow);
       SELECT  @sAgentProfileLogRID = @@IDENTITY;

	  INSERT INTO SUNERP_Log.dbo.AgentProfileLogDtl(AgentProfileLogRID, CrtTimestamp, RecYear, RecMonth, UpdUUID, AgentCodeIn, DownAgentCodeIn, 
		UpdPlatform, UpdDataSource, LogGroup, LogType, RecTable, RecTableRID, 
		RecOldJson, RecOldDesc, RecNewJson, RecNewDesc, UpdBy, UpdDT)
		 SELECT  AgentProfileLogRID = @sAgentProfileLogRID ,@sNow,@sRecYear,@sRecMonth,@sUpdUUID,ISNULL(ds.AgentCodeIn,''), ISNULL(ds.DownAgentCodeIn,''), 
		   ISNULL(@sUpdPlatform,'') ,ISNULL(@sUpdDataSource,''), ds.LogGroup, ds.LogType, ds.RecTable, ds.RecTableRID, 
		   ISNULL(ds.RecOldJson,''), ISNULL(ds.RecOldDesc,''), ISNULL(ds.RecNewJson,''), ISNULL(ds.RecNewDesc,''),@sUpdBy,@sNow
		   FROM #sDataSet_AgentProfileLogDtl ds


		    

	END TRY
    BEGIN CATCH
	     PRINT('Error--------')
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
					EXEC spa.WriteJsonSpLog   @sProcedureName,   @pBaseJson, @pNewJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT
				
                END;
            ELSE
                THROW;             			
                              
     END CATCH;

	 IF @sTestMode = 999
	 BEGIN
	   PRINT @pOldJson
	   PRINT @pNewJson
	 END

	 --IF @sTestMode = 999
	 --BEGIN
	 --   SELECT  @sTestMode AS TestModel, @pOldJson, @pNewJson 
		--IF OBJECT_ID('tempdb..#sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog') IS NOT NULL
		--	 SELECT *  FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog;
	 --  	IF OBJECT_ID('tempdb..#sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog') IS NOT NULL
		--    SELECT *  FROM #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog
	   
	 --   SELECT '#sDataSet_AgentProfileLogDtl', *  FROM #sDataSet_AgentProfileLogDtl;
	 --END

	 IF OBJECT_ID('tempdb..#sBaseDataSet_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE  #sBaseDataSet_WriteAgentProfileLog;
	 IF OBJECT_ID('tempdb..#sRecBaseDataSet_WriteAgentProfileLog') IS NOT NULL	
		DROP TABLE #sRecBaseDataSet_WriteAgentProfileLog;
	 IF OBJECT_ID('tempdb..#sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_AgentProfileCommSetOld_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_AgentProfileCommSetNew_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_AgentProfileLogDtl') IS NOT NULL
		DROP TABLE #sDataSet_AgentProfileLogDtl;
	IF OBJECT_ID('tempdb..#sLocationGrpList_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sLocationGrpList_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sCageList_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sCageList_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_AgentProfileOverdueMarkerSetOld_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE  #sDataSet_AgentProfileOverdueMarkerSetNew_WriteAgentProfileLog;
    IF OBJECT_ID('tempdb..#sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_New_AgentProfileBPlayRatio_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_Old_AgentProfileBPlayRatio_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE  #sDataSet_New_AgentProfileHoldChipTran_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_Old_AgentProfileHoldChipTran_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_Old_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_New_AgentProfileSetEnableAppsSetting_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_Old_AgentProfileCreditSet_WriteAgentProfileLog;
	IF OBJECT_ID('tempdb..#sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog') IS NOT NULL
		DROP TABLE #sDataSet_New_AgentProfileCreditSet_WriteAgentProfileLog;
		
END
GO
