SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTeamRoleByUsrRId] (
	@pUsrRId VARCHAR(15) = '',
	@pYearMth VARCHAR(6)=''
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT  DISTINCT etm.wRole,
			etm.wUsrRID 
	FROM dbo.eTeamMembers etm 
	INNER JOIN dbo.mTeam mt ON etm.wTeamRID=mt.RowId AND mt.wStatus='A'
	WHERE etm.wStatus='A' 
		  AND etm.wUsrRID=	@pUsrRId 
		  AND etm.wYearMth=@pYearMth

END

GO
