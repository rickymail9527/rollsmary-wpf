SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[spqGetStaffList_ExpiryNotChange]
(
	-- 顯示未轉Expiry Action Code or Password
	-- exec cel.spqGetStaffList_ExpiryNotChange '', 'Y','N','N'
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
	Select d.wCName as wDept, r.wTitle as wRoleName, m.wUsrId, m.wCName, m.wStatus,
			(CASE WHEN m.wACExpiryDate ='2013-09-13' THEN 'N' ELSE '-' END) as wActionCodeChange,
			(CASE WHEN m.wPwdExpiryDate ='2013-09-13' THEN 'N' ELSE '-' END) as wPasswordChange
		from mUsr m
		inner join mRole r on m.wRoleCd=r.wRoleCd and m.wLineGrp=r.wLineGrp
		inner join (select * from mDepartment) d on d.wUserLineGrp=m.wLineGrp and d.wCode=m.wDept
		Where m.wStatus In (@sStatusActive, @sStatusSuspend, @sStatusDelete) and m.wLineGrp = @pLineGrp
			And (m.wACExpiryDate ='2013-09-13' or m.wPwdExpiryDate ='2013-09-13')
			And m.wUsrId Not In ('SYSTEM','admin10','admin15','admin16','admin18','Taimai','pan','JJJ')
		Order by m.wStatus, m.wDept, r.wRoleCd, m.wUsrId
END



GO
GRANT EXECUTE ON  [cel].[spqGetStaffList_ExpiryNotChange] TO [ITUserSU]
GO
