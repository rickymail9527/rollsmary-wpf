SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRemark_PLACE] (
	@pCustWinLossTranRID BIGINT,
	@pRemarkType VARCHAR(10),
	@pInputType	VARCHAR(5),
	@pPageSize INT = 20,
	@pPageNum INT = 1
	)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pInputType = ISNULL(@pInputType,'');

	WITH cteAllCustWinLossRemark AS (
		--SELECT RowID, wCustWinLossTranRID, wRemarkType, wAction, wAmt, wAmtType, wSeqNo, wUpdDt, wDate, wIsAddCapital, wInputType
		--FROM RollsMary.dbo.eCustWinLossRemark AS ect WITH (NOLOCK)
		--UNION ALL
		SELECT ptc.RowID, ptc.PitTranRID as wCustWinLossTranRID, ptc.RecType AS wRemarkType,ptc.LeaveAction AS  wAction, ptc.Amt as wAmt,ptc.AmtType as wAmtType,ptc.SeqNo as wSeqNo,ptc.UpdDT as wUpdDt,ptc.PitDate as wDate,ptc.IsAddCapital as wIsAddCapital,'' as wInputType 
		FROM PitTranCapital AS ptc WITH (NOLOCK)
		WHERE ptc.RecStatus = 'A'

	), cteData
	AS (
		SELECT [RowID],
			[wCustWinLossTranRID],
			[wRemarkType],
			[wInputType],
			[wAction],
			[wAmt],
			[wAmtType],
			[wSeqNo],
			[wUpdDt],
			[wDate],
			[wIsAddCapital]
		FROM cteAllCustWinLossRemark cwlr
		WHERE cwlr.wCustWinLossTranRID = @pCustWinLossTranRID
			AND cwlr.wCustWinLossTranRID != 0
			AND (cwlr.wRemarkType = @pRemarkType OR ISNULL(@pRemarkType,'') = '')
			AND  ISNULL(cwlr.wInputType,'') = @pInputType
		),
	cteCnt
	AS (
		SELECT COUNT(cd.RowID) AS wCnt
		FROM cteData cd
		)
	SELECT *
	FROM cteData cd,
		cteCnt cc
	ORDER BY wDate,
		wSeqNo DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END

GO
