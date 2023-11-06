SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitGamingInfoTotalAmt](
	/*
		版面: 場面管理/場面管理V2-->修改場面記錄 Check 本金/輸贏數/枱面數是否正確

		EXEC [spq].[GetPitGamingInfoTotalAmt] 1
	*/
    @pCustWinLossTranRID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ecwt.RowID AS CustWinLossTranRID, pgi.AdmissionID, 
		   SUM(IIF(pgi.RecType = 'CAPITAL',pgi.Amount,0)) AS CapitalAmt,
		   SUM(IIF(pgi.RecType = 'WINLOSS',pgi.Amount,0)) AS WinLossAmt,
		   SUM(IIF(pgi.RecType = 'CHECKOUT',pgi.Amount,0)) AS CheckOutAmt
	FROM RollsMary.dbo.eCustWinLossTran ecwt WITH(NOLOCK)
	INNER JOIN dbo.PitGamingInfo pgi ON pgi.AdmissionID = ecwt.wAdmissionID
	WHERE ecwt.RowID = @pCustWinLossTranRID
	GROUP BY ecwt.RowID, pgi.AdmissionID

END
GO
