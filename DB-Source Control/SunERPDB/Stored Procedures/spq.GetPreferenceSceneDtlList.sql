SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSceneDtlList]
(
	@pPreferenceSceneRID   BIGINT,
	@pPageSize		       INT = 999,
	@pPageNum		       INT = 1

)
AS
BEGIN
	DECLARE
		@sPreferenceSceneRID  BIGINT = @pPreferenceSceneRID,
		@sPageSize		      INT = @pPageSize,
		@sPageNum 		      INT = @pPageNum;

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
	WHERE ps.PreferenceLevel = 1 AND ps.RecStatus='A'
	UNION ALL
	SELECT ps.RowID,(ps2.EName+' > '+ps.EName) AS EName,(ps2.CName+' > '+ps.CName) AS CName FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
	WHERE ps.PreferenceLevel = 2 AND ps.RecStatus='A'
	UNION ALL
    SELECT ps.RowID,(ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
	WHERE ps.PreferenceLevel = 3 AND ps.RecStatus='A'
	UNION ALL 
	SELECT ps.RowID,(ps4.EName+' > '+ps3.EName+' > '+ps2.EName+' > '+ps.EName) AS EName,(ps4.CName+' > '+ps3.CName+' > '+ps2.CName+' > '+ps.CName) AS CName  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd AND ps4.RecStatus='A'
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


  ;With cteResult AS (
	SELECT 
		psd.RowID,
		psd.PreferenceSceneRID,
		psd.PreferenceSettingRID,
		psd.ShowType,
		psd.PageNo,
		psd.PageType,
		psd.IsShow,
		psd.IsReadOnly,
		psd.IsMust,
		psd.IsSingle,
		psd.RecSeq,
		psd.RecStatus,
		psd.UpdBy,
		psd.UpdDT,
		psd.CrtBy,
		psd.CrtTimestamp,
		ISNULL(mu.wCName,'') AS UpdCName,
		ISNULL(mu2.wCName,'') AS CrtCName,
		cnn.CName,
		ps.PreferenceType
	FROM dbo.PreferenceSceneDtl AS psd
	INNER JOIN #sPreferenceCombineName cnn ON  psd.PreferenceSettingRID = cnn.RowID
	INNER JOIN dbo.PreferenceSetting AS ps ON psd.PreferenceSettingRID = ps.RowID
	LEFT JOIN RollsMary.dbo.mUsr mu ON psd.UpdBy = mu.RowID
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON psd.CrtBy = mu2.RowID
	WHERE
     (psd.PreferenceSceneRID=@sPreferenceSceneRID)
    AND 
	psd.RecStatus = 'A'
	AND
    ps.RecStatus = 'A'
    ),
	cteResultCount AS (
	  SELECT Count(cteResult.RowID) AS TotalCount
	  FROM cteResult
	)
	 SELECT rtn.RowID,
            rtn.PreferenceSceneRID,
            rtn.PreferenceSettingRID,
            rtn.ShowType,
            rtn.PageNo,
            rtn.PageType,
            rtn.IsShow,
            rtn.IsReadOnly,
            rtn.IsMust,
            rtn.IsSingle,
            rtn.RecSeq,
            rtn.RecStatus,
            rtn.UpdBy,
            rtn.UpdDT,
            rtn.CrtBy,
            rtn.CrtTimestamp,
            rtn.UpdCName,
            rtn.CrtCName,
            rtn.CName,
            rtn.PreferenceType,
			(SELECT TotalCount FROM cteResultCount) AS TotalCount  FROM 
	 cteResult rtn
	 ORDER BY rtn.RowID 
     OFFSET @sPageSize * (@sPageNum - 1) ROWS
	 FETCH NEXT @sPageSize ROWS ONLY

	IF OBJECT_ID('tempdb..#sPreferenceCombineName') IS NOT NULL 
	DROP TABLE #sPreferenceCombineName

END
GO
