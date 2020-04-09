SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMUser_ByDept]
(
	/*
	版面:	系統->當值員工記錄
	Remark:  用於查詢mUsr		@LoadMUser_ByDeptList   function
	*/
	@pStatus varchar(10)='',
	@pRoleCd varchar(15),
	@pDept varchar(15),
	@pLineGrp nvarchar(10)
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON

	Select mu.RowID, wCompNo, wCageCodeIn, wUsrId, wRoleCd, wTitle, wCName, wName, wLineGrp, wStatus, wTerminationDate, wDept, wSysLang from dbo.mUsr mu 
	WHERE 
		(mu.wRoleCd = @pRoleCd OR @pRoleCd = '' OR mu.wRoleCd LIKE '%'+ @pRoleCd +'%') 
	AND (mu.wDept = @pDept OR @pDept = '')
	AND (mu.wStatus = @pStatus OR @pStatus = '')
	AND (mu.wLineGrp = @pLineGrp OR @pLineGrp IS NULL)

END
GO
