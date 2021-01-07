SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetKPIRoleCommSet](
	@pRowID BIGINT = 0,
	@pYearMth VARCHAR(6) = NULL,
	@pRole VARCHAR(30) = NULL,
	@pGroupID VARCHAR(15) = NULL,
	@pTeamRid BIGINT = 0
)
AS
BEGIN
	/*
		exec [spq].[GetKPIRoleCommSet] 
		select * from eReturnMCommSet WHERE wKPIType = 'RollComm_MD'
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		   c.RowID ,
           c.wYearMth ,
           c.wRole ,
           c.wCommRate ,
           c.wStatus ,
           c.wUpdBy ,
           c.wUpdDt ,
           c.wGroupID ,
           c.wKPIType,
			u.wName AS wUpdByName,
			u.wCName AS wUpdByCName,
			c.wTeamRid 
	FROM eReturnMCommSet c INNER JOIN dbo.mUsr u ON c.wUpdBy = u.RowID 
	WHERE c.wKPIType = 'RollComm_MD' AND c.wStatus = 'A' AND
    (@pRowID = 0 OR c.RowID = @pRowID) AND
    (ISNULL(@pYearMth, '') = '' OR c.wYearMth = @pYearMth) AND
    (ISNULL(@pRole, '') = '' OR c.wRole = @pRole) AND
    (ISNULL(@pGroupID, '') = '' OR c.wGroupID = @pGroupID) AND 
	(@pTeamRid = 0 OR c.wTeamRid = @pTeamRid) 
	
	ORDER BY 
		c.wYearMth desc


END


GO
