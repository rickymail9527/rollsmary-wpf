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
		  SELECT RowID, ptc.PitTranRID AS wCustWinLossTranRID, ptc.RecType AS wRemarkType,ptc.LeaveAction AS  wAction,ptc.Amt as wAmt,ptc.AmtType AS  wAmtType,ptc.SeqNo as wSeqNo,UpdDT as wUpdDt,ptc.PitDate as wDate,
		  IsAddCapital AS  wIsAddCapital,'' as wInputType
		  FROM PitTranCapital AS ptc WITH (NOLOCK)
		  WHERE ptc.RecStatus = 'A'
	/*  UNION ALL
		  SELECT RowID, wCustWinLossTranRID, wRemarkType, wAction, wAmt, wAmtType, wSeqNo, wUpdDt, wDate, wIsAddCapital, wInputType 
		  FROM RollsMary.arch.vwCustWinLossRemark AS vct WITH (NOLOCK)*/	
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
		  SELECT COUNT(cd.RowID) AS wCnt
		  FROM cteData cd
	  )
	 SELECT *
	 FROM cteData cd,
	  cteCnt cc
	 ORDER BY wSeqNo OFFSET @pPageSize * (@pPageNum - 1) ROWS

	 FETCH NEXT @pPageSize ROWS ONLY
END



GO
