SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranStaffFollow_ShiftUser]
/*
	版面：跟單員工List- 新增  Get
	Remark: For [apiGet].[OP_GetShiftUser_OperateFollow] 過濾掉有跟單的員工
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
