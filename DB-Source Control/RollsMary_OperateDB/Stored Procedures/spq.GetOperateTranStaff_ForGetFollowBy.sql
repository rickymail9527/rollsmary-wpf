SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranStaff_ForGetFollowBy]
(
/*
	版面：跟單員工List- 新增  Get
	Remark: For 傳入 [apiGet].[OP_GetShiftUser_OperateFollow]  過濾掉有跟單的員工
*/
	@pDate DATE --用於找當天的跟單員工次數，跟單員工次數少的優先隨機
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRtnTable TABLE(
		wFollowBy BIGINT,
		wIsEffect CHAR(1), --　如果狀態是 'O','S','P','E' 則為 'N', 如果為'F'和'C'的則為'Y'
		wFollowCnt INT --當天跟單次數
	)
	
	INSERT INTO @sRtnTable(wFollowBy, wIsEffect, wFollowCnt)
	SELECT opts.wFollowBy, 'N', 0 
		FROM dbo.eOperateTranStaff opts 
		WHERE (opts.wStatus = 'O' OR opts.wStatus = 'S' OR opts.wStatus = 'P' OR opts.wStatus = 'E')
		GROUP BY opts.wFollowBy;

	INSERT INTO @sRtnTable(wFollowBy, wIsEffect, wFollowCnt)
	SELECT opts.wFollowBy,'Y', COUNT(wFollowBy)
	FROM dbo.eOperateTranStaff opts
	WHERE (ISNULL(@pDate,GETDATE()) = CONVERT(DATE,CONVERT(VARCHAR(10),opts.wUpdDt,120))) AND
		  opts.wStatus IN ('C','F')
	GROUP BY opts.wFollowBy

	SELECT wFollowBy, wIsEffect, wFollowCnt
	FROM @sRtnTable
END
GO
