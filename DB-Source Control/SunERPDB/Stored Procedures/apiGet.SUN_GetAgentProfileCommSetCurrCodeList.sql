SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileCommSetCurrCodeList]
(
/*
	版面:SUN API: 18.4.4 BaseLevel=4  OP#30231 個人化Phase2 佣金設定的Get 
	2019-06-21 Create
	2019-06-27 19:45 Fix 沒有Data時CurrCode爲NULL問題
	2019-06-27 21:30 CommRateCurrMonth NUMERIC(18,4)
	2019-08-01 17:47  加上DefaultCommRate
	2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
	2020-07-27, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode

   --BaseLevel 4
   exec [apiGet].[SUN_GetAgentProfileCommSetCurrCodeList] '1000010180', 'I', 'CAPTITAL', '10','1000000001'
*/
  @pAgentCodeIn VARCHAR(14),
  @pProfileTranType  VARCHAR(5),  --I自己/D下線預設
  @pRollTypeGroup varchar(10) = NULL,--  CAPTITAL股本/CASH現金/CHIP簽碼  BaseLevel 2,3,4  
  @pCompNo  INT  = NULL, --mCompany     BaseLevel 4
  @pCageCodeIn VARCHAR(14) = NULL  --mCage  BaseLevel 4 
)
AS
BEGIN
	 SET NOCOUNT ON;
	
	  /*
	 --dbml
	 DECLARE @RtnDataSet_SUNAgentProfileCommSetList AS TABLE
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   JsonType VARCHAR(10),  ---AGENT/COMMLIST  Agent:JSON主要的信息e.g.AgentCodeIn/ProfileTranType, COMMLIST: CommList
		   AgentCodeIn VARCHAR(14) , 
		   ProfileTranType VARCHAR(5) , 
		   BaseLevel INT, 
		   UseAdvanced VARCHAR(1) , --除了1--AGENT不用, 別的都要
		   LocationGrp VARCHAR(15) , 
		   LocationGrpName NVARCHAR(50),
		   CompNo INT, 
		   CageCodeIn VARCHAR(14), 
		   CageCName  NVARCHAR(30),
		   CageYear VARCHAR(4), 
		   CageMonth VARCHAR(4), 
		   CurrCode VARCHAR(3), 
		   RollTypeGroup VARCHAR(10), 
		   CommRateCurrMonth NUMERIC,-- COMMLIST才要
		   CommRateNextMonth NUMERIC, --COMMLIST才要
		   HavePoint VARCHAR(1),--COMMLIST才要
		   DefaultCommRate NUMERIC(18,4) --COMMLIST才要
		); 
	 SELECT *  FROM @RtnDataSet_SUNAgentProfileCommSetList
	 return;
	 */
	 
	  DECLARE @sNow DATETIME = GETDATE();
	  DECLARE @sBaseLevel INT  = 4
	  ----下個月, API佣金設定是設置下個月
	  DECLARE @sCageYearCurrMonth VARCHAR(4) = DATEPART(YEAR ,@sNow),
         @sCageMonthCurrMonth VARCHAR(2) =RIGHT('0'+CONVERT(VARCHAR,DATEPART(MONTH ,@sNow)),2),
		 @sCageYearNext VARCHAR(4), ---下個月(年)
		 @sCageMonthNext  VARCHAR(2);---下個月(月)
       --用mSettlePeriod的中央賬房拿Year, Month
		SELECT  @sCageYearCurrMonth =  msp.wYear, @sCageMonthCurrMonth= msp.wMonth
		FROM RollsMary.dbo.mSettlePeriod msp WITH(NOLOCK)
		WHERE msp.wCompNo = 95 AND @sNow BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

		IF CONVERT(int,@sCageMonthCurrMonth) = 12
		BEGIN 
			SELECT @sCageYearNext = CONVERT(VARCHAR(4), CONVERT(int,@sCageYearCurrMonth) + 1);
			SELECT @sCageMonthNext =  '01'
		END
		ELSE
		BEGIN
			SELECT @sCageYearNext = @sCageYearCurrMonth;
    		SELECT @sCageMonthNext = RIGHT('0'+CONVERT(VARCHAR, CONVERT(int,@sCageMonthCurrMonth) + 1),2) ;
		END

	  ------Create Table--------------
      BEGIN
	 --Return的主Record都是下個月的
	  CREATE TABLE #RtnDataSet_SUNAgentProfileCommSetList
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   JsonType VARCHAR(10),  ---AGENT/COMMLIST  Agent:JSON主要的信息e.g.AgentCodeIn/ProfileTranType, COMMLIST: CommList
		   AgentCodeIn VARCHAR(14) , 
		   ProfileTranType VARCHAR(5) , 
		   BaseLevel INT, 
		   UseAdvanced VARCHAR(1) , --除了1--AGENT不用, 別的都要
		   LocationGrp VARCHAR(15) , 
		   LocationGrpName NVARCHAR(50),
		   CompNo INT, 
		   CageCodeIn VARCHAR(14), 
		   CageCName  NVARCHAR(30),
		   CageYear VARCHAR(4), 
		   CageMonth VARCHAR(4), 
		   CurrCode VARCHAR(3), 
		   RollTypeGroup VARCHAR(10), 
		   CommRateCurrMonth NUMERIC(18,4),-- COMMLIST才要
		   CommRateNextMonth NUMERIC(18,4), --COMMLIST才要
		   HavePoint VARCHAR(1),--COMMLIST才要
		   DefaultCommRate NUMERIC(18,4) --COMMLIST才要
		); 

	    CREATE  TABLE #RtnAgentProfileCommSetDefaultCommRate(
	           RowNum INT IDENTITY(1,1),
			   AgentCodeIn VARCHAR(14),
			   RollTypeGroup VARCHAR(10), 
			   LocationGrp VARCHAR(15) ,
			   CompNo INT, 
			   CageCodeIn VARCHAR(14),
			   CurrCode VARCHAR(3),
			   DefaultCommRate NUMERIC(18,4) 
	        );
       END
	  --------END Create Table--------------------------
	  INSERT INTO #RtnAgentProfileCommSetDefaultCommRate
	  (
	      AgentCodeIn,
	      RollTypeGroup,
	      LocationGrp,
	      CompNo,
	      CageCodeIn,
	      CurrCode,
	      DefaultCommRate
	  )
	 SELECT
			AgentCodeIn=esis.wAgentCodeIn,
			RollTypeGroup = CASE WHEN (esis.wRollTypeCode = 'CI') THEN 'IOU' 
			WHEN (esis.wRollTypeCode = 'S') THEN 'CAPTITAL' 
			WHEN (esis.wRollTypeCode = 'C') THEN 'CASH' 
			END, 
			LocationGrp = mc.wLocationGrp,
			CompNo = esis.wCompNo,
			CageCodeIn = esis.wCageCodeIn,
			CurrCode = esis.wCurrCode,
			DefaultCommRate = (ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0)) * 10
			FROM RollsMary.dbo.eSettleItemSetV2 esis
			--INNER JOIN RollsMary.dbo.mChip mc2 --2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode
			--ON mc2.wChipCode = esis.wChipCode AND   
			 --mc2.wCompNo = esis.wCompNo
			INNER JOIN RollsMary.dbo.mCompany mc
			ON mc.wCompNo = esis.wCompNo
			WHERE esis.wExpireYearMth = ''
			AND mc.wNotForRolling = 0
			AND esis.wType = 'D'
			AND esis.wCompNo IN (SELECT wCompNo FROM RollsMary.dbo.mChip WHERE wChipType IN ('A','AB')) --mc2.wChipType IN ('A','AB')
			AND esis.wRollTypeCode IN ('CI', 'C', 'S')
			AND esis.wLineGrp = ''
			AND (ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0)) * 10 > 0
			GROUP BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wCurrCode, esis.wRollTypeCode, esis.wCommRate02, esis.wCommRate10 ,esis.wAgentCodeIn
			ORDER BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wCurrCode, esis.wRollTypeCode, esis.wCommRate02, esis.wCommRate10, esis.wAgentCodeIn
	  

		 --AGENT Record
       ;WITH cteParamRecord AS (		   				
			SELECT 
				CompNo = @pCompNo,
				CageCodeIn  = @pCageCodeIn
	   ),
	   cteAgentProfileCommSet AS (
		   SELECT apcs.RowID,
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
                  apcs.HavePoint 
			 FROM dbo.AgentProfileCommSet apcs
			 WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.RollTypeGroup = @pRollTypeGroup AND apcs.CompNo = @pCompNo AND 
					 apcs.CageCodeIn = @pCageCodeIn AND  apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.BaseLevel = @sBaseLevel - 1
	   )
	   INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
		  (
			  RowID,
			  JsonType,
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
			  CommRateCurrMonth,
			  CommRateNextMonth,
			  HavePoint,
			  DefaultCommRate
		  )
		   
		SELECT	 RowID = ISNULL(apcs.RowID,-1),    -- RowID - bigint
			  'AGENT',   -- JsonType - varchar(10)
			  @pAgentCodeIn,   -- AgentCodeIn - varchar(14)
			  @pProfileTranType,   -- ProfileTranType - varchar(5)
			  @sBaseLevel-1,    -- BaseLevel - int
			  UseAdvanced = ISNULL(apcs.UseAdvanced,'N'),   -- UseAdvanced - varchar(1)
			  NULL,   -- LocationGrp - varchar(15)
			  pr.CompNo,    -- CompNo - int
			  pr.CageCodeIn,   -- CageCodeIn - varchar(14)
			  @sCageYearNext,   -- CageYear - varchar(4)
			  @sCageMonthNext,   -- CageMonth - varchar(4)
			  '',   -- CurrCode - varchar(3)
			  @pRollTypeGroup,   -- RollTypeGroup - varchar(10)
			  0, -- CommRateCurrMonth - numeric
			  NULL, -- CommRateNextMonth - numeric
			  '' ,   -- HavePoint - varchar(1)
			  0    -- DefaultCommRate - numeric
			 FROM cteParamRecord AS pr
				 LEFT JOIN cteAgentProfileCommSet apcs ON 1 = 1



	   ---------CommList ------------------
	   --沒有Data也要顯示
		;WITH cteCurrCodeList AS (	
			SELECT CurrCode = item
				FROM dbo.fnSplit(( --2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
							SELECT ',' + CASE WHEN mc.wLocationGrp IN('aust01','aust02','kor01') THEN 'HKD' ELSE  wCurrCodeAvailable END
							FROM RollsMary.dbo.mCompany mc 
							WHERE wCompNo = @pCompNo
							AND mc.wNotForRolling = 0
							GROUP BY wLocationGrp,wCurrCodeAvailable
							FOR XML PATH('')
							), ',')
				WHERE item != ''
				GROUP BY item
		),
		cteAgentProfileCommSet AS ( ---下個月, APP佣金設定設置的是下個月
		SELECT RowID,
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
				  HavePoint 
			  FROM  dbo.AgentProfileCommSet apcs
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.RollTypeGroup = @pRollTypeGroup  AND apcs.BaseLevel = @sBaseLevel AND 
					apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.CageCodeIn = @pCageCodeIn AND apcs.RecStatus = 'A'
		),
		 cteAgentProfileCommSetCurrMonth AS (  ---本月
			 SELECT RowID,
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
				  CommRate
			  FROM dbo.AgentProfileCommSet apcs
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.RollTypeGroup = @pRollTypeGroup  AND apcs.BaseLevel = @sBaseLevel AND 
					apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth AND apcs.CageCodeIn = @pCageCodeIn  AND apcs.RecStatus = 'A'
		)
		INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
			  (
				  RowID,
				  JsonType,
				  AgentCodeIn,
				  ProfileTranType,
				  BaseLevel,
				  UseAdvanced,
				  LocationGrp,
				  LocationGrpName,
				  CompNo,
				  CageCodeIn,
				  CageCName,
				  CageYear,
				  CageMonth,
				  CurrCode,
				  RollTypeGroup,
				  CommRateCurrMonth,
				  CommRateNextMonth,
				  HavePoint,
				  DefaultCommRate
			  )
			  SELECT   ISNULL(capcs.RowID,0),
				  JsonType = 'COMMLIST',
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  BaseLevel = @sBaseLevel,
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  ISNULL(capcs.LocationGrp,''),
				  LocationGrpName = NULL,
				  ISNULL(capcs.CompNo, @pCompNo),
				  ISNULL(capcs.CageCodeIn,@pCageCodeIn),
				  CageCName = NULL,
				  ISNULL(capcs.CageYear,@sCageYearNext),
				  ISNULL(capcs.CageMonth,@sCageMonthNext),
				  ISNULL(capcs.CurrCode,cc.CurrCode),
				  ISNULL(capcs.RollTypeGroup,@pRollTypeGroup),
				  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
				  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
				  ISNULL(capcs.HavePoint,'N'),
				  capdCommRate.DefaultCommRate   --默認佣金
				FROM cteCurrCodeList cc 
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.CurrCode = cc.CurrCode
				LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.CurrCode = cc.CurrCode
				LEFT JOIN  #RtnAgentProfileCommSetDefaultCommRate capdCommRate ON capdCommRate.CurrCode = cc.CurrCode 
				           AND capdCommRate.RollTypeGroup = @pRollTypeGroup 
						   AND capdCommRate.CompNo = @pCompNo 
						   AND capdCommRate.CageCodeIn = @pCageCodeIn
						   --AND capdCommRate.AgentCodeIn = capcs.AgentCodeIn
	
	 

	 --Return
	 SELECT *  FROM #RtnDataSet_SUNAgentProfileCommSetList

	 IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_SUNAgentProfileCommSetList;
	 IF OBJECT_ID('tempdb..#RtnAgentProfileCommSetDefaultCommRate') IS NOT NULL
			DROP TABLE #RtnAgentProfileCommSetDefaultCommRate;

END
GO
