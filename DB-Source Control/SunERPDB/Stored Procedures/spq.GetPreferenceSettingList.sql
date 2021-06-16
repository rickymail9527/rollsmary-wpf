SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingList]
(
	 @pName		    NVARCHAR(100)='',
	@pPreferenceType VARCHAR(20) = 'CUSTOM', -- N - All 
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

)
AS
BEGIN
	DECLARE
		@sName		        NVARCHAR(100) = @pName,
		@sPageSize		    INT = @pPageSize,
		@sPageNum 		    INT = @pPageNum;

	IF @sPageNum=0
		SET @sPageNum=1
	IF @sPageSize=0
		SET @sPageSize=99999
	  /*	
		DECLARE @sResult TABLE (
			RowID                BIGINT, 
			PreferenceCd         VARCHAR(50), 
			ParentCd             VARCHAR(50), 
			PreferenceLevel      INT,
			Dislike              TINYINT, 
			IsTextInput          TINYINT,
			AcceptMultiple       TINYINT,
			IsOthers             TINYINT,
			CName                NVARCHAR(100),
			EName                VARCHAR(100),
			SeqNo                INT,
			RecStatus            CHAR(1),
			CrtTimestamp         DATETIME2(7),
			UpdDT                DATETIME2(7),
			UpdBy                BIGINT,
			CrtBy                BIGINT,
			UpdCName             NVARCHAR(30),
			CrtCName             NVARCHAR(30),
			PreferenceDeptRID    BIGINT,
			IsView               CHAR(1),
			DeptCode             VARCHAR(30)
		)
	--*/
    CREATE TABLE #sPreferenceCombineName(
	    RowID BIGINT,
		CName NVARCHAR(500),
		EName VARCHAR(500)
	)

	;WITH cteCombineName AS (
	   
    SELECT ps.RowID,ps.EName AS EName,ps.CName AS CName FROM dbo.PreferenceSetting ps
	WHERE ps.PreferenceLevel = 1  AND ps.RecStatus='A'
	UNION ALL
	SELECT ps.RowID,(ps2.EName+' > '+ps.EName) AS EName,(ps2.CName+' > '+ps.CName) AS CName FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd   AND ps2.RecStatus='A'
	WHERE ps.PreferenceLevel = 2  AND ps.RecStatus='A'
	UNION ALL
    SELECT ps.RowID,(ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd   AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd  AND ps3.RecStatus='A'
	WHERE ps.PreferenceLevel = 3  AND ps.RecStatus='A'
	UNION ALL 
	SELECT ps.RowID,(ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd   AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd  AND ps3.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd  AND ps4.RecStatus='A'
	WHERE ps.PreferenceLevel = 4  AND ps.RecStatus='A'
	)
	INSERT INTO #sPreferenceCombineName
	(
	    RowID,
	    CName,
	    EName
	)
	SELECT 
	ccn.RowID,
	ccn.CName,
	ccn.EName
	FROM cteCombineName ccn


  ;WITH ctePreferenceTypeTree AS (
		SELECT 1 AS level, ps.RowID AS PreferenceSettingRID,ps.PreferenceCd,ps.ParentCd,ps.PreferenceType  FROM dbo.PreferenceSetting ps 	
						WHERE ps.PreferenceLevel=1 AND ps.RecStatus='A' -- AND ps.RowID=4
						UNION ALL 
						SELECT s.level+1,a.RowID AS PreferenceSettingRID,a.PreferenceCd,a.ParentCd,CASE WHEN s.PreferenceType!='CUSTOM' THEN s.PreferenceType ELSE a.PreferenceType END AS PreferenceType
						FROM PreferenceSetting a
						INNER JOIN ctePreferenceTypeTree s ON a.ParentCd = s.PreferenceCd
						WHERE a.RecStatus='A'
	
	), cteResult AS (
	SELECT 
		ps.RowID,
		ps.PreferenceCd,
		ps.ParentCd,
		ps.PreferenceLevel,
		cnn.CName,
		cnn.EName,
		ps.SeqNo,
		ps.RecStatus,
		ps.CrtTimestamp,
		ps.UpdDT,
		ps.CrtBy,
		ps.UpdBy,
		ps.PreferenceType,
		ISNULL(mu.wCName,'') AS UpdCName,
		ISNULL(mu2.wCName,'') AS CrtCName,
		ps.IsOption
	FROM dbo.PreferenceSetting ps
	INNER JOIN #sPreferenceCombineName cnn ON  ps.RowID = cnn.RowID
	INNER JOIN ctePreferenceTypeTree cteptt ON cteptt.PreferenceSettingRID=ps.RowID  
	LEFT JOIN RollsMary.dbo.mUsr mu ON ps.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON ps.CrtBy = mu2.RowID
	WHERE
     (@sName = '' OR (@sName<>'' AND cnn.CName LIKE +'%' + @sName+'%'))
    AND 
	 (cteptt.PreferenceType=@pPreferenceType OR ISNULL(@pPreferenceType,'')='') and
	ps.RecStatus = 'A'
    ),
	cteResultCount AS (
	  SELECT Count(DISTINCT(cteResult.RowID)) AS TotalCount
	  FROM cteResult
	),
	ctePreferenceSceneCount AS (
	  SELECT COUNT(psd.PreferenceSceneRID) AS PreferenceSceneCount,psd.PreferenceSettingRID 
	  FROM dbo.PreferenceSceneDtl AS psd 
	  INNER JOIN dbo.PreferenceScene ps ON ps.RowID=psd.PreferenceSceneRID AND ps.RecStatus='A'	  
	  WHERE psd.RecStatus='A'
	  GROUP BY psd.PreferenceSettingRID
	)
	 SELECT 
	 rtn.RowID,
	 rtn.PreferenceCd,
	 rtn.ParentCd,
	 rtn.PreferenceLevel,
	 rtn.CName,
	 rtn.EName,
	 rtn.SeqNo,
	 rtn.RecStatus,
	 rtn.CrtTimestamp,
	 rtn.UpdDT,
	 rtn.CrtBy,
	 rtn.UpdBy,
	 rtn.PreferenceType,
	 rtn.UpdCName,
	 rtn.CrtCName,
	 rtn.IsOption,
	 (SELECT TotalCount FROM cteResultCount) AS TotalCount,
	 ISNULL(pfs.PreferenceSceneCount,0) AS PreferenceSceneCount 
	 FROM cteResult rtn
	 left JOIN ctePreferenceSceneCount pfs
	 ON rtn.RowID = pfs.PreferenceSettingRID	 
	 ORDER BY rtn.RowID 
     OFFSET @sPageSize * (@sPageNum - 1) ROWS
	 FETCH NEXT @sPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
	DROP TABLE #sPreferenceCombineName

END
GO
