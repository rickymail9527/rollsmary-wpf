SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [util].[SearchSpRecentlyModified]
(
/*
   查詢最近修改的SP, 可以根據多個OP號, 或關鍵字查
   2019-12-13_11:46:09  ***simon***
*/
	@pSearchText NVARCHAR(500),--可以查看多個, 以','號分開
	@pBeginDate DATE  = NULL, --不傳時查所有
	@pOrderBy VARCHAR(10) = 'SpName' --ModifyDate/SpName

/* 

  exec  [util].[SearchSpRecentlyModified] 'OP#34846,OP#35589,OP#33389,OP#34369,OP#34700,OP#34871,OP#34955,OP#35043,OP#35095,OP#35099,OP#35135,OP#35175,OP#35231,OP#35317,OP#35483'
   , '2019-10-31','SpName'
  exec  [util].[SearchSpRecentlyModified] 'OP#34846,OP#35589,OP#33389,OP#34369', '2019-10-31','SPName'  
  exec  [util].[SearchSpRecentlyModified] 'OP#34846','2019-12-12','SPName'

 */
)
AS
BEGIN
	DECLARE @sNow DATE = GETDATE();

	CREATE TABLE #SpNameList (
	  DbName  NVARCHAR(20),
	  SchemaName VARCHAR(10),
	  SpName NVARCHAR(1000),
	  SpDefinition NVARCHAR(max),
	  CreateDate DATETIME2(7),
	  ModifyDate DATETIME2(7),
	  SpShortName NVARCHAR(500),
	  SpLikeText  NVARCHAR(100)
	)

	CREATE TABLE #SearhText (
		SearchTextValue NVARCHAR(100),
		Remark NVARCHAR(200) DEFAULT('')
	);
	INSERT INTO #SearhText(SearchTextValue)
	   SELECT value FROM STRING_SPLIT (@pSearchText , ',') 

	DELETE #SearhText WHERE TRIM(ISNULL(SearchTextValue,'')) = ''

	IF NOT EXISTS(SELECT 1 FROM #SearhText)
	BEGIN
		INSERT INTO #SearhText(SearchTextValue)
		VALUES(N'' -- SearchTextValue - nvarchar(100)
		    )
	END

	IF EXISTS(SELECT 1 FROM #SearhText AS st WHERE st.SearchTextValue LIKE 'OP#%')
	BEGIN
		  UPDATE  st
			SET st.Remark =  CONCAT(ol.OP,' [',ol.Version,'] ',ol.OPTitle)
			FROM SUNERP_Log.dbo.OPLog AS ol 
			INNER JOIN #SearhText AS st ON ol.OP = TRIM(st.SearchTextValue)
	END

	;WITH cteResult AS (
			SELECT DISTINCT DbName = 'RollsMary',SchemaName = sch.name,
				SpName= CONCAT('[RollsMary].[',sch.name,'].[',o.name,']'),m.definition,
			 o.create_date,o.modify_date,
			   o.name AS Object_Name,
			   o.type_desc	   
		  FROM  RollsMary.sys.sql_modules m
			   INNER JOIN
				RollsMary.sys.objects o
				 ON m.object_id = o.object_id
				LEFT JOIN  RollsMary.sys.schemas sch ON  sch.SCHEMA_ID = o.SCHEMA_ID
		 WHERE @pBeginDate IS NULL OR  o.modify_date >= @pBeginDate --AND m.definition Like '%OP#34846%' 
		--UNION ALL
		--SELECT DISTINCT DbName = 'RollsMary_Operate',SchemaName = sch.name,
		--		SpName= CONCAT('[RollsMary_Operate].[',sch.name,'].[',o.name,']'),m.definition,
		--	 o.create_date,o.modify_date,
		--	   o.name AS Object_Name,
		--	   o.type_desc	   
		--  FROM  RollsMary_Operate.sys.sql_modules m
		--	   INNER JOIN
		--		RollsMary_Operate.sys.objects o
		--		 ON m.object_id = o.object_id
		--		LEFT JOIN  RollsMary_Operate.sys.schemas sch ON  sch.SCHEMA_ID = o.SCHEMA_ID
		-- WHERE @pBeginDate IS NULL OR  o.modify_date >= @pBeginDate --AND m.definition Like '%OP#34846%' 
		UNION ALL
		 SELECT DISTINCT DbName = 'SUNERP',SchemaName = sch.name,
			SpName=  CONCAT('[SUNERP].[',sch.name,'].[',o.name,']'),m.definition,
		   o.create_date,o.modify_date,
			   o.name AS Object_Name,
			   o.type_desc	   
		  FROM  SUNERP.sys.sql_modules m
			   INNER JOIN
				SUNERP.sys.objects o
				 ON m.object_id = o.object_id
				LEFT JOIN  SUNERP.sys.schemas sch ON  sch.SCHEMA_ID = o.SCHEMA_ID
		 WHERE  @pBeginDate IS NULL OR  o.modify_date >=@pBeginDate --AND m.definition Like '%OP#34846%'
		UNION ALL
		 SELECT DISTINCT DbName = 'SUNERP_Log',SchemaName = sch.name,
			SpName=  CONCAT('[SUNERP_Log].[',sch.name,'].[',o.name,']'),m.definition,
		   o.create_date,o.modify_date,
			   o.name AS Object_Name,
			   o.type_desc	   
		  FROM  SUNERP_Log.sys.sql_modules m
			   INNER JOIN
				SUNERP_Log.sys.objects o
				 ON m.object_id = o.object_id
				LEFT JOIN  SUNERP_Log.sys.schemas sch ON  sch.SCHEMA_ID = o.SCHEMA_ID
		 WHERE  @pBeginDate IS NULL OR  o.modify_date >=@pBeginDate 
	)
	INSERT INTO #SpNameList(DbName,SchemaName,SpName, SpDefinition, CreateDate, ModifyDate, SpShortName, SpLikeText)
		 SELECT  r.DbName,SchemaName,r.SpName, r.definition,  r.create_date, r.modify_date, r.Object_Name,''
			FROM cteResult r


	; WITH cteResult AS (
		SELECT snl.CreateDate, snl.ModifyDate,snl.DbName,'SP' AS DbType,snl.SchemaName,snl.SpName,  snl.SpShortName,SearchTextValue = STRING_AGG(s.SearchTextValue,','), Remark = STRING_AGG(s.Remark,',')
		 FROM #SpNameList AS snl
		 INNER JOIN  #SearhText s ON  snl.SpDefinition LIKE '%'+ s.SearchTextValue +'%'
		 WHERE snl.SchemaName <> 'test' AND snl.SpShortName <> 'SearchSpRecentlyModified'
		 GROUP BY snl.CreateDate, snl.ModifyDate,snl.DbName,snl.SchemaName,snl.SpName,  snl.SpShortName
		UNION ALL
		SELECT  CreateDate = ta.create_date,
			ModifyDate = ta.modify_date,
			DbName = 'RollsMary',
			'Table' AS DbType,
			SchemaName = sch.name,
			SpName = CONCAT('[RollsMary].[',sch.name,'].[',ta.name,']'),
			SpShortName = ta.name,
			SearchTextValue = STRING_AGG(s.SearchTextValue,','),
			 Remark = STRING_AGG(s.Remark,',')
			 FROM RollsMary.sys.tables AS ta
			INNER JOIN  RollsMary.sys.extended_properties AS ep ON ta.Object_id = ep.major_id
			INNER JOIN  #SearhText s ON  CONVERT(NVARCHAR(300),ep.Value) LIKE '%'+ s.SearchTextValue +'%'
			LEFT JOIN  RollsMary.sys.schemas sch ON  sch.SCHEMA_ID = ta.SCHEMA_ID
			 GROUP BY ta.create_date, ta.modify_date,ta.name,sch.name
	   UNION ALL
		SELECT  CreateDate = ta.create_date,
			ModifyDate = ta.modify_date,
			DbName = 'SUNERP',
			'Table' AS DbType,
			SchemaName = sch.name,
			SpName = CONCAT('[SUNERP].[',sch.name,'].[',ta.name,']'),
			SpShortName = ta.name,
			SearchTextValue = STRING_AGG(s.SearchTextValue,','), Remark = STRING_AGG(s.Remark,',')
			 FROM SUNERP.sys.tables AS ta
			INNER JOIN  SUNERP.sys.extended_properties AS ep ON ta.Object_id = ep.major_id
			INNER JOIN  #SearhText s ON  CONVERT(NVARCHAR(300),ep.Value) LIKE '%'+ s.SearchTextValue +'%'
			LEFT JOIN  SUNERP.sys.schemas sch ON  sch.SCHEMA_ID = ta.SCHEMA_ID
	 GROUP BY ta.create_date, ta.modify_date,ta.name,sch.name
	   UNION ALL
		SELECT  CreateDate = ta.create_date,
			ModifyDate = ta.modify_date,
			DbName = 'SUNERP_Log',
			'Table' AS DbType,
				SchemaName = sch.name,
			SpName = CONCAT('[SUNERP_Log].[',sch.name,'].[',ta.name,']'),
			SpShortName = ta.name,
			SearchTextValue = STRING_AGG(s.SearchTextValue,','), Remark = STRING_AGG(s.Remark,',')
			 FROM SUNERP_Log.sys.tables AS ta
			INNER JOIN  SUNERP_Log.sys.extended_properties AS ep ON ta.Object_id = ep.major_id
			INNER JOIN  #SearhText s ON  CONVERT(NVARCHAR(300),ep.Value) LIKE '%'+ s.SearchTextValue +'%'
			LEFT JOIN  SUNERP_Log.sys.schemas sch ON  sch.SCHEMA_ID = ta.SCHEMA_ID
		 GROUP BY ta.create_date, ta.modify_date,ta.name,sch.name
		)
	 SELECT * 
	 INTO #sSpResult
	 FROM cteResult r

	 IF @pOrderBy = 'SpName'
	 BEGIN
		 SELECT * FROM #sSpResult r WHERE  r.SchemaName <> 'data'
		 ORDER BY DbType,SpName;

		 IF EXISTS(SELECT 1 FROM #sSpResult r WHERE r.SchemaName = 'data')
		 BEGIN
			SELECT 'Data' AS ToLiveData,* FROM #sSpResult r WHERE  r.SchemaName = 'data'
			ORDER BY SpName;
		 END

	 END
	 ELSE	
	 BEGIN
		 SELECT * FROM #sSpResult r WHERE   r.SchemaName <> 'data'
		 ORDER BY ModifyDate;

		  IF EXISTS(SELECT 1 FROM #sSpResult r WHERE r.SchemaName = 'data')
		 BEGIN
			SELECT 'Data' AS ToLiveData,* FROM #sSpResult r WHERE  r.SchemaName = 'data'
			ORDER BY ModifyDate;
		 END
	 END


	IF EXISTS(SELECT 1 FROM #SearhText AS st WHERE st.SearchTextValue LIKE 'OP#%')
	BEGIN
		SELECT  ol.OP AS OP_Task,ol.CrtTimestamp, ol.OPTitle, ol.Version, ol.ReadyLiveDate, ol.IsStartDev, ol.IsDone, ol.IsUAT AS Is_UAT, ol.IsLive, ol.Branch,  ol.Remark,ol.OPDesc
		INTO #sOpLog
			FROM SUNERP_Log.dbo.OPLog AS ol 
			INNER JOIN #SearhText AS st ON ol.OP = TRIM(st.SearchTextValue)

		IF EXISTS(SELECT 1 FROM #sOpLog)
		BEGIN
			SELECT * FROM #sOpLog;
		END
	END

	 IF OBJECT_ID('tempdb..#SpNameList') IS NOT NULL
		DROP TABLE #SpNameList;
	  IF OBJECT_ID('tempdb..#SearhText') IS NOT NULL
		DROP TABLE #SearhText;
	  IF OBJECT_ID('tempdb..#sOpLog') IS NOT NULL
		DROP TABLE #sOpLog;
	IF OBJECT_ID('tempdb..#sSpResult') IS NOT NULL
		DROP TABLE #sSpResult;
END
GO
