SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[test_SUN_SetAgentProfileCommSet_hct]
    (
	/*
	版面:SC1.1.9  SC1.1.10 SC1.1.11 SC1.1.12   Set OP#30231 個人化Phase2 佣金設定的Set 
	2019-06-20 Create
	2019-06-27 22:13 股東 是不用設置本戶(ProfileTranType = 'I'),如果設置了,說明傳參數有問題
	2019-06-30 加上UpdDataSource
	2019-06-30 22:00 加上Log到SpLog  ***s***
	2019-07-01 10:30 更改寫Log的方式  ***s***
	2019-07-07 14:30 Fix 第4層貨幣Save時的Error
    2019-07-01 Fix 第4層更新("UseAdvanced": "N", 下一層有Value, 會將第3層&第4層設置爲0的bug SpLogRID:1740,UpdUUID: 20190701155452993_1000_APC)
	2019-07-03 17:00 更改NUMERIC類型字段定義，應該是NUMERIC(18,4)     ***s***
	2019-07-12  OP#31659  股東下線設定 APPS佣金設定檢測API	
	2019-07-31 16:50:25 加上RAISERROR
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT,  爲了方便Debug, TestMode=999會select Input & 額外的信息
      @pJson NVARCHAR(MAX) , 
	  @pBaseLevel int,  --1/2/3/4   1:SC1.1.9本選項  2:SC1.1.10  地區  3.SC1.1.11  公司  4. SC1.1.12 貨幣
	  @pReturnResultSet CHAR(1) = 'N', 
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT

     /* --Example Call SP
	  
	DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [apiSet].[SUN_SetAgentProfileCommSet]
	 N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'[{
		"AgentCodeIn" : "100001018200",
		"ProfileTranType":"D",
		"CommList":[
                {
                    "RollTypeGroup":"CAPTITAL",
                    "UseAdvanced":"N",
					"CommRateNextMonth":10    
					
                },
                 {
                    "RollTypeGroup":"CASH",
                    "UseAdvanced":"N",
					"CommRateNextMonth":300    
                },
                {
                    "RollTypeGroup":"IOU",
                    "UseAdvanced":"Y",
					"CommRateNextMonth":null    
                }
            ]
	}]'
	,1,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT * FROM dbo.AgentProfileCommSet WHERE UpdDT > @sNow
	SELECT * FROM dbo.AgentProfileCommSetHist WHERE UpdDT > @sNow
	SELECT * FROM SUNERP_Log.dbo.SpLog WHERE CrtTimestamp > @sNow
	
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

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileCommSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sUpdateJson NVARCHAR(MAX),
			@sNow				DATETIME2 = dbo.fnUTC8Now();

			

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
       
		------Create Table------------
		BEGIN
		-- Insert db from Agent &  commList
		CREATE TABLE #sDataSet_SUNAgentProfileCommSetList
		(	       RowNum INT,
				   RowID BIGINT, 
				   CrtTimestamp DATETIME2(7), 
				   AgentCodeIn VARCHAR(14) , 
				   ProfileTranType VARCHAR(5) , 
				   BaseLevel INT, 
				   UseAdvanced VARCHAR(1) , 
				   LocationGrp VARCHAR(15) , 
				   CompNo INT, 
				   CageCodeIn VARCHAR(14), 
				   CageYear VARCHAR(4), 
				   CageMonth VARCHAR(4), 
				   CurrCode VARCHAR(3), 
				   RollTypeGroup VARCHAR(10), 
				   CommRate NUMERIC(18,4), 
				   HavePoint VARCHAR(1), 
				   RecStatus CHAR(1), 
				   UpdBy BIGINT, 
				   UpdDT DATETIME2(7), 
				   RecordState VARCHAR(1)
		);

		--Agent
		CREATE TABLE #sDataSet_SUNAgentProfileCommSet
		(
			RowNum INT,
			AgentCodeIn varchar(14), 
			ProfileTranType VARCHAR(5),
			RollTypeGroup VARCHAR(10), --BaseLevel 2/3/4
			UseAdvanced VARCHAR(1) , --BaseLevel 2/3/4
			LocationGrp VARCHAR(15) , --BaseLevel 3
			CompNo INT,   ---BaseLevel 4
			CageCodeIn VARCHAR(14) --BaseLevel 4
		);

		-- From Json CommList
		CREATE TABLE #sDataSet_SUNAgentProfileCommSet_CommList
		(	       RowNum INT,
				   RowID BIGINT, 
				   CrtTimestamp DATETIME2(7), 
				   AgentCodeIn VARCHAR(14) , 
				   ProfileTranType VARCHAR(5) , 
				   BaseLevel INT, 
				   UseAdvanced VARCHAR(1) , 
				   LocationGrp VARCHAR(15) , 
				   CompNo INT, 
				   CageCodeIn VARCHAR(14), 
				   CageYear VARCHAR(4), 
				   CageMonth VARCHAR(4), 
				   CurrCode VARCHAR(3), 
				   RollTypeGroup VARCHAR(10), 
				   CommRate NUMERIC(18,4), 
				   HavePoint VARCHAR(1), 
				   RecStatus CHAR(1), 
				   UpdBy BIGINT, 
				   UpdDT DATETIME2(7), 
				   RecordState VARCHAR(1)
		);

		;WITH cteCageList AS (	
			SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,cg.wCName AS CageCName,mc.wLocationGrp 
			    FROM RollsMary.dbo.mCage  cg with(NoLock)
				INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
			    WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0
		 )
		 SELECT * INTO #sCageList_SUN_SetAgentProfileCommSet
			FROM cteCageList;

		END

		------END Create Table------------
    
		BEGIN TRY
				/*2019-07-12  OP#31659  股東下線設定 APPS佣金設定檢測API		
			每月最後一天為月結日, 如果那天, 股東向APP 修改下月佣金, APP要提示用戶不能修改.
			條件:
			當踏入每月最後一天的00:00:00 起, 直至當天的23:59:59, 也不能修改下月佣金. 直至下月1號起, 股東才能在APP修改下月佣金設定
				*/
			DECLARE @sNowDate  DATE = @sNow,
					@sThisMonthEndDate DATE;				
			SELECT @sThisMonthEndDate = msp.wEndDateTime FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
			WHERE msp.wCompNo = 95 AND @sNowDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
			IF @sThisMonthEndDate = @sNowDate
			BEGIN
			    SET @pErrMsg = N'每月最後一天為月結日,,不能修改下月佣金設定'
				SET @pErrCode = 100301 
				RAISERROR(@pErrMsg,16,1)
			END

		    --Update Json, 轉爲跟db Field一致
			SELECT @pJson = REPLACE(@pJson,'UseAdvancedLoc','UseAdvanced');
			SELECT @pJson = REPLACE(@pJson,'UseAdvancedComp','UseAdvanced');
			SELECT @pJson = REPLACE(@pJson,'UseAdvancedCurrCode','UseAdvanced');
			SELECT @pJson = REPLACE(@pJson,'CommRateNextMonth','CommRate');

			-----Agent from Json Level1-----------
			INSERT INTO #sDataSet_SUNAgentProfileCommSet
				(
					RowNum,
					AgentCodeIn,
					ProfileTranType,
					RollTypeGroup,
					UseAdvanced,
					LocationGrp,
					CompNo,
					CageCodeIn
				)
				SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ) ,
						 AgentCodeIn,
						 ProfileTranType,
						 RollTypeGroup,
						 UseAdvanced,
						 LocationGrp,
						 CompNo,
						 CageCodeIn
						FROM    
							OPENJSON(@pJson)		
						WITH (
				 			AgentCodeIn varchar(14), 
							ProfileTranType VARCHAR(5),
							RollTypeGroup VARCHAR(10), --BaseLevel 2/3/4
							UseAdvanced VARCHAR(1) , --BaseLevel 2/3/4
							LocationGrp VARCHAR(15) , --BaseLevel 3
							CompNo INT,   ---BaseLevel 4
							CageCodeIn VARCHAR(14) --BaseLevel 4
					);  


			 --CommList from JSON 	   
			INSERT INTO #sDataSet_SUNAgentProfileCommSet_CommList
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
			   CageYear,
			   CageMonth,
			   CurrCode,
			   RollTypeGroup,
			   CommRate,
			   HavePoint,
			   RecStatus,
			   UpdBy,
			   UpdDT,
			   RecordState
		   )	  
			SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RollTypeGroup ) ,
				   RowID,
			   CrtTimestamp,
			   AgentCodeIn,
			   ProfileTranType,
			   BaseLevel,
			   UseAdvanced,
			   LocationGrp,
			   CompNo,
			   CageCodeIn,
			   CageYear,
			   CageMonth,
			   CurrCode,
			   RollTypeGroup,
			   CommRate,
			   HavePoint,
			   RecStatus,
			   UpdBy,
			   UpdDT,
			   RecordState
			FROM    
				OPENJSON(@pJson,'$[0].CommList')		
			WITH (
			   RowID BIGINT, 
			   CrtTimestamp DATETIME2(7), 
			   AgentCodeIn VARCHAR(14) , 
			   ProfileTranType VARCHAR(5) , 
			   BaseLevel INT, 
			   UseAdvanced VARCHAR(1) , --BaseLevel  1,2,3 (4不用,因爲已經是最後一層)
			   LocationGrp VARCHAR(15) ,  --BaseLevel 2
			   CompNo INT, 
			   CageCodeIn VARCHAR(14), 
			   CageYear VARCHAR(4), 
			   CageMonth VARCHAR(4), 
			   CurrCode VARCHAR(3),  --BaseLevel 4
			   RollTypeGroup VARCHAR(10) , --BaseLevel  1
			   CommRate NUMERIC(18,4) ,  --BaseLevel  1,2,3,4
			   HavePoint VARCHAR(1), --BaseLevel 2, 3, 4
			   RecStatus CHAR(1), 
			   UpdBy BIGINT, 
			   UpdDT DATETIME2(7), 
			   RecordState VARCHAR(1));   

			------------BaseLevel = 1--------------------------------
			IF @pBaseLevel = 1
			BEGIN
	
				   -- Gen List to db
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 1
					SELECT dtl.RowNum,
						   dtl.RowID,
						   dtl.CrtTimestamp,
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel ,
						   dtl.UseAdvanced,
						   LocationGrp = 'all',
						   CompNo = 0,
						   CageCodeIn = '',
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = '',
						   dtl.RollTypeGroup,
						   CommRate = ISNULL(dtl.CommRate,0),
						   HavePoint = 'N',
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState  FROM #sDataSet_SUNAgentProfileCommSet_CommList dtl, #sDataSet_SUNAgentProfileCommSet ds

					--Update的
					UPDATE ds
						SET RecordState = 'U', 
							CrtTimestamp = apcs.CrtTimestamp,
							RowID = apcs.RowID, 
							UpdBy = 0,
							RecStatus = apcs.RecStatus
					FROM #sDataSet_SUNAgentProfileCommSetList  ds
					INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup

				   -- Insert的
					UPDATE ds
						SET RecordState = 'I', 
							CrtTimestamp = @sNow,
							RowID = 0,
							UpdBy = 0,
							RecStatus = 'A'
						FROM #sDataSet_SUNAgentProfileCommSetList  ds
					LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
					WHERE apcs.RowID IS NULL;

			END
			------------END BaseLevel = 1--------------------------------

			------------BaseLevel = 2--------------------------------
			ELSE IF @pBaseLevel = 2
			BEGIN
	
				  -- Gen Agent to SetList
	  				 INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 2
					SELECT RowNum = 0,
						   RowID = ISNULL(apcs.RowID,0),
						   CrtTimestamp = ISNULL(apcs.CrtTimestamp,@sNow),
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel - 1 ,--設置的是上一層的
						   ds.UseAdvanced,--只是設置 UseAdvanced
						   LocationGrp = ISNULL(apcs.LocationGrp,'all'),
						   CompNo =  ISNULL(apcs.CompNo,'0'),
						   CageCodeIn =   ISNULL(apcs.CageCodeIn,''),
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = ISNULL(apcs.CurrCode,''),
						   ds.RollTypeGroup,
						   CommRate = ISNULL(apcs.CommRate,0),
						   HavePoint = ISNULL(apcs.HavePoint,'N'),
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState = (CASE WHEN apcs.RowID IS NOT NULL THEN 'U' ELSE 'I'  END) --有Record時 Update,否則新增
						  FROM  #sDataSet_SUNAgentProfileCommSet ds
						  LEFT JOIN  dbo.AgentProfileCommSet apcs ON apcs.AgentCodeIn = ds.AgentCodeIn AND  apcs.ProfileTranType = ds.ProfileTranType
						  AND apcs.BaseLevel = @pBaseLevel - 1  AND  apcs.CageYear = @sCageYearNext AND 
							 apcs.CageMonth = @sCageMonthNext AND  apcs.RollTypeGroup = ds.RollTypeGroup AND apcs.LocationGrp = 'all' AND apcs.RecStatus = 'A'
       
				   -- Gen CommList to SetList
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 2
					SELECT dtl.RowNum,
						   dtl.RowID,
						   dtl.CrtTimestamp,
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel ,
						   dtl.UseAdvanced,
						   LocationGrp = dtl.LocationGrp,
						   CompNo = 0,
						   CageCodeIn = '',
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = '',
						   ds.RollTypeGroup,
						   CommRate = ISNULL(dtl.CommRate,0),
						   HavePoint = dtl.HavePoint,
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState  FROM #sDataSet_SUNAgentProfileCommSet_CommList dtl, #sDataSet_SUNAgentProfileCommSet ds

					--Update的
					UPDATE ds
						SET RecordState = 'U', 
							CrtTimestamp = apcs.CrtTimestamp,
							RowID = apcs.RowID, 
							UpdBy = 0,
							RecStatus = apcs.RecStatus
					FROM #sDataSet_SUNAgentProfileCommSetList  ds
					INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup

				   -- Insert的
					UPDATE ds
						SET RecordState = 'I', 
							CrtTimestamp = @sNow,
							RowID = 0,
							UpdBy = 0,
							RecStatus = 'A'
						FROM #sDataSet_SUNAgentProfileCommSetList  ds
					LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup
					WHERE apcs.RowID IS NULL;

			END

			------------END BaseLevel = 2--------------------------------

			------------BaseLevel = 3--------------------------------
			ELSE IF @pBaseLevel = 3
			BEGIN
	
				  -- Gen Agent to SetList
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 3
					SELECT RowNum = 0,
						   RowID = ISNULL(apcs.RowID,0),
						   CrtTimestamp = ISNULL(apcs.CrtTimestamp,@sNow),
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel - 1 ,--設置的是上一層的
						   ds.UseAdvanced,--只是設置 UseAdvanced
						   LocationGrp = ISNULL(apcs.LocationGrp,ds.LocationGrp),
						   CompNo =  ISNULL(apcs.CompNo,'0'),
						   CageCodeIn =   ISNULL(apcs.CageCodeIn,''),
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = ISNULL(apcs.CurrCode,''),
						   ds.RollTypeGroup,
						   CommRate = ISNULL(apcs.CommRate,0),
						   HavePoint = ISNULL(apcs.HavePoint,'N'),
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState = (CASE WHEN apcs.RowID IS NOT NULL THEN 'U' ELSE 'I'  END) --有Record時 Update,否則新增
						  FROM  #sDataSet_SUNAgentProfileCommSet ds
						  LEFT JOIN  dbo.AgentProfileCommSet apcs ON apcs.AgentCodeIn = ds.AgentCodeIn AND  apcs.ProfileTranType = ds.ProfileTranType
						  AND apcs.BaseLevel = @pBaseLevel - 1  AND  apcs.CageYear = @sCageYearNext AND 
							 apcs.CageMonth = @sCageMonthNext AND  apcs.RollTypeGroup = ds.RollTypeGroup AND apcs.LocationGrp = ds.LocationGrp AND apcs.RecStatus = 'A'

				   -- Gen List to db
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 3
					SELECT dtl.RowNum, 
						   dtl.RowID,
						   dtl.CrtTimestamp,
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel ,
						   dtl.UseAdvanced,
						   LocationGrp = ds.LocationGrp,
						   CompNo = dtl.CompNo,
						   CageCodeIn = dtl.CageCodeIn,
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = '',
						   ds.RollTypeGroup,
						   CommRate = ISNULL(dtl.CommRate,0),
						   HavePoint = dtl.HavePoint,
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState  FROM #sDataSet_SUNAgentProfileCommSet_CommList dtl, #sDataSet_SUNAgentProfileCommSet ds

					--Update的
					UPDATE ds
						SET RecordState = 'U', 
							CrtTimestamp = apcs.CrtTimestamp,
							RowID = apcs.RowID, 
							UpdBy = 0,
							RecStatus = apcs.RecStatus
					FROM #sDataSet_SUNAgentProfileCommSetList  ds
					INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn

				   -- Insert的
					UPDATE ds
						SET RecordState = 'I', 
							CrtTimestamp = @sNow,
							RowID = 0,
							UpdBy = 0,
							RecStatus = 'A'
						FROM #sDataSet_SUNAgentProfileCommSetList  ds
					LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn
					WHERE apcs.RowID IS NULL;

			END

			------------END BaseLevel = 3--------------------------------

			------------BaseLevel = 4--------------------------------
			ELSE IF @pBaseLevel = 4
			BEGIN

				  -- Gen Agent to SetList
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 3
					SELECT RowNum = 0,
						   RowID = ISNULL(apcs.RowID,0),
						   CrtTimestamp = ISNULL(apcs.CrtTimestamp,@sNow),
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel - 1 ,--設置的是上一層的
						   ds.UseAdvanced,--只是設置 UseAdvanced
						   LocationGrp = ISNULL(apcs.LocationGrp,cg.wLocationGrp),
						   CompNo =  ISNULL(apcs.CompNo,ds.CompNo),
						   CageCodeIn =   ISNULL(apcs.CageCodeIn,ds.CageCodeIn),
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = ISNULL(apcs.CurrCode,''),
						   ds.RollTypeGroup,
						   CommRate = ISNULL(apcs.CommRate,0),
						   HavePoint = ISNULL(apcs.HavePoint,'N'),
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState = (CASE WHEN apcs.RowID IS NOT NULL THEN 'U' ELSE 'I'  END) --有Record時 Update,否則新增
						  FROM  #sDataSet_SUNAgentProfileCommSet ds
						  LEFT JOIN  #sCageList_SUN_SetAgentProfileCommSet cg ON ds.CageCodeIn = cg.CageCodeIn
						  LEFT JOIN  dbo.AgentProfileCommSet apcs ON apcs.AgentCodeIn = ds.AgentCodeIn AND  apcs.ProfileTranType = ds.ProfileTranType
						  AND  apcs.CageYear = @sCageYearNext AND  apcs.CageMonth = @sCageMonthNext AND   apcs.BaseLevel = @pBaseLevel - 1 
						  AND  apcs.RollTypeGroup = ds.RollTypeGroup  AND apcs.LocationGrp = cg.wLocationGrp
						  AND apcs.CageCodeIn = ds.CageCodeIn AND apcs.RecStatus = 'A' --第3層

				   -- Gen List to db
				   INSERT INTO #sDataSet_SUNAgentProfileCommSetList(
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
							   CageYear,
							   CageMonth,
							   CurrCode,
							   RollTypeGroup,
							   CommRate,
							   HavePoint,
							   RecStatus,
							   UpdBy,
							   UpdDT,
							   RecordState
					)
					--BaseLevel = 4
					SELECT dtl.RowNum,
						   dtl.RowID,
						   dtl.CrtTimestamp,
						   ds.AgentCodeIn,
						   ds.ProfileTranType,
						   BaseLevel =  @pBaseLevel ,
						   dtl.UseAdvanced,
						   LocationGrp = NULL, --要根據CompNo從mCompany取LocationGrp
						   CompNo = ds.CompNo,
						   CageCodeIn = ds.CageCodeIn,
						   CageYear = @sCageYearNext,
						   CageMonth = @sCageMonthNext,
						   CurrCode = dtl.CurrCode,
						   ds.RollTypeGroup,
						   CommRate = ISNULL(dtl.CommRate,0),
						   HavePoint = dtl.HavePoint,
						   RecStatus = 'A',
						   UpdBy = 0,
						   UpdDT = @sNow,
						   RecordState  FROM #sDataSet_SUNAgentProfileCommSet_CommList dtl, #sDataSet_SUNAgentProfileCommSet ds

					--根據CompNo從mCompany取LocationGrp
					UPDATE  ds
						SET ds.LocationGrp = c.wLocationGrp
						FROM #sDataSet_SUNAgentProfileCommSetList ds 
							INNER JOIN RollsMary.dbo.mCompany c ON ds.CompNo = c.wCompNo

					--Update的
					UPDATE ds
						SET RecordState = 'U', 
							CrtTimestamp = apcs.CrtTimestamp,
							RowID = apcs.RowID, 
							UpdBy = 0,
							RecStatus = apcs.RecStatus
					FROM #sDataSet_SUNAgentProfileCommSetList  ds
					INNER JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn AND apcs.CurrCode = ds.CurrCode

				   -- Insert的
					UPDATE ds
						SET RecordState = 'I', 
							CrtTimestamp = @sNow,
							RowID = 0,
							UpdBy = 0,
							RecStatus = 'A'
						FROM #sDataSet_SUNAgentProfileCommSetList  ds
					LEFT JOIN dbo.AgentProfileCommSet apcs ON apcs.RecStatus = 'A' AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CageYear = apcs.CageYear AND 
							ds.CageMonth = apcs.CageMonth AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.CageCodeIn = ds.CageCodeIn AND apcs.CurrCode = ds.CurrCode
					WHERE apcs.RowID IS NULL;

			END

			------------END BaseLevel = 4--------------------------------

			---股東 是不用設置本戶(ProfileTranType = 'I'),如果設置了,說明傳參數有問題
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1  FROM #sDataSet_SUNAgentProfileCommSet ds WHERE ds.ProfileTranType = 'I' AND [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,'N') = 'Y')
		    BEGIN
				SET @pErrMsg = N'Param有問題, 下線預設要傳ProfileTranType = D'
			END

			---Check 
			--開啓APP
		    IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1  FROM #sDataSet_SUNAgentProfileCommSet ds WHERE [dbo].[fnGetIsAgentEnableAppsSettingOnAgentProfileSet](ds.AgentCodeIn,(CASE WHEN ds.ProfileTranType = 'D' THEN 'N' ELSE 'Y' END)) = 'N')
		    BEGIN
				SET @pErrMsg = N'沒有開啓可以APP進行修改'
			END

			--股東才可以進行APP設定
			IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1  FROM #sDataSet_SUNAgentProfileCommSet ds WHERE  [dbo].[fnGetAgentIsShare](ds.AgentCodeIn,(CASE WHEN ds.ProfileTranType = 'D' THEN 'N' ELSE 'Y' END)) = 'N')
		    BEGIN
				SET @pErrMsg = N'不是股東,或上線不是股東,不能APP進行修改'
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
					
				SELECT @sUpdateJson = (
						SELECT *  FROM #sDataSet_SUNAgentProfileCommSetList ds FOR JSON PATH  
					);	
				
				--@sTestMode = 999 Print Input	
				IF @sTestMode = 999	
				BEGIN
					SELECT @pJson AS Json, @pBaseLevel AS BaseLevel
					SELECT 'JSON Agent',*  FROM #sDataSet_SUNAgentProfileCommSet
					SELECT 'Json CommList',*  FROM #sDataSet_SUNAgentProfileCommSet_CommList
					SELECT 'CommSetList',*  FROM #sDataSet_SUNAgentProfileCommSetList;
				END	    
				--APPS_SC_SET_AG_COMMSET
--APPS_SC_SET_AG_COMMSET_LOCATION
--APPS_SC_SET_AG_COMMSET_COMP
--APPS_SC_SET_AG_COMMSET_CURRCODE
				SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource = CONCAT('APPS_SC_',
												CASE @pBaseLevel WHEN  1 THEN 'SET_AG_COMMSET'
																 WHEN  2 THEN 'SET_AG_COMMSET_LOCATION'
																 WHEN  3 THEN 'SET_AG_COMMSET_COMP'
																 WHEN  4 THEN 'SET_AG_COMMSET_CURRCODE'
												    ELSE '' END)
						FOR JSON PATH
				) ;   		

				EXEC [test].[test_SetProcessAgentProfileCommSet_hct] @pBaseJson = @pBaseJson ,             -- nvarchar(max)
                                       @pJson = @sUpdateJson,                 -- nvarchar(max)
                                       @pMainCompNo = 10,             -- int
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
					 EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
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
		
        
        IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCommSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileCommSet;
		IF OBJECT_ID('tempdb..#sBaseDataSet_SUNAgentProfileCommSet') IS NOT NULL
			DROP TABLE #sBaseDataSet_SUNAgentProfileCommSet;
	    IF OBJECT_ID('tempdb..#sCageList_SUN_SetAgentProfileCommSet') IS NOT NULL
			DROP TABLE  #sCageList_SUN_SetAgentProfileCommSet;
    END;
GO
