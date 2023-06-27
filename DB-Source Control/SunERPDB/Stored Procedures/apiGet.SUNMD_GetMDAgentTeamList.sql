SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetMDAgentTeamList]
    (
	 @pTeamName NVARCHAR(30)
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
     /*  DECLARE @RtnResult TABLE
        (
			[TeamName] nvarchar(40), 
			[RecStatus] char(1), 
			[DeptCName] nvarchar(50), 
			[DeptCode] varchar(30), 
			[GroupID] nvarchar(50)
        );

        SELECT * FROM    @RtnResult;
        RETURN; */ 


    -- Insert statements for procedure here
	   SELECT
		  t.wName AS TeamName,
		  t.wStatus AS RecStatus,
		  md.wCName AS DeptCName,
		  md.wCode AS DeptCode,
          t.wGroupID AS GroupID
	   FROM
		  RollsMary.dbo.mTeam t
		  INNER JOIN RollsMary.dbo.mDepartment AS md
		  ON t.wDeptRID = md.RowID 
	   WHERE
			t.wYearMth = '' AND 
		  (
		    (@pTeamName<>'' AND t.wName LIKE '%' + ISNULL(@pTeamName, '') + '%') OR @pTeamName=''
		  ) 
		  AND md.wCode = 'DEVELOP'
		  AND md.wActive = 'A'
		  AND t.wStatus = 'A'

    END;
GO
