SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetShiftUser_OperateFollow] (
	@pDate date,
	@pCompNo int = 0,
	@pDeptCode varchar(30) = 'ACCOUNT',
	@pShift char(1) = '4',
	@pRejectUsr bigint = 0,
	@pSetDatetime datetime2(7)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT TOP 1 esu.wDutyCompNo,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName 
	FROM dbo.eShiftUser esu 
	LEFT JOIN dbo.eCustWinLossStaff ecwls ON ecwls.wFollowBy = esu.wUserRID AND (ecwls.wStatus = 'O' OR ecwls.wStatus = 'S' OR (ecwls.wStatus = 'P' AND ecwls.wOperateTranDtlRID <> 0) OR ecwls.wStatus = 'E')
	LEFT JOIN dbo.mUsr mu ON esu.wUserRID = mu.RowID
	WHERE wFollowBy IS NULL AND
	(esu.wDate = @pDate OR  esu.wDate = DATEADD(day, -1, @pDate) OR esu.wDate = DATEADD(day, 1, @pDate))
	AND esu.wDutyCompNo = @pCompNo 
	AND mu.wDept = @pDeptCode
	--AND ((esu.wShift = '4' AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt OR esu.wStartDt IS NULL))
	--or esu.wShift = @pShift)
	AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt)
	AND esu.wUserRID <> @pRejectUsr
	ORDER BY NEWID()
END
GO
