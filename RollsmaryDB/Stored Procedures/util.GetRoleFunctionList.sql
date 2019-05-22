SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GetRoleFunctionList]
(	
	/*
		** Need to Import Data From Rollsmary.Share (Lang.resx) to Table mfunctionNaming
		-------------
		** sp into temp table
		CREATE TABLE #sResult
		(
			wRoleName NVARCHAR(50),
			wStep_Name NVARCHAR(200),
			wStep VARCHAR(100),
			wProject VARCHAR(15),
			wFunctionCd VARCHAR(40),
			wView CHAR(1),
			wMenu CHAR(1),
			wSearch CHAR(1),
			wInsert CHAR(1),
			wUpdate CHAR(1),
			wDelete CHAR(1),
			wPrint CHAR(1),
			wExport CHAR(1),
			wOtherFunction NVARCHAR(500)
		);
		INSERT INTO #sResult
			exec util.GetRoleFunctionList 'Administrator'
		select * from #sResult --where wMenu='A'
			Order by wProject, wStep
		drop table #sResult

		-------------
		Select * from mRole Where wRoleCd='Administrator'
		exec util.GetRoleFunctionList 'Administrator'
		exec util.GetRoleFunctionList ''
		exec util.GetRoleFunctionList '#GETFULL#'
	*/
	@pRoleCd VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	/* For dbml
		CREATE TABLE #sResult
		(
			wRoleName NVARCHAR(50),
			wStep_Name NVARCHAR(200),
			wStep VARCHAR(100),
			wProject VARCHAR(15),
			wFunctionCd VARCHAR(40),
			wView CHAR(1),
			wMenu CHAR(1),
			wSearch CHAR(1),
			wInsert CHAR(1),
			wUpdate CHAR(1),
			wDelete CHAR(1),
			wPrint CHAR(1),
			wExport CHAR(1),
			wOtherFunction NVARCHAR(500)
		);
	*/

	CREATE TABLE #sFunctionName
	(
		wRowID BIGINT IDENTITY(1,1) NOT NULL,
		wFunctionCd NVARCHAR(150),
		wCName NVARCHAR(1000)
	);
	CREATE NONCLUSTERED INDEX IDX_FN1 ON #sFunctionName (wFunctionCd)

	CREATE TABLE #sRoleFunctionListMain
    (
		wRowID BIGINT IDENTITY(1,1) NOT NULL,
		wRoleName NVARCHAR(50),
		wRoleRid BIGINT,
		wRoleCd VARCHAR(15),
		wFunctionCd VARCHAR(40),
		wView CHAR(1),
		wMenu CHAR(1),
		wSearch CHAR(1),
		wInsert CHAR(1),
		wUpdate CHAR(1),
		wDelete CHAR(1),
		wPrint CHAR(1),
		wExport CHAR(1)
    );
	CREATE NONCLUSTERED INDEX IDX_RFMAIN1 ON #sRoleFunctionListMain (wRoleRid, wFunctionCd)
	
	CREATE TABLE #sRoleFunctionOtherGrp
	(
		wRoleRid BIGINT,
		wFunctionCd NVARCHAR(150),
		wOtherFunction NVARCHAR(500)
	);
	CREATE NONCLUSTERED INDEX IDX_FNGRP1 ON #sRoleFunctionOtherGrp (wRoleRid, wFunctionCd)

	CREATE TABLE #sRoleFunction
    (
		wRoleName NVARCHAR(50),
		wRoleRid BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wRoleCd VARCHAR(15),
		wFunctionCd VARCHAR(40),
		wActionType VARCHAR(15),
		wStatus CHAR(1),
		wCrtBy BIGINT,
		wCrtDt DATETIME2,
		wUpdBy BIGINT,
		wUpdDt DATETIME2
    );

	CREATE TABLE #sRoleFunctionOther
    (
		wRoleRid BIGINT,
		wFunctionCd VARCHAR(40),
		wActionType VARCHAR(15),
		wStatus CHAR(1),
		wActionTypeName NVARCHAR(1000)
    );

	DECLARE @sRoleRid BIGINT, @sGetFullList VARCHAR(1)
	SELECT @sRoleRid=RowID FROM mRole WHERE wRoleCd=@pRoleCd
	SET @sGetFullList = (CASE WHEN @pRoleCd ='#GETFULL#' THEN 'Y' ELSE 'N' END)
	---------------------------------------------------------------------------------------------------------------------
	-- check Naming Table
	IF (SELECT COUNT(*) FROM mfunctionNaming WHERE SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%[_]core%' AND wCode LIKE N'%[_]report%')) > 0 BEGIN
		SELECT 'Data Problem', * FROM mfunctionNaming WHERE SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%[_]core%' AND wCode LIKE N'%[_]report%')
		RAISERROR ('Data Problem (_core And _report 同時存在)', 16, 1);
		goto spExit
	END

	-- Insert Function Name List	
	;WITH cteFunctionName AS
	 (
		SELECT (CASE WHEN SUBSTRING(wCode, 1, 4)='type' AND (wCode LIKE N'%_core%' OR wCode LIKE N'%_report%') THEN
					REPLACE(REPLACE(REPLACE(SUBSTRING(wCode, 5,100),'_Core',''),'_ReportGrp',''),'_Report','')
				ELSE 
					--(CASE WHEN SUBSTRING(wCode, 1, 3)='txt' THEN SUBSTRING(wCode, 4,100) 
					--ELSE
					wCode 
					--END)
				END) AS wFunctionCd, 
				wCName
		FROM mfunctionNaming --WHERE wCode LIKE N'type%' AND (wCode LIKE N'%_Core%' OR wCode LIKE N'%_Report%')
	 )
	 INSERT INTO #sFunctionName
	         ( wFunctionCd, wCName )
	 SELECT f.wFunctionCd, -- wFunctionCd - nvarchar(150)
				f.wCName  -- wCName - nvarchar(100)
	      FROM cteFunctionName f	
	
	----------------------------------------
	IF (@sGetFullList = 'Y') BEGIN
		INSERT INTO #sRoleFunction
		SELECT 
			CAST('' as nvarchar(50)) AS wRoleName,
			CAST(null as bigint) AS wRoleRid,
			CAST(null as int) AS wCompNo,
			CAST(null as varchar(14)) AS wCageCodeIn,
			CAST('' as varchar(15)) AS wRoleCd,
			f.wFunctionCd AS wFunctionCd,
			f.wActionType AS wActionType,
			f.wStatus AS wStatus,
			CAST(null as bigint) AS wCrtBy,
			CAST(null as datetime2) AS wCrtDt,
			CAST(null as bigint) AS wUpdBy,
			CAST(null as datetime2) AS wUpdDt		
		FROM mFunction f
	END
	ELSE BEGIN
		INSERT INTO #sRoleFunction
		SELECT 
			r.wTitle AS wRoleName, rf.* 
		FROM dbo.mRoleFunction rf
			INNER JOIN dbo.mRole r ON r.RowID=rf.wRoleRid
		WHERE wStatus='A' AND (rf.wRoleRid=@sRoleRid OR @sRoleRid IS NULL)
	END
	----------------------------------------
	-- Insert Main Function Role List
	;WITH cteRoleFunctionMain AS 
	(
		--"VIEW", "MENU", "SEARCH", "INSERT", "UPDATE", "DELETE", "PRINT", "EXPORT"
		SELECT s1.wRoleName, s1.wRoleRid, s1.wRoleCd, s1.wFunctionCd, 
			max(isnull([View],'')) as wView, max(isnull([MENU],'')) as wMenu, max(isnull([SEARCH],'')) as wSearch,
			max(isnull([INSERT],'')) as wInsert, max(isnull([UPDATE],'')) as wUpdate, max(isnull([DELETE],'')) as wDelete,
			max(isnull([PRINT],'')) as wPrint, max(isnull([EXPORT],'')) as wExport
		 FROM 
			(SELECT *
				FROM #sRoleFunction
			) AS t
		 pivot (max(wStatus) for wActionType In ([VIEW], [MENU], [SEARCH], [INSERT], [UPDATE], [DELETE], [PRINT], [EXPORT])) as s1	 
		 GROUP BY s1.wRoleName, s1.wRoleRid, s1.wRoleCd, s1.wFunctionCd
	) 
	INSERT INTO #sRoleFunctionListMain
	        ( wRoleName ,
	          wRoleRid ,
	          wRoleCd ,
	          wFunctionCd ,
	          wView ,
	          wMenu ,
	          wSearch ,
	          wInsert ,
	          wUpdate ,
	          wDelete ,
	          wPrint ,
	          wExport
	        )
	SELECT c.wRoleName , -- wRoleName - nvarchar(50)
	          c.wRoleRid , -- wRoleRid - bigint
	          c.wRoleCd , -- wRoleCd - varchar(15)
	          c.wFunctionCd , -- wFunctionCd - varchar(40)
	          c.wView , -- wView - char(1)
	          c.wMenu , -- wMenu - char(1)
	          c.wSearch , -- wSearch - char(1)
	          c.wInsert , -- wInsert - char(1)
	          c.wUpdate , -- wUpdate - char(1)
	          c.wDelete , -- wDelete - char(1)
	          c.wPrint , -- wPrint - char(1)
	          c.wExport  -- wExport - char(1)
	      FROM cteRoleFunctionMain c

	----------------------------------------
	-- Insert Sub Function Role List
	--Not IN "VIEW", "MENU", "SEARCH", "INSERT", "UPDATE", "DELETE", "PRINT", "EXPORT"
	IF (@sGetFullList = 'Y') BEGIN
		INSERT INTO #sRoleFunctionOther
		SELECT
			CAST(null as bigint) AS wRoleRid,
			f.wFunctionCd AS wFunctionCd,
			f.wActionType AS wActionType,
			f.wStatus AS wStatus,
			fn.wCName AS wActionTypeName
		FROM dbo.mFunction f
			INNER JOIN #sFunctionName fn ON fn.wFunctionCd= 'action_' + f.wActionType + '_type'
		WHERE f.wActionType NOT IN ('VIEW', 'MENU', 'SEARCH', 'INSERT', 'UPDATE', 'DELETE', 'PRINT', 'EXPORT')		
	END
	ELSE BEGIN
		INSERT INTO #sRoleFunctionOther
		SELECT 
			rf.wRoleRid, rf.wFunctionCd, rf.wActionType, rf.wStatus, fn.wCName AS wActionTypeName
		FROM dbo.mRoleFunction rf
			INNER JOIN #sFunctionName fn ON fn.wFunctionCd= 'action_' + rf.wActionType + '_type'
		WHERE wStatus='A' AND rf.wActionType NOT IN ('VIEW', 'MENU', 'SEARCH', 'INSERT', 'UPDATE', 'DELETE', 'PRINT', 'EXPORT')
				AND (rf.wRoleRid=@sRoleRid OR @sRoleRid IS NULL)
	END

	;With cteRoleFunctionOtherGrp AS (
		SELECT c.wRoleRid, c.wFunctionCd,
			STUFF(( SELECT  DISTINCT ' + ' + '['+s.wActionTypeName +']'
					FROM    #sRoleFunctionOther s
					WHERE   s.wRoleRid=c.wRoleRid AND s.wFunctionCd=c.wFunctionCd
							AND s.wActionType In (SELECT DISTINCT wActionType FROM mFunction)
					FOR XML PATH('')
					), 1, 2, '') AS wOtherFunction
		from #sRoleFunctionOther c
		GROUP BY c.wRoleRid, c.wFunctionCd
	)
	INSERT INTO #sRoleFunctionOtherGrp
	        ( wRoleRid ,
	          wFunctionCd ,
	          wOtherFunction
	        )
	SELECT c.wRoleRid , -- wRoleRid - bigint
	          c.wFunctionCd , -- wFunctionCd - nvarchar(150)
	          c.wOtherFunction  -- wOtherFunction - nvarchar(500)
	      FROM cteRoleFunctionOtherGrp c

	---------------------------------------------------------------------------------------------------------------------	
	;WITH cteFunctionStart AS
	 (
		 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort,
				(CASE WHEN f.wNamespace LIKE 'CRM%' THEN 'CRM' ELSE 'RollsMary' END) as wProject
		 FROM dbo.mFunction f
			LEFT JOIN #sFunctionName fn ON fn.wFunctionCd=f.wFunctionCd
		 WHERE f.wStatus='A'
	 )	 
	 ,cteFunctionFinal AS
	 (
		 SELECT f.* 
		 FROM cteFunctionStart f
		 WHERE f.wFunctionName IS NOT NULL
		 UNION ALL
		 SELECT fn.wCName AS wFunctionName, f.wFunctionCd, f.wParentCd, f.wNamespace, f.wActionType, f.wStatus, f.wDllName, f.wSort, f.wProject
		 FROM cteFunctionStart f
			LEFT JOIN #sFunctionName fn ON fn.wFunctionCd= 'txt' + f.wFunctionCd
		 WHERE f.wFunctionName IS NULL
	 )
	 , cteFunction AS
	 (
		SELECT wFunctionName, wFunctionCd, wParentCd, wProject, MAX(wSort) AS wSort
		 FROM cteFunctionFinal
		 GROUP BY wFunctionName, wFunctionCd, wParentCd, wProject --, wSort
	 )
	 SELECT *
	 INTO #sFunction
	 FROM cteFunction

	 ---------------
	 ;With cteFunctionStep AS (
    		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName, m.wProject,
				CAST(dbo.fnFillZero(STR(ROW_NUMBER() OVER (ORDER BY m.wSort),5), 5) AS VARCHAR(MAX)) AS wStep,
				CAST(m.wFunctionName AS NVARCHAR(MAX)) AS wStep_Name
    		FROM #sFunction m
    		WHERE m.wParentCd='ROOT'
    		UNION ALL
    		SELECT m.wFunctionCd, m.wParentCd, m.wSort, m.wFunctionName, m.wProject,
				fs.wStep + '.' + dbo.fnFillZero(STR(ROW_NUMBER()  OVER (PARTITION BY m.wParentCd ORDER BY m.wParentCd, m.wFunctionCd),5),5),
				CAST((fs.wStep_Name + ' > ' + m.wFunctionName) AS NVARCHAR(MAX)) AS wStep_Name
    		FROM #sFunction m 
				INNER JOIN cteFunctionStep fs ON m.wParentCd = fs.wFunctionCd
	)	
	SELECT rf.wRoleName, fs.wStep_Name, fs.wStep, fs.wProject, rf.wFunctionCd, rf.wView, rf.wMenu, rf.wSearch, rf.wInsert, rf.wUpdate, rf.wDelete, rf.wPrint, rf.wExport, 
			ISNULL(fg.wOtherFunction,'') AS wOtherFunction
		FROM #sRoleFunctionListMain rf
		LEFT JOIN cteFunctionStep fs ON fs.wFunctionCd=rf.wFunctionCd
		LEFT JOIN #sRoleFunctionOtherGrp fg ON fg.wRoleRid=rf.wRoleRid AND fg.wFunctionCd=rf.wFunctionCd
		WHERE fs.wStep_Name IS NOT NULL	-- skip the step name  = ''
	ORDER BY rf.wRoleRid, fs.wStep 

	---------------------------------------------------------------------------------------------------------------------
spExit:
	IF OBJECT_ID('tempdb..#sFunctionName') IS NOT NULL
		DROP TABLE #sFunctionName
	IF OBJECT_ID('tempdb..#sRoleFunctionListMain') IS NOT NULL
		DROP TABLE #sRoleFunctionListMain
	IF OBJECT_ID('tempdb..#sRoleFunctionOtherGrp') IS NOT NULL
		DROP TABLE #sRoleFunctionOtherGrp
	IF OBJECT_ID('tempdb..#sRoleFunction') IS NOT NULL
		DROP TABLE #sRoleFunction	
	IF OBJECT_ID('tempdb..#sRoleFunctionOther') IS NOT NULL
		DROP TABLE #sRoleFunctionOther
	IF OBJECT_ID('tempdb..#sFunction') IS NOT NULL
		DROP TABLE #sFunction	
END
GO
