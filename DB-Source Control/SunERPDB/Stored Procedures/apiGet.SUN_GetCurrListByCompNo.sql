SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [apiGet].[SUN_GetCurrListByCompNo](
/*
18.9 SUN_GetCurrListByCompNo

EXEC [apiGet].[SUN_GetCurrListByCompNo] 0;
EXEC [apiGet].[SUN_GetCurrListByCompNo] 10;
*/
	 @pCompNo int   --CompNo = 0時, 返回所有
)
AS 
BEGIN
/*
		DECLARE @sResult TABLE (
					CompNo				INT NOT NULL,
					wCompCName			VARCHAR(30) NOT NULL,
					CurrCode			VARCHAR(3)  NOT NULL,
					CurrCName           VARCHAR(20)  NULL
				)
				SELECT * FROM @sResult sr RETURN
*/
		-- Cage List 晨麗/COD/卡卡灣等所有地區公司
		;WITH cteCageList AS (	
			SELECT cg.wCompNo AS CompNo,cg.wCageCodeIn AS CageCodeIn,cg.wCName AS CageCName,mc.wLocationGrp 
			    FROM RollsMary.dbo.mCage  cg with(NoLock)
				INNER JOIN RollsMary.dbo.mCompany mc with(NoLock) ON cg.wCompNo = mc.wCompNo 
			    WHERE mc.wStatus = 'A' AND cg.wStatus = 'A'   AND wNotForRolling = 0 AND (ISNULL(@pCompNo,0) = 0 OR mc.wCompNo = @pCompNo)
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

		  SELECT cu.CompNo,c.wCName AS wCompCName,cu.CurrCode,curr.wCName AS CurrCName
			FROM #sCompCurrList cu
			 LEFT JOIN	RollsMary.dbo.mCurrency curr ON cu.CurrCode = curr.wCurrCode 
			 left join RollsMary.dbo.mCompany  c on cu.CompNo = c.wCompNo

  IF OBJECT_ID('tempdb..#sCageList')  IS NOT NULL
	  DROP TABLE #sCageList

  IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
	 DROP TABLE #sCompList;

  IF OBJECT_ID('tempdb..#LocationGrpList') IS NOT NULL
	DROP TABLE #LocationGrpList;

END
GO
