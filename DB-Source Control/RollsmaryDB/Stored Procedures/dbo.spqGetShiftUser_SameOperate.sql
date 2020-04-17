SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetShiftUser_SameOperate] (
	@pOperateRefNo varchar(20)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT TOP 1 ecwls.wFollowBy,mu.wCName, ecwls.wStatus
	FROM dbo.eOperateTran eot 
	INNER JOIN dbo.eOperateTranDtl eotd ON eot.RowID = eotd.wOperateTranRID
	INNER JOIN dbo.eCustWinLossStaff ecwls ON eotd.RowID = ecwls.wOperateTranDtlRID
	INNER JOIN dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID
	WHERE eot.wRefNo = @pOperateRefNo AND ecwls.wStatus = 'O' OR ecwls.wStatus = 'S'
	ORDER BY eotd.wSeqNo DESC, ecwls.wStartDt DESC
	--FROM dbo.eShiftUser esu 
	--LEFT JOIN dbo.eCustWinLossStaff ecwls ON ecwls.wFollowBy = esu.wUserRID AND (ecwls.wStatus = 'O' OR ecwls.wStatus = 'S' OR (ecwls.wStatus = 'P' AND ecwls.wOperateTranDtlRID <> 0) OR ecwls.wStatus = 'E')
	--LEFT JOIN dbo.mUsr mu ON esu.wUserRID = mu.RowID
	--WHERE wFollowBy IS NULL AND
	--esu.wDate = @pDate 
	--AND esu.wDutyCompNo = @pCompNo 
	--AND esu.wDeptCode = @pDeptCode
	--AND ((esu.wShift = '4' AND @pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt)
	--or esu.wShift = @pShift)
	--AND esu.wUserRID <> @pRejectUsr
	--ORDER BY NEWID()
END
GO
