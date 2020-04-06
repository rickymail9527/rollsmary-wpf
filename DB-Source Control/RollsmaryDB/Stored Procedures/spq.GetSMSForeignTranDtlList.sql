SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSMSForeignTranDtlList]
(
	/*
		exec [spq].[GetSMSForeignCustStatus] 5
		exec [dbo].[spqGetSMSForeignCustStatus] 23;
			exec [dbo].[spqGetSMSForeignCustStatus] 24;	exec [dbo].[spqGetSMSForeignCustStatus] 44

	*/
	@pRowID AS			BIGINT		--- eOperateTranDtl RowID
)
AS
BEGIN
DECLARE @sForeignTranRID BIGINT;

WITH cteAllForeignTranDtl AS (
		  SELECT RowId, wForeignTranRID FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT RowId, wForeignTranRID FROM arch.vwForeignTranDtl AS vftd
)
SELECT @sForeignTranRID = wForeignTranRID FROM cteAllForeignTranDtl 
WHERE RowId = @pRowID

SELECT 1 as wSeqNo,max(eftd.wCapitalThisGame) AS wCapitalThisGame, max(wCapital) AS wCapital,SUM(eftd.wRolling) AS wRolling,SUM(eftd.wWinLoss) AS wWinLoss,eftd.wDate,eftd.wDateFxRate,eftd.wDateFxRateDiv FROM dbo.eForeignTranDtl eftd
WHERE eftd.wForeignTranRID = @sForeignTranRID
GROUP BY eftd.wDate,  wDateFxRate,eftd.wDateFxRateDiv
ORDER BY eftd.wDate
END
GO
