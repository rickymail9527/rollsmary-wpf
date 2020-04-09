SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossDtl_Draft] (
/*
	版面:		Ipad平面圖-> 圍數
	備註:		
	exec  [spq].[GetCustWinLossDtl_Draft] 10000000021365
*/
	@pCustWinLossTranRID	BIGINT
)
AS
BEGIN

	SET NOCOUNT ON;

	SET @pCustWinLossTranRID = ISNULL(@pCustWinLossTranRID,0);
    


	SELECT RowID, wCustWinLossTranRID, wWinLoss, wStatus, wEndTime, wRemark, wCapitalRemark_IPad, wLeaveRemark_IPad, 
			wUpdBy, wUpdDt, ISNULL(wTableAmt_IPad, 0) AS wTableAmt_IPad
	FROM dbo.eCustWinLossDtl_Draft 
	WHERE @pCustWinLossTranRID = 0 OR  wCustWinLossTranRID = @pCustWinLossTranRID


END

GO
