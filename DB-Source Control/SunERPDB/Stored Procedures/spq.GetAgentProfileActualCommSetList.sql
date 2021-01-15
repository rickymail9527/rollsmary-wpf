SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE  PROCEDURE [spq].[GetAgentProfileActualCommSetList]
(
/*
    版面:OP#30231 取得真實佣金設定, 
	    UseAdvanced = 'N'時, 下一級CommRate&HavePoint用上一級的預設
		UseAdvanced = 'Y'時, 本級CommRate = 0
    2019-06-28 create sp
	2019-06-29 Fix bug &  整理Code
	2019-07-02 第4層UseAdvanced只會爲N
	2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD ***s***

   exec [spq].[GetAgentProfileActualCommSetList]  '1000010180', 'I','2019','07'
   exec [spq].[GetAgentProfileActualCommSetList]'1000010180', 'D','2019','07'
   exec [spq].[GetAgentProfileActualCommSetList]'1000010181', 'I','2019','07'
*/
  @pAgentCodeIn VARCHAR(14),
  @pProfileTranType  VARCHAR(5), --D/I  D預設, 即下線戶口條件設定  I: 自己,即下線獨立戶口設定 
  @pCageYear VARCHAR(4),
  @pCageMonth VARCHAR(2) 
)
AS
BEGIN
	 SET NOCOUNT ON;	
	 /*
	 --dbml

	 SELECT *  FROM 
	 return;
	 
	*/
	  DECLARE @sNow DATETIME = GETDATE();

	  ------Create Table/ Commom Table Data--------------
      BEGIN
		 --Return的主Record
		 /*
		 BaseLevel 層級Join時
		 1.第1層 BaseLevel=1
		 2.第2層 BaseLevel=2 AND RollTypeGroup
		 3.第3層 BaseLevel=3 AND RollTypeGroup AND LocationGrp
		 4.第4層 BaseLevel=4 AND RollTypeGroup AND LocationGrp AND 
		 */
		  CREATE TABLE #RtnDataSet_AgentProfileActualCommSetList
			   (   RowNum INT IDENTITY(1,1),
		         RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(5), CageYear VARCHAR(4), CageMonth VARCHAR(2), 
				 BaseLevel INT, --第1層 BaseLevel=1
				 RollTypeGroup VARCHAR(10), --第2層 BaseLevel=2 AND RollTypeGroup
				 LocationGrp VARCHAR(15), --第3層 AND RollTypeGroup
				 CompNo INT, CageCodeIn VARCHAR(14), --第4層 AND CageCodeIn
				 CurrCode VARCHAR(3), 
				 UseAdvanced VARCHAR(1), CommRate NUMERIC, HavePoint VARCHAR(1), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), RecordState VARCHAR(1));    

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
							FROM dbo.fnSplit((--2019-08-06 00:35:53  韓國, 澳洲DEFAULT HKD
										SELECT ',' + CASE WHEN mc.wLocationGrp IN('aust01','aust02','kor01') THEN 'HKD' ELSE  wCurrCodeAvailable END
										FROM RollsMary.dbo.mCompany mc WITH(NoLock)
										WHERE mc.wCompNo = @sCompNo
										GROUP BY wLocationGrp,wCurrCodeAvailable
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
		;WITH  cteAgentProfileCommSet AS ( ---第一層 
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
                    apcs.HavePoint,
                    apcs.RecStatus,
                    apcs.UpdBy,
                    apcs.UpdDT
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType AND apcs.BaseLevel = 1 AND 
					apcs.CageYear = @pCageYear AND apcs.CageMonth = @pCageMonth AND apcs.RecStatus = 'A'
		)
		INSERT INTO #RtnDataSet_AgentProfileActualCommSetList
			  (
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
			  SELECT  RowID =  ISNULL(capcs.RowID,0),
			       capcs.CrtTimestamp,
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  BaseLevel = isnull(capcs.BaseLevel,1),
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  LocationGrp = ISNULL(capcs.LocationGrp,'all'),
				  CompNo = ISNULL(capcs.CompNo,0),
				  CageCodeIn = ISNULL(capcs.CageCodeIn,''),
				  CageYear = ISNULL(capcs.CageYear,@pCageYear),
				  CageMonth = ISNULL(capcs.CageMonth,@pCageMonth),
				  CurrCode = ISNULL(capcs.CurrCode,''),
				  RollTypeGroup = rtg.RollTypeGroup,
				  CommRate =  ISNULL(capcs.CommRate,0),
				  HavePoint = ISNULL(capcs.HavePoint,'N'),
				  RecStatus = ISNULL(capcs.RecStatus,'A'),
				  UpdBy = ISNULL(capcs.UpdBy,0),
				  capcs.UpdDT
				FROM #sRollTypeGroupList rtg 
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.RollTypeGroup = rtg.RollTypeGroup

	
	 END
	   --------END  BaseLevel = 1 第一層 股本CAPTITAL/現金CASH/簽碼IOU-----------------------

	   ---------BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------
	   BEGIN
	   	;WITH  cteAgentProfileCommSet AS ( 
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
                    apcs.HavePoint,
                    apcs.RecStatus,
                    apcs.UpdBy,
                    apcs.UpdDT
			  FROM dbo.AgentProfileCommSet apcs WITH(NoLock)
			  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 2 AND 
					apcs.CageYear = @pCageYear AND apcs.CageMonth = @pCageMonth AND apcs.RecStatus = 'A'
		)
		INSERT INTO #RtnDataSet_AgentProfileActualCommSetList
			  (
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
			  SELECT RowID =  ISNULL(capcs.RowID,0),
			       capcs.CrtTimestamp,
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  BaseLevel = isnull(capcs.BaseLevel,2),
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  LocationGrp = ISNULL(capcs.LocationGrp,clg.wLocationGrp),
				  CompNo = ISNULL(capcs.CompNo,0),
				  CageCodeIn = ISNULL(capcs.CageCodeIn,''),
				  CageYear = ISNULL(capcs.CageYear,@pCageYear),
				  CageMonth = ISNULL(capcs.CageMonth,@pCageMonth),
				  CurrCode = ISNULL(capcs.CurrCode,''),
				  RollTypeGroup = rtg.RollTypeGroup,
				  CommRate =  ISNULL(capcs.CommRate,0),
				  HavePoint = ISNULL(capcs.HavePoint,'N'),
				  RecStatus = ISNULL(capcs.RecStatus,'A'),
				  UpdBy = ISNULL(capcs.UpdBy,0),
				  capcs.UpdDT
			  --SELECT   ISNULL(capcs.RowID,0),
				 -- AgentCodeIn = @pAgentCodeIn,
				 -- ProfileTranType = @pProfileTranType,
				 -- iSNULL(capcs.CageYear,@sCageYearNext),
				 -- ISNULL(capcs.CageMonth,@sCageMonthNext),
				 -- BaseLevel = 2,
				 -- RecTitle = clg.wTitle,
				 -- ISNULL(capcs.RollTypeGroup,rtg.RollTypeGroup),
				 -- UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				 -- ISNULL(capcs.LocationGrp,clg.wLocationGrp),
				 -- LocationGrpName = clg.wTitle,
				 -- ISNULL(capcs.CompNo,0),
				 -- ISNULL(capcs.CageCodeIn,''),
				 -- CageCName = '',
				 -- ISNULL(capcs.CurrCode,''),
				 -- CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
				 -- CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
				 -- ISNULL(capcs.HavePoint,'N')
				FROM #LocationGrpList clg  
				LEFT JOIN #sRollTypeGroupList rtg on 1 = 1
				LEFT JOIN cteAgentProfileCommSet capcs ON capcs.LocationGrp = clg.wLocationGrp AND rtg.RollTypeGroup = capcs.RollTypeGroup

	   END
	   ---------END BaseLevel = 2 第二層 澳門/菲律賓/韓國等地區 ------------------


	   ---------BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------
	   BEGIN
	   		;WITH cteAgentProfileCommSet AS ( 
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
                    apcs.HavePoint,
                    apcs.RecStatus,
                    apcs.UpdBy,
                    apcs.UpdDT
				  FROM  dbo.AgentProfileCommSet apcs WITH(NoLock)
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType   AND apcs.BaseLevel = 3 AND 
						apcs.CageYear = @pCageYear AND apcs.CageMonth = @pCageMonth  AND apcs.RecStatus = 'A'
			)
			INSERT INTO #RtnDataSet_AgentProfileActualCommSetList
			 (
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
			  SELECT RowID =  ISNULL(capcs.RowID,0),
			       capcs.CrtTimestamp,
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  BaseLevel = isnull(capcs.BaseLevel,3),
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  LocationGrp = ISNULL(capcs.LocationGrp,clg.wLocationGrp),
				  CompNo = ISNULL(capcs.CompNo,cc.CompNo),
				  CageCodeIn = ISNULL(capcs.CageCodeIn,cc.CageCodeIn),
				  CageYear = ISNULL(capcs.CageYear,@pCageYear),
				  CageMonth = ISNULL(capcs.CageMonth,@pCageMonth),
				  CurrCode = ISNULL(capcs.CurrCode,''),
				  RollTypeGroup = rtg.RollTypeGroup,
				  CommRate =  ISNULL(capcs.CommRate,0),
				  HavePoint = ISNULL(capcs.HavePoint,'N'),
				  RecStatus = ISNULL(capcs.RecStatus,'A'),
				  UpdBy = ISNULL(capcs.UpdBy,0),
				  capcs.UpdDT
			
				  --SELECT   ISNULL(capcs.RowID,0),
					 -- AgentCodeIn = @pAgentCodeIn,
					 -- ProfileTranType = @pProfileTranType,
					 -- ISNULL(capcs.CageYear,@sCageYearNext),
					 -- ISNULL(capcs.CageMonth,@sCageMonthNext),
					 -- BaseLevel = 3,
					 -- RecTitle = cc.CageCName,
					 -- ISNULL(capcs.RollTypeGroup,rtg.RollTypeGroup),
					 -- UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
					 -- ISNULL(capcs.LocationGrp,clg.wLocationGrp),
					 -- LocationGrpName = clg.wTitle,
					 -- ISNULL(capcs.CompNo,cc.CompNo),
					 -- ISNULL(capcs.CageCodeIn,cc.CageCodeIn),
					 -- CageCName = cc.CageCName,
					 -- ISNULL(capcs.CurrCode,''),
					 -- CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
					 -- CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
					 -- ISNULL(capcs.HavePoint,'N')
					FROM #sCageList cc 
					INNER JOIN #LocationGrpList as clg ON cc.wLocationGrp = clg.wLocationGrp
					LEFT JOIN #sRollTypeGroupList rtg ON 1 =1
					LEFT JOIN cteAgentProfileCommSet capcs ON capcs.CageCodeIn = cc.CageCodeIn AND clg.wLocationGrp = capcs.LocationGrp AND rtg.RollTypeGroup = capcs.RollTypeGroup

		END

	
	   ---------END BaseLevel = 3 第三層 晨麗/COD/卡卡灣等公司 ------------------

	   ---------BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------
	   BEGIN

	 	;WITH cteAgentProfileCommSet AS ( 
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
                   apcs.HavePoint,
                   apcs.RecStatus,
                   apcs.UpdBy,
                   apcs.UpdDT
				  FROM  dbo.AgentProfileCommSet apcs
				  WHERE  apcs.AgentCodeIn = @pAgentCodeIn  AND apcs.ProfileTranType = @pProfileTranType  AND apcs.BaseLevel = 4 AND 
						apcs.CageYear = @pCageYear AND apcs.CageMonth = @pCageMonth  AND apcs.RecStatus = 'A'
			)
			INSERT INTO #RtnDataSet_AgentProfileActualCommSetList
				 (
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
			  SELECT RowID =  ISNULL(capcs.RowID,0),
			       capcs.CrtTimestamp,
				  AgentCodeIn = @pAgentCodeIn,
				  ProfileTranType = @pProfileTranType,
				  BaseLevel = isnull(capcs.BaseLevel,4),
				  UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
				  LocationGrp = ISNULL(capcs.LocationGrp,prelvlApcs.LocationGrp),
				  CompNo = ISNULL(capcs.CompNo,prelvlApcs.CompNo),
				  CageCodeIn = ISNULL(capcs.CageCodeIn,prelvlApcs.CageCodeIn),
				  CageYear = ISNULL(capcs.CageYear,@pCageYear),
				  CageMonth = ISNULL(capcs.CageMonth,@pCageMonth),
				  CurrCode = ISNULL(capcs.CurrCode,curr.CurrCode),
				  RollTypeGroup = ISNULL(capcs.RollTypeGroup,prelvlApcs.RollTypeGroup),
				  CommRate =  ISNULL(capcs.CommRate,0),
				  HavePoint = ISNULL(capcs.HavePoint,'N'),
				  RecStatus = ISNULL(capcs.RecStatus,'A'),
				  UpdBy = ISNULL(capcs.UpdBy,0),
				  capcs.UpdDT
				  --SELECT   ISNULL(capcs.RowID,0),
					 -- AgentCodeIn = @pAgentCodeIn,
					 -- ProfileTranType = @pProfileTranType,
					 -- ISNULL(capcs.CageYear,@sCageYearNext),
					 -- ISNULL(capcs.CageMonth,@sCageMonthNext),
					 -- BaseLevel = 4,
					 -- RecTitle =  ISNULL(capcs.CurrCode,curr.CurrCode),
					 -- ISNULL(capcs.RollTypeGroup,prelvlApcs.RollTypeGroup),
					 -- UseAdvanced = ISNULL(capcs.UseAdvanced,'N'),
					 -- ISNULL(capcs.LocationGrp,''),
					 -- LocationGrpName = NULL,
					 -- ISNULL(capcs.CompNo, prelvlApcs.CompNo),
					 -- ISNULL(capcs.CageCodeIn,prelvlApcs.CageCodeIn),
					 -- CageCName = NULL,
					 -- ISNULL(curr.CurrCode,''),
					 -- CommRateCurrMonth =  ISNULL(capcsCurr.CommRate,0),--本月
					 -- CommRateNextMonth = capcs.CommRate,--下個月, API佣金設定是設置下個月
					 -- ISNULL(capcs.HavePoint,'N')
					FROM #RtnDataSet_AgentProfileActualCommSetList  prelvlApcs 
					INNER JOIN #sCompCurrList curr ON    prelvlApcs.CompNo = curr.CompNo --AND curr.CurrCode = prelvlApcs.CurrCode
					LEFT JOIN cteAgentProfileCommSet capcs ON  capcs.CageCodeIn =  prelvlApcs.CageCodeIn AND prelvlApcs.ProfileTranType =  capcs.ProfileTranType  
					   AND prelvlApcs.LocationGrp = capcs.LocationGrp AND prelvlApcs.RollTypeGroup = capcs.RollTypeGroup AND capcs.CageYear = prelvlApcs.CageYear 
					   AND capcs.CageYear = prelvlApcs.CageYear AND capcs.CurrCode = curr.CurrCode
					WHERE prelvlApcs.BaseLevel = 3


			

	   END

	   ---------END BaseLevel = 4 第四層 HKD/CNY/AUD等貨幣 ------------------



	  -- UseAdvanced = 'N'時, 下一級CommRate&HavePoint用上一級的預設
	   ---Update BaseLevel = 1

	   UPDATE ds
		 SET ds.CommRate = upLvl.CommRate,
		      ds.HavePoint = 'N',
		      ds.UseAdvanced = upLvl.UseAdvanced				
		  FROM #RtnDataSet_AgentProfileActualCommSetList ds
		     INNER JOIN  #RtnDataSet_AgentProfileActualCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType  
							 AND  ds.CageYear = upLvl.CageYear AND ds.CageMonth = upLvl.CageMonth
							 AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 1 AND  ds.BaseLevel > upLvl.BaseLevel
							 AND upLvl.UseAdvanced = 'N'

		---Update BaseLevel = 2
	   UPDATE ds
		 SET ds.CommRate = upLvl.CommRate,
		     ds.HavePoint = upLvl.HavePoint,
			 ds.UseAdvanced = upLvl.UseAdvanced			
		  FROM #RtnDataSet_AgentProfileActualCommSetList ds
		     INNER JOIN  #RtnDataSet_AgentProfileActualCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType AND 
							ds.LocationGrp = upLvl.LocationGrp AND ds.CageYear = upLvl.CageYear AND 
							ds.CageMonth = upLvl.CageMonth AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 2 
							AND  ds.BaseLevel > upLvl.BaseLevel  AND upLvl.UseAdvanced = 'N'

		---Update BaseLevel = 3
	   UPDATE ds
		 SET ds.CommRate = upLvl.CommRate,
		     ds.HavePoint = upLvl.HavePoint,
			 ds.UseAdvanced = upLvl.UseAdvanced			
		  FROM #RtnDataSet_AgentProfileActualCommSetList ds
		     INNER JOIN  #RtnDataSet_AgentProfileActualCommSetList upLvl ON ds.AgentCodeIn = upLvl.AgentCodeIn AND ds.ProfileTranType = upLvl.ProfileTranType AND 
							 ds.LocationGrp = upLvl.LocationGrp AND ds.CageCodeIn = upLvl.CageCodeIn  AND ds.CageYear = upLvl.CageYear AND 
							ds.CageMonth = upLvl.CageMonth AND ds.RollTypeGroup = upLvl.RollTypeGroup AND upLvl.BaseLevel = 3 
							AND  ds.BaseLevel > upLvl.BaseLevel  AND upLvl.UseAdvanced = 'N'

	  --UseAdvanced = 'Y'時, 本級CommRate = 0
	  UPDATE ds
	     SET  CommRate = 0
		FROM #RtnDataSet_AgentProfileActualCommSetList ds
		WHERE ds.BaseLevel IN(1,2,3) AND ds.UseAdvanced = 'Y'

      --第4層時, UseAdvanced只會爲'N'
	   UPDATE ds
	     SET  UseAdvanced = 'N'
		FROM #RtnDataSet_AgentProfileActualCommSetList ds
		WHERE ds.BaseLevel = 4 AND ds.UseAdvanced = 'Y'

	 --Return
	 SELECT apcs.RowNum,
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
            apcs.UpdBy,
            apcs.UpdDT  FROM #RtnDataSet_AgentProfileActualCommSetList apcs

	 IF OBJECT_ID('tempdb..#RtnDataSet_AgentProfileActualCommSetList') IS NOT NULL
			DROP TABLE #RtnDataSet_AgentProfileActualCommSetList;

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
