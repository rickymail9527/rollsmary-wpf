CREATE PROCEDURE [spq].[GetOperateTranStaff_ForGetFollowBy]
/*
	版面：跟單員工List- 新增  Get
	Remark: For 傳入 [apiGet].[OP_GetShiftUser_OperateFollow]  過濾掉有跟單的員工
*/
AS
BEGIN
	SET NOCOUNT ON;
	SELECT wFollowBy 
		FROM dbo.eOperateTranStaff opts 
		WHERE (opts.wStatus = 'O' OR opts.wStatus = 'S' OR opts.wStatus = 'P' OR opts.wStatus = 'E')
		GROUP BY wFollowBy;


END
GO


