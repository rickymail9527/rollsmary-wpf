SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceDownLvlListByRID]
(
	@pPreferenceSettingRID		  BIGINT
)
AS
BEGIN
	DECLARE
		@sPreferenceSettingRID		BIGINT = @pPreferenceSettingRID,
		@sPreferenceLevel		        INT = 0;
	  /*
	
		DECLARE @sResult TABLE (
			RowID                BIGINT, 
			PreferenceCd         VARCHAR(50), 
			ParentCd             VARCHAR(50), 
			PreferenceLevel      INT,
			CName                NVARCHAR(100),
			EName                VARCHAR(100)
		)
	--*/
	SET @sPreferenceLevel= (SELECT PreferenceLevel FROM dbo.PreferenceSetting WHERE RowID = @pPreferenceSettingRID);

	;WITH cteResult AS (
    SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps.RowID AS RowLv1,0 AS RowLv2,0 AS RowLv3,0 AS RowLv4 FROM dbo.PreferenceSetting ps
	WHERE ps.PreferenceLevel = 1 AND ps.RecStatus = 'A' 
	UNION ALL
	SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps2.RowID AS RowLv1,ps.RowID AS RowLv2,0 AS RowLv3,0 AS RowLv4 FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd  AND ps2.RecStatus='A'
	WHERE ps.PreferenceLevel = 2 AND ps.RecStatus = 'A'
	UNION ALL
    SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps3.RowID AS RowLv1,ps2.RowID AS RowLv2,ps.RowID AS RowLv3,0 AS RowLv4  FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd   AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd  AND ps3.RecStatus='A'
	WHERE ps.PreferenceLevel = 3 AND ps.RecStatus = 'A'
	UNION ALL 
	SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps4.RowID AS RowLv1,ps3.RowID AS RowLv2,ps2.RowID AS RowLv3,ps.RowID AS RowLv4 FROM dbo.PreferenceSetting ps
	INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd   AND ps2.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd AND ps3.RecStatus='A'
	INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd AND ps4.RecStatus='A'
	WHERE ps.PreferenceLevel = 4  AND ps.RecStatus = 'A'
	)

	SELECT 
		ps.RowID,
		ps.PreferenceCd,
		ps.ParentCd,
		ps.PreferenceLevel,
		ps.CName,
	    ps.EName,
		ps.PreferenceType
		
	FROM dbo.PreferenceSetting ps
	INNER JOIN cteResult rtn ON  ps.RowID = rtn.lvRowID
	WHERE ((rtn.RowLv1 = @pPreferenceSettingRID AND @sPreferenceLevel = 1)
	OR (rtn.RowLv2 = @pPreferenceSettingRID AND @sPreferenceLevel = 2)
	OR (rtn.RowLv3 = @pPreferenceSettingRID AND @sPreferenceLevel = 3)
	OR (rtn.RowLv4 = @pPreferenceSettingRID AND @sPreferenceLevel = 4))
	AND ps.RecStatus = 'A'
	AND ps.RowID <>  @pPreferenceSettingRID
	UNION ALL
	SELECT 
		ps.RowID,
		ps.PreferenceCd,
		ps.ParentCd,
		ps.PreferenceLevel,
		ps.CName,
	    ps.EName,
		ps.PreferenceType
		
	FROM dbo.PreferenceSetting ps
	WHERE @pPreferenceSettingRID = 0 AND ps.RecStatus = 'A'
END
GO
