SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentProfileCommSetList]
(
/*
	2019-06-28 有可能 [spq].[GetAgentProfileCommSetList] 會用回這個sp

    版面:個人化OP#30672, SUNERP->股東下線設定 ->下線戶口條件設定/下線獨立戶口設定 

   exec [test].[GetAgentProfileCommSetList]  '1000010180', 'I'
   exec [test].[GetAgentProfileCommSetList] '1000010180', 'D'
   exec [test].[GetAgentProfileCommSetList] '1000010181', 'I'
*/
  @pAgentCodeIn VARCHAR(14),
  @pProfileTranType  VARCHAR(5)  --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
)
AS
BEGIN
	 SET NOCOUNT ON;	
	 /*
	 --dbml
	 DECLARE @RtnDataSet_SUNAgentProfileCommSetList AS TABLE
	   (   RowNum INT IDENTITY(1,1),
	       RowID BIGINT, 
		   AgentCodeIn VARCHAR(14) , 
		   ProfileTranType VARCHAR(5) , --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
		   CageYear VARCHAR(4), --因爲設定的是下月,所以是下月的
		   CageMonth VARCHAR(4), --因爲設定的是下月,所以是下月的
		   BaseLevel INT, --1/2/3/4  1佣金基本設定 ,2澳門/菲律賓/韓國等地區,  3晨麗/COD/卡卡灣等公司, 4HKD/CNY/AUD等貨幣
		   RecTitle nvarchar(50), ---根據BaseLevel不同, 顯示不同的此記錄的中文名或標題.e.g.股本/現金/澳門/
		   RollTypeGroup VARCHAR(10), ---股本CAPTITAL/現金CASH/簽碼IOU
		   UseAdvanced VARCHAR(1) , --進階
		   LocationGrp VARCHAR(15) , ---地區Code
		   LocationGrpName NVARCHAR(50),--地區名稱e.g. 澳門/菲律賓/韓國
		   CompNo INT, --公司CompNo
		   CageCodeIn VARCHAR(14), 
		   CageCName  NVARCHAR(30),---公司名稱e.g.晨麗/COD/卡卡灣
		   CurrCode VARCHAR(3), --貨幣
		   CommRateCurrMonth NUMERIC,
		   CommRateNextMonth NUMERIC, 
		   HavePoint VARCHAR(1)
		); 
	 SELECT *  FROM @RtnDataSet_SUNAgentProfileCommSetList
	 return;
	 
	*/
	  DECLARE @sNow DATETIME = GETDATE();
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

	  ------Create Table/ Commom Table Data--------------
      BEGIN
		 --Return的主Record都是下個月的
		  CREATE TABLE #RtnDataSet_SUNAgentProfileCommSetList
			   (   RowNum INT IDENTITY(1,1),
			   RowID BIGINT, 
			   AgentCodeIn VARCHAR(14) , 
			   ProfileTranType VARCHAR(5) , --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
			   CageYear VARCHAR(4), --因爲設定的是下月,所以CageYear是下月的
			   CageMonth VARCHAR(4), --因爲設定的是下月,所以CageMonth是下月的
			   BaseLevel INT, --1/2/3/4  1佣金基本設定 ,2澳門/菲律賓/韓國等地區,  3晨麗/COD/卡卡灣等公司, 4HKD/CNY/AUD等貨幣
			   RecTitle nvarchar(50), ---根據BaseLevel不同, 顯示不同的此記錄的中文名或標題.e.g.股本/現金/澳門/
			   RollTypeGroup VARCHAR(10), ---股本CAPTITAL/現金CASH/簽碼IOU
			   UseAdvanced VARCHAR(1) , --進階
			   LocationGrp VARCHAR(15) , ---地區Code
			   LocationGrpName NVARCHAR(50),--地區名稱e.g. 澳門/菲律賓/韓國
			   CompNo INT, --公司CompNo
			   CageCodeIn VARCHAR(14), 
			   CageCName  NVARCHAR(30),---公司名稱e.g.晨麗/COD/卡卡灣
			   CurrCode VARCHAR(3), --貨幣
			   CommRateCurrMonth NUMERIC,
			   CommRateNextMonth NUMERIC, 
			   HavePoint VARCHAR(1)
			  );

		   ---股本CAPTITAL/現金CASH/簽碼IOU的Data
		 ;WITH cteRollTypeGroup AS
			(
				SELECT 'CAPTITAL' AS RollTypeGroup,N'股本' AS RecTitle
				UNION ALL
				SELECT 'CASH' AS RollTypeGroup, N'現金' AS RecTitle
				UNION ALL
				SELECT 'IOU' AS RollTypeGroup, N'簽碼' AS RecTitle
			)
			SELECT * INTO  #sRollTypeGroupList
				FROM cteRollTypeGroup;

		-- Cage List 晨麗/COD/卡卡灣等所有地區公司
		;WITH cteCageList AS (	
			SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,cg.wCName AS CageCName,mc.wLocationGrp 
			    FROM RollsMary.dbo.mCage  cg with(NoLock)
				INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
			    WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0
		 )
		 SELECT * INTO #sCageList
			FROM cteCageList;

		;WITH cteLocationGrpList AS
		(
			SELECT  mc.wLocation
                     ,wTitle = ISNULL(ml.wTitle, mc.wLocation)
                     ,wLocationGrp = ISNULL(mc.wLocationGrp, '')
                     ,ml.wSeqNo
              FROM [RollsMary].dbo.mCompany mc with(NoLock)
              LEFT JOIN [RollsMary].dbo.mLookUp ml with(NoLock)
                     ON mc.wLocation = ml.wCode
              WHERE ml.wType = 'COUNTRY'
                     AND ml.wActive = 'Y'
                     AND mc.wStatus = 'A'
              GROUP BY ml.wSeqNo
                     ,ml.wTitle
                     ,mc.wLocation
                     ,mc.wLocationGrp
		)
		SELECT *  INTO #LocationGrpList
			FROM cteLocationGrpList;


		 CREATE TABLE #sCompList  (
			 RowNum INT IDENTITY(1,1),
			 CompNo int
		 );

			 CREATE TABLE #sCompCurrList  (
			 RowNum INT IDENTITY(1,1),
			 CompNo int,
			 CurrCode varchar(3)
		 );

		 ;WITH cteCompList AS (
			SELECT CompNo
				FROM #sCageList
				GROUP BY CompNo
		 )
		 INSERT INTO #sCompList(CompNo)
		 SELECT CompNo FROM cteCompList
		 DECLARE @sLoopIndex INT = 0, @sCompCount int = 0,@sCompNo int;

		 SELECT @sCompCount = COUNT(1) FROM #sCompList
		 WHILE(@sLoopIndex < =@sCompCount)
		 BEGIN
			 SELECT @sCompNo = CompNo FROM #sCompList c where c.RowNum = @sLoopIndex
			 INSERT INTO #sCompCurrList(CompNo,CurrCode)
				SELECT @sCompNo,CurrCode = item
							FROM dbo.fnSplit((
										SELECT ',' + wCurrCodeAvailable
										FROM RollsMary.dbo.mCompany mc WITH(NoLock)
										WHERE mc.wCompNo = @sCompNo
										GROUP BY wCurrCodeAvailable
										FOR XML PATH('')
										), ',')
							WHERE item != ''
							GROUP BY item

			 SELECT @sLoopIndex =  @sLoopIndex + 1, @sCompNo = NULL
		  END


	  END
	  --------END Create Table/ Commom Table Data--------------------------
	  


	   ---------BaseLevel = 1 第一層 股本CAPTITAL/現金CASH/簽碼IOU ------------------
	   BEGIN
		;WITH  cteAgentProfileCommSet AS ( ---第一層 下個月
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
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.BaseLevel = 1 AND 
					apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.RecStatus = 'A'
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
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.BaseLevel = 1 AND 
					apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth AND apcs.RecStatus = 'A'
		)
		INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
			  (
				RowID,
				AgentCodeIn,
				ProfileTranType,
				CageYear,
				CageMonth,
				BaseLevel,
				RecTitle,
				RollTypeGroup,
				UseAdvanced,
				LocationGrp,
				LocationGrpName,
				CompNo,
				CageCodeIn,
				CageCName,
				CurrCode,
				CommRateCurrMonth,
				CommRateNextMonth,
				HavePoint
			  )
			  SELECT   ISNULL(capcs.RowID,0),
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  ISNULL(capcs.CageYear,@sCageYearNext),
				  ISNULL(capcs.CageMonth,@sCageMonthNext),
				  BaseLevel = isnull(capcs.BaseLevel,1),
				  rtg.RecTitle,
				   rtg.RollTypeGroup,
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  ISNULL(capcs.LocationGrp,'all'),
				  LocationGrpName = 'All',
				  ISNULL(capcs.CompNo,0),
				  ISNULL(capcs.CageCodeIn,''),
				  CageCName = '',
				  ISNULL(capcs.CurrCode,''),
				  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
				  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
				  capcs.HavePoint
				FROM #sRollTypeGroupList rtg 
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.RollTypeGroup = rtg.RollTypeGroup
				LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.RollTypeGroup =  rtg.RollTypeGroup
	
	 END
	   --------END  BaseLevel = 1 第一層 股本CAPTITAL/現金CASH/簽碼IOU-----------------------

	   ---------BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------
	   BEGIN
	   	;WITH  cteAgentProfileCommSet AS ( ---下個月, APP佣金設定設置的是下個月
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
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 2 AND 
					apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext AND apcs.RecStatus = 'A'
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
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 2 AND 
					apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth AND apcs.RecStatus = 'A'
		)
		INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
			  (
				 RowID,
				AgentCodeIn,
				ProfileTranType,
				CageYear,
				CageMonth,
				BaseLevel,
				RecTitle,
				RollTypeGroup,
				UseAdvanced,
				LocationGrp,
				LocationGrpName,
				CompNo,
				CageCodeIn,
				CageCName,
				CurrCode,
				CommRateCurrMonth,
				CommRateNextMonth,
				HavePoint
			  )
			  SELECT   ISNULL(capcs.RowID,0),
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  iSNULL(capcs.CageYear,@sCageYearNext),
				  ISNULL(capcs.CageMonth,@sCageMonthNext),
				  BaseLevel = 2,
				  RecTitle = clg.wTitle,
				  ISNULL(capcs.RollTypeGroup,rtg.RollTypeGroup),
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  ISNULL(capcs.LocationGrp,clg.wLocationGrp),
				  LocationGrpName = clg.wTitle,
				  ISNULL(capcs.CompNo,0),
				  ISNULL(capcs.CageCodeIn,''),
				  CageCName = '',
				  ISNULL(capcs.CurrCode,''),
				  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
				  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
				  ISNULL(capcs.HavePoint,'N')
				FROM #LocationGrpList clg  
				LEFT JOIN #sRollTypeGroupList rtg on 1 = 1
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.LocationGrp = clg.wLocationGrp
				LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.LocationGrp =   clg.wLocationGrp
	   END
	   ---------END BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------


	   ---------BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------
	   BEGIN
	   		;WITH cteAgentProfileCommSet AS ( ---下個月, APP佣金設定設置的是下個月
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
				  FROM  dbo.AgentProfileCommSet apcs WITH(NoLock)
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType   AND apcs.BaseLevel = 3 AND 
						apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext  AND apcs.RecStatus = 'A'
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
				  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND 
						apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth  AND apcs.RecStatus = 'A'
			)
			INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
				  (
					RowID,
					AgentCodeIn,
					ProfileTranType,
					CageYear,
					CageMonth,
					BaseLevel,
					RecTitle,
					RollTypeGroup,
					UseAdvanced,
					LocationGrp,
					LocationGrpName,
					CompNo,
					CageCodeIn,
					CageCName,
					CurrCode,
					CommRateCurrMonth,
					CommRateNextMonth,
					HavePoint
				  )
				  SELECT   ISNULL(capcs.RowID,0),
					  AgentCodeIn = @pAgentCodeIn,
					  ProfileTranType = @pProfileTranType,
					  ISNULL(capcs.CageYear,@sCageYearNext),
					  ISNULL(capcs.CageMonth,@sCageMonthNext),
					  BaseLevel = 3,
					  RecTitle = cc.CageCName,
					  ISNULL(capcs.RollTypeGroup,rtg.RollTypeGroup),
					  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
					  ISNULL(capcs.LocationGrp,clg.wLocationGrp),
					  LocationGrpName = clg.wTitle,
					  ISNULL(capcs.CompNo,cc.CompNo),
					  ISNULL(capcs.CageCodeIn,cc.CageCodeIn),
					  CageCName = cc.CageCName,
					  ISNULL(capcs.CurrCode,''),
					  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
					  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
					  ISNULL(capcs.HavePoint,'N')
					FROM #sCageList cc 
					INNER JOIN #LocationGrpList as clg ON cc.wLocationGrp = clg.wLocationGrp
					LEFT JOIN #sRollTypeGroupList rtg ON 1 =1
					LEFT JOIN cteAgentProfileCommSet capcs ON capcs.CageCodeIn = cc.CageCodeIn 
					LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.CageCodeIn = cc.CageCodeIn
		END
	   ---------END BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------

	   ---------BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------
	   BEGIN
			;WITH cteAgentProfileCommSet AS ( ---下個月, APP佣金設定設置的是下個月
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
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 4 AND 
						apcs.CageYear = @sCageYearNext AND apcs.CageMonth = @sCageMonthNext  AND apcs.RecStatus = 'A'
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
				  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 4 AND 
						apcs.CageYear = @sCageYearCurrMonth AND apcs.CageMonth = @sCageMonthCurrMonth  AND apcs.RecStatus = 'A'
			)
			INSERT INTO #RtnDataSet_SUNAgentProfileCommSetList
				  (
					  RowID,
						AgentCodeIn,
						ProfileTranType,
						CageYear,
						CageMonth,
						BaseLevel,
						RecTitle,
						RollTypeGroup,
						UseAdvanced,
						LocationGrp,
						LocationGrpName,
						CompNo,
						CageCodeIn,
						CageCName,
						CurrCode,
						CommRateCurrMonth,
						CommRateNextMonth,
						HavePoint
				  )
				  SELECT   ISNULL(capcs.RowID,0),
					  AgentCodeIn = @pAgentCodeIn,
					  ProfileTranType = @pProfileTranType,
					  ISNULL(capcs.CageYear,@sCageYearNext),
					  ISNULL(capcs.CageMonth,@sCageMonthNext),
					  BaseLevel = 4,
					  RecTitle =  ISNULL(capcs.CurrCode,curr.CurrCode),
					  ISNULL(capcs.RollTypeGroup,prelvlApcs.RollTypeGroup),
					  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
					  ISNULL(capcs.LocationGrp,''),
					  LocationGrpName = NULL,
					  ISNULL(capcs.CompNo, prelvlApcs.CompNo),
					  ISNULL(capcs.CageCodeIn,prelvlApcs.CageCodeIn),
					  CageCName = NULL,
					  ISNULL(curr.CurrCode,''),
					  CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
					  CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
					  ISNULL(capcs.HavePoint,'N')
					FROM #RtnDataSet_SUNAgentProfileCommSetList  prelvlApcs 
					INNER JOIN #sCompCurrList curr ON  prelvlApcs.BaseLevel = 3 AND prelvlApcs.CompNo = curr.CompNo
					LEFT JOIN cteAgentProfileCommSet capcs ON capcs.CurrCode = prelvlApcs.CurrCode AND capcs.CageCodeIn =  prelvlApcs.CageCodeIn 
					LEFT JOIN  cteAgentProfileCommSetCurrMonth capcsCurr ON capcsCurr.CurrCode = curr.CurrCode AND capcsCurr.CageCodeIn =  prelvlApcs.CageCodeIn 
	

	   END

	   ---------END BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------
	 --Return
	 SELECT apcs.RowNum,
            apcs.RowID,
            apcs.AgentCodeIn,
            apcs.ProfileTranType,
            apcs.CageYear,
            apcs.CageMonth,
            apcs.BaseLevel,
            apcs.RecTitle,
            apcs.RollTypeGroup,
            apcs.UseAdvanced,
            apcs.LocationGrp,
            apcs.LocationGrpName,
            apcs.CompNo,
            apcs.CageCodeIn,
            apcs.CageCName,
            apcs.CurrCode,
            apcs.CommRateCurrMonth,
            apcs.CommRateNextMonth,
            apcs.HavePoint  FROM #RtnDataSet_SUNAgentProfileCommSetList apcs

	SELECT apcs.BaseLevel, 
		   apcs.CageCName, 
		   apcs.LocationGrpName,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.RowNum,0)) AS CAPTITAL_rowNum,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.RowID,0)) AS CAPTITAL_rowID,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.UseAdvanced,'N')) AS CAPTITAL_useAdvanced,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.CommRateCurrMonth,0)) AS CAPTITAL_commRateCurrMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.CommRateNextMonth,0)) AS CAPTITAL_commRateNextMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'CAPTITAL',apcs.HavePoint,'N')) AS CAPTITAL_havePoint,

		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.RowNum,0)) AS CASH_rowNum,
		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.RowID,0)) AS CASH_rowID,
		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.UseAdvanced,'N')) AS CASH_useAdvanced,
		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.CommRateCurrMonth,0)) AS CASH_commRateCurrMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.CommRateNextMonth,0)) AS CASH_commRateNextMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'CASH',apcs.HavePoint,'N')) AS CASH_havePoint,

		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.RowNum,0)) AS CASH_rowNum,
		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.RowID,0)) AS CASH_rowID,
		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.UseAdvanced,'N')) AS CASH_useAdvanced,
		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.CommRateCurrMonth,0)) AS CASH_commRateCurrMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.CommRateNextMonth,0)) AS CASH_commRateNextMonth,
		   MAX(IIF(apcs.RollTypeGroup = 'IOU',apcs.HavePoint,'N')) AS CASH_havePoint
	FROM #RtnDataSet_SUNAgentProfileCommSetList apcs
	GROUP BY apcs.BaseLevel, apcs.CageCName, apcs.LocationGrpName

	 IF OBJECT_ID('tempdb..#RtnDataSet_SUNAgentProfileCommSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_SUNAgentProfileCommSetList;

	 IF OBJECT_ID('tempdb..#sRollTypeGroupList') IS NOT NULL
		  DROP TABLE  #sRollTypeGroupList;

	 IF OBJECT_ID('tempdb..#sCageList') IS NOT NULL
		 DROP TABLE #sCageList;

	 IF OBJECT_ID('tempdb..#LocationGrpList') IS NOT NULL
		DROP TABLE #LocationGrpList;

	 IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
			DROP TABLE #sCompList;

	 IF OBJECT_ID('tempdb..#sCompCurrList') IS NOT NULL
		  DROP TABLE #sCompCurrList;

	

END
GO
