SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessAgentProfileCommSet]
    (
	/*
	版面: OP#30231 個人化Phase2 佣金設定的Set , 有處理Check的Logic
	2019-06-20 Create  ***s***
    2019-06-25 RollTypeGroup: CHIP-->IOU    ***s***
	2019-06-28  設置基本UseAdvanced='N'時, 要自動更改下一層的Data爲基本的,不再T, 用 RecStatus='A'  除了第4層不用處理(BaseLevel=4)  ***s***
			1.某一層設置進階爲'N'時, 自動將下一層設置一樣  2.下一層沒有時, 會自動新增.  3.上一層或上上層沒有時, 會自動新增,  ***s***
    2019-06-29 進一步加上Check, 完善Logic ***s***
	2019-06-30 加上UpdDataSource , UpdDataAction , UpdUUID ,沒有變動時, 不會Save到Db(但會Update 1 Record) & 更新的Log,  ***s***
	2019-06-30 22:30 上一層UseAdvanced='N'時,下一層同時更新 ***s***
	2019-07-01  寫入一條Record UseAdvanced='Y'時,要找上一層更新 ***s***
	2019-07-02  完善SP &  第4層UseAdvanced='N',因爲UseAdvanced是For下一層, 第4層已經是最後一層, 設置爲Y沒意義 ***s***
	2019-07-02 17:30 加上Part07 Full Insert   ***s***
	2019-07-03 17:00 更改NUMERIC類型字段定義，應該是NUMERIC(18,4)     ***s***
	2019-07-08 加上 AgentProfileLog  ***s***
	2019-07-09  RecKey處理  ***s***
	2019-07-31 下線預設(ProfileTranType = 'D'),更新下線佣金設定
	2019-08-06 10:03:14  韓國, 澳洲DEFAULT HKD Set時加上Check  ***s***
	2019-08-06 17:37:41   OP#31659  股東下線設定 APPS佣金設定檢測API	改到SetProcess, 
	2019-08-08 09:26:39  DefaultCommRate Check(改爲最大, 因爲Sync Data時過不了) ***s***
	2019-08-08 10:00:14 因爲Sync Data有問題, 暫去掉DefaultCommRate Check ***s***
	2019-08-09 12:04:05 修改AgentProfileCommSet 本次操作未執行前已經有數據重複時的提示 ***s***
	2019-08-31 11:47:25 Mary 佣金設定每月最後一天也可以改佣金UpdDataSource= MARY_UPDATE_COMMISSION_SETTING [spa].[SetSettleItemSet]-->[spa].[SetProcessUpdateCommissionSettingToAgentProfileCommSet] ***s***
	 
	*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  --@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) = NULL,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
   /*
  DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[SetProcessAgentProfileCommSet]
	N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46",
		"UpdDataSource": "Demo"
	  }',
	N'{
		"RowID": 99000000012467,
		"CrtTimestamp": "2019-06-20 11:33:23.467",
		"AgentCodeIn": "1000010856",
		 "ProfileTranType": "D",
		"CageYear": "2019",
		"CageMonth": "06",
		"BaseLevel": 1,
		"RollTypeGroup": "CAPTITAL",
		"LocationGrp": "all",
		"CompNo": 0,
		"CageCodeIn": "",
		"CurrCode": "",
		"UseAdvanced": "N",
		"CommRate": 30,
		"HavePoint": "Y",
		"RecStatus": "A",
		"UpdBy": 0,
		"UpdDT": "2019-06-20 11:33:23.467",
	   "RecordState":"U"}'
		,0,'Y',@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT * FROM dbo.AgentProfileCommSet WHERE UpdDT > @sNow
	SELECT * FROM dbo.AgentProfileCommSetHist WHERE UpdDT > @sNow
	  */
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

		/*
		  2019-06-29 佣金設定SetProcesss SP 主要Logic處理  ***s***

		  ***Part01*** 	 
		  Create TempTable

		  ***Part02***  
		  從Json讀取Data, Init基本Data, 包括1.LocationGrp 2.CompNo 3.Cage 等

		  ***Part03***  
		  Base Check Json的Param, 包括每個Field的 Value是否正確,  e.g.AgentCodeIn要在mAgent裏面, 並且wStatus='T'等
		  Check到有Error時,直接RAISERROR

		  ***Part04***  
		  根據RowID是否 = 0, 來決定是Insert/Update, 在此基本, Check 要Insert的Data是否跟AgentProfileCommSet重複
		  Check到有Error時,直接RAISERROR

		  ***Part05***  
		  Json的Record經過處理後, 寫入AgentProfileCommSet, 每一條Json Record, 寫入一條Record到db

	      ***Part06***  
		  根據Json寫入的Data要進行關聯性Insert/Update, 1.某一層設置進階爲'N'時, 自動將下一層設置一樣  2.下一層沒有時, 會自動新增.  3.上一層或上上層沒有時, 會自動新增等	  

		  ****Part07***  Full Insert,
		  完整性寫入,當每次修改需要完整性寫入時,Part07才需要, 當SP有運行速度的考量時, Part07會重新審視
		
		*/

        DECLARE @sThisTableName VARCHAR(50) = 'AgentProfileCommSet' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sErrorInfo    NVARCHAR(100),
			@sUpdateJson    NVARCHAR(MAX),
			@sCageYear		 VARCHAR(4),
			@sCageMonth	     VARCHAR(2),
			@sUUID VARCHAR(30),
			@sNow				DATETIME2 = dbo.fnUTC8Now();

		SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'APC')
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';


		----------***Part01*** Create Table----------------------------------
		BEGIN
			/*	***Part01*** 	 
				Create TempTable */
			CREATE  TABLE #sDataSet_SetProcessAgentProfileCommSet(
					RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
					CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
					HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36), UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)); 
      
	  		--UI/API直接更新的列表   2019-07-08
			CREATE  TABLE #sDataSet_SetProcessAgentProfileCommSet_UpdateList(
					RowNum BIGINT,
					RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
					CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
					HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),  UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
					);

		   CREATE TABLE #sLocationGrpList
		   (
			 wLocation NVARCHAR(50),
			 Title NVARCHAR(50),
			 LocationGrp VARCHAR(15),
			 SeqNo SMALLINT
		   );

		   CREATE TABLE  #sCageList
		   (
			  CompNo INT,
			  CageCodeIn VARCHAR(14),
			  LocationGrp VARCHAR(15)
		   );

		   DECLARE @sAgentCodeIn VARCHAR(14),
			     @sProfileTranType  VARCHAR(5);

		   CREATE TABLE #sAgentListBaseAdvancedList (
				    RowNum INT IDENTITY(1,1),
					AgentCodeIn VARCHAR(14),
					ProfileTranType  VARCHAR(5),
					CageYear VARCHAR(4), 
					CageMonth VARCHAR(4)
				);

		  CREATE TABLE #sAgentDownList (
				    RowNum INT IDENTITY(1,1),
					AgentCodeIn VARCHAR(14)
				);
             
			--用於上一層或下一層少了,或關聯的層級更新
		   CREATE TABLE #sDataSet_ProcessNextLevelAgentProfileCommSetList
			 (  RowNum INT ,
				   RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
				   CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
				  HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36), UpdDataAction INT, UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			  );
           -- 用於更新準備寫入db的UseAdvanced
		   CREATE TABLE #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList
			 (  RowNum INT ,
				   RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
				   CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
				  HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36), UpdDataAction INT, UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1),UseUpLvlAdvanced VARCHAR(1)
			  );

			--Full Insert完整性寫入
			CREATE TABLE #sDataSet_Full_ProcessAgentProfileCommSetList
			 (  RowNum INT ,
				   RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
				   CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
				  HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36), UpdDataAction INT, UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1),UseUpLvlAdvanced VARCHAR(1)
			  );

			  --下線預設(ProfileTranType = 'D'),更新下線佣金設定
			CREATE TABLE #sDataSet_Down_ProcessAgentProfileCommSetList
			 (  RowNum INT ,
				   RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
				   CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
				  HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),UpdDataSource VARCHAR(50), UpdDataAction INT, UpdUUID VARCHAR(30), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1)
			  );

			 --預設DefaultCommRate CurrCode
			 CREATE TABLE #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet(
				   RollTypeGroup VARCHAR(10),  LocationGrp VARCHAR(15), CompNo INT, CageCodeIn VARCHAR(14), CurrCode VARCHAR(3), DefaultCommRate NUMERIC(18,4) 
				);
			
		  
	   END
		----------END ***Part01*** Create Table----------------------------------
           

    	----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			 
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sUpdDataSource  VARCHAR(50)

		SELECT * 
		INTO #sBaseDataSet_SetProcessAgentProfileCommSet
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7),
			UpdDataSource VARCHAR(50)
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_SetProcessAgentProfileCommSet ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now()),
				@sUpdDataSource = ISNULL(ds.UpdDataSource,'')
			FROM #sBaseDataSet_SetProcessAgentProfileCommSet ds
		END
		---------- END Base Param------------------------------------
		   
        BEGIN TRY
			-- Log Json SP Param  ***s***
			DECLARE  @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
			EXEC spa.WriteJsonSpLog   @sSpName,   @pBaseJson, @pJson,  @pErrCode,  @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT

		   -------***Part02*** Open Json & Init Data -----------------------------
		   BEGIN
			    /*
				   ***Part02***  
				   從Json讀取Data, Init基本Data, 包括1.LocationGrp 2.CompNo 3.Cage 等
				*/
			   --Open Json
				INSERT INTO #sDataSet_SetProcessAgentProfileCommSet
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
					RecKey,
					UpdBy,
					UpdDT,
					RecordState
				)
				SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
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
						RecKey,
						UpdBy,
						UpdDT,
						RecordState 
				FROM    
					OPENJSON(@pJson) 		
				WITH (
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
						CompNo INT, CageCodeIn VARCHAR(14), CageYear VARCHAR(4), CageMonth VARCHAR(4), CurrCode VARCHAR(3), RollTypeGroup VARCHAR(10), CommRate NUMERIC(18,4), 
						HavePoint VARCHAR(1), RecStatus CHAR(1),RecKey VARCHAR(36),  UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));     

				--Get LocationGrpList
				INSERT INTO #sLocationGrpList
				(
					wLocation,
					Title,
					LocationGrp,
					SeqNo
				)
				SELECT wLocation =  mc.wLocation
					,Title = ISNULL(ml.wTitle, mc.wLocation)
					,LocationGrp = ISNULL(mc.wLocationGrp, '')
					,SeqNo = ml.wSeqNo	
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


				-- Cage List 晨麗/COD/卡卡灣等所有地區公司
				;WITH cteCageList AS (	
					SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,mc.wLocationGrp AS LocationGrp
						FROM RollsMary.dbo.mCage  cg with(NoLock)
						INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
						WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0
				 )
				 INSERT INTO #sCageList(CompNo, CageCodeIn, LocationGrp)
				  SELECT c.CompNo, c.CageCodeIn, c.LocationGrp  FROM cteCageList c;
				  
				  
				--預設CommRate CurrCode
				INSERT INTO #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet(RollTypeGroup, LocationGrp, CompNo, CageCodeIn, CurrCode, DefaultCommRate)
				 SELECT  RollTypeGroup = CASE WHEN (esis.wRollTypeCode = 'CI') THEN 'IOU' 
									WHEN (esis.wRollTypeCode = 'S') THEN 'CAPTITAL' 
									WHEN (esis.wRollTypeCode = 'C') THEN 'CASH' 
								END, 
						LocationGrp = mc.wLocationGrp,
						CompNo = esis.wCompNo,
						CageCodeIn = esis.wCageCodeIn,
						CurrCode = esis.wCurrCode,
						DefaultCommRate = (ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0)) * 10
					FROM RollsMary.dbo.eSettleItemSet esis
						INNER JOIN RollsMary.dbo.mChip mc2 ON mc2.wChipCode = esis.wChipCode AND mc2.wCompNo = esis.wCompNo
						INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = esis.wCompNo
					WHERE esis.wExpireYearMth = '' AND mc.wNotForRolling = 0 AND esis.wType = 'D'
						AND mc2.wChipType IN ('A','AB') AND esis.wRollTypeCode IN ('CI', 'C', 'S') AND esis.wLineGrp = '' AND (ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0)) * 10 > 0
					GROUP BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wCurrCode, esis.wRollTypeCode, esis.wCommRate02, esis.wCommRate10 ,esis.wAgentCodeIn
					ORDER BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wCurrCode, esis.wRollTypeCode, esis.wCommRate02, esis.wCommRate10, esis.wAgentCodeIn;

			END
		   -------END ***Part02*** Open Json & Init Data -----------------------------	
		   		
					
           ----------***Part03*** Base Check Param----------------------------------------
		   BEGIN
		       /*
			   	   ***Part03***  
			       Base Check Json的Param, 包括每個Field的 Value是否正確,  e.g.AgentCodeIn要在mAgent裏面, 並且wStatus='T'等
			   */ 
			   				/*2019-07-12  OP#31659  股東下線設定 APPS佣金設定檢測API		
			每月最後一天為月結日, 如果那天, 股東向APP 修改下月佣金, APP要提示用戶不能修改.
			條件:
			當踏入每月最後一天的00:00:00 起, 直至當天的23:59:59, 也不能修改下月佣金. 直至下月1號起, 股東才能在APP修改下月佣金設定
			2019-08-31 11:47:25 Mary 佣金設定每月最後一天也可以改佣金UpdDataSource= MARY_UPDATE_COMMISSION_SETTING [spa].[SetSettleItemSet]-->[spa].[SetProcessUpdateCommissionSettingToAgentProfileCommSet]
				*/
				DECLARE @sNowDate  DATE = @sNow,
						@sThisMonthEndDate DATE;				
				SELECT @sThisMonthEndDate = msp.wEndDateTime FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
				WHERE msp.wCompNo = 95 AND @sNowDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;
				IF ISNULL(@sUpdDataSource,'')  <> 'MARY_UPDATE_COMMISSION_SETTING' AND  @sThisMonthEndDate = @sNowDate
				BEGIN
					SET @pErrMsg = N'每月最後一天為月結日,,不能修改下月佣金設定'
					SET @pErrCode = 100301 
					RAISERROR(@pErrMsg,16,1)
				END

				IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds)
				BEGIN
					SET @pErrMsg = N'SetProcessAgentProfileCommSet Json沒Record';
					SET @pErrCode = 301160301;
					RAISERROR(@pErrMsg,16,1);
				END

				IF NOT EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ds.RecordState IN('I','U','D'))
				BEGIN
					SET @pErrMsg = N'RecordState Not Exist I/U/D';
					SET @pErrCode = 2001160318;
					 RAISERROR(@pErrMsg,16,1);
				END
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.RecordState,'') NOT IN('I','U','D'))
				BEGIN

					SET @pErrMsg = N'RecordState Must be I/U/D';
					SET @pErrCode = 201160318;
					 RAISERROR(@pErrMsg,16,1);
				END


				--Check Field RowID
				--RowID當RecordState='I'時RowID必須爲0
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ds.RecordState = 'I' AND ISNULL(ds.RowID,-1) <> 0)
				BEGIN
					SET @pErrMsg = N'新增時, RowID Must be 0';
					SET @pErrCode = 201160318;
					RAISERROR(@pErrMsg,16,1);
				END

				--RowID當RecordState='U'/D時RowID IN AgentProfileCommSet
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds 
																	LEFT JOIN  dbo.AgentProfileCommSet apcs ON ds.RowID = apcs.RowID
																		WHERE ds.RecordState IN('U','D') AND  apcs.RowID IS NULL)
				BEGIN
					SET @pErrMsg = N'RowID Not Exist in db';
					SET @pErrCode = 201160318;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field AgentCodeIn  IN  dbo.mAgent
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I')
															 WHERE ma.wAgentCodeIn IS NULL)
				BEGIN
					IF EXISTS(SELECT 1
					   FROM #sDataSet_SetProcessAgentProfileCommSet ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T')
					BEGIN
						SELECT TOP 1 @sErrorInfo  = CONCAT('wAgentCodeIn=',ma.wAgentCodeIn)
							FROM #sDataSet_SetProcessAgentProfileCommSet ds
							INNER JOIN RollsMary.dbo.mAgent ma ON ds.AgentCodeIn = ma.wAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus = 'T'
						SET @pErrMsg = CONCAT(N'不能修改, Agent Status=T, ',@sErrorInfo) ;
					END
					ELSE
					BEGIN
						SET @pErrMsg = N'AgentCodeIn Not Exist';
					END
					SET @pErrCode = 113010001;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field  ProfileTranType IN  I/D
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.ProfileTranType,'') NOT IN('I','D'))
				BEGIN
					SET @pErrMsg = N'ProfileTranType Must be I/D';
					SET @pErrCode = 201160316;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field  CageYear  not empty
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.CageYear,'')  = '')
				BEGIN
					SET @pErrMsg = N'CageYear Must be value ';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END

				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNUMERIC( ds.CageYear)  <> 1 OR LEN(RTRIM(LTRIM(ds.CageYear))) <> 4)
				BEGIN
					SET @pErrMsg = N'CageYear必須爲4位數的年份e.g.2019 ';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field  CageMonth not empty
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.CageMonth,'')  = '')
				BEGIN
					SET @pErrMsg = N'CageMonth Must be value ';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END

				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNUMERIC(ds.CageMonth) <> 1 OR LEN(RTRIM(LTRIM(ds.CageMonth))) <> 2)
				BEGIN
					SET @pErrMsg = N'CageMonth必須爲2位數的月份e.g. 01';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END
			
				--Check Field  BaseLevel  IN  1/2/3/4
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.BaseLevel,0) NOT IN(1,2,3,4))
				BEGIN
					SET @pErrMsg = N'BaseLevel Must be 1/2/3/4';
					SET @pErrCode = 201160302;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field  RollTypeGroup  IN CAPTITAL/CASH/CHIP
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.RollTypeGroup,'') NOT IN('CAPTITAL','CASH','IOU'))
				BEGIN
					SET @pErrMsg = N'RollTypeGroup Must be CAPTITAL/CASH/IOU';
					SET @pErrCode = 201160318;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field  CurrCode 
				--2019-08-06 10:03:14  韓國, 澳洲DEFAULT HKD
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds 
									WHERE ISNULL(ds.CurrCode,'') NOT IN(
											SELECT item FROM dbo.fnSplit((SELECT ',' + + CASE WHEN mc.wLocationGrp IN('aust01','aust02','kor01') THEN 'HKD' ELSE  wCurrCodeAvailable END 
												FROM RollsMary.dbo.mCompany mc WITH(NoLock) 
												WHERE mc.wCompNo = ds.CompNo
												GROUP BY mc.wLocationGrp, mc.wCurrCodeAvailable   FOR XML PATH('') 	), ',')
											  WHERE item != '' GROUP BY item) 
								AND ds.BaseLevel='4')
				BEGIN
					SET @pErrMsg = N'CurrCode Not Exist';
					SET @pErrCode = 201160318;
					RAISERROR(@pErrMsg,16,1);
				END

				--Check Field LocationGrp
				--LocationGrp在#sLocationGrpList要存在(all時不用Check)
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN #sLocationGrpList grp  ON ds.LocationGrp = grp.LocationGrp
															 WHERE grp.LocationGrp IS NULL AND ISNULL(ds.LocationGrp,'') <> 'all')
				BEGIN
					SELECT TOP 1 @sErrorInfo = CONCAT('LocationGrp=',ds.LocationGrp,',CageCodeIn=',ds.CageCodeIn,',RowID=',ds.RowID,',AgentCodeIn=',ds.AgentCodeIn,',',ds.ProfileTranType,',',ds.BaseLevel) FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN #sLocationGrpList grp  ON ds.LocationGrp = grp.LocationGrp
															 WHERE grp.LocationGrp IS NULL AND ISNULL(ds.LocationGrp,'') <> 'all' 
					SET @pErrMsg = N'LocationGrp Not Exist ' + ISNULL(@sErrorInfo,'');

					SET @pErrCode = 201160312;
					RAISERROR(@pErrMsg,16,1);
				END

				--LocationGrp 第1層時,一定爲all
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
										WHERE ds.BaseLevel = 1 AND  ISNULL(ds.LocationGrp,'') <> 'all')
				BEGIN
					SET @pErrMsg = N'BaseLevel = 1時, LocationGrp要爲 all';
					SET @pErrCode = 201160312;
					RAISERROR(@pErrMsg,16,1);
				END

				--LocationGrp 不是第1層時,不能爲all
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
										WHERE ds.BaseLevel <> 1 AND  ISNULL(ds.LocationGrp,'') = 'all')
				BEGIN
					SET @pErrMsg = N'BaseLevel <> 1時, LocationGrp不能爲 all';
					SET @pErrCode = 201160312;
					RAISERROR(@pErrMsg,16,1);
				END


				--Check Field CompNo IN mCompany
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN RollsMary.dbo.mCompany c  ON ds.CompNo = c.wCompNo
															 WHERE c.wCompNo IS NULL AND ISNULL(ds.CompNo,-1) <> 0)
				BEGIN
					SET @pErrMsg = N'CompNo Not Exist';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END
				--公司取mCage時 加上AND wNotForRolling = 0,所以公司要加上wNotForRolling的Check
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN RollsMary.dbo.mCompany c  ON ds.CompNo = c.wCompNo 
															 WHERE  ISNULL(ds.CompNo,-1) <> 0 AND c.wNotForRolling <> 0)
				BEGIN
					SET @pErrMsg = N'中央帳房的CompNo不用設置佣金, 必須 wNotForRolling = 0';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END
			
				--Check Field  CageCodeIn
				--3/4層時, CageCodeIn IN dbo.mCage
				IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
																LEFT JOIN RollsMary.dbo.mCage c  ON ds.CageCodeIn = c.wCageCodeIn
															 WHERE c.wCageCodeIn IS NULL AND ds.BaseLevel IN(3,4))
				BEGIN
					SET @pErrMsg = N'CageCodeIn Not Exist';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END

				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds
									LEFT JOIN  #sCageList c ON ds.CageCodeIn = c.CageCodeIn  
									WHERE ds.BaseLevel IN(3,4) AND (ds.CompNo <> c.CompNo OR ds.LocationGrp <> c.LocationGrp))
				BEGIN
					SET @pErrMsg = N'CageCodeIn & LocationGrp  &  CompNo Not Match';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);	

				END


			
				--1/2層時, CageCodeIn IS Empty
				IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds  WHERE  ds.BaseLevel IN(1,2) AND  ISNULL(ds.CageCodeIn,'') <> '')
				BEGIN
					SET @pErrMsg = N'1/2層時, CageCodeIn不能設置Value';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END			

						  
				--Check Field  CurrCode
				--1/2/3層時, CurrCode不能有值
				IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.CurrCode,'')  <> '' AND ds.BaseLevel IN(1,2,3))
				BEGIN
					SET @pErrMsg = N'BaseLevel不是第4層貨幣時, 不需要設置貨幣 ';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END
				--4層時, CurrCode要有值
				IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.CurrCode,'')  = '' AND ds.BaseLevel = 4)
				BEGIN
					SET @pErrMsg = N'BaseLevel爲第4層貨幣時, 需要設置貨幣 ';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END	

				


				--UseAdvanced Y/N
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.UseAdvanced,'') NOT IN('Y','N'))
				BEGIN
					SET @pErrMsg = N'UseAdvanced Must be Y/N';
					SET @pErrCode = 101160321;
					RAISERROR(@pErrMsg,16,1);
				END
								 
				 --CommRate 不能小於0
				IF ISNULL(@pErrMsg,'') = '' AND EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.CommRate,0) < 0)
				BEGIN
					SET @pErrMsg = N'CommRate不能小於0';
					SET @pErrCode = 201160303;
					RAISERROR(@pErrMsg,16,1);
				END     
			 
				 --HavePoint  IN Y/N
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.HavePoint,'') NOT IN('Y','N'))
				BEGIN
					SET @pErrMsg = N'HavePoint Must be Y/N';
					SET @pErrCode = 201160308;
					RAISERROR(@pErrMsg,16,1);
				END

				 --RecStatus   A/T 
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ISNULL(ds.RecStatus,'') NOT IN('A','T'))
				BEGIN
					SET @pErrMsg = N'RecStatus Must be A/T';
					SET @pErrCode = 201160318;
					RAISERROR(@pErrMsg,16,1);
				END

				--2019-08-07 08:55:31 DefaultCommRate Check ***s***
				--注:UAT會有CageCodeIn爲Empty的
				--1層 DefaultCommRate
				/*2019-08-08 10:00:14 因爲Sync Data有問題, 暫去掉DefaultCommRate Check ***s***
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds  
						INNER JOIN (SELECT RollTypeGroup, DefaultCommRate = MAX(g.DefaultCommRate)  FROM  #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet g 
									GROUP BY g.RollTypeGroup) 
						dcrc ON ds.RollTypeGroup = dcrc.RollTypeGroup 
						WHERE  ds.BaseLevel = 1 AND ds.UseAdvanced = 'N' AND ds.CommRate > ISNULL(dcrc.DefaultCommRate,0))
				BEGIN
					SET @pErrMsg = N'佣金超預設(第1層基本設置)';
					SET @pErrCode = 201160305;
					RAISERROR(@pErrMsg,16,1);
				END	

				--2層 DefaultCommRate
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds  
						INNER JOIN (SELECT RollTypeGroup,LocationGrp, DefaultCommRate = MAX(g.DefaultCommRate)  FROM  #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet g 
									GROUP BY g.RollTypeGroup,LocationGrp) 
						dcrc ON ds.RollTypeGroup = dcrc.RollTypeGroup AND ds.LocationGrp = dcrc.LocationGrp 
						WHERE  ds.BaseLevel = 2 AND ds.UseAdvanced = 'N' AND ds.CommRate > ISNULL(dcrc.DefaultCommRate,0))
				BEGIN
					SET @pErrMsg = N'佣金超預設(第2層地區)';
					SET @pErrCode = 201160305;
					RAISERROR(@pErrMsg,16,1);
				END	
				
				--3層 DefaultCommRate
				IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds  
						INNER JOIN (SELECT RollTypeGroup,LocationGrp,CageCodeIn, DefaultCommRate = MAX(g.DefaultCommRate)  FROM  #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet g 
									GROUP BY g.RollTypeGroup,LocationGrp,CageCodeIn) 
						dcrc ON ds.RollTypeGroup = dcrc.RollTypeGroup AND ds.CageCodeIn = dcrc.CageCodeIn 
						WHERE  ds.BaseLevel = 3 AND ds.UseAdvanced = 'N' AND ds.CommRate > ISNULL(dcrc.DefaultCommRate,0))
				BEGIN
					SET @pErrMsg = N'佣金超預設(第3層公司)';
					SET @pErrCode = 201160305;
					DECLARE @sErrorJsonResult NVARCHAR(MAX);
					SELECT @sErrorJsonResult  = (
						SELECT  dcrc.DefaultCommRate,ds.* FROM #sDataSet_SetProcessAgentProfileCommSet ds  
						INNER JOIN (SELECT RollTypeGroup,LocationGrp,CageCodeIn, DefaultCommRate = MAX(g.DefaultCommRate)  FROM  #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet g 
									GROUP BY g.RollTypeGroup,LocationGrp,CageCodeIn) 
						dcrc ON ds.RollTypeGroup = dcrc.RollTypeGroup AND ds.CageCodeIn = dcrc.CageCodeIn 
						WHERE  ds.BaseLevel = 3 AND ds.UseAdvanced = 'N' AND ds.CommRate > ISNULL(dcrc.DefaultCommRate,0)
						FOR JSON PATH							
					);
					PRINT(@sErrorJsonResult)
						

					RAISERROR(@pErrMsg,16,1);
				END		

				--4層 DefaultCommRate
				IF  EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds 
								INNER JOIN #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet dcrc ON ds.RollTypeGroup = dcrc.RollTypeGroup AND ds.CageCodeIn = dcrc.CageCodeIn AND ds.CurrCode = dcrc.CurrCode
						WHERE  ds.BaseLevel = 4 AND ds.CommRate > ISNULL(dcrc.DefaultCommRate,0))
				BEGIN
					SET @pErrMsg = N'佣金超預設(第4層貨幣)';
					SET @pErrCode = 201160305;
					RAISERROR(@pErrMsg,16,1);
				END	
				*/


			END
           ----------END  ***Part03*** Base Check Param------------------------------------


		   ---------***Part04***  Duplicate Check----------------------------------------
		   BEGIN
			   /*
		   		***Part04***  
				 根據RowID是否 = 0, 來決定是Insert/Update, 在此基本, Check 要Insert的Data是否跟AgentProfileCommSet重複
			   */
				--BaseLevel=1時, CompNo爲0 
				UPDATE ds
					SET CompNo = 0, 
						CageCodeIn = ''
					FROM #sDataSet_SetProcessAgentProfileCommSet ds
					WHERE ds.RecordState = 'I' AND  ds.BaseLevel = 1 AND CompNo IS NULL

				--BaseLevel=1/2/3時, CurrCode爲Empty 
				UPDATE ds
					SET CurrCode =  ''
					FROM #sDataSet_SetProcessAgentProfileCommSet ds
					WHERE ds.RecordState = 'I' AND  ds.BaseLevel IN(1,2,3) AND ds.CurrCode IS NULL 
				
				--RecordState = 'D'時 更新RecStatus='T'
				UPDATE ds
						SET RecStatus =  'T'
						FROM #sDataSet_SetProcessAgentProfileCommSet ds
						WHERE ds.RecordState = 'D' 
	
				--Check是否重複
				IF  EXISTS( SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds 
																WHERE ds.RecStatus = 'A' AND ds.RecordState IN('I','U')
																GROUP BY ds.AgentCodeIn,ds.ProfileTranType, ds.BaseLevel,ds.LocationGrp,ds.CompNo,ds.CageCodeIn,ds.CageYear,ds.CageMonth,ds.CurrCode,ds.RollTypeGroup
																HAVING COUNT(1) > 1)
				BEGIN				
					SET @pErrMsg = N'AgentProfileCommSet重複寫入(JSON有重複)';	
					SELECT TOP 1  @sErrorInfo = CONCAT('AgentCodeIn=',ds.AgentCodeIn,',ProfileTranType=',ds.ProfileTranType,',CageYear=',ds.CageYear,',CageMonth=',ds.CageMonth,
										',BaseLevel=', ds.BaseLevel,',RollTypeGroup=',ds.RollTypeGroup,',LocationGrp=',ds.LocationGrp,',CompNo=',ds.CompNo,
										',CageCodeIn=',ds.CageCodeIn,',CurrCode=',ds.CurrCode)
						FROM  #sDataSet_SetProcessAgentProfileCommSet ds 
							WHERE ds.RecStatus = 'A' AND ds.RecordState IN('I','U')
																GROUP BY ds.AgentCodeIn,ds.ProfileTranType, ds.BaseLevel,ds.LocationGrp,ds.CompNo,ds.CageCodeIn,ds.CageYear,ds.CageMonth,ds.CurrCode,ds.RollTypeGroup
																HAVING COUNT(1) > 1
					SET @pErrCode = 201160399;
					SELECT @pErrMsg = @pErrMsg + ISNULL(@sErrorInfo,'') ;
					RAISERROR(@pErrMsg,16,1);
				END

				IF EXISTS( SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds 
																INNER JOIN  dbo.AgentProfileCommSet apcs ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
																AND ds.BaseLevel = apcs.BaseLevel AND ds.LocationGrp = apcs.LocationGrp AND ds.CompNo = apcs.CompNo
																AND ds.CageCodeIn = apcs.CageCodeIn AND ds.CurrCode = apcs.CurrCode AND ds.RollTypeGroup = apcs.RollTypeGroup
																AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth
																WHERE ds.RecStatus = 'A' AND ds.RecordState = 'I' AND apcs.RecStatus = 'A')
				BEGIN
					SET @pErrMsg = N'AgentProfileCommSet重複寫入(寫入db已經存在, 請Refresh再操作)';
					SELECT TOP 1  @sErrorInfo = CONCAT('RowID=',apcs.RowID,'AgentCodeIn=',ds.AgentCodeIn,',ProfileTranType=',ds.ProfileTranType,',CageYear=',ds.CageYear,',CageMonth=',ds.CageMonth,
										',BaseLevel=', ds.BaseLevel,',RollTypeGroup=',ds.RollTypeGroup,',LocationGrp=',ds.LocationGrp,',CompNo=',ds.CompNo,
										',CageCodeIn=',ds.CageCodeIn,',CurrCode=',ds.CurrCode)
						FROM  #sDataSet_SetProcessAgentProfileCommSet ds 
						 INNER JOIN  dbo.AgentProfileCommSet apcs ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
																AND ds.BaseLevel = apcs.BaseLevel AND ds.LocationGrp = apcs.LocationGrp AND ds.CompNo = apcs.CompNo
																AND ds.CageCodeIn = apcs.CageCodeIn AND ds.CurrCode = apcs.CurrCode AND ds.RollTypeGroup = apcs.RollTypeGroup
																AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth
																WHERE ds.RecStatus = 'A' AND ds.RecordState = 'I' AND apcs.RecStatus = 'A';
					SET @pErrCode = 201160399;
					SELECT @pErrMsg = @pErrMsg + ISNULL(@sErrorInfo,'') ;
					RAISERROR(@pErrMsg,16,1);	
				END
				--Check db是否重複
				IF EXISTS(SELECT COUNT(1)
					FROM dbo.AgentProfileCommSet apcs 
					INNER JOIN(SELECT ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth 
									FROM #sDataSet_SetProcessAgentProfileCommSet ds 
									GROUP BY ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth) AS dsg  ON apcs.AgentCodeIn = dsg.AgentCodeIn AND apcs.ProfileTranType = dsg.ProfileTranType AND apcs.CageYear = dsg.CageYear AND apcs.CageMonth = dsg.CageMonth
					WHERE  apcs.RecStatus = 'A'
					GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,apcs.CageYear,apcs.CageMonth,apcs.BaseLevel,apcs.RollTypeGroup,apcs.LocationGrp,apcs.CageCodeIn,apcs.CurrCode
					HAVING(COUNT(1) > 1)
                 )
				 BEGIN
				    SET @pErrMsg = N'AgentProfileCommSet 本次操作未執行前已經有數據重複';
					SELECT @sErrorInfo = ''
				 	SELECT @sErrorInfo = @sErrorInfo + CONCAT('RowID=',MIN(apcs.RowID))
					FROM dbo.AgentProfileCommSet apcs 
					INNER JOIN(SELECT ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth 
									FROM #sDataSet_SetProcessAgentProfileCommSet ds 
									GROUP BY ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth) AS dsg  ON apcs.AgentCodeIn = dsg.AgentCodeIn AND apcs.ProfileTranType = dsg.ProfileTranType AND apcs.CageYear = dsg.CageYear AND apcs.CageMonth = dsg.CageMonth
					WHERE  apcs.RecStatus = 'A'
					GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,apcs.CageYear,apcs.CageMonth,apcs.BaseLevel,apcs.RollTypeGroup,apcs.LocationGrp,apcs.CageCodeIn,apcs.CurrCode
					HAVING(COUNT(1) > 1)
					SET @pErrCode = 201160399;
					SELECT @pErrMsg = @pErrMsg + ISNULL(@sErrorInfo,'') ;
					RAISERROR(@pErrMsg,16,1);	
				 END

			END
		    ---------END ***Part04*** Duplicate Check----------------------------------------	
		
		    IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;	



		   ---------***Part05*** Json Record Insert to AgentProfileCommSet ----------------------------------------	
		   BEGIN
			/*
				***Part05***  
				Json的Record經過處理後, 寫入AgentProfileCommSet, 每一條Json Record, 寫入一條Record到db	
			*/  
				--Insert時, 如果存在Record爲T,則將Insert改爲Update, 
				--注意,此處Update如果移到Part04 Duplicate Check前面, 會導致Check的Logic不一樣, 不能隨便移
				UPDATE ds
						SET RecordState = 'U', 
							CrtTimestamp = apcs.CrtTimestamp,
							RowID = apcs.RowID, 
							UpdBy = 0,
							RecStatus = 'A'
					FROM #sDataSet_SetProcessAgentProfileCommSet  ds
					INNER JOIN dbo.AgentProfileCommSet apcs ON  apcs.RecStatus = 'T' AND  ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType AND 
							ds.BaseLevel = apcs.BaseLevel  AND ds.LocationGrp = apcs.LocationGrp AND ds.CompNo = apcs.CompNo AND ds.CageCodeIn = apcs.CageCodeIn AND 
							ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth AND ds.CurrCode = apcs.CurrCode AND ds.RollTypeGroup = apcs.RollTypeGroup 				
					WHERE ds.RecordState = 'I';
             
			  IF @sTestMode = 999
			   BEGIN
				  SELECT N'BEfore Update 準備寫入db的',*  FROM #sDataSet_SetProcessAgentProfileCommSet WHERE RowID = 10000000051536
			   END

				--取得所有Agent List
				INSERT INTO #sAgentListBaseAdvancedList
				(
				    AgentCodeIn,
				    ProfileTranType,
					CageYear,
					CageMonth
				)
			    SELECT ds.AgentCodeIn, ds.ProfileTranType,ds.CageYear, ds.CageMonth
					FROM #sDataSet_SetProcessAgentProfileCommSet ds 
					WHERE  ds.RecStatus = 'A'-- AND UseAdvanced = 'N'
					GROUP BY ds.AgentCodeIn, ds.ProfileTranType,ds.CageYear, ds.CageMonth

               -- 2019-07-01
			   -- 找到1,2,3層的現時最新的UseAdvanced,如果
			   SELECT @sRecCount = COUNT(1) FROM #sAgentListBaseAdvancedList
				SELECT @sCurrIndex = 1;

				WHILE (@sCurrIndex <= @sRecCount)
				BEGIN
					SELECT  @sAgentCodeIn = ds.AgentCodeIn, @sProfileTranType = ds.ProfileTranType, @sCageYear = ds.CageYear, @sCageMonth = ds.CageMonth 
					FROM #sAgentListBaseAdvancedList ds
					WHERE ds.RowNum = @sCurrIndex;

				    INSERT INTO #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList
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
						UpdDT
				    )
				    EXEC [spq].[GetAgentProfileActualCommSetList] @sAgentCodeIn, @sProfileTranType,@sCageYear, @sCageMonth		

					IF @sTestMode = 999
					BEGIN
					   EXEC [spq].[GetAgentProfileActualCommSetList] @sAgentCodeIn, @sProfileTranType,@sCageYear, @sCageMonth	
					END

					SET @sCurrIndex =  @sCurrIndex + 1;
				END
	
	           ---到這個位置,只有兩個Case,1.修改的就用RowID來修改的UseAdvanced  2.新增的,就用對應的Field來處理
			   UPDATE  adv
				      SET adv.UseAdvanced = ds.UseAdvanced,
					      adv.CommRate = ds.CommRate,
						  adv.HavePoint = ds.HavePoint
				  FROM #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList adv
				  INNER JOIN  #sDataSet_SetProcessAgentProfileCommSet ds ON adv.RowID = ds.RowID
				  WHERE ds.RecStatus = 'A' AND ds.RecordState = 'U';

			    UPDATE  adv
				      SET adv.UseAdvanced = ds.UseAdvanced,
					       adv.CommRate = ds.CommRate,
						  adv.HavePoint = ds.HavePoint
				  FROM #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList adv
				  INNER JOIN  #sDataSet_SetProcessAgentProfileCommSet ds ON ds.AgentCodeIn = adv.AgentCodeIn AND ds.ProfileTranType = adv.ProfileTranType  AND ds.CageYear = adv.CageYear
							      AND ds.BaseLevel = adv.BaseLevel AND ds.RollTypeGroup = adv.RollTypeGroup AND ds.CompNo = adv.CompNo AND ds.CurrCode = adv.CurrCode
				  WHERE ds.RecStatus = 'A' AND ds.RecordState = 'I';

			      --修正
			     ---Update BaseLevel = 1
			  	   UPDATE ds
					 SET ds.CommRate = upLvl.CommRate,
						  ds.HavePoint = upLvl.HavePoint,
						  ds.UseAdvanced = upLvl.UseAdvanced,
						  UseUpLvlAdvanced = 'Y'
					  FROM #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds
						 INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType  
										 AND  ds.CageYear = upLvl.CageYear AND ds.CageMonth = upLvl.CageMonth
										 AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 1 AND  ds.BaseLevel > upLvl.BaseLevel
										 AND upLvl.UseAdvanced = 'N'

					---Update BaseLevel = 2
				   UPDATE ds
					 SET ds.CommRate = upLvl.CommRate,
						 ds.HavePoint = upLvl.HavePoint,
						 ds.UseAdvanced = upLvl.UseAdvanced	,
						  UseUpLvlAdvanced = 'Y'
					  FROM #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds
						 INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType AND 
										ds.LocationGrp = upLvl.LocationGrp AND ds.CageYear = upLvl.CageYear AND 
										ds.CageMonth = upLvl.CageMonth AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 2 
										AND  ds.BaseLevel > upLvl.BaseLevel  AND upLvl.UseAdvanced = 'N'

					---Update BaseLevel = 3
				   UPDATE ds
					 SET ds.CommRate = upLvl.CommRate,
						 ds.HavePoint = upLvl.HavePoint,
						 ds.UseAdvanced = upLvl.UseAdvanced,
						  UseUpLvlAdvanced = 'Y'
					  FROM #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds
						 INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType AND 
										 ds.LocationGrp = upLvl.LocationGrp AND ds.CageCodeIn = upLvl.CageCodeIn  AND ds.CageYear = upLvl.CageYear AND 
										ds.CageMonth = upLvl.CageMonth AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 3 
										AND  ds.BaseLevel > upLvl.BaseLevel  AND upLvl.UseAdvanced = 'N'

			  --Update 準備寫入db的

			  	UPDATE  ds
				      SET  ds.UseAdvanced = adv.UseAdvanced,
					       ds.CommRate = IIF(adv.UseUpLvlAdvanced='Y',adv.CommRate,ds.CommRate),
						   ds.HavePoint =  IIF(adv.UseUpLvlAdvanced='Y',adv.HavePoint,ds.HavePoint)
				  FROM #sDataSet_SetProcessAgentProfileCommSet ds
				  INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList adv ON adv.RowID = ds.RowID
				  WHERE ds.RecStatus = 'A' AND ds.RecordState = 'U';

			   UPDATE  ds
				      SET  ds.UseAdvanced = adv.UseAdvanced,
					  	   ds.CommRate = IIF(adv.UseUpLvlAdvanced='Y',adv.CommRate,ds.CommRate),
						   ds.HavePoint =  IIF(adv.UseUpLvlAdvanced='Y',adv.HavePoint,ds.HavePoint)
				  FROM #sDataSet_SetProcessAgentProfileCommSet ds
				  INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList adv ON ds.AgentCodeIn = adv.AgentCodeIn AND ds.ProfileTranType = adv.ProfileTranType  AND ds.CageYear = adv.CageYear
							      AND ds.BaseLevel = adv.BaseLevel AND ds.RollTypeGroup = adv.RollTypeGroup AND ds.CompNo = adv.CompNo AND ds.CurrCode = adv.CurrCode
				  WHERE ds.RecStatus = 'A' AND ds.RecordState = 'I';

               --第4層UseAdvanced只會爲'N'
			   UPDATE  ds
				    SET ds.UseAdvanced = 'N'
			     FROM #sDataSet_SetProcessAgentProfileCommSet ds
				 WHERE ds.BaseLevel = 4 AND  ds.RecStatus = 'A' AND ds.RecordState IN('I','U') AND UseAdvanced = 'Y'

			  -----更新的是第2層, 則找上一層	
			  --UPDATE ds
				 --SET ds.UseAdvanced = 
			  --    FROM 
				 -- #sDataSet_SetProcessAgentProfileCommSet ds
				 -- INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList adv ON ds.AgentCodeIn = adv.AgentCodeIn AND ds.ProfileTranType = adv.ProfileTranType AND ds.CageYear = adv.CageYear AND ds.CageMonth = ds.CageMonth AND 

		
					              	
               --AgentCodeIn	ProfileTranType	CageYear	CageMonth	BaseLevel	RollTypeGroup	LocationGrp	CompNo	CageCodeIn	CurrCode	UseAdvanced	CommRate	HavePoint	RecStatus
	          IF NOT EXISTS(SELECT 1 FROM 
			  	      #sDataSet_SetProcessAgentProfileCommSet ds
							   LEFT JOIN dbo.AgentProfileCommSet apcs ON ds.RowID = apcs.RowID AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType  AND ds.CageYear = apcs.CageYear
							      AND ds.BaseLevel = apcs.BaseLevel AND ds.RollTypeGroup = apcs.RollTypeGroup AND ds.CompNo = apcs.CompNo AND ds.CurrCode = apcs.CurrCode 
								  AND ds.UseAdvanced = apcs.UseAdvanced AND ds.CommRate = apcs.CommRate AND ds.HavePoint = apcs.HavePoint
							 WHERE ds.RecordState IN('I','D') OR apcs.RowID IS  NULL) -- 沒有新增, 並且要更新的完成一致
				BEGIN
				  --沒有記錄更改, 就更新一條, 以知道有更新過
				  INSERT INTO #sDataSet_SetProcessAgentProfileCommSet_UpdateList(
							RowNum, RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, 
							CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus,RecKey,
							UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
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
                               ds.CageYear,
                               ds.CageMonth,
                               ds.CurrCode,
                               ds.RollTypeGroup,
                               ds.CommRate,
                               ds.HavePoint,
                               ds.RecStatus,
							   ds.RecKey,
                               UpdDataSource = @sUpdDataSource,
                               UpdDataAction = 0,--直接更新
                               UpdUUID = @sUUID,
                               ds.UpdBy,
                               ds.UpdDT,
                               ds.RecordState  
							 FROM #sDataSet_SetProcessAgentProfileCommSet ds
							 ORDER BY  ds.BaseLevel;
							--沒有更新,  也要Save 
							   -- FOR JSON PATH ); 
				END
				ELSE
                BEGIN                 
				   --SELECT @sUpdateJson = (
				   	  INSERT INTO #sDataSet_SetProcessAgentProfileCommSet_UpdateList(
							RowNum, RowID, CrtTimestamp, AgentCodeIn, ProfileTranType, BaseLevel, UseAdvanced, LocationGrp, 
							CompNo, CageCodeIn, CageYear, CageMonth, CurrCode, RollTypeGroup, CommRate, HavePoint, RecStatus, RecKey,
							UpdDataSource, UpdDataAction, UpdUUID, UpdBy, UpdDT, RecordState)
						SELECT ds.RowNum,
                               ds.RowID,
                               ds.CrtTimestamp,
                               ds.AgentCodeIn,
                               ds.ProfileTranType,
                               ds.BaseLevel,
                               ds.UseAdvanced,
                               ds.LocationGrp,
                               ds.CompNo,
                               ds.CageCodeIn,
                               ds.CageYear,
                               ds.CageMonth,
                               ds.CurrCode,
                               ds.RollTypeGroup,
                               ds.CommRate,
                               ds.HavePoint,
                               ds.RecStatus,
							   RecKey = (CASE WHEN ds.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE ds.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
                               UpdDataSource = @sUpdDataSource,
                               UpdDataAction = 1,--直接更新
                               UpdUUID = @sUUID,
                               ds.UpdBy,
                               ds.UpdDT,
                               ds.RecordState  
							 FROM #sDataSet_SetProcessAgentProfileCommSet ds
							   LEFT JOIN dbo.AgentProfileCommSet apcs ON ds.RowID = apcs.RowID AND ds.AgentCodeIn = apcs.AgentCodeIn AND ds.ProfileTranType = apcs.ProfileTranType  AND ds.CageYear = apcs.CageYear
							      AND ds.BaseLevel = apcs.BaseLevel AND ds.RollTypeGroup = apcs.RollTypeGroup AND ds.CompNo = apcs.CompNo AND ds.CurrCode = apcs.CurrCode 
								  AND ds.UseAdvanced = apcs.UseAdvanced AND ds.CommRate = apcs.CommRate AND ds.HavePoint = apcs.HavePoint
							 WHERE ds.RecordState IN('I','D') OR apcs.RowID IS  NULL; --更新時完全一致就沒必要更新
							   -- FOR JSON PATH  
					
				END

				SELECT @sUpdateJson  = (
					SELECT ds.RowNum, ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn, ds.ProfileTranType, ds.BaseLevel, ds.UseAdvanced, ds.LocationGrp, ds.CompNo, ds.CageCodeIn, 
						ds.CageYear, ds.CageMonth, ds.CurrCode, ds.RollTypeGroup, ds.CommRate, ds.HavePoint, ds.RecStatus, ds.RecKey,
						ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT, ds.RecordState 
					  FROM #sDataSet_SetProcessAgentProfileCommSet_UpdateList ds 
					  FOR JSON PATH
				);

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
					SELECT apcs.RowID, apcs.CrtTimestamp, apcs.AgentCodeIn, apcs.ProfileTranType, apcs.CageYear, apcs.CageMonth, apcs.BaseLevel, apcs.RollTypeGroup, 
						apcs.LocationGrp, apcs.CompNo, apcs.CageCodeIn, apcs.CurrCode, apcs.UseAdvanced, apcs.CommRate, apcs.HavePoint, 
						apcs.RecStatus,apcs.RecKey, apcs.UpdDataSource, apcs.UpdDataAction, apcs.UpdUUID, apcs.UpdBy, apcs.UpdDT 
						FROM dbo.AgentProfileCommSet apcs
						INNER JOIN #sDataSet_SetProcessAgentProfileCommSet_UpdateList ds ON apcs.RowID = ds.RowID
						WHERE ds.RecordState = 'U'
						FOR JSON PATH
				);

				----------***End Log Param***--------------------------------------
						        		

				EXEC spa.SetAgentProfileCommSet   @pBaseJson = @pBaseJson,
														 @pJson =  @sUpdateJson,          -- nvarchar(max)
				                                         @pMainCompNo = @pMainCompNo,             -- int
				                                         @pReturnResultSet = @pReturnResultSet,       -- char(1)
				                                         @pErrCode = @pErrCode OUTPUT, -- int
				                                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN
					RAISERROR(@pErrMsg,16,1);
				END	
				
			   ----------***Log WriteLog***--------------------------------------
               --Update RowID When RecordState = 'I'
			   UPDATE ds
				    SET ds.RowID = apcs.RowID
				  FROM #sDataSet_SetProcessAgentProfileCommSet_UpdateList ds
				  INNER JOIN  dbo.AgentProfileCommSet apcs ON ds.RecKey = apcs.RecKey
				  WHERE ds.RecordState = 'I'

				SELECT @sNewJson  = (
					SELECT ds.RowNum, ds.RowID, ds.CrtTimestamp, ds.AgentCodeIn, ds.ProfileTranType, ds.BaseLevel, ds.UseAdvanced, ds.LocationGrp, ds.CompNo, ds.CageCodeIn, 
						ds.CageYear, ds.CageMonth, ds.CurrCode, ds.RollTypeGroup, ds.CommRate, ds.HavePoint, ds.RecStatus, ds.RecKey,
						ds.UpdDataSource, ds.UpdDataAction, ds.UpdUUID, ds.UpdBy, ds.UpdDT, ds.RecordState 
					  FROM #sDataSet_SetProcessAgentProfileCommSet_UpdateList ds 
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
		   ---------END ***Part05*** Json Record Insert to AgentProfileCommSet ------------------------------------


		   ---------***Part06*** Related Record Update/Insert ----------------------------------------	
            BEGIN				
			/*
				***Part06***  
				根據Json寫入的Data要進行關聯性Insert/Update, 1.某一層設置進階爲'N'時, 自動將下一層設置一樣  2.下一層沒有時, 會自動新增.  3.上一層或上上層沒有時, 會自動新增等	  
			*/
				/*
				 2019-06-28  設置基本UseAdvanced='N'時, 要自動更改下一層的Data爲基本的, RecStatus='A'  除了第4層不用處理(BaseLevel=4)
				 Step1:先找出所有Agent的基本信息 BaseLevel 1, 2,3  UseAdvanced='N'				 
				*/

				
				SELECT @sRecCount = COUNT(1) FROM #sAgentListBaseAdvancedList
				SELECT @sCurrIndex = 1;

				WHILE (@sCurrIndex <= @sRecCount)
				BEGIN
					SELECT  @sAgentCodeIn = ds.AgentCodeIn, @sProfileTranType = ds.ProfileTranType, @sCageYear = ds.CageYear, @sCageMonth = ds.CageMonth 
					FROM #sAgentListBaseAdvancedList ds
					WHERE ds.RowNum = @sCurrIndex;

				    INSERT INTO #sDataSet_ProcessNextLevelAgentProfileCommSetList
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
						UpdDT
				    )
				    EXEC [spq].[GetAgentProfileActualCommSetList] @sAgentCodeIn, @sProfileTranType,@sCageYear, @sCageMonth		

					SET @sCurrIndex =  @sCurrIndex + 1;
				END

            
	
				---更新下面的層級
				--BaseLevel = 1 , 設置爲N時, 設置下面幾層(2,3,4) 
				--ProfileTranType	CageYear	CageMonth	BaseLevel	RollTypeGroup	LocationGrp	CompNo	CageCodeIn	CurrCode
				--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ds.BaseLevel = 1  AND ds.RecStatus = 'A')
				BEGIN
	                ---Update apcs.RowID > 0, CommRate / HavePoint有不同時才需要改
				    UPDATE apcs
                            SET RecordState = 'U',
								apcs.UpdDataAction = 2 --關聯更新
							FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
							INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
											AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth AND apcs.BaseLevel > 1 
											AND ds.RollTypeGroup = apcs.RollTypeGroup 
							INNER JOIN dbo.AgentProfileCommSet apcsdb ON apcs.RowID = apcsdb.RowID
							WHERE  ds.BaseLevel = 1 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' 
								    AND ISNULL(apcs.RowID,0) <> 0  AND (ISNULL(apcs.CommRate,0) <> ISNULL(apcsdb.CommRate,0) OR ISNULL(apcs.HavePoint,'') <> ISNULL(apcsdb.HavePoint,'') OR ISNULL(apcs.UseAdvanced,'') <> ISNULL(apcsdb.UseAdvanced,''));
								
					---Insert
					UPDATE apcs
                        SET RecordState = 'I',
						  apcs.UpdDataAction = 2
						FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
						INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
													AND ds.RollTypeGroup = apcs.RollTypeGroup AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
						WHERE  ds.BaseLevel = 1 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' AND apcs.BaseLevel > ds.BaseLevel 
                                AND ISNULL(apcs.RowID,0) = 0   
		
				END
							  
	
				--BaseLevel = 2 , 設置爲N時, 設置下面幾層(3,4) 
				--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ds.BaseLevel = 2  AND ds.RecStatus = 'A')
				BEGIN
				    ---Update apcs.RowID > 0, CommRate / HavePoint有不同時才需要改
					UPDATE apcs
                            SET RecordState = 'U',
							    UpdDataAction = 2 --關聯更新
							FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
							INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
														AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.LocationGrp = ds.LocationGrp AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
							INNER JOIN dbo.AgentProfileCommSet apcsdb ON apcs.RowID = apcsdb.RowID
							WHERE  ds.BaseLevel = 2 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' AND apcs.BaseLevel > ds.BaseLevel 	 
								    AND ISNULL(apcs.RowID,0) <>  0  AND (ISNULL(apcs.CommRate,0) <> ISNULL(apcsdb.CommRate,0) OR ISNULL(apcs.HavePoint,'') <> ISNULL(apcsdb.HavePoint,'') OR ISNULL(apcs.UseAdvanced,'') <> ISNULL(apcsdb.UseAdvanced,''));
						
					--Insert
					UPDATE apcs
                            SET RecordState = 'I',
							    UpdDataAction = 2 --關聯更新
							FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
							INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
														AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.LocationGrp = ds.LocationGrp AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
							WHERE  ds.BaseLevel = 2 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' AND apcs.BaseLevel > ds.BaseLevel  
								    AND ISNULL(apcs.RowID,0) = 0 
					
				 -----如果直接從這一層沒設置, 沒有設置上一層時, 要直接Insert上一層
				 	UPDATE apcs
                            SET RecordState = 'I',
							    apcs.UpdDataAction = 3
							FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
							INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
														AND ds.RollTypeGroup = apcs.RollTypeGroup AND (apcs.LocationGrp = ds.LocationGrp OR apcs.BaseLevel = 1) AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
							WHERE  ds.BaseLevel = 2  AND ds.RecStatus = 'A' AND apcs.BaseLevel < ds.BaseLevel  
								 AND ISNULL(apcs.RowID,0) = 0 					
				END
			

			

				--BaseLevel = 3 , 設置爲N時, 設置下面幾層(4) 
				--IF EXISTS(SELECT 1 FROM #sDataSet_SetProcessAgentProfileCommSet ds WHERE ds.BaseLevel = 3  AND ds.RecStatus = 'A')
				BEGIN
					---Update apcs.RowID > 0, CommRate / HavePoint有不同時才需要改
					UPDATE apcs
                        SET RecordState = 'U',
						  apcs.UpdDataAction = 2
						FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
						INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
													AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.LocationGrp = ds.LocationGrp AND apcs.CageCodeIn = ds.CageCodeIn 
													AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
						INNER JOIN dbo.AgentProfileCommSet apcsdb ON apcs.RowID = apcsdb.RowID
						WHERE  ds.BaseLevel = 3 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' AND apcs.BaseLevel > ds.BaseLevel 	
								AND ISNULL(apcs.RowID,0) <> 0  AND (ISNULL(apcs.CommRate,0) <> ISNULL(apcsdb.CommRate,0) OR ISNULL(apcs.HavePoint,'') <> ISNULL(apcsdb.HavePoint,'') OR ISNULL(apcs.UseAdvanced,'') <> ISNULL(apcsdb.UseAdvanced,''));
                            
					--Insert
						UPDATE apcs
                        SET RecordState = 'I',
						   apcs.UpdDataAction = 2
						FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
						INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
													AND ds.RollTypeGroup = apcs.RollTypeGroup AND apcs.LocationGrp = ds.LocationGrp AND apcs.CageCodeIn = ds.CageCodeIn 
													AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
						WHERE  ds.BaseLevel = 3 AND ds.UseAdvanced = 'N' AND ds.RecStatus = 'A' AND apcs.BaseLevel > ds.BaseLevel 	
								AND ISNULL(apcs.RowID,0) = 0  

					-----如果直接從這一層沒設置, 沒有設置上一層時, 要直接Insert上兩層
					UPDATE apcs
                        SET RecordState = 'I',
						  apcs.UpdDataAction = 3
						FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
						INNER JOIN  #sDataSet_UseAdvanced_ProcessAgentProfileCommSetList ds ON ds.AgentCodeIn = apcs.AgentCodeIn  AND ds.ProfileTranType = apcs.ProfileTranType
													AND ds.RollTypeGroup = apcs.RollTypeGroup AND (apcs.LocationGrp = ds.LocationGrp  OR apcs.BaseLevel = 1)  
													AND ds.CageYear = apcs.CageYear AND ds.CageMonth = apcs.CageMonth 
						WHERE  ds.BaseLevel = 3 AND  ds.RecStatus = 'A' AND apcs.BaseLevel < ds.BaseLevel 	
								AND ISNULL(apcs.RowID,0) = 0  
							
				END

				--第4層 UseAdvanced只會爲'N'
				UPDATE  ds
				    SET ds.UseAdvanced = 'N'
			     FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList ds
				 WHERE ds.BaseLevel = 4 AND  ds.RecStatus = 'A' AND ds.RecordState IN('I','U') AND UseAdvanced = 'Y'
								
			 
			   IF ISNULL(@pErrMsg,'') = ''
			   BEGIN
				  SELECT @sUpdateJson = (
					  SELECT  apcs.RowID,
                             apcs.CrtTimestamp,
                             apcs.AgentCodeIn,
                             apcs.ProfileTranType,
                             apcs.BaseLevel,
                             apcs.UseAdvanced,
                             apcs.LocationGrp,
                             apcs.CompNo,
                             apcs.CageCodeIn,
                             apcs.CageYear,
                             apcs.CageMonth,
                             apcs.CurrCode,
                             apcs.RollTypeGroup,
                             apcs.CommRate,
                             apcs.HavePoint,
                             apcs.RecStatus,
							 RecKey = (CASE WHEN apcs.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE apcs.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
							 UpdDataSource = @sUpdDataSource,
                             apcs.UpdDataAction ,
                             UpdUUID = @sUUID,
                             apcs.UpdBy,
                             apcs.UpdDT,
                             apcs.RecordState
						  FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList apcs
						  WHERE ISNULL(apcs.RecordState,'') IN('I','U')
						  FOR JSON PATH
				   );

			      EXEC spa.SetAgentProfileCommSet  @pBaseJson = @pBaseJson,
															 @pJson = @sUpdateJson,  -- nvarchar(max)
															 @pMainCompNo = @pMainCompNo,             -- int
															 @pReturnResultSet = 'N',       -- char(1)
															 @pErrCode = @pErrCode OUTPUT, -- int
															 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END

				IF ISNULL(@pErrMsg,'') <> ''
				BEGIN 
					 RAISERROR(@pErrMsg,16,1)
				END
			 
								
			END   
		   --------END ***Part06*** Related Record Update/Insert ----------------------------------------

		   ------------***Part07***  Full Insert-------------------------------------
		   BEGIN
		   /****Part07***  Full Insert,
		     完整性寫入,當每次修改需要完整性寫入時,Part07才需要, 當SP有運行速度的考量時, Part07會重新審視
			 #sDataSet_Full_ProcessAgentProfileCommSetList
		   */		   				
				SELECT @sRecCount = COUNT(1) FROM #sAgentListBaseAdvancedList
				SELECT @sCurrIndex = 1;

				WHILE (@sCurrIndex <= @sRecCount)
				BEGIN
					SELECT  @sAgentCodeIn = ds.AgentCodeIn, @sProfileTranType = ds.ProfileTranType, @sCageYear = ds.CageYear, @sCageMonth = ds.CageMonth 
					FROM #sAgentListBaseAdvancedList ds
					WHERE ds.RowNum = @sCurrIndex;

					INSERT INTO #sDataSet_Full_ProcessAgentProfileCommSetList(RowNum,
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
						UpdDT)				
					EXEC [spq].[GetAgentProfileActualCommSetList] @sAgentCodeIn, @sProfileTranType,@sCageYear, @sCageMonth		

					SET @sCurrIndex =  @sCurrIndex + 1;
				END

				UPDATE apcs
                        SET RecordState = 'I',
						  apcs.UpdDataAction = 4
						FROM #sDataSet_Full_ProcessAgentProfileCommSetList apcs
						WHERE  ISNULL(apcs.RowID,0) = 0   

				IF EXISTS(SELECT 1 FROM #sDataSet_Full_ProcessAgentProfileCommSetList apcs WHERE apcs.RecordState = 'I')
				BEGIN
					SELECT @sUpdateJson = (
						 SELECT  apcs.RowID,
                             apcs.CrtTimestamp,
                             apcs.AgentCodeIn,
                             apcs.ProfileTranType,
                             apcs.BaseLevel,
                             apcs.UseAdvanced,
                             apcs.LocationGrp,
                             apcs.CompNo,
                             apcs.CageCodeIn,
                             apcs.CageYear,
                             apcs.CageMonth,
                             apcs.CurrCode,
                             apcs.RollTypeGroup,
                             apcs.CommRate,
                             apcs.HavePoint,
                             apcs.RecStatus,
							 RecKey = (CASE WHEN apcs.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE apcs.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
							 UpdDataSource = @sUpdDataSource,
                             apcs.UpdDataAction ,
                             UpdUUID = @sUUID,
                             apcs.UpdBy,
                             apcs.UpdDT,
                             apcs.RecordState FROM #sDataSet_Full_ProcessAgentProfileCommSetList apcs WHERE apcs.RecordState = 'I'
						 FOR JSON PATH
					);
					EXEC spa.SetAgentProfileCommSet  @pBaseJson = @pBaseJson,
											@pJson = @sUpdateJson,  -- nvarchar(max)
											@pMainCompNo = @pMainCompNo,             -- int
											@pReturnResultSet = 'N',       -- char(1)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN 
							RAISERROR(@pErrMsg,16,1)
					END

				END

		   END
		   --------------END ***Part07***  Full Insert-------------------------------------

		   --------------------2019-07-31 下線預設(ProfileTranType = 'D'),更新下線佣金設定--------------------------
		   IF EXISTS (SELECT 1 FROM #sAgentListBaseAdvancedList WHERE ProfileTranType = 'D')
		   BEGIN
		         DECLARE @sLvlAgentCodeIn VARCHAR(14),
				         @sDAgentCodeIn VARCHAR(14),
						 @sDRecordState VARCHAR(1) = 'I',
						 @sDRecCount INT,
						 @sDCurrIndex INT;
                 SELECT @sRecCount = COUNT(1) FROM #sAgentListBaseAdvancedList
				 SELECT @sCurrIndex = 1;
				 WHILE (@sCurrIndex <= @sRecCount)
				 BEGIN
					 SELECT   @sLvlAgentCodeIn = ds.AgentCodeIn  FROM  #sAgentListBaseAdvancedList ds WHERE  ds.ProfileTranType = 'D' AND  ds.RowNum = @sCurrIndex;
					 INSERT  INTO  #sDataSet_Down_ProcessAgentProfileCommSetList (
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
							   RecKey,
							   UpdDataSource,
							   UpdDataAction,
							   UpdUUID,
							   UpdBy,
							   UpdDT,
							   RecordState
								)
							   SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY apcs.CrtTimestamp ) ,
								   apcs.RowID,
								   apcs.CrtTimestamp,
								   apcs.AgentCodeIn,
								   apcs.ProfileTranType,
								   apcs.BaseLevel,
								   apcs.UseAdvanced,
								   apcs.LocationGrp,
								   apcs.CompNo,
								   apcs.CageCodeIn,
								   apcs.CageYear,
								   apcs.CageMonth,
								   apcs.CurrCode,
								   apcs.RollTypeGroup,
								   apcs.CommRate,
								   apcs.HavePoint,
								   apcs.RecStatus,
								   apcs.RecKey ,
								   apcs.UpdDataSource ,
								   UpdDataAction = 1,--直接更新
								   UpdUUID = @sUUID,
								   apcs.UpdBy,
								   apcs.UpdDT,
								   RecordState = @sDRecordState   FROM dbo.AgentProfileCommSet apcs  WITH (NOLOCK)
																   INNER JOIN(SELECT ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth 
																			FROM #sDataSet_SetProcessAgentProfileCommSet ds 
																			GROUP BY ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth) AS dsg  ON apcs.AgentCodeIn = dsg.AgentCodeIn 
																			AND apcs.ProfileTranType = dsg.ProfileTranType AND apcs.CageYear = dsg.CageYear AND apcs.CageMonth = dsg.CageMonth
																   WHERE  apcs.ProfileTranType = 'D' AND apcs.AgentCodeIn = @sLvlAgentCodeIn
		    
					 --取得所有AgentDown List,且下線獨立戶口設定存在記錄
					 INSERT INTO #sAgentDownList (
							AgentCodeIn
						)
					 SELECT AgentCodeIn FROM dbo.AgentProfileConditionSet WHERE AgentCodeIn IN ( SELECT ma.wAgentCodeIn  FROM RollsMary.dbo.mAgent ma 
											 WHERE ma.wUpLvlAgentCodeIn = @sLvlAgentCodeIn AND ma.wType = 'AGENT' AND (ma.wStatus = 'A' OR ma.wStatus = 'I')) 
											 AND  ProfileTranType = 'I' AND IsDefaultSetting = 'Y'

					 SELECT @sDRecCount = COUNT(1) FROM #sAgentDownList 
					 SELECT @sDCurrIndex = 1;
					 WHILE (@sDCurrIndex <= @sDRecCount)
					 BEGIN
						 SELECT @sDAgentCodeIn = AgentCodeIn FROM   #sAgentDownList  WHERE RowNum = @sDCurrIndex
							  IF  EXISTS (SELECT  1 FROM  dbo.AgentProfileCommSet WHERE  AgentCodeIn = @sDAgentCodeIn AND ProfileTranType = 'I' AND CageYear = @sCageYear AND CageMonth = @sCageMonth)
							  BEGIN 
								 SET  @sDRecordState = 'U'
							  END 
                      
							  SELECT @sUpdateJson = (
								 SELECT  ac.RowID,
									 apcs.CrtTimestamp,
									 AgentCodeIn = @sDAgentCodeIn,
									 ProfileTranType = 'I',
									 apcs.BaseLevel,
									 apcs.UseAdvanced,
									 apcs.LocationGrp,
									 apcs.CompNo,
									 apcs.CageCodeIn,
									 apcs.CageYear,
									 apcs.CageMonth,
									 apcs.CurrCode,
									 apcs.RollTypeGroup,
									 apcs.CommRate,
									 apcs.HavePoint,
									 apcs.RecStatus,
									 RecKey = (CASE WHEN apcs.RecordState = 'I' THEN  CONVERT(VARCHAR(36),NEWID())  ELSE ac.RecKey END),--每一行Record RecKey都不同, 可以用於新增後找回RowID
									 UpdDataSource = @sUpdDataSource,
									 apcs.UpdDataAction ,
									 UpdUUID = @sUUID,
									 apcs.UpdBy,
									 apcs.UpdDT,
									 RecordState = @sDRecordState FROM #sDataSet_Down_ProcessAgentProfileCommSetList apcs
									 LEFT JOIN dbo.AgentProfileCommSet ac   ON  ac.AgentCodeIn = @sDAgentCodeIn  AND ac.ProfileTranType = 'I' AND ac.CageYear = apcs.CageYear AND ac.CageMonth = apcs.CageMonth
																				 AND ac.BaseLevel = apcs.BaseLevel AND  ac.LocationGrp = apcs.LocationGrp AND ac.RollTypeGroup = apcs.RollTypeGroup AND ac.CompNo = apcs.CompNo AND ac.CurrCode = apcs.CurrCode 
								 FOR JSON PATH
							   );

							  EXEC spa.SetAgentProfileCommSet  @pBaseJson = @pBaseJson,
													@pJson = @sUpdateJson,  -- nvarchar(max)
													@pMainCompNo = @pMainCompNo,             -- int
													@pReturnResultSet = 'N',       -- char(1)
													@pErrCode = @pErrCode OUTPUT, -- int
													@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

							IF ISNULL(@pErrMsg,'') <> ''
							BEGIN 
									RAISERROR(@pErrMsg,16,1)
							END

						 SET @sDCurrIndex =  @sDCurrIndex + 1;
						 SET @sDRecordState = 'I';
				   END 

				   SET @sCurrIndex =  @sCurrIndex + 1;
				 END 
		   END 
		   --------------------2019-07-31 下線預設(ProfileTranType = 'D'),更新下線佣金設定  END--------------------------

		   --Check寫入後db是否重複
		  IF EXISTS(SELECT COUNT(1)
					FROM dbo.AgentProfileCommSet apcs 
					INNER JOIN(SELECT ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth 
									FROM #sDataSet_SetProcessAgentProfileCommSet ds 
									GROUP BY ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth) AS dsg  ON apcs.AgentCodeIn = dsg.AgentCodeIn AND apcs.ProfileTranType = dsg.ProfileTranType AND apcs.CageYear = dsg.CageYear AND apcs.CageMonth = dsg.CageMonth
					WHERE  apcs.RecStatus = 'A'
					GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,apcs.CageYear,apcs.CageMonth,apcs.BaseLevel,apcs.RollTypeGroup,apcs.LocationGrp,apcs.CageCodeIn,apcs.CurrCode
					HAVING(COUNT(1) > 1)
                 )
				 BEGIN
				    SET @pErrMsg = N'AgentProfileCommSet數據異常(Save後有重複記錄)';
					SELECT @sErrorInfo = ''
				 	SELECT @sErrorInfo = @sErrorInfo + CONCAT('RowID=',MIN(apcs.RowID))
					FROM dbo.AgentProfileCommSet apcs 
					INNER JOIN(SELECT ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth 
									FROM #sDataSet_SetProcessAgentProfileCommSet ds 
									GROUP BY ds.AgentCodeIn,ds.ProfileTranType,ds.CageYear,ds.CageMonth) AS dsg  ON apcs.AgentCodeIn = dsg.AgentCodeIn AND apcs.ProfileTranType = dsg.ProfileTranType AND apcs.CageYear = dsg.CageYear AND apcs.CageMonth = dsg.CageMonth
					WHERE  apcs.RecStatus = 'A'
					GROUP BY apcs.AgentCodeIn,apcs.ProfileTranType,apcs.CageYear,apcs.CageMonth,apcs.BaseLevel,apcs.RollTypeGroup,apcs.LocationGrp,apcs.CageCodeIn,apcs.CurrCode
					HAVING(COUNT(1) > 1)
					SET @pErrCode = 201160399;
					SELECT @pErrMsg = @pErrMsg + ISNULL(@sErrorInfo,'') ;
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

		

		--debug
		IF @sTestMode = 999
		BEGIN
			IF OBJECT_ID('temdb..#sDataSet_ProcessNextLevelAgentProfileCommSetList') IS NOT NULL
			BEGIN
				SELECT '#sDataSet_ProcessNextLevelAgentProfileCommSetList',*  FROM #sDataSet_ProcessNextLevelAgentProfileCommSetList
		    END
		END
        
        IF OBJECT_ID('tempdb..#sDataSet_SetProcessAgentProfileCommSet') IS NOT NULL
            DROP TABLE #sDataSet_SetProcessAgentProfileCommSet;
		IF OBJECT_ID('tempdb..#sLocationGrpList') IS NOT NULL
			DROP TABLE #sLocationGrpList;
		IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
			DROP TABLE #sCageList;
		IF OBJECT_ID('tempdb..#sAgentListBaseAdvancedList') IS NOT NULL
			DROP TABLE #sAgentListBaseAdvancedList;
		IF OBJECT_ID('temdb..#sDataSet_ProcessNextLevelAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #sDataSet_ProcessNextLevelAgentProfileCommSetList;
		IF OBJECT_ID('tempdb..#sAllUseAdvancedList') IS NOT NULL
			DROP TABLE #sAllUseAdvancedList;
		IF OBJECT_ID('tempdb..#sDataSet_Full_ProcessAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #sDataSet_Full_ProcessAgentProfileCommSetList;
		IF OBJECT_ID('tempdb..#sAgentDownList') IS NOT NULL
			DROP TABLE #sAgentDownList;
		IF OBJECT_ID('tempdb..#sDataSet_Down_ProcessAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #sDataSet_Down_ProcessAgentProfileCommSetList;
		IF OBJECT_ID('tempdb..#sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet')	 IS NOT NULL
			DROP TABLE #sDefaultCommRateCurrCode_SetProcessAgentProfileCommSet;

    END;
GO
EXEC sp_addextendedproperty N'MS_Description', N'佣金設定Table', 'SCHEMA', N'spa', 'PROCEDURE', N'SetProcessAgentProfileCommSet', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_Description', N'
{

       "RowID": 0,
       "CrtTimestamp": "2019-06-20 11:33:23.467",
       "AgentCodeIn": "1000010180",
        "ProfileTranType": "I",
       "BaseLevel": 1,
       "UseAdvanced": "Y",
       "LocationGrp": "all",
       "CompNo": 0,
       "CageCodeIn": "",
       "CageYear": "2019",
       "CageMonth": "06",
       "CurrCode": "",
       "RollTypeGroup": "CAPTITAL",
       "CommRate": 0,
       "HavePoint": "Y",
       "RecStatus": "A",
       "UpdBy": 0,
       "UpdDT": "2019-06-20 11:33:23.467",
      "RecordState":"I"}', 'SCHEMA', N'spa', 'PROCEDURE', N'SetProcessAgentProfileCommSet', 'PARAMETER', N'@pJson'
GO
