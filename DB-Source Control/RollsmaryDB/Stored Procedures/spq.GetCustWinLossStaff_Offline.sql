SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetCustWinLossStaff_Offline] (
	@pCustWinLossTranRID BIGINT = 0,
	@pOperateTranDtlRID BIGINT = 0
	)
AS
BEGIN
	SET NOCOUNT ON;
	;WITH cteAllCustWinLossStaff AS (
		SELECT RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark
		FROM RollsMary.dbo.eCustWinLossStaff AS ect WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark 
		FROM RollsMary.arch.vwCustWinLossStaff AS vct WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark
		FROM RollsMary_Offline.dbo.eCustWinLossStaff AS ect WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCustWinLossTranRID, wOperateTranDtlRID, wFollowBy, wStartDt, wEndDt, wStatus, wUpdDt, wAuthBy, wRemark 
		FROM RollsMary_Offline.arch.vwCustWinLossStaff AS vct WITH (NOLOCK)
	)
	SELECT 
		ecwls.RowID,ecwls.wCustWinLossTranRID,ecwls.wOperateTranDtlRID, ecwls.wFollowBy, mu.wCName, ecwls.wStartDt,ecwls.wEndDt,ecwls.wStatus,ecwls.wUpdDt,ecwls.wAuthBy, ecwls.wRemark
	FROM 
		cteAllCustWinLossStaff ecwls
	INNER JOIN
		RollsMary.dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID
	WHERE 
		(ecwls.wCustWinLossTranRID = @pCustWinLossTranRID OR @pCustWinLossTranRID = 0)
	AND
		(ecwls.wOperateTranDtlRID = @pOperateTranDtlRID OR @pOperateTranDtlRID = 0)
	AND (@pCustWinLossTranRID <> 0 OR @pOperateTranDtlRID <> 0)
	--AND ecwls.wStatus <> 'R'
	ORDER BY ecwls.RowID DESC
END

GO
