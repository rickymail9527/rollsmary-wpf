SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[spqGetStaffList]
(
	-- exec cel.spqGetStaffList '', 'Y','N','N'
	@pLineGrp		as nvarchar(10),
	@pShowActive	as nvarchar(1) = 'Y',
	@pShowSuspend	as nvarchar(1) = 'N',
	@pShowDelete	as nvarchar(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON
	Declare @sStatusActive nvarchar(10), @sStatusSuspend nvarchar(10), @sStatusDelete nvarchar(10)
	Set @sStatusActive = (CASE WHEN @pShowActive = 'Y' THEN 'ACTIVE' ELSE '' END)
	Set @sStatusSuspend = (CASE WHEN @pShowSuspend = 'Y' THEN 'SUSPEND' ELSE '' END)
	Set @sStatusDelete = (CASE WHEN @pShowDelete = 'Y' THEN 'DELETED' ELSE '' END)
	Select d.wCName as wDept, r.wTitle as wRoleName, m.wUsrId, m.wCName, m.wStatus from mUsr m
		inner join mRole r on m.wRoleCd=r.wRoleCd and m.wLineGrp=r.wLineGrp
		inner join (select * from mDepartment) d on d.wUserLineGrp=m.wLineGrp and d.wCode=m.wDept
		Where m.wStatus In (@sStatusActive, @sStatusSuspend, @sStatusDelete) and m.wLineGrp = @pLineGrp
		Order by m.wStatus, d.RowID, r.wRoleCd, m.wUsrId

END



GO
GRANT EXECUTE ON  [cel].[spqGetStaffList] TO [ITUserSU]
GO
