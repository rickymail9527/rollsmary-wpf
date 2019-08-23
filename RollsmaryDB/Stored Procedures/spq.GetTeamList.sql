SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamList]
    (
	 @pTeamName NVARCHAR(30),
	 @pDeptRID BIGINT,
	 @pDeptCode VARCHAR(20),
	 @pLineGrp NVARCHAR(10),
	 @pStatus VARCHAR(1) = 'A'
    )
AS

/*
	exec [spq].[GetTeamList] 'Team A',null,'',''
	select * from mTeam
*/
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	   SET NOCOUNT ON;

		--dbml
        DECLARE @RtnResult TABLE
        (
			[RowID] bigint, 
			[wName] nvarchar(40), 
			[wStatus] char(1), 
			[wDept] bigint, 
			[wDeptCName] nvarchar(50), 
			[wDeptName] nvarchar(100), 
			[wDeptCode] varchar(30), 
			[wCreateDt] datetime2(7), 
			[wDeptTeamCName] nvarchar(93), 
			[wGroupID] nvarchar(50), 
			[wSunPeopleID] varchar(50), 
			[wLocation] varchar(50), 
			[wExcludeMDKPI] char(1), 
			[wKPIDevelopmentRateType] varchar(10), 
			[wIncludeCreditRatioTarget] char(1), 
			[wUpdBy] bigint, 
			[wUpdDt] datetime2(7)
        );

        --SELECT * FROM    @RtnResult;
        --RETURN;


    -- Insert statements for procedure here
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wTeamRID, wStatus, wYearMth, wUsrRID FROM dbo.eTeamMembers AS etm WITH (nolock) WHERE etm.wYearMth = ''
	)
	   SELECT
		  t.RowID,
		  t.wName,
		  t.wStatus,
		  t.wDeptRID AS wDept,
		  md2.wCName AS wDeptCName,
		  md2.wEName AS wDeptName,
		  md2.wCode AS wDeptCode,
		  t.wCreateDt,
		  ( md2.wCName + ' - ' + t.wName ) AS wDeptTeamCName,
          t.wGroupID,
		  t.wSunPeopleID,
		  t.wLocation,
		  t.wExcludeMDKPI,
		  t.wKPIDevelopmentRateType,
		  t.wIncludeCreditRatioTarget,
		  t.wUpdBy,
		  t.wUpdDt
	   FROM
		  dbo.mTeam t
		  LEFT JOIN dbo.mDepartment AS md2 
		  ON t.wDeptRID = md2.RowID 
		  AND md2.wActive = 'A'
		  AND t.wYearMth = ''
	   WHERE
			t.wYearMth = '' AND 
		  (
		    t.wName LIKE '%' + ISNULL(@pTeamName, '') + '%'
		  ) AND
		  (
		    ISNULL(@pLineGrp, '') = '' OR
		    t.RowID IN ( SELECT DISTINCT
					   mt.RowID
					  FROM
					   dbo.mTeam mt
					   LEFT JOIN cteAllTeamMembers etm 
						   ON mt.RowID = etm.wTeamRID 
						   AND etm.wStatus = 'A'
						   AND etm.wYearMth = ''
					   LEFT JOIN dbo.mUsr mu 
						   ON etm.wUsrRID = mu.RowID 
						   AND mu.wStatus = 'ACTIVE'
					  WHERE
					   mu.wLineGrp = @pLineGrp 
					   AND mt.wYearMth = '') OR
		    t.RowId NOT IN ( SELECT DISTINCT
						  etm2.wTeamRID						 FROM
						  cteAllTeamMembers etm2
						 WHERE
						  etm2.wStatus = 'A' 
						  AND etm2.wYearMth = '') OR
		    t.RowID = 0
		  ) AND
		  (
		    @pDeptRID IS NULL OR
		    @pDeptRID = 0 OR
		    @pDeptRID = t.wDeptRID
		  )
		  AND
		  (
		  @pStatus = '' OR
		  @pStatus = t.wStatus
		  )


    END;
GO
