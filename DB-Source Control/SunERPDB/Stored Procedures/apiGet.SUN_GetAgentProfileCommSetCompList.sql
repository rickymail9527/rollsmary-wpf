SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileCommSetCompList]
(
/*
	版面:SUN API: 18.4.3 BaseLevel=3  OP#30231 個人化Phase2 佣金設定的Get 
    BaseLevel = 3
	2019-06-21 Create
	2019-06-27 21:30 CommRateCurrMonth NUMERIC(18,4)
    2019-08-01 17:47  加上DefaultCommRate
	2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode

   --BaseLevel 3
   exec [apiGet].[SUN_GetAgentProfileCommSetCompList] '1000010180', 'I', 'CAPTITAL', 'mac01'
   exec [apiGet].[SUN_GetAgentProfileCommSetCompList] '1000010181', 'I', 'CAPTITAL', 'mac01'

*/
  @pAgentCodeIn VARCHAR(14),
  @pProfileTranType  VARCHAR(5),  --I自己/D下線預設
  @pRollTypeGroup varchar(10) = NULL,--  CAPTITAL股本/CASH現金/CHIP簽碼  BaseLevel 2,3,4  
  @pLocationGrp  varchar(15) = NULL--mCompany.wLocationGrp     BaseLevel 3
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
	  DECLARE @sBaseLevel INT  = 3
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
			DefaultCommRate = Min((ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0)) * 10)
			FROM RollsMary.dbo.eSettleItemSetV2 esis
			INNER JOIN RollsMary.dbo.mChip mc2
			ON --mc2.wChipCode = esis.wChipCode AND   --2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode
			   mc2.wCompNo = esis.wCompNo
			INNER JOIN RollsMary.dbo.mCompany mc
			ON mc.wCompNo = esis.wCompNo
			WHERE esis.wExpireYearMth = ''
			AND mc.wNotForRolling = 0
			AND esis.wType = 'D'
			AND mc2.wChipType IN ('A','AB')
			AND esis.wRollTypeCode IN ('CI', 'C', 'S')
			AND esis.wLineGrp = ''
			AND ISNULL(esis.wCommRate02,0) + ISNULL(esis.wCommRate10,0) > 0
			GROUP BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn, esis.wRollTypeCode,esis.wAgentCodeIn
			ORDER BY mc.wLocationGrp, esis.wCompNo, esis.wCageCodeIn,  esis.wRollTypeCode, esis.wAgentCodeIn	  

		 --AGENT Record
       ;WITH cteParamRecord AS (		   				
			SELECT 
				LocationGrp = @pLocationGrp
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
			 WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.RollTypeGroup = @pRollTypeGroup AND apcs.LocationGrp = @pLocationGrp AND 
					apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.BaseLevel = @sBaseLevel - 1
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
		   
		SELECT	 RowID = ISNULL(apcs.RowID,-1),    -- RowID - bigint
			  'AGENT',   -- JsonType - varchar(10)
			  @pAgentCodeIn,   -- AgentCodeIn - varchar(14)
			  @pProfileTranType,   -- ProfileTranType - varchar(5)
			  @sBaseLevel-1,    -- BaseLevel - int
			  UseAdvanced = ISNULL(apcs.UseAdvanced,'N'),   -- UseAdvanced - varchar(1)
			  pr.LocationGrp,   -- LocationGrp - varchar(15)
			  0,    -- CompNo - int
			  '',   -- CageCodeIn - varchar(14)
			  N'',  -- CageCName -  nvarchar(30)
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
		;WITH cteCageList AS (	
			SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,cg.wCName AS CageCName  FROM RollsMary.dbo.mCage cg
				INNER JOIN RollsMary.dbo.mCompany mc ON cg.wCompNo = mc.wCompNo AND mc.wNotForRolling = 0
			    WHERE mc.wLocationGrp = @pLocationGrp AND mc.wStatus = 'A' AND cg.wStatus = 'A'  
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
					apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.LocationGrp = @pLocationGrp AND apcs.RecStatus = 'A'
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
					apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth AND apcs.LocationGrp = @pLocationGrp AND apcs.RecStatus = 'A'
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
				  ISNULL(capcs.LocationGrp,@pLocationGrp),
				  LocationGrpName = NULL,
				  ISNULL(capcs.CompNo,cc.CompNo),
				  ISNULL(capcs.CageCodeIn,cc.CageCodeIn),
				  CageCName = cc.CageCName,
				  ISNULL(capcs.CageYear,@sCageYearNext),
				  ISNULL(capcs.CageMonth,@sCageMonthNext),
				  ISNULL(capcs.CurrCode,''),
				  ISNULL(capcs.RollTypeGroup,@pRollTypeGroup),
				  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
				  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
				  ISNULL(capcs.HavePoint,'N'),
				  capdCommRate.DefaultCommRate   --默認佣金
				FROM cteCageList cc 
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.CageCodeIn = cc.CageCodeIn
				LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.CageCodeIn = cc.CageCodeIn
				LEFT JOIN  #RtnAgentProfileCommSetDefaultCommRate capdCommRate ON  capdCommRate.RollTypeGroup = @pRollTypeGroup 
				           AND capdCommRate.LocationGrp = @pLocationGrp
						   AND capdCommRate.CageCodeIn = cc.CageCodeIn 
						   --AND capdCommRate.AgentCodeIn = capcs.AgentCodeIn
	
	 

	 --Return
	 SELECT *  FROM #RtnDataSet_SUNAgentProfileCommSetList

	 IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_SUNAgentProfileCommSetList;
	 IF OBJECT_ID('tempdb..#RtnAgentProfileCommSetDefaultCommRate') IS NOT NULL
			DROP TABLE #RtnAgentProfileCommSetDefaultCommRate;

END
GO
