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
		--ISNULL(pd.RowID,0) AS PreferenceDeptRID,
		--ISNULL(pd.IsView,'') AS IsView,
		--ISNULL(ml.wCode,'') AS DeptCode--,
		--ISNULL(cpn.RowID,0) AS ParentPreferenceSettingRID,
		--ISNULL(cpn.PreferenceCd,'') AS ParentPreferenceCd,
		--ISNULL(cpn.PreferenceLevel,0) AS ParentPreferenceLevel,
		--ISNULL(cpn.EName,'') AS ParentEName,
		--ISNULL(cpn.CName,'') AS ParentCName
	FROM dbo.PreferenceSetting ps
    --left JOIN SUNERP.dbo.PreferenceDept pd ON ps.RowID = pd.PreferenceSettingRID AND pd.RecStatus = 'A'
	--LEFT JOIN RollsMary.dbo.mLookUp ml ON ml.wCode = pd.DeptCode AND ml.wType = 'PREFERENCE_DEPT'
	--left JOIN RollsMary.dbo.mDepartment mdt ON mdt.RowID = pd.DeptRID
	LEFT JOIN RollsMary.dbo.mUsr mu ON ps.UpdBy = mu.RowID
	--left JOIN cteParentName cpn ON cpn.DownLvlRID = ps.RowID

	WHERE
	ps.RowID = @sPreferenceSettingRID
	AND ps.RecStatus ='A'

END
GO
