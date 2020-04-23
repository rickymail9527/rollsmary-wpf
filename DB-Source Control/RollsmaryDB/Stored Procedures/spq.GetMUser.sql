SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMUser]
(
	@pStatus varchar(10)='',
	@pRoleCd varchar(15),
	@pLineGrp nvarchar(10)
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON

	Select * from dbo.mUsr mu 
	WHERE 
		(mu.wRoleCd = @pRoleCd OR @pRoleCd = '' OR mu.wRoleCd LIKE '%'+ @pRoleCd +'%') 
	AND (mu.wStatus = @pStatus OR @pStatus = '')
	AND (mu.wLineGrp = @pLineGrp OR @pLineGrp = '')

END




GO
