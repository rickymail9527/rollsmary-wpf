SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingParentListByRID]
(
	@pPreferenceSettingRID		BIGINT
)
AS
BEGIN
	DECLARE
		@sPreferenceSettingRID		BIGINT = @pPreferenceSettingRID,
	    @sParentCd                  VARCHAR(50);
	   /*
	
		DECLARE @sResult TABLE (
			ParentPreferenceSettingRID     BIGINT,
			ParentPreferenceCd             VARCHAR(50),
			ParentPreferenceLevel          INT,
			ParentEName                    VARCHAR(100),
			ParentCName                    NVARCHAR(100)
		)
	--*/
	SET @sParentCd = (SELECT ParentCd FROM dbo.PreferenceSetting WHERE RowID = @sPreferenceSettingRID);

	;WITH cteParentRID AS 
	(SELECT CAST(item AS BIGINT) AS RowID 
	 FROM dbo.fnSplit(@sParentCd, '_')
     ),
    cteParentName AS 
	(SELECT ps.PreferenceCd,ps.PreferenceLevel,ps.EName,ps.CName,ps.RowID, @sPreferenceSettingRID AS DownLvlRID
	 FROM dbo.PreferenceSetting ps
	 INNER JOIN cteParentRID cpr ON cpr.RowID = ps.RowID
	)


	SELECT 
		ISNULL(cpn.RowID,0) AS ParentPreferenceSettingRID,
		ISNULL(cpn.PreferenceCd,'') AS ParentPreferenceCd,
		ISNULL(cpn.PreferenceLevel,0) AS ParentPreferenceLevel,
		ISNULL(cpn.EName,'') AS ParentEName,
		ISNULL(cpn.CName,'') AS ParentCName
	FROM dbo.PreferenceSetting ps
	inner JOIN cteParentName cpn ON cpn.DownLvlRID = ps.RowID

	WHERE
	ps.RowID = @sPreferenceSettingRID
	AND ps.RecStatus ='A'

END
GO
