SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCustWinLossStaff] (
	@pCustWinLossTranRID BIGINT = 0,
	@pOperateTranDtlRID BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT 
		ecwls.RowID,ecwls.wCustWinLossTranRID,ecwls.wOperateTranDtlRID, ecwls.wFollowBy, mu.wCName, ecwls.wStartDt,ecwls.wEndDt,ecwls.wStatus,ecwls.wUpdDt,ecwls.wAuthBy, ecwls.wRemark
	FROM 
		dbo.eCustWinLossStaff ecwls
	INNER JOIN
		dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID
	WHERE 
		(ecwls.wCustWinLossTranRID = @pCustWinLossTranRID OR @pCustWinLossTranRID = 0)
	AND
		(ecwls.wOperateTranDtlRID = @pOperateTranDtlRID OR @pOperateTranDtlRID = 0)
	AND (@pCustWinLossTranRID <> 0 OR @pOperateTranDtlRID <> 0)
	--AND ecwls.wStatus <> 'R'
	ORDER BY ecwls.RowID DESC
END
GO
