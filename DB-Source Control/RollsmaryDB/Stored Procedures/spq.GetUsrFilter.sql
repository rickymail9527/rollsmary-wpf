SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrFilter]
    (
	 @pName NVARCHAR(50) = '',
	 @pTeamRID BIGINT = 0,
	 @pDeptRID BIGINT = 0
    )
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	--SELECT *  FROM dbo.mDepartment md where RowID = 55
	--select * from musr where wcname like '%甘子杰%'
	--exec [spq].[GetUsrFilter] N'',10000000010001
	--exec [spq].[GetUsrFilter] N'甘子杰',0,0

	--dbml
        --DECLARE @RtnResult TABLE
        --    (
        --      wUsrRID BIGINT ,
        --      wCName NVARCHAR(30) ,
        --      wName NVARCHAR(40) ,
        --      wUsrId VARCHAR(15) ,
        --      wSMSOption CHAR(1) ,
        --      wSMSTel VARCHAR(200) ,
        --      wPrivateTel VARCHAR(200) ,
        --      wDept VARCHAR(15)
        --    );

        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;


	
		;WITH cteAllTeamMembers AS (
			SELECT etm.RowID, etm.wUsrRID, etm.wTeamRID, etm.wYearMth, etm.wStatus FROM dbo.eTeamMembers AS etm WITH (nolock)
			UNION ALL
			SELECT vtm.RowID, vtm.wUsrRID, vtm.wTeamRID, vtm.wYearMth, vtm.wStatus FROM arch.vwTeamMembers AS vtm WITH (nolock)
		)
	   SELECT
		  u.RowID AS wUsrRID,
		  ISNULL(u.wName, '') AS wName,
		  ISNULL(u.wCName, '') AS wCName,
		  u.wUsrId,
		  u.wDept AS wDept
	   FROM
		  dbo.mUsr u
	   WHERE
		  u.wStatus = 'ACTIVE' AND
		  ( ISNULL(@pTeamRID,0) = 0 OR u.RowID IN ( SELECT
						  etm.wUsrRID
					    FROM
						  cteAllTeamMembers etm
					    WHERE
						  etm.wTeamRID = @pTeamRID AND
						  etm.wStatus = 'A' AND 
						  etm.wYearMth = ''
						  ) )
		AND
		( ISNULL(@pDeptRID,0) = 0 OR u.wDept IN ( SELECT
					   md.wCode
					FROM
					   dbo.mDepartment md
					WHERE
					   md.RowID = @pDeptRID AND
					   md.wActive = 'A' ))
			AND
           ( ISNULL(@pName, '') = '' OR
		    u.wCName LIKE '%' + @pName + '%' OR
		    u.wName LIKE '%' + @pName + '%' )
			
			;

	
	
    END;

GO
