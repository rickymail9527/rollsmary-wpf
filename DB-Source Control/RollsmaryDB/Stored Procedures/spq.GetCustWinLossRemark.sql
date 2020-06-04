SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossRemark] (
	 @pTranRID BIGINT,
	 @pPageSize INT = 20,
	 @pPageNum INT = 1
 )
AS
BEGIN
	 SET NOCOUNT ON;

	 WITH cteAllCustWinLossRemark AS (
		  SELECT RowID, wCustWinLossTranRID, wRemarkType, wAction, wAmt, wAmtType, wSeqNo, wUpdDt, wDate, wIsAddCapital, wInputType
		  FROM dbo.eCustWinLossRemark AS ect WITH (nolock)
		  UNION ALL
		  SELECT RowID, wCustWinLossTranRID, wRemarkType, wAction, wAmt, wAmtType, wSeqNo, wUpdDt, wDate, wIsAddCapital, wInputType 
		  FROM arch.vwCustWinLossRemark AS vct WITH (nolock)
	 ), cteData
	 AS (
	  SELECT RowID,
		   wCustWinLossTranRID,
		   wRemarkType,
		   wInputType,
		   wAction,
		   wAmt,
		   wAmtType,
		   wSeqNo,
		   wUpdDt,
		   wDate,
		   wIsAddCapital
		  FROM cteAllCustWinLossRemark
		  WHERE wCustWinLossTranRID = @pTranRID
		  AND wInputType = ''

	  ),
	 cteCnt
	 AS (
		  SELECT count(cd.RowID) AS wCnt
		  FROM cteData cd
	  )
	 SELECT *
	 FROM cteData cd,
	  cteCnt cc
	 ORDER BY wSeqNo OFFSET @pPageSize * (@pPageNum - 1) ROWS

	 FETCH NEXT @pPageSize ROWS ONLY
END


GO
