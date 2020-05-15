SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSettingDtlByRID]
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
			RowID                          BIGINT, 
			PreferenceCd                   VARCHAR(50), 
			ParentCd                       VARCHAR(50), 
			PreferenceLevel                INT,
			Dislike                        TINYINT, 
			IsTextInput                    TINYINT,
			AcceptMultiple                 TINYINT,
			IsOthers                       TINYINT,
			CName                          NVARCHAR(100),
			EName                          VARCHAR(100),
			SeqNo                          INT,
			RecStatus                      CHAR(1),
			CrtTimestamp                   DATETIME2(7),
			UpdDT                          DATETIME2(7),
			UpdBy                          BIGINT,
			CrtBy                          BIGINT,
			UpdCName                       NVARCHAR(30),
			PreferenceDeptRID              BIGINT,
			IsView                         CHAR(1),
			DeptCode                       VARCHAR(30),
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
		ps.RowID,
		ps.PreferenceCd,
		ps.ParentCd,
		ps.PreferenceLevel,
		ps.Dislike,
		ps.IsTextInput,
		ps.AcceptMultiple,
		ps.IsOthers,
		ps.CName,
		ps.EName,
		ps.SeqNo,
		ps.RecStatus,
		ps.CrtTimestamp,
		ps.UpdDT,
		ps.CrtBy,
		ps.UpdBy,
		ISNULL(mu.wCName,'') AS UpdCName,
		ps.IsOption
	
	FROM dbo.PreferenceSetting ps
	LEFT JOIN RollsMary.dbo.mUsr mu ON ps.UpdBy = mu.RowID
	WHERE
	ps.RowID = @sPreferenceSettingRID
	AND ps.RecStatus ='A'

END
GO
