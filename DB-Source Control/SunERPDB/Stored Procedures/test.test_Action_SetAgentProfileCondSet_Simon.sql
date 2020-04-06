SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_Action_SetAgentProfileCondSet_Simon]
(
/*
   版面:個人化OP#30672, SUNERP->股東下線設定 ->下線戶口條件設定/下線獨立戶口設定 SET(佣金設定, )
    Create 2019-06-26
	2019-06-30 更新UpdDataSource &  Update CreditAmout by CrditStatus
	2019-07-01 10:30 更改寫Log的方式  ***s***
	2019-07-03 17:00 更改NUMERIC類型字段定義，應該是NUMERIC(18,4)     ***s***
	2019-07-08 9:30  UpdDataSource = 'MARY_ACTION_CONDSET'
	2019-07-09 18:25 修改借貸批額的logic
	2019-07-10 15:00 移除借貸批額的logic，移到SetProcessAgentProfileConditionSet
	2019-07-11 Credit批額統一處理, 這個SP加上CreditAction: NONE(ProfileTranType= 'D') &  CreditAction: UPDATE_CREDITAMT(ProfileTranType= 'I')
*/
	  @pBaseJson NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT,  爲了方便Debug, TestMode=999會select Input & 額外的信息
      @pJson NVARCHAR(MAX) , 
	  @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(2000) OUTPUT
/* 
   DECLARE @sNow AS DATETIME = [dbo].[fnUTC8Now]();
	DECLARE   @pErrCode INT = 0 ,
	@pErrMsg NVARCHAR(200);
	EXEC  [spa].[Action_SetAgentProfileCondSet]
	 N'{
	    "TestMode": "0",
		"NonceToken": "",
		"LastUpdDT": "2019-06-20 11:33:23.46"
	  }',
	N'{
	    "AgentCodeIn": "1000010180",
		"MainCompNo" : 10,
		"ProfileTranType":"I",
		"AgentCodeIn": "1000010180",
		"UpdBy": 1,
		"AgentProfileCommSetList":[
                {
				 "AgentCodeIn": "1000010180",
				 "ProfileTranType": "I",
				 "CageYear": "2019",
				 "CageMonth": "07",
				 "LocationGrp": "all",
				 "CompNo": 0,
				 "CageCodeIn": "",
				 "BaseLevel": 1,
				 "CurrCode": "",
				 "Capital_RowID":10000000010202,
				 "Capital_UseAdvanced":"Y",
				 "Capital_CommRateCurrMonth":200,
				 "Capital_CommRateNextMonth":200,
				 "Capital_HavePoint":"Y",
				 "Cash_RowID":10000000045314,
				 "Cash_UseAdvanced":"Y",
				 "Cash_CommRateCurrMonth":200,
				 "Cash_CommRateNextMonth":200,
				 "Cash_HavePoint":"Y",
				 "IOU_RowID":10000000045315,
				 "IOU_UseAdvanced":"Y",
				 "IOU_CommRateCurrMonth":200,
				 "IOU_CommRateNextMonth":200,
				 "IOU_HavePoint":"Y"				
                }
            ],
		"AgentProfileBPlayRatioList":[
			 {
			"RowID":99000000010116,
			"AgentCodeIn":"1000010180",
			"ProfileTranType" : "D",
			"BaseLevel" : 2,
			"UseAdvanced":"Y",
			"LocationGrp":"mac01",
			"CompNo":0,
			"CageCodeIn":"",
			"CanBPlayMaxRatio":"N"
		 }],
		 "AgentProfileConditionSet":{
			"RowID":99000000010057,  
			"AgentCodeIn":"1000010180",
			"IsBeforeMarkerNotify":"N",
			"CreditAmt":400,
			"IsHoldCredit":"N",
			"MarkerReturnDay": 300,
			"IsDefaultSetting":"N",
			"IsMappingAssistantContact":"N",
			"IsReceiveCashCheckInSMS":"N",
			"IsReceivePromoSMS":"N"
		 }
	}'
	,@pErrCode OUTPUT, @pErrMsg OUTPUT
	SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	SELECT * FROM dbo.AgentProfileCommSet where UpdDt > @sNow
	SELECT * FROM dbo.AgentProfileBPlayRatio where UpdDt > @sNow
	SELECT * FROM dbo.AgentProfileConditionSet WHERE UpdDT > @sNow
*/

)
AS
BEGIN
		SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
	
		DECLARE @sBeginTranCount	INT = 0 ,          
				@sRecCount			INT = 0,				
				@sUpdateJson NVARCHAR(MAX),
				@sNow DATETIME2 = dbo.fnUTC8Now();

		BEGIN TRY

			----------Base Param------------------------------------
			DECLARE 
				@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
				@sNonceToken VARCHAR(64) = '',			
				@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

			SELECT * 
			INTO #sBaseDataSet_ActionSetAgentProfileCondSet
			FROM 
				OPENJSON(@pBaseJson) 
			WITH (			 	  
				TestMode INT, 
				NonceToken VARCHAR(64),			
				LastUpdDT datetime2(7) 
			);

			IF EXISTS(SELECT 1 FROM #sBaseDataSet_ActionSetAgentProfileCondSet ds)
			BEGIN
				SELECT TOP 1 
					@sTestMode = ISNULL(ds.TestMode, 0),
					@sNonceToken = ISNULL(ds.NonceToken, ''),
					@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
				FROM #sBaseDataSet_ActionSetAgentProfileCondSet ds
			END
			---------- END Base Param------------------------------------

			---------Root Json Param----------------------------------------------
			DECLARE @sAgentCodeIn VARCHAR(14),
				    @sProfileTranType VARCHAR(5), --D/I   D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
					@sMainCompNo INT = 10,
					@sUpdBy BIGINT; ---經手人

					----1.@sProfileTranType= D時,預設, 會有AgentProfileCommSetList, AgentProfileBPlayRatioList & AgentProfileConditionSet
					----2.@sProfileTranType= I & @sIsDownLine = 'Y'時, 會有AgentProfileCommSetList, AgentProfileBPlayRatioList & AgentProfileConditionSet
					----3.@sProfileTranType= I & @sIsDownLine = 'N'時, 只有AgentProfileBPlayRatioList & AgentProfileConditionSet

		   SELECT *
		   INTO #sDataSet_ActionSetAgentProfileCondSet
		   FROM 
			   OPENJSON(@pJson)
			WITH (
				AgentCodeIn VARCHAR(14),
				ProfileTranType VARCHAR(5),
				MainCompNo  INT,
				UpdBy BIGINT
			);

			IF EXISTS(SELECT 1 FROM #sDataSet_ActionSetAgentProfileCondSet)
			BEGIN
				SELECT TOP 1
				    @sAgentCodeIn = AgentCodeIn,
					@sProfileTranType = ProfileTranType,
					@sMainCompNo = ISNULL(ds.MainCompNo,10),
					@sUpdBy = UpdBy
				 FROM #sDataSet_ActionSetAgentProfileCondSet ds
			END
			---------END Root Json Param----------------------------------------------


			---------AgentProfileCommSetList Param----------------------------------------------

			--用於接收Json
			SELECT *
			INTO #sDataSet_ActionSetAgentProfileCommSetList_Json
			FROM 
				OPENJSON(@pJson,'$.AgentProfileCommSetList')
			WITH (
				AgentCodeIn VARCHAR(14) , 
				ProfileTranType VARCHAR(5) , --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
				CageYear VARCHAR(4), --因爲設定的是下月,所以是下月的
				CageMonth VARCHAR(4), --因爲設定的是下月,所以是下月的
				LocationGrp VARCHAR(15) , ---地區Code
				CompNo INT, --公司CompNo
				CageCodeIn VARCHAR(14), 

				BaseLevel INT, --1/2/3/4  1佣金基本設定 ,2澳門/菲律賓/韓國等地區,  3晨麗/COD/卡卡灣等公司, 4HKD/CNY/AUD等貨幣
				LocationGrpName NVARCHAR(50),--地區名稱e.g. 澳門/菲律賓/韓國
				CageCName  NVARCHAR(30),---公司名稱e.g.晨麗/COD/卡卡灣
				CurrCode VARCHAR(3), --貨幣

				Capital_RowID BIGINT,
				Capital_UseAdvanced VARCHAR(1),
				Capital_CommRateCurrMonth NUMERIC(18,4),
				Capital_CommRateNextMonth NUMERIC(18,4),
				Capital_HavePoint VARCHAR(1),

				Cash_RowID BIGINT,
				Cash_UseAdvanced VARCHAR(1),
				Cash_CommRateCurrMonth NUMERIC(18,4),
				Cash_CommRateNextMonth NUMERIC(18,4),
				Cash_HavePoint VARCHAR(1),

				IOU_RowID BIGINT,
				IOU_UseAdvanced VARCHAR(1),
				IOU_CommRateCurrMonth NUMERIC(18,4),
				IOU_CommRateNextMonth NUMERIC(18,4),
				IOU_HavePoint VARCHAR(1)
			);

			--用於Call [spa].[SetProcessAgentProfileCommSet]
			CREATE TABLE #sDataSet_ActionSetAgentProfileCommSetList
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

			;WITH cteRollTypeGroup AS
			(
				SELECT 'CAPTITAL' AS RollTypeGroup
				UNION ALL
				SELECT 'CASH' AS RollTypeGroup
				UNION ALL
				SELECT 'IOU' AS RollTypeGroup
			)
			INSERT INTO #sDataSet_ActionSetAgentProfileCommSetList(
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
						RecordState)
			SELECT  RowID = CASE WHEN crtg.RollTypeGroup = 'CAPTITAL' THEN dsj.Capital_RowID
									WHEN crtg.RollTypeGroup = 'CASH'  THEN dsj.Cash_RowID
									WHEN crtg.RollTypeGroup = 'IOU'  THEN dsj.IOU_RowID ELSE 0 END,
					CrtTimestamp = @sNow,
					dsj.AgentCodeIn,
					dsj.ProfileTranType,
					dsj.BaseLevel,
					UseAdvanced = CASE WHEN crtg.RollTypeGroup = 'CAPTITAL' THEN dsj.Capital_UseAdvanced
										WHEN crtg.RollTypeGroup = 'CASH'  THEN dsj.Cash_UseAdvanced
										WHEN crtg.RollTypeGroup = 'IOU'  THEN dsj.IOU_UseAdvanced ELSE 'N' END,
					dsj.LocationGrp,
					dsj.CompNo,
					dsj.CageCodeIn,
					dsj.CageYear,
					dsj.CageMonth,
					dsj.CurrCode,
					crtg.RollTypeGroup,
					CommRate = CASE WHEN crtg.RollTypeGroup = 'CAPTITAL' THEN dsj.Capital_CommRateNextMonth
									WHEN crtg.RollTypeGroup = 'CASH'  THEN dsj.Cash_CommRateNextMonth
									WHEN crtg.RollTypeGroup = 'IOU'  THEN dsj.IOU_CommRateNextMonth ELSE 0 END,
					HavePoint = CASE WHEN crtg.RollTypeGroup = 'CAPTITAL' THEN dsj.Capital_HavePoint
									WHEN crtg.RollTypeGroup = 'CASH'  THEN dsj.Cash_HavePoint
									WHEN crtg.RollTypeGroup = 'IOU'  THEN dsj.IOU_HavePoint ELSE 'N' END,
					RecStatus = 'A',
					UpdBy = @sUpdBy,
					UpdDT = @sNow,
					RecordState = IIF(CASE WHEN crtg.RollTypeGroup = 'CAPTITAL' THEN dsj.Capital_RowID
									WHEN crtg.RollTypeGroup = 'CASH'  THEN dsj.Cash_RowID
									WHEN crtg.RollTypeGroup = 'IOU'  THEN dsj.IOU_RowID ELSE 0 END > 0,'U','I')
			FROM  #sDataSet_ActionSetAgentProfileCommSetList_Json dsj
			INNER JOIN cteRollTypeGroup crtg ON 1 = 1


			---------END  AgentProfileCommSetList Param------------------------------------------

			---------AgentProfileBPlayRatioList Param----------------------------------------------------------------------------
			SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
			INTO    #sDataSet_ActionSetAgentProfileBPlayRatioList
			FROM    
				OPENJSON(@pJson,'$.AgentProfileBPlayRatioList')		
			WITH (
			 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), BaseLevel INT, UseAdvanced VARCHAR(1), LocationGrp VARCHAR(15), 
			 CompNo INT, CageCodeIn VARCHAR(14), CanBPlayMaxRatio VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));        
        


			---------END AgentProfileBPlayRatioList Param----------------------------------------------------------------------------


			---------AgentProfileConditionSet Param------------------------------------------
			BEGIN


			  	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
					*
				INTO    #sDataSet_ActionSetAgentProfileConditionSetList
				FROM    
					OPENJSON(@pJson,'$.AgentProfileConditionSet')		
				WITH (
				 RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), IsDefaultSetting VARCHAR(1), IsBeforeMarkerNotify VARCHAR(1),CurrCode varchar(3), 
				 CreditAction VARCHAR(30),--UPDATE_CREDITAMT/NONE
				 CreditActionAmt DECIMAL(18,4),--UPDATE_CREDITAMT時, 要傳CreditActionAmt,  可能會更新CreditAmt/CreditAmtTemp,  CreditStatus='C'時,更新CreditAmt,,否則更新的是CreditAmtTemp
				CreditAmt DECIMAL(18,4), CreditAmtTemp DECIMAL(18,4), CreditStatus VARCHAR(1), IsHoldCredit VARCHAR(1), MarkerReturnDay INT, IsMappingAssistantContact VARCHAR(1), 
				 IsChipIOrCashNotify VARCHAR(1), IsReceiveCashCheckInSMS VARCHAR(1), IsReceivePromoSMS VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));    
		    
			  IF @sTestMode = 999
			  BEGIN
				SELECT '001_#sDataSet_ActionSetAgentProfileConditionSetList',*  FROM  #sDataSet_ActionSetAgentProfileConditionSetList
			  END

			  --要加上ProfileTranType
				IF @sProfileTranType= 'D' 
				BEGIN
					 --Default

						 /*	
						Default
						[spq].[GetDefaultAgentProfileConditionSet]
						MarkerReturnDay回M數期
						IsMappingAssistantContact 配對助手接觸
						IsReceiveCashCheckInSMS 接收現金開工信息
						IsReceivePromoSMS 接收公司推廣訊息
					  */
						UPDATE ds
							SET RowID = apcs.RowID,
							   CrtTimestamp  = apcs.CrtTimestamp,
							   ProfileTranType = @sProfileTranType,
							   IsDefaultSetting = apcs.IsDefaultSetting,
							   IsBeforeMarkerNotify = apcs.IsBeforeMarkerNotify,
							   CurrCode = apcs.CurrCode,
							   CreditAction = 'NONE',--沒有改動到批額
							   CreditActionAmt = 0,
				               CreditAmt = apcs.CreditAmt,
							   CreditAmtTemp = apcs.CreditAmtTemp, 
							   CreditStatus = apcs.CreditStatus, 
							   IsHoldCredit = apcs.IsHoldCredit, 
							   MarkerReturnDay = ds.MarkerReturnDay, 
							   IsMappingAssistantContact = ds.IsMappingAssistantContact, 
							   IsChipIOrCashNotify = apcs.IsChipIOrCashNotify, 
							   IsReceiveCashCheckInSMS = ds.IsReceiveCashCheckInSMS, 
							   IsReceivePromoSMS = ds.IsReceivePromoSMS, 
							   RecStatus = 'A', 
							   UpdBy = @sUpdBy,
							   RecordState = 'U'
							FROM #sDataSet_ActionSetAgentProfileConditionSetList ds
							 INNER JOIN  dbo.AgentProfileConditionSet  apcs on ds.RowID = apcs.RowID 
							WHERE ds.RowID > 0;


						 UPDATE ds
							SET RowID = 0,
							   CrtTimestamp  = @sNow,
							   ProfileTranType = @sProfileTranType,
							   IsDefaultSetting = 'N',
							   IsBeforeMarkerNotify = 'N',
							   CurrCode = 'HKD',
							   CreditAction = 'NONE',--沒有改動到Credit批額
							   CreditActionAmt = 0,
							   CreditAmt = 0,
							   CreditAmtTemp = 0, 
							   CreditStatus = 'O', 
							   IsHoldCredit = 'N', 
							   MarkerReturnDay = ds.MarkerReturnDay, 
							   IsMappingAssistantContact = ds.IsMappingAssistantContact, 
							   IsChipIOrCashNotify = 'N', 
							   IsReceiveCashCheckInSMS = ds.IsReceiveCashCheckInSMS, 
							   IsReceivePromoSMS = ds.IsReceivePromoSMS, 
							   RecStatus = 'A', 
							   UpdBy = @sUpdBy,
							   RecordState = 'I'
							FROM #sDataSet_ActionSetAgentProfileConditionSetList ds
							WHERE ISNULL(ds.RowID,0)  =  0;
				END
				ELSE
				BEGIN
				   -- 下線
				  /*下線
					-----
					[spq].[GetAgentProfileConditionSet]
					IsDefaultSetting
					IsBeforeMarkerNotify 出碼必須電話通知
					CreditAmt 批額
					IsHoldCredit停用批額
					MarkerReturnDay回M數期
					IsMappingAssistantContact 配對助手接觸
					IsReceiveCashCheckInSMS 接收現金開工信息
					IsReceivePromoSMS 接收公司推廣訊息			---------------
				*/
				      UPDATE ds
							SET RowID = apcs.RowID,
							   CrtTimestamp  = apcs.CrtTimestamp,
							   ProfileTranType = @sProfileTranType,
							   IsDefaultSetting = ds.IsDefaultSetting,
							   IsBeforeMarkerNotify = ds.IsBeforeMarkerNotify,
							   CurrCode = apcs.CurrCode,
							   --CreditAmt = IIF(apcs.CreditStatus = 'C', ds.CreditAmt, apcs.CreditAmt),--2019-06-30 Update CreditAmout by CrditStatus
							   --CreditAmtTemp =IIF(apcs.CreditStatus = 'O', ds.CreditAmtTemp, apcs.CreditAmtTemp),
							   CreditAction = 'UPDATE_CREDITAMT',--改批額
							   CreditActionAmt = ds.CreditAmt,
							   CreditAmt = apcs.CreditAmt,
							   CreditAmtTemp = apcs.CreditAmtTemp, 
							   CreditStatus =  apcs.CreditStatus, 
							   IsHoldCredit = ds.IsHoldCredit, 
							   MarkerReturnDay = ds.MarkerReturnDay, 
							   IsMappingAssistantContact = ds.IsMappingAssistantContact, 
							   IsChipIOrCashNotify = apcs.IsChipIOrCashNotify, 
							   IsReceiveCashCheckInSMS = ds.IsReceiveCashCheckInSMS, 
							   IsReceivePromoSMS = ds.IsReceivePromoSMS, 
							   RecStatus = 'A', 
							   UpdBy = @sUpdBy,
							   RecordState = 'U'
							FROM #sDataSet_ActionSetAgentProfileConditionSetList ds
							 INNER JOIN  dbo.AgentProfileConditionSet  apcs on ds.RowID = apcs.RowID 
							WHERE ds.RowID > 0; 

                         UPDATE ds
							SET RowID = 0,
							   CrtTimestamp  = @sNow,
							   ProfileTranType = @sProfileTranType,
							   IsDefaultSetting = ds.IsDefaultSetting,
							   IsBeforeMarkerNotify = ds.IsBeforeMarkerNotify,
							   CurrCode = 'HKD',
							   CreditAction = 'UPDATE_CREDITAMT',--改批額
							   CreditActionAmt = ds.CreditAmt,
							   CreditAmt = 0,
							   CreditAmtTemp = 0, 
							   CreditStatus = 'O', 
							   IsHoldCredit = ds.IsHoldCredit, 
							   MarkerReturnDay = ds.MarkerReturnDay, 
							   IsMappingAssistantContact = ds.IsMappingAssistantContact, 
							   IsChipIOrCashNotify = 'N', 
							   IsReceiveCashCheckInSMS = ds.IsReceiveCashCheckInSMS, 
							   IsReceivePromoSMS = ds.IsReceivePromoSMS, 
							   RecStatus = 'A', 
							   UpdBy = @sUpdBy,
							   RecordState = 'I'
							FROM #sDataSet_ActionSetAgentProfileConditionSetList ds
							WHERE ISNULL(ds.RowID,0) = 0
				END


		  END
			---------END  AgentProfileConditionSet Param------------------------------------------		


			----1.@sProfileTranType= D時,預設, 會有AgentProfileCommSetList, AgentProfileBPlayRatioList & AgentProfileConditionSet
			----2.@sProfileTranType= I & @sIsDownLine = 'Y'時, 會有AgentProfileCommSetList, AgentProfileBPlayRatioList & AgentProfileConditionSet
			----3.@sProfileTranType= I & @sIsDownLine = 'N'時, 只有AgentProfileBPlayRatioList & AgentProfileConditionSet
			IF ISNULL(@pErrMsg,'') = '' AND
				NOT EXISTS(SELECT 1 FROM #sDataSet_ActionSetAgentProfileCommSetList_Json)
			BEGIN
				SELECT @pErrMsg = N'預設,或本戶時,要有AgentProfileCommSetList'			
			END
			
			IF ISNULL(@pErrMsg,'') = '' AND NOT EXISTS(SELECT 1 FROM #sDataSet_ActionSetAgentProfileBPlayRatioList) 
			BEGIN
				SET  @pErrMsg = 'ERR_NO_DATA_TO_SET';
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
			
			    --Update AgentProfileCommSet 
			    IF EXISTS(SELECT 1
					FROM #sDataSet_ActionSetAgentProfileCommSetList)
				BEGIN
					 SET @sUpdateJson = NULL;

					 SELECT @sUpdateJson = (
						 SELECT *  
							FROM #sDataSet_ActionSetAgentProfileCommSetList ds
							FOR JSON PATH

					 );

                 --2019-06-30 更新 UpdDataSource
				 SELECT @pBaseJson = (
					SELECT TestMode =  @sTestMode,
						    NonceToken = @sNonceToken,
							LastUpdDT = @sLastUpdDT,
					        UpdDataSource = 'MARY_ACTION_CONDSET'
						FOR JSON PATH
				   );   	

					 EXEC spa.SetProcessAgentProfileCommSet @pBaseJson = @pBaseJson ,             -- nvarchar(max)
											   @pJson = @sUpdateJson,                 -- nvarchar(max)
											   @pMainCompNo = @sMainCompNo,             -- int
											   @pReturnResultSet = 'N',       -- char(1)
											   @pErrCode = @pErrCode OUTPUT, -- int
											   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						RAISERROR(@pErrMsg,16,1);
					END
				END
								print 'sdgsg2'
				---------Update  AgentProfileBPlayRatio-------------
				IF EXISTS(SELECT 1
					FROM #sDataSet_ActionSetAgentProfileBPlayRatioList)
				BEGIN
					SET @sUpdateJson = NULL;

					SELECT @sUpdateJson =  (SELECT * FROM (
					SELECT RowID = ISNULL(ap.RowID,0), CrtTimestamp = @sNow, tem.AgentCodeIn, tem.ProfileTranType, tem.BaseLevel,
							tem.UseAdvanced , 
							tem.LocationGrp, tem.CompNo, tem.CageCodeIn, tem.CanBPlayMaxRatio,
							RecStatus = 'A', UpdBy = 0, UpdDT = @sNow, RecordState = CASE WHEN ap.RowID IS NULL THEN 'I' ELSE 'U' END
					FROM #sDataSet_ActionSetAgentProfileBPlayRatioList tem
					LEFT JOIN [dbo].[AgentProfileBPlayRatio] ap ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType AND ap.LocationGrp = tem.LocationGrp 
																AND ap.BaseLevel=tem.BaseLevel AND ap.CompNo=tem.CompNo  AND ap.CageCodeIn=tem.CageCodeIn  --AND ap.RecStatus = 'A' 
					UNION ALL
						--如果最頂層沒有啟用進階設定，把下層設置為T
						SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.BaseLevel, ap.UseAdvanced, ap.LocationGrp, ap.CompNo, ap.CageCodeIn, 
								ap.CanBPlayMaxRatio, RecStatus = 'T', ap.UpdBy, ap.UpdDT,RecordState ='U' 
						FROM [dbo].[AgentProfileBPlayRatio] ap 
						INNER JOIN  #sDataSet_ActionSetAgentProfileBPlayRatioList tem ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType AND tem.LocationGrp = 'all' AND tem.UseAdvanced = 'N'
						WHERE ap.RecStatus = 'A' AND ap.BaseLevel = 2
					UNION ALL 
						--如果最頂層沒有啟用進階設定，把下層設置為T
						SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ap.ProfileTranType, ap.BaseLevel, ap.UseAdvanced, ap.LocationGrp, ap.CompNo, ap.CageCodeIn, 
								ap.CanBPlayMaxRatio, RecStatus = 'T', ap.UpdBy, ap.UpdDT,RecordState ='U' 
						FROM [dbo].[AgentProfileBPlayRatio] ap 
						INNER JOIN #sDataSet_ActionSetAgentProfileBPlayRatioList tem ON ap.AgentCodeIn = tem.AgentCodeIn AND ap.ProfileTranType = tem.ProfileTranType  AND ap.LocationGrp = tem.LocationGrp AND tem.BaseLevel = '2' AND tem.UseAdvanced = 'N'
						WHERE ap.BaseLevel = 3 AND ap.RecStatus = 'A'
					) AS data
					FOR JSON PATH);

					EXEC [spa].[SetProcessAgentProfileBPlayRatio] @pBaseJson, @sUpdateJson,@sMainCompNo,'N' ,@pErrCode OUTPUT,@pErrMsg OUTPUT;

	
					IF ISNULL(@pErrMsg,'') <> ''
					BEGIN
						SELECT @pErrMsg = @pErrMsg + 'SetProcessAgentProfileBPlayRatio' 
						RAISERROR(@pErrMsg,16,1);
					END
	
			    END

				IF EXISTS(SELECT 1
					FROM #sDataSet_ActionSetAgentProfileConditionSetList)
				BEGIN
					SET @sUpdateJson = NULL;
    
					SELECT @sUpdateJson = (
						SELECT * FROM #sDataSet_ActionSetAgentProfileConditionSetList FOR JSON PATH
					)

					IF @sTestMode = 999
					BEGIN  
					  PRINT(@sUpdateJson);
					END

					--[spa].[SetProcessAgentProfileConditionSet]  
					EXEC [test].[test_SetProcessAgentProfileConditionSet_Simon]  @pBaseJson,@sUpdateJson, @sMainCompNo ,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;

					IF @pErrCode <> 0 BEGIN
						RAISERROR(@pErrMsg,16,1);
					END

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
					 --EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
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


		--@sTestMode = 999, 用於Debug Print Input
		IF @sTestMode = 999
		BEGIN
			SELECT '#sDataSet_ActionSetAgentProfileCondSet',*  FROM #sDataSet_ActionSetAgentProfileCondSet 
			SELECT '#sBaseDataSet_ActionSetAgentProfileCondSet',* FROM #sBaseDataSet_ActionSetAgentProfileCondSet
			SELECT '#sDataSet_ActionSetAgentProfileCommSetList_Json',*  FROM #sDataSet_ActionSetAgentProfileCommSetList_Json;
			SELECT '#sDataSet_ActionSetAgentProfileCommSetList',*  FROM #sDataSet_ActionSetAgentProfileCommSetList
			SELECT '#sDataSet_ActionSetAgentProfileBPlayRatioList', * FROM #sDataSet_ActionSetAgentProfileBPlayRatioList;
			SELECT '#sDataSet_ActionSetAgentProfileConditionSetList', *  FROM #sDataSet_ActionSetAgentProfileConditionSetList;

		END


		IF OBJECT_ID('tempdb..#sBaseDataSet_ActionSetAgentProfileCondSet') IS NOT NULL
			DROP TABLE #sBaseDataSet_ActionSetAgentProfileCondSet;
		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileCondSet') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileCondSet;
		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileCommSetListTemp') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileCommSetListTemp;
		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileCommSetList;
        IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileCommSetList_Json') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileCommSetList_Json;
		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileBPlayRatioList') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileBPlayRatioList;
		IF OBJECT_ID('tempdb..#sDataSet_ActionSetAgentProfileConditionSetList') IS NOT NULL
			DROP TABLE #sDataSet_ActionSetAgentProfileConditionSetList;
END
GO
