SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRoleFunctionList_ByRoleCd](
	@pRoleCd	AS VARCHAR(15),   
	@pTitle		AS VARCHAR(100)
)AS
	SET NOCOUNT ON;

/*

EXEC spq.GetRptRoleFunctionList_ByRoleCd @pRoleCd = 'CAGEMAG', -- varchar(15)
                                         @pTitle = 'CAGEMAG'   -- varchar(100)

EXEC spq.GetRptRoleFunctionList_ByRoleCd @pRoleCd = 'ADMINISTRATOR', -- varchar(15)
                                         @pTitle = 'ADMINISTRATOR 01'   -- varchar(100)

*/



		/*For DBML*/
	----------------------------------------------------------------------------------

	 --   DECLARE @sRoleFunctionList TABLE
  --          (
  --      wParentCd VARCHAR(40),
		--wFunctionCd VARCHAR(40),
		--[VIEW] VARCHAR (1),
		--[MENU] VARCHAR (1), 
		--[SEARCH] VARCHAR (1),  
		--[INSERT] VARCHAR (1),  
		--[UPDATE] VARCHAR (1),
		--[DELETE]VARCHAR (1), 
		--[PRINT] VARCHAR (1),
		--[EXPORT] VARCHAR (1)
  --          );
		--	SELECT * FROM @sRoleFunctionList

	----------------------------------------------------------------------------------
	Create table #sf
    (
		[wFunctionCd] varchar(40), 
		[wParentCd] varchar(40), 
		[wRoleStatus] varchar(1), 
		[wActionType] varchar(15), 
		[wSort] int,
    );
	

	Create table #tempResult
    (	
		RowId INT IDENTITY,
        wParentCd VARCHAR(40),
		wFunctionCd VARCHAR(40),
		[VIEW] VARCHAR (1),
		[MENU] VARCHAR (1), 
		[SEARCH] VARCHAR (1),  
		[INSERT] VARCHAR (1),  
		[UPDATE] VARCHAR (1),
		[DELETE]VARCHAR (1), 
		[PRINT] VARCHAR (1),
		[EXPORT] VARCHAR (1),
		wSort INT,
        wlevel int	
    );
	-- find all function related to RoleCd from mRoleFunction
	WITH rTemp AS (
	SELECT wFunctionCd,wActionType,MIN(wStatus) AS wStatus
		FROM mRoleFunction
		WHERE wRoleCd = @pRoleCd
		GROUP BY wFunctionCd, wActionType
	)
	
	-- join mFunction to get all rest function not show in mRoleFunction
	INSERT INTO #sf
	(	
	    wFunctionCd,
	    wParentCd,
	    wRoleStatus,
	    wActionType,
	    wSort
	)

	SELECT  
		f.wFunctionCd, 
		f.wParentCd, 
		CASE WHEN (ISNULL(r.wStatus,'T')) = 'A' THEN 'Y' ELSE 'N'END AS wRoleStatus,
		f.wActionType, 
		(SELECT MIN(wSort) From dbo.mFunction pf  WHERE pf.wParentCd = f.wParentCd AND pf.wFunctionCd = f.wFunctionCd) AS wSort
		FROM mFunction AS f LEFT JOIN	
			rTemp AS r ON f.wFunctionCd = r.wFunctionCd AND f.wActionType = r.wActionType 
		WHERE f.wStatus = 'A' 
		AND wParentCd <>''
	

	-- Pivot result 
	INSERT INTO #tempResult
	(	
		wParentCd,
		wFunctionCd,
		[VIEW],
		MENU,
		SEARCH,
		[INSERT],
		[UPDATE],
		[DELETE],
		[PRINT],
		EXPORT,
		wSort,
		wlevel
	)
			SELECT 
			wParentCd,
			wFunctionCd,
			ISNULL(pvt.[VIEW],'') AS 'VIEW',
			ISNULL(pvt.[MENU],'') AS 'MENU',  
			ISNULL(pvt.[SEARCH],'') AS 'SEARCH',  
			ISNULL(pvt.[INSERT],'') AS 'INSERT',  
			ISNULL(pvt.[UPDATE],'') AS 'UPDATE',  
			ISNULL(pvt.[DELETE],'') AS 'DELETE',
			ISNULL(pvt.[PRINT],'') AS 'PRINT',
			ISNULL(pvt.[EXPORT],'') AS 'EXPORT',
			ROW_NUMBER()OVER(PARTITION BY wParentCd ORDER BY wSort) AS wSort ,
			wlevel
		 FROM 
			(SELECT  s.wParentCd, s.wfunctionCd, s.wRoleStatus, s.wActionType , s.wSort ,wlevel = 99 FROM #sf s )  AS so 
			PIVOT (Max (so.wRoleStatus) FOR so.wActionType IN ([VIEW], [MENU], [SEARCH],[INSERT],[UPDATE],[DELETE], [PRINT],[EXPORT])) AS pvt;


-- create level 
		BEGIN
			UPDATE tr
			SET tr.wlevel = 1
			FROM #tempResult tr 
			WHERE tr.wParentCd = 'ROOT' 
					
			DECLARE
			  @slevel	INT = 1
		  						
			WHILE  
			 ((select count (1) FROM #tempResult mf where mf.wParentCd IN (SELECT tr.wFunctionCd FROM #tempResult tr WHERE wlevel= @sLevel )) <> 0) 
				
			BEGIN
				UPDATE mf 
				SET	mf.wlevel = @sLevel + 1
				FROM #tempResult mf 
				WHERE mf.wParentCd IN (SELECT tr.wFunctionCd FROM #tempResult tr WHERE wlevel= @sLevel )
				
				SET @sLevel = @sLevel + 1
			END
		END

		DELETE FROM #tempResult WHERE wlevel ='99'

		UPDATE #tempResult set
		wSort = wSort * 1000 WHERE wParentCd = 'ROOT'



-- create table with Root sort  
		Create table #sRootSort (
		[wParentCd] VARCHAR(40), 
		[wFunctionCd] VARCHAR(40), 
		wSort INT
		)

		INSERT #sRootSort
		(
			wParentCd,
			wFunctionCd,
			wSort
		)
	
		SELECT tr. wParentCd,tr.wfunctionCd, tr.wSort FROM #tempResult tr WHERE tr.wParentCd = 'ROOT'  
		
		--SELECT '#sRootSort',* FROM #sRootSort
	

-- create table for sorting level 1 and 2
		CREATE table #tempResult2
		(	
		RowId INT ,
        wParentCd VARCHAR(40),
		wFunctionCd VARCHAR(40),
		[VIEW] VARCHAR (1),
		[MENU] VARCHAR (1), 
		[SEARCH] VARCHAR (1),  
		[INSERT] VARCHAR (1),  
		[UPDATE] VARCHAR (1),
		[DELETE]VARCHAR (1), 
		[PRINT] VARCHAR (1),
		[EXPORT] VARCHAR (1),
		wSort INT,
        wlevel int	,
		newSort int
		);
		
		INSERT INTO #tempResult2
		(
		    RowId,
		    wParentCd,
		    wFunctionCd,
		    [VIEW],
		    MENU,
		    SEARCH,
		    [INSERT],
		    [UPDATE],
		    [DELETE],
		    [PRINT],
		    EXPORT,
		    wSort,
		    wlevel,
		    newSort
		)

		SELECT 		    
			trc.RowId,
		    trc.wParentCd,
		    trc.wFunctionCd,
		    trc.[VIEW],
		    trc.MENU,
		    trc.SEARCH,
		    trc.[INSERT],
		    trc.[UPDATE],
		    trc.[DELETE],
		    trc.[PRINT],
		    trc.EXPORT,
		    trc.wSort,
		    trc.wlevel,
		    IIF(trc.wParentCd = 'ROOT',trc.wsort, trc.wSort+srs.wSort) AS newSort FROM #tempResult trc LEFT JOIN #sRootSort srs ON srs.wFunctionCd = trc.wParentCd ORDER BY newSort, trc.wlevel


--sort the rest from level 3 
		DECLARE
			  @slevel2 INT = 3
			  				
		WHILE  
			 ((select COUNT(1) FROM #tempResult2 mf where mf.newSort is null) > 0)
			BEGIN
					UPDATE mf SET 
					mf.newSort = mfp.newSort
					FROM #tempResult2 mf  INNER JOIN #tempResult2 mfp ON mf.wParentCd = mfp.wFunctionCd AND mfp.wlevel = @slevel2 -1
					WHERE mf.wlevel = @slevel2 
				SET @slevel2 = @slevel2 + 1
			END


--final result
		SELECT 
		tr2.wParentCd,
		tr2.wFunctionCd,
		tr2.[VIEW],tr2.MENU,tr2.SEARCH,tr2.[INSERT],tr2.[UPDATE],tr2.[DELETE],tr2.[PRINT],tr2.EXPORT 
		--tr2.wSort,tr2.wlevel,tr2.newSort
		FROM #tempResult2 tr2  
		ORDER BY tr2.newSort, tr2.wlevel,tr2.wSort
		
	IF OBJECT_ID('tempdb..#sf') IS NOT NULL
		DROP TABLE #sf;
	IF OBJECT_ID('tempdb..#tempResult') IS NOT NULL
		DROP TABLE #tempResult;
	IF OBJECT_ID('tempdb..#sRootSort') IS NOT NULL
		DROP TABLE 	#sRootSort;
	IF OBJECT_ID('tempdb..#tempSort') IS NOT NULL
		DROP TABLE 	#tempSort;
	IF OBJECT_ID('tempdb..#tempResult2') IS NOT NULL
		DROP TABLE #tempResult2;


--GOR
GO
