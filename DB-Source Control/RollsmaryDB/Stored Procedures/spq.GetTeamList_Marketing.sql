SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamList_Marketing]
(
/*
		版面: 市場部->新代理跟進編輯
		Remark:
		[spq].[GetTeamList_Marketing] '','','MEMBER','','A'

		--2020-08-07 OP#39500, fix 查詢有 bug
*/	

	 @pTeamName NVARCHAR(30),
	 @pDeptRID BIGINT = 0,
	 @pDeptCode VARCHAR(20),
	 @pLineGrp NVARCHAR(10),
	 @pStatus VARCHAR(1) = 'A'
)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	   SET NOCOUNT ON;
	
		--dbml
     --   DECLARE @RtnResult TABLE
     --       (
     --         RowId BIGINT NOT NULL ,
     --         wCName NVARCHAR(30) NOT NULL ,
     --         wName NVARCHAR(40) NOT NULL ,
     --         wCountryCode CHAR(3) NOT NULL ,
     --         wStatus CHAR(1) NOT NULL ,
     --         wDept BIGINT NOT NULL ,
     --         wCreateDt DATETIME2(7) NOT NULL ,
     --         wDeptCName NVARCHAR(30) NOT NULL ,
     --         wDeptName NVARCHAR(40) NOT NULL ,
     --         wDeptCode NVARCHAR(20) NOT NULL ,
     --         wCountryCName NVARCHAR(30) NOT NULL ,
     --         wCountryEName NVARCHAR(40) NOT NULL,
			  --wDeptTeamCName NVARCHAR(83) NULL
     --       );

     --   SELECT  *
     --   FROM    @RtnResult;
     --   RETURN;
	 IF ISNULL(@pDeptRID,0) = 0 AND ISNULL(@pDeptCode,'') <> '' BEGIN
		SELECT TOP 1 @pDeptRID = RowID FROM dbo.mDepartment AS md WHERE md.wCode = @pDeptCode   --2020-08-07 fix bug
	 END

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
		  t.wSunPeopleID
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
		    @pLineGrp IS NULL OR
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
						  etm2.wTeamRID
						 FROM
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
