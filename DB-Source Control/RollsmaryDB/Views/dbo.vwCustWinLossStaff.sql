SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE VIEW [dbo].[vwCustWinLossStaff]
AS
SELECT 
		ecwls.RowID,ecwls.wCustWinLossTranRID,ecwls.wOperateTranDtlRID, ecwls.wFollowBy, mu.wCName, ecwls.wStartDt,ecwls.wEndDt,ecwls.wStatus,ecwls.wUpdDt,ecwls.wAuthBy, ecwls.wRemark
	FROM 
		dbo.eCustWinLossStaff ecwls
	INNER JOIN
		dbo.mUsr mu ON ecwls.wFollowBy = mu.RowID
	--WHERE 
	-- ecwls.wStatus <> 'R'
	--ORDER BY ecwls.RowID DESC








GO
