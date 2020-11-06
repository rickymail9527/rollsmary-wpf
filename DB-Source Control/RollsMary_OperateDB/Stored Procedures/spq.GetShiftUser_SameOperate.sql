SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShiftUser_SameOperate] (
	/*
		版面：跟單員工List- 新增跟單員工(撞貨)  Get
		Remark: 參考舊版[dbo].[spqGetShiftUser_SameOperate]
	*/
	@pOperateRefNo VARCHAR(20)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT ecwls.wFollowBy, CAST(NULL AS NVARCHAR(30)) AS wCName, ecwls.wStatus
	FROM dbo.eOperateTran eot 
	INNER JOIN dbo.eOperateTranDtl eotd ON eot.RowID = eotd.wOperateTranRID
	INNER JOIN dbo.eOperateTranStaff ecwls ON eotd.RowID = ecwls.wOperateTranDtlRID
	--INNER JOIN dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID
	WHERE eot.wRefNo = @pOperateRefNo AND ecwls.wStatus = 'O' OR ecwls.wStatus = 'S'
	ORDER BY eotd.wSeqNo DESC, ecwls.wStartDt DESC

END



GO
