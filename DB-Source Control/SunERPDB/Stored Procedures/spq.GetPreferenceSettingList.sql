SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingList]
(
	@pName		    NVARCHAR(100),
	--@pRecStatus     CHAR(1) = 'N', -- N - All 
	@pPageSize		INT = 999,
	@pPageNum		INT = 1

)
AS
BEGIN
	DECLARE
		@sName		        NVARCHAR(100) = @pName,
		@sPageSize		    INT = @pPageSize,
		@sPageNum 		    INT = @pPageNum;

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
		CName NVARCHAR(2000),
		EName VARCHAR(2000)
	)

	;WITH cteCombineName AS (
	   
    SELECT ps.RowID,ps.EName AS EName,ps.CName AS CName FROM dbo.PreferenceSetting ps
	WHERE ps.PreferenceLevel = 1
	UNION ALL
	SELECT ps.RowID,(ps2.EName+' > '+ps.EName) AS EName,(ps2.CName+' > '+ps.CName) AS CName FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
	WHERE ps.PreferenceLevel = 2
	UNION ALL
    SELECT ps.RowID,(ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd
	WHERE ps.PreferenceLevel = 3
	UNION ALL 
	SELECT ps.RowID,(ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd
	INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd
	WHERE ps.PreferenceLevel = 4 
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


  ;With cteResult AS (
	SELECT 
		ps.RowID,
		ps.PreferenceCd,
		ps.ParentCd,
		ps.PreferenceLevel,
	    ps.Dislike,
		ps.IsTextInput,
		ps.AcceptMultiple,
		ps.IsOthers,
		cnn.CName,
		cnn.EName,
		ps.SeqNo,
		ps.RecStatus,
		ps.CrtTimestamp,
		ps.UpdDT,
		ps.CrtBy,
		ps.UpdBy,
		ISNULL(mu.wCName,'') AS UpdCName,
		ISNULL(mu2.wCName,'') AS CrtCName
		--ISNULL(pd.RowID,0) AS PreferenceDeptRID,
		--ISNULL(pd.IsView,'') AS IsView,
		--ISNULL(ml.wCode,'') AS DeptCode
	FROM dbo.PreferenceSetting ps
	INNER JOIN #sPreferenceCombineName cnn ON  ps.RowID = cnn.RowID
	--left JOIN SUNERP.dbo.PreferenceDept pd ON ps.RowID = pd.PreferenceSettingRID AND pd.RecStatus = 'A'
	--LEFT JOIN RollsMary.dbo.mLookUp ml ON ml.wCode = pd.DeptCode AND ml.wType = 'PREFERENCE_DEPT'
	--left JOIN RollsMary.dbo.mDepartment mdt ON mdt.RowID = pd.DeptRID
	LEFT JOIN RollsMary.dbo.mUsr mu ON ps.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON ps.CrtBy = mu2.RowID
	WHERE
     (@sName = '' OR (@sName<>'' AND cnn.CName LIKE +'%' + @sName+'%'))
    AND 
	ps.RecStatus = 'A'
    ),
	cteResultCount AS (
	  SELECT Count(DISTINCT(cteResult.RowID)) AS TotalCount
	  FROM cteResult
	),ctePreferenceSetting AS 
	 (SELECT DISTINCT(cteResult.RowID) AS PreferenceSettingRID
		FROM cteResult,cteResultCount
		  ORDER BY cteResult.RowID 
          OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY
	 )

	 SELECT rtn.*,(SELECT TotalCount FROM cteResultCount) AS TotalCount  FROM 
	 cteResult rtn
	 INNER JOIN ctePreferenceSetting rtnSetting
	 ON rtn.RowID = rtnSetting.PreferenceSettingRID

	IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
	DROP TABLE #sPreferenceCombineName

END
GO
