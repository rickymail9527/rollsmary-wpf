


CREATE PROCEDURE [CRMspq].[GetTeamList]
    (
      @pTeamName NVARCHAR(30) ,
      @pDeptRID BIGINT ,
      @pDeptCode VARCHAR(20) ,
      @pCountryName NVARCHAR(100) ,
      @pLineGrp VARCHAR(1)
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


    -- Insert statements for procedure here
        SELECT  t.RowId ,
                t.wCName ,
                t.wName ,
                t.wCountryCode ,
                c.wCName AS wCountryCName ,
                c.wEName AS wCountryEName ,
                t.wStatus ,
                t.wDeptRID AS wDept ,
                ( SELECT    md.wCName
                  FROM      dbo.mDepartment md
                  WHERE     md.RowID = t.wDeptRID
                            AND md.wActive = 'A'
                ) AS wDeptCName ,
                ( SELECT    md.wEName
                  FROM      dbo.mDepartment md
                  WHERE     md.RowID = t.wDeptRID
                            AND md.wActive = 'A'
                ) AS wDeptName ,
                ( SELECT    md.wCode
                  FROM      dbo.mDepartment md
                  WHERE     md.RowID = t.wDeptRID
                            AND md.wActive = 'A'
                ) AS wDeptCode ,
                t.wCreateDt ,
                ( ( SELECT  md.wCName
                    FROM    dbo.mDepartment md
                    WHERE   md.RowID = t.wDeptRID
                            AND md.wActive = 'A'
                  ) + ' - ' + t.wCName ) AS wDeptTeamCName
        FROM    dbo.mTeam t
                LEFT JOIN dbo.mCountry c ON c.wCountryCode = t.wCountryCode
        WHERE   ( t.wCName like '%'+ISNULL(@pTeamName,'')+'%'
                  OR  t.wName like '%'+ISNULL(@pTeamName,'')+'%'
                )
                AND ( @pCountryName IS NULL
                      OR @pCountryName = ''
                      OR c.wCName = @pCountryName
                      OR c.wEName = @pCountryName
                    )
                AND ( @pLineGrp IS NULL
                      OR t.RowId IN (
                      SELECT DISTINCT
                                mt.RowId
                      FROM      dbo.mTeam mt
                                LEFT JOIN dbo.eTeamMembers etm ON mt.RowId = etm.wTeamRID
                                                              AND etm.wStatus = 'A'
                                LEFT JOIN dbo.mUsr mu ON etm.wUsrRID = mu.RowID
                                                         AND mu.wStatus = 'ACTIVE'
                      WHERE     mu.wLineGrp = @pLineGrp )
                      OR t.RowId NOT IN ( SELECT DISTINCT
                                                    etm2.wTeamRID
                                          FROM      dbo.eTeamMembers etm2
                                          WHERE     etm2.wStatus = 'A' )
                      OR t.RowId = 0
                    )
                AND ( @pDeptRID IS NULL
                      OR @pDeptRID = 0
                      OR @pDeptRID = t.wDeptRID
                    );

    END;